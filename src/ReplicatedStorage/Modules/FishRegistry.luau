local FishConfig = require(script.Parent:WaitForChild("FishConfig"))
local RarityConfig = require(script.Parent:WaitForChild("RarityConfig"))

local FishRegistry = {}
FishRegistry.Entries = {}

FishRegistry.StreamSwimSpeed = 3.4
FishRegistry.ReturnSwimSpeed = 14.0

local styleToProfile = {
	Fish = "SmallFish",
	Puffer = "SmallFish",
	Swordfish = "LargeFish",
	Ray = "Ray",
	Octopus = "Octopus",
	Shark = "Shark",
	Whale = "Whale",
	Serpent = "SeaSerpent",
}

for _, sp in ipairs(FishConfig.Species) do
	local rInfo = RarityConfig.Tiers[sp.Rarity] or RarityConfig.Tiers["Common"]
	local profile = styleToProfile[sp.Style or "Fish"] or "SmallFish"
	if sp.Rarity == "Rare" and profile == "SmallFish" and sp.Price >= 140 then
		profile = "LargeFish"
	end

	local spawnFx = "Bubbles"
	if rInfo.Index >= 7 then
		spawnFx = "OG_Alert"
	elseif rInfo.Index >= 5 then
		spawnFx = "Rare_Glow"
	end

	FishRegistry.Entries[sp.Id] = {
		FishId = sp.Id,
		DisplayName = sp.Name,
		Rarity = sp.Rarity,
		PurchasePrice = sp.Price,
		IncomePerSecond = sp.Income,
		SpawnWeight = rInfo.Weight,
		ModelName = sp.Id,
		ModelScale = sp.Scale,
		SwimSpeed = FishRegistry.StreamSwimSpeed,
		ReturnSpeed = FishRegistry.ReturnSwimSpeed,
		AnimationProfile = profile,
		MutationCompatibility = "All",
		SpawnEffect = spawnFx,
		AssetId = nil,
	}
end

function FishRegistry.Get(fishId)
	return FishRegistry.Entries[fishId]
end

return FishRegistry
