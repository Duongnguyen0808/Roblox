local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local FishConfig = require(Modules:WaitForChild("FishConfig"))
local FishModelBuilder = require(Modules:WaitForChild("FishModelBuilder"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))
local BaseManager = require(script.Parent:WaitForChild("BaseManager"))

local StealManager = {}
StealManager.ActiveSteals = {}

local gameEvent = ReplicatedStorage:WaitForChild("FishRemotes"):WaitForChild("GameEvent")

function StealManager.IsCarrying(player)
	return StealManager.ActiveSteals[player] ~= nil
end

function StealManager.StartSteal(thief, tankPart)
	if StealManager.ActiveSteals[thief] then
		gameEvent:FireClient(thief, "Toast", "Bạn đang ôm cá trộm rồi! Hãy chạy về căn cứ!", {255, 150, 60})
		return
	end
	local st = BaseManager.TankState[tankPart]
	if not st or not st.FishData then return end

	local owner = st.Owner
	if not owner or owner == thief then return end

	local base = tankPart.Parent.Parent
	if base:GetAttribute("ShieldActive") then
		gameEvent:FireClient(thief, "Toast", "Căn cứ này đang bật Hàng Rào Bảo Vệ!", {220, 80, 80})
		return
	end
	if not BaseManager.FindEmptyTank(thief) then
		gameEvent:FireClient(thief, "Toast", "Căn cứ của bạn hết bể trống để chứa cá trộm!", {220, 80, 80})
		return
	end

	local fishData = st.FishData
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
		local species = FishConfig.ById[fishData.SpeciesId]
		bubbleModel = FishModelBuilder.Build(species, fishData.Mutation, fishData.Trait, hrp.Position + Vector3.new(0, 4.4, 0), 0.72)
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

	StealManager.ActiveSteals[thief] = {
		OriginalOwner = owner,
		OriginalTank = tankPart,
		FishData = fishData,
		BubblePart = bubbleModel,
	}

	gameEvent:FireClient(thief, "Toast", "Đang trộm cá! Chạy về Khu Tiếp Nhận ở căn cứ của bạn!", {255, 200, 60})
	gameEvent:FireClient(owner, "Toast", "⚠️ BÁO ĐỘNG: " .. thief.Name .. " đang trộm cá của bạn! Đuổi đánh ngay!", {255, 65, 95})
end

function StealManager.ReturnStolenFish(thief, reason)
	local info = StealManager.ActiveSteals[thief]
	if not info then return end
	StealManager.ActiveSteals[thief] = nil

	if info.BubblePart and info.BubblePart.Parent then
		info.BubblePart:Destroy()
	end
	local hum = thief.Character and thief.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = 16 end

	if info.OriginalOwner and info.OriginalOwner.Parent then
		BaseManager.AddFishToBase(info.OriginalOwner, info.FishData, info.OriginalTank:GetAttribute("Slot"))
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

	if info.BubblePart and info.BubblePart.Parent then
		info.BubblePart:Destroy()
	end
	local hum = thief.Character and thief.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = 16 end

	local ok = BaseManager.AddFishToBase(thief, info.FishData)
	if ok then
		local data = DataManager.Get(thief)
		if data then data.Steals += 1 end
		BaseManager.SyncPlayerTanksToData(thief)
		gameEvent:FireClient(thief, "Toast", "🎉 Trộm cá thành công! Đã đưa vào bể của bạn!", {85, 250, 150})
	else
		if info.OriginalOwner and info.OriginalOwner.Parent then
			BaseManager.AddFishToBase(info.OriginalOwner, info.FishData, info.OriginalTank:GetAttribute("Slot"))
		end
	end
end

return StealManager
