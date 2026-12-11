local TraitConfig = {}

TraitConfig.List = {
	{ Name = "None",     Multiplier = 1.0,  Weight = 75 },
	{ Name = "Tia Chớp", Multiplier = 1.25, Weight = 10 },
	{ Name = "Khổng Lồ", Multiplier = 1.4,  Weight = 7 },
	{ Name = "May Mắn",  Multiplier = 1.6,  Weight = 5 },
	{ Name = "Hải Thần", Multiplier = 2.0,  Weight = 3 },
}

TraitConfig.ByName = {}
for _, t in ipairs(TraitConfig.List) do TraitConfig.ByName[t.Name] = t end

function TraitConfig.Roll()
	local total = 0
	for _, t in ipairs(TraitConfig.List) do total += t.Weight end
	local r = math.random() * total
	local acc = 0
	for _, t in ipairs(TraitConfig.List) do
		acc += t.Weight
		if r <= acc then return t end
	end
	return TraitConfig.List[1]
end

return TraitConfig
