local marks=require(script.Parent:WaitForChild("ReefLandmarks"))
local V,H=Vector3.new,Color3.fromHex
local M={}
local tones={
 blue_shark="698CA0",mako_shark="43687A",blue_tang="386495",great_white_shark="84989B",
 bull_shark="8C9997",tiger_shark="707C6D",blue_whale="799099",oceanic_whitetip_shark="8D8B79",
 lemon_shark="B0A074",megalodon="647583",whale_shark="55757D",zebra_shark="B8A17F",
 hammerhead_shark="7C928F",blacktip_reef_shark="8B9189",whitetip_reef_shark="9A9588"
}
local tips={
 blacktip_reef_shark="15232C",whitetip_reef_shark="F5F1D7",oceanic_whitetip_shark="EEE8D8",
 yellowfin_tuna="FFDA49",bluefin_tuna="577D96",reef_mahi_mahi="F9D74F",red_snapper="D55747",
 thresher_shark="546B78",mako_shark="355776",lionfish="FFF2CE",sailfish="456ABA",
 blue_marlin="487FA6",lemon_shark="BCAA70",great_white_shark="425864"
}
local patterns={
 whale_shark="F0ECD4",zebra_shark="433328",reef_gray_whale="B1B7AC",humpback_whale="DFE2D2",
 grouper="66513B",pufferfish="76542D",reef_mandarin_dragonet="18D3BD",stonefish="443733",
 reef_mackerel="274E5A",tiger_shark="242D37",blue_shark="A3CDDC",barreleye="8BFFCF",
 anglerfish="ADFFF3",dragonfish="F5B682",reef_oarfish="8096AB",giant_oarfish_titan="A2BAD1"
}
local function build(r)
 local b=r.body
 local id=r.rig.Name
 local row=marks[id]
 if not row then return end
 local e,teeth,lines=unpack(row,1,3)
 local scale=r.rig:GetScale()
 local folder=Instance.new("Folder")
 folder.Name="SurfaceDetail" folder.Parent=r.rig
 local function point(x,y,z) return V(x,y,z)*(.0001*scale) end
 local function orb(name,center,size,color)
  local p=Instance.new("Part")
  p.Name=name p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
  p.CastShadow=false p.Material=Enum.Material.SmoothPlastic p.Color=color
  p.Size=Vector3.one*.05 p.CFrame=b.CFrame*CFrame.new(center)
  local mesh=Instance.new("SpecialMesh",p)
  mesh.MeshType=Enum.MeshType.Sphere mesh.Scale=size/.05
  p.Parent=folder
 end
 local iris=r.sp.Accent:Lerp(H("976F36"),.56)
 if r.profile=="shark" then iris=H("647D81") elseif r.profile=="whale" then iris=H("503B30") end
 if e then
  local x,y,z,w,h,d=unpack(e)
  local mid=z+d*.36
  for _,side in {-1,1} do
   orb("Limbus",point(x,y,side*mid),point(w*1.08,h*1.08,d*.59),H("091821"))
   orb("Iris",point(x,y,side*(mid+d*.13)),point(w*.91,h*.91,d*.55),iris)
   orb("Pupil",point(x+w*.03,y,side*(mid+d*.23)),point(w*.66,h*.73,d*.48),H("030D15"))
   orb("Catchlight",point(x+w*.16,y+h*.17,side*(mid+d*.44)),point(w*.18,h*.18,d*.21),H("EDFFFF"))
  end
 end
 local nodes={}
 local function anchor(p,bone)
  local part=b:FindFirstChild(bone,true) or b
  local node=Instance.new("Attachment")
  node.Name="SurfaceAnchor"
  local cf=part==b and b.CFrame or part.WorldCFrame
  node.Position=cf:PointToObjectSpace(b.CFrame:PointToWorldSpace(p))
  node.Parent=part
  table.insert(nodes,node)
  return node
 end
 local function line(kind,a,z,width,finish,color,fade)
  local beam=Instance.new("Beam")
  beam.Name=kind beam.FaceCamera=true beam.Segments=1
  beam.Attachment0=a beam.Attachment1=z
  beam.Width0=width*scale beam.Width1=finish*scale
  beam.Color=ColorSequence.new(color) beam.LightInfluence=1
  beam.Transparency=NumberSequence.new(fade)
  beam.Parent=folder
 end
 local pearl=r.sp.Color:Lerp(H("E4F2E9"),.76)
 for record in lines:gmatch("[^;]+") do
  local f=string.split(record,",")
  local function at(i)
   local p=point(tonumber(f[i]),tonumber(f[i+1]),tonumber(f[i+2]))
   return anchor(p*1.007,f[i+3])
  end
  local a,z=at(2),at(6)
  local pa,pz=a.WorldPosition,z.WorldPosition
  if (pa-pz).Magnitude>scale*.5 then continue end
  local function along(u,dy)
   local p=b.CFrame:PointToObjectSpace(pa:Lerp(pz,u))
   return anchor(p+V(0,dy*scale,math.sign(p.Z)*.003*scale),u<.5 and f[5] or f[9])
  end
  if f[1]=="F" and tips[id] then
   line("FinTip",along(.72,0),z,.016,.006,H(tips[id]),.2)
  elseif f[1]=="L" and patterns[id] then
   local stripe=id=="tiger_shark" or id=="reef_mackerel"
   local count=stripe and 1 or id=="whale_shark" and 3 or 2
   for j=1,count do
    local u=j/(count+1)
    local h=stripe and .052 or .006
    local offset=stripe and 0 or (.007*math.cos(j*3+tonumber(f[2])*.01))
    line("Marking",along(u,offset),along(u+.035,offset+h),stripe and .018 or .009,stripe and .002 or .008,H(patterns[id]),.31)
   end
  end
  if f[1]=="L" then line("LateralLine",a,z,.005,.004,pearl,.54)
  elseif f[1]=="G" then line("GillFold",a,z,.008,.002,H("28313A"),.34)
  elseif f[1]=="R" then line("Ridge",a,z,.013,.003,pearl,.4)
  else line("Ray",a,z,.008,.001,pearl,.48) end
 end
 if teeth then
  local x,y,z,_,low,_,edge,h,lh=unpack(teeth)
  for _,s in {-1,1} do
   for j=0,7 do
    local px=x+j*120
    local pz=s*(z+(edge-z)*j/7+22)
    local tip=h*(.51+.08*math.sin(j*4))
    line("Enamel",anchor(point(px,y+h*.34,pz),"Head"),anchor(point(px+13,y-tip,pz),"Head"),.007,.0007,H("F9EED6"),.13)
    if j%2==0 then
     line("LowerTooth",anchor(point(px,low-lh*.32,pz),"Head"),anchor(point(px+9,low+lh*.46,pz),"Head"),.005,.0006,H("E3D6BB"),.16)
    end
   end
  end
 end
 if tones[id] or r.profile=="shark" then
  local sheen=Instance.new("Highlight")
  sheen.Name="MarineTint" sheen.Adornee=b sheen.DepthMode=Enum.HighlightDepthMode.Occluded
  sheen.OutlineTransparency=1 sheen.FillColor=H(tones[id] or "75888B")
  sheen.FillTransparency=id=="blue_shark" and .72 or .86
  sheen.Parent=folder
 end
 r.detail=folder r.surfaceNodes=nodes
end
function M.Hide(r)
 if not r.detail then return end
 r.detail:Destroy()
 for _,a in r.surfaceNodes do a:Destroy() end
 r.detail=nil r.surfaceNodes=nil
end
function M.Update(r,dist,len,mode)
 if dist>math.max(48,len*6) or mode=="Despawn" then M.Hide(r)
 elseif not r.detail and dist<math.max(41,len*5) and (mode=="Swimming" or mode=="Idle" or mode=="Held" or mode=="Stolen") then build(r) end
end
return M