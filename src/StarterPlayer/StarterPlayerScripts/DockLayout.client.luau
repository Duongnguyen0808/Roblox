local playerGui=game.Players.LocalPlayer:WaitForChild("PlayerGui")
local gui=playerGui:WaitForChild("StealAFishHUD")
local U=UDim2.fromOffset
local function admin(root)
    if root.Name~="AdminPanelHUD" then return end
    local button=root:WaitForChild("AdminToggleBtn")
    button.Font=Enum.Font.GothamBold
    button.TextSize=16
    button.Size=U(146,38)
    button.TextStrokeTransparency=1
    for _,s in button:GetChildren() do
        if s:IsA("UIStroke") then s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Thickness=1.4 end
    end
    local panel=root:WaitForChild("AdminPanel")
    local function arrange(obj)
        if obj:IsA("UIListLayout") and obj.Parent:IsA("ScrollingFrame") then
            obj.SortOrder=Enum.SortOrder.LayoutOrder
            obj.Padding=UDim.new(0,6)
        elseif obj:IsA("TextLabel") and obj.Parent:IsA("ScrollingFrame") then
            obj.Font=Enum.Font.GothamBold
            obj.TextSize=13
            obj.TextXAlignment=Enum.TextXAlignment.Left
            obj.TextTruncate=Enum.TextTruncate.AtEnd
        end
    end
    panel.DescendantAdded:Connect(function(v) task.defer(arrange,v) end)
    for _,v in panel:GetDescendants() do arrange(v) end
    local function resize()
        local size=root.AbsoluteSize
        if size.X<1 then return end
        panel.Size=U(560,math.clamp(size.Y-22,405,480))
        local scale=panel:FindFirstChildOfClass("UIScale")
        local limit=math.min(1,(size.X-20)/560,(size.Y-16)/panel.Size.Y.Offset)
        if scale then scale.Scale=limit end
    end
    root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    panel:GetPropertyChangedSignal("Visible"):Connect(function() task.delay(.25,resize) end)
    resize()
end
playerGui.ChildAdded:Connect(admin)
if playerGui:FindFirstChild("AdminPanelHUD") then task.spawn(admin,playerGui.AdminPanelHUD) end
local menu=gui:WaitForChild("MenuBar")
local home=gui:WaitForChild("Home")
local timer=gui:WaitForChild("TitanTimer")
local wallet=gui:WaitForChild("Wallet")
local plus=wallet:WaitForChild("BuyCoins")
local top=Instance.new("ScreenGui")
top.Name="DockShortcuts"
top.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets
top.ResetOnSpawn=gui.ResetOnSpawn
top.DisplayOrder=gui.DisplayOrder
top.Enabled=gui.Enabled
top.Parent=playerGui
gui:GetPropertyChangedSignal("Enabled"):Connect(function() top.Enabled=gui.Enabled end)
gui.Destroying:Connect(function() top:Destroy() end)
local clock=gui:WaitForChild("TideClock")
local modal=gui:WaitForChild("Modal")
-- All layers of each wallet medallion share the same 46px design grid.
for _,row in wallet:GetChildren() do
    if row:IsA("Frame") then
        for _,layer in row:GetChildren() do
            if layer:IsA("GuiObject") and layer.Position.X.Offset<45 then
                layer.Position-=U(0,2)
                if layer:IsA("TextLabel") then layer.Position=U(8,6) end
            end
        end
    end
end
local function layout()
    local screen=gui.AbsoluteSize
    if screen.X<1 then return end
    local mobile=game:GetService("UserInputService").TouchEnabled
    local factor=math.clamp(math.min(screen.X/930,screen.Y/550),.54,1)
    local big=math.round(169*factor)
    local row=math.round(59*factor)
    local wide=screen.X>=815
    local parent=wide and top or gui
    if home.Parent~=parent then home.Parent=parent timer.Parent=parent end
    local center=math.ceil(home.Size.Y.Offset*.5)+6
    if screen.X<675 and playerGui:FindFirstChild("AdminPanelHUD") then center+=44 end
    home.Position=UDim2.new(.5,home.Position.X.Offset,0,center)
    timer.Position=UDim2.new(.5,timer.Position.X.Offset,0,center-2)
    wallet.Position=UDim2.new(0,4,1,mobile and -119 or -24)
    plus.Position=U(234,5)
    clock.AnchorPoint=Vector2.new(1,1)
    clock.Position=UDim2.new(1,-12,1,mobile and -104 or -26)
    clock.Size=U(math.clamp(screen.X*.245,176,300),mobile and 27 or 32)
    local minimum=clock:FindFirstChildOfClass("UISizeConstraint")
    if minimum then minimum.MinSize=Vector2.new(0,0) end
    local bannerY=wide and 9 or center+math.ceil(timer.Size.Y.Offset*.43)
    gui:SetAttribute("SpawnBannerY",bannerY)
    local grid=menu:FindFirstChildOfClass("UIGridLayout")
    if grid then grid:Destroy() end
    local scale=menu:FindFirstChildOfClass("UIScale")
    if scale then scale.Scale=1 end
    menu.Size=UDim2.new(1,-16,0,row*4)
    menu.Position=UDim2.new(0,8,.43,0)
    menu.Active=false
    for _,p in menu:GetChildren() do
        if p:IsA("GuiButton") then
            local right=p.LayoutOrder%2==0 and 1 or 0
            p.AnchorPoint=Vector2.new(right,.5)
            p.Size=U(big,math.round(big/3))
            p.Position=UDim2.new(right,0,0,row*(math.floor((p.LayoutOrder-1)/2)+.5))
        end
    end
end
local function refresh() task.defer(layout) end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh)
clock:GetPropertyChangedSignal("Position"):Connect(refresh)
wallet:GetPropertyChangedSignal("Position"):Connect(refresh)
home:GetPropertyChangedSignal("Position"):Connect(refresh)
menu:GetPropertyChangedSignal("Position"):Connect(refresh)
menu:WaitForChild("UIScale"):GetPropertyChangedSignal("Scale"):Connect(refresh)
task.defer(layout)
