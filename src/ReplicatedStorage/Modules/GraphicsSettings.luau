local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local GraphicsSettings = {}
GraphicsSettings.CurrentLevel = "High"

GraphicsSettings.Presets = {
	Low = {
		GlobalShadows = false,
		Bloom = false,
		SunRays = false,
		ParticleRateScale = 0.25,
		EnvAnimEnabled = false,
	},
	Medium = {
		GlobalShadows = true,
		Bloom = true,
		SunRays = false,
		ParticleRateScale = 0.6,
		EnvAnimEnabled = true,
	},
	High = {
		GlobalShadows = true,
		Bloom = true,
		SunRays = true,
		ParticleRateScale = 1.0,
		EnvAnimEnabled = true,
	},
}

function GraphicsSettings.Apply(levelName)
	local preset = GraphicsSettings.Presets[levelName] or GraphicsSettings.Presets.High
	GraphicsSettings.CurrentLevel = levelName

	pcall(function()
		Lighting.GlobalShadows = preset.GlobalShadows
	end)
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if bloom then bloom.Enabled = preset.Bloom end
	local rays = Lighting:FindFirstChildOfClass("SunRaysEffect")
	if rays then rays.Enabled = preset.SunRays end

	local world = Workspace:FindFirstChild("StealAFishWorld")
	if world then
		for _, desc in ipairs(world:GetDescendants()) do
			if desc:IsA("ParticleEmitter") then
				if desc:GetAttribute("BaseRate") == nil then
					desc:SetAttribute("BaseRate", desc.Rate)
				end
				desc.Rate = desc:GetAttribute("BaseRate") * preset.ParticleRateScale
				desc.Enabled = preset.ParticleRateScale > 0
			end
		end
	end
end

return GraphicsSettings
