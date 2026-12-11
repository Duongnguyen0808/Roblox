local GearConfig = {}

GearConfig.Items = {
	{ Id = "Trident",    Name = "Đinh Ba Hải Vương",  Price = 150,  Cooldown = 1.4, Range = 11, Knockback = 42, StunTime = 1.2, Description = "Đánh văng kẻ trộm và trả cá về chủ cũ!" },
	{ Id = "BubbleGun",  Name = "Súng Bong Bóng",     Price = 600,  Cooldown = 2.5, Range = 48, Knockback = 28, StunTime = 1.8, Description = "Bắn bong bóng tầm xa chặn kẻ trộm!" },
	{ Id = "FishingNet", Name = "Lưới Bắt Cá",        Price = 1800, Cooldown = 4.0, Range = 22, Knockback = 15, StunTime = 2.6, Description = "Trói chân kẻ địch trong vùng rộng!" },
	{ Id = "ShockTrap",  Name = "Bẫy Điện Biển Sâu",  Price = 4000, Cooldown = 6.0, Range = 14, Knockback = 35, StunTime = 3.0, Description = "Giật điện xung quanh, đánh rơi cá trộm!" },
}

GearConfig.ById = {}
for _, g in ipairs(GearConfig.Items) do GearConfig.ById[g.Id] = g end

return GearConfig
