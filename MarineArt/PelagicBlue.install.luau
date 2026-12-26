local bank=game.ReplicatedStorage.Assets:FindFirstChild("OceanWildlife") or Instance.new("Folder",game.ReplicatedStorage.Assets)
bank.Name="OceanWildlife"
local report={}
for _,key in {"PelagicBlue"} do
 local group=game.ServerStorage:FindFirstChild(key)
 assert(group,key)
 for _,b in group:GetDescendants() do
  if not b:IsA("MeshPart") then continue end
  local id=b.Name
  local root=group:FindFirstChild(id.."_Spine0",true)
  assert(root and root:IsA("Bone") and b:FindFirstChildOfClass("SurfaceAppearance"),id)
  local cf=b.CFrame:ToObjectSpace(root.WorldCFrame)
  local rig=Instance.new("Model") rig.Name=id
  local body=b:Clone() for _,child in body:GetChildren() do if not child:IsA("SurfaceAppearance") then child:Destroy() end end body.Name="Body"
  body.Anchored=true body.CanCollide=false body.CanTouch=false body.CanQuery=false
  body.PivotOffset=CFrame.identity body.CFrame=CFrame.Angles(0,math.pi,0)
  body.Color=Color3.new(1,1,1) body.Parent=rig
  local bone=root:Clone() bone.CFrame=cf bone.Parent=body
  rig.PrimaryPart=body rig.WorldPivot=CFrame.identity
  local ctrl=Instance.new("AnimationController",rig) Instance.new("Animator",ctrl)
  local old=bank:FindFirstChild(id) assert(id=="blue_shark" and old and old.Body.MeshId=="rbxassetid://102001105111620")
  rig:SetAttribute("JointCount",4)
  local archive=Instance.new("Folder",game.ServerStorage) archive.Name="BlueSharkPrevious84" old.Parent=archive
  rig.Parent=bank
  table.insert(report,id..","..body.MeshId..","..body.TextureID..","..string.format("%.4f,%.4f,%.4f",body.Size.X,body.Size.Y,body.Size.Z))
 end
end
game:GetService("ChangeHistoryService"):SetWaypoint("Prepare marine rigs")
return table.concat(report,"\n")