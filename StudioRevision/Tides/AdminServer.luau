local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local FishRegistry = require(Modules:WaitForChild("Fish"):WaitForChild("FishRegistry"))
local RarityConfig = require(Modules:WaitForChild("Config"):WaitForChild("RarityConfig"))
local MutationConfig = require(Modules:WaitForChild("Config"):WaitForChild("MutationConfig"))
local GearConfig = require(Modules:WaitForChild("Config"):WaitForChild("GearConfig"))

local SModules = ServerScriptService:WaitForChild("Modules")
local DataManager = require(SModules:WaitForChild("DataManager"))
local BaseManager = require(SModules:WaitForChild("BaseManager"))
local FishStreamManager = require(SModules:WaitForChild("FishStreamManager"))

local remotes = ReplicatedStorage:WaitForChild("FishRemotes")
local gameEvent = remotes:WaitForChild("GameEvent")

local adminAction = remotes:FindFirstChild("AdminAction") or Instance.new("RemoteEvent", remotes)
adminAction.Name = "AdminAction"
local adminCheck = remotes:FindFirstChild("AdminCheck") or Instance.new("RemoteFunction", remotes)
adminCheck.Name = "AdminCheck"

local ADMIN_USERNAMES = {
	duongnguyen8804 = true,
	kietvo592004 = true,
	bincute8804 = true,
}
local ADMIN_USERIDS = {
	[12197957003] = true,
}
local GROUP_ID = 412217398

local function isAdmin(player)
	if not player then return false end
	if RunService:IsStudio() then return true end
	if ADMIN_USERIDS[player.UserId] then return true end
	if ADMIN_USERNAMES[string.lower(player.Name)] then return true end
	if game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId then return true end
	local ok, rank = pcall(function() return player:GetRankInGroup(GROUP_ID) end)
	if ok and rank and rank >= 200 then return true end
	return false
end

adminCheck.OnServerInvoke = function(player)
	return isAdmin(player)
end

local function findTarget(caller, targetName)
	if not targetName or targetName == "" or targetName == "Me" or targetName == caller.Name then
		return caller
	end
	local lower = string.lower(tostring(targetName))
	for _, p in ipairs(Players:GetPlayers()) do
		if string.lower(p.Name) == lower or string.find(string.lower(p.Name), lower, 1, true) then
			return p
		end
	end
	return caller
end

local function findSpecies(query)
	local q = string.lower(tostring(query or "")):gsub("^%s+", ""):gsub("%s+$", "")
	if q == "" then return nil end
	local exactId = q:gsub("%s+", "_")
	if FishRegistry.ById[exactId] then return FishRegistry.ById[exactId] end
	for _, sp in ipairs(FishRegistry.Species) do
		if string.lower(sp.EnglishName)==q or string.lower(sp.Id) == q or string.lower(sp.Name) == q then
			return sp
		end
	end
	for _, sp in ipairs(FishRegistry.Species) do
		if string.find(string.lower(sp.EnglishName),q,1,true) or string.find(string.lower(sp.Id), exactId, 1, true) or string.find(string.lower(sp.Name), q, 1, true) then
			return sp
		end
	end
	return nil
end

local function toast(player, msg, col)
	gameEvent:FireClient(player, "Toast", msg, col or {85, 235, 165})
end

adminAction.OnServerEvent:Connect(function(caller, action, payload)
	if not isAdmin(caller) then return end
	payload = type(payload) == "table" and payload or {}

	if action=="Tide" then
  local ok=require(SModules.TideEvents).Set(payload.Name)
  toast(caller,ok and "Đã cập nhật sự kiện máy chủ" or "Sự kiện đang chạy hoặc không hợp lệ")
 elseif action == "AddCash" then
		local target = findTarget(caller, payload.Target)
		local amount = tonumber(payload.Amount) or 0
		local d = DataManager.Get(target)
		if d then
			d.Cash = math.max(0, (d.Cash or 0) + amount)
			BaseManager.SyncPlayerTanksToData(target)
			toast(caller, string.format("[ADMIN] Đã cộng $%d cho %s", amount, target.Name))
		end

	elseif action == "SetCash" then
		local target = findTarget(caller, payload.Target)
		local amount = math.max(0, tonumber(payload.Amount) or 0)
		local d = DataManager.Get(target)
		if d then
			d.Cash = amount
			BaseManager.SyncPlayerTanksToData(target)
			toast(caller, string.format("[ADMIN] Đặt tiền %s = $%d", target.Name, amount))
		end

	elseif action == "AddRebirth" then
		local target = findTarget(caller, payload.Target)
		local delta = tonumber(payload.Amount) or 1
		local d = DataManager.Get(target)
		if d then
			d.Rebirths = math.max(0, (d.Rebirths or 0) + delta)
			local base = BaseManager.PlayerBase[target]
			if base then
				local BaseConfig = require(Modules:WaitForChild("Config"):WaitForChild("BaseConfig"))
				BaseManager.UpdateBaseFloors(base, BaseConfig.GetUnlockedFloorCount(d.Rebirths))
			end
			BaseManager.SyncPlayerTanksToData(target)
			toast(caller, string.format("[ADMIN] %s -> Rebirth %d", target.Name, d.Rebirths))
		end

	elseif action == "SetSpeed" then
		local target = findTarget(caller, payload.Target)
		local spd = math.clamp(tonumber(payload.Speed) or 22, 8, 120)
		local hum = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = spd
			toast(caller, string.format("[ADMIN] WalkSpeed %s = %d", target.Name, spd))
		end

	elseif action == "ToggleShield" then
		local target = findTarget(caller, payload.Target)
		local base = BaseManager.PlayerBase[target]
		if base then
			local enable = (payload.Enable == true)
			base:SetAttribute("ShieldActive", enable)
			base:SetAttribute("ShieldEndsAt", enable and (os.clock() + 120) or 0)
			if base:FindFirstChild("ShieldGate") then
				local gate = base.ShieldGate
				gate:SetAttribute("Active", enable)
				gate.Transparency = enable and 0.45 or 0.92
				local y = enable and (gate:GetAttribute("ClosedY") or 6) or (gate:GetAttribute("OpenY") or 24)
				gate.Position = Vector3.new(gate.Position.X, y, gate.Position.Z)
			end
			toast(caller, string.format("[ADMIN] Khiên căn cứ %s: %s", target.Name, enable and "BẬT (120s)" or "TẮT"))
		end

	elseif action == "GiveAllGear" then
		local target = findTarget(caller, payload.Target)
		local d = DataManager.Get(target)
		if d then
			d.OwnedGear = d.OwnedGear or {}
			local has = {}
			for _, g in ipairs(d.OwnedGear) do has[g] = true end
			for _, item in ipairs(GearConfig.List or {}) do
				if not has[item.Id] then
					table.insert(d.OwnedGear, item.Id)
					has[item.Id] = true
				end
			end
			BaseManager.SyncPlayerTanksToData(target)
			toast(caller, "[ADMIN] Đã mở khóa toàn bộ vũ khí cho " .. target.Name)
		end

	elseif action == "SpawnRarity" then
		local rName = tostring(payload.Rarity or "Legendary")
		if RarityConfig.Tiers[rName] then
			FishStreamManager.SpawnOne(rName)
			toast(caller, "[ADMIN] Đã gọi 1 con [" .. rName .. "] ra sông!")
		end

	elseif action == "SpawnSpecific" then
		local sp = findSpecies(payload.Query)
		if not sp then
			toast(caller, "[ADMIN] Không tìm thấy cá: " .. tostring(payload.Query), {255, 100, 100})
			return
		end
		local mut = tostring(payload.Mutation or "Normal")
		mut=MutationConfig.Resolve(mut).Name
		local target = findTarget(caller, payload.Target)

		if payload.Mode == "tank" then
			local ok = BaseManager.AddFishToBase(target, {
				SpeciesId = sp.Id,
				Mutation = mut,
				Trait = "Bình Thường",
				StoredCash = 0,
			})
			if ok then
				toast(caller, string.format("[ADMIN] Đã tặng [%s] %s vào bể của %s!", mut, sp.Name, target.Name))
			else
				toast(caller, "[ADMIN] Bể của " .. target.Name .. " đã đầy!", {255, 120, 80})
			end
		else
			-- Spawn directly onto the river via SpawnOne override or direct build
			FishStreamManager.SpawnOne(sp.Rarity,sp,mut)
			toast(caller, string.format("[ADMIN] Đã triệu hồi bậc [%s] (%s) ra sông!", sp.Rarity, sp.Name))
		end

	elseif action == "RareRain" then
		local mode = tostring(payload.Mode or "rare")
		local tiers = (mode == "og") and {"OG", "Secret", "OG", "Secret", "OG"} or {"Legendary", "Mythic", "Sea God", "Secret", "OG", "Legendary", "Mythic", "Sea God", "Secret", "OG"}
		gameEvent:FireAllClients("SpecialSpawn", mode == "og" and "OG" or "Mythic", "🔥 ADMIN ABUSE: BÃO CÁ SIÊU HIẾM!", "leviathan", Vector3.new(0, 4, -145), 99999)
		task.spawn(function()
			for _, rName in ipairs(tiers) do
				FishStreamManager.SpawnOne(rName)
				task.wait(0.85)
			end
		end)
		toast(caller, "[ADMIN ABUSE] Đang thả " .. #tiers .. " con cá hiếm cho cả server!")

	elseif action == "AbuseCashAll" then
		local amt = tonumber(payload.Amount) or 100000
		for _, p in ipairs(Players:GetPlayers()) do
			local d = DataManager.Get(p)
			if d then
				d.Cash = (d.Cash or 0) + amt
				BaseManager.SyncPlayerTanksToData(p)
			end
		end
		gameEvent:FireAllClients("SpecialSpawn", "Legendary", "💸 ADMIN ABUSE: PHÁT $" .. amt .. " CHO CẢ SERVER!", "clownfish", Vector3.new(0, 4, -145))

	elseif action == "AbuseSpeedAll" then
		local spd = tonumber(payload.Speed) or 55
		for _, p in ipairs(Players:GetPlayers()) do
			local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum.WalkSpeed = spd end
		end
		gameEvent:FireAllClients("SpecialSpawn", "Sea God", "⚡ ADMIN ABUSE: SIÊU TỐC ĐỘ (" .. spd .. ") CẢ SERVER!", "swordfish", Vector3.new(0, 4, -145))

	elseif action == "AbuseUnlockAll" then
		for _, p in ipairs(Players:GetPlayers()) do
			local base = BaseManager.PlayerBase[p]
			if base then
				base:SetAttribute("ShieldActive", false)
				base:SetAttribute("ShieldEndsAt", 0)
				if base:FindFirstChild("ShieldGate") then
					local gate = base.ShieldGate
					gate:SetAttribute("Active", false)
					gate.Transparency = 0.92
					gate.Position = Vector3.new(gate.Position.X, gate:GetAttribute("OpenY") or 24, gate.Position.Z)
				end
			end
		end
		gameEvent:FireAllClients("SpecialSpawn", "Secret", "🔓 ADMIN ABUSE: TẮT KHIÊN TOÀN SERVER — ĐẠI CHIẾN TRỘM CÁ!", "great_white_shark", Vector3.new(0, 4, -145))

	elseif action == "ClearRiver" then
		local cleared = 0
		for i = #FishStreamManager.Active, 1, -1 do
			local rec = FishStreamManager.Active[i]
			if not rec.Owner then
				rec.Done = true
				if rec.Model and rec.Model.Parent then rec.Model:Destroy() end
				table.remove(FishStreamManager.Active, i)
				cleared += 1
			end
		end
		toast(caller, "[ADMIN] Đã dọn " .. cleared .. " con cá trên sông!")

	elseif action == "TriggerPityNow" then
		FishStreamManager.NextGuaranteedAt = os.clock() + 3
		toast(caller, "[ADMIN] Cá hiếm Pity sẽ xuất hiện sau 3 giây!")

	elseif action == "Broadcast" then
		local msg = tostring(payload.Message or ""):sub(1, 140)
		if msg ~= "" then
			gameEvent:FireAllClients("SpecialSpawn", "OG", "[ADMIN] " .. msg, "leviathan", Vector3.new(0, 4, -145))
		end

	elseif action == "TeleportTo" then
		local target = findTarget(caller, payload.Target)
		local cHrp = caller.Character and caller.Character:FindFirstChild("HumanoidRootPart")
		local tHrp = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
		if cHrp and tHrp and target ~= caller then
			cHrp.CFrame = tHrp.CFrame * CFrame.new(0, 2, 4)
			toast(caller, "[ADMIN] Đã dịch chuyển tới " .. target.Name)
		end

	elseif action == "BringPlayer" then
		local target = findTarget(caller, payload.Target)
		local cHrp = caller.Character and caller.Character:FindFirstChild("HumanoidRootPart")
		local tHrp = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
		if cHrp and tHrp and target ~= caller then
			tHrp.CFrame = cHrp.CFrame * CFrame.new(0, 2, -4)
			toast(caller, "[ADMIN] Đã kéo " .. target.Name .. " về chỗ bạn")
		end

	elseif action == "KickPlayer" then
		local target = findTarget(caller, payload.Target)
		if target and target ~= caller then
			target:Kick("Bạn đã bị Admin mời khỏi phòng.")
			toast(caller, "[ADMIN] Đã kick " .. target.Name)
		end
	end
end)
