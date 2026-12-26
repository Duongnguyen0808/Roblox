local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local GearConfig = require(Modules:WaitForChild("Config"):WaitForChild("GearConfig"))
local RebirthConfig = require(Modules:WaitForChild("Config"):WaitForChild("RebirthConfig"))
local RarityConfig = require(Modules:WaitForChild("Config"):WaitForChild("RarityConfig"))
local FishRegistry = require(Modules:WaitForChild("Fish"):WaitForChild("FishRegistry"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))
local BaseManager = require(script.Parent:WaitForChild("BaseManager"))
local StealManager = require(script.Parent:WaitForChild("StealManager"))

local ProgressionManager = {}
local gameEvent = ReplicatedStorage:WaitForChild("FishRemotes"):WaitForChild("GameEvent")
local gearCooldowns = {}

function ProgressionManager.GiveOwnedTools(player)
	local data = DataManager.Get(player)
	if not data then return end
	for _, gearId in ipairs(data.OwnedGear) do
		local g = GearConfig.ById[gearId]
		if g and not player.Backpack:FindFirstChild(g.Name) and not (player.Character and player.Character:FindFirstChild(g.Name)) then
			local tool = Instance.new("Tool")
			tool.Name = g.Name
			tool.RequiresHandle = true
			tool:SetAttribute("GearId", g.Id)

			local handle = Instance.new("Part")
			handle.Name = "Handle"
			handle.Size = Vector3.new(0.8, 0.8, 3.2)
			handle.Color = g.Color or Color3.fromRGB(0, 225, 255)
			handle.Material = Enum.Material.Neon
			handle.CanCollide = false
			handle.Parent = tool
            if g.Id~="Trident" then
                local mesh=require(game.ReplicatedStorage.Modules.UI.OceanModels)(g.Id)
                handle.Transparency=1
                handle.Massless=true
                for _,p in mesh:GetChildren() do
                    p.CFrame=handle.CFrame*p.CFrame
                    local weld=Instance.new("WeldConstraint",p)
                    weld.Part0=handle
                    weld.Part1=p
                end
                mesh.Parent=tool
            end

			tool.Activated:Connect(function()
				ProgressionManager.UseGear(player, g.Id)
			end)
			tool.Parent = player.Backpack
		end
	end
end

function ProgressionManager.BuyGear(player, gearId)
	local g = GearConfig.ById[gearId]
	local data = DataManager.Get(player)
	if not g or not data then return end
	for _, owned in ipairs(data.OwnedGear) do
		if owned == gearId then
			gameEvent:FireClient(player, "Toast", "Bạn đã sở hữu " .. g.Name .. " rồi!", {100, 200, 255})
			return
		end
	end
	if data.Cash < g.Price then
		gameEvent:FireClient(player, "Toast", "Không đủ tiền mua " .. g.Name .. " ($" .. g.Price .. ")!", {220, 80, 80})
		return
	end
	data.Cash -= g.Price
	table.insert(data.OwnedGear, gearId)
	local base = BaseManager.PlayerBase[player]
	if base then
		BaseManager.UpdateBaseFloors(base, require(Modules:WaitForChild("Config"):WaitForChild("BaseConfig")).GetUnlockedFloorCount(data.Rebirths))
	end
	BaseManager.SyncPlayerTanksToData(player)
	ProgressionManager.GiveOwnedTools(player)
	gameEvent:FireClient(player, "Toast", "Đã mua trang bị: " .. g.Name .. "!", {85, 240, 145})
end

function ProgressionManager.UseGear(player, gearId)
	local g = GearConfig.ById[gearId]
	local data = DataManager.Get(player)
	if not g or not data then return end

	local owned = false
	for _, id in ipairs(data.OwnedGear) do
		if id == gearId then owned = true break end
	end
	if not owned then return end

	local now = os.clock()
	gearCooldowns[player] = gearCooldowns[player] or {}
	if gearCooldowns[player][gearId] and (now - gearCooldowns[player][gearId]) < g.Cooldown then
		return
	end
	gearCooldowns[player][gearId] = now

	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and other.Character and other.Character:FindFirstChild("HumanoidRootPart") then
			local oHrp = other.Character.HumanoidRootPart
			local oHum = other.Character:FindFirstChildOfClass("Humanoid")
			local dist = (oHrp.Position - hrp.Position).Magnitude
			if dist <= g.Range and oHum and oHum.Health > 0 then
				if StealManager.IsCarrying(other) then
					StealManager.ReturnStolenFish(other, "Bạn bị " .. player.Name .. " đánh trúng bằng " .. g.Name .. "!")
				end
				local dir = (oHrp.Position - hrp.Position).Unit
				oHrp.AssemblyLinearVelocity = Vector3.new(dir.X * g.Knockback, 22, dir.Z * g.Knockback)
				oHum.PlatformStand = true
				task.delay(g.StunTime, function()
					if oHum and oHum.Parent then oHum.PlatformStand = false end
				end)
			end
		end
	end
end

function ProgressionManager.DoRebirth(player, expectedLevel)
	local data = DataManager.Get(player)
	local base = BaseManager.PlayerBase[player]
	if not data or not base then return end

	for _,tank in base.Tanks:GetChildren() do
        local pending=BaseManager.TankState[tank]
        if pending and pending.Arrives then
            gameEvent:FireClient(player,"Toast","Chờ cá bơi về bục trước khi tái sinh.",{255,206,90})
            return
        end
    end
    local nextReq = RebirthConfig.GetNext(data.Rebirths, BaseManager.GetMaxSlots(player))
	if not nextReq then
		gameEvent:FireClient(player, "Toast", "Bạn đã đạt cấp Rebirth tối đa!", {255, 220, 75})
		return
	end
	if expectedLevel ~= nextReq.Level then return end
	if data.Cash < nextReq.CashRequired then
		gameEvent:FireClient(player, "Toast", "Chưa đủ $" .. nextReq.CashRequired .. " để Rebirth!", {220, 80, 80})
		return
	end

	local minIdx = RarityConfig.Tiers[nextReq.MinRarity].Index
	local matches = 0
	for _, tank in ipairs(base.Tanks:GetChildren()) do
		local st = BaseManager.TankState[tank]
		if st and not st.Arrives and st.FishData then
			local sp = FishRegistry.ById[st.FishData.SpeciesId]
			if sp and RarityConfig.Tiers[sp.Rarity].Index >= minIdx then
				matches += 1
			end
		end
	end
	if matches<nextReq.Count then
		gameEvent:FireClient(player, "Toast", "Cần "..nextReq.Count.." sinh vật bậc " .. nextReq.MinRarity .. " trở lên!", {220, 80, 80})
		return
	end

	data.Cash = 0
	data.Rebirths = nextReq.Level
	if data.LegacyCapacity then data.LegacyCapacity = nextReq.MaxSlots end
	for _, fish in pairs(data.HeldFish or {}) do
		fish.StoredCash = 0
	end
	for _, tank in ipairs(base.Tanks:GetChildren()) do
		local state = BaseManager.TankState[tank]
		if state then
			state.StoredCash = 0
			if state.FishData then state.FishData.StoredCash = 0 end
		end
	end
	BaseManager.SyncPlayerTanksToData(player)
	BaseManager.UpdateBaseFloors(base, nextReq.Floors)
	for _, tank in ipairs(base.Tanks:GetChildren()) do
		if BaseManager.TankState[tank] then BaseManager.UpdateTankVisual(tank) end
	end
	BaseManager.RefreshBank(base)
	gameEvent:FireClient(player, "Toast", "🌟 REBIRTH CẤP " .. data.Rebirths .. " THÀNH CÔNG! " .. nextReq.UnlockNote:gsub("\n", " • "), {255, 220, 70})
	if not game:GetService("RunService"):IsStudio() and not DataManager.Save(player) then
		warn("Rebirth save failed", player.UserId, data.Rebirths)
	end
end

function ProgressionManager.FusePair(player)
	local base = BaseManager.PlayerBase[player]
	local data = DataManager.Get(player)
	if not base or not data then return end

	-- Find 2 fish of the lowest rarity below OG to fuse into next tier
	local byTier = {}
	for _, tank in ipairs(base.Tanks:GetChildren()) do
		local st = BaseManager.TankState[tank]
		if st and not st.Arrives and st.FishData then
			local sp = FishRegistry.ById[st.FishData.SpeciesId]
			if sp then
				local rIdx = RarityConfig.Tiers[sp.Rarity].Index
				if rIdx < #RarityConfig.Order then
					byTier[rIdx] = byTier[rIdx] or {}
					table.insert(byTier[rIdx], tank)
				end
			end
		end
	end

	local chosenIdx = nil
	for idx = 1, #RarityConfig.Order - 1 do
		if byTier[idx] and #byTier[idx] >= 2 then
			chosenIdx = idx
			break
		end
	end

	if not chosenIdx then
		gameEvent:FireClient(player, "Toast", "Cần ít nhất 2 con cá cùng độ hiếm (dưới OG) trong bể để ghép!", {255, 165, 65})
		return
	end

	local t1, t2 = byTier[chosenIdx][1], byTier[chosenIdx][2]
	for _, t in ipairs({ t1, t2 }) do
		local st = BaseManager.TankState[t]
		if st and st.Visual then
			BaseManager.PlacedVisuals[st.Visual] = nil
			st.Visual:Destroy()
		end
		BaseManager.TankState[t] = nil
		BaseManager.UpdateTankVisual(t)
	end

	local nextRarity = RarityConfig.Order[chosenIdx + 1]
	local pool = FishRegistry.ByRarity[nextRarity] or FishRegistry.ByRarity["Common"]
	local newSp = pool[math.random(1, #pool)]
	local mut = require(Modules:WaitForChild("Config"):WaitForChild("MutationConfig")).Roll()
	local trait = require(Modules:WaitForChild("Config"):WaitForChild("TraitConfig")).Roll()

	BaseManager.AddFishToBase(player, {
		SpeciesId = newSp.Id,
		Mutation = mut.Name,
		Trait = trait.Name,
		StoredCash = 0,
	})
	BaseManager.SyncPlayerTanksToData(player)
	gameEvent:FireClient(player, "Toast", "🔮 FUSE THÀNH CÔNG! Nhận được " .. newSp.Name .. " [" .. nextRarity .. "]!", {185, 115, 255})
end

return ProgressionManager
