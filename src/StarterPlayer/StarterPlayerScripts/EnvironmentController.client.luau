local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local GraphicsSettings = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("GraphicsSettings"))
local camera = Workspace.CurrentCamera

-- Smooth ShieldGate open/close animation
local world = Workspace:WaitForChild("StealAFishWorld")
local bases = world:WaitForChild("Bases")
for _, base in ipairs(bases:GetChildren()) do
	local gate = base:FindFirstChild("ShieldGate")
	if gate and gate:IsA("BasePart") then
		gate:GetAttributeChangedSignal("Active"):Connect(function()
			local active = (gate:GetAttribute("Active") == true)
			local targetY = active and gate:GetAttribute("ClosedY") or gate:GetAttribute("OpenY")
			if targetY then
				local tw = TweenService:Create(gate, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = Vector3.new(gate.Position.X, targetY, gate.Position.Z),
				})
				tw:Play()
			end
		end)
	end
end

local elapsed = 0
RunService.RenderStepped:Connect(function(dt)
	elapsed += dt
	local preset = GraphicsSettings.Presets[GraphicsSettings.CurrentLevel]
	if preset and not preset.EnvAnimEnabled then return end

	local camPos = camera and camera.CFrame.Position or Vector3.zero

	-- Gentle seaweed sway (LOD culled beyond 110 studs)
	for _, weed in ipairs(CollectionService:GetTagged("AnimSeaweed")) do
		if weed:IsA("BasePart") and (weed.Position - camPos).Magnitude < 110 then
			local baseCF = weed:GetAttribute("BaseCF")
			if typeof(baseCF) == "CFrame" then
				local sway = math.sin(elapsed * 1.6 + weed.Position.Z * 0.3) * math.rad(8)
				weed.CFrame = baseCF * CFrame.Angles(sway, 0, sway * 0.5)
			end
		end
	end

	-- Distant jellyfish bobbing
	for _, jelly in ipairs(CollectionService:GetTagged("AnimJellyfish")) do
		if jelly:IsA("BasePart") and (jelly.Position - camPos).Magnitude < 160 then
			local basePos = jelly:GetAttribute("BasePos")
			if typeof(basePos) == "Vector3" then
				local bob = math.sin(elapsed * 1.2 + basePos.X * 0.1) * 1.4
				jelly.Position = basePos + Vector3.new(0, bob, 0)
			end
		end
	end
end)
