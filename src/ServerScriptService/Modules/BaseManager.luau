local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local BaseConfig = require(Modules:WaitForChild("BaseConfig"))
local FishConfig = require(Modules:WaitForChild("FishConfig"))
local RarityConfig = require(Modules:WaitForChild("RarityConfig"))
local MutationConfig = require(Modules:WaitForChild("MutationConfig"))
local TraitConfig = require(Modules:WaitForChild("TraitConfig"))
local RebirthConfig = require(Modules:WaitForChild("RebirthConfig"))
local FishModelBuilder = require(Modules:WaitForChild("FishModelBuilder"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))

local BaseManager = {}
BaseManager.BaseOwners = {}
BaseManager.PlayerBase = {}
BaseManager.TankState = {}
BaseManager.PlacedVisuals = {}

local world = Workspace:WaitForChild("StealAFishWorld")
local basesFolder = world:WaitForChild("Bases")
local lockedStorage = ServerStorage:WaitForChild("LockedBaseFloors")

function BaseManager.GetBaseById(id)
	return basesFolder:FindFirstChild("Base_" .. tostring(id))
end

function BaseManager.GetMaxSlots(player)
	local data = DataManager.Get(player)
	local reb = data and data.Rebirths or 0
	return BaseConfig.GetMaxSlots(reb)
end

function BaseManager.UpdateBaseFloors(base, unlockedFloors)
	local baseId = base:GetAttribute("BaseId")
	local floorsFolder = base:FindFirstChild("Floors")
	local lockedFolder = lockedStorage:FindFirstChild("Base_" .. tostring(baseId))
	if not floorsFolder or not lockedFolder then return end

	base:SetAttribute("UnlockedFloors", unlockedFloors)
	for f = 0, BaseConfig.TotalFloors - 1 do
		local fname = "Floor_" .. f
		local shouldShow = (f < unlockedFloors)
		local inBase = floorsFolder:FindFirstChild(fname)
		local inLocked = lockedFolder:FindFirstChild(fname)
		if shouldShow and inLocked then
			inLocked.Parent = floorsFolder
		elseif (not shouldShow) and inBase and f > 0 then
			inBase.Parent = lockedFolder
		end
	end

	-- Resize ShieldGate to cover all unlocked floors
	local gate = base:FindFirstChild("ShieldGate")
	if gate then
		local h = unlockedFloors * BaseConfig.FloorHeight
		gate.Size = Vector3.new(gate.Size.X, h, gate.Size.Z)
		gate:SetAttribute("ClosedY", h * 0.5 + 0.5)
		gate:SetAttribute("OpenY", h + 14)
		if gate:GetAttribute("Active") then
			gate.Position = Vector3.new(gate.Position.X, gate:GetAttribute("ClosedY"), gate.Position.Z)
		else
			gate.Position = Vector3.new(gate.Position.X, gate:GetAttribute("OpenY"), gate.Position.Z)
		end
	end

	-- Show/hide tanks belonging to unlocked floors
	local maxSlots = unlockedFloors * BaseConfig.SlotsPerFloor
	for _, tank in ipairs(base.Tanks:GetChildren()) do
		local slot = tank:GetAttribute("Slot") or 1
		local unlocked = (slot <= maxSlots)
		tank.Transparency = unlocked and 0 or 1
		tank.CanCollide = unlocked
		tank.CanQuery = unlocked
		tank.TankPrompt.Enabled = unlocked
		tank.CollectPad.CollectPrompt.Enabled = unlocked
		tank.TankBillboard.Enabled = unlocked
		tank.CollectPad.CanTouch = unlocked
		for _, child in ipairs(tank:GetChildren()) do
			if child:IsA("BasePart") then
				child.CanQuery = unlocked
				if child.Name == "TankGlass" then
					child.Transparency = unlocked and 0.68 or 1
				elseif child.Name == "CollectPad" then
					child.Transparency = unlocked and 0 or 1
					local g = child:FindFirstChild("Glow")
					if g then
						g.Transparency = unlocked and 0.2 or 1
						g.CanQuery = unlocked
					end
				else
					child.Transparency = unlocked and 0 or 1
				end
			elseif child:IsA("ParticleEmitter") then
				child.Enabled = unlocked
			end
		end
	end
end

function BaseManager.CalcFishIncome(player, fishData)
	local species = FishConfig.ById[fishData.SpeciesId]
	if not species then return 1 end
	local mut = MutationConfig.ByName[fishData.Mutation or "Normal"] or MutationConfig.List[1]
	local tr = TraitConfig.ByName[fishData.Trait or "None"] or TraitConfig.List[1]
	local data = DataManager.Get(player)
	local rebBonus = RebirthConfig.GetBonuses(data and data.Rebirths or 0)
	return math.max(1, math.floor(species.Income * mut.Multiplier * tr.Multiplier * rebBonus.IncomeMultiplier))
end

function BaseManager.UpdateTankVisual(tankPart)
	local state = BaseManager.TankState[tankPart]
	local lbl = tankPart.TankBillboard.Label
	local base = tankPart.Parent.Parent
	local ownerId = base:GetAttribute("OwnerUserId") or 0
	local owner = ownerId > 0 and Players:GetPlayerByUserId(ownerId) or nil

	if not owner or not state or not state.FishData then
		if state and state.Visual then
			BaseManager.PlacedVisuals[state.Visual] = nil
			state.Visual:Destroy()
		end
		BaseManager.TankState[tankPart] = nil
		lbl.Text = "Bể Trống"
		lbl.TextColor3 = Color3.fromRGB(190, 210, 230)
		if tankPart:FindFirstChild("TankPrompt") then
			tankPart.TankPrompt.ActionText = "Đặt Cá Vào Bể"
			tankPart.TankPrompt.ObjectText = "Bể Trống"
		end
		return
	end

	local fd = state.FishData
	local species = FishConfig.ById[fd.SpeciesId]
	local rarityInfo = RarityConfig.Tiers[species.Rarity]
	local inc = BaseManager.CalcFishIncome(owner, fd)

	if not state.Visual or not state.Visual.Parent then
		local fPos = tankPart.Position + Vector3.new(0, 2.7, 0)
		local spScale = species.Scale or 1
		local tankScale = math.min(0.85, 1.35 / math.max(0.85, spScale ^ 0.72))
		local vis = FishModelBuilder.Build(species, fd.Mutation, fd.Trait, fPos, tankScale)
		vis.Name = "TankFishVisual"
		vis:SetAttribute("FishState", "Idle")
		vis.Parent = tankPart
		state.Visual = vis
		BaseManager.PlacedVisuals[vis] = fPos
	end

	local mutTag = (fd.Mutation and fd.Mutation ~= "Normal") and ("[" .. fd.Mutation .. "] ") or ""
	lbl.Text = string.format("%s%s\n+%d$/s • Kho: $%d", mutTag, species.Name, inc, math.floor(state.StoredCash))
	lbl.TextColor3 = rarityInfo.Color
	if tankPart:FindFirstChild("TankPrompt") then
		tankPart.TankPrompt.ActionText = "Cầm Cá / Trộm"
		tankPart.TankPrompt.ObjectText = mutTag .. species.Name
	end
end

function BaseManager.SyncPlayerTanksToData(player)
	local data = DataManager.Get(player)
	local base = BaseManager.PlayerBase[player]
	if not data or not base then return end

	local tanksList = {}
	local totalInc = 0
	local count = 0
	for _, tank in ipairs(base.Tanks:GetChildren()) do
		local st = BaseManager.TankState[tank]
		if st and st.FishData then
			count += 1
			totalInc += BaseManager.CalcFishIncome(player, st.FishData)
			table.insert(tanksList, {
				Slot = tank:GetAttribute("Slot"),
				SpeciesId = st.FishData.SpeciesId,
				Mutation = st.FishData.Mutation,
				Trait = st.FishData.Trait,
				StoredCash = math.floor(st.StoredCash),
			})
		end
	end
	data.Tanks = tanksList
	player:SetAttribute("FishCount", count)
	player:SetAttribute("MaxSlots", BaseManager.GetMaxSlots(player))

	local ls = player:FindFirstChild("leaderstats")
	if ls then
		ls.Income.Value = totalInc
		ls.Cash.Value = math.floor(data.Cash)
		ls.Rebirths.Value = data.Rebirths
		ls.Steals.Value = data.Steals
	end
end

function BaseManager.RecordIndex(player, fishData)
	local data = DataManager.Get(player)
	if not data then return end
	local inc = BaseManager.CalcFishIncome(player, fishData)
	local prev = data.FishIndex[fishData.SpeciesId]
	if not prev or inc > (prev.BestIncome or 0) then
		data.FishIndex[fishData.SpeciesId] = {
			BestMutation = fishData.Mutation or "Normal",
			BestIncome = inc,
		}
	end
end

function BaseManager.FindEmptyTank(player)
	local base = BaseManager.PlayerBase[player]
	if not base then return nil end
	local maxSlots = BaseManager.GetMaxSlots(player)
	for slot = 1, maxSlots do
		local tank = base.Tanks:FindFirstChild("Tank_" .. slot)
		if tank and not BaseManager.TankState[tank] then
			return tank
		end
	end
	return nil
end

function BaseManager.AddFishToBase(player, fishData, preferredSlot)
	local base = BaseManager.PlayerBase[player]
	if not base then return false end
	local tank = nil
	if preferredSlot then
		local cand = base.Tanks:FindFirstChild("Tank_" .. tostring(preferredSlot))
		if cand and not BaseManager.TankState[cand] and preferredSlot <= BaseManager.GetMaxSlots(player) then
			tank = cand
		end
	end
	if not tank then
		tank = BaseManager.FindEmptyTank(player)
	end
	if not tank then return false end

	BaseManager.TankState[tank] = {
		Owner = player,
		Slot = tank:GetAttribute("Slot"),
		FishData = {
			SpeciesId = fishData.SpeciesId,
			Mutation = fishData.Mutation or "Normal",
			Trait = fishData.Trait or "None",
		},
		StoredCash = fishData.StoredCash or 0,
		Visual = nil,
	}
	BaseManager.RecordIndex(player, fishData)
	BaseManager.UpdateTankVisual(tank)
	BaseManager.SyncPlayerTanksToData(player)
	return true
end

function BaseManager.AssignBase(player)
	local assignedId = 0
	for i = 1, 6 do
		if BaseManager.BaseOwners[i] == nil then
			BaseManager.BaseOwners[i] = player
			assignedId = i
			break
		end
	end
	player:SetAttribute("BaseId", assignedId)
	if assignedId == 0 then return nil end

	local base = BaseManager.GetBaseById(assignedId)
	BaseManager.PlayerBase[player] = base
	base:SetAttribute("OwnerUserId", player.UserId)
	base:SetAttribute("ShieldActive", false)
	base:SetAttribute("ShieldEndsAt", 0)
	base.SignPost.OwnerSurface.Label.Text = "CĂN CỨ #" .. assignedId .. " • " .. player.Name
	base.SignPost.OwnerSurface.Label.TextColor3 = Color3.fromRGB(95, 255, 160)

	local data = DataManager.Get(player)
	local unlockedFloors = BaseConfig.GetUnlockedFloorCount(data and data.Rebirths or 0)
	BaseManager.UpdateBaseFloors(base, unlockedFloors)

	if data and data.Tanks then
		for _, saved in ipairs(data.Tanks) do
			if FishConfig.ById[saved.SpeciesId] then
				BaseManager.AddFishToBase(player, saved, saved.Slot)
			end
		end
	end
	BaseManager.SyncPlayerTanksToData(player)
	return base
end

function BaseManager.ReleaseBase(player)
	local base = BaseManager.PlayerBase[player]
	if not base then return end
	local id = base:GetAttribute("BaseId")
	BaseManager.BaseOwners[id] = nil
	BaseManager.PlayerBase[player] = nil
	base:SetAttribute("OwnerUserId", 0)
	base:SetAttribute("ShieldActive", false)
	base.ShieldGate:SetAttribute("Active", false)
	base.ShieldGate.Transparency = 0.92
	base.SignPost.OwnerSurface.Label.Text = "Căn cứ trống"
	base.SignPost.OwnerSurface.Label.TextColor3 = Color3.fromRGB(220, 232, 244)
	base.ShieldButton.ShieldBillboard.Label.Text = "Khiên: Mở (E)"
	BaseManager.UpdateBaseFloors(base, 1)
	for _, tank in ipairs(base.Tanks:GetChildren()) do
		BaseManager.UpdateTankVisual(tank)
	end
end

function BaseManager.TeleportToBase(player)
	local base = BaseManager.PlayerBase[player]
	if base and player.Character then
		player.Character:PivotTo(CFrame.new(base.ReceiveZone.Position + Vector3.new(0, 4, 0)))
	end
end

for _, base in ipairs(basesFolder:GetChildren()) do
	if (base:GetAttribute("OwnerUserId") or 0) == 0 then
		BaseManager.UpdateBaseFloors(base, 1)
	end
end

return BaseManager
