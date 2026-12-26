local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local ink,gold,chrome,cyan="102956","FFB72A","CCF4FF","25FFFF"
local function build(id)
 if id=="Trident" then return game.ReplicatedStorage:WaitForChild("TideTrident"):Clone() end
 local model=Instance.new("Model")
 model.Name=id
 local function part(cf,x,y,z,col,shape)
    local p=Instance.new("Part")
    p.Name=shape or "Trim"
    if shape then p.Shape=Enum.PartType[shape] end
    p.Size=V(x,y,z)
    p.CFrame=cf
    p.Color=Color3.fromHex(col)
    p.Material=(col==cyan or col=="FB53FF") and Enum.Material.Neon or Enum.Material.Metal
    p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true
    p.Parent=model
    return p
 end
 local function orb(x,y,z,r,col)
    return part(C(x,y,z),r,r,r,col,"Ball")
 end
 local function disc(y,w,h,col)
    return part(C(0,y,0)*R(0,0,pi/2),h,w,w,col,"Cylinder")
 end
 local function line(a,b,d,col)
    return part(CFrame.lookAt((a+b)*.5,b)*R(0,pi/2,0),(b-a).Magnitude,d,d,col,"Cylinder")
 end
 disc(0,.24,1.15,ink)
 for i=-3,3 do disc(i*.14,.26,.045,i%3==0 and gold or "24658A") end
 disc(-.59,.32,.12,gold)
 if id=="BubbleGun" or id=="FreezeGun" then
    local ice=id=="FreezeGun"
    local tone=ice and "309AFF" or "FF7433"
    local function barrel(z,d,l,c)
        part(C(0,.67,z)*R(0,pi/2,0),l,d,d,c,"Cylinder")
    end
    barrel(-.48,.79,1.68,ink)
    barrel(-.36,.82,1.08,tone)
    barrel(.32,.62,.24,chrome)
    barrel(-1.3,.61,.82,chrome)
    for i=0,3 do barrel(-.97-i*.19,.72,.09,i%2==0 and cyan or ink) end
    barrel(-1.78,.88,.24,gold)
    barrel(-1.92,.68,.08,ink)
    barrel(-1.97,.46,.05,cyan)
    for _,s in {-1,1} do
        part(C(s*.4,.67,-.36),.09,.28,.75,ink)
        for i=1,3 do part(C(s*.46,.67,-.85+i*.24)*R(.32,0,0),.05,.18,.09,cyan) end
    end
    part(C(0,1.1,-.34),.54,.15,.74,gold)
    if ice then
        for i=-1,1 do part(C(0,1.38,-.34+i*.26)*R(-.45,0,0),.31,.61-math.abs(i)*.21,.18,cyan) end
    else
        orb(0,1.45,-.34,.83,"39CCFF").Transparency=.33
        orb(.1,1.38,-.25,.44,"FB53FF")
        orb(.25,1.66,-.35,.16,chrome)
    end
 elseif id=="ShockTrap" then
    for _,v in {{.46,1.3,.22,ink},{.62,1.68,.19,"852CEA"},{.75,1.73,.08,"FB53FF"},{.84,1.65,.13,ink},{.93,1.23,.08,"C273FF"},{1,.85,.1,ink}} do disc(unpack(v)) end
    for i=0,7 do
        local r=R(0,i*pi/4,0)
        part(r*C(0,.88,.73),.21,.25,.24,gold)
        part(r*C(0,.61,.84),.22,.1,.05,cyan)
    end
    for _,v in {{-.09,1.87,.35},{.1,1.36,.35}} do
        part(C(v[1],v[2],0)*R(0,0,-.52),.23,.78,.2,gold)
        part(C(v[1],v[2],0)*R(0,0,-.52),.12,.69,.22,"FFF79A")
    end
    part(C(0,1.61,0),.72,.2,.24,gold)
 elseif id=="FishingNet" then
    disc(1,.16,1.35,chrome) disc(1.58,.36,.29,gold)
    local function node(i,s) local a=i*pi/8 return V(math.sin(a)*s,2.65+math.cos(a)*s,-(1-s)*1.25) end
    for i=0,15 do
        line(node(i,1),node(i+1,1),.14,i%4==0 and gold or ink)
        line(node(i,1),node(i,0),.033,cyan)
        for _,s in {.35,.68} do line(node(i,s),node(i+1,s),.035,chrome) end
    end
    orb(0,2.65,-1.25,.2,gold)
 else
    local col=id=="GoldenSlap" and gold or "46CFFF"
    disc(.77,.19,.68,chrome)
    disc(1.12,.7,.26,ink) disc(1.27,.8,.13,gold)
    part(C(0,1.81,0),1.16,1,.42,col)
    for i=1,4 do
        local x=(i-2.5)*.29
        local h=2.82-math.abs(i-2.2)*.19
        line(V(x,2.2,0),V(x,h,0),.28,col)
        orb(x,h,0,.28,col)
    end
    line(V(-.42,1.63,0),V(-.85,2.1,0),.4,col)
    orb(-.85,2.1,0,.4,col)
    for i,c in {ink,chrome,id=="GoldenSlap" and "FF6F14" or cyan} do
        part(C(0,1.84,0)*R(0,0,pi/4),.73-i*.14,.73-i*.14,.42+i*.05,c)
    end
 end
 return model
end
return build
