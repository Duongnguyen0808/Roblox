local GearConfig = {}

GearConfig.Items = {
	{ Id = "Trident",     Name = "Đinh Ba Hải Vương",  Price = 150,   Cooldown = 1.4, Range = 11, Knockback = 45, StunTime = 1.2, Color = Color3.fromRGB(0, 225, 255),   Description = "Đánh văng kẻ trộm và trả cá về chủ cũ!" },
	{ Id = "GoldenSlap",  Name = "Gậy Tát Vàng",       Price = 450,   Cooldown = 1.1, Range = 13, Knockback = 68, StunTime = 1.6, Color = Color3.fromRGB(255, 205, 45),  Description = "Gậy Slap chuẩn Steal a Fish — hất văng đối thủ cực mạnh!" },
	{ Id = "BubbleGun",   Name = "Súng Bong Bóng",     Price = 800,   Cooldown = 2.4, Range = 48, Knockback = 32, StunTime = 1.8, Color = Color3.fromRGB(95, 195, 255),  Description = "Bắn bong bóng tầm xa chặn kẻ trộm!" },
	{ Id = "DiamondSlap", Name = "Gậy Tát Kim Cương",  Price = 2200,  Cooldown = 0.9, Range = 15, Knockback = 95, StunTime = 2.2, Color = Color3.fromRGB(85, 245, 255),  Description = "Đánh văng siêu xa & làm choáng lâu!" },
	{ Id = "FishingNet",  Name = "Lưới Bắt Cá",        Price = 3200,  Cooldown = 4.0, Range = 22, Knockback = 18, StunTime = 2.6, Color = Color3.fromRGB(120, 235, 145), Description = "Trói chân kẻ địch trong vùng rộng!" },
	{ Id = "FreezeGun",   Name = "Súng Đóng Băng",     Price = 5500,  Cooldown = 4.5, Range = 52, Knockback = 12, StunTime = 3.5, Color = Color3.fromRGB(165, 240, 255), Description = "Đóng băng kẻ trộm tại chỗ suốt 3.5 giây!" },
	{ Id = "ShockTrap",   Name = "Bẫy Điện Biển Sâu",  Price = 8000,  Cooldown = 6.0, Range = 16, Knockback = 40, StunTime = 3.0, Color = Color3.fromRGB(185, 95, 255),  Description = "Giật điện xung quanh, đánh rơi cá trộm!" },
}

GearConfig.ById = {}
for _, g in ipairs(GearConfig.Items) do GearConfig.ById[g.Id] = g end

return GearConfig
