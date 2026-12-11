local FishConfig = {}

FishConfig.Species = {
	-- Common
	{ Id = "clownfish", Name = "Clownfish", Rarity = "Common", Price = 100, Income = 5, Scale = 1.0, TargetLengthStuds = 2, AuraProfile = "none", Profile = "reef", Color = Color3.fromRGB(255, 118, 35), Accent = Color3.fromRGB(255, 255, 255) },
	{ Id = "anchovy", Name = "Anchovy", Rarity = "Common", Price = 27, Income = 3, Scale = 1.0, TargetLengthStuds = 2, AuraProfile = "none", Profile = "fish", Color = Color3.fromRGB(150, 180, 205), Accent = Color3.fromRGB(220, 235, 245) },
	{ Id = "sardine", Name = "Sardine", Rarity = "Common", Price = 38, Income = 4, Scale = 1.0, TargetLengthStuds = 2, AuraProfile = "none", Profile = "fish", Color = Color3.fromRGB(135, 170, 205), Accent = Color3.fromRGB(210, 228, 242) },
	{ Id = "goldfish", Name = "Goldfish", Rarity = "Common", Price = 50, Income = 5, Scale = 1.0, TargetLengthStuds = 2, AuraProfile = "none", Profile = "reef", Color = Color3.fromRGB(255, 155, 25), Accent = Color3.fromRGB(255, 225, 120) },
	{ Id = "herring", Name = "Herring", Rarity = "Common", Price = 62, Income = 6, Scale = 1.0, TargetLengthStuds = 2, AuraProfile = "none", Profile = "fish", Color = Color3.fromRGB(140, 175, 210), Accent = Color3.fromRGB(225, 235, 245) },
	{ Id = "mullet", Name = "Mullet", Rarity = "Common", Price = 73, Income = 6, Scale = 1.0, TargetLengthStuds = 2, AuraProfile = "none", Profile = "fish", Color = Color3.fromRGB(155, 170, 180), Accent = Color3.fromRGB(220, 228, 232) },
	{ Id = "blue_tang", Name = "Blue Tang", Rarity = "Common", Price = 85, Income = 7, Scale = 1.0, TargetLengthStuds = 2, AuraProfile = "none", Profile = "reef", Color = Color3.fromRGB(28, 105, 235), Accent = Color3.fromRGB(255, 215, 35) },
	{ Id = "yellow_tang", Name = "Yellow Tang", Rarity = "Common", Price = 97, Income = 8, Scale = 1.0, TargetLengthStuds = 2, AuraProfile = "none", Profile = "reef", Color = Color3.fromRGB(255, 215, 30), Accent = Color3.fromRGB(255, 245, 165) },
	{ Id = "butterflyfish", Name = "Butterflyfish", Rarity = "Common", Price = 108, Income = 9, Scale = 1.0, TargetLengthStuds = 2, AuraProfile = "none", Profile = "reef", Color = Color3.fromRGB(245, 220, 75), Accent = Color3.fromRGB(30, 35, 45) },
	{ Id = "damselfish", Name = "Damselfish", Rarity = "Common", Price = 120, Income = 10, Scale = 1.0, TargetLengthStuds = 2, AuraProfile = "none", Profile = "reef", Color = Color3.fromRGB(45, 130, 245), Accent = Color3.fromRGB(140, 210, 255) },
	-- Rare
	{ Id = "bluefin_tuna", Name = "Bluefin Tuna", Rarity = "Rare", Price = 140, Income = 18, Scale = 1.5, TargetLengthStuds = 3, AuraProfile = "soft_blue", Profile = "tuna", Color = Color3.fromRGB(38, 88, 168), Accent = Color3.fromRGB(210, 230, 248) },
	{ Id = "yellowfin_tuna", Name = "Yellowfin Tuna", Rarity = "Rare", Price = 174, Income = 22, Scale = 1.5, TargetLengthStuds = 3, AuraProfile = "soft_blue", Profile = "tuna", Color = Color3.fromRGB(48, 105, 180), Accent = Color3.fromRGB(255, 215, 55) },
	{ Id = "pufferfish", Name = "Pufferfish", Rarity = "Rare", Price = 209, Income = 25, Scale = 1.5, TargetLengthStuds = 3, AuraProfile = "soft_blue", Profile = "puffer", Color = Color3.fromRGB(225, 195, 110), Accent = Color3.fromRGB(245, 235, 195) },
	{ Id = "lionfish", Name = "Lionfish", Rarity = "Rare", Price = 243, Income = 29, Scale = 1.5, TargetLengthStuds = 3, AuraProfile = "soft_blue", Profile = "lion", Color = Color3.fromRGB(195, 45, 40), Accent = Color3.fromRGB(250, 240, 225) },
	{ Id = "swordfish", Name = "Swordfish", Rarity = "Rare", Price = 278, Income = 32, Scale = 1.5, TargetLengthStuds = 3, AuraProfile = "soft_blue", Profile = "bill", Color = Color3.fromRGB(45, 95, 165), Accent = Color3.fromRGB(215, 230, 245) },
	{ Id = "mackerel", Name = "Mackerel", Rarity = "Rare", Price = 312, Income = 36, Scale = 1.5, TargetLengthStuds = 3, AuraProfile = "soft_blue", Profile = "fish", Color = Color3.fromRGB(65, 135, 175), Accent = Color3.fromRGB(215, 235, 245) },
	{ Id = "salmon", Name = "Salmon", Rarity = "Rare", Price = 347, Income = 39, Scale = 1.5, TargetLengthStuds = 3, AuraProfile = "soft_blue", Profile = "fish", Color = Color3.fromRGB(110, 145, 165), Accent = Color3.fromRGB(235, 130, 115) },
	{ Id = "barracuda", Name = "Barracuda", Rarity = "Rare", Price = 381, Income = 43, Scale = 1.5, TargetLengthStuds = 3, AuraProfile = "soft_blue", Profile = "fish", Color = Color3.fromRGB(125, 145, 165), Accent = Color3.fromRGB(220, 230, 240) },
	{ Id = "parrotfish", Name = "Parrotfish", Rarity = "Rare", Price = 416, Income = 46, Scale = 1.5, TargetLengthStuds = 3, AuraProfile = "soft_blue", Profile = "reef", Color = Color3.fromRGB(45, 185, 175), Accent = Color3.fromRGB(235, 115, 165) },
	{ Id = "angelfish", Name = "Angelfish", Rarity = "Rare", Price = 450, Income = 50, Scale = 1.5, TargetLengthStuds = 3, AuraProfile = "soft_blue", Profile = "reef", Color = Color3.fromRGB(40, 85, 185), Accent = Color3.fromRGB(255, 215, 65) },
	-- Epic
	{ Id = "stingray", Name = "Stingray", Rarity = "Epic", Price = 750, Income = 85, Scale = 2.0, TargetLengthStuds = 4, AuraProfile = "purple", Profile = "ray", Color = Color3.fromRGB(125, 105, 85), Accent = Color3.fromRGB(225, 195, 110) },
	{ Id = "manta_ray", Name = "Manta Ray", Rarity = "Epic", Price = 957, Income = 106, Scale = 2.0, TargetLengthStuds = 4, AuraProfile = "purple", Profile = "manta", Color = Color3.fromRGB(38, 48, 68), Accent = Color3.fromRGB(235, 242, 248) },
	{ Id = "moray_eel", Name = "Moray Eel", Rarity = "Epic", Price = 1164, Income = 126, Scale = 2.0, TargetLengthStuds = 4, AuraProfile = "purple", Profile = "eel", Color = Color3.fromRGB(85, 115, 55), Accent = Color3.fromRGB(225, 205, 85) },
	{ Id = "electric_eel", Name = "Electric Eel", Rarity = "Epic", Price = 1371, Income = 147, Scale = 2.0, TargetLengthStuds = 4, AuraProfile = "purple", Profile = "eel", Color = Color3.fromRGB(42, 58, 82), Accent = Color3.fromRGB(95, 225, 255) },
	{ Id = "octopus", Name = "Octopus", Rarity = "Epic", Price = 1579, Income = 168, Scale = 2.0, TargetLengthStuds = 4, AuraProfile = "purple", Profile = "octopus", Color = Color3.fromRGB(205, 75, 45), Accent = Color3.fromRGB(245, 165, 125) },
	{ Id = "cuttlefish", Name = "Cuttlefish", Rarity = "Epic", Price = 1786, Income = 189, Scale = 2.0, TargetLengthStuds = 4, AuraProfile = "purple", Profile = "squid", Color = Color3.fromRGB(135, 115, 165), Accent = Color3.fromRGB(225, 205, 245) },
	{ Id = "flying_fish", Name = "Flying Fish", Rarity = "Epic", Price = 1993, Income = 209, Scale = 2.0, TargetLengthStuds = 4, AuraProfile = "purple", Profile = "fish", Color = Color3.fromRGB(65, 135, 215), Accent = Color3.fromRGB(215, 240, 255) },
	{ Id = "seahorse", Name = "Seahorse", Rarity = "Epic", Price = 2200, Income = 230, Scale = 2.0, TargetLengthStuds = 4, AuraProfile = "purple", Profile = "horse", Color = Color3.fromRGB(235, 145, 45), Accent = Color3.fromRGB(255, 215, 120) },
	-- Legendary
	{ Id = "hammerhead_shark", Name = "Hammerhead Shark", Rarity = "Legendary", Price = 4500, Income = 450, Scale = 2.75, TargetLengthStuds = 5.5, AuraProfile = "gold", Profile = "hammer", Color = Color3.fromRGB(115, 130, 145), Accent = Color3.fromRGB(235, 240, 245) },
	{ Id = "tiger_shark", Name = "Tiger Shark", Rarity = "Legendary", Price = 6083, Income = 583, Scale = 2.75, TargetLengthStuds = 5.5, AuraProfile = "gold", Profile = "shark", Color = Color3.fromRGB(135, 125, 105), Accent = Color3.fromRGB(55, 52, 48) },
	{ Id = "mako_shark", Name = "Mako Shark", Rarity = "Legendary", Price = 7667, Income = 717, Scale = 2.75, TargetLengthStuds = 5.5, AuraProfile = "gold", Profile = "shark", Color = Color3.fromRGB(45, 95, 165), Accent = Color3.fromRGB(238, 244, 250) },
	{ Id = "thresher_shark", Name = "Thresher Shark", Rarity = "Legendary", Price = 9250, Income = 850, Scale = 2.75, TargetLengthStuds = 5.5, AuraProfile = "gold", Profile = "thresher", Color = Color3.fromRGB(70, 105, 145), Accent = Color3.fromRGB(230, 238, 245) },
	{ Id = "sawfish", Name = "Sawfish", Rarity = "Legendary", Price = 10833, Income = 983, Scale = 2.75, TargetLengthStuds = 5.5, AuraProfile = "gold", Profile = "saw", Color = Color3.fromRGB(135, 120, 95), Accent = Color3.fromRGB(225, 215, 195) },
	{ Id = "oarfish", Name = "Oarfish", Rarity = "Legendary", Price = 12417, Income = 1117, Scale = 2.75, TargetLengthStuds = 5.5, AuraProfile = "gold", Profile = "eel", Color = Color3.fromRGB(195, 220, 240), Accent = Color3.fromRGB(235, 55, 65) },
	{ Id = "giant_squid", Name = "Giant Squid", Rarity = "Legendary", Price = 14000, Income = 1250, Scale = 2.75, TargetLengthStuds = 5.5, AuraProfile = "gold", Profile = "squid", Color = Color3.fromRGB(185, 55, 65), Accent = Color3.fromRGB(245, 175, 165) },
	-- Mythic
	{ Id = "goblin_shark", Name = "Goblin Shark", Rarity = "Mythic", Price = 28000, Income = 2400, Scale = 3.5, TargetLengthStuds = 7, AuraProfile = "red", Profile = "goblin", Color = Color3.fromRGB(215, 135, 150), Accent = Color3.fromRGB(245, 195, 205) },
	{ Id = "whale_shark", Name = "Whale Shark", Rarity = "Mythic", Price = 36400, Income = 3080, Scale = 3.5, TargetLengthStuds = 7, AuraProfile = "red", Profile = "shark", Color = Color3.fromRGB(55, 82, 115), Accent = Color3.fromRGB(230, 240, 250) },
	{ Id = "basking_shark", Name = "Basking Shark", Rarity = "Mythic", Price = 44800, Income = 3760, Scale = 3.5, TargetLengthStuds = 7, AuraProfile = "red", Profile = "shark", Color = Color3.fromRGB(95, 100, 108), Accent = Color3.fromRGB(195, 200, 205) },
	{ Id = "anglerfish", Name = "Anglerfish", Rarity = "Mythic", Price = 53200, Income = 4440, Scale = 3.5, TargetLengthStuds = 7, AuraProfile = "red", Profile = "angler", Color = Color3.fromRGB(58, 42, 62), Accent = Color3.fromRGB(125, 245, 255) },
	{ Id = "colossal_squid", Name = "Colossal Squid", Rarity = "Mythic", Price = 61600, Income = 5120, Scale = 3.5, TargetLengthStuds = 7, AuraProfile = "red", Profile = "squid", Color = Color3.fromRGB(155, 38, 55), Accent = Color3.fromRGB(245, 130, 145) },
	{ Id = "humpback_whale", Name = "Humpback Whale", Rarity = "Mythic", Price = 70000, Income = 5800, Scale = 3.5, TargetLengthStuds = 7, AuraProfile = "red", Profile = "whale", Color = Color3.fromRGB(45, 62, 85), Accent = Color3.fromRGB(232, 238, 245) },
	-- Sea God
	{ Id = "kraken", Name = "Kraken", Rarity = "Sea God", Price = 135000, Income = 10500, Scale = 4.25, TargetLengthStuds = 8.5, AuraProfile = "cyan", Profile = "octopus", Color = Color3.fromRGB(195, 48, 58), Accent = Color3.fromRGB(255, 145, 65) },
	{ Id = "abyssal_sea_serpent", Name = "Abyssal Sea Serpent", Rarity = "Sea God", Price = 195000, Income = 15000, Scale = 4.25, TargetLengthStuds = 8.5, AuraProfile = "cyan", Profile = "serpent", Color = Color3.fromRGB(25, 115, 155), Accent = Color3.fromRGB(85, 245, 255) },
	-- Secret
	{ Id = "mosasaurus", Name = "Mosasaurus", Rarity = "Secret", Price = 500000, Income = 36000, Scale = 5.0, TargetLengthStuds = 10, AuraProfile = "violet_dark", Profile = "reptile", Color = Color3.fromRGB(52, 95, 98), Accent = Color3.fromRGB(185, 215, 210) },
	{ Id = "megalodon", Name = "Megalodon", Rarity = "Secret", Price = 650000, Income = 45500, Scale = 5.0, TargetLengthStuds = 10, AuraProfile = "violet_dark", Profile = "shark", Color = Color3.fromRGB(95, 105, 115), Accent = Color3.fromRGB(235, 238, 242) },
	{ Id = "dunkleosteus", Name = "Dunkleosteus", Rarity = "Secret", Price = 800000, Income = 55000, Scale = 5.0, TargetLengthStuds = 10, AuraProfile = "violet_dark", Profile = "armor", Color = Color3.fromRGB(110, 95, 82), Accent = Color3.fromRGB(185, 165, 145) },
	-- OG
	{ Id = "great_white_shark", Name = "Great White Shark", Rarity = "OG", Price = 2000000, Income = 135000, Scale = 5.5, TargetLengthStuds = 11, AuraProfile = "red_energy", Profile = "shark", Color = Color3.fromRGB(115, 128, 142), Accent = Color3.fromRGB(245, 248, 252) },
	{ Id = "orca", Name = "Orca", Rarity = "OG", Price = 3000000, Income = 206667, Scale = 6.0, TargetLengthStuds = 12, AuraProfile = "blue_white_current", Profile = "whale", Color = Color3.fromRGB(22, 24, 30), Accent = Color3.fromRGB(250, 252, 255) },
	{ Id = "blue_whale", Name = "Blue Whale", Rarity = "OG", Price = 4000000, Income = 278333, Scale = 8.0, TargetLengthStuds = 16, AuraProfile = "blue_wave", Profile = "whale", Color = Color3.fromRGB(55, 112, 165), Accent = Color3.fromRGB(195, 220, 242) },
	{ Id = "leviathan", Name = "Leviathan", Rarity = "OG", Price = 5000000, Income = 350000, Scale = 9.0, TargetLengthStuds = 18, AuraProfile = "cyan_lightning", Profile = "serpent", Color = Color3.fromRGB(28, 75, 145), Accent = Color3.fromRGB(85, 235, 255) },
}

FishConfig.LegacyAliases = {
	ca_he = "clownfish",
	ca_map_trang = "great_white_shark",
	ca_voi_xanh = "blue_whale",
	ca_map_dau_bua = "hammerhead_shark",
	ca_map_ho = "tiger_shark",
	ca_map_yeu_tinh = "goblin_shark",
	ca_noc = "pufferfish",
	ca_su_tu = "lionfish",
	ca_kiem = "swordfish",
	ca_duoi = "stingray",
	ca_chinh_dien = "electric_eel",
	bach_tuoc = "octopus",
	muc_khong_lo = "giant_squid",
	muc_nam_cuc = "colossal_squid",
	ca_mai_cheo = "oarfish",
	ran_bien = "abyssal_sea_serpent",
}

FishConfig.ById = {}
FishConfig.ByRarity = {}
for _, f in ipairs(FishConfig.Species) do
	FishConfig.ById[f.Id] = f
	FishConfig.ByRarity[f.Rarity] = FishConfig.ByRarity[f.Rarity] or {}
	table.insert(FishConfig.ByRarity[f.Rarity], f)
end
for oldId, newId in pairs(FishConfig.LegacyAliases) do
	if FishConfig.ById[newId] then
		FishConfig.ById[oldId] = FishConfig.ById[newId]
	end
end

return FishConfig
