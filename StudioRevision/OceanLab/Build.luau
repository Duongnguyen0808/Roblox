local model=Instance.new("Model")
model.Name="OceanLab"
local at=CFrame.new(42,.62,-12)*CFrame.Angles(0,math.pi/2,0)
local navy,white,orange,cyan,blue="10294C","E8FAFF","FF851B","45FFF4","177FC0"
local function p(n,x,y,z,w,h,d,c,kind,glow)
 local a=Instance.new("Part")
 a.Name=n a.Anchored=true a.CanCollide=false a.CanTouch=false
 a.Size=Vector3.new(w,h,d) a.Color=Color3.fromHex(c)
 a.Material=glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
 if kind then a.Shape=Enum.PartType[kind] end
 a.CFrame=at*CFrame.new(x,y,z)
 a.Parent=model
 return a
end
local function disc(y,r,h,c,x,z,glow)
 local a=p("Seal",x or 0,y,z or 0,h,r,r,c,"Cylinder",glow)
 a.CFrame*=CFrame.Angles(0,0,math.pi/2)
 return a
end
local function ball(x,y,z,r,c,l) return p("Orb",x,y,z,r,r,r,c,"Ball",l) end
disc(.15,10,.3,navy).CanCollide=true
disc(.34,9.65,.12,cyan,nil,nil,true)
disc(.47,9.4,.18,blue)
disc(.57,8.75,.1,navy)
for i=1,24 do
 local t=i*math.pi/12
 local a=p("Tick",4*math.sin(t),.64,4*math.cos(t),.18,.06,.45,i%3==0 and orange or white)
 a.CFrame*=CFrame.Angles(0,t,0)
end
for _,v in {{1.1,6,1,white},{1.55,6.2,.25,navy},{1.77,5.6,.22,orange},{2,5.2,.27,navy},{2.2,4.8,.15,cyan},{6.75,4.8,.15,cyan},{7,5.3,.38,navy},{7.36,5.5,.36,white},{7.63,4.7,.23,orange},{7.88,3.7,.3,navy},{8.1,2.7,.2,cyan}} do disc(table.unpack(v)) end
local glass=disc(4.47,4.42,4.4,"11CADA")
glass.Transparency=.72 glass.CanCollide=true
ball(0,4.5,0,1.55,"FFB21B")
ball(-.3,4.82,-.58,.38,"FFF5BB",true)
for j=0,2 do
 local tilt=CFrame.Angles(0,0,j*math.pi/3)*CFrame.Angles(1.18,0,0)
 for i=1,24 do
  local f=at*CFrame.new(0,4.5,0)*tilt*CFrame.Angles(0,0,i*math.pi/12)*CFrame.new(1.8,0,0)
  local a=p("Orbit",0,0,0,.091,.49,.091,cyan,nil,true)
  a.CFrame=f
  if i==6+j*4 then ball(0,0,0,.42,"FFFCCE",true).CFrame=f end
 end
end
for _,s in {-1,1} do
 local x=s*3.08
 p("Strut",s*2.19,4.52,.65,.38,4.85,.56,white)
 p("Rail",s*2.19,4.52,.32,.19,4,.1,blue)
 for _,v in {{1.45,1.44,1.55,navy},{2.4,1.4,.43,orange},{3.55,1.14,2,cyan},{4.65,1.42,.35,orange},{5.1,1.35,.62,white},{5.55,.9,.28,navy}} do disc(v[1],v[2],v[3],v[4],x,0) end
 for k=1,4 do p("Gauge",x,2.72+k*.36,-.57,.56,.09,.07,blue) end
 p("Pipe",x,6,0,.44,1,.44,navy)
 p("Elbow",s*2.76,6.53,0,.49,1.4,.49,orange).CFrame*=CFrame.Angles(0,0,-s*.8)
 ball(x,6.2,0,.57,navy)
end
local function sign(obj,txt,color)
 local face=Instance.new("SurfaceGui",obj)
 face.CanvasSize=Vector2.new(720,130) face.LightInfluence=0
 local label=Instance.new("TextLabel",face)
 label.Size=UDim2.fromScale(.96,.9) label.Position=UDim2.fromScale(.02,.05)
 label.BackgroundTransparency=1 label.Font=Enum.Font.FredokaOne
 label.TextColor3=Color3.fromHex(color) label.TextScaled=true label.Text=txt
end
p("Badge",0,7.27,-2.46,6.3,1.24,.26,orange)
sign(p("Title",0,7.27,-2.63,6.05,1.05,.16,navy),"NGHIÊN CỨU",white)
p("Console",0,1.42,-3,3.36,1.66,1.1,white).CanCollide=true
local screen=p("Panel",0,2.28,-3.1,3.76,1.32,.34,navy)
screen.CFrame*=CFrame.Angles(-.56,0,0)
sign(screen,"◈  OCEAN LAB  ◈",cyan)
for i=-2,2 do p("LED",i*.48,1.19,-3.56,.32,.23,.1,i==2 and orange or blue) end
local prompt=Instance.new("ProximityPrompt")
prompt.Name="Research" prompt.ActionText="Xem công nghệ" prompt.ObjectText="Phòng nghiên cứu"
prompt.RequiresLineOfSight=false prompt.MaxActivationDistance=9 prompt.Parent=screen
assert(not workspace:FindFirstChild(model.Name))
model.Parent=workspace
local m=workspace.OceanLab
m.Panel.CFrame=CFrame.new(42,.62,-12)*CFrame.Angles(0,math.pi/2,0)*CFrame.new(0,2.43,-3.48)*CFrame.Angles(.56,0,0)
m.Panel.SurfaceGui.TextLabel.Text="OCEAN LAB"
m.Title.Position-=Vector3.new(.18,0,0)
m.Badge.Position-=Vector3.new(.18,0,0)
m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
local m=workspace.OceanLab
assert(#m:GetDescendants()==161 and m:GetScale()==1)
m.WorldPivot=CFrame.new(42,.62,-12)
m:ScaleTo(1.36)
m:PivotTo(CFrame.new(34,.62,0))
m.Panel.Research.MaxActivationDistance=10


do
local m=workspace.OceanLab
assert(not m:FindFirstChild("Canopy"))
local deck=Instance.new("Model")
deck.Name="Canopy"
local function disc(x,y,z,d,h,c,solid)
 local p=Instance.new("Part")
 p.Shape=Enum.PartType.Cylinder p.Size=Vector3.new(h,d,d)
 p.CFrame=CFrame.new(x,y,z)*CFrame.Angles(0,0,math.pi/2)
 p.Color=Color3.fromHex(c) p.Anchored=true p.CanCollide=solid or false
 p.Material=if c=="4AFBE6" then Enum.Material.Neon else Enum.Material.SmoothPlastic
 p.Parent=deck
 return p
end
disc(43.5,17,0,13,1.4,"0C3556")
disc(43.5,17.65,0,21,.6,"0D3857")
disc(43.5,18,0,21,.14,"4AFBE6")
disc(43.5,18.27,0,21,.46,"BD783B",true)
disc(43.5,18.5,0,20.2,.1,"F3CA82")
for j=0,19 do
 local a=math.pi*j/10
 local x,z=43.5+10.1*math.cos(a),10.1*math.sin(a)
 disc(x,19.1,z,.38,1.5,"123752",true)
 disc(x,19.95,z,.43,.3,"4AFBE6")
 local rail=Instance.new("Part")
 rail.Size=Vector3.new(.22,.23,3.22)
 rail.CFrame=CFrame.new(43.5,19.55,0)*CFrame.Angles(0,-a-math.pi/20,0)*CFrame.new(10,0,0)
 rail.Color=Color3.fromHex("FFA425") rail.Anchored=true rail.Parent=deck
end
m:PivotTo(CFrame.new(43.5,18.55,0))
deck.Parent=m

end
do
local deck=workspace.OceanLab.Canopy
assert(not deck:FindFirstChild("Support"))
local function beam(a,b,w,col)
 local obj=Instance.new("Part")
 obj.Name="Support" obj.Anchored=true obj.CanCollide=false
 obj.Size=Vector3.new(w,w,(b-a).Magnitude)
 obj.CFrame=CFrame.lookAt((a+b)/2,b)
 obj.Color=Color3.fromHex(col) obj.Parent=deck
end
local origin=Vector3.new(43.5,10,0)
beam(origin,origin+Vector3.new(0,7,0),2,"78452C")
for i=1,8 do
 local a=i*math.pi/4
 beam(origin+Vector3.new(0,1,0),origin+Vector3.new(7*math.cos(a),7.5,7*math.sin(a)),.6,"9B5A31")
end
for i=0,2 do beam(origin+Vector3.new(0,1+i*1.9,0),origin+Vector3.new(0,1.35+i*1.9,0),2.45,"FFAA33") end
end
