local C=require(game.ReplicatedStorage.Modules.Config.MutationConfig)
local V,H=Vector3.new,Color3.fromHex
local L={}
-- Palette, sprite, orbital speed, acceleration, tilt and ring shape.
local styles={
 Golden={"FFA20E","FFF39A","sparkles_main",1.9,2,.18,1},
 Diamond={"43BCFF","DAFFFF","sparkles_main",-1.5,1,.8,6},
 Toxic={"63FE32","DBFF2A","bubble_main",1.25,6,.25,2},
 Frozen={"52CEFF","FFFFFF","sparkles_main",-.95,-6,.58,8},
 Magma={"FF3510","FFD327","fire_main",2.4,9,.34,3},
 Shadow={"872EEA","FF569C","smoke_main",-1.45,-1,1.1,1},
 Rainbow={"FF477F","74F9FF","sparkles_main",1.6,3,.42,2},
 Cosmic={"782DFF","FF98FF","sparkles_main",1.3,0,.95,1},
 Abyssal={"4128BC","24FADB","smoke_main",-2.2,-3,.62,4},
 Tsunami={"087AFF","78FFFF","bubble_main",2.1,4,.16,4},
 Aurora={"29FFBF","BF6BFF","sparkles_main",1.15,5,.54,3}
}
function L.Create(r)
 local layers={}
 for i,m in C.Resolve(r.model:GetAttribute("Mutation")).Items do
  local s=styles[m.Name]
  local color=ColorSequence.new(H(s[1]),H(s[2]))
  local at={}
  for j=1,3 do at[j]=Instance.new("Attachment",r.body) end
  local path=Instance.new("Trail")
  path.Name=m.Name.."Ribbon"
  path.Attachment0=at[1] path.Attachment1=at[2]
  path.FaceCamera=true path.Lifetime=.68 path.LightEmission=.72 path.MinLength=.035
  path.Color=color path.Transparency=NumberSequence.new(.13,1)
  path.WidthScale=NumberSequence.new(1,0) path.Parent=r.body
  local beam=Instance.new("Beam")
  beam.Name=m.Name.."Crest" beam.Attachment0=at[3] beam.Attachment1=at[1]
  beam.FaceCamera=true beam.Segments=16 beam.LightEmission=.7
  beam.Color=color beam.Transparency=NumberSequence.new(.8,.12)
  beam.Parent=r.body
  local e=Instance.new("ParticleEmitter")
  e.Name=m.Name.."Aura" e.Texture="rbxasset://textures/particles/"..s[3]..".dds"
  e.Color=color e.LightEmission=s[3]=="smoke_main" and .26 or .76
  e.Rate=15 e.Speed=NumberRange.new(.6,2.4) e.Lifetime=NumberRange.new(.48,1.12)
  e.Rotation=NumberRange.new(-180,180) e.RotSpeed=NumberRange.new(-80,80)
  e.Acceleration=V(0,s[5],0) e.SpreadAngle=Vector2.new(65,65)
  e.Transparency=NumberSequence.new(.08,1) e.Parent=at[1]
  local flare=Instance.new("ParticleEmitter")
  flare.Name="Star" flare.Texture="rbxasset://textures/particles/sparkles_main.dds"
  flare.Color=color flare.LockedToPart=true flare.LightEmission=.88
  flare.Rate=9 flare.Lifetime=NumberRange.new(.3,.48) flare.Speed=NumberRange.new(0)
  flare.Transparency=NumberSequence.new(.21,1) flare.Parent=at[1]
  local premium=C.Chance[m.Name]~=nil
  local power=premium and math.clamp(.84+m.Multiplier*.04,1,1.45) or .56
  local knots,ring={},{}
  for j=1,4 do knots[j]=Instance.new("Attachment",r.body) end
  for j=1,4 do
   local arc=beam:Clone()
   arc.Name=m.Name.."Halo"..j
   arc.Attachment0=knots[j] arc.Attachment1=knots[j%4+1]
   arc.Segments=9 arc.LightEmission=.87
   arc.Transparency=NumberSequence.new(.12,.6)
   arc.Parent=r.body ring[j]=arc
  end
  local jets={}
  if premium then
   for j=1,2 do
    local top=Instance.new("Attachment",r.body)
    local jet=beam:Clone()
    jet.Name=m.Name.."Spire"..j
    jet.Attachment0=knots[j*2] jet.Attachment1=top
    jet.Transparency=NumberSequence.new(.2,1)
    jet.Parent=r.body jets[j]=jet
   end
  end
  path.Lifetime=premium and .52 or .28
  e.Rate=premium and 18 or 6
  e.Acceleration=V(0,math.abs(s[5])*.6+2,0)
  e.LockedToPart=false e.VelocityInheritance=0
  flare.Rate=premium and 11 or 5
  table.insert(layers,{id=m.Name,s=s,a=at,path=path,beam=beam,e=e,flare=flare,
   premium=premium,power=power,knots=knots,ring=ring,jets=jets})
 end
 return layers
end
function L.Update(layers,t,len,on,low)
 for i,v in layers do
  local a,s=v.a,v.s
  local rich=v.premium
  for _,arc in v.ring do arc.Enabled=on end
  for _,jet in v.jets do jet.Enabled=on and not low end
  v.path.Enabled=on and not low v.beam.Enabled=on v.e.Enabled=on v.flare.Enabled=on and not low
  if not on then v.path:Clear() v.e:Clear() v.flare:Clear() continue end
  local u=t*s[4]+i*2.094
  local pulse=.5+.5*math.sin(t*3+i)
  local base=math.clamp(len,2.4,31)
  local radius=base*(rich and .56 or .35)*(1+.12*(i-1))*(1+.055*pulse)
  local floor=-len*.305+.04*base*(i-1)
  local height=base*(rich and .62 or .17)*v.power
  local function radial(x) return V(math.cos(x),0,math.sin(x)) end
  local function tangent(x) return V(-math.sin(x),0,math.cos(x)) end
  local center=V(0,floor,0)
  for j,knot in v.knots do
   local angle=u*.55+j*math.pi*.5
   knot.Position=center+radial(angle)*radius
   knot.Axis=tangent(angle)
   local arc=v.ring[j]
   arc.CurveSize0=.552285*radius arc.CurveSize1=arc.CurveSize0
   arc.Width0=math.min(.78,base*.055*v.power) arc.Width1=arc.Width0*.25
  end
  for j,jet in v.jets do
   local angle=u*.55+j*math.pi
   local endAngle=angle+2.45
   local top=jet.Attachment1
   top.Position=center+radial(endAngle)*radius*(.67+.18*pulse)+V(0,height*(.78+.22*pulse),0)
   top.Axis=(tangent(endAngle)+V(0,.72,0)).Unit
   jet.CurveSize0=radius*1.12 jet.CurveSize1=radius*.83
   jet.Width0=math.min(1.55,base*.115*v.power) jet.Width1=.015
  end
  local tip=center+radial(u)*radius*.87+V(0,height*(.15+.3*pulse),0)
  a[1].Position=tip a[1].Axis=(tangent(u)+V(0,.55,0)).Unit
  a[2].Position=tip-V(0,base*.117*v.power,0)
  a[3].Position=center+radial(u-2.6)*radius*.62 a[3].Axis=tangent(u-2.6)
  v.beam.CurveSize0=radius*.9 v.beam.CurveSize1=radius*1.1
  v.beam.Width0=.025 v.beam.Width1=math.min(1.45,base*.095*v.power)
  if not v.last or math.abs(v.last-base)>.1 then
   v.last=base
   v.e.Speed=NumberRange.new(height*.46,height*.98)
   v.e.Size=NumberSequence.new(math.min(2.8,base*.19*v.power),.04)
   v.flare.Size=NumberSequence.new(math.min(4,base*.4*v.power),.05)
  end
  if v.id=="Rainbow" then
   local hue=t*.26%1
   local color=ColorSequence.new(Color3.fromHSV(hue,.9,1),Color3.fromHSV((hue+.4)%1,.88,1))
   v.beam.Color=color v.e.Color=color v.path.Color=color
   for _,arc in v.ring do arc.Color=color end
   for _,jet in v.jets do jet.Color=color end
  end
 end
end
return L