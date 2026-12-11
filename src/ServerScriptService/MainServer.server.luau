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

local function activateBaseShield(base, durationSec)
	local now = os.clock()
	base:SetAttribute("ShieldActive", true)
	base:SetAttribute("ShieldEndsAt", now + durationSec)
	base.ShieldGate:SetAttribute("Active", true)
	base.ShieldGate.Transparency = 0.45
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

	-- 120s New-Player Base Shield (1 time per account)
	if base and not data.NewPlayerShieldGranted then
		data.NewPlayerShieldGranted = true
		activateBaseShield(base, 120)
		DataManager.Save(player)
		task.delay(4.2, function()
			if player.Parent then
				gameEvent:FireClient(player, "Toast", "🛡️ Căn cứ của bạn được bảo vệ 120 giây đầu cho người chơi mới!", {85, 220, 255})
			end
		end)
	end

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
			local dur = 35 + (bonus.ExtraShieldSec or 0)
			activateBaseShield(base, dur)
			gameEvent:FireClient(player, "Toast", "🛡️ Đã kích hoạt Hàng Rào Bảo Vệ (" .. dur .. "s)!", {80, 235, 255})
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
				if not st or not st.FishData then return end

				if ownerId == player.UserId then
					local sp = FishConfig.ById[st.FishData.SpeciesId]
					local mut = MutationConfig.ByName[st.FishData.Mutation or "Normal"] or MutationConfig.List[1]
					local sellVal = math.max(5, math.floor(sp.Price * mut.Multiplier * 0.5)) + math.floor(st.StoredCash)
					if st.Visual then
						BaseManager.PlacedVisuals[st.Visual] = nil
						st.Visual:Destroy()
					end
					BaseManager.TankState[tank] = nil
					local data = DataManager.Get(player)
					if data then data.Cash += sellVal end
					BaseManager.UpdateTankVisual(tank)
					BaseManager.SyncPlayerTanksToData(player)
					gameEvent:FireClient(player, "Toast", "Đã bán " .. sp.Name .. " nhận $" .. sellVal, {255, 210, 75})
				else
					StealManager.StartSteal(player, tank)
				end
			end)
		end
	end
end

actionRemote.OnServerEvent:Connect(function(player, action, arg)
	if action == "BuyGear" then
		ProgressionManager.BuyGear(player, arg)
	elseif action == "UseGear" then
		ProgressionManager.UseGear(player, arg)
	elseif action == "DoRebirth" then
		ProgressionManager.DoRebirth(player)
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
					base.ShieldGate.Transparency = 0.92
					base.ShieldButton.ShieldBillboard.Label.Text = "KHIÊN: ĐANG MỞ (E)"
					shieldCooldowns[i] = now + 15
				else
					base.ShieldButton.ShieldBillboard.Label.Text = "KHIÊN: " .. rem .. "s"
				end
			end
		end
	end
end)
