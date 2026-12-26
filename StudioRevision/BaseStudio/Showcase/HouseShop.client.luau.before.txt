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
root.Image="rbxassetid://139363576771505"
root.ScaleType=Enum.ScaleType.Crop
root.Active=true
stroke(root,ice,2)
make("UISizeConstraint",root,{MaxSize=Vector2.new(960,570)})
make("UIAspectRatioConstraint",root,{AspectRatio=1.72})
local head=box("Frame",root,"Heading",.019,.035,.434,.111,navy,.25,.08)
text(head,"NÂNG CẤP CĂN CỨ",.037,.15,.926,.69,gold)
local stage=box("Frame",root,"Stage",.022,.435,.427,.526,navy,.07,.08)
stroke(stage,ice,1.5)
local viewport=box("ViewportFrame",stage,"Preview",0,.035,1,.78,nil,nil,1)
viewport.Ambient=C("DDDEED")
viewport.LightColor=white
viewport.LightDirection=Vector3.new(-1,-1,-.35)
local cam=make("Camera",viewport,{FieldOfView=34})
viewport.CurrentCamera=cam
local detail=text(stage,"",.04,.822,.92,.108,ice)
local sheet=box("Frame",root,"Shop",.47,.02,.517,.96,navy,.05,.035)
local wallet=text(sheet,"",.048,.032,.74,.055,gold,true)
local close=box("TextButton",sheet,"Close",.868,.022,.1,.084,C("DD404E"),.38)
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
local function preview()
 if model then model:Destroy() end
 model=template:Clone()
 Styles.paint(model,selected,true)
 local pos=model.Crown.Position-Vector3.new(0,if selected>=4 then 2 else 5,0)
 cam.CFrame=CFrame.lookAt(pos+Vector3.new(108,36,62),pos)
 model.Parent=viewport
end
local stats=text(sheet,"",.04,.691,.92,.052,ice)
local hint=text(sheet,"",.05,.76,.9,.046,white)
local buy=box("TextButton",sheet,"Purchase",.048,.838,.904,.123,C("F3B21C"),.26)
local action=text(buy,"",.03,.19,.94,.62,navy)
local function render(rebuild)
 wallet.Text="SỐ DƯ   "..money(state.cash)
 local tier=state.tier
 for i,row in choices do
  local cfg=Styles.list[i]
  row.btn.BackgroundColor3=if i==selected then C("106D97") else C("103656")
  row.stroke.Transparency=if i==selected then 0 else 1
  row.price.Text=if i==state.look then "ĐANG DÙNG" elseif i<=tier then "ĐÃ MUA" else money(cfg.cost)
  row.price.TextColor3=if i<=tier then ice elseif i==tier+1 then gold else C("B8C7DC")
 end
 local cfg=Styles.list[selected]
 local extra,cool=Styles.bonus(math.max(tier,selected))
 local current=Styles.bonus(tier)
 local duration=if extra==current then tostring(state.duration) else state.duration.." → "..(state.duration+extra-current)
 stats.Text="Khiên "..duration.." giây    •    Hồi "..cool.." giây"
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
 local row=box("TextButton",sheet,"Tier"..i,.047,.126+(i-1)*.092,.906,.079,navy,.22)
 local badge=box("Frame",row,"Sample",.013,.105,.089,.79,cfg.roof,.24)
 text(badge,tostring(i),0,.07,1,.86)
 text(row,cfg.name,.128,.17,.446,.66,white,true)
 local price=text(row,"",.564,.21,.41,.58,gold)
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
  active=prompt send("State")
 end
end)
game:GetService("UserInputService").InputBegan:Connect(function(input)
 if gui.Enabled and (input.KeyCode==Enum.KeyCode.Escape or input.KeyCode==Enum.KeyCode.ButtonB) then hide() end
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
