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
  table.insert(layers,{id=m.Name,s=s,a=at,path=path,beam=beam,e=e,flare=flare})
 end
 return layers
end
function L.Update(layers,t,len,on,low)
 for i,v in layers do
  local a,s=v.a,v.s
  v.path.Enabled=on v.beam.Enabled=on v.e.Enabled=on v.flare.Enabled=on and not low
  if not on then v.path:Clear() v.e:Clear() v.flare:Clear() continue end
  local radius=math.clamp(len*.63,1.75,14)*(1+.12*(i-1))
  local theta=t*s[4]+i*2.1
  local function point(u)
   local y=math.sin(u)*(.32+.07*i)+.08*math.sin(u*s[7]+t*2)
   local z=.66*math.cos(u)
   local tilt=s[6]+(i-1)*.76
   return V(.94*math.sin(u),y*math.cos(tilt)+z*math.sin(tilt),z*math.cos(tilt)-y*math.sin(tilt))*radius
  end
  local lead=point(theta)
  local behind=theta-math.sign(s[4])*1.65
  a[1].Position=lead a[2].Position=lead*.8
  a[3].Position=point(behind)
  a[3].Axis=(point(behind+.02)-a[3].Position).Unit*math.sign(s[4])
  a[1].Axis=(point(theta+.02)-lead).Unit*math.sign(s[4])
  v.beam.CurveSize0=radius*.54 v.beam.CurveSize1=radius*.54
  v.beam.Width0=.03 v.beam.Width1=math.min(1.45,radius*(v.id=="Tsunami" and .32 or .135))
  if not v.last or math.abs(v.last-radius)>.12 then
   v.last=radius
   v.e.Size=NumberSequence.new(math.min(2.8,radius*(s[3]=="fire_main" and .59 or .32)),.05)
   v.flare.Size=NumberSequence.new(math.min(3.5,radius*.57),.1)
  end
  if v.id=="Rainbow" then
   local hue=t*.26%1
   local color=ColorSequence.new(Color3.fromHSV(hue,.9,1),Color3.fromHSV((hue+.4)%1,.88,1))
   v.beam.Color=color v.e.Color=color v.path.Color=color
  end
 end
end
return L