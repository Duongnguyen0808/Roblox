local RarityConfig = {}

RarityConfig.Order = { "Common", "Rare", "Epic", "Legendary", "Mythic", "Sea God", "Secret", "OG" }

RarityConfig.Tiers = {
	["Common"] = { Index = 1, Color = Color3.fromRGB(175, 190, 205), Weight = 48.0, Announce = false },
	["Rare"] = { Index = 2, Color = Color3.fromRGB(65, 165, 255), Weight = 26.0, Announce = false },
	["Epic"] = { Index = 3, Color = Color3.fromRGB(185, 75, 255), Weight = 14.0, Announce = false },
	["Legendary"] = { Index = 4, Color = Color3.fromRGB(255, 195, 45), Weight = 7.0, Announce = false },
	["Mythic"] = { Index = 5, Color = Color3.fromRGB(255, 65, 120), Weight = 3.2, Announce = true },
	["Sea God"] = { Index = 6, Color = Color3.fromRGB(0, 240, 220), Weight = 1.2, Announce = true },
	["Secret"] = { Index = 7, Color = Color3.fromRGB(255, 90, 35), Weight = 0.45, Announce = true, SpecialEvent = "Secret" },
	["OG"] = { Index = 8, Color = Color3.fromRGB(255, 235, 85), Weight = 0.15, Announce = true, SpecialEvent = "OG" },
}

return RarityConfig
