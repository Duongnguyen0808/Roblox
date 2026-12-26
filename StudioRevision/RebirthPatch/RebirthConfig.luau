local BaseConfig = require(script.Parent:WaitForChild("BaseConfig"))

local RebirthConfig = {Levels = {}}

-- Minimum unmodified income per second in the Studio species registry.
local tiers = {"Rare","Epic","Legendary","Mythic","Sea God","Secret","OG","Titan"}
local income = {18,85,450,2400,10500,36000,135000,560000}
local boosts = {1.5,2,2.8,3.6,4.8,6,7.5,9,11,14}
local start = BaseConfig.GetMaxSlots(0)
local limit = BaseConfig.MaxSlots
for i = 1, limit-start do
	local tier = math.ceil(i/4)
	local count = (i-1)%4+1
	local previous = RebirthConfig.Levels[i-1]
	-- Price the required fish at the pre-rebirth rate for 2 to 7m10s.
	local target = income[tier]*count*(previous and previous.IncomeMultiplier or 1)*(110+10*i)
	local price = math.max(target, previous and previous.CashRequired*1.15 or 2500)
	local unit = 10^math.max(2,math.floor(math.log10(price))-2)
	RebirthConfig.Levels[i] = {
		Level=i, MinRarity=tiers[tier], Count=count,
		CashRequired=math.ceil(price/unit)*unit,
		IncomeMultiplier=boosts[i] or 14+2*(i-10),
		ExtraShieldSec=i<10 and 5+5*i or 50+i,
	}
end

function RebirthConfig.GetNext(currentLevel, capacity)
	local level = RebirthConfig.Levels[currentLevel+1]
	local slots = math.max(BaseConfig.GetMaxSlots(currentLevel), capacity or 0)
	if not level or slots >= limit then return nil end
	local result = table.clone(level)
	result.MaxSlots = slots+1
	result.Floors = math.ceil(result.MaxSlots/BaseConfig.SlotsPerFloor)
	local floor = slots%BaseConfig.SlotsPerFloor == 0 and "Mở tầng " or "Tầng "
	result.UnlockNote = string.format("+1 ô (%d/%d) • %s%d\nx%.1f thu nhập • +%ds khiên",
		result.MaxSlots, limit, floor, result.Floors, result.IncomeMultiplier, result.ExtraShieldSec)
	return result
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
