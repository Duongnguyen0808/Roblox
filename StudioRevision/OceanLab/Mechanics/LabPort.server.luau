local modules=game.ServerScriptService.Modules
local carry=require(modules.CarryFish)
local steal=require(modules.StealManager)
local toast=game.ReplicatedStorage.FishRemotes.GameEvent
local remote=Instance.new("RemoteEvent")
remote.Name="OceanLabPort"
remote.OnServerEvent:Connect(function(player)
 local char=player.Character
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 local root=char and char:FindFirstChild("HumanoidRootPart")
 if not root or not hum or hum.Health<=0 or hum.Sit or not workspace:FindFirstChild("OceanLab") then return end
 local now=os.clock()
 if now<(player:GetAttribute("NextLabRequest") or 0) then return end
 player:SetAttribute("NextLabRequest",now+1)
 local function warnUser(t) toast:FireClient(player,"Toast",t,{255,200,80}) end
 if carry.Pending(player) or steal.IsCarrying(player) or player:GetAttribute("StealingTank") then
  warnUser("Hãy trả cá về bể trước khi đến máy.") return
 end
 local waitLeft=(player:GetAttribute("NextPortHome") or 0)-now
 if waitLeft>0 then warnUser("Chờ "..math.ceil(waitLeft).." giây để di chuyển.") return end
 player:SetAttribute("NextPortHome",now+5)
 root.AssemblyLinearVelocity=Vector3.zero
 char:PivotTo(CFrame.lookAt(Vector3.new(26.7,4.2,-0.10),Vector3.new(43.2,5.0,-0.10)))
 remote:FireClient(player)
end)
remote.Parent=game.ReplicatedStorage

local dm=require(modules.DataManager)
local bases=require(modules.BaseManager)
local reb=require(game.ReplicatedStorage.Modules.Config.RebirthConfig)
local request=Instance.new("RemoteFunction")
request.Name="LabResearch"
local quotes,busy,last={},{},{}
local pending={}
local points={Vector3.zero,Vector3.new(-19,4,0),Vector3.new(0,4,187),Vector3.new(22,4,174),Vector3.new(0,4,-150)}
local function scan(p)
 local d=dm.Get(p)
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if not d or not root then return end
 d.LabSeen=d.LabSeen or {}
 for i,pos in points do
  if i==1 then
   local lab=workspace:FindFirstChild("OceanLab")
   local panel=lab and lab:FindFirstChild("Panel")
   if not panel then continue end
   pos=panel.Position
  end
  if (root.Position-pos).Magnitude<22 then d.LabSeen[tostring(i)]=true end
 end
 p:SetAttribute("LabPins",d.LabPins or "")
end
task.spawn(function()
 while task.wait(2) do
  for _,p in game.Players:GetPlayers() do scan(p) end
 end
end)
game.Players.PlayerRemoving:Connect(function(p) pending[p]=nil quotes[p]=nil last[p]=nil end)
local registry=require(game.ReplicatedStorage.Modules.Fish.FishRegistry)
local policy=game:GetService("PolicyService")
local allowed={}
local function authorize(p)
 local ok,result=pcall(function() return policy:GetPolicyInfoForPlayerAsync(p) end)
 if p.Parent then allowed[p]=ok and type(result)=="table" and result.ArePaidRandomItemsRestricted==false end
end
game.Players.PlayerAdded:Connect(authorize)
for _,p in game.Players:GetPlayers() do task.spawn(authorize,p) end
game.Players.PlayerRemoving:Connect(function(p) allowed[p]=nil end)
local rng=Random.new()
local function offer(p,d,key,base)
 local level=d[key] or 0
 local i=level+1
 local fee=({200,3920,249600,14200000,472000000})[i]
 local limit=({1,3,4,5,6})[i] or 1
 local rate=({100,70,50,35,25})[i] or 100
 local misses=d[key.."Misses"] or 0
 local left=limit-misses
 local price
 if fee then
  local mean=1
  for _=2,left do mean=1+mean*(100-rate)/100 end
  price=math.ceil(mean*fee)
 end
 local tool=p.Character:FindFirstChildOfClass("Tool")
 local id=tool and tool:GetAttribute("IsHeldFish") and not tool:GetAttribute("InTransit") and tool:GetAttribute("CatchId")
 local fd=id and d.HeldFish and d.HeldFish[id]
 local species=fd and registry.ById[fd.SpeciesId]
 local before,after,count=0,0,0
 for _,tank in base.Tanks:GetChildren() do
  local st=bases.TankState[tank]
  if st and st.FishData and not st.Arrives then
   count+=1
   before+=bases.CalcFishIncome(p,st.FishData)
   after+=bases.CalcFishIncome(p,st.FishData,math.min(5,level+1))
  end
 end
 local msg
 local minR=({0,4,10,18,28})[i]
 if not price then msg="Đã đạt cấp V"
 elseif not species or carry.Pending(p) or steal.IsCarrying(p) then msg="Hãy cầm cá của bạn từ túi đồ."
 elseif not d.LabCollected then msg="Tự thu tiền từ bể ít nhất một lần."
 elseif d.Rebirths<minR then msg="Cần Rebirth "..minR end
 local target=reb.GetNext(d.Rebirths,bases.GetMaxSlots(p))
 return {id=id,species=fd and fd.SpeciesId,fish=species and species.Name,mutation=fd and fd.Mutation,rate=rate,fee=fee,left=left,misses=misses,trial=allowed[p]==true and left>1,key=key,level=level,price=price,cash=math.floor(d.Cash),before=before,after=after,
  rebirth=d.Rebirths,need=target and target.CashRequired,reason=msg,
  seen=d.LabSeen,pins=d.LabPins or ""}
end
local saving="Đã áp dụng trong phiên. Đang thử lưu lại, vui lòng chờ."
local function persist(p,d,attempt)
 if pending[p]~=d or dm.Get(p)~=d then return false end
 local ok,saved=pcall(dm.Save,p)
 if pending[p]~=d then return false end
 if ok and saved then pending[p]=nil return true end
 task.delay(math.min(60,2^math.min(6,attempt)),persist,p,d,attempt+1)
 return false
end
local function handle(p,op,key,arg)
 local now=os.clock()
 if busy[p] or now-(last[p] or -10)<.12 then return "Đợi một chút rồi thử lại." end
 last[p]=now
 local d=dm.Get(p)
 local base=bases.PlayerBase[p]
 local char=p.Character
 local root=char and char:FindFirstChild("HumanoidRootPart")
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 local lab=workspace:FindFirstChild("OceanLab")
 local panel=lab and lab:FindFirstChild("Panel")
 local prompt=panel and panel:FindFirstChildOfClass("ProximityPrompt")
 if not d or not base or not root or not hum or hum.Health<=0 or not prompt or not prompt.Enabled or
  (root.Position-panel.Position).Magnitude>prompt.MaxActivationDistance then return "Hãy đứng cạnh máy." end
 if key~="LabRadar" and key~="LabEconomy" then return "Nhánh không hợp lệ." end
 if pending[p] and op~="quote" then return saving end
 local receipt=d.LabReceipt
 if receipt and receipt.token==arg and receipt.key==key and receipt.op==op then return receipt.message end
 scan(p)
 local q=offer(p,d,key,base)
 local old=quotes[p]
 if op=="quote" then
  if pending[p] then q.reason=saving end
  q.token=game.HttpService:GenerateGUID(false)
  q.expires=now+30
  quotes[p]=q
  return q
 end
 if not old or old.key~=key or old.level~=q.level or now>=old.expires then
  return "Báo giá đã đổi. Mở lại để kiểm tra."
 end
 local message="Đã cập nhật ghim."
 if op=="pin" and old.pins==q.pins and key=="LabRadar" and q.level>0 and type(arg)=="number" and points[arg] and q.seen[tostring(arg)] then
  quotes[p]=nil
  local id=tostring(arg)
  if q.pins:find(id,1,true) then d.LabPins=q.pins:gsub(id,"")
  else d.LabPins=(q.pins..id):sub(-q.level) end
  scan(p)
 elseif (op=="buy" or (op=="try" and q.trial and old.trial)) and not old.reason and old.species==q.species and old.mutation==q.mutation and old.id==q.id and old.misses==q.misses and old.price==q.price and old.token==arg and not q.reason and
  old.rebirth==q.rebirth and old.cash==q.cash and old.before==q.before and old.after==q.after then
  local charge=if op=="try" then q.fee else q.price
  if d.Cash<charge then return "Chưa đủ tiền." end
  quotes[p]=nil
  d.Cash-=charge
  local won=op=="buy" or rng:NextInteger(1,100)<=q.rate
  if won then d[key]=q.level+1 end
  d[key.."Misses"]=if won then 0 else q.misses+1
  message=if won then "Nâng cấp thành công!" else "Chưa đạt • Đã trừ $"..charge.." • Giữ nguyên cá và cấp"
  d.LabReceipt={token=arg,key=key,op=op,message=message,charge=charge,level=d[key] or 0}
 else return "Báo giá đã đổi. Mở lại để kiểm tra." end
 pending[p]=d
 busy[p]=true
 if op~="pin" then pcall(bases.SyncPlayerTanksToData,p) end
 local saved=persist(p,d,1)
 busy[p]=nil
 return if saved then message else saving
end
request.OnServerInvoke=handle
request.Parent=game.ReplicatedStorage
