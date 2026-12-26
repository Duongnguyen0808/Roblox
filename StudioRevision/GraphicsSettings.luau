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

local G=GraphicsSettings
local sound=game:GetService("SoundService")
local mix=Instance.new("SoundGroup",sound)
mix.Name="OceanMix"
G.Volume=1
G.Shadows=true
G.Glow=true
G.Particles=true
local rates=setmetatable({},{__mode="k"})
local function applyOne(o)
    if o:IsA("Sound") and not o.SoundGroup then
        o.SoundGroup=mix
    elseif o:IsA("ParticleEmitter") then
        rates[o]=rates[o] or o.Rate
        o.Rate=rates[o]*(G.Particles and G.Presets[G.CurrentLevel].ParticleRateScale or 0)
    end
end
for _,root in {workspace,sound,game.Players.LocalPlayer:WaitForChild("PlayerGui")} do
    root.DescendantAdded:Connect(function(obj)
        if obj:IsA("Sound") or obj:IsA("ParticleEmitter") then task.defer(applyOne,obj) end
    end)
    for _,obj in root:GetDescendants() do applyOne(obj) end
end
function G.Apply(level)
    if level then
        G.CurrentLevel=level
        G.Shadows=G.Presets[level].GlobalShadows
        G.Glow=G.Presets[level].Bloom
    end
    mix.Volume=G.Volume
    Lighting.GlobalShadows=G.Shadows
    for _,v in Lighting:GetChildren() do
        if v:IsA("BloomEffect") then v.Enabled=G.Glow
        elseif v:IsA("SunRaysEffect") then v.Enabled=G.Presets[G.CurrentLevel].SunRays end
    end
    for obj in rates do if obj.Parent then applyOne(obj) end end
end
return G
