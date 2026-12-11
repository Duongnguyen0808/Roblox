local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local GraphicsSettings = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("GraphicsSettings"))
local camera = Workspace.CurrentCamera

-- Day/Night Cycle & Lighthouse configuration
local CYCLE_DURATION_SEC = 140 -- Full 24h cycle in 140 seconds
local START_CLOCK_TIME = 10.6
local atmos = Lighting:FindFirstChild("OceanAtmosphere")

local DAY_AMBIENT = Color3.fromRGB(112, 136, 160)
local NIGHT_AMBIENT = Color3.fromRGB(46, 62, 92)
local DAY_OUTDOOR = Color3.fromRGB(146, 172, 198)
local NIGHT_OUTDOOR = Color3.fromRGB(62, 84, 122)
local DAY_ATMOS = Color3.fromRGB(186, 224, 246)
local SUNSET_ATMOS = Color3.fromRGB(238, 172, 140)
local NIGHT_ATMOS = Color3.fromRGB(32, 52, 90)
local DAY_DECAY = Color3.fromRGB(118, 168, 212)
local SUNSET_DECAY = Color3.fromRGB(178, 102, 122)
local NIGHT_DECAY = Color3.fromRGB(18, 28, 56)
local bloomEffect = Lighting:FindFirstChild("Bloom")
local ccEffect = Lighting:FindFirstChild("ColorCorrection")

local function updateDayNightAndLights(totalTime)
	local clock = (START_CLOCK_TIME + (totalTime / CYCLE_DURATION_SEC) * 24) % 24
	Lighting.ClockTime = clock

	-- Compute smooth nightFactor (0 = bright day, 1 = night) & twilightFactor
	local nightFactor = 0
	if clock >= 17.5 and clock < 19.5 then
		nightFactor = (clock - 17.5) / 2.0
	elseif clock >= 19.5 or clock < 5.0 then
		nightFactor = 1
	elseif clock >= 5.0 and clock < 7.0 then
		nightFactor = 1 - (clock - 5.0) / 2.0
	end
	nightFactor = math.clamp(nightFactor, 0, 1)

	local twilight = math.sin(nightFactor * math.pi)
	Lighting.Brightness = 2.45 * (1 - nightFactor) + 0.52 * nightFactor
	Lighting.Ambient = DAY_AMBIENT:Lerp(NIGHT_AMBIENT, nightFactor)
	Lighting.OutdoorAmbient = DAY_OUTDOOR:Lerp(NIGHT_OUTDOOR, nightFactor)
	if bloomEffect and bloomEffect:IsA("BloomEffect") then
		bloomEffect.Intensity = 0.16 * (1 - nightFactor) + 0.13 * nightFactor
	end
	if ccEffect and ccEffect:IsA("ColorCorrectionEffect") then
		ccEffect.Brightness = 0.03 * (1 - nightFactor) + 0.01 * nightFactor
	end
	Workspace.Terrain.WaterReflectance = 0.78 * (1 - nightFactor) + 0.64 * nightFactor

	if atmos and atmos:IsA("Atmosphere") then
		local baseCol = DAY_ATMOS:Lerp(NIGHT_ATMOS, nightFactor)
		atmos.Color = baseCol:Lerp(SUNSET_ATMOS, twilight * 0.65)
		local baseDec = DAY_DECAY:Lerp(NIGHT_DECAY, nightFactor)
		atmos.Decay = baseDec:Lerp(SUNSET_DECAY, twilight * 0.65)
	end

	-- Drive all night-reactive lamps and lighthouse spotlight
	for _, light in ipairs(CollectionService:GetTagged("NightLampLight")) do
		if light:IsA("PointLight") or light:IsA("SpotLight") then
			local dB = light:GetAttribute("DayBrightness") or 0.25
			local nB = light:GetAttribute("NightBrightness") or 2.0
			light.Brightness = dB + (nB - dB) * nightFactor
		end
	end

	local rotY = totalTime * 0.6
	for _, pivot in ipairs(CollectionService:GetTagged("LighthousePivot")) do
		if pivot:IsA("BasePart") then
			pivot.CFrame = CFrame.new(pivot.Position) * CFrame.Angles(0, rotY, 0)
		end
	end
	for _, beam in ipairs(CollectionService:GetTagged("NightBeamObj")) do
		if beam:IsA("Beam") then
			beam.Enabled = (nightFactor > 0.12)
			local alphaStart = 1 - (0.55 * nightFactor)
			local alphaMid = 1 - (0.22 * nightFactor)
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, alphaStart),
				NumberSequenceKeypoint.new(0.45, alphaMid),
				NumberSequenceKeypoint.new(1, 1.0),
			})
		end
	end
end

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
	updateDayNightAndLights(elapsed)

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

	-- Swirling teleport vortex graphics on RiverPortal_North & RiverPortal_South
	for _, img in ipairs(CollectionService:GetTagged("PortalSwirlImg")) do
		if img:IsA("ImageLabel") then
			local spd = img:GetAttribute("SwirlSpeed") or 30
			img.Rotation = (elapsed * spd) % 360
		end
	end

	-- Gentle ocean wave bobbing on moored harbor boats
	for _, boat in ipairs(CollectionService:GetTagged("AnimBoat")) do
		if boat:IsA("Model") and boat.PrimaryPart then
			local baseCF = boat:GetAttribute("BaseCF")
			if typeof(baseCF) == "CFrame" then
				local phase = baseCF.Position.X * 0.08
				local bobY = math.sin(elapsed * 1.4 + phase) * 0.22
				local roll = math.sin(elapsed * 1.1 + phase) * math.rad(2.2)
				local pitch = math.cos(elapsed * 0.9 + phase) * math.rad(1.4)
				boat:PivotTo(baseCF * CFrame.new(0, bobY, 0) * CFrame.Angles(pitch, 0, roll))
			end
		end
	end
end)
