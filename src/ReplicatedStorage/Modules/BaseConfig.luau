local BaseConfig = {}

BaseConfig.SlotsPerFloor = 6
BaseConfig.FloorHeight = 14
BaseConfig.TotalFloors = 5
BaseConfig.MaxSlots = 30

BaseConfig.FloorUnlockRebirths = {
	[0] = 0,  -- Ground Floor: Slots 1-6
	[1] = 1,  -- Floor 1: Slots 7-12
	[2] = 3,  -- Floor 2: Slots 13-18
	[3] = 5,  -- Floor 3: Slots 19-24
	[4] = 10, -- Floor 4: Slots 25-30
}

function BaseConfig.GetUnlockedFloorCount(rebirths)
	local count = 1
	for f = 1, BaseConfig.TotalFloors - 1 do
		if rebirths >= (BaseConfig.FloorUnlockRebirths[f] or 999) then
			count = f + 1
		end
	end
	return count
end

function BaseConfig.GetMaxSlots(rebirths)
	return BaseConfig.GetUnlockedFloorCount(rebirths) * BaseConfig.SlotsPerFloor
end

return BaseConfig
