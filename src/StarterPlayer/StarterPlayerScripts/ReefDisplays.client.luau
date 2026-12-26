local world=workspace:WaitForChild("StealAFishWorld")
local lighting=game:GetService("Lighting")
local rgb,V,C=Color3.fromHex,Vector3.new,CFrame.new
local M=Enum.Material
local daylight=Instance.new("ColorCorrectionEffect")
daylight.Name="DaylightTrim"
daylight.Parent=lighting
local bases=world:WaitForChild("Bases")
-- Only dim sunlit views outside the aquarium roofs.
task.spawn(function()
    local last
    while daylight.Parent do
        local camera=workspace.CurrentCamera
        local sun=math.clamp(math.min(lighting.ClockTime-6,18-lighting.ClockTime),0,1)
        local value=-.019*sun
        if camera and sun>0 then
            for _,base in bases:GetChildren() do
                local floor=base:FindFirstChild("Floor")
                local levels=base:FindFirstChild("Floors")
                if not floor or not levels then continue end
                local localEye=floor.CFrame:PointToObjectSpace(camera.CFrame.Position)
                if math.abs(localEye.X)<=floor.Size.X/2 and math.abs(localEye.Z)<=floor.Size.Z/2
                    and localEye.Y>=0 and localEye.Y<=17*#levels:GetChildren()+1 then
                    value=0
                    break
                end
            end
        end
        if last~=value then
            game.TweenService:Create(daylight,TweenInfo.new(.3),{Brightness=value}):Play()
            last=value
        end
        task.wait(.4)
    end
end)
local quay=world:WaitForChild("TitanQuay")
local function grass(p)
    if p.Name=="Meadow" and p:IsA("BasePart") then p.Color=rgb("63CF71") end
end
for _,p in quay:GetChildren() do grass(p) end
quay.ChildAdded:Connect(function(p) task.defer(grass,p) end)
local displays=Instance.new("Folder",workspace)
displays.Name="ReefDisplays"
local tracked=setmetatable({}, {__mode="k"})
local function dress(p)
    if not p:IsA("BasePart") or tracked[p] or not p.Parent then return end
    -- Hide only the old coin base. The collection trigger remains server-owned.
    if p.Parent.Name=="Sun" and p.Name=="Part" and math.abs(p.Size.X-.69)<.02 and math.abs(p.Size.Y-4.65)<.02 then
        p.LocalTransparencyModifier=1
        return
    end
    local stand=p.Parent.Name:match("^Stand_%d+$")
    local button=p.Name=="CollectPad" and p.Parent.Name:match("^Tank_%d+$")
    if not button and not (stand and p.Name=="Top") then return end
    tracked[p]=true
    local group=Instance.new("Folder")
    group.Name=button and "CoinDial" or "ReefPool"
    local function part(n,offset,size,col,material,alpha,round)
        local v=Instance.new("Part")
        v.Anchored,v.CanCollide,v.CanTouch,v.CanQuery,v.CastShadow=true,false,false,false,false
        v.Name=n
        v.Color=rgb(col)
        v.Material=material
        v.Transparency=alpha or 0
        v.Size=size
        v.CFrame=C(p.Position+offset)
        if round then v.Shape=Enum.PartType.Cylinder v.CFrame*=CFrame.Angles(0,0,math.pi/2) end
        v.Parent=group
        return v
    end
    if button then
        p.LocalTransparencyModifier=1
        part("Housing",V(0,-.82,0),V(.16,4.74,4.74),"123E5A",M.Metal,0,true)
        part("Brass",V(0,-.72,0),V(.06,4.55,4.55),"FFC95A",M.Metal,0,true)
        local face=part("Mint",V(0,-.65,0),V(.09,4.18,4.18),"00CB89",M.SmoothPlastic,0,true)
        local surface=Instance.new("SurfaceGui",face)
        surface.Face=Enum.NormalId.Right
        surface.CanvasSize=Vector2.new(180,180)
        surface.LightInfluence=.15
        surface.MaxDistance=74
        local label=Instance.new("TextLabel",surface)
        label.BackgroundTransparency=1
        label.Size=UDim2.fromScale(1,1)
        label.Font=Enum.Font.FredokaOne
        label.TextSize=119
        label.Text="$"
        label.TextColor3=rgb("FFF7A4")
        label.Rotation=p.Position.X<0 and 90 or -90
        local outline=Instance.new("UIStroke",label)
        outline.Color=rgb("00765D")
        outline.Thickness=6
    else
        part("Basin",V(0,-.44,0),V(8.81,.91,8.61),"144462",M.Metal)
        part("Water",V(0,.128,0),V(8.22,.045,8.04),"13BAD6",M.Glass,0)
        local surface=part("Shimmer",V(0,.163,0),V(7.9,.023,7.83),"6DF9ED",M.Glass,.63)
        local ripples=Instance.new("SurfaceGui",surface)
        ripples.Face=Enum.NormalId.Top
        ripples.CanvasSize=Vector2.new(320,320)
        ripples.LightInfluence=.27
        ripples.MaxDistance=42
        for i=1,3 do
            local ring=Instance.new("Frame",ripples)
            ring.Size=UDim2.fromOffset(55+i*48,35+i*34)
            ring.AnchorPoint=Vector2.new(.5,.5)
            ring.Position=UDim2.fromScale(.5,.5)
            ring.BackgroundTransparency=1
            Instance.new("UICorner",ring).CornerRadius=UDim.new(1,0)
            local rim=Instance.new("UIStroke",ring)
            rim.Color=rgb("D2FFFB")
            rim.Thickness=2
            rim.Transparency=.17*i
        end
        for _,k in {-1,1} do
            part("Trim",V(0,.08,k*4.13),V(8.76,.21,.28),"96E8EF",M.Metal)
            part("Trim",V(k*4.26,.08,0),V(.29,.21,8.07),"96E8EF",M.Metal)
            part("SideGlass",V(k*4.18,.82,0),V(.1,1.42,8.24),"6DE4F5",M.Glass,.6)
            part("Cap",V(k*4.18,1.55,0),V(.16,.11,8.34),"D4F8FA",M.Metal)
            part("Glass",V(0,.82,k*4.06),V(8.3,1.42,.11),"67DEEF",M.Glass,.68)
            part("Edge",V(0,1.55,k*4.06),V(8.31,.11,.17),"A4E7F1",M.Metal)
        end
    end
    local function sync()
        group.Parent=p.Transparency<.98 and displays or nil
    end
    p:GetPropertyChangedSignal("Transparency"):Connect(sync)
    p.AncestryChanged:Connect(function()
        if not p:IsDescendantOf(world) then group:Destroy() end
    end)
    sync()
end
bases.DescendantAdded:Connect(dress)
for _,p in bases:GetDescendants() do dress(p) end
