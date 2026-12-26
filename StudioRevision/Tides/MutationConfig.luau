local MutationConfig = {}

MutationConfig.List = {
	{ Name = "Normal",   Multiplier = 1.0,  Weight = 0, Color = Color3.fromRGB(220, 225, 235), Material = Enum.Material.SmoothPlastic },
	{ Name = "Golden",   Multiplier = 2.0,  Weight = 0, Color = Color3.fromRGB(255, 210, 50),  Material = Enum.Material.Metal },
	{ Name = "Diamond",  Multiplier = 3.0,  Weight = 0,  Color = Color3.fromRGB(115, 235, 255), Material = Enum.Material.Glass },
	{ Name = "Toxic",    Multiplier = 3.5,  Weight = 0,  Color = Color3.fromRGB(95, 255, 85),   Material = Enum.Material.Neon },
	{ Name = "Frozen",   Multiplier = 4.0,  Weight = 0,  Color = Color3.fromRGB(160, 240, 255), Material = Enum.Material.Ice },
	{ Name = "Magma",    Multiplier = 5.0,  Weight = 0,  Color = Color3.fromRGB(255, 85, 30),   Material = Enum.Material.CrackedLava },
	{ Name = "Shadow",   Multiplier = 6.0,  Weight = 0,  Color = Color3.fromRGB(45, 25, 65),    Material = Enum.Material.ForceField },
	{ Name = "Rainbow",  Multiplier = 8.0,  Weight = 0,  Color = Color3.fromRGB(255, 120, 230), Material = Enum.Material.Neon },
	{ Name = "Cosmic",   Multiplier = 12.0, Weight = 0,  Color = Color3.fromRGB(125, 75, 255),  Material = Enum.Material.Neon },
	{ Name = "Abyssal",  Multiplier = 18.0, Weight = 0,  Color = Color3.fromRGB(15, 12, 35),    Material = Enum.Material.Neon },
}

local C=MutationConfig
C.Period=960
C.Duration=150
C.Events={"Frozen","Tsunami","Magma","Aurora","Shadow","Rainbow","Cosmic","Abyssal"}
for _,v in {{"Tsunami",4.5,"27D9FF"},{"Aurora",5,"64FFCB"}} do
 table.insert(C.List,{Name=v[1],Multiplier=v[2],Color=Color3.fromHex(v[3]),Material=Enum.Material.Glass,Weight=0})
end
local titles={"Thường","Vàng","Kim cương","Độc tố","Bão tuyết","Dung nham","Nhật thực","Cầu vồng","Vũ trụ","Vực thẳm","Sóng thần","Cực quang"}
for i,m in C.List do m.Title=titles[i] m.Weight=({9150,600,200,50})[i] or 0 end
C.Chance={Frozen=550,Tsunami=480,Magma=420,Aurora=420,Shadow=340,Rainbow=250,Cosmic=160,Abyssal=100}
MutationConfig.ByName = {}
for _, m in ipairs(MutationConfig.List) do
	MutationConfig.ByName[m.Name] = m
end

local icons={"","⭐","💎","☣","❄","🔥","🌘","🌈","🪐","🌀","🌊","🌌"}
for i,m in C.List do m.Icon=icons[i] end
-- Preserve the original save field. Single mutations still use their original ID.
function C.Resolve(key)
 local list,seen,names,badges,titles={},{},{},{},{}
 local peak,sum=0,0
 for token in string.gmatch(tostring(key or "Normal"),"[^+]+") do
  local m=C.ByName[token]
  if m and token~="Normal" and not seen[token] then
   seen[token]=true
   table.insert(list,m) table.insert(names,token) table.insert(badges,m.Icon) table.insert(titles,m.Title)
   peak=math.max(peak,m.Multiplier-1) sum+=m.Multiplier-1
   if #list==3 then break end
  end
 end
 return {Name=#list>0 and table.concat(names,"+") or "Normal",Items=list,Icons=table.concat(badges,"  "),Title=table.concat(titles," + "),Multiplier=math.min(20,1+peak+(sum-peak)*.25)}
end
function C.Roll(event)
 local key=""
 if C.Chance[event] and math.random(10000)<=C.Chance[event] then key=event end
 local roll=math.random(10000)
 for _,m in C.List do
  roll-=m.Weight
  if roll<=0 then
   if m.Name~="Normal" then key..="+"..m.Name end
   break
  end
 end
 if key~="" and math.random(100)<=9 then
  local options={}
  for i=2,4 do
   local id=C.List[i].Name
   if not key:find(id,1,true) then table.insert(options,id) end
  end
  key..="+"..options[math.random(#options)]
  if #options==2 and math.random(100)<=5 then
   for _,id in options do if not key:find(id,1,true) then key..="+"..id break end end
  end
 end
 return C.Resolve(key)
end

function C.Schedule(now)
 local slot=math.floor(now/C.Period)
 local nextTime=(slot+1)*C.Period
 local active=now>=nextTime-C.Duration
 return C.Events[slot%#C.Events+1],active,active and nextTime or nextTime-C.Duration
end
return C