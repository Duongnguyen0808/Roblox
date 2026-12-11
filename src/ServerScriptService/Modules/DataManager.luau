local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local DataManager = {}
DataManager.Cache = {}

local store = nil
pcall(function()
	store = DataStoreService:GetDataStore("StealAFish_v1")
end)

local function defaultData()
	return {
		Cash = 0,
		Rebirths = 0,
		Steals = 0,
		StarterFishGranted = false,
		NewPlayerShieldGranted = false,
		OwnedGear = { "Trident" },
		FishIndex = {},
		Tanks = {},
	}
end

function DataManager.Load(player)
	local key = "Player_" .. tostring(player.UserId)
	local data = nil
	if store then
		local ok, res = pcall(function()
			return store:GetAsync(key)
		end)
		if ok and type(res) == "table" then
			data = res
		end
	end
	if not data then
		data = defaultData()
	end
	if data.Cash == nil then data.Cash = 0 end
	data.Rebirths = data.Rebirths or 0
	data.Steals = data.Steals or 0
	data.StarterFishGranted = (data.StarterFishGranted == true)
	data.NewPlayerShieldGranted = (data.NewPlayerShieldGranted == true)
	data.OwnedGear = data.OwnedGear or { "Trident" }
	data.FishIndex = data.FishIndex or {}
	data.Tanks = data.Tanks or {}
	DataManager.Cache[player] = data
	return data
end

function DataManager.Get(player)
	return DataManager.Cache[player]
end

function DataManager.Save(player)
	local data = DataManager.Cache[player]
	if not data or not store then return end
	local key = "Player_" .. tostring(player.UserId)
	pcall(function()
		store:SetAsync(key, data)
	end)
end

function DataManager.Unload(player)
	DataManager.Save(player)
	DataManager.Cache[player] = nil
end

game:BindToClose(function()
	for _, p in ipairs(Players:GetPlayers()) do
		DataManager.Save(p)
	end
end)

return DataManager
