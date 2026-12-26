local rs=game.ReplicatedStorage
assert(not rs:FindFirstChild("HousePreview"))
local original=workspace.StealAFishWorld.Bases.Base_1.Floors.Floor_0
local deck=Instance.new("Model")
deck.Name="HousePreview"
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
local floor=workspace.StealAFishWorld.Bases.Base_1.Floor:Clone()
floor:ClearAllChildren()
floor.Parent=deck
deck.Parent=rs
return #deck:GetDescendants()
