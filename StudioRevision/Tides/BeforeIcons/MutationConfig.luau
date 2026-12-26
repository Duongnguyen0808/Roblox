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

function C.Roll(event)
 if C.Chance[event] and math.random(10000)<=C.Chance[event] then return C.ByName[event] end
 local roll=math.random(10000)
 for _,m in C.List do
  roll-=m.Weight
  if roll<=0 then return m end
 end
 return C.List[1]
end

function C.Schedule(now)
 local slot=math.floor(now/C.Period)
 local nextTime=(slot+1)*C.Period
 local active=now>=nextTime-C.Duration
 return C.Events[slot%#C.Events+1],active,active and nextTime or nextTime-C.Duration
end
return C