local wildlife=game:GetService("ReplicatedStorage"):WaitForChild("Assets"):WaitForChild("OceanWildlife")
local Registry=require(game.ReplicatedStorage.Modules.Fish.FishRegistry)
local Service={}
task.spawn(function()
 local shark=wildlife:WaitForChild('blue_shark'):WaitForChild('Body')
 local first=wildlife:WaitForChild('blue_whale'):WaitForChild('Body')
 local shared=wildlife:WaitForChild('clownfish'):WaitForChild('Body')
 game:GetService('ContentProvider'):PreloadAsync({shark,first.TextureID,shared.TextureID})
end)
local angles,sin=CFrame.Angles,math.sin
local rates={Idle=.58,Turning=1.3,Stolen=1.5,Purchased=1.22,ReturningToBase=1.17,ReturningToOwner=1.25}
function Service.Create(r,parent)
 local visual=Registry.Visual(r.sp.Id)
 local source=wildlife:FindFirstChild(visual.ModelName)
 if not source or not source.PrimaryPart then return false end
 local joints=source:GetAttribute("JointCount")
 if not joints or not source.PrimaryPart:FindFirstChild(visual.ModelName.."_Spine"..(joints-1),true) then return false end
 local rig=source:Clone()
 r.rig=rig
 r.body=rig.PrimaryPart
 r.profile=visual.Group
 if r.body:FindFirstChildOfClass("SurfaceAppearance") then
  r.body.Reflectance=0
 else
  r.body.Material=Enum.Material.SmoothPlastic
  r.body.Reflectance=r.profile=="jelly" and .044 or .012
 end
 r.joints={}
 for i=0,joints-1 do r.joints[i+1]=r.body:FindFirstChild(visual.ModelName.."_Spine"..i,true) end
 local size=r.body.Size
 r.extent=math.max(size.X,size.Y,size.Z)
 r.body.Transparency=1
 r.cycle=r.phase
 r.lastLength=0
 rig.Parent=parent
 return true
end
function Service.Pose(r,dt,mode)
 local k=r.profile
 local rate=rates[mode] or 1
 local amp=mode=="Idle" and .59 or mode=="Turning" and 1.36 or 1
 local whale=k=="whale"
 r.cycle+=math.min(dt,.17)*rate*(whale and 2.4 or k=="ray" and 3.3 or k=="octo" and 3.1 or k=="fish" and 7 or 4.5)
 local t=r.cycle
 for j,b in r.joints do
    local i=j-1
    local bend=amp*sin(t*.83-i*.84)*(.012+i*i*.017)
    if k=="ray" then
     b.Transform=angles(0,0,0)+Vector3.yAxis*(math.sin(t-i*.58)*i*i*.009*r.rig:GetScale())
    elseif k=="jelly" then
     b.Transform=angles(0,0,.014*sin(t-i*.42))+Vector3.yAxis*(.012*sin(t-i*.3)*r.rig:GetScale())
    elseif k=="slow" or k=="crab" or k=="bug" then
     b.Transform=angles(.008*sin(t-i),.009*sin(t-i),0)
    elseif k=="whale" or k=="prawn" then
     b.Transform=angles(0,0,bend)
    else
     b.Transform=angles(0,bend*(k=="snake" and 1.65 or 1),0)
    end
 end
end
function Service.Place(r,pos,dir,len,mode,t,dist)
 if math.abs(r.lastLength-len)>.002*len then
  r.rig:ScaleTo(math.max(.01,len/r.extent))
  r.lastLength=len
 end
 local pitch=math.sin(r.cycle)*.012
 local axis=dir.Magnitude>.01 and dir.Unit or Vector3.xAxis
 local up=math.abs(axis.Y)>.995 and Vector3.zAxis or Vector3.yAxis
 local look=CFrame.lookAt(pos,pos+axis,up)*CFrame.Angles(0,math.pi/2,0)
 r.rig:PivotTo(look*angles(.022*sin(r.cycle*.5),0,pitch)*angles(0,math.pi,0))
 r.body.Transparency=0
 r.body.CastShadow=dist<85
end
return Service
