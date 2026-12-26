local ServerStorage = game:GetService("ServerStorage")
local PropSpawner = require(script.Parent.PropSpawner)
local Market = {}
local owned

function Market.start(config)
    if owned and owned.Parent then return owned end
    assert(not workspace:FindFirstChild(config.runtime), "Demo name already in use")
    local templates = ServerStorage:FindFirstChild("GameKitTemplates")
    local source = templates and templates:FindFirstChild(config.template)
    local visual, mode = PropSpawner.create(source, config)
    local market = Instance.new("Model")
    market.Name = config.runtime
    market:SetAttribute("VisualSource", mode)
    visual.Parent = market
    -- A simple, independent collision proxy keeps the art interchangeable.
    local body = Instance.new("Part")
    body.Name = "CounterCollider"
    body.Size = Vector3.new(7.9, 3, 4)
    body.Anchored = true
    body.Transparency = 1
    body.CFrame = config.location * CFrame.new(0, 1.5, 0)
    body.Parent = market
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = config.promptName
    prompt.ActionText = "Xem mẫu"
    prompt.ObjectText = config.label
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = config.range
    prompt.Parent = body
    owned = market
    market.Parent = workspace
    print("[GameKit] VisualSource =", mode)
    return market
end

function Market.stop()
    if owned then owned:Destroy() end
    owned = nil
end
return Market
