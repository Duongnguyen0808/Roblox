local early=game:GetService("ReplicatedFirst")
local tween=game:GetService("TweenService")
local gui=Instance.new("ScreenGui")
gui.Name="OceanArrival"
gui.IgnoreGuiInset=true
gui.DisplayOrder=10000
gui.ResetOnSpawn=false
local C,U=Color3.fromHex,UDim2.fromScale
local function box(parent,x,y,w,h,col,round)
    local p=Instance.new("Frame")
    p.BorderSizePixel=0 p.BackgroundColor3=C(col)
    p.AnchorPoint=Vector2.one*.5 p.Position=U(x,y) p.Size=U(w,h)
    if round then Instance.new("UICorner",p).CornerRadius=UDim.new(.5,0) end
    p.Parent=parent
    return p
end
local sea=box(gui,.5,.5,1,1,"FFFFFF")
local g=Instance.new("UIGradient",sea)
g.Rotation=90
g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,C("08CDEB")),ColorSequenceKeypoint.new(.53,C("0564BA")),ColorSequenceKeypoint.new(1,C("041843"))})
local function move(p,t,target)
    local a=tween:Create(p,TweenInfo.new(t,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),target)
    a:Play()
    return a
end
for i=1,36 do
    local b=box(sea,(i*.618)%1,(i*.371)%1,.01,.01,"98FAFF",true)
    b.Size=UDim2.fromOffset(6+i%6*5,6+i%6*5)
    b.BackgroundTransparency=.82
    local ring=Instance.new("UIStroke",b)
    ring.Color=C("CCFFFF") ring.Transparency=.68
    move(b,2.2,{Position=b.Position-U(0,.18+i%5*.06)})
end
local function text(y,w,h,str,col)
    local t=Instance.new("TextLabel")
    t.AnchorPoint=Vector2.one*.5 t.Position=U(.5,y) t.Size=U(w,h)
    t.BackgroundTransparency=1 t.Text=str t.TextScaled=true
    t.Font=Enum.Font.FredokaOne t.TextColor3=C(col)
    t.Parent=sea
    return t
end
local logo=text(.44,.8,.15,"STEAL A FISH","FFFFFF")
local edge=Instance.new("UIStroke",logo)
edge.Color=C("083879") edge.Thickness=3
local scale=Instance.new("UIScale",logo)
scale.Scale=.55
tween:Create(scale,TweenInfo.new(.48,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
text(.59,.7,.044,"Đang vào đại dương…","B6FCFF")
local track=box(sea,.5,.69,.42,.024,"04295C",true)
local fill=box(track,0,.5,.02,.76,"FFDA55",true)
fill.AnchorPoint=Vector2.new(0,.5)
gui.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
early:RemoveDefaultLoadingScreen()
game.Debris:AddItem(gui,9)
move(fill,1.35,{Size=U(.86,.76)})
task.wait(1.3)
local deadline=os.clock()+5
repeat task.wait() until (game:IsLoaded() and workspace:FindFirstChild("StealAFishWorld")) or os.clock()>deadline
move(fill,.22,{Size=U(1,.76)})
task.wait(.23)
move(sea,.34,{Position=U(.5,-.57)}).Completed:Wait()
gui:Destroy()
