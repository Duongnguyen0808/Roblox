local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local AuraController=require(script.Parent:WaitForChild("AuraController"))
local modules=ReplicatedStorage:WaitForChild("Modules")
local Registry=require(modules:WaitForChild("Fish"):WaitForChild("FishRegistry"))
local Swim=require(modules.Config:WaitForChild("SwimConfig"))
local Aura=require(modules.Config:WaitForChild("AuraConfig"))
local Species=Registry.ById
local Tiers=require(ReplicatedStorage.Modules:WaitForChild("Config"):WaitForChild("RarityConfig")).Tiers
local Graphics=require(ReplicatedStorage.Modules:WaitForChild("Config"):WaitForChild("GraphicsSettings"))
local Collection=game:GetService("CollectionService")
local world=workspace:WaitForChild("StealAFishWorld")
local trackedFish={}
local localFX=Instance.new("Folder",workspace)
localFX.Name="SwimRender"
local V=Vector3.new
local pi=math.pi
local function route(rec,t)
 local m=rec.model
 local root=rec.root
 local mode=m:GetAttribute("FishState") or "Idle"
 local pos=root.Position
 local dir=root.CFrame.LookVector
 local len=m:GetAttribute("SizeStuds")
 local age=t-rec.born
 local origin=m:GetAttribute("RiverOrigin")
 if origin then
    local speed=m:GetAttribute("RiverSpeed") or Swim.StreamSpeed
    pos=origin+V(.8*math.sin(age*1.2),0,speed*age)
    dir=V(.96*math.cos(age*1.2),0,speed).Unit
 end
 local scale=1
 if mode=="Idle" then
    local side=pos.X>0 and -1 or 1
    local phase=age*.64+rec.phase
    dir=V(side,.03,math.sin(phase)*.55).Unit
    pos+=V(math.sin(phase)*.47,0,math.cos(phase)*.42)
 elseif mode=="Held" or mode=="Stolen" then
    local char=m:FindFirstAncestorOfClass("Model")
    local hrp=char and char:FindFirstChild("HumanoidRootPart")
    dir=hrp and hrp.CFrame.LookVector or dir
 elseif mode=="Spawn" then
    scale=.78+.22*math.clamp(age/.6,0,1)
 elseif mode=="Despawn" then
    scale=math.clamp((144-pos.Z)/1.3,.01,1)
 elseif m:GetAttribute("From") then
    local start=m:GetAttribute("TripStart")
    local source=m:GetAttribute("From")
    local duration=m:GetAttribute("TripEnd")-start
    local progress=math.clamp((t-start-.68)/(duration-.68),0,1)
    local turn=math.clamp((t-start-.25)/.43,0,1)
    local target=pos
    local gap=target-source
    local heading=math.atan2(gap.X,gap.Z)*turn
    dir=V(math.sin(heading),0,math.cos(heading))
    local startLength=m:GetAttribute("StartLength") or len
    len=startLength+(len-startLength)*progress^2
    -- steer through the front door before approaching the display
    local base=m:FindFirstAncestorWhichIsA("Model")
    local home=base and base:GetAttribute("HomePoint")
    local gate=home and V(home.X,math.max(target.Y,source.Y),home.Z) or target
    local function path(q)
      local p=source:Lerp(gate,q):Lerp(gate:Lerp(target,q),q)
      return p+V(0,math.sin(pi*q)*1.5,0)
    end
    pos=path(progress)
    local d=path(math.min(1,progress+.012))-pos
    if progress>0 and d.Magnitude>.001 then dir=d.Unit end
 end
 local bob=math.sin(t*1.8+rec.phase)*math.min(.34,.06*len)
 return pos+V(0,bob,0),dir,len*scale,mode
end

local Service=require(script.Parent:WaitForChild("FishModelService"))
local swimmers={}
local function attach(m)
 if swimmers[m] or not m:IsDescendantOf(workspace) then return end
 local sp=Species[m:GetAttribute("SpeciesId")]
 if not sp then return end
 swimmers[m]={model=m,sp=sp,rank=Tiers[sp.Rarity].Index,
  born=m:GetAttribute("BornAt") or workspace:GetServerTimeNow(),phase=math.random()*6.28,tick=0}
end
local function release(m)
 local r=swimmers[m]
 if r then
    if r.rig then r.rig:Destroy() end
    swimmers[m]=nil trackedFish[m]=nil
 end
end
Collection:GetInstanceAddedSignal("Swimmer"):Connect(attach)
Collection:GetInstanceRemovedSignal("Swimmer"):Connect(release)
workspace.DescendantAdded:Connect(function(m)
 if m:IsA("Model") and m:HasTag("Swimmer") then task.defer(attach,m) end
end)
for _,m in Collection:GetTagged("Swimmer") do attach(m) end

local function update(r,cam,t,dt)
 local m=r.model
 if not m:IsDescendantOf(workspace) then release(m) return end
 local root=m.PrimaryPart
 if not root then return end
 r.root=root
 local pos,dir,len,mode=route(r,t)
 local dist=(pos-cam.CFrame.Position).Magnitude
 local pt=cam:WorldToViewportPoint(pos)
 local margin=cam.ViewportSize.Y*len/math.max(dist,1)
 local visible=dist<Swim.MaxDistance and pt.Z>0 and pt.X>-margin and pt.X<cam.ViewportSize.X+margin and pt.Y>-margin and pt.Y<cam.ViewportSize.Y+margin
 local tag=root:FindFirstChildOfClass("BillboardGui")
 if not visible then
    if r.rig and not r.hidden then
        r.hidden=true
        r.body.Transparency=1
        Service.HideDetail(r)
        if r.track then r.track:AdjustSpeed(0) end
        AuraController.Update(r,t,len,true,mode,false)
    end
    if tag then tag.Enabled=false end
    trackedFish[m]=nil
    return
 end
 if not r.rig and not Service.Create(r,localFX) then
    if tag then tag.Enabled=false end
    return
 end
 if tag then
    if mode~="Despawn" then trackedFish[m]=true if not m.Name:match("^StreamFish_") then tag.Enabled=true end
    else tag.Enabled=false trackedFish[m]=nil end
 end
 local low=Graphics.CurrentLevel=="Low"
 local fps=dist<Swim.NearDistance and (low and 30 or math.huge) or dist<Swim.MidDistance and 20 or 8
 r.tick+=dt
 if r.tick>=1/fps or r.previous~=mode or r.hidden then
    Service.Pose(r,r.tick,mode)
    r.tick=0
    r.hidden=false
    AuraController.Update(r,t,len,true,mode,dist<(low and Aura.LowDistance or Aura.Distance))
    r.previous=mode
 end
 if r.heading and r.heading:Dot(dir)>-.92 then dir=r.heading:Lerp(dir,1-math.exp(-12*dt)).Unit end
 r.heading=dir
 Service.Place(r,pos,dir,len,mode,t,dist)
 if tag and m:GetAttribute("RiverOrigin") then
    tag.Adornee=r.body
    local baseY=m:GetAttribute("RiverOrigin").Y
    tag.StudsOffsetWorldSpace=V(0,baseY-r.body.Position.Y,0)
 end
end


local tickBudget=0
RunService.RenderStepped:Connect(function(dt)
 tickBudget+=dt
 
 local cam=workspace.CurrentCamera
 if cam then
    local t=workspace:GetServerTimeNow()
    for _,r in swimmers do update(r,cam,t,tickBudget) end
 end
 tickBudget=0
end)

-- Keep nearby price tags readable when schools cross.
local labelClock = 0
RunService.RenderStepped:Connect(function(dt)
	labelClock += dt
	if labelClock < .1 then return end
	labelClock = 0
	local cam = Workspace.CurrentCamera
	if not cam then return end
	local visible = {}
	for model in trackedFish do
		if not model.Name:match("^StreamFish_") then continue end
		local root = model.PrimaryPart
		local tag = root and root:FindFirstChildOfClass("BillboardGui")
		if not tag then continue end
		local point, onScreen = cam:WorldToViewportPoint((tag.Adornee or root).Position + tag.StudsOffsetWorldSpace + cam.CFrame:VectorToWorldSpace(tag.StudsOffset))
		local dist = ((tag.Adornee or root).Position-cam.CFrame.Position).Magnitude
		if not onScreen or dist > tag.MaxDistance then
			tag.Enabled = false
			continue
		end
		table.insert(visible,{tag=tag,x=point.X,y=point.Y,dist=dist-(tag.Enabled and 2 or 0)})
	end
	table.sort(visible,function(a,b) return a.dist < b.dist end)
	local placed = {}
	for _,item in visible do
		local size = item.tag.Size
		local y = item.y
		local clear=true
        for _,other in placed do
            local gap=item.tag.Enabled and 0 or 6
            if math.abs(other.x-item.x)<math.min(122,(size.X.Offset+other.tag.Size.X.Offset)*.36)+gap and math.abs(other.y-y)<(size.Y.Offset+other.tag.Size.Y.Offset)*.5+gap then
                clear=false break
            end
        end
        item.tag.Enabled=clear
        if clear then table.insert(placed,item) end
	end
end)

-- Match interactions to the closest swimming fish or free point in the pool.
local bases = world:WaitForChild("Bases")
local clockPool = 0
RunService.Heartbeat:Connect(function(dt)
	clockPool += dt
	if clockPool < .12 then return end
	clockPool = 0
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local tool = char:FindFirstChildOfClass("Tool")
	local carrying = tool and tool:GetAttribute("IsHeldFish") == true
	for _,base in bases:GetChildren() do
		local tanks=base:FindFirstChild("Tanks")
		if not tanks then continue end
		local mine=base:GetAttribute("OwnerUserId")==player.UserId
		local nearest, dist=nil,7.5
		local pad=tanks:FindFirstChild("Tank_1")
		pad=pad and pad:FindFirstChild("CollectPad")
		local atBank=false
		if pad and pad:FindFirstChild("CollectPrompt") then pad.CollectPrompt.Enabled=false end
		local slots=tanks:GetChildren()
		for _,slot in slots do
			local vis=slot:FindFirstChild("TankFishVisual")
			if (vis and vis:GetAttribute("FishState")~="Idle") or not slot:GetAttribute("Open") or atBank then continue end
			if carrying then
				if not mine or vis then continue end
			elseif not vis then continue end
			local d = (hrp.Position-slot.Position).Magnitude
			if d < dist then nearest,dist=slot,d end
		end
		for _,slot in slots do
			local p=slot:FindFirstChild("TankPrompt")
			local sell=slot:FindFirstChild("SellPrompt")
			if p then
				p.Enabled=nearest==slot
				if p.Enabled then p.ActionText=carrying and "Đặt lên bục" or (mine and "Cầm cá" or "Trộm cá") end
			end
			if sell then sell.Enabled=nearest==slot and mine and not carrying end
		end
	end
end)
