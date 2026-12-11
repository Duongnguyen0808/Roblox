local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local remotes = ReplicatedStorage:WaitForChild("FishRemotes")
local gameEvent = remotes:WaitForChild("GameEvent")

local trackedFish = {} -- [model] = { Profile, Joints, BaseC0, BlendAmp }
local coinPool = {} -- Object pool for Collect Money coins

local function getPooledCoin()
	for _, c in ipairs(coinPool) do
		if not c:GetAttribute("InUse") then
			c:SetAttribute("InUse", true)
			return c
		end
	end
	local c = Instance.new("Part")
	c.Name = "PooledCoin"
	c.Shape = Enum.PartType.Cylinder
	c.Size = Vector3.new(0.25, 1.1, 1.1)
	c.Color = Color3.fromRGB(255, 215, 50)
	c.Material = Enum.Material.Neon
	c.Anchored = true
	c.CanCollide = false
	c.Massless = true
	c:SetAttribute("InUse", true)
	table.insert(coinPool, c)
	return c
end

local function registerFish(model)
	if not model:IsA("Model") or trackedFish[model] then return end
	local profile = model:GetAttribute("AnimProfile")
	if not profile then return end

	local joints = {}
	local baseC0 = {}
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("Motor6D") then
			table.insert(joints, desc)
			baseC0[desc] = desc.C0
		end
	end
	trackedFish[model] = {
		Profile = profile,
		Joints = joints,
		BaseC0 = baseC0,
		BlendAmp = 1.0,
	}
	model.AncestryChanged:Connect(function(_, parent)
		if not parent then
			trackedFish[model] = nil
		end
	end)
end

local world = Workspace:WaitForChild("StealAFishWorld")
for _, desc in ipairs(world:GetDescendants()) do
	if desc:IsA("Model") and desc:GetAttribute("AnimProfile") then
		registerFish(desc)
	end
end
world.DescendantAdded:Connect(function(desc)
	if desc:IsA("Model") and desc:GetAttribute("AnimProfile") then
		registerFish(desc)
	end
end)

-- Also track stolen fish attached to player characters
Workspace.DescendantAdded:Connect(function(desc)
	if desc:IsA("Model") and desc.Name == "StolenFishBubble" then
		registerFish(desc)
	end
end)

-- Collect Money Animation (Object Pooled Coins flying to Player)
gameEvent.OnClientEvent:Connect(function(kind, amount, originPos)
	if kind == "CollectCash" and typeof(originPos) == "Vector3" then
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		for i = 1, 5 do
			local coin = getPooledCoin()
			coin.Position = originPos + Vector3.new(math.random(-2, 2), 2 + i * 0.3, math.random(-2, 2))
			coin.Parent = Workspace
			local tw = TweenService:Create(coin, TweenInfo.new(0.45 + i * 0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = hrp.Position + Vector3.new(0, 1.5, 0),
			})
			tw:Play()
			tw.Completed:Connect(function()
				coin.Parent = nil
				coin:SetAttribute("InUse", false)
			end)
		end
	end
end)

local elapsed = 0
RunService.RenderStepped:Connect(function(dt)
	elapsed += dt
	local camPos = camera and camera.CFrame.Position or Vector3.zero

	for model, info in pairs(trackedFish) do
		local root = model.PrimaryPart
		if not root then continue end

		local dist = (root.Position - camPos).Magnitude
		-- Performance LOD: disable particles beyond 95 studs, skip joint updates beyond 140 studs
		local mutVfx = root:FindFirstChild("MutationVFX")
		if mutVfx and mutVfx:IsA("ParticleEmitter") then
			mutVfx.Enabled = (dist < 95)
		end
		if dist > 140 then continue end

		-- Rainbow Mutation Color Cycling
		if model:GetAttribute("Mutation") == "Rainbow" then
			root.Color = Color3.fromHSV((elapsed * 0.35) % 1, 0.85, 1)
		end

		local state = model:GetAttribute("FishState") or "Swimming"
		local targetAmp = (state == "Idle") and 0.65 or ((state == "Stolen") and 1.35 or 1.0)
		local freq = (state == "Idle") and 2.2 or ((state == "Stolen") and 6.5 or 3.0)
		info.BlendAmp += (targetAmp - info.BlendAmp) * math.min(1, dt * 6)

		local profile = info.Profile
		for idx, j in ipairs(info.Joints) do
			local c0 = info.BaseC0[j]
			if not c0 then continue end
			local pName = j.Part1 and j.Part1.Name or ""

			if profile == "Whale" then
				-- Vertical tail fluke motion
				if string.find(pName, "Spine") or pName == "Tail" then
					local ang = math.sin(elapsed * freq - idx * 0.6) * math.rad(14) * info.BlendAmp
					j.C0 = c0 * CFrame.Angles(ang, 0, 0)
				elseif string.find(pName, "Fin_") then
					local flap = math.sin(elapsed * freq * 0.7) * math.rad(12) * info.BlendAmp
					j.C0 = c0 * CFrame.Angles(0, 0, flap)
				end
			elseif profile == "Ray" then
				-- Wing flap
				if pName == "Wing_L" then
					j.C0 = c0 * CFrame.Angles(0, 0, math.sin(elapsed * freq) * math.rad(24) * info.BlendAmp)
				elseif pName == "Wing_R" then
					j.C0 = c0 * CFrame.Angles(0, 0, -math.sin(elapsed * freq) * math.rad(24) * info.BlendAmp)
				end
			elseif profile == "Octopus" then
				-- 8 independent tentacle curls
				if string.find(pName, "Tentacle") then
					local phase = idx * 0.85
					j.C0 = c0 * CFrame.Angles(math.sin(elapsed * freq + phase) * math.rad(20) * info.BlendAmp, 0, math.cos(elapsed * freq + phase) * math.rad(16) * info.BlendAmp)
				end
			elseif profile == "SeaSerpent" then
				-- Full-body traveling sine wave (Leviathan / Serpents)
				if string.find(pName, "Spine") or pName == "Tail" then
					local ang = math.sin(elapsed * freq - idx * 0.75) * math.rad(18) * info.BlendAmp
					j.C0 = c0 * CFrame.Angles(0, ang, 0)
				end
			else
				-- SmallFish / LargeFish / Shark: side-to-side tail sweep + jaw snap
				if string.find(pName, "Spine") or pName == "Tail" then
					local ang = math.sin(elapsed * freq - idx * 0.65) * math.rad(18) * info.BlendAmp
					j.C0 = c0 * CFrame.Angles(0, ang, 0)
				elseif pName == "Jaw" then
					local snap = math.max(0, math.sin(elapsed * 2.2)) * math.rad(14)
					j.C0 = c0 * CFrame.Angles(snap, 0, 0)
				end
			end
		end
	end
end)
