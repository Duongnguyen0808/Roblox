local RS=game:GetService("ReplicatedStorage")
local Styles=require(RS.Modules.Config:WaitForChild("BaseStyles"))
local Rebirth=require(RS.Modules.Config.RebirthConfig)
local Data=require(script.Parent.DataManager)
local Bases=require(script.Parent.BaseManager)
local House={}
local pending,last,failed={},{},{}
local changing,wardrobe={},{}
local flash=Instance.new("RemoteEvent")
flash.Name="HouseReveal"
local function dress(char,enabled)
 local previous=char:FindFirstChild("HouseRegaliaV1")
 if previous then
  if enabled then return end
  previous:Destroy()
 end
 if not enabled then return end
 local head=char:FindFirstChild("Head")
 local body=char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
 if not head or not body then return end
 local clothes=Instance.new("Folder")
 clothes.Name="HouseRegaliaV1"
 local V,CF,A=Vector3.new,CFrame.new,CFrame.Angles
 local gold=Color3.fromHex("FFBF35")
 local function wear(anchor,n,offset,size,color,material)
  local p=Instance.new("Part")
  p.Name=n p.Size=size p.Color=color p.Material=material or Enum.Material.Metal
  p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true p.CastShadow=false
  p.CFrame=anchor.CFrame*offset
  local joint=Instance.new("WeldConstraint")
  joint.Part0=anchor joint.Part1=p joint.Parent=p
  p.Parent=clothes
  return p
 end
 local k=math.clamp(head.Size.Y,.8,1.55)
 local hat=wear(head,"Crown",CF(0,.84*k,0),V(1.7,.9,1.7)*k,gold)
 local mesh=Instance.new("SpecialMesh")
 mesh.MeshType=Enum.MeshType.FileMesh mesh.MeshId="rbxassetid://959221541" mesh.TextureId="rbxassetid://959221603"
 mesh.Scale=V(1.41,1.42,1.27)*k mesh.Parent=hat
 local width=body.Size.X
 local y=body.Size.Y*.5
 local z=body.Size.Z*.5
 local back=CF(0,y-1.55*k,z+.49*k)*A(-.23,0,0)
 wear(body,"Mantle",back,V(width+.45*k,3.15*k,.15),Color3.fromHex("A91337"),Enum.Material.Fabric)
 wear(body,"RoyalSeal",back*CF(0,.17,.115)*A(0,0,.785),V(.77,.77,.08)*k,gold)
 wear(body,"Sapphire",back*CF(0,.17,.17)*A(0,0,.785),V(.44,.44,.08)*k,Color3.fromHex("28C5F2"))
 wear(body,"Hem",back*CF(0,-1.5*k,0),V(width+.51*k,.16,.19),gold)
 for _,s in {-1,1} do
  wear(body,"Braid",back*CF(s*(width*.5+.16*k),0,0),V(.12,3.15*k,.19),gold)
  local pad=wear(body,"Epaulet",CF(s*width*.52,y-.08,0),V(.97,.49,1.32)*k,gold)
  Instance.new("SpecialMesh",pad).MeshType=Enum.MeshType.Sphere
  wear(body,"Sash",CF(s*width*.25,y-.26,-z-.1)*A(0,0,s*.44),V(width*.61,.25,.15),gold)
 end
 wear(body,"Brooch",CF(0,y-.44,-z-.23)*A(0,0,.785),V(.35,.35,.2),Color3.fromHex("49EEFF"),Enum.Material.Neon)
 clothes.Parent=char
end
local function outfit(p,royal)
 if wardrobe[p] then wardrobe[p]:Disconnect() wardrobe[p]=nil end
 if p.Character then dress(p.Character,royal) end
 if not royal then return end
 local connection
 connection=p.CharacterAdded:Connect(function(char)
  task.defer(function()
   char:WaitForChild("Head",8)
   local h=char:WaitForChild("Humanoid",8)
   if h then char:WaitForChild(h.RigType==Enum.HumanoidRigType.R15 and "UpperTorso" or "Torso",8) end
   if wardrobe[p]==connection and p.Character==char then dress(char,true) end
  end)
 end)
 wardrobe[p]=connection
end
local function seat(base,deck)
 local room=deck.HouseTrim:FindFirstChild("RoyalCourt")
 if not room then return end
 local chair=Instance.new("Seat")
 chair.Name="Throne"
 chair.Size=Vector3.new(2.5,.2,2.25)
 chair.CFrame=room:GetPivot()*CFrame.new(0,2.43,0)
 chair.Anchored=true chair.CanCollide=false chair.CanTouch=false chair.CanQuery=false chair.Transparency=1
 local prompt=Instance.new("ProximityPrompt")
 prompt.ActionText="Ngồi lên ngai" prompt.ObjectText="Đế cung" prompt.RequiresLineOfSight=false
 prompt.MaxActivationDistance=6
 prompt.Triggered:Connect(function(p)
  local char=p.Character
  local h=char and char:FindFirstChildOfClass("Humanoid")
  local root=char and char:FindFirstChild("HumanoidRootPart")
  if Bases.PlayerBase[p]~=base or base:GetAttribute("OwnerUserId")~=p.UserId or not chair:IsDescendantOf(base)
   or not h or h.Health<=0 or h.Sit or not root or chair.Occupant or (root.Position-chair.Position).Magnitude>6.5 then return end
  chair:Sit(h)
 end)
 prompt.Parent=chair
 chair.Parent=room
end
local function apply(base,tier,look)
 base:SetAttribute("HouseTier",tier)
 base:SetAttribute("HouseLook",look)
 local post=base:FindFirstChild("HouseStation")
 if post then post.Screen.SurfaceGui.Tier.Text="CẤP "..tier end
 local upper=base:GetAttribute("UnlockedFloors") or 1
 for _,deck in base.Floors:GetChildren() do
  local top=deck.Name=="Floor_"..(upper-1)
  Styles.paint(deck,look,top)
  if top and look==6 then seat(base,deck) end
 end
end
function House.attach(base,d)
 if not base then return end
 local p=Bases.BaseOwners[base:GetAttribute("BaseId")]
 if not p then
  for owner,b in Bases.PlayerBase do if b==base then p=owner break end end
 end
 if p and changing[p] then return end
 local tier,look=Styles.rank(d)
 apply(base,tier,look)
 if p then outfit(p,look==6) end
end
function House.release(player,base)
 changing[player]=nil
 outfit(player,false)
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
 if changing[p] then return state(p,d,"Đang biến đổi căn cứ.") end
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
 local token={}
 changing[p]=token
 local finish=workspace:GetServerTimeNow()+1.35
 flash:FireAllClients(base,i,p.UserId,finish)
 task.delay(1.35,function()
  if changing[p]~=token then return end
  changing[p]=nil
  if Bases.PlayerBase[p]==base and Data.Get(p)==d and base:GetAttribute("OwnerUserId")==p.UserId then House.attach(base,d) end
 end)
 local cash=p:FindFirstChild("leaderstats") and p.leaderstats:FindFirstChild("Cash")
 if cash then cash.Value=math.floor(d.Cash) end
 return state(p,d,if cost>0 then "Đã mua và trang bị!" else "Đã đổi kiểu nhà!")
end
function House.start()
 flash.Parent=RS.FishRemotes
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
