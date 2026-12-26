-- Edit installer. Idempotent, no changes to existing architecture.
local C=Color3.fromHex
local V=Vector3.new
local count=0
for _,b in workspace.StealAFishWorld.Bases:GetChildren() do
 if b:FindFirstChild("HouseStation") then continue end
 local sign=math.sign(b.Floor.Position.X)
 local wall
 for _,f in b.Floors.Floor_0:GetChildren() do
  if f.Name=="Face" and math.sign(f.Position.Z-b.Floor.Position.Z)==sign then wall=f end
 end
 assert(wall,b.Name)
 local p=V(wall.Position.X-sign*2.85,.62,wall.Position.Z)
 local cf=CFrame.lookAt(p,p-V(sign,0,0))
 local model=Instance.new("Model")
 model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 model.Name="HouseStation"
 model:SetAttribute("BaseStudioV1",true)
 local function part(name,x,y,z,w,h,d,col,angle,lit)
  local a=Instance.new("Part")
  a.Name=name
  a.Anchored=true
  a.CanCollide=false a.CanTouch=false a.CanQuery=false
  a.Material=if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
  a.Size=V(w,h,d)
  a.Color=C(col)
  a.CFrame=cf*CFrame.new(x,y,z)*CFrame.Angles(0,0,math.rad(angle or 0))
  a.Parent=model
  return a
 end
 local ink,gold,ice,blue="102549","FFB42C","59FCFF","0872AA"
 part("Foot",0,.24,0,4.7,.48,3.85,ink)
 part("Stripe",0,.55,0,4.35,.16,3.48,gold)
 part("Plinth",0,.84,0,4,.5,3.2,blue)
 part("Post",0,2.08,0,2.48,2.2,1.95,ink)
 for _,s in {-1,1} do
  part("Rail",s*1.26,2.02,0,.24,2.14,2,gold)
  part("Chevron",s*.36,2.02,-1.04,.94,.24,.15,ice,-s*32,true)
  part("Chevron",s*.36,1.54,-1.04,.94,.24,.15,ice,-s*32,true)
 end
 part("Console",0,4.03,0,4.25,2.86,2.2,ink)
 part("Lip",0,2.7,0,4.52,.26,2.48,gold)
 part("Frame",0,4.04,-1.12,3.91,2.32,.14,ice)
 local screen=part("Screen",0,4.04,-1.24,3.7,2.1,.15,"083059")
 for _,s in {-1,1} do
  part("Roof",s*1.14,5.95,0,2.86,.48,2.82,blue,-s*27)
  part("Fascia",s*1.14,5.95,-1.44,2.86,.25,.18,gold,-s*27)
 end
 part("Jewel",0,6.65,0,.68,.68,.68,ice,45,true)
 local gui=Instance.new("SurfaceGui")
 gui.Face=Enum.NormalId.Front
 gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
 gui.CanvasSize=Vector2.new(370,210)
 gui.LightInfluence=0
 gui.Parent=screen
 local function label(n,str,y,sz,c)
  local l=Instance.new("TextLabel")
  l.Name=n l.Text=str l.Font=Enum.Font.GothamBlack l.TextColor3=C(c)
  l.TextSize=sz l.BackgroundTransparency=1 l.Size=UDim2.new(1,0,0,74)
  l.Position=UDim2.fromOffset(0,y) l.Parent=gui
 end
 label("Title","NÂNG CẤP",4,53,"FFFFFF")
 label("Home","CĂN CỨ",69,58,"FFCF49")
 label("Tier","CẤP 1",138,40,ice)
 local prompt=Instance.new("ProximityPrompt")
 prompt.Name="UpgradeHouse"
 prompt.ActionText="Nâng cấp"
 prompt.ObjectText="Căn cứ"
 prompt.RequiresLineOfSight=false
 prompt.MaxActivationDistance=9
 prompt.KeyboardKeyCode=Enum.KeyCode.E
 prompt.Enabled=false
 prompt.Parent=screen
 model.PrimaryPart=screen
 model.Parent=b
 count+=1
end
return count
