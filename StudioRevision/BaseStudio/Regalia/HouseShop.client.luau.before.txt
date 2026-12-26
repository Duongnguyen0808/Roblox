local RS=game:GetService("ReplicatedStorage")
local player=game.Players.LocalPlayer
local Styles=require(RS:WaitForChild("Modules"):WaitForChild("Config"):WaitForChild("BaseStyles"))
local remote=RS:WaitForChild("FishRemotes"):WaitForChild("HouseAction")
local template=RS:WaitForChild("HousePreview")
local C=Color3.fromHex
local white,ice,gold,navy=C("FFFFFF"),C("89F7FF"),C("FFDA62"),C("041C38")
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
local root=box("ImageLabel",gui,"Lagoon",.5,.5,.95,.94,C("076C9E"),.043)
root.AnchorPoint=Vector2.new(.5,.5)
root.Image="rbxassetid://118512778445110"
root.ScaleType=Enum.ScaleType.Crop
root.Active=true
stroke(root,ice,2)
make("UISizeConstraint",root,{MaxSize=Vector2.new(1080,655)})
make("UIAspectRatioConstraint",root,{AspectRatio=1.66})
local upper=RS:WaitForChild("HouseUpperPreview")
local function gradient(o,a,b)
 return make("UIGradient",o,{Color=ColorSequence.new(a,b),Rotation=90})
end
local stage=box("Frame",root,"Stage",0,0,.57,1,nil,nil,1)
local head=text(stage,"XƯỞNG CĂN CỨ",.055,.045,.63,.044,ice,true)
local title=text(stage,"",.055,.097,.87,.084,white,true)
stroke(title,C("12214A"),2).ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual
local viewport=box("ViewportFrame",stage,"Preview",0,.184,1,.65,nil,nil,1)
viewport.Ambient=C("B7C4E4")
viewport.LightColor=C("FFF1DE")
viewport.LightDirection=Vector3.new(-1,-1,-.55)
viewport.Active=true
local cam=make("Camera",viewport,{FieldOfView=32})
viewport.CurrentCamera=cam
local detail=text(stage,"",.05,.836,.9,.044,white)
local floorsBtn=box("TextButton",stage,"Floors",.225,.907,.55,.064,C("061932"),.4,.12)
stroke(floorsBtn,C("5AAAD1"),1)
local floorText=text(floorsBtn,"",.04,.18,.92,.64,ice)
local sheet=box("Frame",root,"Shop",.572,.024,.413,.952,C("061532"),.05,.035)
stroke(sheet,C("2F5585"),1.5)
local wallet=text(sheet,"",.05,.033,.77,.05,gold,true)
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
local levels,yaw=1,.48
local drag,previous,focus,radius
local function camera()
 if not focus then return end
 local pitch=if levels==1 then .29 else .17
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
 radius=math.max(132,size.Y*1.9+51)
 camera()
 model.Parent=viewport
 floorText.Text="XEM THỬ   •   "..levels.." TẦNG   ›"
end
floorsBtn.Activated:Connect(function()
 if busy then return end
 levels=levels%5+1
 preview()
end)
local stats=text(sheet,"",.04,.698,.92,.046,ice)
local hint=text(sheet,"",.05,.764,.9,.037,C("B6D6F3"))
local buy=box("TextButton",sheet,"Purchase",.048,.838,.904,.123,C("F3B21C"),.26)
gradient(buy,white,C("FFD89A"))
local action=text(buy,"",.03,.19,.94,.62,navy)
local function render(rebuild)
 wallet.Text="SỐ DƯ   "..money(state.cash)
 local tier=state.tier
 for i,row in choices do
  local cfg=Styles.list[i]
  row.btn.BackgroundColor3=if i==selected then C("106598") else C("142D50")
  row.stroke.Transparency=if i==selected then 0 else 1
  row.price.Text=if i==state.look then "ĐANG DÙNG" elseif i<=tier then "ĐÃ MUA" else money(cfg.cost)
  row.price.TextColor3=if i<=tier then ice elseif i==tier+1 then gold else C("B8C7DC")
 end
 local cfg=Styles.list[selected]
 local extra,cool=Styles.bonus(math.max(tier,selected))
 local current=Styles.bonus(tier)
 local duration=if extra==current then tostring(state.duration) else state.duration.." → "..(state.duration+extra-current)
 stats.Text="Khiên "..duration.." giây    •    Hồi "..cool.." giây"
 title.Text=cfg.name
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
 buy.BackgroundColor3=if ready then (if selected<=tier then ice else gold) else C("385470")
 action.TextColor3=if ready then navy else white
 if rebuild then preview() end
end
for i,cfg in Styles.list do
 local row=box("TextButton",sheet,"Tier"..i,.044,.126+(i-1)*.092,.912,.079,navy,.22)
 local badge=box("Frame",row,"Sample",.013,.105,.089,.79,cfg.roof,.24)
 stroke(badge,cfg.edge,1.5)
 text(badge,tostring(i),0,.07,1,.86)
 text(row,cfg.name,.127,.2,.46,.60,white,true)
 local price=text(row,"",.599,.24,.368,.52,gold)
 price.TextXAlignment=Enum.TextXAlignment.Right
 choices[i]={btn=row,stroke=stroke(row,ice,2),price=price}
 row.Activated:Connect(function()
  if busy then return end
  selected=i state.message=nil render(true)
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
 if prompt.Name=="UpgradeHouse" and prompt:IsDescendantOf(bases) and not gui.Enabled and not busy then
  local station=prompt:FindFirstAncestor("HouseStation")
  levels=math.clamp(station and station.Parent:GetAttribute("UnlockedFloors") or 1,1,5)
  yaw=.48 active=prompt send("State")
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
 local a=os.clock()*.45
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
