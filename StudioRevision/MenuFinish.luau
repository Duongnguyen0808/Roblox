local hud=game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("StealAFishHUD")
local modal=hud:WaitForChild("Modal")
local scroll=modal:WaitForChild("Content")
local title=modal:WaitForChild("Title")
local scale=modal:WaitForChild("UIScale")
local rgb=Color3.fromHex
local function synchronize(v)
    if v.Name~="Depth" or v.ZIndex~=modal.ZIndex-1 then return end
    v.BackgroundTransparency=1
end
for _,v in hud:GetChildren() do synchronize(v) end
hud.ChildAdded:Connect(synchronize)

local palettes={
    {"SỔ CÁ","03C9D9","0876D9","CCFAFF"},
    {"TRANG BỊ","238AFF","5543CF","DDE8FF"},
    {"TÁI SINH","BC55F6","7435CE","F4E1FF"},
    {"NHIỆM VỤ","17C999","017B89","C9FFEA"},
    {"XẾP HẠNG","FFA629","E56515","FFF0BB"},
    {"CODE","FC609D","B52E88","FFE0F3"},
    {"CÀI ĐẶT","329AD9","2354AD","DEEEFF"},
}
local function gradient(v,a,b)
    local g=v:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient",v)
    g.Rotation=90
    g.Color=ColorSequence.new(rgb(a),rgb(b))
end
local function border(v,col,thickness)
    local line=v:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke",v)
    line.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    line.Color=rgb(col)
    line.Thickness=thickness
    line.Transparency=.14
end
local function round(v,radius)
    local c=v:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",v)
    c.CornerRadius=UDim.new(0,radius)
end
local function refresh()
    if not modal.Visible then return end
    modal.BackgroundTransparency=0
    local inset=scroll:FindFirstChild("ListInset")
    if scroll:FindFirstChildOfClass("UIGridLayout") then
        if inset then inset:Destroy() end
    elseif not inset and not scroll:FindFirstChildOfClass("UIPadding") then
        inset=Instance.new("UIPadding")
        inset.Name="ListInset"
        inset.PaddingTop=UDim.new(0,5)
        inset.PaddingBottom=UDim.new(0,5)
        inset.PaddingLeft=UDim.new(0,5)
        inset.PaddingRight=UDim.new(0,5)
        inset.Parent=scroll
    end
    local palette={"","07C2DB","006BC7","D5F6FF"}
    for _,choice in palettes do
        if title.Text:find(choice[1],1,true) then palette=choice break end
    end
    local _,bright,dark,soft=table.unpack(palette)
    gradient(modal,"FFFFFF",soft)
    border(modal,"FFFFFF",2)
    round(modal,17)
    for _,v in modal:GetChildren() do
        if v:IsA("Frame") and v.Size.Y.Offset==47 and v.Size.X.Scale==1 then
            v.BackgroundColor3=Color3.new(1,1,1)
            gradient(v,bright,dark)
            round(v,12)
        end
    end
    title.TextScaled=true
    title.Font=Enum.Font.FredokaOne
    if title.Text:find("CỬA HÀNG TRANG BỊ",1,true) then
        title.Font=Enum.Font.GothamBold
        title.TextSize=19
        title.TextScaled=false
        for _,obj in scroll:GetDescendants() do
            if obj.Name=="GearName" or obj.Name=="GearDescription" then
                obj.TextScaled=false
                obj.TextSize=obj.Name=="GearName" and 16 or 11
                obj.TextWrapped=false
                obj.Font=Enum.Font.GothamBold
            end
        end
    end
    title.TextStrokeColor3=rgb("173665")
    title.TextStrokeTransparency=.43
    local close=modal.CloseBtn
    close.BackgroundColor3=rgb("F24557")
    close.TextColor3=Color3.new(1,1,1)
    close.TextSize=20
    local cap=close:FindFirstChildOfClass("UITextSizeConstraint")
    if cap then cap.MaxTextSize=20 end
    border(close,"FFE6D4",1.4)
    round(close,10)
    for _,row in scroll:GetChildren() do
        if not row:IsA("Frame") or row.BackgroundTransparency>.98 then continue end
        local hero=row.LayoutOrder==-80
        if hero or (row.Size.X.Scale>.85 and not modal.PreviewBox.Visible) then
            row.BackgroundColor3=Color3.new(1,1,1)
            gradient(row,"FFFFFF",hero and soft or "EFF9FF")
            round(row,12)
            if hero then
                for _,pic in row:GetDescendants() do
                    if pic:IsA("ImageLabel") then
                        -- Two illustrations in the original sheet are already cropped.
                        -- Reuse the matching scalable heading symbol for these cards.
                        if pic.ImageRectOffset.Y==256 and pic.ImageRectOffset.X>=256 then
                            local host=pic.Parent
                            if not host:FindFirstChild("CardSymbol") then
                                for _,icon in modal:GetChildren() do
                                    if icon:IsA("Frame") and icon.Size==UDim2.fromOffset(42,36) then
                                        local badge=icon:Clone()
                                        badge.Name="CardSymbol"
                                        badge.AnchorPoint=Vector2.one*.5
                                        badge.Position=UDim2.fromScale(.5,.5)
                                        Instance.new("UIScale",badge).Scale=1.55
                                        badge.Parent=host
                                        pic.Visible=false
                                        break
                                    end
                                end
                            end
                        end
                        pic.AnchorPoint=Vector2.new(.5,.5)
                        pic.Position=UDim2.fromScale(.5,.5)
                        pic.Size=UDim2.fromOffset(66,66)
                        pic.ScaleType=Enum.ScaleType.Fit
                        local mask=pic:FindFirstChildOfClass("UICorner")
                        if mask then mask.CornerRadius=UDim.new(0,2) end
                    end
                end
            end
            if hero and not row:FindFirstChild("Pearls") then
                local pearls=Instance.new("Folder")
                pearls.Name="Pearls"
                pearls.Parent=row
                for i,data in {{-26,23,24},{-60,44,13},{-20,59,8}} do
                    local pearl=Instance.new("Frame")
                    pearl.AnchorPoint=Vector2.new(.5,.5)
                    pearl.Position=UDim2.new(1,data[1],0,data[2])
                    pearl.Size=UDim2.fromOffset(data[3],data[3])
                    pearl.BackgroundColor3=rgb(bright)
                    pearl.BackgroundTransparency=.76
                    pearl.BorderSizePixel=0
                    round(pearl,20)
                    pearl.Parent=pearls
                end
            end
            border(row,hero and bright or "97D3EF",1)
            for _,item in row:GetChildren() do
                if item:IsA("TextLabel") and hero then
                    item.TextColor3=rgb(item.Position.Y.Offset<25 and dark or "214667")
                    item.Font=Enum.Font.GothamBold
                elseif item:IsA("TextButton") and item.BackgroundTransparency<.9 and item.Text~="" then
                    round(item,10)
                    gradient(item,"FFFFFF","CDEEEE")
                    border(item,"FFFFFF",1.5)
                elseif item:IsA("TextLabel") and palette[1]=="TRANG BỊ" and not title.Text:find("CỬA HÀNG") then
                    item.Font=Enum.Font.GothamBold
                    item.TextColor3=rgb("143C67")
                    item.TextWrapped=true
                    local limit=item:FindFirstChildOfClass("UITextSizeConstraint")
                    if limit then limit.MaxTextSize=16 end
                end
            end
        end
    end
end
local pending=false
local function queue()
    if pending then return end
    pending=true
    task.defer(function()
        pending=false
        refresh()
    end)
end
scroll.ChildAdded:Connect(queue)
title:GetPropertyChangedSignal("Text"):Connect(queue)
modal:GetPropertyChangedSignal("Visible"):Connect(queue)
queue()

local shade=hud:WaitForChild("ModalBackdrop")
local function cover()
    local top=math.max(0,game.GuiService:GetGuiInset().Y)
    shade.Position=UDim2.fromOffset(0,-top)
    shade.Size=UDim2.new(1,0,1,top)
end
game.GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(cover)
cover()
local function filters(f)
    if f.Name~="IndexFilterBar" then return end
    f.BorderSizePixel=0
    f.Position=UDim2.fromOffset(16,57)
    f.Size=UDim2.new(.68,-36,0,36)
    f.ScrollBarThickness=1
    f.ScrollBarImageColor3=rgb("55B6D8")
    local pad=Instance.new("UIPadding")
    pad.PaddingLeft=UDim.new(0,4)
    pad.PaddingRight=UDim.new(0,5)
    pad.PaddingTop=UDim.new(0,4)
    pad.Parent=f
end
modal.ChildAdded:Connect(filters)
for _,f in modal:GetChildren() do filters(f) end
