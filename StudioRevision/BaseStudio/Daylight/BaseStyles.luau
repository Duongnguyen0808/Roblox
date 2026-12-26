-- Same palette and geometry in the shop viewport and the authoritative world.
local Regalia=require(game.ReplicatedStorage.Modules.Config:WaitForChild('HouseRegalia'))
local Styles={}
local C=Color3.fromHex
local V=Vector3.new
local function style(name,cost,wall,roof,edge,glass,detail)
 return {name=name,cost=cost,wall=C(wall),roof=C(roof),edge=C(edge),glass=C(glass),detail=detail}
end
Styles.list={
 style("Nhà ven sông",0,"FFF9EB","FFA948","FFE49A","49C7FF","Mái bằng • Bục cá nguyên bản"),
 style("Bến đèn lồng",250,"F5CF94","9C3328","FFB045","FFBD54","Sáu đèn lồng bay • Lầu gỗ hai mái"),
 style("Vịnh tương lai",1420,"D0F7FF","073855","15B9D7","39FFF2","Nhà kính • Cánh thép • Lõi năng lượng"),
 style("Điện ngọc trai",416000,"FFE1CD","E03568","FFC771","55FCFE","Vỏ sò khổng lồ • Vườn san hô"),
 style("Tinh vân",34200000,"443B80","151638","C57FFF","58E6FF","Rồng tinh tú • Hành tinh và vệ tinh"),
 style("Đế cung",880000000,"FFF2C4","064984","FFB926","4AF5FF","Cận vệ • Ngai vàng • Vương miện"),
}
function Styles.rank(d)
 local tier=math.clamp(math.floor(tonumber(d.HouseTier) or 1),1,#Styles.list)
 return tier, math.clamp(math.floor(tonumber(d.HouseLook) or tier),1,tier)
end
function Styles.decide(d,op,i,expected)
 local tier,look=Styles.rank(d)
 if type(i)~="number" or not Styles.list[i] or expected~=tier then return nil,"Hãy xem lại cấp hiện tại." end
 if op=="Equip" and i<=tier and i~=look then return 0 end
 if op~="Buy" or i~=tier+1 then return nil,"Cần mua theo thứ tự." end
 local cost=Styles.list[i].cost
 if d.Cash<cost then return nil,"Chưa đủ tiền." end
 return cost
end
function Styles.bonus(tier) return 2^(tier-1),16-tier end
function Styles.time(seconds)
 seconds=math.floor(seconds+.5)
 if seconds>=3600 then return string.format("%d:%02d:%02d",math.floor(seconds/3600),math.floor(seconds/60)%60,seconds%60) end
 return string.format("%d:%02d",math.floor(seconds/60),seconds%60)
end
local function block(parent,name,cf,size,color,material,shape)
 local p=Instance.new("Part")
 p.Name=name
 p.Anchored=true
 p.CanCollide=false
 p.CanTouch=false
 p.CanQuery=false
 p.Size=size
 p.CFrame=cf
 p.Color=color
 p.Material=material or Enum.Material.SmoothPlastic
 if shape==Enum.PartType.Ball and (size.X~=size.Y or size.X~=size.Z) then
  local smooth=Instance.new("SpecialMesh")
  smooth.MeshType=Enum.MeshType.Sphere
  smooth.Parent=p
 elseif shape then p.Shape=shape end
 p.Parent=parent
 return p
end
local neon=Enum.Material.Neon
local metal=Enum.Material.Metal
local cyl=Enum.PartType.Cylinder
local turn=CFrame.Angles(0,0,math.pi/2)
local function tint(p,color)
 local old=p:GetAttribute("HouseOriginal")
 if color then
  if not old then p:SetAttribute("HouseOriginal",p.Color) end
  p.Color=color
 elseif old then
  p.Color=old
  p:SetAttribute("HouseOriginal",nil)
 end
end
-- Local crown axes: +X faces the river, Z spans the facade.
local function canopy(deck,i,top,add)
 local crown=deck.Crown
 local cfg=Styles.list[i]
 local wall,roof,edge,glass=cfg.wall,cfg.roof,cfg.edge,cfg.glass
 local cf=CFrame.new(crown.Position)*CFrame.Angles(0,crown.Position.X>0 and math.pi or 0,0)
 local front=crown.Size.X*.5
 local ball=Enum.PartType.Ball
 local rad=math.rad
 local function P(name,x,y,z,w,h,d,c,mat,tilt,shape)
  return add(name,cf*CFrame.new(x,y,z)*CFrame.Angles(rad(tilt or 0),0,0),V(w,h,d),c,mat,shape)
 end
 local function disk(x,y,z,r,h,c,m)
  return add("Drum",cf*CFrame.new(x,y,z)*turn,V(h,2*r,2*r),c,m,cyl)
 end
 local function jewel(x,y,z,size,c)
  return P("Gem",x,y,z,size,size,size,c,neon,45)
 end
 local function crystal(x,y,z,h,angle,c)
  -- Geometry only, Creator Store 9558231982. No external scripts or textures.
  local a=P("Spire",x,y,z,h*.68,h,h*.5,c,Enum.Material.Glass,angle)
  local mesh=Instance.new("SpecialMesh")
  mesh.MeshType=Enum.MeshType.FileMesh
  mesh.MeshId="rbxassetid://9558210475"
  mesh.Scale=Vector3.one*h/7.0134
  mesh.Parent=a
  return a
 end
 local function orbit(x,y,z,r,tilt,c,width)
  local center=cf*CFrame.new(x,y,z)*CFrame.Angles(rad(tilt),0,0)
  for k=0,19 do
   local a=k*math.pi/10
   add("Orbit",center*CFrame.Angles(0,a,0)*CFrame.new(r,0,0),V(width,width,.32*r),c,neon)
  end
 end
 local function sparkle(x,y,z,size)
  local a=P("Starlight",x,y,z,6,.1,size,glass)
  a.Transparency=1
  local stars=Instance.new("ParticleEmitter")
  stars.Texture="rbxasset://textures/particles/sparkles_main.dds"
  stars.Rate=if i>=5 then 8 else 4
  stars.Lifetime=NumberRange.new(1.6,2.7)
  stars.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.4,1.45),NumberSequenceKeypoint.new(1,0)})
  stars.Speed=NumberRange.new(1.5,4)
  stars.SpreadAngle=Vector2.new(28,35)
  stars.LightEmission=.85
  stars.LightInfluence=0
  stars.Color=ColorSequence.new(glass,edge)
  stars.Parent=a
 end
 -- Repeated level trim never covers the middle doorway or sign.
 for _,s in {-1,1} do
  P("Belt",0,-.65,s*25.72,2*front,.45,.44,edge,metal)
  P("Pier",front-.95,-8.5,s*24.5,2.25,16,2.35,roof)
  if i~=2 then P("Light",front+.24,-8.25,s*24.5,.19,11.4,.36,glass,neon) end
  P("Cap",front-.45,-1.6,s*24.5,3.7,1.55,3.3,edge,metal)
  if i==2 then
   P("Bracket",front+.55,-3.96,s*23.12,2.75,.28,.45,edge,metal)
  elseif i==3 then
   P("Fin",front-.2,-3.55,s*19.72,2.7,.65,10.5,wall,metal)
   P("Blade",front+1.2,-3.55,s*19.72,.18,.22,10.5,glass,neon)
  elseif i==4 then
   for j=-1,1 do P("Petal",front+.3,-3.3,19.6*s+j*2,1.7,2.85,2.2,if j==0 then glass else edge,nil,-j*29,ball) end
  else
   P("Bracket",front+.3,-3.45,s*19.6,1,3.14,3.14,edge,metal,45)
   P("Inset",front+.85,-3.45,s*19.6,.24,2.52,2.52,roof,nil,45)
   jewel(front+1.1,-3.45,s*19.6,1.55,glass)
   for _,x in {-front+3,0,front-4} do
    P("Buttress",x,-8.7,s*25.45,2.2,16.7,1.25,roof)
    P("Vein",x,-8.7,s*26.15,.42,13,.23,glass,neon)
   end
  end
 end
 if not top then return end
 P("Eave",0,.56,0,2*front+1.5,1.1,54,roof)
 P("Rim",0,1.19,0,2*front+1.7,.23,54.2,edge,metal)
 if i>=3 then
  P("Inlay",0,1.38,0,2*front-.85,.22,51.8,roof)
  for _,z in {-24.7,24.7} do P("Filigree",0,1.51,z,front*2-3,.08,.2,glass,neon) end
 end
 local function pagoda(x,y,z,w,d,h)
  for _,s in {-1,1} do
   local a=s*math.atan(h/(d/2))
   local slope=cf*CFrame.new(x,y+h*.5,z+s*d*.25)*CFrame.Angles(a,0,0)
   add("Tiles",slope,V(w,1.1,math.sqrt(h*h+d*d/4)),roof)
   add("Gilt",slope*CFrame.new(w/2,.1,0),V(.5,1.25,math.sqrt(h*h+d*d/4)),edge,metal)
   P("Gable",x,y+h/2,z+s*d/4,w-.4,h,d/2,wall,nil,0,Enum.PartType.Wedge).CFrame=cf*CFrame.new(x,y+h/2,z+s*d/4)*CFrame.Angles(0,s==1 and math.pi or 0,0)
   P("Tip",x,y+.7,z+s*d/2,w+1,1,4.7,roof,nil,-s*24)
  end
  P("Ridge",x,y+h+.42,z,w+1,.7,1,edge,metal)
 end
 if i==2 then
  pagoda(0,1.45,0,front*2+2,52,7)
  P("Loft",6,9,0,29,4.6,15,roof,Enum.Material.Wood)
  for z=-5,5,5 do P("Lamp",20.6,9,z,.25,2,3,glass,neon) end
  pagoda(6,11,0,33,23,4)
 elseif i==3 then
  -- Streamlined glass observatory with four swept wings.
  disk(4,2,0,17,2,roof)
  P("Atrium",4,6,0,30,11,30,glass,Enum.Material.Glass,0,ball)
  disk(4,4,0,15.3,.65,edge,neon)
  disk(4,10,0,8.5,1,wall)
  for _,s in {-1,1} do
   for j=0,1 do
    local z=s*(18+j*5)
    P("Wing",0,5-j,z,2*front-4,10-j*2,3,wall,metal,-s*34)
    P("Neon",0,5-j+(5-j)*math.cos(rad(34)),z-s*(5-j)*math.sin(rad(34)),2*front-4,.26,2.5,glass,neon,-s*34)
   end
  end
  orbit(4,14,0,11,0,glass,.44)
  sparkle(4,10,0,15)
  jewel(4,14,0,3.2,edge)
 elseif i==4 then
  -- Seven fluted valves cradle a luminous pearl.
  for k=-3,3 do
   local a=rad(21*k)
   local c=if k%2==0 then roof else C("FF886D")
   P("Shell",7,4+10*math.cos(a),10*math.sin(a),6,23,7.7,c,nil,21*k,ball)
   P("Flute",9.9,4+10*math.cos(a),10*math.sin(a),1,20,.8,edge,nil,21*k,ball)
  end
  P("Pearl",18,9,0,14,14,14,C("FFEBE7"),Enum.Material.Glass,0,ball)
  disk(18,3,0,8,2,edge,metal)
  for _,s in {-1,1} do
   for j=0,2 do
    local x=24-j*21
    P("Coral",x,6,21*s,2,11,2,roof,nil,12*s)
    for _,k in {-1,1} do
     P("Reef",x,8,s*21+k*2,1.7,6,1.7,C("FF876A"),nil,k*51)
     jewel(x,10,s*21+k*4,1.35,glass)
    end
   end
  end
  sparkle(20,8,0,24)
 elseif i==5 then
  disk(4,2,0,17,2,wall)
  disk(4,3.35,0,14,.56,glass,neon)
  disk(4,4,0,12,1,roof)
  P("Planet",4,16,0,19,19,19,C("8541EE"),Enum.Material.Glass,0,ball)
  orbit(4,16,0,16,24,glass,.56)
  orbit(4,16,0,18,24,edge,.23)
  local moon=P("Moon",5,23,16,4,4,4,C("FFCA75"),neon,0,ball)
  moon:SetAttribute("OrbitCenter",cf*CFrame.new(4,16,0)*CFrame.Angles(rad(24),0,0))
  game:GetService("CollectionService"):AddTag(moon,"HouseSatellite")
  for _,s in {-1,1} do
   for _,x in {-18,17} do
    disk(x,2,s*20,5,2,edge,metal)
    crystal(x,6,s*20,10,-14*s,edge)
    jewel(x,19,s*22,1.4,glass)
   end
  end
  sparkle(12,11,0,44)
 else
  -- Twin lighthouse turrets flanking a crowned trident.
  for _,s in {-1,1} do
   for _,x in {-21,22} do
    local z=19*s
    local y=if x>0 then 11 else 16
    disk(x,y/2,z,5.1,y,wall)
    disk(x,2.4,z,5.75,2,edge,metal)
    disk(x,3.6,z,5.42,.45,roof)
    P("Oculus",x+5,y*.57,z,.5,3,3,edge,metal,0,cyl)
    P("Lens",x+5.31,y*.57,z,.24,2.1,2.1,glass,neon,0,cyl)
    disk(x,y,z,5.8,1.5,edge,metal)
    disk(x,y+3,z,4.25,5,glass,neon)
    for k=0,5 do
     local a=k*math.pi/3
     P("Rib",x+4.3*math.cos(a),y+3,z+4.3*math.sin(a),.74,5,.74,roof)
    end
    disk(x,y+5.5,z,5.3,1,edge,metal)
    P("Dome",x,y+5.5,z,9,9,9,edge,metal,0,ball)
    jewel(x,y+11,z,1.9,glass)
   end
  end
  disk(-1,3,0,15,4,edge,metal)
  P("Palace",-1,8.5,0,28,16,28,roof,Enum.Material.Glass,0,ball)
  disk(-1,7,0,14,.65,glass,neon)
  for j=-1,1 do
   local y=if j==0 then 30 else 24
   P("Tine",15,y/2,j*8,2,y,1.9,edge,metal)
   P("Point",15,y,j*8,3,4.6,4.6,edge,metal,45)
   jewel(16.7,y,j*8,2,glass)
  end
  P("Fork",15,14,0,2,2.4,17,edge,metal)
  for _,s in {-1,1} do
   P("Crest",15,17,s*12,1.4,2.2,11,edge,metal,-s*36)
  end
  disk(18,2,0,5,1.6,edge,metal)
  crystal(18,9,0,13,0,glass)
  orbit(0,21,0,18,0,C("FFE082"),.32)
  sparkle(16,16,0,38)
 end
end
-- Keep the original colliders. Only the shell around the opening is rendered.
local function bay(face,cfg,add)
 local sign=math.sign(face.Position.X)
 local function tile(name,x,y,z,dx,dy,dz,col,mat)
  return add(name,CFrame.new(face.Position+V(-sign*x,y,z)),V(dx,dy,dz),col,mat)
 end
 local wall,edge,frame=cfg.wall,cfg.edge,cfg.roof
 -- Face spans y=-6..6, glass opening is -1.9..4.9.
 local border=(face.Size.Z-6.6)/2
 for _,side in {-1,1} do
  tile("Reveal",0,0,side*(3.3+border/2),1,12,border,wall)
  tile("Casing",0,1.5,side*3.29,1.32,7.12,.32,frame,metal)
  tile("Casing",0,1.5+side*3.4,0,1.32,.32,6.3,frame,metal)
 end
 tile("Apron",0,-3.95,0,1,4.1,6.6,wall)
 tile("Spandrel",0,5.45,0,1,1.1,6.6,wall)
 tile("Pane",0,1.5,0,.12,6.48,6.28,C("98E5FF")).Transparency=.82
 tile("Mullion",0,1.5,0,.3,6.5,.15,frame,metal)
 tile("Transom",0,3.15,0,.32,.16,6.34,frame,metal)
 tile("Sill",.15,-2.03,0,1.84,.25,7.25,edge,metal)
end
function Styles.paint(deck,i,top)
 local prev=deck:FindFirstChild("HouseTrim")
 if prev then prev:Destroy() end
 local cfg=Styles.list[i]
 local wall,roof,edge,glass=cfg.wall,cfg.roof,cfg.edge,cfg.glass
 local colors={Face=wall,Accent=roof,Pillar=edge,Header=roof,Lintel=edge,Bar=edge,Sky=glass,Window=roof,Crown=edge,Roof=roof}
 local oldBays=deck:FindFirstChild("HouseWindows")
 if oldBays then oldBays:Destroy() end
 local bays=Instance.new("Folder")
 bays.Name="HouseWindows"
 local trim=Instance.new("Folder")
 trim.Name="HouseTrim"
 local function add(n,cf,sz,c,m,s) return block(trim,n,cf,sz,c,m,s) end
 for _,p in deck:GetDescendants() do
  if not p:IsA("BasePart") then continue end
  if p.Parent==deck and (p.Name=="Face" or p.Name=="Sky" or p.Name=="Window" or p.Name=="Bar") then
   p.Transparency=1
   if p.Name=="Face" then
    bay(p,cfg,function(...) return block(bays,...) end)
   end
   continue
  end
  if p.Parent==deck and p.Name=="Pillar" then
   p.Transparency=1
   local cf=CFrame.new(p.Position-V(math.sign(p.Position.X)*.4,.96,0))
   block(bays,"Doorpost",cf,V(1.85,12.06,1.25),roof,metal)
   block(bays,"Inlay",cf*CFrame.new(-math.sign(p.Position.X)*.94,0,0),V(.14,11,.23),edge,metal)
   continue
  end
  local color=colors[p.Name]
  if p.Parent.Name=="Sun" and p.Size.Magnitude>13 and p.Transparency==0 and not p:FindFirstChildWhichIsA("SurfaceGui") then
   color=if p.Size.Y<.2 then roof elseif p.Size.Y<1 then edge else wall
  end
  if p.Name:match("^Stand_%d+$") then
   color=roof
   if i>1 then
    local cf=CFrame.new(p.Position)
    if i==2 then
     for _,z in {-3.95,3.95} do add("Band",cf*CFrame.new(0,.32,z),V(8.6,.55,.32),edge,metal) end
    else
     local h=1.6+(i-3)*.55
     if i==5 then
      add("Gravity",cf*CFrame.new(0,.87,0)*turn,V(.19,6.3,6.3),edge,neon,cyl)
     elseif i==6 then
      for _,side in {-1,1} do add("Crown",cf*CFrame.new(3.8*side,3.7,0)*CFrame.Angles(0,0,.785),V(1,1,1),glass,neon) end
     end
     local tube=add("Glass",cf*CFrame.new(0,.72+h/2,0)*turn,V(h,7.65,7.65),glass,Enum.Material.SmoothPlastic,cyl)
     tube.Transparency=.81
     for _,y in {.7,h+.72} do
      local rim=add("Halo",cf*CFrame.new(0,y,0)*turn,V(.13,7.92,7.92),edge,metal,cyl)
      if y>1 then rim.Transparency=.91 end
     end
     if i>=4 then
      if i>=5 then add("Light",cf*CFrame.new(0,.31,-math.sign(p.Position.Z-deck.Crown.Position.Z)*4.27),V(5.6,.13,.12),glass,neon) end
      for _,x in {-3.8,3.8} do add("Clasp",cf*CFrame.new(x,.72+h/2,0),V(.29,h+.22,.34),edge,metal) end
     end
    end
   end
  elseif p.Name=="Top" and p.Parent.Name:match("^Stand_") then color=glass end
  if color then tint(p,i>1 and color or nil) end
 end
 local cap=deck.Crown
 block(bays,"Soffit",CFrame.new(cap.Position-V(0,.82,0)),V(cap.Size.X-.98,.55,51.3),roof)
 bays.Parent=deck
 if i==1 then trim:Destroy() return end
 if deck:FindFirstChild("Crown") then canopy(deck,i,top,add) end
 Regalia.decorate(trim,deck,i,top)
 trim.Parent=deck
end
return Styles
