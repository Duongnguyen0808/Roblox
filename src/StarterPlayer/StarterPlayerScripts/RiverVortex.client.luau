-- Water spirals are local effects. The server controls fish movement.
local RunService = game:GetService("RunService")
local decor = workspace:WaitForChild("StealAFishWorld"):WaitForChild("OceanDecor")
local gates = {}
local function build(gate)
    local out = gate:GetAttribute("Outflow")
    local origin = CFrame.new(0,6,out and -147 or 147) * CFrame.Angles(0,out and math.pi or 0,0)
    local group = Instance.new("Folder")
    group.Name = "WaterSpirals"
    group.Parent = gate
    local pivot = Instance.new("Part")
    pivot.Name = "TidalRibbons"
    pivot.Size = Vector3.one
    pivot.Transparency = 1
    pivot.Anchored, pivot.CanCollide, pivot.CanQuery, pivot.CanTouch = true,false,false,false
    pivot.CFrame = origin
    pivot.Parent = group
    local foam = Instance.new("ParticleEmitter")
    foam.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    foam.Rate = 9
    foam.Speed = NumberRange.new(2,5)
    foam.Lifetime = NumberRange.new(.65,1.45)
    foam.SpreadAngle = Vector2.new(65,65)
    foam.EmissionDirection = Enum.NormalId.Front
    foam.Size = NumberSequence.new(.29,0)
    foam.LightEmission = .45
    foam.Color = ColorSequence.new(Color3.fromHex("AEF4FF"))
    foam.Parent = pivot
    local colors = {"125490","048AC1","40D5E3","D7FFFF"}
    for arm = 0,3 do
        for layer = 1,4 do
            local previous
            for step = 0,7 do
                local u = step/7
                local a = arm*math.pi/2+5*u+(layer-2)*.095
                local r = .72+u*13.6
                local node = Instance.new("Attachment")
                node.CFrame = CFrame.Angles(0,0,a)*CFrame.new(r,0,-.52-layer*.16-u*u*1.4)*CFrame.Angles(0,0,math.atan2(5*r,13.6))
                node.Parent = pivot
                if previous then
                    local beam = Instance.new("Beam")
                    beam.Attachment0, beam.Attachment1 = previous,node
                    beam.FaceCamera = false
                    beam.Segments = 5
                    local width = ({5.5,3.2,1.25,.24})[layer]
                    beam.Width0 = width*math.sin(math.pi*(step-1)/7)
                    beam.Width1 = width*math.sin(math.pi*u)
                    beam.CurveSize0 = (13.6^2+25*(r-1.943)^2)^.5/21
                    beam.CurveSize1 = (13.6^2+25*r^2)^.5/21
                    local function tint(f)
                        return Color3.fromHex("041A38"):Lerp(Color3.fromHex(colors[layer]),math.sin(f*2.15))
                    end
                    beam.Color = ColorSequence.new(tint((step-1)/7),tint(u))
                    beam.LightEmission = .14
                    beam.LightInfluence = 0
                    beam.Transparency = NumberSequence.new(.24)
                    beam.Parent = pivot
                end
                previous = node
            end
        end
    end
    return function(t)
        local flow = out and t or -t
        pivot.CFrame = origin*CFrame.Angles(0,0,flow*.68)
    end
end
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
    elapsed += dt
    if elapsed < 1/30 then return end
    elapsed = 0
    for _,name in {"RiverPortal_North","RiverPortal_South"} do
        local gate = decor:FindFirstChild(name)
        local core = gate and gate:FindFirstChild("PortalVeil")
        if core and gate:GetAttribute("Outflow") ~= nil then
            if not gates[gate] then gates[gate] = build(gate) end
            if (workspace.CurrentCamera.CFrame.Position-core.Position).Magnitude < 270 then
                gates[gate](time())
            end
        end
    end
    for gate in gates do
        if not gate.Parent then gates[gate] = nil end
    end
end)
