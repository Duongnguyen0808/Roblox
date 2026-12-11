local FishConfig = {}

FishConfig.Species = {
	-- Common
	{ Id = "ca_com", Name = "Cá Cơm", Rarity = "Common", Price = 15, Income = 2, Scale = 0.85, Color = Color3.fromRGB(165, 195, 220), Accent = Color3.fromRGB(220, 235, 245), Style = "Fish" },
	{ Id = "ca_moi", Name = "Cá Mòi", Rarity = "Common", Price = 25, Income = 4, Scale = 0.9, Color = Color3.fromRGB(140, 175, 210), Accent = Color3.fromRGB(205, 225, 245), Style = "Fish" },
	{ Id = "ca_he", Name = "Cá Hề", Rarity = "Common", Price = 100, Income = 5, Scale = 0.95, Color = Color3.fromRGB(255, 130, 50), Accent = Color3.fromRGB(255, 255, 255), Style = "Fish" },
	{ Id = "ca_vang", Name = "Cá Vàng", Rarity = "Common", Price = 60, Income = 9, Scale = 1.0, Color = Color3.fromRGB(255, 195, 45), Accent = Color3.fromRGB(255, 235, 140), Style = "Fish" },

	-- Rare
	{ Id = "ca_ngu", Name = "Cá Ngừ", Rarity = "Rare", Price = 140, Income = 18, Scale = 1.15, Color = Color3.fromRGB(50, 115, 210), Accent = Color3.fromRGB(170, 215, 255), Style = "Fish" },
	{ Id = "ca_noc", Name = "Cá Nóc", Rarity = "Rare", Price = 200, Income = 25, Scale = 1.1, Color = Color3.fromRGB(230, 200, 95), Accent = Color3.fromRGB(120, 220, 140), Style = "Puffer" },
	{ Id = "ca_kiem", Name = "Cá Kiếm", Rarity = "Rare", Price = 280, Income = 34, Scale = 1.25, Color = Color3.fromRGB(70, 150, 245), Accent = Color3.fromRGB(210, 240, 255), Style = "Swordfish" },
	{ Id = "ca_su_tu", Name = "Cá Sư Tử", Rarity = "Rare", Price = 360, Income = 44, Scale = 1.15, Color = Color3.fromRGB(235, 75, 65), Accent = Color3.fromRGB(255, 220, 175), Style = "Fish" },

	-- Epic
	{ Id = "ca_duoi", Name = "Cá Đuối", Rarity = "Epic", Price = 750, Income = 85, Scale = 1.95, Color = Color3.fromRGB(95, 75, 175), Accent = Color3.fromRGB(175, 145, 255), Style = "Ray" },
	{ Id = "ca_chinh_dien", Name = "Cá Chình Điện", Rarity = "Epic", Price = 1100, Income = 120, Scale = 1.9, Color = Color3.fromRGB(60, 195, 255), Accent = Color3.fromRGB(255, 245, 95), Style = "Serpent" },
	{ Id = "ca_barracuda", Name = "Cá Barracuda", Rarity = "Epic", Price = 1500, Income = 165, Scale = 2.1, Color = Color3.fromRGB(130, 155, 180), Accent = Color3.fromRGB(190, 95, 255), Style = "Swordfish" },
	{ Id = "bach_tuoc", Name = "Bạch Tuộc", Rarity = "Epic", Price = 2000, Income = 220, Scale = 2.0, Color = Color3.fromRGB(215, 75, 145), Accent = Color3.fromRGB(255, 165, 210), Style = "Octopus" },

	-- Legendary
	{ Id = "ca_map_dau_bua", Name = "Cá Mập Đầu Búa", Rarity = "Legendary", Price = 4500, Income = 450, Scale = 2.75, Color = Color3.fromRGB(120, 140, 165), Accent = Color3.fromRGB(255, 200, 65), Style = "Shark" },
	{ Id = "ca_map_ho", Name = "Cá Mập Hổ", Rarity = "Legendary", Price = 6500, Income = 620, Scale = 2.85, Color = Color3.fromRGB(225, 155, 55), Accent = Color3.fromRGB(65, 55, 45), Style = "Shark" },
	{ Id = "ca_mai_cheo", Name = "Cá Mái Chèo", Rarity = "Legendary", Price = 9000, Income = 850, Scale = 2.95, Color = Color3.fromRGB(195, 230, 255), Accent = Color3.fromRGB(255, 75, 95), Style = "Serpent" },
	{ Id = "muc_khong_lo", Name = "Mực Khổng Lồ", Rarity = "Legendary", Price = 12000, Income = 1150, Scale = 3.1, Color = Color3.fromRGB(215, 65, 85), Accent = Color3.fromRGB(255, 195, 110), Style = "Octopus" },

	-- Mythic
	{ Id = "ca_map_yeu_tinh", Name = "Cá Mập Yêu Tinh", Rarity = "Mythic", Price = 28000, Income = 2400, Scale = 3.65, Color = Color3.fromRGB(245, 115, 155), Accent = Color3.fromRGB(255, 55, 115), Style = "Shark" },
	{ Id = "ca_map_mieng_rong", Name = "Cá Mập Miệng Rộng", Rarity = "Mythic", Price = 40000, Income = 3400, Scale = 3.85, Color = Color3.fromRGB(85, 55, 115), Accent = Color3.fromRGB(255, 105, 175), Style = "Shark" },
	{ Id = "muc_nam_cuc", Name = "Mực Khổng Lồ Nam Cực", Rarity = "Mythic", Price = 55000, Income = 4600, Scale = 4.05, Color = Color3.fromRGB(175, 45, 95), Accent = Color3.fromRGB(130, 240, 255), Style = "Octopus" },

	-- Sea God
	{ Id = "kraken", Name = "Kraken", Rarity = "Sea God", Price = 135000, Income = 10500, Scale = 4.9, Color = Color3.fromRGB(20, 175, 170), Accent = Color3.fromRGB(85, 255, 235), Style = "Octopus" },
	{ Id = "ran_bien", Name = "Rắn Biển Khổng Lồ", Rarity = "Sea God", Price = 190000, Income = 14800, Scale = 5.1, Color = Color3.fromRGB(35, 210, 185), Accent = Color3.fromRGB(255, 235, 100), Style = "Serpent" },

	-- Secret
	{ Id = "megalodon", Name = "Megalodon", Rarity = "Secret", Price = 500000, Income = 36000, Scale = 6.0, Color = Color3.fromRGB(80, 45, 50), Accent = Color3.fromRGB(255, 85, 40), Style = "Shark" },
	{ Id = "mosasaurus", Name = "Mosasaurus", Rarity = "Secret", Price = 750000, Income = 52000, Scale = 6.3, Color = Color3.fromRGB(45, 105, 95), Accent = Color3.fromRGB(255, 130, 50), Style = "Serpent" },

	-- OG
	{ Id = "leviathan", Name = "Leviathan", Rarity = "OG", Price = 2000000, Income = 135000, Scale = 7.6, Color = Color3.fromRGB(35, 25, 85), Accent = Color3.fromRGB(95, 240, 255), Style = "Serpent" },
	{ Id = "ca_map_trang", Name = "Cá Mập Trắng Lớn", Rarity = "OG", Price = 2800000, Income = 185000, Scale = 7.2, Color = Color3.fromRGB(215, 225, 235), Accent = Color3.fromRGB(255, 225, 75), Style = "Shark" },
	{ Id = "orca", Name = "Cá Voi Sát Thủ Orca", Rarity = "OG", Price = 3600000, Income = 240000, Scale = 7.4, Color = Color3.fromRGB(25, 28, 35), Accent = Color3.fromRGB(255, 255, 255), Style = "Whale" },
	{ Id = "ca_voi_xanh", Name = "Cá Voi Xanh", Rarity = "OG", Price = 5000000, Income = 350000, Scale = 8.4, Color = Color3.fromRGB(45, 135, 235), Accent = Color3.fromRGB(255, 230, 85), Style = "Whale" },
}

FishConfig.Images = {
	ca_he = "rbxassetid://87106442317462",
	clownfish = "rbxassetid://87106442317462",
	ca_noc = "rbxassetid://79289299726272",
	pufferfish = "rbxassetid://79289299726272",
	ca_ngu = "rbxassetid://120315599617747",
	bluefin_tuna = "rbxassetid://120315599617747",
	ca_su_tu = "rbxassetid://84873877774427",
	lionfish = "rbxassetid://84873877774427",
	ca_duoi = "rbxassetid://93986275569340",
	manta_ray = "rbxassetid://93986275569340",
	megalodon = "rbxassetid://73386746395719",
	ca_map_trang = "rbxassetid://105407733349275",
	great_white_shark = "rbxassetid://105407733349275",
	orca = "rbxassetid://97332364232979",
	ca_voi_xanh = "rbxassetid://75812745827714",
	blue_whale = "rbxassetid://75812745827714",
	leviathan = "rbxassetid://73105349113189",
}

FishConfig.ById = {}
FishConfig.ByRarity = {}
for _, f in ipairs(FishConfig.Species) do
	FishConfig.ById[f.Id] = f
	FishConfig.ByRarity[f.Rarity] = FishConfig.ByRarity[f.Rarity] or {}
	table.insert(FishConfig.ByRarity[f.Rarity], f)
end

return FishConfig
