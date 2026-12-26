local storage=game:GetService("ReplicatedStorage")
local function forge()
    local model=Instance.new("Model")
    model.Name="TideTrident"
    local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
    local gold,blue,silver,light="F5B546","114471","BAECF5","29F3F2"
    local function part(name,cf,size,color,kind)
        local p=Instance.new(kind=="blade" and "WedgePart" or "Part")
        if kind=="round" then p.Shape=Enum.PartType.Cylinder end
        p.Name=name
        p.Size=size
        p.CFrame=cf
        p.Color=Color3.fromHex(color)
        p.Material=color==light and Enum.Material.Neon or Enum.Material.Metal
        p.CanCollide,p.CanQuery,p.CanTouch,p.Massless=false,false,false,true
        p.Parent=model
        return p
    end
    local function rod(y,len,width,color,name)
        return part(name or "Ferrule",C(0,y,0)*R(0,0,math.pi/2),V(len,width,width),color,"round")
    end
    local function bar(x,y,u,v,width,depth,color,z)
        local angle=math.atan2(v-y,u-x)
        return part("Fillet",C((x+u)/2,(y+v)/2,z or 0)*R(0,0,angle),V(math.sqrt((u-x)^2+(v-y)^2)+.035,width,depth),color)
    end
    local function spear(x,y,h,width)
        for _,side in {-1,1} do
            part("Edge",C(x+side*width/4,y+h/2,0)*R(0,side*math.pi/2+math.pi,0),V(.14,h,width/2),side==1 and silver or gold,"blade")
            bar(x,y-.04,x+side*width*.49,y,.085,.16,gold)
        end
        bar(x,y-.1,x,y+h*.76,.05,.19,light)
    end
    model.PrimaryPart=rod(.1,4.6,.138,blue,"Spine")
    rod(-.1,1.32,.17,"122334","Grip")
    for i=-3,3 do rod(i*.17-.1,.04,.185,"966939") end
    for _,y in {-2.13,-1.98,-.8,.6,1.99,2.18} do rod(y,.095,.224,gold) end
    for _,y in {-1.87,.7,1.88} do rod(y,.07,.184,light) end
    rod(2.42,.62,.235,gold)
    rod(2.97,.67,.16,silver)
    for _,k in {-1,1} do
        bar(0,2.27,k*.74,2.56,.2,.22,gold)
        bar(k*.74,2.56,k*.91,2.95,.19,.2,gold)
        bar(k*.91,2.95,k*.84,3.43,.145,.16,silver)
        bar(k*.15,2.49,k*.57,2.68,.09,.16,blue)
        bar(k*.57,2.68,k*.73,2.96,.085,.15,light)
        spear(k*.84,3.38,.82,.39)
    end
    spear(0,3.25,1.43,.59)
    part("Crown",C(0,2.58,0)*R(0,0,math.pi/4),V(.59,.59,.29),gold)
    part("Enamel",C(0,2.58,0)*R(0,0,math.pi/4),V(.44,.44,.31),blue)
    part("Heart",C(0,2.58,0)*R(0,0,math.pi/4),V(.28,.28,.34),light)
    part("Pommel",C(0,-2.3,0)*R(0,0,math.pi/4),V(.25,.25,.2),gold)
    model:SetAttribute("TideAsset",true)
    model.Parent=storage
    return model
end
local template=storage:FindFirstChild("TideTrident") or forge()
if not template:GetAttribute("TideAsset") then return end
local players=game:GetService("Players")
local function equip(tool)
    if not tool:IsA("Tool") or tool:GetAttribute("GearId")~="Trident" or tool:FindFirstChild("TideTrident") then return end
    local handle=tool:WaitForChild("Handle",5)
    if not handle or tool:FindFirstChild("TideTrident") then return end
    local model=template:Clone()
    local idle=CFrame.Angles(math.rad(-16),0,math.rad(-8))
    model:PivotTo(handle.CFrame*idle*CFrame.new(0,.1,0)*CFrame.Angles(0,0,math.pi/2))
    local spine=model.PrimaryPart
    for _,p in model:GetChildren() do
        if p~=spine then
            local weld=Instance.new("WeldConstraint")
            weld.Part0,weld.Part1=spine,p
            weld.Parent=p
        end
    end
    local joint=Instance.new("Motor6D")
    joint.Name="SpearGrip"
    joint.Part0,joint.Part1=handle,spine
    joint.C1=CFrame.Angles(0,0,-math.pi/2)*CFrame.new(0,-.1,0)
    joint.C0=idle
    joint.Parent=handle
    model.Parent=tool
    handle.Transparency=1
    local last=-math.huge
    tool.Activated:Connect(function()
        local now=workspace:GetServerTimeNow()
        if now-last<1.4 then return end
        last=now
        tool:SetAttribute("SwingTime",now)
    end)
end
local function watch(container)
    container.ChildAdded:Connect(equip)
    for _,item in container:GetChildren() do task.spawn(equip,item) end
end
local function bind(player)
    player.CharacterAdded:Connect(watch)
    if player.Character then watch(player.Character) end
    watch(player:WaitForChild("Backpack"))
    player.ChildAdded:Connect(function(v) if v:IsA("Backpack") then watch(v) end end)
end
players.PlayerAdded:Connect(bind)
for _,player in players:GetPlayers() do task.spawn(bind,player) end
