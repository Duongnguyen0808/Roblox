local Tide=require(script.Parent:WaitForChild("TideEvents"))
local Carry=require(script.Parent.CarryFish)
local Swim=require(game.ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Config"):WaitForChild("SwimConfig"))
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local RarityConfig = require(Modules:WaitForChild("Config"):WaitForChild("RarityConfig"))
local FishRegistry = require(Modules:WaitForChild("Fish"):WaitForChild("FishRegistry"))
local MutationConfig = require(Modules:WaitForChild("Config"):WaitForChild("MutationConfig"))
local TraitConfig = require(Modules:WaitForChild("Config"):WaitForChild("TraitConfig"))
local FishModelBuilder = require(Modules:WaitForChild("Fish"):WaitForChild("FishModelBuilder"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))
local BaseManager = require(script.Parent:WaitForChild("BaseManager"))

local FishStreamManager = {}
FishStreamManager.Active = {}
local entryZ,exitZ=-143,144
FishStreamManager.Interval=4.2
-- Reserve two slots for the opening pair. Admin drops never consume the natural quota.
FishStreamManager.Capacity=math.ceil((exitZ-entryZ)/(Swim.StreamSpeed*FishStreamManager.Interval))+2
function FishStreamManager.CanSpawn()
 local count=0
 for _,rec in FishStreamManager.Active do
  if not rec.Manual and not rec.Done and rec.Model.Parent then count+=1 end
 end
 return count<FishStreamManager.Capacity
end
FishStreamManager.NextGuaranteedAt = os.clock() + 25 -- First rare entrance 25s after start, then every 75s
FishStreamManager.PityCount = 0
local nextTitan=os.clock()+RarityConfig.TitanFirst

local world = Workspace:WaitForChild("StealAFishWorld")
local gameEvent = ReplicatedStorage:WaitForChild("FishRemotes"):WaitForChild("GameEvent")

local function rollGuaranteedRare()
	FishStreamManager.PityCount += 1
	if FishStreamManager.PityCount % 4 == 0 then
		local r = math.random()
		if r < 0.12 then return "OG"
		elseif r < 0.35 then return "Secret"
		elseif r < 0.65 then return "Sea God"
		else return "Mythic" end
	else
		local r = math.random()
		if r < 0.08 then return "Sea God"
		elseif r < 0.35 then return "Mythic"
		else return "Legendary" end
	end
end

local function rollRarity()
	local total = 0
	for _, name in ipairs(RarityConfig.Order) do
		total += RarityConfig.Tiers[name].Weight
	end
	local r = math.random() * total
	local acc = 0
	for _, name in ipairs(RarityConfig.Order) do
		acc += RarityConfig.Tiers[name].Weight
		if r <= acc then return name end
	end
	return "Common"
end

function FishStreamManager.SpawnOne(forcedRarity,selected,mutation)
	local rName = forcedRarity
	if not rName and os.clock()>=nextTitan then
		rName="Titan"
		nextTitan=os.clock()+RarityConfig.TitanInterval
	end
	if not rName then
		if os.clock() >= FishStreamManager.NextGuaranteedAt then
			rName = rollGuaranteedRare()
			FishStreamManager.NextGuaranteedAt = os.clock() + 75
		else
			rName = rollRarity()
		end
	end
	local remaining = FishStreamManager.NextGuaranteedAt - os.clock()
	local sale = (Workspace:GetAttribute("ReefCountdown") or 0) > 0 and remaining > 0 and remaining <= 20
	local rawPool = FishRegistry.ByRarity[rName] or FishRegistry.ByRarity["Common"]
	local pool=rawPool
 local species = selected or pool[math.random(1, #pool)]
	local regEntry = FishRegistry.Get(species.Id)
	local mut = mutation and MutationConfig.Resolve(mutation) or MutationConfig.Roll(not forcedRarity and Tide.Refresh() or nil)
	local trait = TraitConfig.Roll()
	local rarityInfo = RarityConfig.Tiers[species.Rarity]

	local isRarePlus = (rarityInfo.Index >= 4)
	local riverLen = species.Length*(trait.Name=="Khổng Lồ" and Swim.GiantScale or 1)
	local xPos = isRarePlus and math.random(-3, 3) or math.random(-7, 7)
	local yPos = 1.75 + riverLen*.41
	local zPos = entryZ
	if rName=="Titan" then xPos=0 yPos=1.75+riverLen*.41 zPos=-135 end
	local model = FishModelBuilder.Build(species, mut.Name, trait.Name, Vector3.new(xPos, yPos, zPos), 1.0)
	model.Name = "StreamFish_" .. species.Id
	model:SetAttribute("FishState","Spawn")
	model:SetAttribute("RiverOrigin",Vector3.new(xPos,yPos,zPos))
 model:SetAttribute("RiverSpeed",regEntry.SwimSpeed)
 model.Parent = world

	local price = sale and math.floor(species.Price * .75) or species.Price
	local root = model.PrimaryPart
	local estIncome = math.max(1, math.floor(species.Income * mut.Multiplier * trait.Multiplier))
	local mutPrefix = ((mut.Name ~= "Normal") and (mut.Icons.." ") or "")

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(isRarePlus and 210 or 165,57)
	bb.StudsOffset = Vector3.new(0, 1.85 + riverLen*.47, 0)
	bb.MaxDistance = isRarePlus and 85 or 48
	bb.LightInfluence = 0
	local rgb = Color3.fromHex
	local accent = rarityInfo.Color
	local function line(name,y,h,value,color)
		local l=Instance.new("TextLabel")
		l.Name=name
		l.BackgroundTransparency=1
		l.Size=UDim2.new(1,0,0,h)
		l.Position=UDim2.fromOffset(0,y+((name~='Mutation' and mut.Name~='Normal') and 24 or 0))
		l.Text=value
		l.TextColor3=color
		l.Font=Enum.Font.FredokaOne
		l.TextScaled=true
		local stroke=Instance.new("UIStroke",l)
		stroke.Thickness=2.2
		stroke.Color=rgb("170E28")
		l.Parent=bb
		return l
	end
	local function short(n)
		if n>=1000000 then return string.format("%.2fM",n/1e6) end
		if n>=10000 then return string.format("%.1fK",n/1e3) end
		return tostring(n)
	end
	if mut.Name~="Normal" then
  bb.Size+=UDim2.fromOffset(0,24)
  bb.StudsOffset+=Vector3.yAxis*.33
  local icons=line("Mutation",0,23,mut.Icons,rgb("FFFFFF"))
  icons.Font=Enum.Font.GothamBold
  icons.UIStroke.Thickness=1.1
 end
 local lbl=line("Species",0,21,species.Name,accent)
	local earn=line("Income",21,18,"+$"..short(estIncome).."/s",rgb("FBF771"))
	local costLabel=line("Price",39,18,"$"..short(price)..(sale and "  (−25%)" or ""),rgb("70FF80"))
	bb.Enabled=false bb.Parent=root

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Mua Cá ($" .. price .. ")"
	prompt.ObjectText = mutPrefix .. species.Name
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = math.clamp(14 + riverLen * 0.65, 14, 34)
	if rName=="Titan" then
		prompt.KeyboardKeyCode=Enum.KeyCode.Q
		prompt.GamepadKeyCode=Enum.KeyCode.ButtonY
		prompt.Exclusivity=Enum.ProximityPromptExclusivity.OnePerButton
		prompt.UIOffset=Vector2.new(0,-58)
		prompt.ClickablePrompt=true
	end
	local hit=Instance.new("Attachment",root)
    hit.Name="Interact"
    hit.Position=Vector3.new(0,-math.max(0,yPos-3.6),0)
    prompt.UIOffset=Vector2.new(0,72)
    prompt.Parent=hit

	local rec = {
		Model = model,
		Label = lbl,
		Prompt = prompt,
		Species = species,
		Manual = forcedRarity~=nil,
        Mutation = mut.Name,
		Trait = trait.Name,
		CurrentPrice = price,
		EstIncome = estIncome,
		Owner = nil,
		TargetPos = nil,
		Pos = Vector3.new(xPos, yPos, zPos),
		Speed = regEntry.SwimSpeed,
		ReturnSpeed = regEntry and regEntry.ReturnSpeed or FishRegistry.ReturnSwimSpeed,
		SpawnedAt = os.clock(),
		IsRareEntrance = isRarePlus,
		Done = false,
	}
	table.insert(FishStreamManager.Active, rec)

	if rarityInfo.Announce then
		gameEvent:FireAllClients("SpecialSpawn", species.Rarity, mutPrefix .. species.Name, species.Id, Vector3.new(xPos, yPos, zPos), estIncome)
	end

	prompt.Triggered:Connect(function(player)
		if rec.Done or not prompt.Enabled then return end
		local data = DataManager.Get(player)
		if not data then return end
		if Carry.Pending(player) or player:GetAttribute("StealingTank") then
            gameEvent:FireClient(player,"Toast","Mang cá đang cầm về nhà trước!",{255,185,80})
            return
        end
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not root or (root.Position-hit.WorldPosition).Magnitude>prompt.MaxActivationDistance+2 then return end
        local cost = rec.CurrentPrice
		if data.Cash < cost then
			gameEvent:FireClient(player, "OpenRobuxCoins", cost - data.Cash, species.Name)
			return
		end

		local fd={SpeciesId=species.Id,Mutation=rec.Mutation,Trait=rec.Trait,StoredCash=0}
        rec.Done=true
        local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health<=0 then rec.Done=false return end
        if not Carry.Begin(player,fd,cost) then rec.Done=false return end
        prompt.Enabled=false
        rec.Model:Destroy()
	end)
end

local lastTimerUpdate = -1
function FishStreamManager.Step(dt, elapsed)
	local now = os.clock()
	if now - lastTimerUpdate >= 1 then
		lastTimerUpdate = now
        Tide.Refresh()
		Workspace:SetAttribute("TitanIn", math.max(0,math.ceil(nextTitan-now)))
		Workspace:SetAttribute("ReefCountdown", math.max(0, math.ceil(FishStreamManager.NextGuaranteedAt - now)))
	end
	for i = #FishStreamManager.Active, 1, -1 do
		local rec = FishStreamManager.Active[i]
		if rec.Done or not rec.Model.Parent then
			table.remove(FishStreamManager.Active, i)
		else
			if rec.Model:GetAttribute("FishState")=="Spawn" and now-rec.SpawnedAt>.6 then rec.Model:SetAttribute("FishState","Swimming") end
            if rec.Pos.Z>142.7 and rec.Model:GetAttribute("FishState")~="Despawn" then
                rec.Prompt.Enabled=false rec.Model:SetAttribute("FishState","Despawn")
            end
            local age=Workspace:GetServerTimeNow()-rec.Model:GetAttribute("BornAt")
 rec.Pos=rec.Model:GetAttribute("RiverOrigin")+Vector3.zAxis*(rec.Speed*age)
			if rec.Pos.Z >= exitZ then
				rec.Done = true
				rec.Model:Destroy()
				table.remove(FishStreamManager.Active, i)
			else
				
				local pos=rec.Pos+Vector3.new(.8*math.sin(age*1.2),0,0)
                rec.Model:PivotTo(CFrame.lookAt(pos,pos+Vector3.new(.96*math.cos(age*1.2),0,rec.Speed)))
			end
		end
	end
end

return FishStreamManager
