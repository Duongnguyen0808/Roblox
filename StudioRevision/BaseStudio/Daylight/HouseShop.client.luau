local RS=game:GetService("ReplicatedStorage")
local player=game.Players.LocalPlayer
local Styles=require(RS:WaitForChild("Modules"):WaitForChild("Config"):WaitForChild("BaseStyles"))
local remote=RS:WaitForChild("FishRemotes"):WaitForChild("HouseAction")
local template=RS:WaitForChild("HousePreview")
local C=Color3.fromHex
local white,ice,gold,navy=C("FFFFFF"),C("067980"),C("FFBF3D"),C("133C59")
local function make(class,parent,props)
 local o=Instance.new(class)
 for k,v in props do o[k]=v end
 o.Parent=parent
 return o
end
local function box(class,parent,name,x,y,w,h,color,r,alpha)
 local o=make(class,parent,{Name=name,Position=UDim2.fromScale(x,y),Size=UDim2.fromScale(w,h),BackgroundColor3=color or navy,BackgroundTransparency=alpha or 0,BorderSizePixel=0})
 if r then make("UICorner",o,{CornerRadius=UDim.new(r,0)}) end
 if o:IsA("TextButton") then o.Text="" end
 return o
end
local function stroke(o,c,w)
 return make("UIStroke",o,{Color=c,Thickness=w,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function text(parent,str,x,y,w,h,col,left)
 local o=box("TextLabel",parent,"Caption",x,y,w,h,nil,nil,1)
 o.Text=str o.TextScaled=true o.TextColor3=col or white o.Font=Enum.Font.GothamBlack
 if left then o.TextXAlignment=Enum.TextXAlignment.Left end
 return o
end
local function money(n)
 local a=tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1."):reverse():gsub("^%.","")
 return "$"..a
end
local gui=make("ScreenGui",player:WaitForChild("PlayerGui"),{Name="HouseShop",DisplayOrder=47,ResetOnSpawn=false,Enabled=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local dim=box("TextButton",gui,"Dim",0,0,1,1,navy,nil,.32)
local root=box("ImageLabel",gui,"Lagoon",.5,.5,.95,.94,C("B5F1FF"),.043)
root.AnchorPoint=Vector2.new(.5,.5)
root.Image="rbxassetid://70763822847877"
root.ScaleType=Enum.ScaleType.Crop
root.Active=true
task.spawn(function()
 pcall(function() game:GetService("ContentProvider"):PreloadAsync({root}) end)
end)
stroke(root,white,3)
make("UISizeConstraint",root,{MaxSize=Vector2.new(1080,655)})
make("UIAspectRatioConstraint",root,{AspectRatio=1.66})
local upper=RS:WaitForChild("HouseUpperPreview")
local function gradient(o,a,b)
 return make("UIGradient",o,{Color=ColorSequence.new(a,b),Rotation=90})
end
local stage=box("Frame",root,"Stage",0,0,.57,1,nil,nil,1)
local heading=box("Frame",stage,"Heading",.043,.033,.458,.054,white,.38,.1)
local head=text(heading,"KIẾN TRÚC CĂN CỨ",.02,.14,.96,.72,navy)
local rank=box("Frame",stage,"Rank",.722,.042,.238,.068,white,.3,.05)
local rankEdge=stroke(rank,gold,1.5)
local rankText=text(rank,"",.06,.17,.88,.66,gold)
local bars={}
for i=1,6 do bars[i]=box("Frame",stage,"Level",.055+(i-1)*.15,.188,.134,.006,white,.49) end
local title=text(stage,"",.055,.087,.92,.078,white,true)
stroke(title,C("12214A"),2).ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual
local viewport=box("ViewportFrame",stage,"Preview",0,.20,1,.625,nil,nil,1)
viewport.Ambient=C("B7C4E4")
viewport.LightColor=C("FFF1DE")
viewport.LightDirection=Vector3.new(-1,-1,-.55)
viewport.Active=true
local cam=make("Camera",viewport,{FieldOfView=32})
viewport.CurrentCamera=cam
local strip=box("Frame",stage,"Detail",.045,.828,.91,.065,white,.4,.12)
local detail=text(strip,"",.03,.15,.94,.70,navy)
local floorsBtn=box("TextButton",stage,"Floors",.045,.907,.45,.065,white,.4,.035)
stroke(floorsBtn,C("49C7DC"),1)
local floorText=text(floorsBtn,"",.04,.18,.92,.64,ice)
local viewBtn=box("TextButton",stage,"Angle",.515,.907,.44,.065,white,.4,.035)
stroke(viewBtn,C("49C7DC"),1)
local viewLabel=text(viewBtn,"",.04,.18,.92,.64,ice)
local sheet=box("Frame",root,"Shop",.572,.024,.413,.952,C("F4FFFF"),.05,.02)
stroke(sheet,white,2)
local wallet=text(sheet,"",.05,.033,.77,.05,navy,true)
local close=box("TextButton",sheet,"Close",.854,.02,.116,.081,C("D94761"),.35)
text(close,"×",0,0,1,.92)
local choices={}
local state,selected,busy,active,model
local session=0
local function hide()
 session+=1 gui.Enabled=false active=nil busy=false
 if model then model:Destroy() model=nil end
end
close.Activated:Connect(hide)
dim.Activated:Connect(hide)
local levels,yaw,angle=1,.48,1
local drag,previous,focus,radius
local function camera()
 if not focus then return end
 local pitch=if angle==2 then .12 elseif levels==1 then .29 else .17
 cam.CFrame=CFrame.lookAt(focus+Vector3.new(math.cos(yaw),pitch,math.sin(yaw)).Unit*radius,focus)
end
viewport.InputBegan:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
  drag=input previous=input.Position.X
 end
end)
local inputService=game:GetService("UserInputService")
inputService.InputChanged:Connect(function(input)
 if not drag or not gui.Enabled then return end
 if input==drag or (drag.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then
  yaw+=(input.Position.X-previous)*4/viewport.AbsoluteSize.X
  previous=input.Position.X
  camera()
 end
end)
inputService.InputEnded:Connect(function(input) if input==drag then drag=nil end end)
local function preview()
 if model then model:Destroy() end
 model=Instance.new("Model")
 for f=1,levels do
  local deck=(if f==1 then template else upper):Clone()
  if f>2 then deck:PivotTo(deck:GetPivot()+Vector3.new(0,17*(f-2),0)) end
  Styles.paint(deck,selected,f==levels)
  deck.Parent=model
 end
 local cf,size=model:GetBoundingBox()
 focus=cf.Position-Vector3.new(0,4,0)
 radius=math.max(143,size.Y*1.96+55)
 local room=model:FindFirstChild("RoyalCourt",true)
 if angle==2 and room then
  focus=room:GetPivot().Position+Vector3.new(0,4.95,0)
  radius=23
 elseif angle==2 then
  focus=template.Crown.Position+Vector3.new(0,(levels-1)*17+7,0)
  radius=99
 end
 viewLabel.Text=if angle==2 then "TOÀN CẢNH" elseif room then "XEM NGAI VÀNG" else "CẬN CẢNH"
 camera()
 model.Parent=viewport
 floorText.Text="TẦNG  "..levels.." / 5    ›"
end
viewBtn.Activated:Connect(function()
 if busy then return end
 angle=3-angle yaw=if angle==2 then .09 else .48
 preview()
end)
floorsBtn.Activated:Connect(function()
 if busy then return end
 levels=levels%5+1
 preview()
end)
local stats=text(sheet,"",.04,.698,.92,.046,ice)
local hint=text(sheet,"",.05,.764,.9,.037,C("325877"))
local buy=box("TextButton",sheet,"Purchase",.048,.838,.904,.123,C("F3B21C"),.26)
gradient(buy,white,C("FFEBD2"))
local action=text(buy,"",.03,.19,.94,.62,navy)
local function render(rebuild)
 wallet.Text="VÍ TIỀN   "..money(state.cash)
 local tier=state.tier
 for i,row in choices do
  local cfg=Styles.list[i]
  row.btn.BackgroundColor3=if i==selected then C("A6F4EC") else C("DCF1FF")
  row.stroke.Transparency=if i==selected then 0 else 1
  row.price.Text=if i==state.look then "ĐANG DÙNG" elseif i<=tier then "ĐÃ MUA" else money(cfg.cost)
  row.price.TextColor3=if i<=tier then ice elseif i==tier+1 then C("A55502") else C("3F5D7A")
 end
 local cfg=Styles.list[selected]
 local mult,cool=Styles.bonus(math.max(tier,selected))
 local current=Styles.bonus(tier)
 local duration=Styles.time(state.duration)
 if mult~=current then duration..=" → "..Styles.time(state.duration*mult/current) end
 stats.Text="Khiên "..duration.."    •    Hồi "..cool.." giây"
 title.Text=cfg.name
 rankText.Text="CẤP  "..selected
 rankText.TextColor3=navy rankEdge.Color=cfg.edge
 for j,b in bars do b.BackgroundColor3=if j<=selected then cfg.edge else C("E5FBFF") end
 detail.Text=cfg.detail
 local ready=false
 local label
 if selected==state.look then label="ĐANG SỬ DỤNG"
 elseif selected<=tier then label="DÙNG KIỂU NHÀ NÀY" ready=true
 elseif selected>tier+1 then label="CẦN MUA CẤP "..(selected-1)
 elseif state.cash<cfg.cost then label="CÒN THIẾU "..money(cfg.cost-state.cash)
 else label="MUA  •  "..money(cfg.cost) ready=true end
 hint.Text=state.message or (selected<=tier and "Đổi kiểu nhà vẫn giữ quyền lợi cấp "..tier or "Áp dụng từ lần bật khiên tiếp theo")
 action.Text=if busy then "ĐANG XỬ LÝ…" else label
 buy.Interactable=ready and not busy
 buy.BackgroundColor3=if ready then (if selected<=tier then C("6DEBD0") else gold) else C("D1E5EE")
 action.TextColor3=navy
 if rebuild then preview() end
end
for i,cfg in Styles.list do
 local row=box("TextButton",sheet,"Tier"..i,.044,.126+(i-1)*.092,.912,.079,navy,.22)
 local badge=box("Frame",row,"Sample",.013,.105,.089,.79,cfg.roof,.24)
 stroke(badge,cfg.edge,1.5)
 text(badge,tostring(i),0,.07,1,.86)
 text(row,cfg.name,.127,.2,.46,.60,navy,true)
 local price=text(row,"",.599,.24,.368,.52,gold)
 gradient(row,white,C("F0F9FF"))
 price.TextXAlignment=Enum.TextXAlignment.Right
 choices[i]={btn=row,stroke=stroke(row,ice,2),price=price}
 row.Activated:Connect(function()
  if busy then return end
  selected=i angle=1 yaw=.48 state.message=nil render(true)
 end)
end
local function send(op)
 if busy then return end
 local id=session
 busy=true
 if gui.Enabled then render(false) end
 local ok,result=pcall(remote.InvokeServer,remote,op,selected,state and state.tier,state and state.look)
 if id~=session then return end
 busy=false
 if not ok or not result then
  if gui.Enabled then state.message="Hãy thử lại tại trụ." render(false) else hide() end
  return
 end
 state=result
 if op=="State" then selected=math.min(#Styles.list,state.tier+1) end
 gui.Enabled=true
 render(true)
end
buy.Activated:Connect(function()
 if not busy and buy.Interactable then send(if selected<=state.tier then "Equip" else "Buy") end
end)
local bases=workspace:WaitForChild("StealAFishWorld"):WaitForChild("Bases")
local tween=game:GetService("TweenService")
local function animate(obj,t,props)
 tween:Create(obj,TweenInfo.new(t,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),props):Play()
end
local showing=false
local function reveal(base,index,owner,finish)
 if not base or not base:IsDescendantOf(bases) or base:GetAttribute("OwnerUserId")~=owner then return end
 local floor=base:FindFirstChild("Floor")
 local eye=workspace.CurrentCamera
 if not floor or not eye then return end
 local mine=owner==player.UserId
 if not mine and (eye.CFrame.Position-floor.Position).Magnitude>230 then return end
 local cfg=Styles.list[index]
 local height=(base:GetAttribute("UnlockedFloors") or 1)*17
 local origin=floor.Position
 local dir=math.sign(origin.X)
 local duration=math.clamp(finish-workspace:GetServerTimeNow(),.05,1.5)
 local fx=Instance.new("Folder")
 fx.Name="HouseGlow" fx.Parent=workspace
 game:GetService("Debris"):AddItem(fx,3.4)
 local lights={}
 for _,deck in base.Floors:GetChildren() do
  local light=make("Highlight",fx,{Adornee=deck,DepthMode=Enum.HighlightDepthMode.Occluded,
   FillColor=cfg.glass,OutlineColor=cfg.edge,OutlineTransparency=1,FillTransparency=1})
  table.insert(lights,light)
  animate(light,duration,{FillTransparency=.18,OutlineTransparency=0})
 end
 -- Edge strips sweep upward without filling the doorway.
 for _,sign in {-1,1} do
  for axis=1,2 do
   local offset=if axis==1 then Vector3.new(36*sign,1,0) else Vector3.new(0,1,27*sign)
   local size=if axis==1 then Vector3.new(.32,.34,54) else Vector3.new(72,.34,.32)
   local wave=make("Part",fx,{Name="Lightwave",Anchored=true,CanTouch=false,CanCollide=false,CanQuery=false,
    Material=Enum.Material.Neon,Color=cfg.edge,Transparency=.1,Size=size,Position=origin+offset})
   animate(wave,duration,{Position=origin+offset+Vector3.new(0,height+3,0),Transparency=.5})
   local sparks=make("ParticleEmitter",wave,{Texture="rbxasset://textures/particles/sparkles_main.dds",
    Rate=26,Speed=NumberRange.new(2,6),Lifetime=NumberRange.new(.4,.85),
    LightEmission=.9,Size=NumberSequence.new(1.5,0),Color=ColorSequence.new(cfg.glass,cfg.edge)})
   task.delay(duration,function() if sparks.Parent then sparks:Emit(15) sparks.Enabled=false end end)
  end
 end
 local prior,view,subject,follow
 if mine then
  showing=true
  hide()
  if eye.CameraType==Enum.CameraType.Custom then
   prior,view,subject=eye.CameraType,eye.CFrame,eye.CameraSubject
   local aim=origin+Vector3.new(-dir*9,height*.54+7,0)
   local away=Vector3.new(-dir,.28,dir*.31)*math.max(86,height+42)
   eye.CameraType=Enum.CameraType.Scriptable
   follow=CFrame.lookAt(aim+away,aim)
   eye.CFrame=follow
  end
 end
 task.wait(duration)
 for _,light in lights do
  light.FillColor=white
  animate(light,.63,{FillTransparency=1,OutlineTransparency=1})
 end
 task.wait(1.24)
 fx:Destroy()
 if mine then showing=false end
 if prior and eye==workspace.CurrentCamera and eye.CameraType==Enum.CameraType.Scriptable and
  (eye.CFrame.Position-follow.Position).Magnitude<.1 then
  eye.CameraType=prior
  if eye.CameraSubject==subject then eye.CFrame=view end
 end
end
RS.FishRemotes:WaitForChild("HouseReveal").OnClientEvent:Connect(reveal)

local function bind(prompt)
 if not prompt:IsA("ProximityPrompt") or prompt.Name~="UpgradeHouse" then return end
 local base=prompt:FindFirstAncestor("HouseStation")
 base=base and base.Parent
 if not base or base.Parent~=bases then return end
 local function update()
  prompt.Enabled=base:GetAttribute("OwnerUserId")==player.UserId
  if active==prompt and not prompt.Enabled then hide() end
 end
 local connection=base:GetAttributeChangedSignal("OwnerUserId"):Connect(update)
 prompt.Destroying:Connect(function() connection:Disconnect() end)
 update()
end
bases.DescendantAdded:Connect(bind)
for _,v in bases:GetDescendants() do bind(v) end
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt)
 if prompt.Name=="UpgradeHouse" and prompt:IsDescendantOf(bases) and not gui.Enabled and not busy and not showing then
  local station=prompt:FindFirstAncestor("HouseStation")
  levels=math.clamp(station and station.Parent:GetAttribute("UnlockedFloors") or 1,1,5)
  angle=1 yaw=.48 active=prompt send("State")
 end
end)
game:GetService("UserInputService").InputBegan:Connect(function(input)
 if gui.Enabled and (input.KeyCode==Enum.KeyCode.Escape or input.KeyCode==Enum.KeyCode.ButtonB) then hide() end
end)
-- Only move visible satellites locally. They never affect physical parts or income.
local tags=game:GetService("CollectionService")
local elapsed=0
game:GetService("RunService").Heartbeat:Connect(function(dt)
 elapsed+=dt
 if elapsed<1/30 then return end
 elapsed=0
 local cameraNow=workspace.CurrentCamera
 if not cameraNow then return end
 local now=os.clock()
 for _,obj in tags:GetTagged("HouseMotion") do
  local home=obj:GetAttribute("Home")
  if home and ((gui.Enabled and obj:IsDescendantOf(viewport)) or
     (obj:IsDescendantOf(bases) and (cameraNow.CFrame.Position-home.Position).Magnitude<165)) then
   local t=now*1.24+obj:GetAttribute("Phase")
   if obj.Name=="SkyLantern" then
    obj:PivotTo(home*CFrame.new(.39*math.cos(t*.7),1.24*math.sin(t),0)*CFrame.Angles(0,0,.107*math.sin(t)))
   else
    obj:PivotTo(home*CFrame.Angles(0,.13*math.sin(t*.62),0))
   end
  end
 end
 local a=now*.45
 for _,moon in tags:GetTagged("HouseSatellite") do
  local c=moon:GetAttribute("OrbitCenter")
  if c and ((gui.Enabled and moon:IsDescendantOf(viewport)) or
    (moon:IsDescendantOf(bases) and (cameraNow.CFrame.Position-c.Position).Magnitude<220)) then
   moon.Position=c:PointToWorldSpace(Vector3.new(18*math.sin(a),0,18*math.cos(a)))
  end
 end
end)
local cash=player:WaitForChild("leaderstats"):WaitForChild("Cash")
cash.Changed:Connect(function()
 if gui.Enabled and not busy then state.cash=cash.Value render(false) end
end)
while gui.Parent do
 task.wait(.25)
 if active then
  local char=player.Character
  local rootPart=char and char:FindFirstChild("HumanoidRootPart")
  if not rootPart or not active.Parent or not active:IsDescendantOf(workspace) or (rootPart.Position-active.Parent.Position).Magnitude>9.5 then hide() end
 end
end
