local RS=game:GetService("ReplicatedStorage")
local Styles=require(RS.Modules.Config:WaitForChild("BaseStyles"))
local Rebirth=require(RS.Modules.Config.RebirthConfig)
local Data=require(script.Parent.DataManager)
local Bases=require(script.Parent.BaseManager)
local House={}
local pending,last,failed={},{},{}
local function apply(base,tier,look)
 base:SetAttribute("HouseTier",tier)
 base:SetAttribute("HouseLook",look)
 local post=base:FindFirstChild("HouseStation")
 if post then post.Screen.SurfaceGui.Tier.Text="CẤP "..tier end
 local upper=base:GetAttribute("UnlockedFloors") or 1
 for _,deck in base.Floors:GetChildren() do
  Styles.paint(deck,look,deck.Name=="Floor_"..(upper-1))
 end
end
function House.attach(base,d)
 if not base then return end
 apply(base,Styles.rank(d))
end
function House.release(player,base)
 pending[player]=nil
 failed[player]=nil
 last[player]=nil
 if base then apply(base,1,1) end
end
function House.duration(d)
 local extra=Styles.bonus(Styles.rank(d))
 return 60+(Rebirth.GetBonuses(d.Rebirths).ExtraShieldSec or 0)+extra
end
function House.cooldown(base)
 local _,cool=Styles.bonus(base:GetAttribute("HouseTier") or 1)
 return cool
end
local function save(player,d,attempt)
 if pending[player]~=d or Data.Get(player)~=d then return end
 local ok,saved=pcall(Data.Save,player)
 if pending[player]~=d then return end
 if ok and saved then
  pending[player]=nil
 elseif attempt<5 then
  task.delay(2^attempt,save,player,d,attempt+1)
 else
  pending[player]=nil
  failed[player]=d
  warn("House save unconfirmed",player.UserId)
  if player.Parent then RS.FishRemotes.GameEvent:FireClient(player,"Toast","Chưa lưu được căn cứ. Hãy thử lưu lại tại trụ.",{255,160,70}) end
 end
end
local function state(p,d,msg)
 local tier,look=Styles.rank(d)
 return {tier=tier,look=look,cash=math.floor(d.Cash),duration=House.duration(d),message=msg,saving=pending[p]~=nil}
end
function House.handle(p,op,i,expected,oldLook)
 local now=os.clock()
 if last[p] and now-last[p]<.15 then return nil end
 last[p]=now
 local d=Data.Get(p)
 local base=Bases.PlayerBase[p]
 local char=p.Character
 local root=char and char:FindFirstChild("HumanoidRootPart")
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 if not d or not base or base:GetAttribute("OwnerUserId")~=p.UserId or not root or not hum or hum.Health<=0 then return nil end
 local post=base:FindFirstChild("HouseStation")
 if not post or (root.Position-post.Screen.Position).Magnitude>post.Screen.UpgradeHouse.MaxActivationDistance+.5 then return nil end
 if failed[p]==d then
  failed[p]=nil
  pending[p]=d
  task.spawn(save,p,d,1)
  return state(p,d,"Đang thử lưu lại.")
 end
 if op=="State" then return state(p,d) end
 if pending[p] then return state(p,d,"Đang lưu, vui lòng chờ.") end
 local _,look=Styles.rank(d)
 if oldLook~=look then return state(p,d,"Kiểu nhà đã đổi.") end
 local cost,why=Styles.decide(d,op,i,expected)
 if not cost then return state(p,d,why) end
 Bases.SyncPlayerTanksToData(p)
 d.Cash-=cost
 if op=="Buy" then d.HouseTier=i end
 d.HouseLook=i
 pending[p]=d
 task.spawn(save,p,d,1)
 House.attach(base,d)
 local cash=p:FindFirstChild("leaderstats") and p.leaderstats:FindFirstChild("Cash")
 if cash then cash.Value=math.floor(d.Cash) end
 return state(p,d,if cost>0 then "Đã mua và trang bị!" else "Đã đổi kiểu nhà!")
end
function House.start()
 for i=1,8 do
  local base=Bases.GetBaseById(i)
  if base then
   base:GetAttributeChangedSignal("UnlockedFloors"):Connect(function()
    local player=Bases.BaseOwners[i]
    local d=player and Data.Get(player)
    if d then task.defer(function()
     if Bases.PlayerBase[player]==base and Data.Get(player)==d then House.attach(base,d) end
    end) end
   end)
  end
 end
 local remote=Instance.new("RemoteFunction")
 remote.Name="HouseAction"
 remote.OnServerInvoke=House.handle
 remote.Parent=RS.FishRemotes
end
return House
