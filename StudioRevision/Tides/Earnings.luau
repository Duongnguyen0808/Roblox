return function(player,gameEvent)
local TweenService=game:GetService("TweenService")
local H=Color3.fromHex
gameEvent.OnClientEvent:Connect(function(kind,amount,origin)
 if kind~="CollectCash" or typeof(origin)~="Vector3" then return end
 local pg=player.PlayerGui
 local hud=pg:FindFirstChild("StealAFishHUD")
 local wallet=hud and hud:FindFirstChild("Wallet")
 if not wallet then return end
 local canvas=Instance.new("ScreenGui",pg)
 canvas.DisplayOrder=10 canvas.Name="FlyCoins"
 local v=workspace.CurrentCamera:WorldToScreenPoint(origin)
 local aim=wallet.AbsolutePosition+Vector2.new(23,22)
 for i=1,6 do
    local icon=Instance.new("TextLabel",canvas)
    icon.AnchorPoint=Vector2.one*.5 icon.Position=UDim2.fromOffset(v.X,v.Y)
    icon.Size=UDim2.fromOffset(26,26) icon.Text="$" icon.Font=Enum.Font.FredokaOne icon.TextSize=19
    icon.TextColor3=H("B46208") icon.BackgroundColor3=H("FFEA55")
    Instance.new("UICorner",icon).CornerRadius=UDim.new(1,0)
    local stroke=Instance.new("UIStroke",icon) stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    stroke.Thickness=2 stroke.Color=H("F59F19")
    local jump=TweenService:Create(icon,TweenInfo.new(.14+i*.024,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
      Position=UDim2.fromOffset(v.X+math.random(-70,70),v.Y-math.random(60,120))})
    jump.Completed:Once(function()
        TweenService:Create(icon,TweenInfo.new(.42,Enum.EasingStyle.Quad,Enum.EasingDirection.In),
        {Position=UDim2.fromOffset(aim.X,aim.Y),Size=UDim2.fromOffset(14,14)}):Play()
    end)
    jump:Play()
 end
 game:GetService("Debris"):AddItem(canvas,.77)
end)
local layer=Instance.new("ScreenGui")
layer.Name="FishEarnings"
layer.IgnoreGuiInset=true
layer.ResetOnSpawn=false
layer.DisplayOrder=-5
layer.Parent=player.PlayerGui
local active={}
local elapsed=1
local bases=workspace:WaitForChild("StealAFishWorld"):WaitForChild("Bases")
game:GetService("RunService").RenderStepped:Connect(function(dt)
    elapsed+=dt
    if elapsed>.25 then
        elapsed=0
        for _,base in bases:GetChildren() do
            if base:GetAttribute("OwnerUserId")~=player.UserId then continue end
            local tanks=base:FindFirstChild("Tanks")
            if not tanks then continue end
            for _,slot in tanks:GetChildren() do
                local tag=slot:FindFirstChild("TankBillboard")
                if not tag or not tag:FindFirstChild("Amount") or not tag:FindFirstChild("Label") then continue end
                if not active[tag] and slot:FindFirstChild("TankFishVisual") then
                    local f=Instance.new("Frame")
                    f.AnchorPoint=Vector2.new(.5,1)
                    f.BackgroundTransparency=1
                    tag.Label:Clone().Parent=f
                    tag.Amount:Clone().Parent=f
                    local badges=Instance.new("TextLabel",f)
                    badges.Name="Badges" badges.BackgroundTransparency=1
                    badges.Size=UDim2.new(1,0,0,23) badges.Position=UDim2.fromOffset(0,-23)
                    badges.TextColor3=Color3.new(1,1,1) badges.TextSize=19 badges.Text=""
                    badges.Font=Enum.Font.GothamBold
                    Instance.new("UIStroke",badges).Thickness=1.2
                    f.Parent=layer
                    active[tag]=f
                end
            end
        end
    end
    local cam=workspace.CurrentCamera
    if not cam then return end
    for tag,f in active do
        local slot=tag.Parent
        if not slot or not slot:IsDescendantOf(workspace) or not slot:FindFirstChild("TankFishVisual") or not tag:FindFirstChild("Amount") then
            f:Destroy() active[tag]=nil continue
        end
        local pos=slot.Position+tag.StudsOffsetWorldSpace-Vector3.yAxis*.95
        local pt,visible=cam:WorldToViewportPoint(pos)
        local dist=(cam.CFrame.Position-pos).Magnitude
        f.Visible=slot.TankFishVisual:GetAttribute("FishState")=="Idle" and visible and dist<43 and math.abs(cam.CFrame.Position.Y-pos.Y)<12
        if f.Visible then
            local width=math.clamp(cam.ViewportSize.Y*5.5/math.max(dist,1),90,172)
            f.Size=UDim2.fromOffset(width,width*.34)
            f.Position=UDim2.fromOffset(pt.X,pt.Y)
            f.Badges.Text=tag.Label:GetAttribute("Badges") or ""
            if f.Label.Text~=tag.Label.Text then f.Label.Text=tag.Label.Text end
            if f.Amount.Text~=tag.Amount.Text then f.Amount.Text=tag.Amount.Text end
        end
    end
end)
end
