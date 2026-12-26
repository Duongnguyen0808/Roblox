local player=game.Players.LocalPlayer
local pg=player:WaitForChild("PlayerGui")
local hud=pg:WaitForChild("StealAFishHUD")
local dock=pg:WaitForChild("DockShortcuts")
local home
repeat home=dock:FindFirstChild("Home") or hud:FindFirstChild("Home") if not home then task.wait(.1) end until home
local rgb=Color3.fromHex
local function item(parent,kind,txt,color)
 local a=Instance.new(kind)
 a.BorderSizePixel=0
 if color then a.BackgroundColor3=rgb(color) else a.BackgroundTransparency=1 end
 if txt then
  a.Text=txt a.TextScaled=true a.Font=Enum.Font.FredokaOne
  a.TextColor3=rgb("FFFFFF")
  local edge=Instance.new("UIStroke",a)
  edge.Color=rgb("111638") edge.Thickness=1.6
 end
 a.Parent=parent
 return a
end
local function rim(a,r,c)
 Instance.new("UICorner",a).CornerRadius=UDim.new(0,r)
 local line=Instance.new("UIStroke",a)
 line.ApplyStrokeMode=Enum.ApplyStrokeMode.Border line.Thickness=2 line.Color=rgb(c)
end
local btn=item(home.Parent,"TextButton","","FFFFFF")
btn.Name="OceanLabButton" btn.AnchorPoint=Vector2.new(.5,.5)
rim(btn,28,"101A3A")
local grad=Instance.new("UIGradient",btn)
grad.Rotation=90
grad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,rgb("ABFFFF")),ColorSequenceKeypoint.new(.42,rgb("03E6D0")),ColorSequenceKeypoint.new(.53,rgb("00BDBA")),ColorSequenceKeypoint.new(1,rgb("007493"))})
local inner=item(btn,"Frame")
inner.Position=UDim2.fromOffset(2,2) inner.Size=UDim2.new(1,-4,1,-4)
rim(inner,28,"83FFF1")
local title=item(btn,"TextLabel","ĐẾN MÁY")
title.Position=UDim2.fromScale(.285,.15) title.Size=UDim2.fromScale(.645,.69)
local icon=item(btn,"Frame")
icon.Size=UDim2.fromScale(.22,.78) icon.Position=UDim2.fromScale(.05,.11)
for _,a in {0,60,120} do
 local ring=item(icon,"Frame")
 ring.Size=UDim2.fromScale(1,.43) ring.Position=UDim2.fromScale(0,.285) ring.Rotation=a
 rim(ring,28,"151B52")
 local stroke=item(ring,"Frame")
 stroke.Size=UDim2.fromScale(.92,.85) stroke.Position=UDim2.fromScale(.04,.075)
 rim(stroke,28,"FFFFFF")
 stroke.UIStroke.Thickness=1
end
local core=item(icon,"Frame",nil,"FFB614")
core.Size=UDim2.fromScale(.34,.34) core.Position=UDim2.fromScale(.33,.33)
rim(core,20,"492247")
local function layout()
 if not home.Parent then return end
 btn.Parent=home.Parent btn.Visible=home.Visible
 local w=home.Size.X.Offset
 local h=math.round(w*.265)
 local x=home.Position.X.Offset
 local y=home.Position.Y.Offset
 btn.Size=UDim2.fromOffset(w*.93,h)
 if home.Parent.AbsoluteSize.X*.5+x-1.44*w<14 then
  btn.Position=UDim2.new(.5,x,0,y+h+9)
 else
  btn.Position=UDim2.new(.5,x-w-4,0,y)
 end
end
for _,k in {"Position","Size","Parent","Visible"} do home:GetPropertyChangedSignal(k):Connect(layout) end
hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()
local layer=Instance.new("ScreenGui")
layer.Name="OceanResearch" layer.ResetOnSpawn=false layer.DisplayOrder=200 layer.Parent=pg
local panel=item(layer,"Frame",nil,"102947")
panel.Name="LabPreview" panel.Visible=false panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.46)
panel.Size=UDim2.fromScale(.94,.77)
Instance.new("UISizeConstraint",panel).MaxSize=Vector2.new(498,386)
rim(panel,20,"52ECDD")
local gradient=Instance.new("UIGradient",panel)
panel.BackgroundColor3=Color3.new(1,1,1)
gradient.Rotation=78
gradient.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,rgb("087891")),ColorSequenceKeypoint.new(.38,rgb("10395C")),ColorSequenceKeypoint.new(1,rgb("0A183C"))})
local function shape(x,y,w,h,color,alpha)
 local a=item(panel,"Frame",nil,color)
 a.Position=UDim2.fromScale(x,y) a.Size=UDim2.fromScale(w,h)
 a.BackgroundTransparency=alpha
 Instance.new("UICorner",a).CornerRadius=UDim.new(.5,0)
 return a
end
for i=1,30 do
 local r=.009+(i%4)*.006
 local a=shape(.028+(i*37%90)/100,.025+(i*53%86)/100,r,r*1.2,"71F5FF",.9)
 local edge=Instance.new("UIStroke",a) edge.Color=rgb("80E6FF") edge.Transparency=.76
end
for i=0,20 do
 local h=.04+.08*math.abs(math.sin(i*.62))
 shape(.027+i*.045,.96-h,.053,h,"16A6B7",.82)
end
local function textBox(x,y,w,h,t,max,c)
 local a=item(panel,"TextLabel",t)
 a.Size=UDim2.fromScale(w,h) a.Position=UDim2.fromScale(x,y)
 a.TextColor3=rgb(c or "FFFFFF")
 a.UIStroke.Thickness=1
 Instance.new("UITextSizeConstraint",a).MaxTextSize=max
 return a
end
local function button(x,y,w,t)
 local b=item(panel,"TextButton",t,"12526E")
 b.Position=UDim2.fromScale(x,y) b.Size=UDim2.fromScale(w,.091)
 rim(b,11,"49C7CE")
 Instance.new("UITextSizeConstraint",b).MaxTextSize=16
 return b
end
textBox(.04,.022,.82,.079,"NGHIÊN CỨU HẢI DƯƠNG",22,"A3FFED")
local close=button(.875,.02,.09,"×")
local economy=button(.045,.126,.44,"Kinh tế biển")
local radar=button(.515,.126,.44,"Radar")
local stripe=shape(.045,.242,.91,.17,"061A30",.24)
stripe.UICorner.CornerRadius=UDim.new(0,12)
local portrait=shape(.06,.25,.17,.15,"196F88",.12)
local name=textBox(.24,.25,.69,.075,"",18,"FFE191")
local detail=textBox(.24,.325,.69,.065,"",14)
local effect=textBox(.04,.43,.92,.06,"",17)
local cost=textBox(.04,.50,.92,.06,"",15)
local info=textBox(.04,.57,.92,.06,"",14,"93E9F7")
local odds=textBox(.04,.674,.92,.064,"",14,"FFD975")
local note=textBox(.04,.749,.92,.071,"",15)
local buy=button(.045,.858,.44,"")
local trial=button(.515,.858,.44,"")
local art=require(game.ReplicatedStorage.Modules.UI.Art)
local fish=require(game.ReplicatedStorage.Modules.Fish.FishRegistry)
local function money(n)
 local v=tostring(n):reverse():gsub("(%d%d%d)","%1."):reverse():gsub("^%.","")
 return "$"..v
end
local points={Vector3.new(43.5,22,0),Vector3.new(-19,4,0),Vector3.new(0,4,187),Vector3.new(22,4,174),Vector3.new(0,4,-150)}
local names={"Máy","Titan","Bến","Ghép","Cổng"}
local pins={}
local remote=game.ReplicatedStorage:WaitForChild("OceanLabPort")
local api=game.ReplicatedStorage:WaitForChild("LabResearch")
local key,q,confirm,working
local currentId
local function change(qt)
 currentId=qt.id or nil
 q=qt confirm=false
 economy.BackgroundColor3=rgb(key=="LabEconomy" and "048C89" or "123D56")
 radar.BackgroundColor3=rgb(key=="LabRadar" and "048C89" or "123D56")
 local econ=key=="LabEconomy"
 local n=q.level
 local diff=q.after-q.before
 local showPins=not econ and n>0
 name.Text=q.fish or "Chưa chọn cá"
 detail.Text=q.fish and ((q.mutation or "Normal").."  •  Mẫu nghiên cứu, giữ lại cá") or "Chọn cá trên thanh túi đồ"
 for _,o in portrait:GetChildren() do if not o:IsA("UICorner") then o:Destroy() end end
 if q.species then pcall(art.Paint,portrait,fish.ById[q.species]) end
 local nextLevel=math.min(5,n+1)
 effect.Text=if econ then ("+"..(n*2).."% → +"..(nextLevel*2).."%   •   "..money(q.before).." → "..money(q.after).."/s") else ("Ghim "..n.." → "..nextLevel.." điểm đã ghé")
 cost.Text="Ví "..money(q.cash).."  •  Cấp "..n..(q.price and "  •  Nâng chắc "..money(q.price) or "")
 info.Visible=not showPins
 info.Text=if not econ then "Ghé các điểm trước khi ghim" elseif diff==0 then "Đàn đang đặt chưa tăng thêm thu nhập" else "Hoàn vốn khoảng "..money(math.ceil(q.price/diff)):sub(2).." giây"
 odds.Text=if q.trial then q.rate.."% lên cấp • "..(100-q.rate).."% mất phí • Tối đa "..q.left.." lượt / "..money(q.left*q.fee) else "Nâng chắc chắn • 100%"
 note.Text=q.reason or "Chọn phương án để xem trước khi trừ tiền"
 buy.Visible=q.price~=nil and not q.reason
 trial.Visible=buy.Visible and q.trial
 buy.Text="Nâng chắc"
 trial.Text="Thử "..money(q.fee or 0)
 for i,b in pins do
  b.Visible=showPins
  b.Text=(q.pins:find(tostring(i)) and "✓ " or "")..names[i]
  b.BackgroundColor3=rgb(q.seen[tostring(i)] and "047A84" or "354056")
 end
end
local function send(op,k,arg)
 if working then return end
 working=true
 local ok,result=pcall(api.InvokeServer,api,op,k,arg)
 working=false
 if not panel.Visible then return end
 if ok and type(result)=="table" then key=k change(result) return end
 buy.Visible=false trial.Visible=false
 note.Text=ok and result or "Mất kết nối • kiểm tra lại cấp"
 if op~="quote" then
  local msg=note.Text
  task.delay(.22,function()
   if panel.Visible and key==k and not working then send("quote",k) note.Text=msg end
  end)
 end
end
for i,name in names do
 local b=button(.045+(i-1)*.184,.564,.165,name)
 pins[i]=b b.Visible=false
 b.Activated:Connect(function()
  if not q or not q.seen[tostring(i)] then note.Text="Hãy ghé điểm này trước." return end
  send("pin","LabRadar",i)
 end)
end
economy.Activated:Connect(function() send("quote","LabEconomy") end)
radar.Activated:Connect(function() send("quote","LabRadar") end)
local function choose(mode)
 if not q or working or q.reason then return end
 if confirm==mode then send(mode,key,q.token) return end
 local fee=mode=="buy" and q.price or q.fee
 local left=q.cash-fee
 if left<0 then note.Text="Thiếu "..money(-left) return end
 confirm=mode
 buy.Text=mode=="buy" and "Xác nhận "..money(fee) or "Nâng chắc"
 trial.Text=mode=="try" and "Xác nhận thử" or "Thử "..money(q.fee)
 note.Text="Còn "..money(left)..(q.need and " • Thiếu "..money(math.max(0,q.need-left)).." cho Rebirth" or "")
end
buy.Activated:Connect(function() choose("buy") end)
trial.Activated:Connect(function() choose("try") end)
close.Activated:Connect(function() panel.Visible=false end)
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(p,who)
 if who~=player or p.Name~="Research" or not p:IsDescendantOf(workspace.OceanLab) then return end
 panel.Visible=true buy.Visible=false trial.Visible=false q=nil
 effect.Text="" cost.Text="" info.Text="" note.Text="Đang kiểm tra..."
 for _,b in pins do b.Visible=false end
 send("quote","LabEconomy")
end)
btn.Activated:Connect(function() remote:FireServer() end)
remote.OnClientEvent:Connect(function()
 local camera=workspace.CurrentCamera
 if camera then camera.CFrame=CFrame.lookAt(Vector3.new(25,27,0),Vector3.new(43.5,23,0)) end
end)
local markers={}
for i,pos in points do
 local bb=Instance.new("BillboardGui")
 bb.Size=UDim2.fromOffset(145,34) bb.AlwaysOnTop=true bb.Enabled=false
 local pin=Instance.new("Part")
 pin.Name="LocalLabPin" pin.Anchored=true pin.Transparency=1 pin.CanCollide=false pin.CanTouch=false pin.CanQuery=false
 pin.Position=pos+Vector3.new(0,7,0) pin.Parent=workspace
 layer.Destroying:Connect(function() pin:Destroy() end)
 bb.Adornee=pin
 bb.Parent=layer
 local label=item(bb,"TextLabel",names[i],"104567")
 label.Size=UDim2.fromScale(1,1)
 markers[i]=label
end
while layer.Parent do
 local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local lab=workspace:FindFirstChild("OceanLab")
 if not r or not lab or (r.Position-lab.Panel.Position).Magnitude>12 then panel.Visible=false end
 if panel.Visible and not working then
  local t=player.Character:FindFirstChildOfClass("Tool")
  local id=t and t:GetAttribute("CatchId")
  if currentId~=id then currentId=id send("quote",key or "LabEconomy") end
 end
 for i,label in markers do
  local distance=r and math.floor((r.Position-points[i]).Magnitude) or 0
  label.Parent.Enabled=distance>10 and (player:GetAttribute("LabPins") or ""):find(tostring(i))~=nil
  label.Text=names[i].."  •  "..distance.." stud"
 end
 task.wait(.25)
end
