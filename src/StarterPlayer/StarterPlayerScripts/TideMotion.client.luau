local players=game:GetService("Players")
local run=game:GetService("RunService")
local R=CFrame.Angles
local frames={
    {0,R(-math.rad(16),0,-math.rad(8)),0},
    {.12,R(.38,0,-.34),21},
    {.305,CFrame.new(0,0,-.4)*R(-1.38,0,.03),-12},
    {.4,R(-1.17,0,.13),-7},
    {.72,R(-math.rad(16),0,-math.rad(8)),0}
}
local seen=setmetatable({}, {__mode="k"})
local function bindTool(tool)
    if not tool:IsA("Tool") or tool:GetAttribute("GearId")~="Trident" or seen[tool] then return end
    seen[tool]=true
    local last=-math.huge
    local function swing()
        local now=time()
        if now-last<1.36 then return end
        local char=tool.Parent
        local handle=tool:FindFirstChild("Handle")
        local grip=handle and handle:FindFirstChild("SpearGrip")
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        if not hum or not grip then return end
        last=now
        local upper=char:FindFirstChild("RightUpperArm")
        local torso=char:FindFirstChild("Torso")
        local shoulder=upper and upper:FindFirstChild("RightShoulder") or torso and torso:FindFirstChild("Right Shoulder")
        local rest
        local reset=run.PreAnimation:Connect(function()
            if rest and shoulder.Parent then shoulder.Transform=rest end
            rest=nil
        end)
        local connection
        connection=run.PreSimulation:Connect(function()
            local t=time()-now
            if tool.Parent~=char or not grip.Parent or t>=.72 then
                connection:Disconnect()
                if grip.Parent then grip.C0=frames[1][2] end
                reset:Disconnect()
                if rest and shoulder.Parent then shoulder.Transform=rest end
                return
            end
            for i=2,#frames do
                local a,b=frames[i-1],frames[i]
                if t>b[1] then continue end
                local k=(t-a[1])/(b[1]-a[1])
                k=k*k*(3-2*k)
                grip.C0=a[2]:Lerp(b[2],k)
                if shoulder and shoulder.Parent then
                    rest=shoulder.Transform
                    local angle=math.rad(a[3]+(b[3]-a[3])*k)
                    shoulder.Transform=rest*(upper and R(angle,0,0) or R(0,0,angle))
                end
                break
            end
        end)
    end
    tool.Activated:Connect(swing)
    tool:GetAttributeChangedSignal("SwingTime"):Connect(swing)
end
local function character(char)
    char.ChildAdded:Connect(bindTool)
    for _,child in char:GetChildren() do bindTool(child) end
end
local function player(p)
    p.CharacterAdded:Connect(character)
    if p.Character then character(p.Character) end
end
players.PlayerAdded:Connect(player)
for _,p in players:GetPlayers() do player(p) end
