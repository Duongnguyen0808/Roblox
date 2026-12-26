local C=Color3.fromHex
return function(parent,id)
 local function draw(host,x,y,w,h,color,angle,r)
    local p=Instance.new("Frame")
    p.AnchorPoint=Vector2.one*.5
    p.Position=UDim2.fromScale(x/100,y/100)
    p.Size=UDim2.fromScale(w/100,h/100)
    p.BackgroundColor3=C(color)
    p.BorderSizePixel=0
    p.Rotation=angle or 0
    p.ZIndex=host.ZIndex+1
    if r~=0 then Instance.new("UICorner",p).CornerRadius=UDim.new(r or .3,0) end
    p.Parent=host
    return p
 end
 local gold,ice,ink="FFC52B","7AF5FF","103465"
 local base=draw(parent,50,50,98,98,"FFFFFF",0,.22)
 local grad=Instance.new("UIGradient",base)
 grad.Rotation=65
 grad.Color=ColorSequence.new(C(id=="ShockTrap" and "EC99FF" or "61F5FF"),C(id=="ShockTrap" and "5517BF" or "0955BD"))
 local function p(...) return draw(base,...) end
 local function gem(x,y,w,h,col,a)
    p(x,y,w+5,h+5,ink,a)
    return p(x,y,w,h,col,a)
 end
 for _,v in {{13,60,6},{82,76,9},{21,18,11},{90,47,4}} do
    p(v[1],v[2],v[3],v[3],"CEFFFF",0,.5)
    p(v[1],v[2],v[3]*.6,v[3]*.6,"48C7FF",0,.5)
 end
 if id~="Pack" then
    local model=require(script.Parent.OceanModels)(id)
    local frame=Instance.new("ViewportFrame")
    frame.Name="ItemView"
    frame.Size=UDim2.fromScale(1,1)
    frame.BackgroundTransparency=1
    frame.Ambient=Color3.fromRGB(178,185,215)
    frame.LightColor=Color3.fromRGB(255,246,216)
    frame.LightDirection=Vector3.new(-.4,-1,-.6)
    frame.ZIndex=base.ZIndex+2
    local cam=Instance.new("Camera",frame)
    cam.FieldOfView=28
    local center,size=model:GetBoundingBox()
    local gun=id=="BubbleGun" or id=="FreezeGun"
    local dir=gun and Vector3.new(-1,.31,-.35) or Vector3.new(.35,.26,1)
    local at=center.Position
    local view=CFrame.lookAt(at+dir.Unit,at)*CFrame.Angles(0,0,gun and -.37 or .61)
    local extent=0
    local tan=math.tan(math.rad(14))
    for _,v in model:GetChildren() do
        v.Anchored=true
        for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
            local q=view:VectorToObjectSpace(v.CFrame*(v.Size*Vector3.new(x,y,z)*.5)-at)
            extent=math.max(extent,math.max(math.abs(q.X),math.abs(q.Y))/tan+q.Z)
        end end end
    end
    cam.CFrame=view*CFrame.new(0,0,extent*1.09-1)
    frame.CurrentCamera=cam
    model.Parent=frame
    frame.Parent=base
    return base
 end
    gem(50,24,27,22,gold)
    p(50,25,15,11,ink)
    gem(50,55,60,61,"3476EE")
    gem(50,65,49,26,"1E4FBD")
    p(50,55,46,7,gold)
    p(50,61,10,14,"FFEE84")
    p(50,37,28,6,"FFFFFF")
 return base
end
