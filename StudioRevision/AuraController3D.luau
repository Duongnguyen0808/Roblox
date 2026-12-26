-- Upgraded 3D Volumetric Rarity & Species Aura Controller
local Layers = require(script.Parent:WaitForChild("MutationLayers"))
local Mut = require(game.ReplicatedStorage.Modules.Config:WaitForChild("MutationConfig"))
local modules = game:GetService("ReplicatedStorage"):WaitForChild("Modules")
local config = modules:WaitForChild("Config")
local Graphics = require(config:WaitForChild("GraphicsSettings"))
local Aura = require(config:WaitForChild("AuraConfig"))
local Assets = game:GetService("ReplicatedStorage"):WaitForChild("Assets"):WaitForChild("AuraMeshes")
local V, H, CF, ANG, pi = Vector3.new, Color3.fromHex, CFrame.new, CFrame.Angles, math.pi

local AuraController = {}

local function cloneMesh(name, parent, color, mat, trans, reflect)
	local src = Assets:FindFirstChild(name)
	if not src then return nil end
	local p = src:Clone()
	p.Name = "Aura3D_" .. name
	p.Color = color
	p.Material = mat or Enum.Material.Neon
	p.Transparency = trans or 0.25
	p.Reflectance = reflect or 0
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Massless = true
	p.Parent = parent
	return p
end

local function emitter(a, tex, color, rate, size0)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/" .. tex .. ".dds"
	e.Color = ColorSequence.new(color, H("E9FDFF"))
	e.Rate = rate
	e.Lifetime = NumberRange.new(0.42, 0.88)
	e.Speed = NumberRange.new(0.4, 1.15)
	e.SpreadAngle = Vector2.new(28, 28)
	e.Size = NumberSequence.new(size0 or 0.18, 0.025)
	e.LightEmission = 0.48
	e.Transparency = NumberSequence.new(0.28, 1)
	e.Enabled = false
	e.Parent = a
	return e
end

local function effects(r)
	local p = r.body
	local k = r.rank
	local id = r.sp.Id
	local hue = Aura.Overrides[id]
	local c = H(hue or Aura.Colors[k] or "40D5E3")
	local c2 = c:Lerp(H("FFFFFF"), 0.52)
	if id == "leviathan" then c, c2 = H("24EEFF"), H("9D37FF") end
	if id == "orca" then c, c2 = H("24C4FF"), H("E6FAFF") end
	if id == "blue_whale" then c, c2 = H("2AF3FF"), H("197BFF") end
	if id == "great_white_shark" then c, c2 = H("FFE045"), H("FFFFFF") end

	local m = Mut.Resolve(r.model:GetAttribute("Mutation")).Items[1]
	r.layers = Layers.Create(r)
	if m and m.Name == "Normal" then m = nil end
	if m then
		c = m.Color
		local skin = p:FindFirstChildOfClass("SurfaceAppearance")
		if skin then
			skin.Color = skin.Color:Lerp(c, 0.31)
		else
			p.Color = p.Color:Lerp(c, 0.48)
			p.Reflectance = m.Name == "Diamond" and 0.19 or 0.075
			if m.Name == "Golden" then p.Material = Enum.Material.Metal end
		end
	end

	local folder = r.rig:FindFirstChild("Aura3D")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Aura3D"
		folder.Parent = r.rig
	end

	-- Subtle tail bubbles + purchase/steal burst emitter
	local tail = Instance.new("Attachment", p)
	local burstAt = Instance.new("Attachment", p)
	local bubbles = emitter(tail, "bubble_main", H("A6F4FF"), m and 2 or 3, 0.14)
	local burst = emitter(burstAt, "sparkles_main", c, 0, 0.28)

	-- Volumetric 3D Aura rig scaled by rarity rank (1..9) when no mutation overrides
	local meshes = {}
	local wakeRing, crownRing, runeRing, outerRing, helix, shell
	local bolts = {}
	local shards = {}
	local pointLight

	if not m then
		if k == 1 then
			wakeRing = cloneMesh("AuraTorus", folder, c, Enum.Material.Glass, 0.62, 0.12)
		elseif k == 2 then
			wakeRing = cloneMesh("AuraWaveRing", folder, c, Enum.Material.Glass, 0.42, 0.16)
			for j = 1, 2 do
				table.insert(shards, cloneMesh("AuraShard", folder, j == 1 and c or c2, Enum.Material.Glass, 0.28, 0.2))
			end
		elseif k == 3 then
			wakeRing = cloneMesh("AuraWaveRing", folder, c, Enum.Material.Neon, 0.28, 0.08)
			outerRing = cloneMesh("AuraTorus", folder, c2, Enum.Material.Neon, 0.34, 0)
			shell = cloneMesh("AuraShell", folder, c, Enum.Material.ForceField, 0.68, 0)
			for j = 1, 4 do
				table.insert(shards, cloneMesh("AuraShard", folder, j % 2 == 0 and c2 or c, Enum.Material.Neon, 0.2, 0.1))
			end
		elseif k == 4 then
			crownRing = cloneMesh("AuraCrownRing", folder, c, Enum.Material.Metal, 0.14, 0.35)
			outerRing = cloneMesh("AuraTorus", folder, c2, Enum.Material.Neon, 0.24, 0)
			shell = cloneMesh("AuraShell", folder, c, Enum.Material.ForceField, 0.62, 0)
			for j = 1, 5 do
				table.insert(shards, cloneMesh("AuraShard", folder, j % 2 == 0 and c2 or c, Enum.Material.Neon, 0.14, 0.25))
			end
		elseif k == 5 then
			helix = cloneMesh("AuraHelix", folder, c, Enum.Material.Neon, 0.2, 0)
			wakeRing = cloneMesh("AuraWaveRing", folder, c2, Enum.Material.Neon, 0.26, 0)
			table.insert(bolts, cloneMesh("AuraBoltArc", folder, H("FFB129"), Enum.Material.Neon, 0.18, 0))
			shell = cloneMesh("AuraShell", folder, c, Enum.Material.ForceField, 0.56, 0)
			for j = 1, 5 do
				table.insert(shards, cloneMesh("AuraShard", folder, j % 2 == 0 and H("FFB129") or c, Enum.Material.Neon, 0.14, 0))
			end
		elseif k == 6 then
			helix = cloneMesh("AuraHelix", folder, c, Enum.Material.Neon, 0.18, 0)
			crownRing = cloneMesh("AuraCrownRing", folder, c2, Enum.Material.Neon, 0.18, 0.1)
			wakeRing = cloneMesh("AuraWaveRing", folder, c, Enum.Material.Glass, 0.24, 0.22)
			for j = 1, 2 do
				table.insert(bolts, cloneMesh("AuraBoltArc", folder, j == 1 and c2 or c, Enum.Material.Neon, 0.16, 0))
			end
			shell = cloneMesh("AuraShell", folder, c, Enum.Material.ForceField, 0.54, 0)
			for j = 1, 6 do
				table.insert(shards, cloneMesh("AuraShard", folder, j % 2 == 0 and c2 or c, Enum.Material.Neon, 0.12, 0.18))
			end
		elseif k == 7 then
			runeRing = cloneMesh("AuraRuneBand", folder, c, Enum.Material.Neon, 0.16, 0)
			outerRing = cloneMesh("AuraTorus", folder, c2, Enum.Material.ForceField, 0.22, 0)
			for j = 1, 2 do
				table.insert(bolts, cloneMesh("AuraBoltArc", folder, c2, Enum.Material.Neon, 0.16, 0))
			end
			shell = cloneMesh("AuraShell", folder, c, Enum.Material.ForceField, 0.44, 0)
			for j = 1, 6 do
				table.insert(shards, cloneMesh("AuraShard", folder, j % 2 == 0 and H("FF58B0") or c, Enum.Material.ForceField, 0.12, 0.15))
			end
		elseif k == 8 then
			crownRing = cloneMesh("AuraCrownRing", folder, c, Enum.Material.Neon, 0.14, 0.2)
			runeRing = cloneMesh("AuraRuneBand", folder, c2, Enum.Material.Neon, 0.18, 0)
			outerRing = cloneMesh("AuraTorus", folder, c, Enum.Material.Metal, 0.2, 0.4)
			helix = cloneMesh("AuraHelix", folder, c2, Enum.Material.Neon, 0.22, 0)
			table.insert(bolts, cloneMesh("AuraBoltArc", folder, c2, Enum.Material.Neon, 0.15, 0))
			shell = cloneMesh("AuraShell", folder, c, Enum.Material.ForceField, 0.52, 0)
			for j = 1, 6 do
				table.insert(shards, cloneMesh("AuraShard", folder, j % 2 == 0 and c2 or c, Enum.Material.Neon, 0.1, 0.25))
			end
		else
			-- Rank 9 Titan: full prismatic 3D gyroscope + helix + wave + rune + dual bolts + 8 shards
			crownRing = cloneMesh("AuraCrownRing", folder, c, Enum.Material.Neon, 0.12, 0)
			runeRing = cloneMesh("AuraRuneBand", folder, c2, Enum.Material.Neon, 0.14, 0)
			wakeRing = cloneMesh("AuraWaveRing", folder, c, Enum.Material.Neon, 0.2, 0)
			helix = cloneMesh("AuraHelix", folder, c2, Enum.Material.Neon, 0.18, 0)
			for j = 1, 2 do
				table.insert(bolts, cloneMesh("AuraBoltArc", folder, Color3.fromHSV(j * 0.45, 0.85, 1), Enum.Material.Neon, 0.14, 0))
			end
			shell = cloneMesh("AuraShell", folder, c, Enum.Material.ForceField, 0.48, 0)
			for j = 1, 8 do
				table.insert(shards, cloneMesh("AuraShard", folder, Color3.fromHSV(j / 8, 0.88, 1), Enum.Material.Neon, 0.1, 0.2))
			end
		end

		-- Hero species upgrades
		if (id == "leviathan" or id == "orca" or id == "blue_whale" or id == "great_white_shark") and not helix then
			helix = cloneMesh("AuraHelix", folder, c, Enum.Material.Neon, 0.22, 0)
		end
		if (id == "leviathan" or id == "great_white_shark") and #bolts == 0 then
			table.insert(bolts, cloneMesh("AuraBoltArc", folder, c2, Enum.Material.Neon, 0.16, 0))
		end
	end

	-- Soft 3D PointLight for Epic+ or mutated fish
	if k >= 3 or m then
		pointLight = Instance.new("PointLight")
		pointLight.Name = "AuraLight"
		pointLight.Color = c
		pointLight.Brightness = m and 1.4 or math.clamp(0.45 + k * 0.18, 0.6, 2.0)
		pointLight.Range = 8
		pointLight.Shadows = false
		pointLight.Parent = p
	end

	for _, o in { wakeRing, crownRing, runeRing, outerRing, helix, shell } do
		if o then table.insert(meshes, o) end
	end
	for _, o in bolts do if o then table.insert(meshes, o) end end
	for _, o in shards do if o then table.insert(meshes, o) end end

	r.fx = {
		tail = tail,
		burstAt = burstAt,
		bubbles = bubbles,
		burst = burst,
		light = pointLight,
		wakeRing = wakeRing,
		crownRing = crownRing,
		runeRing = runeRing,
		outerRing = outerRing,
		helix = helix,
		shell = shell,
		bolts = bolts,
		shards = shards,
		meshes = meshes,
		c = c,
		c2 = c2,
		hasMut = m ~= nil,
		id = m and m.Name or nil,
		active = false,
		lastLen = 0,
	}
end

local function place3D(r, t, len, enabled, low)
	local f = r.fx
	if not f or not r.body then return end
	local cf = r.body.CFrame
	local base = math.clamp(len, 1.8, 36)
	local k = r.rank
	local ph = r.phase or 0
	local pulse = 0.5 + 0.5 * math.sin(t * 2.5 + ph)
	local speed = (k >= 7 and 1.45) or (k >= 5 and 1.15) or 0.78

	if f.light then
		f.light.Enabled = enabled and not low
		if enabled and math.abs(f.lastLen - base) > 0.25 then
			f.lastLen = base
			f.light.Range = math.clamp(base * 1.9, 6, 28)
		end
	end

	-- Update Mutation 3D layers
	Layers.Update(r.layers, cf, t, len, enabled, low)

	if not enabled then
		for _, mesh in f.meshes do mesh.Transparency = 1 end
		return
	end

	local c1, c2 = f.c, f.c2
	if k == 9 and not f.hasMut then
		local h = (t * 0.24) % 1
		c1 = Color3.fromHSV(h, 0.9, 1)
		c2 = Color3.fromHSV((h + 0.35) % 1, 0.9, 1)
		if f.light then f.light.Color = c1 end
	end

	local radius = base * (0.95 + 0.045 * k) * (1 + 0.035 * pulse)

	if f.wakeRing then
		f.wakeRing.Size = V(radius * 1.02, base * (k == 1 and 0.04 or 0.12), radius * 1.02)
		f.wakeRing.CFrame = cf * CF(0, k == 1 and -base * 0.18 or -base * 0.04, 0) * ANG(0.08 * math.sin(t + ph), t * speed, 0.08 * math.cos(t + ph))
		f.wakeRing.Color = c1
		f.wakeRing.Transparency = k == 1 and 0.62 or (k == 2 and 0.4 or 0.24)
	end

	if f.outerRing then
		if low and k < 6 then
			f.outerRing.Transparency = 1
		else
			f.outerRing.Size = V(radius * 1.2, base * 0.065, radius * 1.2)
			f.outerRing.CFrame = cf * ANG(0.55, -t * speed * 1.15 + ph, 0.32 * math.sin(t * 0.9))
			f.outerRing.Color = c2
			f.outerRing.Transparency = 0.24
		end
	end

	if f.crownRing then
		f.crownRing.Size = V(radius * 1.06, base * 0.22, radius * 1.06)
		f.crownRing.CFrame = cf * CF(0, base * 0.04, 0) * ANG(0.28 * math.sin(t * 0.8 + ph), t * speed * 0.85, 0.22)
		f.crownRing.Color = c1
		f.crownRing.Transparency = 0.14
	end

	if f.runeRing then
		if low then
			f.runeRing.Transparency = 1
		else
			f.runeRing.Size = V(radius * 1.18, base * 0.16, radius * 1.18)
			f.runeRing.CFrame = cf * ANG(-0.42, -t * speed * 0.95 + ph, 0.26 * math.cos(t * 0.6))
			f.runeRing.Color = c2
			f.runeRing.Transparency = 0.16
		end
	end

	if f.helix then
		if low then
			f.helix.Transparency = 1
		else
			f.helix.Size = V(base * 1.18, base * 0.64, base * 0.64)
			f.helix.CFrame = cf * ANG(t * speed * 1.7 + ph, 0, 0)
			f.helix.Color = k == 9 and c2 or c1
			f.helix.Transparency = 0.2
		end
	end

	if f.shell then
		if low then
			f.shell.Transparency = 1
		else
			local sc = 1.08 + 0.05 * pulse
			f.shell.Size = V(base * sc, base * 0.48 * sc, base * 0.56 * sc)
			f.shell.CFrame = cf * ANG(0, t * 0.25, 0)
			f.shell.Color = c1:Lerp(c2, 0.25)
			f.shell.Transparency = k == 7 and 0.44 or math.clamp(0.72 - k * 0.028, 0.46, 0.68)
		end
	end

	for j, bolt in f.bolts do
		if not bolt then continue end
		if low then
			bolt.Transparency = 1
		else
			local snap = math.floor(t * 11) * 0.93 + j * 2.1
			bolt.Size = V(radius * 1.08, base * 0.52, radius * 1.08)
			bolt.CFrame = cf * ANG(math.sin(snap) * 0.52, snap, math.cos(snap) * 0.42)
			bolt.Color = k == 9 and Color3.fromHSV((t * 0.35 + j * 0.45) % 1, 0.9, 1) or (j % 2 == 0 and c2 or c1)
			bolt.Transparency = 0.14
		end
	end

	local nS = #f.shards
	for j, sh in f.shards do
		if not sh then continue end
		if low and j > 2 then
			sh.Transparency = 1
			continue
		end
		local ang = t * speed * 1.3 + ph + (2 * pi * j / nS)
		local rOrb = radius * (0.56 + 0.07 * math.sin(t * 2 + j))
		local yOff = math.sin(ang * 2 + j) * base * 0.24
		local sz = base * (0.075 + 0.01 * k) * (0.85 + 0.25 * math.sin(t * 3 + j))
		sh.Size = V(sz * 0.68, sz * 1.65, sz * 0.68)
		sh.CFrame = cf * CF(math.cos(ang) * rOrb, yOff, math.sin(ang) * rOrb) * ANG(t * 2.2 + j, ang, t * 1.2)
		sh.Color = k == 9 and Color3.fromHSV((t * 0.25 + j / nS) % 1, 0.88, 1) or (j % 2 == 0 and c2 or c1)
		sh.Transparency = 0.14
	end
end

function AuraController.Update(r, t, len, flip, mode, enabled)
	if enabled and not r.fx then effects(r) end
	local f = r.fx
	if not f then return end
	local low = Graphics.CurrentLevel == "Low"
	local side = flip and -1 or 1
	f.tail.Position = V(side * len * 0.38, 0, 0)
	f.bubbles.Enabled = enabled and not f.id
	if r.previous ~= mode then
		r.body:SetAttribute("State", mode)
		if mode == "Purchased" or mode == "Stolen" or (mode == "Idle" and (r.previous or (r.model:GetAttribute("TripEnd") and workspace:GetServerTimeNow() - r.model:GetAttribute("TripEnd") < 0.6))) then
			f.burstAt.Position = Vector3.zero
			f.burst:Emit(10)
			f.bubbles:Emit(8)
		end
	end
	f.active = enabled
	f.lastT = t
	f.lastLenArg = len
	f.low = low
	place3D(r, t, len, enabled, low)
end

-- Called every render frame right after Service.Place so 3D aura never lags behind fish motion
function AuraController.Sync(r, t, len)
	local f = r.fx
	if not f or not f.active then return end
	place3D(r, t, len, true, Graphics.CurrentLevel == "Low")
end

return AuraController
