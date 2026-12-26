local config=game.ReplicatedStorage.Modules.Config
local fresh=config.BaseStyles:Clone()
fresh.Source=fresh.Source:gsub('WaitForChild%(\'HouseRegalia\'%)','WaitForChild("HouseRegalia"):Clone()')
local Styles=require(fresh)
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
  assert(#deck:GetDescendants()==n and deck.Header.Color==orig)
  deck:Destroy()
  task.wait()
 end
end
return {count,max}