local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local GraphicsSettings = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Config"):WaitForChild("GraphicsSettings"))
local camera = Workspace.CurrentCamera

-- Day/Night Cycle & Lighthouse configuration (preserved timing & speed)
local CYCLE_DURATION_SEC = 600 -- Full 24h cycle in 140 seconds
local START_CLOCK_TIME = 10.6
local atmos = Lighting:FindFirstChild("OceanAtmosphere")
local clouds = Workspace.Terrain:FindFirstChildOfClass("Clouds")

local DAY_AMBIENT = Color3.fromRGB(178, 174, 168)
local TWILIGHT_AMBIENT = Color3.fromRGB(128, 102, 114)
local NIGHT_AMBIENT = Color3.fromRGB(131, 140, 168)

local DAY_OUTDOOR = Color3.fromRGB(192, 201, 212)
local TWILIGHT_OUTDOOR = Color3.fromRGB(178, 134, 122)
local NIGHT_OUTDOOR = Color3.fromRGB(141, 155, 184)

local DAY_SHIFT_TOP = Color3.fromRGB(252, 244, 224)
local TWILIGHT_SHIFT_TOP = Color3.fromRGB(255, 194, 142)
local NIGHT_SHIFT_TOP = Color3.fromRGB(108, 136, 188)

local DAY_SHIFT_BOT = Color3.fromRGB(88, 128, 166)
local NIGHT_SHIFT_BOT = Color3.fromRGB(34, 52, 82)

local DAY_ATMOS = Color3.fromRGB(184, 222, 244)
local SUNSET_ATMOS = Color3.fromRGB(246, 178, 138)
local NIGHT_ATMOS = Color3.fromRGB(34, 54, 94)

local DAY_DECAY = Color3.fromRGB(116, 166, 210)
local SUNSET_DECAY = Color3.fromRGB(192, 108, 118)
local NIGHT_DECAY = Color3.fromRGB(18, 30, 60)

local DAY_CLOUD = Color3.fromRGB(244, 245, 246)
local SUNSET_CLOUD = Color3.fromRGB(252, 204, 168)
local NIGHT_CLOUD = Color3.fromRGB(106, 130, 170)

local bloomEffect = Lighting:FindFirstChild("Bloom")
local ccEffect = Lighting:FindFirstChild("ColorCorrection")
local sunRaysEffect = Lighting:FindFirstChild("SunRays")

local function updateDayNightAndLights(totalTime)
	local clock = (START_CLOCK_TIME + (totalTime / CYCLE_DURATION_SEC) * 24) % 24
	Lighting.ClockTime = clock
    Lighting.ExposureCompensation=.12

	-- Compute smooth nightFactor (0 = bright day, 1 = night) & twilightFactor (peaks at sunrise/sunset)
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
	Lighting.Brightness = 2.48 * (1 - nightFactor) + 1.35 * nightFactor
	Lighting.Ambient = DAY_AMBIENT:Lerp(NIGHT_AMBIENT, nightFactor):Lerp(TWILIGHT_AMBIENT, twilight * 0.45)
	Lighting.OutdoorAmbient = DAY_OUTDOOR:Lerp(NIGHT_OUTDOOR, nightFactor):Lerp(TWILIGHT_OUTDOOR, twilight * 0.45)
	Lighting.ColorShift_Top = DAY_SHIFT_TOP:Lerp(NIGHT_SHIFT_TOP, nightFactor):Lerp(TWILIGHT_SHIFT_TOP, twilight * 0.65)
	Lighting.ColorShift_Bottom = DAY_SHIFT_BOT:Lerp(NIGHT_SHIFT_BOT, nightFactor)

	if bloomEffect and bloomEffect:IsA("BloomEffect") then
		bloomEffect.Intensity = 0.14 * (1 - nightFactor) + 0.12 * nightFactor + 0.04 * twilight
	end
	if ccEffect and ccEffect:IsA("ColorCorrectionEffect") then
		ccEffect.Brightness = 0.025 * (1 - nightFactor) + 0.012 * nightFactor
		ccEffect.Saturation = 0.10 * (1 - nightFactor) + 0.06 * nightFactor + 0.05 * twilight
	end
	if sunRaysEffect and sunRaysEffect:IsA("SunRaysEffect") then
		sunRaysEffect.Intensity = 0.055 * (1 - nightFactor) + 0.095 * twilight
	end

	Workspace.Terrain.WaterReflectance = 0.72 * (1 - nightFactor) + 0.66 * nightFactor + 0.12 * twilight

	if atmos and atmos:IsA("Atmosphere") then
		local baseCol = DAY_ATMOS:Lerp(NIGHT_ATMOS, nightFactor)
		atmos.Color = baseCol:Lerp(SUNSET_ATMOS, twilight * 0.72)
		local baseDec = DAY_DECAY:Lerp(NIGHT_DECAY, nightFactor)
		atmos.Decay = baseDec:Lerp(SUNSET_DECAY, twilight * 0.72)
		atmos.Glare = 0.16 * (1 - nightFactor) + 0.06 * nightFactor + 0.40 * twilight
		atmos.Haze = 1.45 * (1 - nightFactor) + 1.35 * nightFactor + 0.65 * twilight
	end

	if clouds then
		local baseCloud = DAY_CLOUD:Lerp(NIGHT_CLOUD, nightFactor)
		clouds.Color = baseCloud:Lerp(SUNSET_CLOUD, twilight * 0.70)
		clouds.Cover = 0.46 * (1 - nightFactor) + 0.38 * nightFactor + 0.08 * twilight
		clouds.Density = 0.54 * (1 - nightFactor) + 0.44 * nightFactor + 0.08 * twilight
	end

	-- Drive all night-reactive lamps and lighthouse spotlight
	for _, light in ipairs(CollectionService:GetTagged("NightLampLight")) do
		if light:IsA("PointLight") or light:IsA("SpotLight") then
			local dB = light:GetAttribute("DayBrightness") or 0.20
			local nB = light:GetAttribute("NightBrightness") or 1.65
			light.Brightness = dB + (nB - dB) * nightFactor
		end
	end

	local rotY = totalTime * 0.6
	for _, pivot in ipairs(CollectionService:GetTagged("LighthousePivot")) do
		if pivot:IsA("BasePart") then
			pivot.CFrame = CFrame.new(pivot.Position) * CFrame.Angles(0, rotY, 0)
		elseif pivot:IsA("Model") and pivot.PrimaryPart then
			local basePos = pivot:GetAttribute("BasePos") or pivot.PrimaryPart.Position
			pivot:PivotTo(CFrame.new(basePos) * CFrame.Angles(0, rotY, 0))
		end
	end
	for _, beam in ipairs(CollectionService:GetTagged("NightBeamObj")) do
        if beam:IsA("Beam") and beam.Attachment0 and beam.Attachment1 then
            local origin,tip=beam.Attachment0,beam.Attachment1
            local full=tip:GetAttribute("FullSpan") or tip.Position
            if not tip:GetAttribute("FullSpan") then
                tip:SetAttribute("FullSpan",full)
                beam:SetAttribute("FullWidth",beam.Width1)
            end
            local vector=origin.Parent.CFrame:VectorToWorldSpace(full-origin.Position)
            local reach=vector.Magnitude
            local width=beam:GetAttribute("FullWidth")
            local group=Workspace:FindFirstChild("StealAFishWorld")
            local bases=group and group:FindFirstChild("Bases")
            if bases then
                -- Sweep a conservative cone against the complete building envelope, including glass.
                local dir=vector.Unit
                for _,base in bases:GetChildren() do
                    local floor=base:FindFirstChild("Floor")
                    if not floor then continue end
                    local delta=floor.Position-origin.WorldPosition
                    local size=floor.Size
                    local radius=math.sqrt(size.X^2+size.Z^2)*.5+width*.5+1
                    local horizontal=Vector3.new(delta.X,0,delta.Z)
                    local forward=Vector3.new(dir.X,0,dir.Z).Unit
                    local along=forward:Dot(horizontal)
                    local disc=radius^2-(horizontal:Dot(horizontal)-along^2)
                    if along>0 and disc>0 then reach=math.min(reach,math.max(.5,along-math.sqrt(disc))) end
                end
            end
            local fraction=reach/vector.Magnitude
            tip.Position=origin.Position+(full-origin.Position)*fraction
            beam.Width1=math.max(beam.Width0,width*fraction)
            local spot=origin.Parent:FindFirstChild("BeaconSpot_"..(full.Z>0 and "1" or "-1"))
            if spot then spot.Shadows=true spot.Range=math.min(120,reach) end
        end
		if beam:IsA("Beam") then
			beam.Enabled = (nightFactor > 0.12)
			local alphaStart = 1 - (0.58 * nightFactor)
			local alphaMid = 1 - (0.24 * nightFactor)
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, alphaStart),
				NumberSequenceKeypoint.new(0.42, alphaMid),
				NumberSequenceKeypoint.new(1, 1.0),
			})
		end
	end
end

-- Smooth ShieldGate open/close animation + holographic visual barrier sync
local world = Workspace:WaitForChild("StealAFishWorld")
local bases = world:WaitForChild("Bases")
local function applyShieldVisual(base, gate, immediate)
	local active = (gate:GetAttribute("Active") == true)
	local targetY = active and gate:GetAttribute("ClosedY") or gate:GetAttribute("OpenY")
	local targetTr = active and 0.68 or 1.0

	-- Sync button indicator glow color (cyan/emerald when active, calm blue when ready)
	local btn = base:FindFirstChild("ShieldButton")
	if btn then
		local ind = btn:FindFirstChild("Indicator")
		if ind and ind:IsA("BasePart") then
			ind.Color = active and Color3.fromRGB(64, 242, 206) or Color3.fromRGB(72, 168, 232)
		end
	end

	-- Toggle holographic energy bars & surface banners inside ShieldGate
	for _, d in ipairs(gate:GetDescendants()) do
		if d:IsA("SurfaceGui") then
			d.Enabled = active
		elseif d:IsA("Beam") or d:IsA("ParticleEmitter") then
			d.Enabled = active
		elseif d:IsA("PointLight") then
			d.Enabled = active
		end
	end

	if targetY then
		if immediate then
			gate.Position = Vector3.new(gate.Position.X, targetY, gate.Position.Z)
			gate.Transparency = targetTr
		else
			local tw = TweenService:Create(gate, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = Vector3.new(gate.Position.X, targetY, gate.Position.Z),
				Transparency = targetTr,
			})
			tw:Play()
		end
	end
end

for _, base in ipairs(bases:GetChildren()) do
	local gate = base:FindFirstChild("ShieldGate")
	if gate and gate:IsA("BasePart") then
		applyShieldVisual(base, gate, true)
		gate:GetAttributeChangedSignal("Active"):Connect(function()
			applyShieldVisual(base, gate, false)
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
			local pulseAmp = img:GetAttribute("PulseAmp")
			if pulseAmp and pulseAmp > 0 then
				local baseTr = img:GetAttribute("BaseTransparency") or 0.55
				img.ImageTransparency = math.clamp(baseTr + math.sin(elapsed * 2.1 + spd * 0.1) * pulseAmp, 0.25, 0.85)
			end
		end
	end

	-- Gentle organic ocean wave bobbing on moored harbor boats
	for _, boat in ipairs(CollectionService:GetTagged("AnimBoat")) do
		if boat:IsA("Model") and boat.PrimaryPart then
			local baseCF = boat:GetAttribute("BaseCF")
			if typeof(baseCF) == "CFrame" then
				local phase = baseCF.Position.X * 0.09
				local bobY = math.sin(elapsed * 1.25 + phase) * 0.16 + math.sin(elapsed * 0.72 + phase * 1.4) * 0.05
				local roll = math.sin(elapsed * 0.95 + phase) * math.rad(1.8)
				local pitch = math.cos(elapsed * 0.82 + phase) * math.rad(1.1)
				boat:PivotTo(baseCF * CFrame.new(0, bobY, 0) * CFrame.Angles(pitch, 0, roll))
			end
		end
	end
end)
