local Vector3={new=vector.create}
local root={Position=vector.create(35,22,0)}
local held=true
local tool={GetAttribute=function(_,k)return ({IsHeldFish=true,CatchId="test"})[k]end}
local p={Character={FindFirstChild=function()return root end,FindFirstChildOfClass=function(_,n)if n=="Tool" then return held and tool or nil end return {Health=100}end},SetAttribute=function()end}
local d={LabCollected=true,Rebirths=32,Cash=1e12,HeldFish={test={SpeciesId="fish"}}}
local dm={Get=function()return d end,Save=function()return true end}
local registry={ById={fish={Name="Fish"}}}
local workspace={FindFirstChild=function()return {Panel={Position=root.Position}}end}
local bases={PlayerBase={[p]={Tanks={GetChildren=function()return {} end}}},GetMaxSlots=function()return 40 end}
function bases.SyncPlayerTanksToData() end
local reb={GetNext=function()end}
local carry={Pending=function()return false end}
local steal={IsCarrying=function()return false end}
local allowed={[p]=true}
local rng={NextInteger=function()return 100 end}
local time=10
local os={clock=function()time+=1 return time end}
local game={HttpService={GenerateGUID=function()return tostring(time) end}}
local quotes,busy,last={},{},{}
local points={Vector3.new(43.5,22,0),Vector3.new(-19,4,0),Vector3.new(0,4,187),Vector3.new(22,4,174),Vector3.new(0,4,-150)}
local function scan(p)
 local d=dm.Get(p)
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if not d or not root then return end
 d.LabSeen=d.LabSeen or {}
 for i,pos in points do
  if vector.magnitude(root.Position-pos)<22 then d.LabSeen[tostring(i)]=true end
 end
 p:SetAttribute("LabPins",d.LabPins or "")
end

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
 local fd=id and d.HeldFish[id]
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
 if not d or not base or not root or not hum or hum.Health<=0 or not lab or
  vector.magnitude(root.Position-lab.Panel.Position)>11 then return "Hãy đứng cạnh máy." end
 if key~="LabRadar" and key~="LabEconomy" then return "Nhánh không hợp lệ." end
 scan(p)
 local q=offer(p,d,key,base)
 local old=quotes[p]
 quotes[p]=nil
 if op=="quote" then
  q.token=game.HttpService:GenerateGUID(false)
  q.expires=now+30
  quotes[p]=q
  return q
 end
 if op=="pin" and key=="LabRadar" and q.level>0 and type(arg)=="number" and points[arg] and q.seen[tostring(arg)] then
  local id=tostring(arg)
  if q.pins:find(id,1,true) then d.LabPins=q.pins:gsub(id,"")
  else d.LabPins=(q.pins..id):sub(-q.level) end
  scan(p)
 elseif (op=="buy" or (op=="try" and q.trial and old and old.trial)) and old and old.id==q.id and old.misses==q.misses and old.price==q.price and old and old.token==arg and old.key==key and now<old.expires and not q.reason and
  old.level==q.level and old.rebirth==q.rebirth and old.cash==q.cash and old.before==q.before and old.after==q.after then
  local charge=if op=="try" then q.fee else q.price
  if d.Cash<charge then return "Chưa đủ tiền." end
  d.Cash-=charge
  local won=op=="buy" or rng:NextInteger(1,100)<=q.rate
  if won then d[key]=q.level+1 end
  d[key.."Misses"]=if won then 0 else q.misses+1
  q.failed=not won
  bases.SyncPlayerTanksToData(p)
 else return "Báo giá đã đổi. Mở lại để kiểm tra." end
 busy[p]=true
 local ok,saved=pcall(dm.Save,p)
 busy[p]=nil
 if not ok or not saved then
  return "Đã áp dụng trong phiên. Chưa xác nhận lưu, đừng mua lại."
 end
 if q.failed then return "Chưa đạt • Đã trừ $"..q.fee.." • Giữ nguyên cá và cấp" end
 return if op=="pin" then "Đã cập nhật ghim." else "Nâng cấp thành công!"
end

local function call(op,q)return handle(p,op,"LabEconomy",q and q.token) end
for i,price in {200,5449,468000,35863964,1551976563} do
 local q=call("quote")
 assert(q.price==price,tostring(q.price))
 local cash=d.Cash
 held=false call("buy",q) held=true assert(d.Cash==cash)
 allowed[p]=false q=call("quote") call("try",q) assert(d.Cash==cash)
 allowed[p]=true q=call("quote")
 while q.left>1 do
  call("try",q)
  local nextQ=call("quote")
  assert(nextQ.left==q.left-1 and nextQ.level==i-1)
  q=nextQ
 end
 assert(q.price==q.fee)
 call("buy",q)
 local after=d.Cash
 call("buy",q)
 assert(d.Cash==after and d.LabEconomy==i and d.LabEconomyMisses==0)
end
assert(not call("quote").price)
print("PASS levels I-V")
