-- All geometry is local to a ViewportFrame. Units below the surface use negative Y.
local View={}
local vec=Vector3.new
local cf=CFrame.new
local rad=math.rad
local rgb=Color3.fromHex
local function part(parent,name,pos,scale,color,ball,glow)
 local p=Instance.new("Part")
 p.Name=name
 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
 p.Size=scale p.Color=rgb(color)
 p.Material=if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
 if ball then p.Shape=Enum.PartType.Ball end
 p.CFrame=cf(pos) p.Parent=parent
 return p
end
local function group(parent,name)
 local g=Instance.new("Model")
 g.Name=name g.Parent=parent
 return g
end
local function orb(m,x,y,z,a,b,c,color,glow)
 return part(m,"Pebble",vec(x,y,z),vec(a,b,c),color,true,glow)
end
local function beam(m,x,y,z,a,b,c,color,angle)
 local p=part(m,"Beam",vec(x,y,z),vec(a,b,c),color)
 if angle then p.CFrame*=CFrame.Angles(0,0,rad(angle)) end
 return p
end
local function boat(scene)
 local g=group(scene,"Raft")
 for i=-3,3 do
  local plank=beam(g,i,0,0,.94,.78,9,if i%2==0 then "DE9045" else "F5BD67")
  if i==0 then g.PrimaryPart=plank end
 end
 for _,z in {-3,3} do beam(g,0,.4,z,7,.25,.4,"66422E") end
 beam(g,0,3,-2,.3,6,.3,"6B4034")
 beam(g,1.2,5.3,-2,2.5,1.4,.15,"FF604C")
 orb(g,0,1.1,1.1,1.5,1.7,1.5,"FFB428")
 orb(g,0,2.5,1.1,1.8,1.8,1.8,"103456")
 return g
end
local function island(g,x,z)
 orb(g,x,-1,z,25,5,18,"F1C682")
 orb(g,x,1,z,20,4,16,"48AE83")
 beam(g,x,6,z,1,10,1,"A55B39",-13)
 for j=1,6 do
  local a=j*math.pi/3
  local leaf=orb(g,x+1+math.sin(a)*3,10,z+math.cos(a)*3,2.4,1.4,9,if j%2==0 then "4ACA74" else "35A66F")
  leaf.CFrame*=CFrame.Angles(0,a,0)
 end
end
local function surface(v,g)
 v.raft=boat(g)
 beam(g,0,-1.2,-90,700,2,760,"159BAD")
 for j=1,105 do
  local p=beam(g,(j*43%130)-65,-.16,-(j*37%212),j%5+1,.08,.4,"A7FAF2")
  p.Transparency=.3
 end
 for _,z in {8,-57,-135,-190} do
  island(g,if z%2==0 then -51 else 52,z)
 end
 for i=0,3 do
  local z=-60*i
  for _,x in {-9,9} do
   orb(g,x,0,z,2.4,1.6,2.4,"FF6241")
   beam(g,x,1.3,z,.8,2,.8,"FFFCDF")
   orb(g,x,2.55,z,1,1,1,"FFCE55",true)
  end
 end
 beam(g,0,.6,10,17,1.5,8,"AE6044")
end
local function reef(v,g)
 beam(g,46,-15,-15,300,120,2,"075277")
 beam(g,46,4,-3,220,8,15,"4DC9CE")
 beam(g,46,-33,0,220,7,18,"145269")
 for i=0,37 do
  local x=i*3-7
  local h=(i*17%9)+4
  orb(g,x,-30,-7,10,h*2,6,if i%2==0 then "0B7280" else "0B6579")
  orb(g,x,-30.5,0,6,4+i%4,6,"207982")
  if i%2==0 then
   for j=-1,1 do
    beam(g,x+j*.7,-27.5,-2,.5,2+(i+j)%3,.5,if i%4==0 then "FF8A76" else "4CD4AB",-j*23)
   end
  end
 end
 for i=1,70 do
  orb(g,i*27%111,-(i*19%31),-5,.23,.23,.23,"87EBEC")
 end
 beam(g,4,-3,0,.25,7,.25,"FBC961")
 orb(g,4,-6,0,1.4,1.4,1.4,"FCDF91",true)
 local diver=group(g,"Diver")
 diver.PrimaryPart=beam(diver,0,0,0,1.8,1.45,1.2,"FFB52B")
 orb(diver,.76,.6,0,2.2,2.2,1.8,"102842")
 orb(diver,1.23,.64,.64,1.48,1.13,.58,"8EFAFF",true)
 beam(diver,-.45,.89,0,1.65,.46,1.23,"FF7137")
 for j=-1,1,2 do beam(diver,-1.44,j*.42,0,1.35,.44,.6,"FFE047",-j*18) end
 v.diver=diver
 local fish=group(g,"Catch")
 fish.PrimaryPart=orb(fish,0,0,0,3,1.8,1.3,"FF792E")
 orb(fish,-1.65,0,0,1,1.5,.5,"FFA534")
 orb(fish,-.33,0,0,.58,1.87,1.37,"FFF7D8")
 orb(fish,.8,.17,.58,.4,.4,.3,"123754")
 v.fish=fish
 local boundary=beam(g,47,-8,-2,98,.12,.1,"67ECD6")
 boundary.Transparency=.34
 local sanctuary=orb(g,55,-17,-1,8,8,.35,"71FADB")
 sanctuary.Transparency=.64
 v.tablet=beam(g,55,-17,0,3.5,4.6,1,"FFE39B")
 beam(g,55,-17,.65,2.4,.5,.2,"60667B")
 beam(g,55,-17,.65,.5,2.4,.2,"60667B")
 for j=-2,2 do
  local l=orb(g,87+j*.75,-22.7,-.8,1.7,3.8,1.2,"C798FF")
  l.CFrame*=CFrame.Angles(0,0,rad(-j*20))
 end
 v.pearl=orb(g,87,-22,0,1.9,1.9,1.9,"FFFCE1",true)
 local helm=group(g,"EmptyHelmet")
 helm.PrimaryPart=beam(helm,0,0,0,2.7,3.3,2,"394366")
 orb(helm,0,1.45,0,4,3.6,3,"CA6E48")
 orb(helm,0,1.55,1.1,3.2,2.5,1.25,"191832")
 for j=-1,1,2 do
  orb(helm,j*.62,1.46,1.8,.65,.56,.35,"FF5657",true)
  beam(helm,j*1.9,-.44,0,.78,3.5,1,"80B797",j*24)
  beam(helm,j*.7,-2,0,.6,2,1,"428775",-j*10)
 end
 v.helm=helm
 v.lane=beam(g,0,0,0,20.6,5,.2,"FF5038")
 v.lane.Material=Enum.Material.Neon
 v.danger=orb(g,0,0,0,8,8,.25,"FF6146",true)
 for j=-2,2 do beam(g,72+j*1.26,-25.3,0,.85,6,.9,"A866BB",-j*13) end
 orb(g,72,-22,0,4.8,3.5,2.2,"402950")
 v.eye=orb(g,72,-22,1.14,2.1,1.5,.8,"FF7947",true)
end

function View.new(frame)
 local v={frame=frame}
 local cam=Instance.new("Camera")
 cam.Parent=frame frame.CurrentCamera=cam v.cam=cam
 frame.Ambient=rgb("D2E1FB") frame.LightColor=rgb("FFF3D8")
 frame.LightDirection=vec(-.4,-.9,-.7)
 function v:draw(s)
  local under=s.mode=="dive"
  if self.under~=under then
   if self.g then self.g:Destroy() end
   self.g=group(frame,"ReefScene") self.under=under
   if under then reef(self,self.g) else surface(self,self.g) end
   frame.BackgroundColor3=rgb(if under then "083C65" else "80DAFA")
  end
  local x,y=s.x,s.y
  local aspect=frame.AbsoluteSize.X/math.max(1,frame.AbsoluteSize.Y)
  if not under then
   cam.FieldOfView=56
   local target=vec(x,0,-y)
   local dir=if s.mode=="return" or s.mode=="home" then -1 else 1
   self.raft:PivotTo(cf(target)*CFrame.Angles(0,if dir<0 then math.pi else 0,0))
   cam.CFrame=CFrame.lookAt(target+vec(0,11,dir*19),target+vec(0,0,-dir*9))
  else
   cam.FieldOfView=32
   local distance=math.max(77,76/math.max(.35,aspect))
   cam.CFrame=cf(math.clamp(x,15,78),-14,distance)
   self.diver:PivotTo(cf(x,-y,3)*CFrame.Angles(0,if s.face==-1 then math.pi else 0,0))
   self.fish:PivotTo(cf(17+math.sin(s.time)*.6,if s.fish then 200 else -13,0))
   self.pearl.Transparency=if s.shell then 1 else 0
   self.tablet.Color=rgb(if s.tablet then "58FFCE" else "FFE39B")
   local a,b=s.mobs[1],s.mobs[2]
   self.helm:PivotTo(cf(a.x,-a.y+math.sin(s.time*3)*.22,0))
   local blink=.42+math.sin(s.time*10)*.1
   self.lane.Transparency=if a.state=="warn" then blink else 1
   self.lane.Position=vec(a.home+(a.dir or 1)*7.8,-a.y,1.9)
   self.danger.Position=vec(b.tx or 72,-(b.ty or 22),1.9)
   self.danger.Transparency=if b.state=="warn" then blink else 1
   self.eye.Color=rgb(if b.state=="rest" then "8F91C8" else "FF7947")
  end
 end
 return v
end
return View
