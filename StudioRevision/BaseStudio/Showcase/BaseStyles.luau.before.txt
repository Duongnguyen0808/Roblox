-- Same palette and geometry in the shop viewport and the authoritative world.
local Styles={}
local C=Color3.fromHex
local V=Vector3.new
local function style(name,cost,wall,roof,edge,glass,detail)
 return {name=name,cost=cost,wall=C(wall),roof=C(roof),edge=C(edge),glass=C(glass),detail=detail}
end
Styles.list={
 style("Nhà ven sông",0,"FFF9EB","FFA948","FFE49A","49C7FF","Mái bằng • Bục cá nguyên bản"),
 style("Bến gỗ",250,"F7D5A2","935035","FFBC55","59D6DD","Tường gỗ • Mái dốc • Bể viền đồng"),
 style("Vịnh ngọc",1420,"E1FFF8","087977","4CF4DE","33D8FA","Tường ngọc • Mái kép • Bể tròn"),
 style("Rạn san hô",416000,"FFE6D5","CD385A","FFAB53","5AE6EF","Vòm san hô • Mái tháp • Bể kính"),
 style("Đài sao",34200000,"B3C5FF","3B3384","C695FF","67F7FF","Tháp pha lê • Mái sao • Bể phát sáng"),
 style("Hải vương",880000000,"FFF6D6","076591","FFBE32","27EDFE","Điện hoàng kim • Mái vòm • Bể vàng"),
}
function Styles.rank(d)
 local tier=math.clamp(math.floor(tonumber(d.HouseTier) or 1),1,#Styles.list)
 return tier, math.clamp(math.floor(tonumber(d.HouseLook) or tier),1,tier)
end
function Styles.decide(d,op,i,expected)
 local tier,look=Styles.rank(d)
 if type(i)~="number" or not Styles.list[i] or expected~=tier then return nil,"Hãy xem lại cấp hiện tại." end
 if op=="Equip" and i<=tier and i~=look then return 0 end
 if op~="Buy" or i~=tier+1 then return nil,"Cần mua theo thứ tự." end
 local cost=Styles.list[i].cost
 if d.Cash<cost then return nil,"Chưa đủ tiền." end
 return cost
end
function Styles.bonus(tier) return (tier-1)*4, 16-tier end
local function block(parent,name,cf,size,color,material,shape)
 local p=Instance.new("Part")
 p.Name=name
 p.Anchored=true
 p.CanCollide=false
 p.CanTouch=false
 p.CanQuery=false
 p.Size=size
 p.CFrame=cf
 p.Color=color
 p.Material=material or Enum.Material.SmoothPlastic
 if shape then p.Shape=shape end
 p.Parent=parent
 return p
end
local neon=Enum.Material.Neon
local metal=Enum.Material.Metal
local cyl=Enum.PartType.Cylinder
local turn=CFrame.Angles(0,0,math.pi/2)
local function tint(p,color)
 local old=p:GetAttribute("HouseOriginal")
 if color then
  if not old then p:SetAttribute("HouseOriginal",p.Color) end
  p.Color=color
 elseif old then
  p.Color=old
  p:SetAttribute("HouseOriginal",nil)
 end
end
function Styles.paint(deck,i,top)
 local prev=deck:FindFirstChild("HouseTrim")
 if prev then prev:Destroy() end
 local cfg=Styles.list[i]
 local wall,roof,edge,glass=cfg.wall,cfg.roof,cfg.edge,cfg.glass
 local colors={Face=wall,Accent=roof,Pillar=edge,Header=roof,Lintel=edge,Bar=edge,Sky=glass,Window=roof,Crown=edge,Roof=roof}
 local trim=Instance.new("Folder")
 trim.Name="HouseTrim"
 local function add(n,cf,sz,c,m,s) return block(trim,n,cf,sz,c,m,s) end
 for _,p in deck:GetDescendants() do
  if not p:IsA("BasePart") then continue end
  local color=colors[p.Name]
  if p.Parent.Name=="Sun" and p.Size.Magnitude>13 and p.Transparency==0 then
   color=if p.Size.Y<.2 then roof elseif p.Size.Y<1 then edge else wall
  end
  if p.Name:match("^Stand_%d+$") then
   color=roof
   if i>1 then
    local cf=CFrame.new(p.Position)
    if i==2 then
     for _,z in {-3.95,3.95} do add("Band",cf*CFrame.new(0,.32,z),V(8.6,.55,.32),edge,metal) end
    else
     local h=1.6+(i-3)*.55
     local tube=add("Glass",cf*CFrame.new(0,.72+h/2,0)*turn,V(h,7.65,7.65),glass,Enum.Material.SmoothPlastic,cyl)
     tube.Transparency=.81
     for _,y in {.7,h+.72} do
      local rim=add("Halo",cf*CFrame.new(0,y,0)*turn,V(.13,7.92,7.92),edge,metal,cyl)
      if y>1 then rim.Transparency=.91 end
     end
     if i>=4 then
      if i>=5 then add("Light",cf*CFrame.new(0,.31,-4.27),V(5.6,.13,.12),glass,neon) end
      for _,x in {-3.8,3.8} do add("Clasp",cf*CFrame.new(x,.72+h/2,0),V(.29,h+.22,.34),edge,metal) end
     end
    end
   end
  elseif p.Name=="Top" and p.Parent.Name:match("^Stand_") then color=glass end
  if color then tint(p,i>1 and color or nil) end
  if i>=3 and p.Name=="Face" then
   local sign=math.sign(p.Position.X)
   local cf=CFrame.new(p.Position-V(sign*.76,0,0))
   for _,x in {-4.55,4.55} do add("Column",cf*CFrame.new(0,0,x),V(.62,12,.5),edge,metal) end
   if i>=4 then
    for k=-3,3 do
     local a=math.rad(22.5*k)
     add("Arch",cf*CFrame.new(0,1.65+4.47*math.cos(a),4.47*math.sin(a))*CFrame.Angles(a,0,0),V(.72,.55,1.86),edge)
    end
   end
  end
 end
 if i==1 then trim:Destroy() return end
 if top and deck:FindFirstChild("Crown") then
  local cf=CFrame.new(deck.Crown.Position+V(0,.33,0))
  local rise=2+i*.65
  for _,s in {-1,1} do
   local slope=cf*CFrame.new(0,rise/2,s*13)*CFrame.Angles(s*math.atan(rise/26),0,0)
   add("Eave",slope,V(72,.72,math.sqrt(26^2+rise^2)),roof)
   if i>=3 then
    for x=-34,34,8.5 do add("Rib",slope*CFrame.new(x,.42,0),V(.24,.21,26.1),edge) end
   end
  end
  for _,x in {-35.45,35.45} do
   for _,s in {-1,1} do
    local gable=add("Gable",cf*CFrame.new(x,rise/2,13*s)*CFrame.Angles(0,if s==1 then math.pi else 0,0),V(.64,rise,26),roof)
    gable.Shape=Enum.PartType.Wedge
   end
   add("Porthole",cf*CFrame.new(x*1.012,rise*.4,0),V(.22,rise*.73,rise*.73),edge,metal,cyl)
   add("Lens",cf*CFrame.new(x*1.016,rise*.4,0),V(.13,rise*.51,rise*.51),glass,neon,cyl)
  end
  add("Ridge",cf*CFrame.new(0,rise,0),V(72.4,1,1),edge,metal)
  if i>=4 then
   local function tower(x,z,r)
    local c=cf*CFrame.new(x,rise*(1-math.abs(z)/26),z)
    add("Drum",c,V(6,2*r,2*r),glass,nil,cyl).CFrame=c*turn
    for _,y in {-2.8,2.8} do add("Ring",c*CFrame.new(0,y,0)*turn,V(.7,2*r+.7,2*r+.7),edge,metal,cyl) end
    for k=0,7 do
     add("Fin",c*CFrame.Angles(0,k*math.pi/4,0)*CFrame.new(r,0,0),V(.48,5.6,.48),roof)
    end
    add("Dome",c*CFrame.new(0,3,0),V(2*r,2*r,2*r),if i==6 then edge else roof,metal,Enum.PartType.Ball)
    add("Beacon",c*CFrame.new(0,3+r,0),V(1.65,1.65,1.65),glass,neon,Enum.PartType.Ball)
   end
   tower(-math.sign(cf.Position.X)*22,0,if i==6 then 8 else 5)
   if i>=5 then for _,z in {-16,16} do tower(22*math.sign(cf.Position.X),z,4) end end
  end
 end
 trim.Parent=deck
end
return Styles
