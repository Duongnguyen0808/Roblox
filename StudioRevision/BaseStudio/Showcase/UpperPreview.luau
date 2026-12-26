local rs=game.ReplicatedStorage
assert(not rs:FindFirstChild("HouseUpperPreview"))
local original=game.ServerStorage.LockedBaseFloors.Base_1.Floor_1
local deck=Instance.new("Model")
deck.Name="HouseUpperPreview"
local function copy(src,dst)
 for _,x in src:GetChildren() do
  if x:IsA("BasePart") or x.Name=="Sun" then
   local part
   if x:IsA("BasePart") then
    part=x:Clone()
    part:ClearAllChildren()
    part.CanCollide=false
    part.CanTouch=false
    part.CanQuery=false
   else
    part=Instance.new("Folder")
    part.Name=x.Name
   end
   copy(x,part)
   part.Parent=dst
  end
 end
end
copy(original,deck)

deck.Parent=rs
return #deck:GetDescendants()
