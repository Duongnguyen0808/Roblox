-- Decorative geometry only. No models, code, controllers or tools imported at runtime.
local M={}
local V,CF,A,C=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
local neon,metal=Enum.Material.Neon,Enum.Material.Metal
local sphere,cylinder=Enum.PartType.Ball,Enum.PartType.Cylinder
local gold,blue,cyan,red=C("FFBD38"),C("12335B"),C("61F9FF"),C("AD1139")
local function piece(parent,n,cf,size,col,mat,shape)
 local p=Instance.new("Part")
 p.Name=n p.Size=size p.CFrame=cf p.Color=col p.Material=mat or Enum.Material.SmoothPlastic
 if shape==Enum.PartType.Ball and (size.X~=size.Y or size.X~=size.Z) then
  local smooth=Instance.new("SpecialMesh")
  smooth.MeshType=Enum.MeshType.Sphere
  smooth.Parent=p
 elseif shape then p.Shape=shape end
 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
 p.Parent=parent
 return p
end
local function mesh(p,id,k)
 local m=Instance.new("SpecialMesh")
 m.MeshType=Enum.MeshType.FileMesh m.MeshId="rbxassetid://"..id
 m.Scale=Vector3.one*k m.Parent=p
 return m
end
local function group(parent,name,origin,phase)
 local m=Instance.new("Model")
 m.Name=name m.WorldPivot=origin
 if phase then
  m:SetAttribute("Home",origin)
  m:SetAttribute("Phase",phase)
  m:AddTag("HouseMotion")
 end
 m.Parent=parent
 return m
end
-- Creator Store 116175431 and 93276497804592, relative geometry only.
local armor={
 {"Head",0.037,1.764,0,"13158197"},
 {"Left Arm",-1.464,0.264,0,"29521332"},
 {"Left Leg",-0.463,-1.737,0,"29521405"},
 {"Right Arm",1.537,0.264,0,"29521422"},
 {"Right Leg",0.537,-1.736,0,"29521467"},
 {"Torso",0,0,0,"29526648"},
}
local throne={
 {"BackFrame",0,2.515,1.731,"94588188197105"},
 {"Crest",0,5.837,1.543,"111492260740158"},
 {"Frame",0,1.697,0.254,"115615981202090"},
 {"Lion",0,1.25,-1.51,"92994656176631"},
 {"OrnamentTrim",0,5.71,1.781,"78426982386413"},
 {"Trim",0,2.43,1.32,"117600403784119"},
 {"Upholstery",0,2.385,0.201,"107810979719916"},
}
local function guard(parent,origin,s)
 local g=group(parent,"Sentinel",origin,s)
 local k=1.64
 local c=origin*CF(0,4.95,0)
 for _,o in armor do
  local p=piece(g,o[1],c*CF(o[2]*k,o[3]*k,o[4]*k),Vector3.one*k,if o[1]=="Head" or o[1]:find("Arm") then gold else blue,metal)
  mesh(p,o[5],k)
 end
 piece(g,"Plume",c*CF(0,4.6,.56)*A(-.55,0,0),V(.73,2.5,1.12),red,nil,sphere)
 piece(g,"Cloak",c*CF(0,-.28,1.34)*A(-.16,0,0),V(4.55,4.65,.3),red,Enum.Material.Fabric)
 piece(g,"Shield",c*CF(-s*2.45,-.44,-1.35)*A(0,0,.785),V(3.14,3.14,.43),gold,metal)
 piece(g,"Enamel",c*CF(-s*2.45,-.44,-1.63)*A(0,0,.785),V(2.69,2.69,.24),blue)
 piece(g,"Star",c*CF(-s*2.45,-.44,-1.82)*A(0,0,.785),V(1,1,.31),cyan,neon)
 piece(g,"Spear",c*CF(s*2.65,.5,-1),V(.24,9.9,.24),gold,metal)
 piece(g,"Blade",c*CF(s*2.65,6,-1)*A(0,0,.785),V(1.3,1.3,.44),cyan,neon)
end
local function court(parent,c)
 local f=c*CF(-12,if c.Position.Y>20 then -16.63 else -16.88,0)*A(0,-math.pi/2,0)
 local room=group(parent,"RoyalCourt",f)
 piece(room,"Carpet",f*CF(0,.075,-7),V(8,.12,22),red,Enum.Material.Fabric)
 for _,s in {-1,1} do
  piece(room,"Border",f*CF(s*3.68,.16,-7),V(.18,.06,22),gold)
  piece(room,"Standard",f*CF(s*5.7,5,1),V(.25,10,.25),gold,metal)
  piece(room,"Silk",f*CF(s*5.7,6.5,1),V(3,6,.21),red,Enum.Material.Fabric)
  piece(room,"Seal",f*CF(s*5.7,6.5,.8)*A(0,0,.785),V(1.4,1.4,.25),gold,metal)
  piece(room,"Finial",f*CF(s*5.7,10.35,1),V(1,1,1),cyan,neon,sphere)
 end
 for _,o in throne do
  local p=piece(room,o[1],f*CF(o[2]*1.14,2.43+o[3]*1.14,o[4]*1.14),Vector3.one,if o[1]=="Upholstery" then red else gold,metal)
  mesh(p,o[5],1.14)
 end
end
-- Creator Store 9134945007, use only the textured paper lantern geometry.
local function lantern(parent,origin,phase,height)
 local g=group(parent,phase and "SkyLantern" or "WallLantern",origin,phase)
 local h=height or 3.8
 local paper=piece(g,"Paper",origin,V(.88*h,h,.88*h),C("FF6234"))
 mesh(paper,"9134944797",h/50).TextureId="rbxassetid://9134944911"
 for _,s in {-1,1} do
  piece(g,"Ferrule",origin*CF(0,h*.417*s,0)*A(0,0,math.pi/2),V(.09*h,.51*h,.51*h),gold,metal,cylinder)
  piece(g,"Filigree",origin*CF(0,h*.22*s,0)*A(0,0,math.pi/2),V(.022*h,.84*h,.84*h),gold,metal,cylinder)
 end
 piece(g,"Bead",origin*CF(0,-h*.555,0),Vector3.one*h*.145,gold,nil,sphere)
 piece(g,"Tassel",origin*CF(0,-h*.747,0)*A(0,0,math.pi/2),V(h*.32,h*.1,h*.1),C("DC2434"),nil,cylinder)
 local beam=Instance.new("PointLight")
 beam.Color=C("FFAC48") beam.Range=if phase then 7 else 5
 beam.Brightness=.85 beam.Shadows=false beam.Parent=paper
 if not phase then
  piece(g,"Cord",origin*CF(0,h*.65,0),V(.1,h*.45,.1),gold,metal)
 end
end
local function dragon(parent,c,topY)
 local violet,night,ice=C("6926BA"),C("211447"),C("83FDFF")
 local g=group(parent,"AstralWyrm",c)
 local function orb(name,cf,size,col,mat) return piece(g,name,c*cf,size,col,mat,sphere) end
 -- One rising coil. Cross the front above its lintel and end at the roof.
 local wave=math.max(0,topY-18)
 local keys={V(-38,-8-wave*.82,0),V(-38,-6-wave*.72,30),V(12,-4-wave*.6,31),V(39,-2-wave*.24,29),V(40,3.3,15),V(40,4.3,0),V(40,3.3,-23),V(33,2,-30),V(-28,5,-30),V(-34,8,-21),V(-34,9,13),V(-22,11,24),V(5,12,24),V(20,13,15),V(24,15,5)}
 local points={}
 for j=1,#keys-1 do
  local a,b,d,e=keys[math.max(1,j-1)],keys[j],keys[j+1],keys[math.min(#keys,j+2)]
  local n=math.ceil((d-b).Magnitude/5.5)
  for k=0,n-1 do
   local t=k/n
   table.insert(points,.5*(2*b+(d-a)*t+(2*a-5*b+4*d-e)*t*t+(-a+3*b-3*d+e)*t*t*t))
  end
 end
 table.insert(points,keys[#keys])
 for j=2,#points do
  local a,b=points[j-1],points[j]
  local f=CFrame.lookAt((a+b)/2,b)
  local w=1+4.6*math.min(1,j/20)
  local length=(a-b).Magnitude
  orb("Scale",f,V(w,w,length+w*.86),if j%2==0 then violet else C("53259A"))
  if j%2==0 then
   piece(g,"Spine",c*f*CF(0,w*.5,0)*A(-.78,0,0),V(.82,w*.48,w*.48),if j%4==0 then gold else C("339ED9"),if j%4==0 then metal else neon)
  end
 end
 local h=CF(25,16,4)*A(0,-1.22,0)*A(-.16,0,0)
 orb("Chest",CF(23,11,5)*A(0,0,.12),V(7.6,9.5,12.5),violet)
 orb("Breastplate",CF(25.6,11,5),V(3.5,7.8,8.4),C("BB8EFF"))
 for j=0,2 do
  orb("Collar",CF(27.15,10+j*1.4,5),V(.64,.45,6-j*.3),gold,metal)
 end
 orb("Brow",h,V(10,8.7,10),violet)
 orb("Jaw",h*CF(0,-2.2,-5),V(7,2.9,9),C("BC9CFB"))
 orb("Mouth",h*CF(0,-1.16,-6),V(7.5,1,8),night)
 orb("Snout",h*CF(0,.1,-5.6),V(7.8,3.4,9.1),violet)
 for _,s in {-1,1} do
  orb("Nostril",h*CF(s*1.95,1.14,-8.5),V(1.27,.7,1.8),night)
  orb("Eye",h*CF(s*3.28,1.3,-3.32)*A(0,-s*.6,s*.42),V(2.85,1.32,1.32),ice,neon)
  orb("Pupil",h*CF(s*3.53,1.3,-3.86),V(.4,1,.58),night)
  orb("Mane",h*CF(s*3.65,2,1)*A(-.8,0,-s*.53),V(2.6,9,2.5),C("CD89FF"))
  orb("Horn",h*CF(s*2.7,5,1.5)*A(.55,0,-s*.37),V(1.3,8,1.3),gold,metal)
  orb("Antler",h*CF(s*4.1,6.6,1.3)*A(-.43,0,-s*.58),V(.74,4,.74),gold,metal)
  orb("Fang",h*CF(s*2.56,-1.1,-7.1),V(.87,2.5,.92),C("FFFBD6"))
  orb("Whisker",h*CF(s*5.7,.48,-7.2)*A(0,s*.37,s*.17),V(7.5,.34,.42),gold,neon)
  local paw=CF(25,4,5+s*5)
  orb("Leg",paw*CF(-1,3,0)*A(0,0,.32),V(4,10,4),violet)
  orb("Paw",paw*CF(1,-1,0),V(6,3,4.5),violet)
  for k=-1,1 do orb("Claw",paw*CF(3,-1.5,k*1.28),V(3.4,1,1),gold) end
 end
 piece(g,"Crest",c*h*CF(0,3,-3.5)*A(0,0,.785),V(2,2,1),ice,neon)
end
function M.decorate(parent,deck,i,top)
 local center=deck.Crown.Position
 local c=CF(center)*A(0,if center.X>0 then math.pi else 0,0)
 if i==2 then
  for _,s in {-1,1} do lantern(parent,c*CF(deck.Crown.Size.X*.5+1.45,-5.87,s*23.12),nil,2.35) end
  if not top then return end
  for _,s in {-1,1} do for k=-1,1 do
   lantern(parent,c*CF(22*k,1.5+3*k+2*s,s*30),k*2+s*.7)
  end end
 elseif i==5 and top then
  dragon(parent,c,center.Y)
 elseif i==6 then
  if deck:FindFirstChild("Stand_1") then
   for _,s in {-1,1} do
    local origin=c*CF(deck.Crown.Size.X/2+4,-17.22,s*10.6)*A(0,-math.pi/2-s*.1,0)
    piece(parent,"Podium",origin*CF(0,.24,0)*A(0,0,math.pi/2),V(.48,5,5),gold,metal,cylinder)
    guard(parent,origin,s)
   end
  end
  if top then court(parent,c) end
 end
end
return M