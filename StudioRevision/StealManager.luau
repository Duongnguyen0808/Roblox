local Carry=require(script.Parent.CarryFish)
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local RarityConfig = require(Modules:WaitForChild("Config"):WaitForChild("RarityConfig"))
local FishRegistry = require(Modules:WaitForChild("Fish"):WaitForChild("FishRegistry"))
local FishModelBuilder = require(Modules:WaitForChild("Fish"):WaitForChild("FishModelBuilder"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))
local BaseManager = require(script.Parent:WaitForChild("BaseManager"))

local StealManager = {}
StealManager.ActiveSteals = {}

local gameEvent = ReplicatedStorage:WaitForChild("FishRemotes"):WaitForChild("GameEvent")

function StealManager.IsCarrying(player)
	return StealManager.ActiveSteals[player] ~= nil
end

function StealManager.StartSteal(thief, tankPart)
	if Carry.Pending(thief) or StealManager.ActiveSteals[thief] then
		gameEvent:FireClient(thief, "Toast", "Bạn đang ôm cá trộm rồi! Hãy chạy về căn cứ!", {255, 150, 60})
		return
	end
	local st = BaseManager.TankState[tankPart]
	if not st or st.Arrives or not st.FishData then return end

	local owner = st.Owner
	if not owner or owner == thief then return end

	local base = tankPart.Parent.Parent
	if base:GetAttribute("ShieldActive") then
		gameEvent:FireClient(thief, "Toast", "Căn cứ này đang bật Hàng Rào Bảo Vệ!", {220, 80, 80})
		return
	end
	

	local fishData = table.clone(st.FishData)
    fishData.StoredCash=st.StoredCash
	if st.Visual then
		BaseManager.PlacedVisuals[st.Visual] = nil
		st.Visual:Destroy()
	end
	BaseManager.TankState[tankPart] = nil
	BaseManager.UpdateTankVisual(tankPart)
	BaseManager.SyncPlayerTanksToData(owner)

	local char = thief.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local bubbleModel = nil
	if hrp then
		local species = FishRegistry.ById[fishData.SpeciesId]
		local rInfo = RarityConfig.Tiers[species.Rarity] or RarityConfig.Tiers["Common"]
		local stolenScale = 1
		bubbleModel = FishModelBuilder.Build(species, fishData.Mutation, fishData.Trait, hrp.Position + Vector3.new(0, 4.4, 0), stolenScale)
		bubbleModel.Name = "StolenFishBubble"
		bubbleModel:SetAttribute("FishState", "Stolen")
		local root = bubbleModel.PrimaryPart
		root.Anchored = false
		bubbleModel:PivotTo(hrp.CFrame * CFrame.new(0, 4.4, 0))
		bubbleModel.Parent = char

		local sphere = Instance.new("Part")
		sphere.Shape = Enum.PartType.Ball
		sphere.Size = Vector3.new(4.4, 4.4, 4.4)
		sphere.Color = Color3.fromRGB(110, 230, 255)
		sphere.Material = Enum.Material.ForceField
		sphere.Transparency = 0.4
		sphere.CanCollide = false
		sphere.Massless = true
		sphere.CFrame = root.CFrame
		sphere.Parent = bubbleModel
		local w0 = Instance.new("WeldConstraint")
		w0.Part0 = root
		w0.Part1 = sphere
		w0.Parent = sphere

		local w1 = Instance.new("WeldConstraint")
		w1.Part0 = hrp
		w1.Part1 = root
		w1.Parent = root
	end
	if hum then hum.WalkSpeed = 12 end

	thief:SetAttribute("StealingTank",true)
    StealManager.ActiveSteals[thief] = {
		OriginalOwner = owner,
		OriginalTank = tankPart,
		FishData = fishData,
		BubblePart = bubbleModel,
	}

	local spName = (FishRegistry.ById[fishData.SpeciesId] and FishRegistry.ById[fishData.SpeciesId].Name) or "Cá"
	gameEvent:FireClient(thief, "Toast", "Đang trộm " .. spName .. "! Chạy về Khu Tiếp Nhận ở căn cứ của bạn!", {255, 200, 60})
	gameEvent:FireClient(owner, "StealAlert", thief.Name .. " đang trộm " .. spName .. " của bạn! Đuổi đánh ngay để đòi lại!")
	gameEvent:FireClient(owner, "Toast", "⚠️ BÁO ĐỘNG: " .. thief.Name .. " đang trộm " .. spName .. " của bạn!", {255, 65, 95})
end

function StealManager.ReturnStolenFish(thief, reason)
	local info = StealManager.ActiveSteals[thief]
	if not info then return end
	StealManager.ActiveSteals[thief] = nil
    thief:SetAttribute("StealingTank",nil)

	local lostAt=info.BubblePart and info.BubblePart.Parent and info.BubblePart:GetPivot().Position
    if info.BubblePart and info.BubblePart.Parent then
		info.BubblePart:Destroy()
	end
	local hum = thief.Character and thief.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = 16 end

	if info.OriginalOwner and info.OriginalOwner.Parent then
		BaseManager.AddFishToBase(info.OriginalOwner, info.FishData, info.OriginalTank:GetAttribute("Slot"),lostAt,"ReturningToOwner",3.6)
		gameEvent:FireClient(info.OriginalOwner, "Toast", "Đã lấy lại cá từ " .. thief.Name .. "!", {85, 240, 145})
	end
	if thief.Parent then
		gameEvent:FireClient(thief, "Toast", reason or "Bạn đã bị đánh rơi cá trộm!", {220, 80, 80})
	end
end

function StealManager.CompleteSteal(thief)
	local info = StealManager.ActiveSteals[thief]
	if not info then return end
	StealManager.ActiveSteals[thief] = nil
    thief:SetAttribute("StealingTank",nil)

	local lostAt=info.BubblePart and info.BubblePart.Parent and info.BubblePart:GetPivot().Position
    if info.BubblePart and info.BubblePart.Parent then
		info.BubblePart:Destroy()
	end
	local hum = thief.Character and thief.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = 16 end

	local ok = Carry.Give(thief, info.FishData,true)
	if ok then
		local data = DataManager.Get(thief)
		if data then data.Steals += 1 end
        BaseManager.RecordIndex(thief,info.FishData)
		BaseManager.SyncPlayerTanksToData(thief)
		gameEvent:FireClient(thief, "Toast", "🎉 Trộm cá thành công! Đã cất vào túi đồ của bạn!", {85, 250, 150})
	else
		if info.OriginalOwner and info.OriginalOwner.Parent then
			BaseManager.AddFishToBase(info.OriginalOwner, info.FishData, info.OriginalTank:GetAttribute("Slot"),lostAt,"ReturningToOwner",3.6)
		end
	end
end

return StealManager
