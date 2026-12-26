local Swim=require(game.ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Config"):WaitForChild("SwimConfig"))
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local BaseConfig = require(Modules:WaitForChild("Config"):WaitForChild("BaseConfig"))
local FishRegistry = require(Modules:WaitForChild("Fish"):WaitForChild("FishRegistry"))
local RarityConfig = require(Modules:WaitForChild("Config"):WaitForChild("RarityConfig"))
local MutationConfig = require(Modules:WaitForChild("Config"):WaitForChild("MutationConfig"))
local TraitConfig = require(Modules:WaitForChild("Config"):WaitForChild("TraitConfig"))
local RebirthConfig = require(Modules:WaitForChild("Config"):WaitForChild("RebirthConfig"))
local FishModelBuilder = require(Modules:WaitForChild("Fish"):WaitForChild("FishModelBuilder"))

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
	return math.max(BaseConfig.GetMaxSlots(reb),data and data.LegacyCapacity or 0)
end

local function standFor(tank)
	local n=tank:GetAttribute("Slot")
	local deck=tank.Parent.Parent.Floors:FindFirstChild("Floor_"..math.floor((n-1)/8))
	return deck and deck:FindFirstChild("Stand_"..n)
end
local function plaque(tank,text,color)
	local stand=standFor(tank)
	if not stand then return end
	local info=stand.Plaque.SurfaceGui.Info
	local n=tank:GetAttribute("Slot")
	local open=tank:GetAttribute("Open")
	info.Text=text or (open and ("Ô "..n.."  •  TRỐNG") or ("KHÓA  •  TÁI SINH "..(n-8)))
	info.TextColor3=color or Color3.fromHex(open and "B7EDFF" or "FFCA73")
	stand.Plaque.Transparency=open and 1 or 0 stand.Plaque.SurfaceGui.Enabled=not open
    stand.Rim.Color=color or Color3.fromHex(open and "FFAD0B" or "60667F")
end

function BaseManager.UpdateBaseFloors(base, unlockedFloors)
	local owner=BaseManager.BaseOwners[base:GetAttribute("BaseId")]
	local capacity=owner and BaseManager.GetMaxSlots(owner) or 8
	unlockedFloors=math.ceil(capacity/8)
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
		gate:SetAttribute("ClosedY", h*.5+base.Floor.Position.Y+.6)
		gate:SetAttribute("OpenY", h + 14)
		if gate:GetAttribute("Active") then
			gate.Position = Vector3.new(gate.Position.X, gate:GetAttribute("ClosedY"), gate.Position.Z)
		else
			gate.Position = Vector3.new(gate.Position.X, gate:GetAttribute("OpenY"), gate.Position.Z)
		end
	end

		for _,deck in floorsFolder:GetChildren() do
		for _,p in deck:GetDescendants() do
			if p:IsA("ProximityPrompt") and p.Name=="Lift" then
				local dest=p:GetAttribute("Target")
				p.Enabled=dest<=unlockedFloors
				if not p:GetAttribute("Bound") then
					p:SetAttribute("Bound",true)
					p.Triggered:Connect(function(plr)
						if dest>base:GetAttribute("UnlockedFloors") or not plr.Character then return end
						if (plr.Character:GetPivot().Position-p.Parent.Position).Magnitude>8 then return end
						plr.Character:PivotTo(CFrame.new(base.Floor.Position+Vector3.new(-math.sign(base.Floor.Position.X)*-21,4.6+17*(dest-1),0)))
					end)
				end
			end
		end
	end
	for _,tank in base.Tanks:GetChildren() do
		local open=tank:GetAttribute("Slot")<=capacity
		tank:SetAttribute("Open",open)
        tank.CollectPad.Transparency=open and 0 or 1
        tank.CollectPad.CanCollide=open
		tank.TankPrompt.Enabled=open
		if not BaseManager.TankState[tank] then plaque(tank) end
	end
end


function BaseManager.RefreshBank(base)
    local pad=base.Tanks.Tank_1.CollectPad
    pad.Bank.Enabled=false
    for _,t in base.Tanks:GetChildren() do
        local state=BaseManager.TankState[t]
        local tag=t.TankBillboard
        tag.Enabled=false
        if state and state.Visual then
            local cash=math.floor(state.StoredCash)
            local amount=tag:FindFirstChild("Amount")
            if not amount then
                amount=Instance.new("TextLabel")
                amount.Name="Amount"
                amount.BackgroundTransparency=1
                amount.Size=UDim2.fromScale(1,.5)
                amount.Position=UDim2.fromScale(0,.5)
                amount.Font=Enum.Font.FredokaOne amount.TextScaled=true
                amount.TextColor3=Color3.fromHex("8FFF50")
                local o=Instance.new("UIStroke",amount) o.Color=Color3.fromHex("164930") o.Thickness=2
                amount.Parent=tag
            end
            amount.Text="$"..cash
        end
    end
end

function BaseManager.CalcFishIncome(player, fishData)
	local species = FishRegistry.ById[fishData.SpeciesId]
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
	BaseManager.RefreshBank(base)
	local ownerId = base:GetAttribute("OwnerUserId") or 0
	local owner = ownerId > 0 and Players:GetPlayerByUserId(ownerId) or nil

	if not owner or not state or not state.FishData then
		if state and state.Visual then
			BaseManager.PlacedVisuals[state.Visual] = nil
			state.Visual:Destroy()
		end
		BaseManager.TankState[tankPart] = nil
		plaque(tankPart)
		lbl.Text = "Ô trống"
		lbl.TextColor3 = Color3.fromRGB(190, 210, 230)
		if tankPart:FindFirstChild("TankPrompt") then
			tankPart.TankPrompt.ActionText = "Đặt lên bục"
			tankPart.TankPrompt.ObjectText = "Bục cá"
		end
		if tankPart:FindFirstChild("SellPrompt") then
			tankPart.SellPrompt.Enabled = false
		end
		return
	end

	local fd = state.FishData
	local species = FishRegistry.ById[fd.SpeciesId]
	local rarityInfo = RarityConfig.Tiers[species.Rarity]
	local inc = BaseManager.CalcFishIncome(owner, fd)
	plaque(tankPart, species.Name.."\n+$"..inc.."/s   •   $"..math.floor(state.StoredCash),rarityInfo.Color)

	if not state.Visual or not state.Visual.Parent then
		local riverLen = species.Length
		local tankLen = 2.9+rarityInfo.Index*.54
		local tankScale = math.min(.82, tankLen / math.max(0.5, riverLen))
		local fPos = tankPart.Position + Vector3.new(0,1.1+tankLen*.23,0)
		if fd.Trait=="Khổng Lồ" then tankScale/=Swim.GiantScale end
		local vis = FishModelBuilder.Build(species, fd.Mutation, fd.Trait, fPos, tankScale)
		vis.Name = "TankFishVisual"
		if state.Origin then
            vis:SetAttribute("TripStart",state.Started)
            vis:SetAttribute("TripEnd",state.Arrives)
            vis:SetAttribute("From",state.Origin)
            vis:SetAttribute("StartLength",state.StartLength)
            vis:SetAttribute("Route",state.Route)
            vis:SetAttribute("FishState",state.Route=="ReturningToOwner" and state.Route or "Purchased")
        else
            vis:SetAttribute("FishState","Idle")
        end
		vis.Parent = tankPart
		state.Visual = vis
        local tag=tankPart.TankBillboard
        tag.AlwaysOnTop=true tag.LightInfluence=0 tag.MaxDistance=45
        tag.Size=UDim2.fromOffset(164,56)
        tag.StudsOffset=Vector3.zero
        tag.StudsOffsetWorldSpace=Vector3.new(0,fPos.Y-tankPart.Position.Y+vis:GetExtentsSize().Y*.5+1.85,0)
        lbl:ClearAllChildren()
        lbl.BackgroundTransparency=1 lbl.AnchorPoint=Vector2.zero lbl.Position=UDim2.fromScale(0,0)
        lbl.Size=UDim2.fromScale(1,.5) lbl.TextScaled=true lbl.Font=Enum.Font.FredokaOne
        local o=Instance.new("UIStroke",lbl) o.Thickness=1.8 o.Color=Color3.fromHex("674109")
        BaseManager.RefreshBank(base)
		BaseManager.PlacedVisuals[vis] = fPos
	end

	-- Add secondary Sell Prompt (F key, +50% value) for owner just like Steal a Fish
	local sellPrompt = tankPart:FindFirstChild("SellPrompt")
	if not sellPrompt then
		sellPrompt = Instance.new("ProximityPrompt")
		sellPrompt.Name = "SellPrompt"
		sellPrompt.KeyboardKeyCode = Enum.KeyCode.F
		sellPrompt.HoldDuration = 0.5
		sellPrompt.RequiresLineOfSight = false
		sellPrompt.MaxActivationDistance = 6
		sellPrompt.UIOffset = Vector2.new(0, 62)
		sellPrompt.Parent = tankPart
		sellPrompt.Triggered:Connect(function(plr)
			local stNow = BaseManager.TankState[tankPart]
			if not stNow or stNow.Arrives or not stNow.FishData or stNow.Owner ~= plr then return end
			local spNow = FishRegistry.ById[stNow.FishData.SpeciesId]
			if not spNow then return end
			local sellVal = math.max(5, math.floor((spNow.Price or 10) * 0.5) + math.floor(stNow.StoredCash or 0))
			local d = DataManager.Get(plr)
			if d then
				d.Cash += sellVal
			end
			if stNow.Visual then
				BaseManager.PlacedVisuals[stNow.Visual] = nil
				stNow.Visual:Destroy()
			end
			BaseManager.TankState[tankPart] = nil
			BaseManager.UpdateTankVisual(tankPart)
			BaseManager.SyncPlayerTanksToData(plr)
			local ge = ReplicatedStorage:FindFirstChild("FishRemotes") and ReplicatedStorage.FishRemotes:FindFirstChild("GameEvent")
			if ge then
				ge:FireClient(plr, "Toast", "Đã bán " .. spNow.Name .. " nhận +$" .. sellVal .. "!", {85, 235, 145})
			end
		end)
	end
	local sellPrice = math.max(5, math.floor((species.Price or 10) * 0.5))
	sellPrompt.ActionText = "Bán Cá (+$" .. sellPrice .. ")"
	sellPrompt.ObjectText = species.Name
	sellPrompt.Enabled = true

	local mutTag = (fd.Mutation and fd.Mutation ~= "Normal") and ("[" .. fd.Mutation .. "] ") or ""
	local mutation=MutationConfig.ByName[fd.Mutation]
 lbl.RichText=true
 local head=mutation and mutation.Name~="Normal" and string.format('<font color="#%s">%s ×%s</font>\n',mutation.Color:Lerp(Color3.new(1,1,1),.32):ToHex(),mutation.Title,mutation.Multiplier) or ""
 lbl.Text = head..species.Name.."  +"..inc.."$/s"
    lbl.TextColor3=Color3.fromHex("FFEA76")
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

function BaseManager.AddFishToBase(player, fishData, preferredSlot, origin, reason, size)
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
	-- Reserve and persist the destination immediately, including on disconnect.
    local entry=BaseManager.TankState[tank]
    if origin then
        entry.Origin=origin
        entry.Route=reason
        entry.StartLength=size
        entry.Started=workspace:GetServerTimeNow()
        entry.Arrives=entry.Started+.68+math.clamp((tank.Position-origin).Magnitude/FishRegistry.ReturnSwimSpeed,1,18)
    end
    BaseManager.RecordIndex(player, fishData)
    BaseManager.UpdateTankVisual(tank)
	BaseManager.SyncPlayerTanksToData(player)
	return true
end

function BaseManager.AssignBase(player)
	local assignedId = 0
	for i = 1, #basesFolder:GetChildren() do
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
			if FishRegistry.ById[saved.SpeciesId] then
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
		player.Character:PivotTo(CFrame.new(base:GetAttribute("HomePoint") + Vector3.new(0, 4, 0)))
	end
end

for _, base in ipairs(basesFolder:GetChildren()) do
	if (base:GetAttribute("OwnerUserId") or 0) == 0 then
		BaseManager.UpdateBaseFloors(base, 1)
		BaseManager.RefreshBank(base)
	end
end

return BaseManager
