local MutationConfig = {}

MutationConfig.List = {
	{ Name = "Normal",   Multiplier = 1.0,  Weight = 62.0, Color = Color3.fromRGB(220, 225, 235), Material = Enum.Material.SmoothPlastic },
	{ Name = "Golden",   Multiplier = 2.0,  Weight = 12.0, Color = Color3.fromRGB(255, 210, 50),  Material = Enum.Material.Metal },
	{ Name = "Diamond",  Multiplier = 3.0,  Weight = 7.0,  Color = Color3.fromRGB(115, 235, 255), Material = Enum.Material.Glass },
	{ Name = "Toxic",    Multiplier = 3.5,  Weight = 5.5,  Color = Color3.fromRGB(95, 255, 85),   Material = Enum.Material.Neon },
	{ Name = "Frozen",   Multiplier = 4.0,  Weight = 4.5,  Color = Color3.fromRGB(160, 240, 255), Material = Enum.Material.Ice },
	{ Name = "Magma",    Multiplier = 5.0,  Weight = 3.2,  Color = Color3.fromRGB(255, 85, 30),   Material = Enum.Material.CrackedLava },
	{ Name = "Shadow",   Multiplier = 6.0,  Weight = 2.5,  Color = Color3.fromRGB(45, 25, 65),    Material = Enum.Material.ForceField },
	{ Name = "Rainbow",  Multiplier = 8.0,  Weight = 1.8,  Color = Color3.fromRGB(255, 120, 230), Material = Enum.Material.Neon },
	{ Name = "Cosmic",   Multiplier = 12.0, Weight = 1.0,  Color = Color3.fromRGB(125, 75, 255),  Material = Enum.Material.Neon },
	{ Name = "Abyssal",  Multiplier = 18.0, Weight = 0.5,  Color = Color3.fromRGB(15, 12, 35),    Material = Enum.Material.Neon },
}

MutationConfig.ByName = {}
for _, m in ipairs(MutationConfig.List) do
	MutationConfig.ByName[m.Name] = m
end

function MutationConfig.Roll()
	local total = 0
	for _, m in ipairs(MutationConfig.List) do total += m.Weight end
	local r = math.random() * total
	local acc = 0
	for _, m in ipairs(MutationConfig.List) do
		acc += m.Weight
		if r <= acc then return m end
	end
	return MutationConfig.List[1]
end

return MutationConfig
