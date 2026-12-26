local C=require(game.ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Config"):WaitForChild("MutationConfig"))
local Run=game:GetService("RunService")
local V,H,U=Vector3.new,Color3.fromHex,UDim2.fromOffset
local gui=Instance.new("ScreenGui")
gui.Name="TideHUD" gui.ResetOnSpawn=false gui.DisplayOrder=3
gui.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
local panel=Instance.new("Frame",gui)
panel.AnchorPoint=Vector2.new(.5,0) panel.Position=UDim2.new(.5,0,0,4)
panel.Size=U(224,48) panel.BackgroundColor3=H("081930") panel.BackgroundTransparency=.09
panel.Visible=false
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,13)
local edge=Instance.new("UIStroke",panel)
edge.Transparency=.32 edge.Thickness=1.4
local scale=Instance.new("UIScale",panel)
local function label(x,y,w,h,size)
 local l=Instance.new("TextLabel",panel)
 l.BackgroundTransparency=1 l.Position=U(x,y) l.Size=U(w,h)
 l.TextColor3=H("F2FBFF") l.Font=Enum.Font.GothamBold l.TextSize=size
 l.TextXAlignment=Enum.TextXAlignment.Left
 return l
end
local caption=label(13,4,146,15,10)
local title=label(13,17,142,25,17)
local clock=label(150,7,70,32,20)
local bar=Instance.new("Frame",panel)
bar.Position=U(14,45) bar.BorderSizePixel=0
local scene,grade,cloud,animate
local function clear()
 if animate then animate:Disconnect() animate=nil end
 if scene then scene:Destroy() grade:Destroy() scene=nil cloud=nil end
end
local themes={
 Frozen={"ACDDFF","snow_main",-9,0,"F8FDFF"},
 Tsunami={"55BBFA","bubble_main",-24,0,"86F8FF"},
 Magma={"FF8948","fire_main",6,-.04,"FFCE52"},
 Aurora={"58FFC9","sparkles_main",4,-.06,"996BFF"},
 Shadow={"A67CFF","smoke_main",4,-.12,"F56496"},
 Rainbow={"FFC7ED","sparkles_main",-5,.025,"5CFFFF"},
 Cosmic={"AE87FF","sparkles_main",-8,-.09,"FF85E7"},
 Abyssal={"4767CD","bubble_main",5,-.13,"39FAEF"}
}
local function show(id)
 local a=themes[id]
 local col=H(a[1])
 scene=Instance.new("Folder",workspace) scene.Name="TideScenery"
 grade=Instance.new("ColorCorrectionEffect",game.Lighting)
 grade.Name="TideGrade" grade.TintColor=H("FFFFFF"):Lerp(col,.24) grade.Brightness=a[4] grade.Contrast=.045
 local function part(size,cf,color,alpha)
  local p=Instance.new("Part")
  p.Anchored=true p.CanTouch=false p.CanQuery=false p.CanCollide=false p.CastShadow=false
  p.Size=size p.CFrame=cf p.Color=color p.Material=Enum.Material.Neon p.Transparency=alpha p.Parent=scene
  return p
 end
 cloud=part(V(76,1,76),CFrame.new(),col,1)
 local e=Instance.new("ParticleEmitter")
 e.Texture="rbxasset://textures/particles/"..a[2]..".dds"
 e.Color=ColorSequence.new(col,H(a[5])) e.LightEmission=.54
 e.EmissionDirection=a[3]<0 and Enum.NormalId.Bottom or Enum.NormalId.Top
 e.Speed=NumberRange.new(math.abs(a[3])) e.SpreadAngle=Vector2.new(12,12)
 e.Lifetime=NumberRange.new(3,5) e.Rate=id=="Frozen" and 145 or 68
 e.Size=NumberSequence.new(id=="Shadow" and 2 or .42,.12)
 e.Transparency=NumberSequence.new(.18,1) e.Parent=cloud
 if id=="Frozen" then
  for _,p in workspace.StealAFishWorld:GetDescendants() do
   if p:IsA("Part") and (p.Name:match("^RiverJetty_") or p.Name=="Floor" or p.Name:match("^BridgePier_")) then
    local snow=part(V(p.Size.X*.97,.06,p.Size.Z*.95),p.CFrame*CFrame.new(0,p.Size.Y/2+.026,0),H("E8F7FF"),.39)
    snow.Material=Enum.Material.Snow
   end
  end
 end
 local ribbons={}
 for i=1,6 do
  local surf=id=="Tsunami"
  local p=part(V(surf and 33 or 230,surf and .45 or 2.6,surf and 1.8 or 3),CFrame.new(),col:Lerp(H(a[5]),i/6),surf and .45 or .78)
  if id=="Rainbow" then p.Color=Color3.fromHSV(i/6,.75,1) end
  p.Shape=Enum.PartType.Cylinder
  ribbons[i]=p
 end
 animate=Run.RenderStepped:Connect(function()
  local t=workspace:GetServerTimeNow()
  local pos=workspace.CurrentCamera.CFrame.Position
  cloud.Position=V(pos.X,a[3]<0 and 26 or 1,pos.Z)
  for i,p in ribbons do
   if id=="Tsunami" then
    p.CFrame=CFrame.new(0,1.74+.24*math.sin(t*3+i),((t*15+i*48)%288)-144)
   else
    p.CFrame=CFrame.new(0,48+i*2+4*math.sin(t*.48+i*.42),-62+i*6)*CFrame.Angles(0,.32,.12*math.sin(t*.3+i*.3))
   end
  end
 end)
end
local shown
while task.wait(.2) do
 local id=workspace:GetAttribute("TideName")
 local live=workspace:GetAttribute("TideLive")
 local deadline=workspace:GetAttribute("TideEnd")
 if not deadline or not themes[id] then continue end
 local key=live and id or ""
 if shown~=key then clear() shown=key if live then show(id) end end
 local left=math.max(0,math.ceil(deadline-workspace:GetServerTimeNow()))
 local accent=live and H(themes[id][1]):Lerp(H("FFFFFF"),.25) or H("71E6F4")
 panel.Visible=true
 local w=gui.AbsoluteSize.X
 scale.Scale=math.clamp(w/1080,.67,1)
 panel.AnchorPoint=Vector2.new(1,0)
 panel.Position=UDim2.new(1,-12,0,w<760 and 45 or 62)
 edge.Color=accent caption.TextColor3=accent bar.BackgroundColor3=accent
 caption.Text=live and ("ĐANG DIỄN RA  •  "..(C.Chance[id]/100).."%") or "SỰ KIỆN TIẾP THEO"
 title.Text=C.ByName[id].Title
 clock.Text=string.format("%02d:%02d",math.floor(left/60),left%60)
 bar.Size=U(196*math.min(1,left/(live and C.Duration or C.Period-C.Duration)),2)
end