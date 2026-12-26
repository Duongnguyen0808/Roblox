local Layers=require(script.Parent:WaitForChild("MutationLayers"))
local Mut=require(game.ReplicatedStorage.Modules.Config:WaitForChild("MutationConfig"))
local modules=game:GetService("ReplicatedStorage"):WaitForChild("Modules")
local config=modules:WaitForChild("Config")
local Graphics=require(config:WaitForChild("GraphicsSettings"))
local Aura=require(config:WaitForChild("AuraConfig"))
local V,H,pi=Vector3.new,Color3.fromHex,math.pi
local AuraController={}
local function emitter(a,tex,color,rate)
 local e=Instance.new("ParticleEmitter")
 e.Texture="rbxasset://textures/particles/"..tex..".dds"
 e.Color=ColorSequence.new(color,H("E9FDFF"))
 e.Rate=rate e.Lifetime=NumberRange.new(.38,.85)
 e.Speed=NumberRange.new(.45,1.2) e.SpreadAngle=Vector2.new(24,24)
 e.Size=NumberSequence.new(.26,.045)
 e.LightEmission=.42 e.Enabled=false e.Parent=a
 return e
end
local function effects(r)
 local p=r.body
 local k=r.rank
 local hue=Aura.Overrides[r.sp.Id]
 local c=H(hue or Aura.Colors[k])
 local m=Mut.Resolve(r.model:GetAttribute("Mutation")).Items[1]
 r.layers=Layers.Create(r)
 if m and m.Name=="Normal" then m=nil end
 if m then
  c=m.Color
  local skin=p:FindFirstChildOfClass("SurfaceAppearance")
  if skin then
   skin.Color=skin.Color:Lerp(c,.31)
  else
   p.Color=p.Color:Lerp(c,.48)
   p.Reflectance=m.Name=="Diamond" and .19 or .075
   if m.Name=="Golden" then p.Material=Enum.Material.Metal end
  end
 end
 local tail=Instance.new("Attachment",p)
 local lip=Instance.new("Attachment",p)
 local fin=Instance.new("Attachment",p)
 local trail=Instance.new("Trail",p)
 trail.Attachment0=tail trail.Attachment1=fin trail.FaceCamera=true
 trail.Lifetime=m and .55 or .24 trail.MinLength=.06 trail.MaxLength=5
 trail.Color=ColorSequence.new(c,H("D3FFFF"))
 trail.Transparency=NumberSequence.new(.64,1)
 trail.WidthScale=NumberSequence.new(1,0)
 local bubble=emitter(tail,"bubble_main",H("99F2FF"),4)
 local burst=emitter(lip,"sparkles_main",c,0)
 local glow=emitter(lip,k==5 and "fire_main" or k==7 and "smoke_main" or "sparkles_main",c,k+2)
 glow.LockedToPart=true glow.Transparency=NumberSequence.new(k==7 and .73 or .28,1)
 if k==7 then glow.Color=ColorSequence.new(H("241237"),H("8540CA")) end
 if k==5 then glow.Color=ColorSequence.new(H("FF2720"),H("FFB129")) end
 r.fx={tail=tail,fin=fin,lip=lip,bubbles=bubble,trail=trail,glow=glow,burst=burst,arcs={},c=c}
 local count=math.min(Aura.Arcs[k],1)
 if m then
  local id=m.Name
  local texture=({Magma="fire_main",Tsunami="bubble_main",Shadow="smoke_main",Abyssal="smoke_main",Frozen="snow_main",Toxic="bubble_main"})[id] or "sparkles_main"
  glow.Texture="rbxasset://textures/particles/"..texture..".dds"
  glow.Color=ColorSequence.new(c,c:Lerp(H("FFFFFF"),.55))
  glow.Rate=Mut.Chance[id] and 9 or 4
  glow.Acceleration=V(0,id=="Frozen" and -3 or id=="Magma" and 5 or 1,0)
  glow.Size=NumberSequence.new(id=="Abyssal" and .85 or .36,0)
  glow.Transparency=NumberSequence.new(.21,1)
  count=0
  r.fx.id=id
 end
 for j=1,count do
    local a=Instance.new("Attachment",p)
    local b=Instance.new("Attachment",p)
    local beam=Instance.new("Beam",p)
    beam.Name="Current"..j beam.Attachment0=a beam.Attachment1=b
    beam.FaceCamera=true beam.Segments=10 beam.LightEmission=.59
    beam.Transparency=NumberSequence.new(.32,.85)
    beam.Color=ColorSequence.new(c, H("EDFBFF"))
    if r.sp.Id=="leviathan" then beam.Color=ColorSequence.new(H("24EEFF"),H("9D37FF")) end
    if k==9 and not m then beam.Color=ColorSequence.new(Color3.fromHSV((j-1)/4,.9,1),Color3.fromHSV(j/4,.8,1)) end
    table.insert(r.fx.arcs,{beam,a,b})
 end
end

function AuraController.Update(r,t,len,flip,mode,enabled)
 if enabled and not r.fx then effects(r) end
 local f=r.fx
 if not f then return end
 local k=r.rank
 local active=enabled and Graphics.CurrentLevel~="Low"
 Layers.Update(r.layers,t,len,enabled,Graphics.CurrentLevel=='Low')
 local wake=enabled and not f.id
 if f.trail.Enabled~=wake then f.trail.Enabled=wake end
 if f.bubbles.Enabled~=wake then f.bubbles.Enabled=wake end
 f.glow.Enabled=active and not f.id and (k>=3 or r.sp.AuraEnabled==true)
 if not enabled then
    if f.active then for _,a in f.arcs do a[1].Enabled=false end end
    f.active=false return
 end
 f.active=true
 local side=flip and -1 or 1
 f.tail.Position=V(side*len*.38,.05*len,0)
 f.fin.Position=V(side*len*.38,-.05*len,0)
 if r.previous~=mode then
    r.body:SetAttribute("State",mode)
    if mode=="Purchased" or mode=="Stolen" or (mode=="Idle" and (r.previous or (r.model:GetAttribute("TripEnd") and workspace:GetServerTimeNow()-r.model:GetAttribute("TripEnd")<.6))) then
        f.lip.Position=Vector3.zero
        f.burst:Emit(9) f.bubbles:Emit(8)
    end
 end
 local a=t*(f.id=="Tsunami" and 3 or 1.6)+r.phase
 if f.id=="Rainbow" or f.id=="Aurora" then
  local h=f.id=="Rainbow" and t*.14%1 or .51+.12*math.sin(t)
  f.trail.Color=ColorSequence.new(Color3.fromHSV(h,.8,1),Color3.fromHSV((h+.23)%1,.7,1))
  f.glow.Color=f.trail.Color
 end
 f.lip.Position=V(math.cos(a)*.4*len,math.sin(a)*len*.29,math.sin(a*1.3)*len*.27)
 if k==5 then f.lip.Position=V(math.sin(a*2)*.38*len,-len*.22,0) end
 if (k==7 or k==5) and math.abs((f.lastLen or 0)-len)>.2 then
    f.lastLen=len f.glow.Size=NumberSequence.new(math.min(len*.19,2.3),0)
 end
 for j,b in f.arcs do
    local beam,start,finish=unpack(b)
    beam.Enabled=active or j==1
    if not beam.Enabled then continue end
    local isBolt=not f.id and (k==6 or k==7 or r.sp.Id=="leviathan" or r.sp.Id=="great_white_shark") and j>1
    local theta=a*(r.sp.Id=="orca" and 1.5 or .8)+2*pi*j/#f.arcs
    local extent=f.id and 1.75 or k==3 and 2.5 or k==9 and 2.15 or 1.25
    if isBolt then
        theta+=math.floor(t*12)*.61 extent=.46
        beam.Segments=3
    end
    local function point(z)
        return V(math.cos(z)*len*.51,math.sin(z)*len*(r.sp.Id=="blue_whale" and .25 or .385),math.cos(z)*len*.31*math.sin(theta*.72+j))
    end
    start.Position=point(theta)
    finish.Position=point(theta+extent)
    if r.sp.Id=="leviathan" and j==1 then
        local u=t*.72%1
        start.Position=V((u-.5)*len*.85*side,math.sin(u*2*pi)*len*.26,.09)
        finish.Position=start.Position+V(.1*len*side,.04*len,.015)
    end
    start.Axis=V(-math.sin(theta),math.cos(theta),0)
    finish.Axis=V(-math.sin(theta+extent),math.cos(theta+extent),0)
    beam.CurveSize0=len*(isBolt and .19 or extent*.14)
    beam.CurveSize1=isBolt and -len*.13 or beam.CurveSize0
    beam.Width0=math.min(.2,.018*len) beam.Width1=beam.Width0*.22
 end
end

return AuraController
