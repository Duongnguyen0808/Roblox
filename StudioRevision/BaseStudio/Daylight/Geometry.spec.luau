local config=game.ReplicatedStorage.Modules.Config
local fresh=config.BaseStyles:Clone()
fresh.Source=fresh.Source:gsub('WaitForChild%(\'HouseRegalia\'%)','WaitForChild("HouseRegalia"):Clone()')
local Styles=require(fresh)
for i=1,6 do
 local mult,cool=Styles.bonus(i)
 assert(mult*60==({60,120,240,480,960,1920})[i] and mult*70==({70,140,280,560,1120,2240})[i])
 assert(cool==16-i)
end
local function windows(deck)
 local faces,panes=0,0
 for _,o in deck:GetChildren() do
  if o.Name=="Face" then assert(o.Transparency==1 and o.CanCollide) faces+=1 end
  if o.Name=="Sky" or o.Name=="Window" then assert(o.Transparency==1) end
 end
 for _,o in deck.HouseWindows:GetChildren() do
  assert(not o.CanCollide and not o.CanTouch and not o.CanQuery)
  if o.Name=="Pane" then panes+=1 assert(o.Transparency>.75) end
 end
 assert(faces==2 and panes==2)
end
local count,max=0,0
for _,b in workspace.StealAFishWorld.Bases:GetChildren() do
 local post=b.HouseStation
 local s=math.sign(b.Floor.Position.X)
 assert((post.Screen.Position.Z-b.Floor.Position.Z)*s>18 and post.Screen.CFrame.LookVector.X*s<-.99)
 assert(post.Screen.UpgradeHouse.KeyboardKeyCode==Enum.KeyCode.E)
 for j=0,4 do
  local deck=(b.Floors:FindFirstChild("Floor_"..j) or game.ServerStorage.LockedBaseFloors[b.Name]["Floor_"..j]):Clone()
  local n=#deck:GetDescendants()
  local orig=deck.Header.Color
  for i=2,6 do
   Styles.paint(deck,i,true)
   windows(deck)
   assert(deck.HouseTrim:FindFirstChild("Eave"))
   local ext=deck.HouseTrim.Eave
   assert(math.abs(ext.Size.X-deck.Crown.Size.X-1.5)<.01)
   max=math.max(max,#deck.HouseTrim:GetDescendants())
   assert(deck.Header.Color==Styles.list[i].roof)
   for _,part in deck.HouseTrim:GetDescendants() do if not part:IsA("BasePart") then continue end assert(not part.CanCollide and not part.CanTouch and not part.CanQuery) end
   if i==6 then assert(deck.HouseTrim.RoyalCourt:FindFirstChild("Upholstery")) end
   if i==5 then assert(deck.HouseTrim.AstralWyrm:FindFirstChild("Jaw")) end
   local guards,lanterns=0,0
   for _,obj in deck.HouseTrim:GetChildren() do
    if obj.Name=="SkyLantern" then lanterns+=1 end
    if obj.Name=="Sentinel" then guards+=1 end
   end
   assert(guards==(if i==6 and j==0 then 2 else 0))
   assert(lanterns==(if i==2 then 6 else 0))
   Styles.paint(deck,i,false)
   assert(not deck.HouseTrim:FindFirstChild("RoyalCourt") and not deck.HouseTrim:FindFirstChild("AstralWyrm"))
   assert(not deck.HouseTrim:FindFirstChild("Eave"))
   count+=1
  end
  Styles.paint(deck,1,true)
  windows(deck)
  assert(#deck:GetDescendants()==n+1+#deck.HouseWindows:GetChildren() and deck.Header.Color==orig)
  count+=1
  deck:Destroy()
  task.wait()
 end
end
return {count,max}