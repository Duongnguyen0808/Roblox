-- Isolated Studio control surface. The live character and HUD are never replaced.
local Run=game:GetService("RunService")
if not Run:IsStudio() then return end
local Players=game:GetService("Players")
local CAS=game:GetService("ContextActionService")
local UIS=game:GetService("UserInputService")
local player=Players.LocalPlayer
local packageFolder=game:GetService("ReplicatedStorage"):WaitForChild("ReefTrial")
local V=require(packageFolder:WaitForChild("Voyage"))
local View=require(packageFolder:WaitForChild("ReefView"))
local net=packageFolder:WaitForChild("Pilot")
local rgb=Color3.fromHex
local gui=Instance.new("ScreenGui")
gui.Name="ReefTrialHUD" gui.DisplayOrder=1500 gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local function box(parent,class,name,x,y,w,h,color,txt)
 local obj=Instance.new(class)
 obj.Name=name obj.Position=UDim2.fromScale(x,y) obj.Size=UDim2.fromScale(w,h)
 obj.BackgroundColor3=rgb(color) obj.BorderSizePixel=0
 if txt then
  obj.Text=txt obj.TextScaled=true obj.TextColor3=rgb("FFF9E9")
  obj.Font=Enum.Font.GothamBold
  local size=Instance.new("UITextSizeConstraint") size.MaxTextSize=20 size.MinTextSize=9 size.Parent=obj
  local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(0,10) corner.Parent=obj
 end
 obj.Parent=parent
 return obj
end
local world=box(gui,"ViewportFrame","Dive",0,0,1,1,"071831")
local view=View.new(world)
world.Visible=false
local title=box(world,"TextLabel","Title",.02,.02,.3,.085,"073459","Rạn San Hô")
local stats=box(world,"TextLabel","Bag",.33,.02,.47,.085,"054E61","")
local exit=box(world,"TextButton","Exit",.81,.02,.17,.085,"983748","Thoát")
local hint=box(world,"TextLabel","Help",.09,.12,.82,.077,"15485B","")
local action=box(world,"TextButton","Use",.68,.805,.30,.15,"187466","Giữ E")
local pulse=box(world,"TextButton","Pulse",.745,.64,.235,.124,"49458E","Q • Xung")
local pad={}
local tokens={}
local bindings={W="up",Up="up",A="left",Left="left",S="down",Down="down",D="right",Right="right",E="use",Q="pulse"}
local function down(id)
 local key=tokens[id]
 return key and 1 or 0
end
local function bindTouch(button,id)
 button.InputBegan:Connect(function(i)
  if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
   tokens[id]=i
  end
 end)
 button.InputEnded:Connect(function(i) if tokens[id]==i then tokens[id]=nil end end)
end
for _,a in {{"up","▲",.135,.655},{"down","▼",.135,.845},{"left","◀",.019,.75},{"right","▶",.251,.75}} do
 local b=box(world,"TextButton",a[1],a[3],a[4],.11,.128,"104960",a[2])
 b.BackgroundTransparency=.15
 pad[a[1]]=b bindTouch(b,a[1])
end
bindTouch(action,"use") bindTouch(pulse,"pulse")
UIS.InputEnded:Connect(function(i)
 for k,v in tokens do if i==v then tokens[k]=nil end end
end)
UIS.WindowFocusReleased:Connect(function() table.clear(tokens) end)
local current,previous,received
local active=false
local function control(_,state,input)
 local k=bindings[input.KeyCode.Name]
 if k then tokens[k]=if state==Enum.UserInputState.Begin then true else nil end
 return Enum.ContextActionResult.Sink
end
local function close()
 current=nil previous=nil world.Visible=false
 CAS:UnbindAction("ReefTrialMove")
 table.clear(tokens)
end
local function stop() active=false close() net:FireServer("stop") end
exit.Activated:Connect(stop)
UIS.InputBegan:Connect(function(i,used)
 if used or i.KeyCode~=Enum.KeyCode.F6 then return end
 if current then stop() else active=true net:FireServer("start") end
end)
player.CharacterRemoving:Connect(stop)
local names={dive="Thả neo và lặn",rise="Lên bè",fish="Bắt cá hề",tablet="Đọc bia",shell="Mở sò",dock="Cập bến"}
local function update(s)
 local under=s.mode=="dive"
 local done=s.mode=="home" or s.mode=="rescue"
 local key,seconds=V.target(s)
 local tip=""
 if s.mode=="sea" then
  tip="W • Lái tới phao vàng phía trước, thả phím để dừng"
 elseif under then
  local dx=if not s.fish and not s.tablet then 17 elseif not s.tablet then 55 elseif not s.shell then 87 else 4
  local dy=if dx==17 then 13 elseif dx==55 then 17 elseif dx==87 then 22 else 4
  local dist=math.ceil(math.sqrt((dx-s.x)^2+(dy-s.y)^2))
  tip=(if dx==17 then "Cá hề" elseif dx==55 then "Bia" elseif dx==87 then "Sò" else "Dây neo").."  "..(if dx>s.x then "→" else "←")..(if dy>s.y then "↓" else "↑").."  "..dist.." stud  •  Bơi sát mặt nước để tránh quái"
  if key=="shell" then
   local p=V.odds[s.misses+1]
   tip="1 mảnh + ngọc "..p.."%   •   Chỉ mảnh "..(100-p).."%"
  end
 elseif s.mode=="return" then
  tip="S • Lái về cầu gỗ, thả phím để dừng"
 end
 if s.mode=="sea" or s.mode=="return" then
  if math.abs(s.x)>8 then
   tip=(if (s.x>0)==(s.mode=="sea") then "←" else "→").."  Về giữa luồng • lệch "..math.ceil(math.abs(s.x)).." stud"
  end
 elseif under and s.ox<=20 then
  tip="Oxy thấp • Bơi lên dải xanh rồi sang trái về dây neo"
 end
 if s.time<s.untilTime then tip=s.message end
 if under then
  if s.mobs[1].state=="warn" then tip="!  Thợ Lặn Rỗng • Bơi lên khỏi dải đỏ hoặc dùng Q" end
  if s.mobs[2].state=="warn" then tip="!  Tua Neo • Rời vòng đỏ hoặc dùng Q" end
 end
 if done then tip=if s.stamp then "Đã về • +1 dấu thử  |  Thoát rồi mở lại để tập tiếp" else "Đã kết thúc • Chưa có dấu thử" end
 hint.Text=tip
 hint.BackgroundColor3=rgb(if tip:sub(1,1)=="!" then "A33438" else "15485B")
 title.Text=if done then "Rạn • Bản thử" elseif under then "Oxy  "..math.ceil(s.ox).." giây" else "Bè • "..math.ceil(math.abs((if s.mode=="sea" then 180 else 0)-s.y)).." stud"
 stats.Text="TẬP  •  Cá "..(s.fish and 1 or 0).."/1  •  Mảnh "..(s.shell and 1 or 0).."  •  Ngọc "..(s.pearl and 1 or 0)
 action.Visible=not done
 pulse.Visible=under
 pulse.Text=if s.pulse>0 then "Xung • "..math.ceil(s.pulse).."s" else "Q • Xung đẩy"
 action.Text=if names[key] then "Giữ E • "..names[key].." "..math.floor(s.held/seconds*100).."%" else "Chưa tới gần"
 action.BackgroundColor3=rgb(if names[key] then "137356" else "354D5F")
 for _,b in pad do b.Visible=not done end
end
net.OnClientEvent:Connect(function(s)
 if not s then active=false close() return end
 if not active then return end
 if not current then
  local codes={}
  for key in bindings do table.insert(codes,Enum.KeyCode[key]) end
  CAS:BindActionAtPriority("ReefTrialMove",control,false,4000,table.unpack(codes))
  world.Visible=true
 end
 previous=if current and current.mode==s.mode then current else s
 current=s received=os.clock()
 update(s)
end)
local nextSend=0
Run.RenderStepped:Connect(function()
 if not current then return end
 local now=os.clock()
 if now>=nextSend then
  local x=down("right")-down("left")
  if current.mode=="return" then x=-x end
  net:FireServer("steer",x,down("up")-down("down"),down("use")==1,down("pulse")==1)
  tokens.pulse=nil
  nextSend=now+.05
 end
 local t=math.clamp((now-received)*10,0,1)
 local frame=table.clone(current)
 frame.x=previous.x+(current.x-previous.x)*t
 frame.y=previous.y+(current.y-previous.y)*t
 view:draw(frame)
end)
-- One local practice pier for the assigned plot. Do not touch the plot itself.
local pier
local function refresh()
 if pier then pier:Destroy() pier=nil end
 local id=player:GetAttribute("BaseId")
 local map=workspace:FindFirstChild("StealAFishWorld")
 local bases=map and map:FindFirstChild("Bases")
 local base=bases and bases:FindFirstChild("Base_"..tostring(id))
 local floor=base and base:FindFirstChild("Floor")
 if not floor then return end
 local z=floor.Position.Z
 local dir=math.sign(floor.Position.X)
 pier=Instance.new("Model") pier.Name="PracticeMooring" pier.Parent=workspace
 local function prop(x,y,d,w,h,l,color)
  local p=Instance.new("Part")
  p.Anchored=true p.CanCollide=false p.CanTouch=false
  p.Size=Vector3.new(w,h,l) p.Position=Vector3.new(dir*x,y,z+d)
  p.Color=rgb(color) p.Parent=pier
  return p
 end
 local post=prop(133,2.4,0,.8,4,.8,"784632")
 prop(133,4.6,0,1.3,1,1.3,"FFD165").Material=Enum.Material.Neon
 for j=-3,3 do prop(140,.25,j,9,.65,.94,"D9924F") end
 prop(140,2,0,.25,4,.25,"754632")
 prop(140,3.7,1,.2,1,2,"FF6647")
 local prompt=Instance.new("ProximityPrompt")
 prompt.ActionText="Tập đi biển" prompt.ObjectText="Bè tre • Rạn San Hô"
 prompt.RequiresLineOfSight=false prompt.MaxActivationDistance=10
 prompt.KeyboardKeyCode=Enum.KeyCode.F prompt.Parent=post
 prompt.Triggered:Connect(function()
  if not current then active=true net:FireServer("start") end
 end)
end
player:GetAttributeChangedSignal("BaseId"):Connect(refresh)
task.defer(refresh)
