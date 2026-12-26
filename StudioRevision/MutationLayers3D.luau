-- Upgraded 3D Volumetric Mutation Aura Layers
local C = require(game.ReplicatedStorage.Modules.Config.MutationConfig)
local Assets = game:GetService("ReplicatedStorage"):WaitForChild("Assets"):WaitForChild("AuraMeshes")
local V, H, CF, ANG, pi = Vector3.new, Color3.fromHex, CFrame.new, CFrame.Angles, math.pi

local L = {}

-- Palette, secondary, sprite, spinSpeed, riseForce, tilt, meshStyle, shardCount
local styles = {
	Golden  = { "FFB51A", "FFF59E", "sparkles_main", 1.35,  1.5, 0.22, "crown",  6, Enum.Material.Metal,       0.12 },
	Diamond = { "48D2FF", "E8FFFF", "sparkles_main", -1.15, 0.8, 0.52, "rune",   6, Enum.Material.Glass,       0.22 },
	Toxic   = { "58FF38", "DBFF38", "bubble_main",   1.10,  4.0, 0.28, "wave",   5, Enum.Material.Neon,        0.18 },
	Frozen  = { "66DAFF", "FFFFFF", "sparkles_main", -0.85,-3.0, 0.44, "crown",  6, Enum.Material.Ice,         0.20 },
	Magma   = { "FF3B12", "FFD42B", "fire_main",     1.80,  6.0, 0.32, "helix",  6, Enum.Material.Neon,        0.14 },
	Shadow  = { "7B2CF5", "FF4DA6", "smoke_main",    -1.25,-0.5, 0.68, "rune",   6, Enum.Material.ForceField,  0.10 },
	Rainbow = { "FF4785", "66FAFF", "sparkles_main", 1.45,  2.0, 0.38, "helix",  8, Enum.Material.Neon,        0.16 },
	Cosmic  = { "7830FF", "FF98FF", "sparkles_main", 1.15,  0.4, 0.62, "saturn", 6, Enum.Material.ForceField,  0.18 },
	Abyssal = { "3B22BF", "1CFADC", "smoke_main",    -1.75,-1.5, 0.55, "void",   6, Enum.Material.ForceField,  0.14 },
	Tsunami = { "0A84FF", "84FFFF", "bubble_main",   1.65,  2.8, 0.20, "tsunami",6, Enum.Material.Glass,       0.26 },
	Aurora  = { "2AFFC4", "C06BFF", "sparkles_main", 1.05,  3.2, 0.48, "helix",  5, Enum.Material.ForceField,  0.22 },
}

local function makeMesh(name, parent, color, mat, trans, reflect)
	local src = Assets:FindFirstChild(name)
	if not src then return nil end
	local p = src:Clone()
	p.Name = "M3D_" .. name
	p.Color = color
	p.Material = mat or Enum.Material.Neon
	p.Transparency = trans or 0.2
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

local function makeSubtleEmitter(parent, tex, color1, color2, rate, accelY)
	local at = Instance.new("Attachment")
	at.Name = "MutSparkAt"
	at.Parent = parent
	local e = Instance.new("ParticleEmitter")
	e.Name = "MutAccent"
	e.Texture = "rbxasset://textures/particles/" .. tex .. ".dds"
	e.Color = ColorSequence.new(color1, color2)
	e.LightEmission = tex == "smoke_main" and 0.25 or 0.72
	e.Rate = rate
	e.Speed = NumberRange.new(0.4, 1.4)
	e.Lifetime = NumberRange.new(0.45, 0.95)
	e.Rotation = NumberRange.new(-180, 180)
	e.RotSpeed = NumberRange.new(-70, 70)
	e.Acceleration = V(0, accelY, 0)
	e.SpreadAngle = Vector2.new(80, 80)
	e.Transparency = NumberSequence.new(0.25, 1)
	e.LockedToPart = false
	e.VelocityInheritance = 0
	e.Enabled = false
	e.Parent = at
	return e, at
end

function L.Create(r)
	local layers = {}
	local items = C.Resolve(r.model:GetAttribute("Mutation")).Items
	if #items == 0 then return layers end

	local folder = r.rig:FindFirstChild("Aura3D")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Aura3D"
		folder.Parent = r.rig
	end

	for i, m in items do
		local s = styles[m.Name]
		if not s then continue end
		local c1, c2 = H(s[1]), H(s[2])
		local mat, baseTrans = s[9], s[10]
		local style = s[7]
		local premium = C.Chance[m.Name] ~= nil
		local power = premium and math.clamp(0.88 + m.Multiplier * 0.035, 1.0, 1.42) or 0.72

		local meshes = {}
		local ringA, ringB, helix, bolt, shell

		if style == "crown" then
			ringA = makeMesh("AuraCrownRing", folder, c1, mat == Enum.Material.Metal and Enum.Material.Metal or Enum.Material.Neon, baseTrans, mat == Enum.Material.Metal and 0.35 or 0.05)
			ringB = makeMesh("AuraTorus", folder, c2, Enum.Material.Neon, 0.28, 0)
		elseif style == "rune" then
			ringA = makeMesh("AuraRuneBand", folder, c1, Enum.Material.Neon, baseTrans, 0.1)
			ringB = makeMesh("AuraTorus", folder, c2, mat, 0.32, mat == Enum.Material.Glass and 0.28 or 0)
		elseif style == "wave" then
			ringA = makeMesh("AuraWaveRing", folder, c1, Enum.Material.Neon, baseTrans, 0.1)
			ringB = makeMesh("AuraTorus", folder, c2, Enum.Material.Glass, 0.32, 0.12)
		elseif style == "helix" then
			helix = makeMesh("AuraHelix", folder, c1, Enum.Material.Neon, 0.22, 0.05)
			ringA = makeMesh("AuraWaveRing", folder, c2, mat == Enum.Material.ForceField and Enum.Material.ForceField or Enum.Material.Neon, 0.32, 0.1)
			if m.Name == "Magma" or m.Name == "Rainbow" then
				bolt = makeMesh("AuraBoltArc", folder, c2, Enum.Material.Neon, 0.18, 0)
			end
		elseif style == "saturn" then
			ringA = makeMesh("AuraTorus", folder, c1, Enum.Material.Neon, 0.16, 0)
			ringB = makeMesh("AuraRuneBand", folder, c2, Enum.Material.Neon, 0.26, 0)
			helix = makeMesh("AuraHelix", folder, c1:Lerp(c2, 0.4), Enum.Material.ForceField, 0.3, 0)
		elseif style == "void" then
			ringA = makeMesh("AuraRuneBand", folder, c1, Enum.Material.Neon, 0.18, 0)
			helix = makeMesh("AuraHelix", folder, c2, Enum.Material.ForceField, 0.28, 0)
			bolt = makeMesh("AuraBoltArc", folder, c2, Enum.Material.Neon, 0.22, 0)
		elseif style == "tsunami" then
			ringA = makeMesh("AuraWaveRing", folder, c1, Enum.Material.Glass, 0.22, 0.25)
			ringB = makeMesh("AuraWaveRing", folder, c2, Enum.Material.Neon, 0.34, 0.1)
			helix = makeMesh("AuraHelix", folder, c2, Enum.Material.Neon, 0.36, 0)
		end

		shell = makeMesh("AuraShell", folder, c1:Lerp(c2, 0.25), Enum.Material.ForceField, m.Name == "Shadow" and 0.42 or 0.56, 0)
		if m.Name == "Diamond" or m.Name == "Frozen" then
			shell.Material = Enum.Material.Glass
			shell.Transparency = 0.78
			shell.Reflectance = 0.35
		end

		local shards = {}
		local shardCount = s[8]
		for j = 1, shardCount do
			local sh = makeMesh("AuraShard", folder, j % 2 == 0 and c2 or c1, mat, 0.14, mat == Enum.Material.Metal and 0.4 or 0.15)
			table.insert(shards, sh)
		end

		local em, at = makeSubtleEmitter(r.body, s[3], c1, c2, premium and 6 or 3, math.abs(s[5]) * 0.45 + 1.2)
		for _, obj in { ringA, ringB, helix, bolt, shell } do
			if obj then table.insert(meshes, obj) end
		end
		for _, sh in shards do
			if sh then table.insert(meshes, sh) end
		end

		table.insert(layers, {
			id = m.Name,
			s = s,
			c1 = c1,
			c2 = c2,
			power = power,
			premium = premium,
			ringA = ringA,
			ringB = ringB,
			helix = helix,
			bolt = bolt,
			shell = shell,
			shards = shards,
			meshes = meshes,
			em = em,
			at = at,
			layerIdx = i,
		})
	end
	return layers
end

function L.Update(layers, bodyCF, t, len, on, low)
	if not layers or #layers == 0 then return end
	local base = math.clamp(len, 2.2, 34)
	for _, v in layers do
		for _, mesh in v.meshes do
			local hide = (not on) or (low and (mesh == v.shell or mesh == v.helix or mesh == v.bolt))
			mesh.Transparency = hide and 1 or mesh:GetAttribute("TargetT") or mesh.Transparency
		end
		if v.em then v.em.Enabled = on and not low end
		if not on then
			if v.em then v.em:Clear() end
			continue
		end

		local s = v.s
		local idx = v.layerIdx
		local u = t * s[4] + idx * 2.094
		local pulse = 0.5 + 0.5 * math.sin(t * 2.8 + idx)
		local p = v.power
		local radius = base * (v.premium and 1.18 or 0.98) * (1 + 0.14 * (idx - 1)) * (1 + 0.045 * pulse)

		-- Dynamic Rainbow / Aurora chromatic cycling
		local c1, c2 = v.c1, v.c2
		if v.id == "Rainbow" then
			local h = (t * 0.25 + idx * 0.15) % 1
			c1 = Color3.fromHSV(h, 0.92, 1)
			c2 = Color3.fromHSV((h + 0.35) % 1, 0.9, 1)
			if v.em then v.em.Color = ColorSequence.new(c1, c2) end
		elseif v.id == "Aurora" then
			local h = 0.48 + 0.16 * math.sin(t * 1.1)
			c1 = Color3.fromHSV(h, 0.85, 1)
			c2 = Color3.fromHSV((h + 0.26) % 1, 0.85, 1)
		end

		local function show(mesh, targetT, col)
			if not mesh then return end
			mesh.Transparency = targetT
			if col then mesh.Color = col end
		end

		if v.ringA then
			local tilt = s[6]
			v.ringA.Size = V(radius * 1.06, base * 0.14 * p, radius * 1.06)
			v.ringA.CFrame = bodyCF * CF(0, -base * 0.04 * (idx - 1), 0) * ANG(tilt * math.sin(t * 0.7 + idx), u * 0.8, tilt * 0.65)
			show(v.ringA, v.id == "Tsunami" and 0.22 or 0.18, c1)
		end

		if v.ringB and not low then
			local tilt = -s[6] * 1.15
			v.ringB.Size = V(radius * 1.24, base * 0.085 * p, radius * 1.24)
			v.ringB.CFrame = bodyCF * ANG(tilt, -u * 1.05, 0.28 * math.cos(t * 0.8))
			show(v.ringB, v.id == "Tsunami" and 0.32 or 0.28, c2)
		elseif v.ringB then
			v.ringB.Transparency = 1
		end

		if v.helix and not low then
			v.helix.Size = V(base * 1.18, base * 0.68 * p, base * 0.68 * p)
			v.helix.CFrame = bodyCF * ANG(u * 1.65, 0, 0)
			show(v.helix, v.id == "Tsunami" and 0.34 or 0.24, c1)
		elseif v.helix then
			v.helix.Transparency = 1
		end

		if v.bolt and not low then
			local snap = math.floor(t * 10) * 1.17
			v.bolt.Size = V(radius * 1.08, base * 0.56 * p, radius * 1.08)
			v.bolt.CFrame = bodyCF * ANG(math.sin(snap) * 0.55, snap, math.cos(snap) * 0.45)
			show(v.bolt, 0.16, c2)
		elseif v.bolt then
			v.bolt.Transparency = 1
		end

		if v.shell and not low then
			local sc = 1.08 + 0.06 * pulse + 0.08 * (idx - 1)
			v.shell.Size = V(base * sc, base * 0.52 * sc, base * 0.58 * sc)
			v.shell.CFrame = bodyCF * ANG(0, t * 0.25, 0)
			show(v.shell, (v.id == "Diamond" or v.id == "Frozen") and 0.78 or 0.56, c1:Lerp(c2, 0.3))
		elseif v.shell then
			v.shell.Transparency = 1
		end

		local nShards = #v.shards
		for j, sh in v.shards do
			if not sh then continue end
			if low and j > 2 then
				sh.Transparency = 1
				continue
			end
			local ang = u * 1.25 + (2 * pi * j / nShards)
			local orbitR = radius * (0.58 + 0.08 * math.sin(t * 2.1 + j))
			local yOff = math.sin(ang * 2 + j) * base * 0.26 * p
			if v.id == "Magma" or v.id == "Toxic" then
				yOff = ((t * 0.55 + j / nShards) % 1 - 0.5) * base * 0.65
			end
			local sz = base * (v.premium and 0.12 or 0.085) * (0.8 + 0.35 * math.abs(math.sin(t * 3 + j)))
			sh.Size = V(sz * 0.72, sz * 1.75, sz * 0.72)
			sh.CFrame = bodyCF * CF(math.cos(ang) * orbitR, yOff, math.sin(ang) * orbitR) * ANG(t * 2.4 + j, ang, t * 1.3)
			local sc = (v.id == "Rainbow") and Color3.fromHSV(((t * 0.25) + j / nShards) % 1, 0.9, 1) or (j % 2 == 0 and c2 or c1)
			sh.Color = sc
			sh.Transparency = 0.14
		end

		if v.at and v.em and (not v.lastLen or math.abs(v.lastLen - base) > 0.15) then
			v.lastLen = base
			v.em.Size = NumberSequence.new(math.min(0.62, base * 0.055 * p), 0.02)
			v.em.Speed = NumberRange.new(base * 0.12, base * 0.28)
		end
	end
end

return L
