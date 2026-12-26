local api=game.ReplicatedStorage.FishRemotes.HouseAction
local b=workspace.StealAFishWorld.Bases.Base_1
for i=3,6 do
 local r=api:InvokeServer("Buy",i,i-1,i-1)
 assert(r.tier==i)
 task.wait(.35)
 assert(b:GetAttribute("HouseTier")==i-1 and workspace:FindFirstChild("HouseGlow"))
 local second=api:InvokeServer("Buy",i,i-1,i-1)
 assert(r.cash==second.cash)
 task.wait(2.5)
 assert(b:GetAttribute("HouseTier")==i and workspace.CurrentCamera.CameraType==Enum.CameraType.Custom)
end
return api:InvokeServer("State")