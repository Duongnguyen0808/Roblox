local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local FishConfig = require(Modules:WaitForChild("FishConfig"))
local MutationConfig = require(Modules:WaitForChild("MutationConfig"))
local RebirthConfig = require(Modules:WaitForChild("RebirthConfig"))

local SrvModules = script.Parent:WaitForChild("Modules")
local DataManager = require(SrvModules:WaitForChild("DataManager"))
local BaseManager = require(SrvModules:WaitForChild("BaseManager"))
local FishStreamManager = require(SrvModules:WaitForChild("FishStreamManager"))
local StealManager = require(SrvModules:WaitForChild("StealManager"))
local ProgressionManager = require(SrvModules:WaitForChild("ProgressionManager"))

local remotes = ReplicatedStorage:WaitForChild("FishRemotes")
local gameEvent = remotes:WaitForChild("GameEvent")
local actionRemote = remotes:WaitForChild("PlayerAction")
local getDataFunc = remotes:WaitForChild("GetPlayerData")

local world = Workspace:WaitForChild("StealAFishWorld")
local shieldCooldowns = {}

local function formatShieldTime(sec)
	sec = math.max(0, math.ceil(sec))
	if sec >= 60 then
		return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
	end
	return tostring(sec) .. "s"
end

local function updateShieldGateBanner(base, text, isEnabled)
	local gate = base and base:FindFirstChild("ShieldGate")
	if gate then
		for _, ch in ipairs(gate:GetChildren()) do
			if ch:IsA("SurfaceGui") or ch:IsA("PointLight") then
				if isEnabled ~= nil then
					ch.Enabled = isEnabled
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
	local gate = base:FindFirstChild("ShieldGate")
	if gate then
		gate:SetAttribute("Active", true)
		gate.Transparency = 0.68
		local closedY = gate:GetAttribute("ClosedY")
		if closedY then
			gate.Position = Vector3.new(gate.Position.X, closedY, gate.Position.Z)
		end
	end
	local timeStr = formatShieldTime(durationSec)
	if base:FindFirstChild("ShieldButton") and base.ShieldButton:FindFirstChild("ShieldBillboard") then
		base.ShieldButton.ShieldBillboard.Label.Text = "Bảo vệ: " .. timeStr
	end
	updateShieldGateBanner(base, "BẢO VỆ: " .. timeStr, true)
end

local function setupPlayer(player)
	if player:FindFirstChild("leaderstats") then return end
	local data = DataManager.Load(player)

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

	-- Server-side Starter Clownfish (1 time per account)
	if base and not data.StarterFishGranted then
		data.StarterFishGranted = true
		BaseManager.AddFishToBase(player, {
			SpeciesId = "ca_he",
			Mutation = "Normal",
			Trait = "None",
			StoredCash = 0,
		}, 1)
		DataManager.Save(player)
		task.delay(1.2, function()
			if player.Parent then
				gameEvent:FireClient(player, "Toast", "🎁 Tặng Cá Hề miễn phí ở Bể #1 (+5$/s)! Thu tiền rồi ra dòng chảy mua cá!", {80, 235, 165})
			end
		end)
	end

	-- Shield starts OFF on join; player manually activates via ShieldButton [E]
	if base and base:FindFirstChild("ShieldButton") and base.ShieldButton:FindFirstChild("ShieldBillboard") then
		base.ShieldButton.ShieldBillboard.Label.Text = "Bật Khiên (E)"
	end
	updateShieldGateBanner(base, "", false)

	local function onChar(char)
		task.defer(function()
			BaseManager.TeleportToBase(player)
			ProgressionManager.GiveOwnedTools(player)
		end)
		local hum = char:WaitForChild("Humanoid")
		hum.Died:Connect(function()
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
	if StealManager.IsCarrying(player) then
		StealManager.ReturnStolenFish(player, "Người trộm đã thoát game!")
	end
	BaseManager.SyncPlayerTanksToData(player)
	BaseManager.ReleaseBase(player)
	DataManager.Unload(player)
end)

for i = 1, 6 do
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
			local bonus = RebirthConfig.GetBonuses(data and data.Rebirths or 0)
			local dur = 60 + (bonus.ExtraShieldSec or 0)
			activateBaseShield(base, dur)
			gameEvent:FireClient(player, "Toast", "🛡️ Đã bật Khiên Bảo Vệ (" .. formatShieldTime(dur) .. ")!", {80, 235, 255})
		end)

		for _, tank in ipairs(base.Tanks:GetChildren()) do
			local collectDeb = {}
			local function collectForPlayer(player)
				if base:GetAttribute("OwnerUserId") ~= player.UserId then return end
				local now = os.clock()
				if collectDeb[player] and now - collectDeb[player] < 0.4 then return end
				collectDeb[player] = now
				local st = BaseManager.TankState[tank]
				if not st or st.StoredCash < 1 then return end
				local gained = math.floor(st.StoredCash)
				st.StoredCash -= gained
				local data = DataManager.Get(player)
				if data then data.Cash += gained end
				BaseManager.UpdateTankVisual(tank)
				BaseManager.SyncPlayerTanksToData(player)
				gameEvent:FireClient(player, "CollectCash", gained, tank.Position)
				gameEvent:FireClient(player, "Toast", "💰 Đã thu +$" .. gained .. "!", {85, 250, 145})
			end
			tank.CollectPad.Touched:Connect(function(hit)
				local model = hit:FindFirstAncestorOfClass("Model")
				local plr = model and Players:GetPlayerFromCharacter(model)
				if plr then collectForPlayer(plr) end
			end)
			tank.CollectPad.CollectPrompt.Triggered:Connect(collectForPlayer)

			tank.TankPrompt.Triggered:Connect(function(player)
				local ownerId = base:GetAttribute("OwnerUserId") or 0
				if ownerId == 0 then return end
				local st = BaseManager.TankState[tank]

				if ownerId == player.UserId then
					if st and st.FishData then
						-- Pick up fish into player's hand as a Tool
						local fd = st.FishData
						local sp = FishConfig.ById[fd.SpeciesId]
						local heldCash = math.floor(st.StoredCash)
						if st.Visual then
							BaseManager.PlacedVisuals[st.Visual] = nil
							st.Visual:Destroy()
						end
						BaseManager.TankState[tank] = nil
						BaseManager.UpdateTankVisual(tank)
						BaseManager.SyncPlayerTanksToData(player)

						local FishModelBuilder = require(Modules:WaitForChild("FishModelBuilder"))
						local tool = Instance.new("Tool")
						tool.Name = sp and sp.Name or fd.SpeciesId
						tool.RequiresHandle = true
						tool:SetAttribute("IsHeldFish", true)
						tool:SetAttribute("SpeciesId", fd.SpeciesId)
						tool:SetAttribute("Mutation", fd.Mutation or "Normal")
						tool:SetAttribute("Trait", fd.Trait or "None")
						tool:SetAttribute("StoredCash", heldCash)

						local handle = Instance.new("Part")
						handle.Name = "Handle"
						handle.Size = Vector3.new(0.8, 0.8, 0.8)
						handle.Transparency = 1
						handle.CanCollide = false
						handle.Massless = true
						handle.Parent = tool

						if sp then
							local vis = FishModelBuilder.Build(sp, fd.Mutation, fd.Trait, Vector3.zero, math.min(0.75, 1.1 / math.max(1, (sp.Scale or 1) ^ 0.6)))
							for _, d in ipairs(vis:GetDescendants()) do
								if d:IsA("BasePart") then
									d.Anchored = false
									d.CanCollide = false
									d.Massless = true
									if d ~= vis.PrimaryPart then
										local wc = Instance.new("WeldConstraint")
										wc.Part0 = vis.PrimaryPart
										wc.Part1 = d
										wc.Parent = vis.PrimaryPart
									end
								end
							end
							if vis.PrimaryPart then
								vis.PrimaryPart.CFrame = handle.CFrame * CFrame.new(0, 0.4, -0.8)
								local wc = Instance.new("WeldConstraint")
								wc.Part0 = handle
								wc.Part1 = vis.PrimaryPart
								wc.Parent = handle
							end
							vis.Parent = tool
						end

						tool.Parent = player.Backpack
						local char = player.Character
						local hum = char and char:FindFirstChildOfClass("Humanoid")
						if hum then hum:EquipTool(tool) end
						gameEvent:FireClient(player, "Toast", "🐟 Đang cầm " .. (sp and sp.Name or "Cá") .. " trên tay! (Ấn E vào bể trống để đặt lại)", {95, 225, 255})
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
							local fd = {
								SpeciesId = heldTool:GetAttribute("SpeciesId"),
								Mutation = heldTool:GetAttribute("Mutation") or "Normal",
								Trait = heldTool:GetAttribute("Trait") or "None",
								StoredCash = heldTool:GetAttribute("StoredCash") or 0,
							}
							local slot = tank:GetAttribute("Slot")
							heldTool:Destroy()
							BaseManager.AddFishToBase(player, fd, slot)
							BaseManager.SyncPlayerTanksToData(player)
							gameEvent:FireClient(player, "Toast", "✅ Đã đặt cá vào bể #" .. tostring(slot) .. "!", {85, 245, 145})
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
	if action == "BuyGear" then
		ProgressionManager.BuyGear(player, arg)
	elseif action == "UseGear" then
		ProgressionManager.UseGear(player, arg)
	elseif action == "DoRebirth" then
		ProgressionManager.DoRebirth(player)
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
		Data = data,
		Leaderboard = lb,
	}
end

-- Spawn 2 initial fish
for _ = 1, 2 do
	FishStreamManager.SpawnOne()
end

local spawnAcc, secAcc, elapsed = 0, 0, 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	spawnAcc += dt
	secAcc += dt

	if spawnAcc >= 4.2 then
		spawnAcc -= 4.2
		if #FishStreamManager.Active < 12 then
			FishStreamManager.SpawnOne()
		end
	end

	FishStreamManager.Step(dt, elapsed)

	for vis, baseY in pairs(BaseManager.PlacedVisuals) do
		if vis.Parent then
			vis:PivotTo(CFrame.new(baseY.X + math.cos(elapsed * 0.9 + baseY.Z) * 0.6, baseY.Y + math.sin(elapsed * 2.0 + baseY.X) * 0.18, baseY.Z + math.sin(elapsed * 0.9 + baseY.Z) * 0.6) * CFrame.Angles(0, -elapsed * 0.9, 0))
		end
	end

	for thief, _ in pairs(StealManager.ActiveSteals) do
		local base = BaseManager.PlayerBase[thief]
		local hrp = thief.Character and thief.Character:FindFirstChild("HumanoidRootPart")
		if base and hrp and (hrp.Position - base.ReceiveZone.Position).Magnitude <= 8 then
			StealManager.CompleteSteal(thief)
		end
	end

	if secAcc >= 1 then
		secAcc -= 1
		local now = os.clock()

		for tank, st in pairs(BaseManager.TankState) do
			if st.Owner and st.Owner.Parent and st.FishData then
				st.StoredCash += BaseManager.CalcFishIncome(st.Owner, st.FishData)
				BaseManager.UpdateTankVisual(tank)
			end
		end

		for i = 1, 6 do
			local base = BaseManager.GetBaseById(i)
			if base and base:GetAttribute("ShieldActive") then
				local rem = math.ceil((base:GetAttribute("ShieldEndsAt") or 0) - now)
				if rem <= 0 then
					base:SetAttribute("ShieldActive", false)
					base.ShieldGate:SetAttribute("Active", false)
					base.ShieldGate.Transparency = 1
					local openY = base.ShieldGate:GetAttribute("OpenY")
					if openY then
						base.ShieldGate.Position = Vector3.new(base.ShieldGate.Position.X, openY, base.ShieldGate.Position.Z)
					end
					shieldCooldowns[i] = now + 15
					base.ShieldButton.ShieldBillboard.Label.Text = "Hồi khiên: 15s"
					updateShieldGateBanner(base, "", false)
				else
					local timeStr = formatShieldTime(rem)
					base.ShieldButton.ShieldBillboard.Label.Text = "Bảo vệ: " .. timeStr
					updateShieldGateBanner(base, "BẢO VỆ: " .. timeStr, true)
				end
			elseif base and shieldCooldowns[i] then
				local cdRem = math.ceil(shieldCooldowns[i] - now)
				if cdRem <= 0 then
					shieldCooldowns[i] = nil
					base.ShieldButton.ShieldBillboard.Label.Text = "Bật Khiên (E)"
				else
					base.ShieldButton.ShieldBillboard.Label.Text = "Hồi khiên: " .. cdRem .. "s"
				end
			end
		end
	end
end)
