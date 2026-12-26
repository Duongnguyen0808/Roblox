local M=game.ReplicatedStorage.Modules
local config=require(M:WaitForChild("Fish"):WaitForChild("FishRegistry"))
local builder=require(M:WaitForChild("Fish"):WaitForChild("FishModelBuilder"))
local dataManager=require(script.Parent.DataManager)
local Carry={}

local function make(fd,key)
    local sp=config.ById[fd.SpeciesId]
    if not sp then return end
    local vis=builder.Build(sp,fd.Mutation,fd.Trait,Vector3.zero,1)
    local root=vis.PrimaryPart
    local tool=Instance.new("Tool")
    tool.Name=sp.Name
    tool.CanBeDropped=false
    tool.ToolTip="Đến bục trống và nhấn E để đặt cá"
    tool:SetAttribute("IsHeldFish",true)
    tool:SetAttribute("CatchId",key)
    for k,v in fd do tool:SetAttribute(k,v) end
    local handle=Instance.new("Part")
    handle.Name="Handle"
    handle.Transparency=1
    handle.Size=Vector3.one*.35
    handle.Parent=tool
    vis.Parent=tool
    local box,sz=vis:GetBoundingBox()
    local len=math.max(sz.X,sz.Y,sz.Z)
    local rot=sz.Z>sz.X and CFrame.Angles(0,math.pi/2,0) or CFrame.identity
    local offset=CFrame.new(math.min(len*.18,1.4),math.min(sz.Y*.24,2),-.8)*rot
    vis:PivotTo(handle.CFrame*offset*box:ToObjectSpace(vis:GetPivot()))
    for _,v in tool:GetDescendants() do
        if v:IsA("BasePart") then
            v.Anchored=false v.CanCollide=false v.CanTouch=false v.CanQuery=false v.Massless=true
        end
    end
    local joint=Instance.new("WeldConstraint",handle)
    joint.Part0=handle joint.Part1=root
    tool.Grip=CFrame.identity
    vis:SetAttribute("FishState","Held")
    return tool
end

function Carry.Give(p,fd,storeOnly)
    local data=dataManager.Get(p)
    local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if not data or not hum or hum.Health<=0 or not p:FindFirstChild("Backpack") then return false end
    local id=game.HttpService:GenerateGUID(false)
    local tool=make(fd,id)
    if not tool then return false end
    data.HeldFish[id]=fd
    tool.Parent=p.Backpack
    if not storeOnly then hum:EquipTool(tool) end
    return true
end

function Carry.Restore(p,char)
    local pack=p:WaitForChild("Backpack",8)
    local data=dataManager.Get(p)
    if not pack or p.Character~=char or not data then return end
    local existing={}
    for _,folder in {pack,char} do
        for _,t in folder:GetChildren() do
            local id=t:GetAttribute("CatchId")
            if id then existing[id]=true end
        end
    end
    for id,fd in data.HeldFish do
        if not existing[id] then
            local t=make(fd,id)
            if t then t.Parent=pack end
        end
    end
end
local bases=require(script.Parent.BaseManager)
local events=game.ReplicatedStorage.FishRemotes.GameEvent
local transit={}
local function toast(p,text)
    if p.Parent then events:FireClient(p,"Toast",text,{99,244,227}) end
end
local function alive(p)
    local char=p.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health>0 and char:FindFirstChild("HumanoidRootPart") and hum
end
local function inside(p)
    local base=bases.PlayerBase[p]
    if not base or not alive(p) then return false end
    local floor=base.Floor
    local q=floor.CFrame:PointToObjectSpace(p.Character.HumanoidRootPart.Position)
    return math.abs(q.X)<floor.Size.X/2 and math.abs(q.Z)<floor.Size.Z/2 and q.Y>0 and q.Y<17*math.max(1,base:GetAttribute("UnlockedFloors") or 1)+1
end
function Carry.Pending(p) return transit[p]~=nil end
local function detach(p,rec)
    transit[p]=nil
    p:SetAttribute("RiverCatch",nil)
    if rec.prompt then rec.prompt:Destroy() end
    rec.tool:Destroy()
end
function Carry.Cancel(p)
    local rec=transit[p]
    if not rec then return end
    detach(p,rec)
    local buyer=dataManager.Get(rec.buyer)
    if buyer then
        buyer.Cash+=rec.price
        toast(rec.buyer,"Chuyến về bị gián đoạn. Đã hoàn $"..rec.price)
    end
end
local function arrive(p,rec)
    if not dataManager.Get(p) or not p:FindFirstChild("Backpack") then return end
    local id=rec.tool:GetAttribute("CatchId")
    transit[p]=nil
    rec.prompt:Destroy()
    local data=dataManager.Get(p)
    data.HeldFish[id]=rec.fd
    rec.tool:SetAttribute("InTransit",nil)
    rec.tool.ToolTip="Đến bục trống và nhấn E để đặt cá"
    rec.tool.Parent=p.Backpack
    p:SetAttribute("RiverCatch",nil)
    if rec.buyer~=p then data.Steals+=1 end
    bases.RecordIndex(p,rec.fd)
    p:SetAttribute("PortCaught",true)
    events:FireClient(p,"CatchCard",rec.fd.SpeciesId,rec.fd.Mutation,bases.CalcFishIncome(p,rec.fd))
    toast(p,"Đã về nhà! Cá đã vào túi đồ.")
end
local function attach(p,rec,tool)
    rec.tool=tool
    transit[p]=rec
    tool:SetAttribute("InTransit",true)
    tool.ToolTip="Mang cá về nhà để cất vào túi"
    p:SetAttribute("RiverCatch",true)
    tool.Parent=p.Backpack
    alive(p):EquipTool(tool)
    local prompt=Instance.new("ProximityPrompt")
    rec.prompt=prompt
    prompt.Name="SnatchCatch"
    prompt.ActionText="Cướp cá"
    prompt.ObjectText=p.DisplayName
    prompt.KeyboardKeyCode=Enum.KeyCode.F
    prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
    prompt.HoldDuration=.55
    prompt.MaxActivationDistance=7
    prompt.RequiresLineOfSight=false
    prompt.Parent=p.Character.HumanoidRootPart
    rec.safeUntil=os.clock()+1.25
    prompt.Triggered:Connect(function(other) Carry.Snatch(other,p) end)
    toast(p,"Đang cầm cá! Chạy vào nhà mình để cất cá.")
end
function Carry.Begin(p,fd,price)
    local data=dataManager.Get(p)
    if not data or not alive(p) or not bases.PlayerBase[p] or not p:FindFirstChild("Backpack")
        or transit[p] or p:GetAttribute("StealingTank") or data.Cash<price then return false end
    local tool=make(fd,game.HttpService:GenerateGUID(false))
    if not tool then return false end
    data.Cash-=price
    attach(p,{fd=fd,price=price,buyer=p},tool)
    return true
end
function Carry.Snatch(other,p)
    local rec=transit[p]
    if not rec or p==other or transit[other] or other:GetAttribute("StealingTank") or os.clock()<rec.safeUntil then return false end
    if not alive(p) or not alive(other) or not bases.PlayerBase[other] or not dataManager.Get(other)
        or not other:FindFirstChild("Backpack") or inside(p) then return false end
    local a,b=p.Character.HumanoidRootPart.Position,other.Character.HumanoidRootPart.Position
    if (a-b).Magnitude>7 then return false end
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={p.Character,other.Character}
    params.RespectCanCollide=true
    if workspace:Raycast(a,b-a,params) then return false end
    local tool=make(rec.fd,game.HttpService:GenerateGUID(false))
    if not tool then return false end
    detach(p,rec)
    attach(other,rec,tool)
    toast(p,other.DisplayName.." đã cướp cá! Đuổi theo để giành lại.")
    return true
end
function Carry.Step()
    for p,rec in transit do
        local hum=alive(p)
        if not hum or not rec.tool.Parent or not rec.prompt.Parent then
            Carry.Cancel(p)
        elseif inside(p) then
            arrive(p,rec)
        elseif rec.tool.Parent~=p.Character then
            hum:EquipTool(rec.tool)
        end
    end
end
return Carry
