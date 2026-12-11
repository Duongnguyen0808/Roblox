local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MutationConfig = require(script.Parent:WaitForChild("MutationConfig"))
local RarityConfig = require(script.Parent:WaitForChild("RarityConfig"))

local FishModelBuilder = {}

local function makeRigPart(model, name, size, color, mat, meshType, parentPart, c0, c1, partClass)
	local p = Instance.new(partClass or "Part")
	p.Name = name
	p.Anchored = false
	p.CanCollide = false
	p.Massless = true
	p.Size = size
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	if p:IsA("Part") then
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
	end
	p.Parent = model
	if meshType and p:IsA("Part") then
		local m = Instance.new("SpecialMesh")
		m.MeshType = meshType
		m.Parent = p
	end
	if parentPart then
		local m6d = Instance.new("Motor6D")
		m6d.Name = name .. "_Joint"
		m6d.Part0 = parentPart
		m6d.Part1 = p
		m6d.C0 = c0 or CFrame.new()
		m6d.C1 = c1 or CFrame.new()
		m6d.Parent = parentPart
	end
	return p
end

local function addTeethRow(model, parentPart, count, widthSpan, yOff, zOff, toothSize, flipDown)
	local rx = flipDown and math.rad(180) or 0
	for i = 1, count do
		local frac = (count == 1) and 0 or ((i - 1) / (count - 1) - 0.5) * 2
		makeRigPart(
			model,
			"Tooth_" .. (flipDown and "U" or "L") .. "_" .. i,
			toothSize,
			Color3.fromRGB(250, 252, 255),
			Enum.Material.SmoothPlastic,
			Enum.MeshType.Wedge,
			parentPart,
			CFrame.new(frac * widthSpan * 0.5, yOff, zOff) * CFrame.Angles(rx, 0, 0)
		)
	end
end

local function addMonsterEyes(model, parentPart, s, eyeX, eyeY, eyeZ, eyeSize, glowColor, isMonster)
	for _, side in ipairs({ -1, 1 }) do
		-- Dark angular brow/socket for expressive Roblox monster look
		makeRigPart(
			model,
			"Brow_" .. (side == -1 and "L" or "R"),
			Vector3.new(eyeSize * 1.25, eyeSize * 0.42, eyeSize * 1.15),
			Color3.fromRGB(16, 18, 28),
			Enum.Material.SmoothPlastic,
			nil,
			parentPart,
			CFrame.new(side * eyeX, eyeY + eyeSize * 0.52, eyeZ) * CFrame.Angles(0, 0, math.rad(side * -14))
		)
		local eye = makeRigPart(
			model,
			"Eye_" .. (side == -1 and "L" or "R"),
			Vector3.new(eyeSize, eyeSize, eyeSize),
			isMonster and glowColor or Color3.fromRGB(255, 255, 255),
			isMonster and Enum.Material.Neon or Enum.Material.SmoothPlastic,
			nil,
			parentPart,
			CFrame.new(side * eyeX, eyeY, eyeZ)
		)
		if not isMonster then
			makeRigPart(
				model,
				"Pupil_" .. (side == -1 and "L" or "R"),
				Vector3.new(eyeSize * 0.55, eyeSize * 0.55, eyeSize * 0.25),
				Color3.fromRGB(15, 18, 25),
				Enum.Material.SmoothPlastic,
				nil,
				eye,
				CFrame.new(0, 0, -eyeSize * 0.44)
			)
		end
	end
end

function FishModelBuilder.Build(species, mutationName, traitName, pos, scaleMul)
	local mut = MutationConfig.ByName[mutationName or "Normal"] or MutationConfig.List[1]
	local rarityInfo = RarityConfig.Tiers[species.Rarity] or RarityConfig.Tiers["Common"]
	local s = (species.Scale or 1) * (scaleMul or 1)
	if traitName == "Khổng Lồ" then
		s *= 1.25
	end

	local bodyColor = (mut.Name == "Normal") and species.Color or mut.Color
	local darkShade = Color3.new(bodyColor.R * 0.68, bodyColor.G * 0.68, bodyColor.B * 0.68)
	local bodyMat = (mut.Name == "Normal") and Enum.Material.SmoothPlastic or mut.Material
	if rarityInfo.Index >= 7 and mut.Name == "Normal" then
		bodyMat = Enum.Material.SmoothPlastic
	end
	local acc = species.Accent or rarityInfo.Color
	local style = species.Style or "Fish"

	-- Use real textured 3D Mesh from ReplicatedStorage.FishMeshes if available!
	local meshFolder = ReplicatedStorage:FindFirstChild("FishMeshes")
	local imported = meshFolder and meshFolder:FindFirstChild(species.Id)
	if imported then
		local model = Instance.new("Model")
		model.Name = "FishModel_" .. species.Id
		local clone = imported:Clone()
		clone.Parent = model

		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = false
				d.CanCollide = false
				d.Massless = true
				d.CastShadow = true
				if mut.Name ~= "Normal" then
					d.Color = d.Color:Lerp(mut.Color, 0.5)
				end
			end
		end

		local _, bSize = model:GetBoundingBox()
		local targetLen = (species.Scale or 1) * 2.2 * (scaleMul or 1)
		if traitName == "Khổng Lồ" then targetLen *= 1.25 end
		local maxAxis = math.max(bSize.X, bSize.Y, bSize.Z, 0.1)
		model:ScaleTo(targetLen / maxAxis)

		local root = clone:IsA("BasePart") and clone or clone:FindFirstChildWhichIsA("BasePart", true)
		if root then
			root.Name = "Root"
			root.Anchored = true
			model.PrimaryPart = root
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") and d ~= root then
					local wc = Instance.new("WeldConstraint")
					wc.Part0 = root
					wc.Part1 = d
					wc.Parent = root
				end
			end
			model:PivotTo(CFrame.new(pos))

			local light = Instance.new("PointLight")
			light.Color = (mut.Name ~= "Normal") and mut.Color or rarityInfo.Color
			light.Range = 9 * s
			light.Brightness = rarityInfo.Index >= 5 and 1.6 or 1.0
			light.Parent = root

			if rarityInfo.Index >= 3 or mut.Name ~= "Normal" then
				local hl = Instance.new("Highlight")
				hl.FillTransparency = 1
				hl.OutlineColor = (mut.Name ~= "Normal") and mut.Color or rarityInfo.Color
				hl.OutlineTransparency = 0.25
				hl.Parent = model
			end
		end

		model:SetAttribute("FishId", species.Id)
		model:SetAttribute("AnimProfile", "SmallFish")
		model:SetAttribute("FishState", "Swimming")
		model:SetAttribute("Mutation", mut.Name)
		return model
	end
	local isHighTier = rarityInfo.Index >= 4 -- Epic+
	local isMonster = rarityInfo.Index >= 5 or style == "Shark" or style == "Serpent" or style == "Octopus"

	local model = Instance.new("Model")
	model.Name = "FishModel_" .. species.Id

	-- Blocky, chunky stylized Roblox Root body
	local rootSize = Vector3.new(1.35 * s, 1.35 * s, 1.85 * s)
	if style == "Ray" then
		rootSize = Vector3.new(1.65 * s, 0.55 * s, 1.75 * s)
	elseif style == "Octopus" then
		rootSize = Vector3.new(1.55 * s, 1.75 * s, 1.55 * s)
	elseif species.Id == "ca_noc" then
		rootSize = Vector3.new(1.7 * s, 1.65 * s, 1.7 * s)
	elseif style == "Serpent" then
		rootSize = Vector3.new(1.45 * s, 1.3 * s, 1.75 * s)
	elseif style == "Shark" or style == "Whale" then
		rootSize = Vector3.new(1.5 * s, 1.45 * s, 2.0 * s)
	end

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Anchored = true
	root.CanCollide = false
	root.Massless = true
	root.Size = rootSize
	root.Color = bodyColor
	root.Material = bodyMat
	root.TopSurface = Enum.SurfaceType.Smooth
	root.BottomSurface = Enum.SurfaceType.Smooth
	root.Position = pos
	root.Parent = model
	model.PrimaryPart = root

	-- Layered dorsal armor / top plate for chunky Roblox silhouette
	makeRigPart(
		model,
		"TopArmor",
		Vector3.new(rootSize.X * 0.82, rootSize.Y * 0.28, rootSize.Z * 0.88),
		darkShade,
		bodyMat,
		nil,
		root,
		CFrame.new(0, rootSize.Y * 0.48, 0.05 * s)
	)

	-- Eyes (Hammerhead places eyes at hammer tips)
	if species.Id == "ca_map_dau_bua" then
		local hammer = makeRigPart(model, "HammerHead", Vector3.new(2.55 * s, 0.48 * s, 0.72 * s), bodyColor, bodyMat, nil, root, CFrame.new(0, 0.14 * s, -1.05 * s))
		addMonsterEyes(model, hammer, s, 1.18 * s, 0.05 * s, -0.15 * s, 0.34 * s, acc, true)
	else
		local eyeGlow = (species.Id == "leviathan") and Color3.fromRGB(255, 225, 45) or acc
		addMonsterEyes(model, root, s, rootSize.X * 0.48, rootSize.Y * 0.22, -rootSize.Z * 0.36, 0.32 * s, eyeGlow, isMonster)
	end

	-- Species & Style specific blocky monster features
	if species.Id == "ca_he" then
		for _, zOff in ipairs({ -0.45 * s, 0.08 * s, 0.6 * s }) do
			makeRigPart(model, "BlackMargin", Vector3.new(rootSize.X + 0.1 * s, rootSize.Y + 0.1 * s, 0.26 * s), Color3.fromRGB(20, 22, 26), Enum.Material.SmoothPlastic, nil, root, CFrame.new(0, 0, zOff))
			makeRigPart(model, "WhiteBand", Vector3.new(rootSize.X + 0.15 * s, rootSize.Y + 0.15 * s, 0.16 * s), Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, nil, root, CFrame.new(0, 0, zOff))
		end
	elseif species.Id == "ca_su_tu" then
		for spIdx = -2, 2 do
			makeRigPart(model, "LionSpine_" .. spIdx, Vector3.new(0.14 * s, 1.15 * s, 0.2 * s), Color3.fromRGB(255, 230, 195), Enum.Material.SmoothPlastic, nil, root, CFrame.new(0, 0.85 * s, spIdx * 0.28 * s) * CFrame.Angles(math.rad(-spIdx * 12), 0, 0), nil, "WedgePart")
		end
		for _, side in ipairs({ -1, 1 }) do
			for sp = 1, 3 do
				makeRigPart(model, "SideSpike_" .. side .. "_" .. sp, Vector3.new(0.85 * s, 0.14 * s, 0.14 * s), acc, Enum.Material.Neon, nil, root, CFrame.new(side * 0.85 * s, 0, -0.3 * s + sp * 0.28 * s) * CFrame.Angles(0, math.rad(side * -22), 0))
			end
		end
	elseif species.Id == "ca_noc" then
		for _, dir in ipairs({
			Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0),
			Vector3.new(0, 1, 0), Vector3.new(0, -1, 0),
			Vector3.new(0.7, 0.7, 0), Vector3.new(-0.7, 0.7, 0),
			Vector3.new(0.7, -0.7, 0), Vector3.new(-0.7, -0.7, 0),
		}) do
			makeRigPart(model, "PuffSpike", Vector3.new(0.18 * s, 0.55 * s, 0.18 * s), acc, Enum.Material.SmoothPlastic, nil, root, CFrame.lookAt(dir * (0.85 * s), dir * (1.8 * s)) * CFrame.Angles(math.rad(90), 0, 0), nil, "WedgePart")
		end
	elseif species.Id == "ca_kiem" or style == "Swordfish" then
		makeRigPart(model, "SwordBill", Vector3.new(0.22 * s, 0.18 * s, 1.85 * s), acc, isHighTier and Enum.Material.Neon or Enum.Material.SmoothPlastic, nil, root, CFrame.new(0, 0.05 * s, -1.45 * s))
		makeRigPart(model, "Belly", Vector3.new(rootSize.X * 0.85, 0.45 * s, rootSize.Z * 0.9), Color3.fromRGB(230, 240, 250), Enum.Material.SmoothPlastic, nil, root, CFrame.new(0, -0.48 * s, 0))
		if species.Id == "ca_barracuda" then
			local jaw = makeRigPart(model, "Jaw", Vector3.new(0.85 * s, 0.26 * s, 0.85 * s), darkShade, bodyMat, nil, root, CFrame.new(0, -0.38 * s, -0.65 * s))
			addTeethRow(model, jaw, 4, 0.65 * s, 0.18 * s, -0.25 * s, Vector3.new(0.1 * s, 0.22 * s, 0.12 * s), false)
		end
	elseif style == "Shark" then
		-- Snout & wide monster jaw with rows of sharp white teeth
		makeRigPart(model, "Snout", Vector3.new(rootSize.X * 0.86, 0.78 * s, 0.95 * s), bodyColor, bodyMat, nil, root, CFrame.new(0, 0.18 * s, -0.98 * s), nil, "WedgePart")
		makeRigPart(model, "Belly", Vector3.new(rootSize.X * 0.88, 0.52 * s, rootSize.Z * 0.92), Color3.fromRGB(244, 248, 252), Enum.Material.SmoothPlastic, nil, root, CFrame.new(0, -0.52 * s, 0))
		addTeethRow(model, root, 5, rootSize.X * 0.68, -0.22 * s, -1.05 * s, Vector3.new(0.12 * s, 0.26 * s, 0.14 * s), true)
		local jaw = makeRigPart(model, "Jaw", Vector3.new(rootSize.X * 0.78, 0.34 * s, 0.95 * s), Color3.fromRGB(232, 238, 245), Enum.Material.SmoothPlastic, nil, root, CFrame.new(0, -0.45 * s, -0.78 * s))
		addTeethRow(model, jaw, 5, rootSize.X * 0.62, 0.22 * s, -0.32 * s, Vector3.new(0.12 * s, 0.26 * s, 0.14 * s), false)
		-- Glowing neon gill slits for high-tier sharks
		for _, side in ipairs({ -1, 1 }) do
			for g = 1, 3 do
				makeRigPart(model, "Gill_" .. side .. "_" .. g, Vector3.new(0.08 * s, 0.45 * s, 0.08 * s), isHighTier and acc or Color3.fromRGB(28, 32, 42), isHighTier and Enum.Material.Neon or Enum.Material.SmoothPlastic, nil, root, CFrame.new(side * (rootSize.X * 0.5 + 0.02 * s), 0, -0.2 * s + g * 0.18 * s))
			end
		end
	elseif style == "Whale" then
		makeRigPart(model, "Rostrum", Vector3.new(rootSize.X * 0.92, 0.85 * s, 1.15 * s), bodyColor, bodyMat, nil, root, CFrame.new(0, 0.08 * s, -1.05 * s))
		if species.Id == "orca" then
			makeRigPart(model, "Belly", Vector3.new(rootSize.X * 0.9, 0.55 * s, rootSize.Z * 0.95), Color3.fromRGB(252, 252, 254), Enum.Material.SmoothPlastic, nil, root, CFrame.new(0, -0.52 * s, 0))
			for _, side in ipairs({ -1, 1 }) do
				makeRigPart(model, "EyePatch", Vector3.new(0.14 * s, 0.28 * s, 0.62 * s), Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, nil, root, CFrame.new(side * (rootSize.X * 0.5 + 0.02 * s), 0.22 * s, -0.22 * s))
			end
		else
			makeRigPart(model, "ThroatGrooves", Vector3.new(rootSize.X * 0.92, 0.58 * s, rootSize.Z * 1.05), Color3.fromRGB(185, 212, 238), Enum.Material.SmoothPlastic, nil, root, CFrame.new(0, -0.48 * s, -0.1 * s))
		end
	elseif style == "Serpent" then
		-- Fierce dragon/sea-monster head with wide toothy jaw + horns
		makeRigPart(model, "Snout", Vector3.new(rootSize.X * 0.88, 0.72 * s, 1.0 * s), bodyColor, bodyMat, nil, root, CFrame.new(0, 0.16 * s, -0.95 * s))
		addTeethRow(model, root, 5, rootSize.X * 0.72, -0.18 * s, -1.25 * s, Vector3.new(0.14 * s, 0.3 * s, 0.14 * s), true)
		local jaw = makeRigPart(model, "Jaw", Vector3.new(rootSize.X * 0.82, 0.34 * s, 1.0 * s), darkShade, bodyMat, nil, root, CFrame.new(0, -0.36 * s, -0.82 * s))
		addTeethRow(model, jaw, 5, rootSize.X * 0.68, 0.22 * s, -0.38 * s, Vector3.new(0.14 * s, 0.3 * s, 0.14 * s), false)

		if species.Id == "leviathan" or species.Id == "ran_bien" then
			-- Iconic flared monster horns/tentacles with glowing white/neon spots (like screenshot!)
			for _, side in ipairs({ -1, 1 }) do
				for hIdx = 1, 2 do
					local horn = makeRigPart(
						model,
						"MonsterCrest_" .. side .. "_" .. hIdx,
						Vector3.new(0.28 * s, 1.35 * s, 0.36 * s),
						bodyColor,
						bodyMat,
						nil,
						root,
						CFrame.new(side * (0.52 + hIdx * 0.22) * s, (0.65 - hIdx * 0.18) * s, 0.1 * s) * CFrame.Angles(math.rad(-35), math.rad(side * 15), math.rad(side * (22 + hIdx * 16)))
					)
					-- Glowing spots along the crest/tentacle like the blue Leviathan in the reference image
					for spot = -1, 1 do
						makeRigPart(model, "Spot", Vector3.new(0.32 * s, 0.18 * s, 0.18 * s), Color3.fromRGB(255, 255, 255), Enum.Material.Neon, nil, horn, CFrame.new(0, spot * 0.36 * s, 0))
					end
				end
			end
		end
	end

	if style == "Octopus" then
		-- Blocky monster beak/mouth & glowing crown plates
		makeRigPart(model, "MouthRing", Vector3.new(0.85 * s, 0.45 * s, 0.55 * s), Color3.fromRGB(35, 15, 55), Enum.Material.SmoothPlastic, nil, root, CFrame.new(0, -0.45 * s, -0.68 * s))
		addTeethRow(model, root, 4, 0.65 * s, -0.35 * s, -0.9 * s, Vector3.new(0.11 * s, 0.22 * s, 0.11 * s), true)
		if species.Id == "kraken" then
			for _, side in ipairs({ -1, 1 }) do
				local claw = makeRigPart(model, "AbyssCrest_" .. side, Vector3.new(0.35 * s, 1.2 * s, 0.4 * s), acc, Enum.Material.Neon, nil, root, CFrame.new(side * 0.85 * s, 0.75 * s, 0) * CFrame.Angles(0, 0, math.rad(side * -24)))
				makeRigPart(model, "PixelGlow", Vector3.new(0.4 * s, 0.25 * s, 0.25 * s), Color3.fromRGB(160, 255, 190), Enum.Material.Neon, nil, claw, CFrame.new(0, 0.3 * s, 0))
			end
		end
		for t = 1, 8 do
			local ang = (t / 8) * math.pi * 2
			local tent = makeRigPart(
				model,
				"Tentacle_" .. t,
				Vector3.new(0.38 * s, 1.55 * s, 0.38 * s),
				bodyColor,
				bodyMat,
				nil,
				root,
				CFrame.new(math.cos(ang) * 0.82 * s, -0.65 * s, math.sin(ang) * 0.82 * s) * CFrame.Angles(math.sin(ang) * 0.25, 0, -math.cos(ang) * 0.25),
				CFrame.new(0, 0.62 * s, 0)
			)
			-- Glowing suction spots along each tentacle
			for sp = 1, 3 do
				makeRigPart(model, "Sucker", Vector3.new(0.42 * s, 0.16 * s, 0.16 * s), acc, Enum.Material.Neon, nil, tent, CFrame.new(0, (0.5 - sp * 0.42) * s, 0))
			end
		end
	elseif style == "Ray" then
		local wL = makeRigPart(model, "Wing_L", Vector3.new(2.05 * s, 0.22 * s, 1.65 * s), bodyColor, bodyMat, nil, root, CFrame.new(-0.7 * s, 0, 0), CFrame.new(0.85 * s, 0, 0))
		local wR = makeRigPart(model, "Wing_R", Vector3.new(2.05 * s, 0.22 * s, 1.65 * s), bodyColor, bodyMat, nil, root, CFrame.new(0.7 * s, 0, 0), CFrame.new(-0.85 * s, 0, 0))
		makeRigPart(model, "WingTrim_L", Vector3.new(2.08 * s, 0.12 * s, 0.24 * s), acc, Enum.Material.Neon, nil, wL, CFrame.new(0, 0.08 * s, 0.72 * s))
		makeRigPart(model, "WingTrim_R", Vector3.new(2.08 * s, 0.12 * s, 0.24 * s), acc, Enum.Material.Neon, nil, wR, CFrame.new(0, 0.08 * s, 0.72 * s))
		for _, side in ipairs({ -1, 1 }) do
			makeRigPart(model, "CephalicLobe", Vector3.new(0.22 * s, 0.2 * s, 0.65 * s), acc, Enum.Material.Neon, nil, root, CFrame.new(side * 0.48 * s, -0.05 * s, -1.05 * s))
		end
		makeRigPart(model, "Tail", Vector3.new(0.18 * s, 0.18 * s, 2.2 * s), acc, Enum.Material.Neon, nil, root, CFrame.new(0, 0, 0.95 * s), CFrame.new(0, 0, -0.95 * s))
	else
		local segCount = (species.Id == "leviathan") and 6 or (style == "Serpent" and 4 or 2)
		local prev = root
		for seg = 1, segCount do
			local taper = 1 - (seg / (segCount + 1)) * 0.55
			local segPart = makeRigPart(
				model,
				"Spine_" .. seg,
				Vector3.new(1.15 * s * taper, 1.2 * s * taper, 1.2 * s),
				(seg % 2 == 0 and isHighTier) and darkShade or bodyColor,
				bodyMat,
				nil,
				prev,
				CFrame.new(0, 0, 0.78 * s),
				CFrame.new(0, 0, -0.5 * s)
			)
			if isHighTier or style == "Serpent" then
				local spikeColor = (species.Id == "leviathan") and Color3.fromRGB(145, 70, 255) or acc
				makeRigPart(
					model,
					"EnergyVein_" .. seg,
					Vector3.new(0.24 * s, 0.72 * s * taper, 0.68 * s),
					spikeColor,
					Enum.Material.Neon,
					nil,
					segPart,
					CFrame.new(0, 0.72 * s * taper, 0),
					nil,
					"WedgePart"
				)
			end
			prev = segPart
		end

		local tailSize = (style == "Whale") and Vector3.new(2.3 * s, 0.26 * s, 1.25 * s) or Vector3.new(0.26 * s, 1.65 * s, 1.25 * s)
		makeRigPart(model, "Tail", tailSize, acc, isHighTier and Enum.Material.Neon or bodyMat, nil, prev, CFrame.new(0, 0, 0.58 * s), CFrame.new(0, 0, -0.58 * s), "WedgePart")

		local dorsalH = (species.Id == "orca") and 1.55 * s or ((species.Id == "ca_voi_xanh") and 0.45 * s or 1.05 * s)
		local dorsalZ = (species.Id == "ca_voi_xanh") and 0.6 * s or 0.1 * s
		makeRigPart(model, "Dorsal", Vector3.new(0.22 * s, dorsalH, 1.05 * s), acc, isHighTier and Enum.Material.Neon or bodyMat, nil, (species.Id == "ca_voi_xanh") and prev or root, CFrame.new(0, 0.85 * s, dorsalZ), nil, "WedgePart")

		-- Angular blocky pectoral fins with optional neon trim
		local finMat = isHighTier and Enum.Material.Neon or bodyMat
		makeRigPart(model, "Fin_L", Vector3.new(1.05 * s, 0.2 * s, 0.75 * s), acc, finMat, nil, root, CFrame.new(-0.68 * s, -0.2 * s, 0.1 * s) * CFrame.Angles(0, math.rad(18), math.rad(-15)), CFrame.new(0.4 * s, 0, 0))
		makeRigPart(model, "Fin_R", Vector3.new(1.05 * s, 0.2 * s, 0.75 * s), acc, finMat, nil, root, CFrame.new(0.68 * s, -0.2 * s, 0.1 * s) * CFrame.Angles(0, math.rad(-18), math.rad(15)), CFrame.new(-0.4 * s, 0, 0))
	end

	local light = Instance.new("PointLight")
	light.Color = (mut.Name ~= "Normal") and mut.Color or rarityInfo.Color
	light.Range = 9 * s
	light.Brightness = rarityInfo.Index >= 5 and 1.8 or 1.0
	light.Parent = root

	if rarityInfo.Index >= 3 or mut.Name ~= "Normal" then
		local hl = Instance.new("Highlight")
		hl.FillTransparency = 1
		hl.OutlineColor = (mut.Name ~= "Normal") and mut.Color or rarityInfo.Color
		hl.OutlineTransparency = 0.2
		hl.Parent = model
	end

	if rarityInfo.Index >= 4 or mut.Name ~= "Normal" then
		local em = Instance.new("ParticleEmitter")
		em.Name = "MutationVFX"
		em.Rate = rarityInfo.Index >= 6 and 12 or 6
		em.Lifetime = NumberRange.new(0.7, 1.2)
		em.Speed = NumberRange.new(1.2, 2.8)
		em.Size = NumberSequence.new(0.24 * s, 0.04)
		em.Color = ColorSequence.new((mut.Name ~= "Normal") and mut.Color or rarityInfo.Color, Color3.fromRGB(255, 255, 255))
		em.Parent = root
	end

	local styleToProfile = {
		Fish = "SmallFish", Puffer = "SmallFish", Swordfish = "LargeFish",
		Ray = "Ray", Octopus = "Octopus", Shark = "Shark", Whale = "Whale", Serpent = "SeaSerpent",
	}
	model:SetAttribute("FishId", species.Id)
	model:SetAttribute("AnimProfile", styleToProfile[style] or "SmallFish")
	model:SetAttribute("FishState", "Swimming")
	model:SetAttribute("Mutation", mut.Name)

	return model
end

return FishModelBuilder
