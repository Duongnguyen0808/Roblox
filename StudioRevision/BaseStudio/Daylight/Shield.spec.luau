-- Isolated Studio Edit. Use real shield boards on unparented base clones.
local config=game.ReplicatedStorage.Modules.Config
local style=config.BaseStyles:Clone()
style.Source=style.Source:gsub('WaitForChild%(\'HouseRegalia\'%)','WaitForChild("HouseRegalia"):Clone()')
local src=game.ServerScriptService.Modules.HouseManager.Source
src=src:gsub("local Styles=[^\n]+","local Styles=require(script.Styles)")
src=src:gsub("local Data=[^\n]+","local Data={}")
src=src:gsub("local Bases=[^\n]+","local Bases={BaseOwners={},PlayerBase={}}")
local module=Instance.new("ModuleScript") module.Source=src
style.Name="Styles" style.Parent=module
local manager=require(module)
local styles=require(style)
local cases=0
for _,b in workspace.StealAFishWorld.Bases:GetChildren() do
 local duplicate=Instance.new("Model")
 duplicate:SetAttribute("BaseId",b:GetAttribute("BaseId"))
 b.Floors:Clone().Parent=duplicate
 b.ShieldButton:Clone().Parent=duplicate
 local gui=duplicate.Floors.Floor_0.Sun:FindFirstChild("SurfaceGui",true)
 for _,r in {0,1,4,10,32} do
  local d={Rebirths=r}
  local start=manager.duration(d)
  for i=1,6 do
   d.HouseTier=i d.HouseLook=i
   manager.attach(duplicate,d)
   assert(manager.duration(d)==start*2^(i-1))
   assert(gui.TextLabel.Text=="KHIÊN  •  "..styles.time(manager.duration(d)),gui.TextLabel.Text)
   assert(gui.Tier.Text:find(styles.list[i].name,1,true))
   assert(manager.cooldown(duplicate)==16-i)
   cases+=1
  end
  d.HouseLook=1
  assert(manager.duration(d)==start*32)
  task.wait()
 end
 duplicate:Destroy()
end
return cases