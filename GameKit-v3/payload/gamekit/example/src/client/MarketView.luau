-- Local feedback only. This example never awards items or handles purchases.
local Players = game:GetService("Players")
local prompts = game:GetService("ProximityPromptService")
local MarketView = {}

function MarketView.mount(config)
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "GameKitMarketHint"
    gui.ResetOnSpawn = false
    gui.Parent = player:WaitForChild("PlayerGui")
    local label = Instance.new("TextLabel")
    label.AnchorPoint = Vector2.new(.5, 0)
    label.Position = UDim2.fromScale(.5, .06)
    label.Size = UDim2.new(.88, 0, 0, 64)
    label.BackgroundColor3 = Color3.fromRGB(14, 65, 63)
    label.TextColor3 = Color3.fromRGB(255, 240, 202)
    label.TextSize = 18
    label.Font = Enum.Font.GothamMedium
    label.TextWrapped = true
    label.Visible = false
    label.Parent = gui
    local clamp = Instance.new("UISizeConstraint")
    clamp.MaxSize = Vector2.new(430, 90)
    clamp.Parent = label
    Instance.new("UICorner").Parent = label
    local generation = 0
    local connection = prompts.PromptTriggered:Connect(function(prompt, who)
        if who ~= player or prompt.Name ~= config.promptName then return end
        local market = workspace:FindFirstChild(config.runtime)
        if not market or not prompt:IsDescendantOf(market) then return end
        generation = generation + 1
        local current = generation
        local imported = market:GetAttribute("VisualSource") == "Imported"
        label.Text = config.label .. (imported and " • Mô hình đã nhập" or " • Mẫu khối tạm")
        label.Visible = true
        task.delay(3, function()
            if current == generation and gui.Parent then label.Visible = false end
        end)
    end)
    return function()
        generation = generation + 1
        connection:Disconnect()
        gui:Destroy()
    end
end
return MarketView
