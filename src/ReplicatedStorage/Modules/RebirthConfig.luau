local BaseConfig = require(script.Parent:WaitForChild("BaseConfig"))

local RebirthConfig = {}

RebirthConfig.Levels = {
	{ Level = 1,  CashRequired = 2500,     MinRarity = "Rare",      IncomeMultiplier = 1.5,  ExtraShieldSec = 10, UnlockNote = "Mở Lầu 1 (+6 bể = 12), +10s Khiên, x1.5 Thu nhập" },
	{ Level = 2,  CashRequired = 12000,    MinRarity = "Rare",      IncomeMultiplier = 2.0,  ExtraShieldSec = 15, UnlockNote = "+15s Khiên, x2.0 Thu nhập" },
	{ Level = 3,  CashRequired = 45000,    MinRarity = "Epic",      IncomeMultiplier = 2.8,  ExtraShieldSec = 20, UnlockNote = "Mở Lầu 2 (+6 bể = 18), +20s Khiên, x2.8 Thu nhập" },
	{ Level = 4,  CashRequired = 150000,   MinRarity = "Epic",      IncomeMultiplier = 3.6,  ExtraShieldSec = 25, UnlockNote = "+25s Khiên, x3.6 Thu nhập" },
	{ Level = 5,  CashRequired = 450000,   MinRarity = "Legendary", IncomeMultiplier = 4.8,  ExtraShieldSec = 30, UnlockNote = "Mở Lầu 3 (+6 bể = 24), +30s Khiên, x4.8 Thu nhập" },
	{ Level = 6,  CashRequired = 1200000,  MinRarity = "Legendary", IncomeMultiplier = 6.0,  ExtraShieldSec = 35, UnlockNote = "+35s Khiên, x6.0 Thu nhập" },
	{ Level = 7,  CashRequired = 3000000,  MinRarity = "Mythic",    IncomeMultiplier = 7.5,  ExtraShieldSec = 40, UnlockNote = "+40s Khiên, x7.5 Thu nhập" },
	{ Level = 8,  CashRequired = 6500000,  MinRarity = "Mythic",    IncomeMultiplier = 9.0,  ExtraShieldSec = 45, UnlockNote = "+45s Khiên, x9.0 Thu nhập" },
	{ Level = 9,  CashRequired = 12000000, MinRarity = "Sea God",   IncomeMultiplier = 11.0, ExtraShieldSec = 50, UnlockNote = "+50s Khiên, x11 Thu nhập" },
	{ Level = 10, CashRequired = 25000000, MinRarity = "Sea God",   IncomeMultiplier = 14.0, ExtraShieldSec = 60, UnlockNote = "Mở Lầu 4 (+6 bể = 30), +60s Khiên, x14 Thu nhập" },
}

function RebirthConfig.GetNext(currentLevel)
	return RebirthConfig.Levels[currentLevel + 1]
end

function RebirthConfig.GetBonuses(currentLevel)
	local maxSlots = BaseConfig.GetMaxSlots(currentLevel)
	if currentLevel <= 0 then
		return { IncomeMultiplier = 1.0, ExtraShieldSec = 0, MaxSlots = maxSlots }
	end
	local lv = math.min(currentLevel, #RebirthConfig.Levels)
	local entry = RebirthConfig.Levels[lv]
	return {
		IncomeMultiplier = entry.IncomeMultiplier,
		ExtraShieldSec = entry.ExtraShieldSec,
		MaxSlots = maxSlots,
	}
end

return RebirthConfig
