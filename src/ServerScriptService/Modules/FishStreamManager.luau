local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local RarityConfig = require(Modules:WaitForChild("RarityConfig"))
local FishConfig = require(Modules:WaitForChild("FishConfig"))
local FishRegistry = require(Modules:WaitForChild("FishRegistry"))
local MutationConfig = require(Modules:WaitForChild("MutationConfig"))
local TraitConfig = require(Modules:WaitForChild("TraitConfig"))
local FishModelBuilder = require(Modules:WaitForChild("FishModelBuilder"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))
local BaseManager = require(script.Parent:WaitForChild("BaseManager"))

local FishStreamManager = {}
FishStreamManager.Active = {}

local world = Workspace:WaitForChild("StealAFishWorld")
local gameEvent = ReplicatedStorage:WaitForChild("FishRemotes"):WaitForChild("GameEvent")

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

function FishStreamManager.SpawnOne()
	local rName = rollRarity()
	local pool = FishConfig.ByRarity[rName] or FishConfig.ByRarity["Common"]
	local species = pool[math.random(1, #pool)]
	local regEntry = FishRegistry.Get(species.Id)
	local mut = MutationConfig.Roll()
	local trait = TraitConfig.Roll()
	local rarityInfo = RarityConfig.Tiers[species.Rarity]

	local xPos = math.random(-11, 11)
	local s = species.Scale or 1
	local yPos = 0.85 + math.min(2.6, s * 0.36) -- Float clearly above water surface, bigger rare fish sit higher
	local zPos = -145
	local model = FishModelBuilder.Build(species, mut.Name, trait.Name, Vector3.new(xPos, yPos, zPos), 1.2)
	model.Name = "StreamFish_" .. species.Id
	model:SetAttribute("FishState", "Swimming")
	model.Parent = world

	local root = model.PrimaryPart
	local estIncome = math.max(1, math.floor(species.Income * mut.Multiplier * trait.Multiplier))
	local mutPrefix = (mut.Name ~= "Normal") and ("[" .. mut.Name .. "] ") or ""

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(180, 44)
	bb.StudsOffset = Vector3.new(0, 2.2 + math.min(4.5, s * 0.65), 0)
	bb.MaxDistance = 68
	bb.Parent = root
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(14, 22, 36)
	lbl.BackgroundTransparency = 0.14
	lbl.TextColor3 = rarityInfo.Color
	lbl.Font = Enum.Font.GothamBold
	lbl.TextScaled = true
	lbl.TextWrapped = true
	lbl.Text = string.format("%s%s [%s]\nGiá: $%d • +%d$/s", mutPrefix, species.Name, species.Rarity, species.Price, estIncome)
	lbl.Parent = bb
	Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 8)
	local bbPad = Instance.new("UIPadding")
	bbPad.PaddingLeft = UDim.new(0, 8)
	bbPad.PaddingRight = UDim.new(0, 8)
	bbPad.PaddingTop = UDim.new(0, 4)
	bbPad.PaddingBottom = UDim.new(0, 4)
	bbPad.Parent = lbl
	local bbTC = Instance.new("UITextSizeConstraint")
	bbTC.MinTextSize = 8
	bbTC.MaxTextSize = 14
	bbTC.Parent = lbl
	local bbStroke = Instance.new("UIStroke")
	bbStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bbStroke.Thickness = 1.5
	bbStroke.Color = rarityInfo.Color
	bbStroke.Transparency = 0.3
	bbStroke.Parent = lbl

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Mua Cá ($" .. species.Price .. ")"
	prompt.ObjectText = mutPrefix .. species.Name
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = math.max(14, 10 + (species.Scale or 1) * 2.5)
	prompt.Parent = root

	local rec = {
		Model = model,
		Label = lbl,
		Prompt = prompt,
		Species = species,
		Mutation = mut.Name,
		Trait = trait.Name,
		CurrentPrice = species.Price,
		EstIncome = estIncome,
		Owner = nil,
		TargetPos = nil,
		Pos = Vector3.new(xPos, yPos, zPos),
		Speed = regEntry and regEntry.SwimSpeed or FishRegistry.StreamSwimSpeed,
		ReturnSpeed = regEntry and regEntry.ReturnSpeed or FishRegistry.ReturnSwimSpeed,
		Done = false,
	}
	table.insert(FishStreamManager.Active, rec)

	if rarityInfo.Announce then
		gameEvent:FireAllClients("SpecialSpawn", species.Rarity, mutPrefix .. species.Name, species.Id)
	end

	prompt.Triggered:Connect(function(player)
		if rec.Done or rec.Owner == player then return end
		local data = DataManager.Get(player)
		if not data then return end
		if not BaseManager.FindEmptyTank(player) then
			gameEvent:FireClient(player, "Toast", "Căn cứ của bạn đã hết bể trống! Hãy bán bớt hoặc Rebirth!", {220, 85, 85})
			return
		end
		local cost = rec.CurrentPrice
		if data.Cash < cost then
			gameEvent:FireClient(player, "OpenRobuxCoins", cost - data.Cash, species.Name)
			return
		end

		if rec.Owner and rec.Owner.Parent then
			local prevData = DataManager.Get(rec.Owner)
			if prevData then
				prevData.Cash += math.floor(cost / 1.5)
				BaseManager.SyncPlayerTanksToData(rec.Owner)
				gameEvent:FireClient(rec.Owner, "Toast", player.Name .. " đã trả giá cao hơn cho " .. species.Name .. "!", {255, 165, 60})
			end
		end

		data.Cash -= cost
		BaseManager.SyncPlayerTanksToData(player)

		rec.Owner = player
		rec.CurrentPrice = math.floor(cost * 1.5)
		model:SetAttribute("FishState", "ReturningToBase")
		local base = BaseManager.PlayerBase[player]
		if base then
			rec.TargetPos = base.ReceiveZone.Position + Vector3.new(0, 2.8, 0)
		end
		prompt.ActionText = "Giành Mua ($" .. rec.CurrentPrice .. ")"
		lbl.Text = string.format("%s%s -> %s\nGiành: $%d", mutPrefix, species.Name, player.Name, rec.CurrentPrice)
		gameEvent:FireClient(player, "Toast", "Đã mua " .. species.Name .. "! Cá đang bơi về căn cứ!", {80, 235, 145})
	end)
end

function FishStreamManager.Step(dt, elapsed)
	for i = #FishStreamManager.Active, 1, -1 do
		local rec = FishStreamManager.Active[i]
		if rec.Done or not rec.Model.Parent then
			table.remove(FishStreamManager.Active, i)
		elseif rec.Owner and rec.TargetPos then
			if not rec.Owner.Parent then
				rec.Done = true
				rec.Model:Destroy()
				table.remove(FishStreamManager.Active, i)
			else
				local delta = rec.TargetPos - rec.Pos
				if delta.Magnitude <= 3.5 then
					rec.Done = true
					rec.Model:Destroy()
					table.remove(FishStreamManager.Active, i)
					local ok = BaseManager.AddFishToBase(rec.Owner, {
						SpeciesId = rec.Species.Id,
						Mutation = rec.Mutation,
						Trait = rec.Trait,
						StoredCash = 0,
					})
					if not ok then
						local d = DataManager.Get(rec.Owner)
						if d then d.Cash += math.floor(rec.CurrentPrice / 1.5) end
						BaseManager.SyncPlayerTanksToData(rec.Owner)
						gameEvent:FireClient(rec.Owner, "Toast", "Bể đầy khi cá về tới nơi! Đã hoàn tiền.", {255, 160, 60})
					end
				else
					rec.Pos += delta.Unit * math.min(delta.Magnitude, rec.ReturnSpeed * dt)
					local targetCF = CFrame.lookAt(rec.Pos, rec.TargetPos)
					rec.Model:PivotTo(rec.Model:GetPivot():Lerp(targetCF, math.min(1, dt * 4.5)))
				end
			end
		else
			rec.Pos += Vector3.new(0, 0, rec.Speed * dt)
			if rec.Pos.Z >= 146 then
				rec.Done = true
				rec.Model:Destroy()
				table.remove(FishStreamManager.Active, i)
			else
				local bob = math.sin(elapsed * 2.0 + rec.Pos.Z * 0.15) * 0.22
				rec.Model:PivotTo(CFrame.new(rec.Pos.X, rec.Pos.Y + bob, rec.Pos.Z) * CFrame.Angles(0, math.pi, 0))
			end
		end
	end
end

return FishStreamManager
