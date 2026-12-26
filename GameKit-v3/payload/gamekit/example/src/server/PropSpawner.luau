-- This module owns static visuals only. The original template stays in ServerStorage.
local PropSpawner = {}

local function placeholder()
    local model = Instance.new("Model")
    local function add(name, size, pos, color)
        local part = Instance.new("Part")
        part.Name = name
        part.Size = size
        part.Position = pos
        part.Color = color
        part.Anchored = true
        part.Parent = model
    end
    local wood = Color3.fromRGB(148, 86, 48)
    add("Counter", Vector3.new(8, 3, 4), Vector3.new(0, 1.5, 0), Color3.fromRGB(21, 117, 113))
    add("Trim", Vector3.new(8.2, .22, 4.2), Vector3.new(0, 3, 0), wood)
    for _, x in ipairs({-3.6, 3.6}) do
        add("Post", Vector3.new(.3, 4, .3), Vector3.new(x, 5, 0), wood)
    end
    for i = -4, 4 do
        local color = i % 2 == 0 and Color3.fromRGB(219, 78, 57) or Color3.fromRGB(255, 234, 188)
        add("Awning", Vector3.new(1, .4, 5), Vector3.new(i, 7, 0), color)
    end
    return model
end

local function getVisual(template)
    if not template then
        return placeholder(), "Fallback"
    end
    assert(template:IsA("Model") or template:IsA("BasePart"), "Use a Model or MeshPart as template")
    for _, child in ipairs(template:GetDescendants()) do
        assert(not child:IsA("LuaSourceContainer"), "Use a clean, script-free prop")
    end
    local clone = assert(template:Clone(), "Template must allow cloning")
    if clone:IsA("Model") then
        return clone, "Imported"
    end
    local wrapper = Instance.new("Model")
    clone.Parent = wrapper
    return wrapper, "Imported"
end

function PropSpawner.create(template, config)
    local visual, mode = getVisual(template)
    visual.Name = "Visual"
    assert(visual:FindFirstChildWhichIsA("BasePart", true), "Empty visual template")
    for _, child in ipairs(visual:GetDescendants()) do
        if child:IsA("BasePart") then
            child.Anchored = true
            child.CanCollide = false
            child.CanTouch = false
            child.CanQuery = false
        end
    end
    local target = config.location * CFrame.Angles(0, math.rad(config.yawDegrees), 0)
    -- Align a static prop by its visible bounds, independent of its imported pivot.
    visual:PivotTo(target)
    local _, size = visual:GetBoundingBox()
    assert(size.X > 0 and config.width > 0, "Invalid width")
    visual:ScaleTo(visual:GetScale() * config.width / size.X)
    local bounds, scaled = visual:GetBoundingBox()
    local bottom = bounds.Position - Vector3.new(0, scaled.Y / 2, 0)
    visual:PivotTo(visual:GetPivot() + (target.Position - bottom))
    return visual, mode
end
return PropSpawner
