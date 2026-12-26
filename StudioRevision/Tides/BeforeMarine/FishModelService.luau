local Detail=require(script.Parent:WaitForChild("ReefDetail"))
local models=game:GetService("ReplicatedStorage"):WaitForChild("Assets"):WaitForChild("MarineModels")
local Registry=require(game.ReplicatedStorage.Modules.Fish.FishRegistry)
local Service={}
local clips={}
local states={Idle="Hover",Turning="Bank",Purchased="Bank",ReturningToBase="Home",ReturningToOwner="Home",Stolen="Rush",Held="Hover"}
local rates={Idle=.58,Turning=1.3,Stolen=1.5,Purchased=1.22,ReturningToBase=1.17,ReturningToOwner=1.25}
for n,id in {Cruise="116400209034478",Hover="135420612060659",Bank="103843778202676",Rush="71124108487289",Home="124308395334609"} do
 local clip=Instance.new("Animation")
 clip.Name=n
 clip.AnimationId="rbxassetid://"..id
 clips[n]=clip
end
local function play(r,mode,speed)
 local key=states[mode] or "Cruise"
 if r.clip~=key then
    if r.track then r.track:Stop(.17) end
    r.clip=key
    local track=r.tracks[key]
    if not track then
        track=r.animator:LoadAnimation(clips[key])
        r.tracks[key]=track
    end
    r.track=track
    track.Looped=true
    track:Play(.18,1,speed)
 elseif r.hidden or mode~=r.previous then
    r.track:AdjustSpeed(speed)
 end
end
local angles=CFrame.Angles
local sin=math.sin
local function joint(b)
 local n=b.Name
 if n=="Bell" then return {"Bell",0,b} end
 local i=n:match("^Spine(%d+)")
 if i then return {"Spine",tonumber(i),b} end
 local side,j=n:match("^Wing([LR])(%d+)")
 if side then return {"Wing",tonumber(j),b,side=="L" and -1 or 1} end
 local arm,k=n:match("^Arm(%d+)_(%d+)")
 if arm then return {"Arm",tonumber(k),b,tonumber(arm)} end
 if n:sub(1,3)=="Fin" then return {"Fin",0,b,n=="FinL" and -1 or 1} end
end
function Service.Create(r,parent)
 local visual=Registry.Visual(r.sp.Id)
 local source=models:FindFirstChild(visual.ModelName)
 if not source then return false end
 local rig=source:Clone()
 r.rig=rig
 r.tracks={}
 r.animator=rig.AnimationController.Animator
 r.body=rig.PrimaryPart
 r.profile=visual.Group
 r.body.Material=Enum.Material.SmoothPlastic
 r.body.Reflectance=({jelly=.068,fish=.038,whale=.019,ray=.025,slow=.015,crab=.025})[r.profile] or .023
 if r.profile=="shark" then
    r.body.Color=Color3.fromRGB(165,183,188)
    r.body.Material=Enum.Material.SmoothPlastic
    r.body.Reflectance=.035
 end
 r.joints={}
 for _,b in rig:GetDescendants() do
  if b:IsA("Bone") then
   local unit=joint(b)
   if unit then table.insert(r.joints,unit) end
  end
 end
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
 if #r.joints==0 then play(r,mode,rate) end
 local amp=mode=="Idle" and .59 or mode=="Turning" and 1.36 or 1
 local whale=k=="whale"
 r.cycle+=math.min(dt,.17)*rate*(whale and 2.4 or k=="ray" and 3.3 or k=="octo" and 3.1 or k=="fish" and 7 or 4.5)
 local t=r.cycle
 for _,j in r.joints do
  local kind,i,b,s=j[1],j[2],j[3],j[4]
  local f=t-i*.63
  if kind=="Bell" then
   local jelly=k=="jelly"
   b.Transform=angles(jelly and .12*sin(t) or .046*sin(t),0,0)+Vector3.new(0,0,r.extent*(jelly and .075 or .014)*sin(t))
  elseif kind=="Spine" then
   local a=amp*sin(f)*((k=="lev" or k=="snake") and .138 or (.014+math.min(i,7)^1.35*.011))
   b.Transform=whale and angles(a,0,0) or angles(.018*sin(f+.4),0,a)
  elseif kind=="Fin" then
   b.Transform=angles(0,s*amp*.15*sin(t+.63),s*.09*sin(t))
  elseif kind=="Wing" then
   b.Transform=angles(0,s*amp*.335*sin(f),.037*s*sin(f+.6))
  elseif kind=="Arm" then
   local u=f+s*2.4
   if k=="bug" or k=="crab" or k=="prawn" then u=f*1.55+s*.89 end
   b.Transform=angles(amp*.23*sin(u),.15*sin(.78*u),amp*.21*sin(u+.93))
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
 r.rig:PivotTo(look*angles(.022*sin(r.cycle*.5),0,pitch))
 r.body.Transparency=0
 r.body.CastShadow=dist<85
 Detail.Update(r,dist,len,mode)
end
Service.HideDetail=Detail.Hide
return Service
