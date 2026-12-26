-- Client-only architecture. Never parent visual objects to tanks or stands.
local world = workspace:WaitForChild("StealAFishWorld")
local bases = world:WaitForChild("Bases")
local player = game.Players.LocalPlayer
local V, C, rgb = Vector3, CFrame.new, Color3.fromHex
local M = Enum.Material
local decor = Instance.new("Folder", workspace)
decor.Name = "OceanSuites"
local slots = {}
local function surface(p, color, material)
    p.Color, p.Material = rgb(color), material
    p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
end
local function build(base, floor)
    local level = tonumber(floor.Name:match("^Floor_(%d+)$"))
    if not level then return end
    local center = base.Floor.Position + V.new(0,17*level,0)
    local side = math.sign(center.X)
    if decor:FindFirstChild(base.Name.."_"..floor.Name) then return end
    local group = Instance.new("Folder", decor)
    group.Name = base.Name.."_"..floor.Name
    local function piece(name,x,y,z,sx,sy,sz,color,material,round)
        local p = Instance.new("Part")
        p.Name = name
        p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow = true,false,false,false,false
        p.Size = V.new(sx,sy,sz)
        p.CFrame = C(center+V.new(x*side,y,z))
        if round then p.Shape=Enum.PartType.Cylinder end
        surface(p,color,material)
        p.Parent = group
        return p
    end
    local deck = level==0 and base.Floor or floor:FindFirstChild("Deck")
    if deck then surface(deck,"C6DAD9",M.Marble) end
    local function wall(p)
        if not p:IsA("BasePart") then return end
        if p.Name=="Roof" or p.Name=="Face" or p.Name=="Header" then
            surface(p,"E9F2EB",M.SmoothPlastic)
        elseif p.Name=="Accent" or p.Name=="Pillar" then
            surface(p,"155371",M.Metal)
        elseif p.Name=="Window" then
            surface(p,"164767",M.Metal)
            p.Transparency=0
        elseif p.Name=="Sky" then
            surface(p,"40C4E6",M.SmoothPlastic)
            p.Reflectance=.12
            p.Transparency=.12
        elseif p.Name=="Bar" then
            surface(p,"DCF8FF",M.Metal)
        elseif p.Name=="Part" and p.Parent.Name=="Sun" then
            local d=p.Size
            p.LeftSurface,p.RightSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
            p.FrontSurface,p.BackSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
            if d.X>64 and d.Z<=1 and d.Y<6 then
                p.Size=V.new(62.8,d.Y,d.Z)
            elseif d.X<1.2 and d.Y>=6 and d.Z<1.2 then
                surface(p,"154264",M.Metal)
            end
            if p.Transparency>.35 and p.Transparency<1 then
                surface(p,"75CFDE",M.Glass)
                p.Reflectance=.07
            elseif d.X>35 and d.Y<.2 then
                surface(p,"24637B",M.Slate)
            elseif d.Y>2 and (d.X>40 or d.Z>35) then
                surface(p,"E4F0EE",M.SmoothPlastic)
            elseif d.Y>12 or d.Y<.5 and (d.X>45 or d.Z>40) then
                surface(p,"16435E",M.Metal)
            end
        end
    end
    floor.DescendantAdded:Connect(wall)
    for _,p in floor:GetDescendants() do wall(p) end
    for _,k in {-1,1} do
        local z=19.72*k
        for _,s in {-1,1} do
            piece("FrameEdge",-33.03,8.6+s*2.89,z,.19,.21,6.04,"DAF6FF",M.Metal)
            piece("FrameEdge",-33.03,8.6,z+s*2.92,.19,5.74,.2,"DAF6FF",M.Metal)
            piece("CornerCap",s*31.38,8.52,25.1*k,1.77,15.9,1.26,"164563",M.Metal)
        end
        piece("Transom",-33.16,9.92,z,.14,.15,5.68,"E3FBFF",M.Metal)
        piece("WindowLedge",-33.11,5.48,z,.78,.22,7.04,"123959",M.Metal)
        piece("SillInlay",-33.53,5.5,z,.09,.1,6.72,"F6C264",M.Metal)
        for _,x in {-16,-8,8,16} do
            piece("SideDivider",x,9.45,k*25.1,.22,5.56,.48,"195371",M.Metal)
        end
        -- Recessed aquascape along the rear wall, clear of lift and shield.
        local glass=piece("LagoonGlass",31.32,9.36,15.6*k,.12,5.16,13.8,"2BA6BE",M.Glass)
        glass.Transparency=.56
        for _,y in {6.8,12} do
            piece("Trim",31.1,y,15.6*k,.58,.26,14.3,"BE965A",M.Metal)
        end
        for i=1,7 do
            local h=1.5+1.2*math.sin(i*2.1)
            local frond=piece("SeaFan",31.53,6.87+h*.45,k*(9.7+1.48*i),.23,h,.64,i%3==0 and "FF927D" or "248C86",M.SmoothPlastic)
            frond.CFrame*=CFrame.Angles(.38*math.sin(i),0,0)
            local m=Instance.new("SpecialMesh",frond)
            m.MeshType=Enum.MeshType.Sphere
        end
        for _,x in {-31,31} do
            local column=piece("Column",x,8.2,k*24.36,15,1.65,1.65,"21536A",M.Metal,true)
            column.CFrame*=CFrame.Angles(0,0,math.pi/2)
        end
        piece("PortalJamb",-32,7,14.4*k,1.85,13.5,1.85,"12415E",M.Metal)
        piece("Gasket",-33,7,14.4*k,.16,11,.45,"5ACCD3",M.SmoothPlastic)
        piece("GlassRail",0,6.5,k*24.65,64,.26,.35,"C79955",M.Metal)
        piece("Sill",0,6.15,k*24.56,64,.52,.6,"17435F",M.Metal)
        piece("Lane",0,.63,k*5.45,48,.045,.15,"326981",M.Metal)
        piece("Canopy",-33,13.3,k*19.8,3.5,.4,11,"17435F",M.Metal)
        for _,x in {-24,0,24} do
            piece("Mullion",x,9.3,k*25.1,.38,5.63,.6,"205572",M.Metal)
        end
    end
    piece("Brow",-32.7,16.45,0,2,.67,51.5,"15354D",M.Metal)
    piece("Brass",-33.7,16.32,0,.12,.19,51,"DBB870",M.Metal)
    local registered={}
    local function addStand(stand)
        local id = stand.Name:match("^Stand_(%d+)$")
        if not id or registered[id] then return end
        registered[id]=true
        local offset=stand.Position-center
        local k=math.sign(offset.Z)
        local x=offset.X*side
        local panel=piece("Slot",x,1.69,k*10.9,6.8,.27,.18,"103651",M.Metal)
        local gui=Instance.new("SurfaceGui")
        gui.Face=k==1 and Enum.NormalId.Front or Enum.NormalId.Back
        gui.CanvasSize=Vector2.new(600,62)
        gui.MaxDistance=46
        gui.LightInfluence=0
        gui.Parent=panel
        local label=Instance.new("TextLabel")
        label.BackgroundTransparency=1
        label.Size=UDim2.fromScale(1,1)
        label.Font=Enum.Font.GothamBold
        label.TextScaled=true
        label.Parent=gui
        panel.Size=V.new(6.8,.82,.18)
        local border=piece("Inlay",x,1.13,k*16.24,9.35,.11,9.18,"62C6CF",M.Metal)
        table.insert(slots,{base=base,id=id,plate=border,label=label,group=group})
    end
    floor.ChildAdded:Connect(addStand)
    for _,stand in floor:GetChildren() do addStand(stand) end
    floor.AncestryChanged:Once(function()
        if not floor:IsDescendantOf(bases) then group:Destroy() end
    end)
end
local function attach(base)
    local floors=base:WaitForChild("Floors")
    base:WaitForChild("Floor")
    for _,f in floors:GetChildren() do build(base,f) end
    floors.ChildAdded:Connect(function(f) task.defer(build,base,f) end)
end
for _,b in bases:GetChildren() do task.spawn(attach,b) end
bases.ChildAdded:Connect(attach)
while task.wait(.28) do
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then continue end
    for i=#slots,1,-1 do
        local s=slots[i]
        if not s.group.Parent then table.remove(slots,i) continue end
        local dist=(root.Position-s.plate.Position).Magnitude
        if dist>85 then continue end
        local tanks=s.base:FindFirstChild("Tanks")
        local tank=tanks and tanks:FindFirstChild("Tank_"..s.id)
        if not tank then continue end
        local full=tank:FindFirstChild("TankFishVisual")~=nil
        local state=full and "CÓ CÁ" or "TRỐNG"
        local near=dist<9
        if s.state==state and s.near==near then continue end
        s.state,s.near=state,near
        s.label.Text=string.format("Ô %02d   •   %s",tonumber(s.id),state)
        s.label.TextColor3=rgb(full and "FFE098" or "B5F7FF")
        s.plate.Color=rgb(near and "54E0CF" or full and "DDA755" or "4795AF")
        s.plate.Material=near and M.Neon or M.Metal
    end
end
