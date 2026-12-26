local Carry=require(script.Parent.Modules.CarryFish)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local FishRegistry = require(Modules:WaitForChild("Fish"):WaitForChild("FishRegistry"))
local MutationConfig = require(Modules:WaitForChild("Config"):WaitForChild("MutationConfig"))


local SrvModules = script.Parent:WaitForChild("Modules")
local DataManager = require(SrvModules:WaitForChild("DataManager"))
local BaseManager = require(SrvModules:WaitForChild("BaseManager"))
local FishStreamManager = require(SrvModules:WaitForChild("FishStreamManager"))
local StealManager = require(SrvModules:WaitForChild("StealManager"))
local ProgressionManager = require(SrvModules:WaitForChild("ProgressionManager"))
local BoatManager = require(SrvModules:WaitForChild("BoatManager"))

local remotes = ReplicatedStorage:WaitForChild("FishRemotes")
local gameEvent = remotes:WaitForChild("GameEvent")
local actionRemote = remotes:WaitForChild("PlayerAction")
local getDataFunc = remotes:WaitForChild("GetPlayerData")

local world = Workspace:WaitForChild("StealAFishWorld")
local shieldCooldowns = {}
local House = require(SrvModules:WaitForChild("HouseManager"))
House.start()
local packs=require(Modules:WaitForChild("Config"):WaitForChild("CoinPacks"))
game:GetService("MarketplaceService").ProcessReceipt=function(receipt)
	local player=Players:GetPlayerByUserId(receipt.PlayerId)
	local later=Enum.ProductPurchaseDecision.NotProcessedYet
	if not player or not BaseManager.PlayerBase[player] then return later end
	for _,pack in packs do
		if receipt.ProductId==pack.Id then
			local ok=DataManager.Grant(player,receipt.PurchaseId,pack.Coins)
			if not ok then return later end
			BaseManager.SyncPlayerTanksToData(player)
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
	end
	return later
end


local function formatShieldTime(sec)
	sec = math.max(0, math.ceil(sec))
	if sec >= 60 then
		return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
	end
	return tostring(sec) .. "s"
end

local function updateShieldGateBanner(base, text, isEnabled)
	for _, gateName in ipairs({ "ShieldGate", "BackShieldGate" }) do
		local gate = base and base:FindFirstChild(gateName)
		if gate then
			for _, ch in ipairs(gate:GetChildren()) do
				if ch:IsA("SurfaceGui") or ch:IsA("PointLight") then
					if isEnabled ~= nil then
						ch.Enabled = isEnabled
					end
				end
			end
		end
	end
	local bsd = base and base:FindFirstChild("BaseStyleDecor")
	local pol = bsd and bsd:FindFirstChild("BaseStylePolish")
	local timerSign = pol and pol:FindFirstChild("BaseShieldTimerSign")
	if timerSign then
		if isEnabled ~= nil then
			timerSign.Transparency = 1
		end
		for _, sg in ipairs(timerSign:GetChildren()) do
			if sg:IsA("SurfaceGui") then
				if isEnabled ~= nil then
					sg.Enabled = isEnabled
				end
				local lbl = sg:FindFirstChild("ShieldStatusLabel", true)
				if lbl and lbl:IsA("TextLabel") then
					lbl.Text = text
				end
			end
		end
	end
end

local function activateBaseShield(base, durationSec)
	local now = os.clock()
	base:SetAttribute("ShieldActive", true)
	base:SetAttribute("ShieldEndsAt", now + durationSec)
	for _, gateName in ipairs({ "ShieldGate", "BackShieldGate" }) do
		local gate = base:FindFirstChild(gateName)
		if gate then
			gate:SetAttribute("Active", true)
			gate.Transparency = 0.68
			local closedY = gate:GetAttribute("ClosedY")
			if closedY then
				gate.Position = Vector3.new(gate.Position.X, closedY, gate.Position.Z)
			end
		end
	end
	local timeStr = formatShieldTime(durationSec)
	if base:FindFirstChild("ShieldButton") and base.ShieldButton:FindFirstChild("ShieldBillboard") then
		base.ShieldButton.ShieldBillboard.Label.Text = "Còn: " .. timeStr
	end
	updateShieldGateBanner(base, "BẢO VỆ: " .. timeStr, true)
end

local function setupPlayer(player)
	if player:FindFirstChild("leaderstats") then return end
	local data = DataManager.Load(player)
	if not data then return end

	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	ls.Parent = player

	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Value = data.Cash
	cash.Parent = ls

	local inc = Instance.new("IntValue")
	inc.Name = "Income"
	inc.Value = 0
	inc.Parent = ls

	local reb = Instance.new("IntValue")
	reb.Name = "Rebirths"
	reb.Value = data.Rebirths
	reb.Parent = ls

	local stl = Instance.new("IntValue")
	stl.Name = "Steals"
	stl.Value = data.Steals
	stl.Parent = ls

	local base = BaseManager.AssignBase(player)
	BoatManager.SyncPlayerBoat(player)
	House.attach(base,data)

	-- Server-side Starter Clownfish (1 time per account)
	if base and not data.StarterFishGranted then
		data.StarterFishGranted = true
		BaseManager.AddFishToBase(player, {
			SpeciesId = "clownfish",
			Mutation = "Normal",
			Trait = "None",
			StoredCash = 0,
		}, 1)
		DataManager.Save(player)
		task.delay(1.2, function()
			if player.Parent then
				gameEvent:FireClient(player, "Toast", "🎁 Tặng Cá Hề miễn phí trên bục (+5$/s)! Thu tiền rồi ra dòng chảy mua cá!", {80, 235, 165})
			end
		end)
	end

	-- Shield starts OFF on join; player manually activates via ShieldButton [E]
	if base and base:FindFirstChild("ShieldButton") and base.ShieldButton:FindFirstChild("ShieldBillboard") then
		base.ShieldButton.ShieldBillboard.Label.Text = "Sẵn sàng"
	end
	updateShieldGateBanner(base, "", false)

	local function onChar(char)
		task.defer(function()
			BaseManager.TeleportToBase(player)
			ProgressionManager.GiveOwnedTools(player)
			Carry.Restore(player,char)
		end)
		local hum = char:WaitForChild("Humanoid")
		hum.Died:Connect(function()
            Carry.Cancel(player)
			if StealManager.IsCarrying(player) then
				StealManager.ReturnStolenFish(player, "Bạn đã bị hạ gục và làm rơi cá trộm!")
			end
		end)
	end
	player.CharacterAdded:Connect(onChar)
	if player.Character then onChar(player.Character) end
end

Players.PlayerAdded:Connect(setupPlayer)
for _, p in ipairs(Players:GetPlayers()) do setupPlayer(p) end

Players.PlayerRemoving:Connect(function(player)
    Carry.Cancel(player)
	if StealManager.IsCarrying(player) then
		StealManager.ReturnStolenFish(player, "Người trộm đã thoát game!")
	end
	local leavingBase = BaseManager.PlayerBase[player]
	BaseManager.SyncPlayerTanksToData(player)
	House.release(player,leavingBase)
	if leavingBase then
		shieldCooldowns[leavingBase:GetAttribute("BaseId")] = nil
		leavingBase:SetAttribute("ShieldEndsAt",0)
		local back=leavingBase:FindFirstChild("BackShieldGate")
		if back then
			back:SetAttribute("Active",false)
			back.Transparency=1
			back.Position=Vector3.new(back.Position.X,back:GetAttribute("OpenY") or back.Position.Y,back.Position.Z)
		end
		updateShieldGateBanner(leavingBase,"",false)
	end
	BaseManager.ReleaseBase(player)
	if leavingBase then
		BoatManager.ResetBaseBoat(leavingBase)
	end
	DataManager.Unload(player)
end)

for i = 1, 8 do
	local base = BaseManager.GetBaseById(i)
	if base then
		base.ShieldButton.ShieldPrompt.Triggered:Connect(function(player)
			if base:GetAttribute("OwnerUserId") ~= player.UserId then
				gameEvent:FireClient(player, "Toast", "Chỉ chủ căn cứ mới bật được khiên!", {220, 80, 80})
				return
			end
			if base:GetAttribute("ShieldActive") then
				gameEvent:FireClient(player, "Toast", "Hàng rào bảo vệ đang hoạt động!", {100, 215, 255})
				return
			end
			local now = os.clock()
			if shieldCooldowns[i] and now < shieldCooldowns[i] then
				gameEvent:FireClient(player, "Toast", string.format("Chờ %.0fs để bật lại khiên!", shieldCooldowns[i] - now), {255, 175, 65})
				return
			end

			local data = DataManager.Get(player)
			if not data then return end
			local dur = House.duration(data)
			activateBaseShield(base, dur)
			gameEvent:FireClient(player, "Toast", "🛡️ Đã bật Khiên Bảo Vệ (" .. formatShieldTime(dur) .. ")!", {80, 235, 255})
		end)

		for _, tank in ipairs(base.Tanks:GetChildren()) do
			do
			tank.CollectPad.CollectPrompt.ActionText="Thu tiền bể này"
            local collectDeb = setmetatable({}, {__mode="k"})
			local function collectForPlayer(player)
				if base:GetAttribute("OwnerUserId") ~= player.UserId then return end
				if not tank:GetAttribute("Open") then return end
				local now = os.clock()
				if collectDeb[player] and now - collectDeb[player] < 0.4 then return end
				collectDeb[player] = now
				local data = DataManager.Get(player)
				if not data then return end
				local st=BaseManager.TankState[tank]
                if not st or st.Arrives or st.Owner~=player then return end
                local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                if not root or (root.Position-tank.CollectPad.Position).Magnitude>9 then return end
                local gained=math.floor(st.StoredCash)
                if gained<=0 then return end
                st.StoredCash-=gained
				data.Cash += gained
                data.LabCollected = true
				player:SetAttribute("PortCash",math.min(100,(player:GetAttribute("PortCash") or 0)+gained))
				BaseManager.RefreshBank(base)
				BaseManager.SyncPlayerTanksToData(player)
				gameEvent:FireClient(player, "CollectCash", gained, tank.CollectPad.Position)
				gameEvent:FireClient(player, "Toast", "💰 Đã thu +$" .. gained .. "!", {85, 250, 145})
			end
			tank.CollectPad.Touched:Connect(function(hit)
				local model = hit:FindFirstAncestorOfClass("Model")
				local plr = model and Players:GetPlayerFromCharacter(model)
				if plr then collectForPlayer(plr) end
			end)
			tank.CollectPad.CollectPrompt.Triggered:Connect(collectForPlayer)

			end
			tank.TankPrompt.Triggered:Connect(function(player)
                if Carry.Pending(player) then return end
				if not tank:GetAttribute("Open") then return end
				local ownerId = base:GetAttribute("OwnerUserId") or 0
				if ownerId == 0 then return end
				local st = BaseManager.TankState[tank]

				if st and st.Arrives then return end
                if ownerId == player.UserId then
					if st and st.FishData then
						local fd=table.clone(st.FishData)
                        fd.StoredCash=st.StoredCash
                        if not Carry.Give(player,fd) then return end
                        if st.Visual then
							BaseManager.PlacedVisuals[st.Visual] = nil
							st.Visual:Destroy()
						end
						BaseManager.TankState[tank] = nil
						BaseManager.UpdateTankVisual(tank)
						BaseManager.SyncPlayerTanksToData(player)

						else
                        -- Place held fish from hand into this empty tank
						local char = player.Character
						local heldTool = nil
						if char then
							for _, ch in ipairs(char:GetChildren()) do
								if ch:IsA("Tool") and ch:GetAttribute("IsHeldFish") then
									heldTool = ch
									break
								end
							end
						end
						if heldTool then
							local data=DataManager.Get(player)
                            local id=heldTool:GetAttribute("CatchId")
                            local fd=data and data.HeldFish[id]
                            if not fd then return end
                            local slot = tank:GetAttribute("Slot")
							if not BaseManager.AddFishToBase(player, fd, slot) then return end
							data.HeldFish[id]=nil
                            heldTool:Destroy()
							BaseManager.SyncPlayerTanksToData(player)
							gameEvent:FireClient(player, "Toast", "Đã thả cá lên bục!", {85, 245, 145})
						end
					end
				elseif st and st.FishData then
					StealManager.StartSteal(player, tank)
				end
			end)
		end
	end
end

local fuseMachine = world:FindFirstChild("FuseMachine")
if fuseMachine and fuseMachine:FindFirstChild("FuseCore") and fuseMachine.FuseCore:FindFirstChild("FusePrompt") then
	fuseMachine.FuseCore.FusePrompt.Triggered:Connect(function(player)
		ProgressionManager.FusePair(player)
	end)
end

actionRemote.OnServerEvent:Connect(function(player, action, arg)
	if action=="TitanHome" then
        if Carry.Pending(player) then gameEvent:FireClient(player,"Toast","Hãy tự mang cá về nhà!",{255,200,80}) return end
		if StealManager.IsCarrying(player) then
			gameEvent:FireClient(player,"Toast","Đang trộm cá, hãy chạy về nhà!",{255,150,55})
			return
		end
		local now=os.clock()
		if (player:GetAttribute("NextPortHome") or 0)>now then return end
		player:SetAttribute("NextPortHome",now+5)
		BaseManager.TeleportToBase(player)
	elseif action == "BuyGear" then
		ProgressionManager.BuyGear(player, arg)
	elseif action == "UseGear" then
		ProgressionManager.UseGear(player, arg)
	elseif action == "DoRebirth" then
		if Carry.Pending(player) then
			gameEvent:FireClient(player, "Toast", "Hãy mang cá về nhà trước khi tái sinh.", {255,200,80})
			return
		end
		ProgressionManager.DoRebirth(player, arg)
	elseif action == "RedeemCode" and type(arg) == "string" then
		local data = DataManager.Get(player)
		if not data then return end
		data.RedeemedCodes = data.RedeemedCodes or {}
		local code = string.upper(arg)
		local rewards = { STEALAFISH = 500, OCEAN2026 = 1000, NEWFISH = 300 }
		if data.RedeemedCodes[code] then
			gameEvent:FireClient(player, "Toast", "Bạn đã nhập mã " .. code .. " rồi!", {255, 175, 65})
		elseif rewards[code] then
			data.RedeemedCodes[code] = true
			data.Cash += rewards[code]
			BaseManager.SyncPlayerTanksToData(player)
			gameEvent:FireClient(player, "Toast", "🎟 Nhập code " .. code .. " thành công! +$" .. rewards[code], {85, 245, 145})
		else
			gameEvent:FireClient(player, "Toast", "Mã code không hợp lệ! (Thử: STEALAFISH, OCEAN2026)", {220, 85, 85})
		end
	end
end)

local boatRemote = remotes:WaitForChild("BoatAction")
boatRemote.OnServerInvoke = function(player, action, arg)
	if action == "GetState" then
		return { ok = true, State = BoatManager.GetPlayerBoatState(player) }
	elseif action == "BuyBoat" and type(arg) == "string" then
		local res = BoatManager.BuyBoat(player, arg)
		if res and res.message then
			gameEvent:FireClient(player, "Toast", res.message, res.ok and {80, 240, 170} or {240, 110, 90})
		end
		return res
	elseif action == "EquipBoat" and type(arg) == "string" then
		local res = BoatManager.EquipBoat(player, arg)
		if res and res.message then
			gameEvent:FireClient(player, "Toast", res.message, res.ok and {90, 220, 255} or {240, 110, 90})
		end
		return res
	end
	return { ok = false, message = "Hành động không hợp lệ!" }
end

getDataFunc.OnServerInvoke = function(player)
	local data = DataManager.Get(player)
	local lb = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local ls = p:FindFirstChild("leaderstats")
		if ls then
			table.insert(lb, {
				Name = p.Name,
				Cash = ls.Cash.Value,
				Income = ls.Income.Value,
				Rebirths = ls.Rebirths.Value,
				Steals = ls.Steals.Value,
			})
		end
	end
	table.sort(lb, function(a, b) return a.Cash > b.Cash end)
	return {
		Data = data and {Cash=data.Cash, Rebirths=data.Rebirths, FishIndex=data.FishIndex, OwnedGear=data.OwnedGear, OwnedBoats=data.OwnedBoats, EquippedBoat=data.EquippedBoat, Steals=data.Steals, Tanks=data.Tanks},
		Leaderboard = lb,
	}
end

-- Spawn 1 initial fish so the single-file stream never starts stacked
FishStreamManager.SpawnOne()

local spawnAcc, secAcc, elapsed = 0, 0, 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	spawnAcc += dt
	secAcc += dt

	FishStreamManager.Step(dt, elapsed)
    if spawnAcc >= FishStreamManager.Interval and FishStreamManager.CanSpawn() then
        spawnAcc %= FishStreamManager.Interval
        FishStreamManager.SpawnOne()
    end
    Carry.Step()

	local stamp=workspace:GetServerTimeNow()
    for _,st in BaseManager.TankState do
        if st.Arrives and st.Visual then
            local age=stamp-st.Started
            local mode=st.Route
            if stamp>=st.Arrives then
                mode="Idle" st.Arrives=nil st.Origin=nil
            elseif st.Route~="ReturningToOwner" and age<.68 then
                mode=age<.25 and "Purchased" or "Turning"
            end
            if st.Visual:GetAttribute("FishState")~=mode then st.Visual:SetAttribute("FishState",mode) end
        end
    end
    for thief, _ in pairs(StealManager.ActiveSteals) do
		local base = BaseManager.PlayerBase[thief]
		local hrp = thief.Character and thief.Character:FindFirstChild("HumanoidRootPart")
		if base and hrp and (hrp.Position - base:GetAttribute("HomePoint")).Magnitude <= 8 then
			StealManager.CompleteSteal(thief)
		end
	end

	if secAcc >= 1 then
		secAcc -= 1
		local now = os.clock()

		for tank, st in pairs(BaseManager.TankState) do
			if not st.Arrives and st.Owner and st.Owner.Parent and st.FishData then
				st.StoredCash += BaseManager.CalcFishIncome(st.Owner, st.FishData)
				BaseManager.UpdateTankVisual(tank)
			end
		end

		for i = 1, 8 do
			local base = BaseManager.GetBaseById(i)
			if base and base:GetAttribute("ShieldActive") then
				local rem = math.ceil((base:GetAttribute("ShieldEndsAt") or 0) - now)
				if rem <= 0 then
					base:SetAttribute("ShieldActive", false)
					for _, gateName in ipairs({ "ShieldGate", "BackShieldGate" }) do
						local g = base:FindFirstChild(gateName)
						if g then
							g:SetAttribute("Active", false)
							g.Transparency = 1
							local openY = g:GetAttribute("OpenY")
							if openY then
								g.Position = Vector3.new(g.Position.X, openY, g.Position.Z)
							end
						end
					end
					local cooldown = House.cooldown(base)
					shieldCooldowns[i] = now + cooldown
					base.ShieldButton.ShieldBillboard.Label.Text = "Hồi: "..cooldown.."s"
					updateShieldGateBanner(base, "", false)
				else
					local timeStr = formatShieldTime(rem)
					base.ShieldButton.ShieldBillboard.Label.Text = "Còn: " .. timeStr
					updateShieldGateBanner(base, "BẢO VỆ: " .. timeStr, true)
				end
			elseif base and shieldCooldowns[i] then
				local cdRem = math.ceil(shieldCooldowns[i] - now)
				if cdRem <= 0 then
					shieldCooldowns[i] = nil
					base.ShieldButton.ShieldBillboard.Label.Text = "Sẵn sàng"
				else
					base.ShieldButton.ShieldBillboard.Label.Text = "Hồi: " .. cdRem .. "s"
				end
			end
		end
	end
end)
