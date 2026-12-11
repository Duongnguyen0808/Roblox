-- SoundController using Roblox Audio API slots (populate SoundIds with verified uploaded audio assets)
local SoundService = game:GetService("SoundService")

local SoundAssets = {
	CollectCash = nil, -- rbxassetid://... (upload your verified audio and set here)
	PurchaseFish = nil,
	ShieldActivate = nil,
	SpecialSpawn = nil,
}

-- Safe no-op player when AssetId is nil (prevents 404 console errors)
local function playSafe(key)
	local id = SoundAssets[key]
	if not id then return end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = 0.45
	s.Parent = SoundService
	s:Play()
	s.Ended:Connect(function() s:Destroy() end)
end
