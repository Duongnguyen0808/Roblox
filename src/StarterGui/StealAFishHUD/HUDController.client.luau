local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local gui = script.Parent
local topBar = gui:WaitForChild("TopBar")
local cashLbl = topBar:WaitForChild("CashLbl")
local incLbl = topBar:WaitForChild("IncomeLbl")
local fishCntLbl = topBar:WaitForChild("FishCountLbl")
local rebLbl = topBar:WaitForChild("RebirthLbl")
local toast = gui:WaitForChild("Toast")
local eventBanner = gui:WaitForChild("EventBanner")

local menuBar = gui:WaitForChild("MenuBar")
local backdrop = gui:WaitForChild("ModalBackdrop")
local modal = gui:WaitForChild("Modal")
local mTitle = modal:WaitForChild("Title")
local scroll = modal:WaitForChild("Content")
local previewBox = modal:WaitForChild("PreviewBox")
local vp = previewBox:WaitForChild("FishViewport")
local pvLbl = previewBox:WaitForChild("Info")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local BaseConfig = require(Modules:WaitForChild("BaseConfig"))
local FishConfig = require(Modules:WaitForChild("FishConfig"))
local RarityConfig = require(Modules:WaitForChild("RarityConfig"))
local GearConfig = require(Modules:WaitForChild("GearConfig"))
local RebirthConfig = require(Modules:WaitForChild("RebirthConfig"))
local FishModelBuilder = require(Modules:WaitForChild("FishModelBuilder"))
local GraphicsSettings = require(Modules:WaitForChild("GraphicsSettings"))

local remotes = ReplicatedStorage:WaitForChild("FishRemotes")
local gameEvent = remotes:WaitForChild("GameEvent")
local actionRemote = remotes:WaitForChild("PlayerAction")
local getDataFunc = remotes:WaitForChild("GetPlayerData")

-- Color Palette (Balanced Deep Ocean Slate)
local THEME = {
	CardBg = Color3.fromRGB(23, 34, 52),
	CardHover = Color3.fromRGB(30, 44, 68),
	CardBorder = Color3.fromRGB(54, 78, 114),
	SubCardBg = Color3.fromRGB(17, 26, 42),
	TextMain = Color3.fromRGB(240, 246, 255),
	TextMuted = Color3.fromRGB(152, 170, 196),
	Emerald = Color3.fromRGB(42, 188, 128),
	EmeraldHover = Color3.fromRGB(54, 212, 146),
	Gold = Color3.fromRGB(245, 184, 61),
	Sky = Color3.fromRGB(72, 162, 240),
	SkyHover = Color3.fromRGB(92, 178, 252),
	Violet = Color3.fromRGB(150, 92, 238),
	VioletHover = Color3.fromRGB(170, 114, 252),
	Coral = Color3.fromRGB(214, 72, 86),
	CoralHover = Color3.fromRGB(232, 92, 106),
	LockedBg = Color3.fromRGB(48, 58, 76),
	LockedText = Color3.fromRGB(148, 162, 184),
}

local function formatNumber(n)
	local num = math.floor(tonumber(n) or 0)
	local sign = ""
	if num < 0 then
		sign = "-"
		num = -num
	end
	local s = tostring(num)
	local formatted = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if string.sub(formatted, 1, 1) == "," then
		formatted = string.sub(formatted, 2)
	end
	return sign .. formatted
end

local function ensureScale(guiObj)
	local sc = guiObj:FindFirstChildOfClass("UIScale")
	if not sc then
		sc = Instance.new("UIScale")
		sc.Scale = 1
		sc.Parent = guiObj
	end
	return sc
end

local function bindButtonFeedback(btn, baseCol, hoverCol, isLockedFn)
	local sc = ensureScale(btn)
	local hovering = false
	btn.MouseEnter:Connect(function()
		hovering = true
		if isLockedFn and isLockedFn() then return end
		TweenService:Create(sc, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.03 }):Play()
		if hoverCol then
			TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = hoverCol }):Play()
		end
	end)
	btn.MouseLeave:Connect(function()
		hovering = false
		TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		if baseCol and (not isLockedFn or not isLockedFn()) then
			TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundColor3 = baseCol }):Play()
		end
	end)
	btn.MouseButton1Down:Connect(function()
		if isLockedFn and isLockedFn() then return end
		TweenService:Create(sc, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.96 }):Play()
	end)
	btn.MouseButton1Up:Connect(function()
		if isLockedFn and isLockedFn() then return end
		TweenService:Create(sc, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = hovering and 1.03 or 1 }):Play()
	end)
end

-- Responsive scaling for MenuBar on compact mobile screens
local menuScale = ensureScale(menuBar)
local function updateResponsiveHUD()
	local cam = Workspace.CurrentCamera
	if not cam then return end
	local vpSize = cam.ViewportSize
	if vpSize.Y > 0 and vpSize.Y < 500 then
		menuScale.Scale = math.clamp(vpSize.Y / 510, 0.72, 1)
	else
		menuScale.Scale = 1
	end
end
if Workspace.CurrentCamera then
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveHUD)
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	if Workspace.CurrentCamera then
		Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveHUD)
		updateResponsiveHUD()
	end
end)
updateResponsiveHUD()

-- Bind MenuBar & CloseBtn hover/press animations
local menuBaseColors = {
	ShopBtn = { Color3.fromRGB(24, 42, 68), Color3.fromRGB(34, 60, 96) },
	RebirthBtn = { Color3.fromRGB(40, 26, 64), Color3.fromRGB(58, 38, 92) },
	IndexBtn = { Color3.fromRGB(19, 46, 40), Color3.fromRGB(28, 68, 58) },
	LbBtn = { Color3.fromRGB(50, 38, 20), Color3.fromRGB(72, 54, 28) },
	GfxBtn = { Color3.fromRGB(25, 34, 48), Color3.fromRGB(36, 49, 68) },
}
for name, cols in pairs(menuBaseColors) do
	local btn = menuBar:FindFirstChild(name)
	if btn then
		bindButtonFeedback(btn, cols[1], cols[2])
	end
end
bindButtonFeedback(modal.CloseBtn, Color3.fromRGB(195, 62, 76), THEME.CoralHover)

-- ShieldGate Collision (Owner passes freely, Intruders blocked)
RunService.RenderStepped:Connect(function()
	local world = Workspace:FindFirstChild("StealAFishWorld")
	local bases = world and world:FindFirstChild("Bases")
	if not bases then return end
	for _, base in ipairs(bases:GetChildren()) do
		local gate = base:FindFirstChild("ShieldGate")
		if gate and gate:IsA("BasePart") then
			local isOwner = (base:GetAttribute("OwnerUserId") == player.UserId)
			local active = (gate:GetAttribute("Active") == true)
			gate.CanCollide = (active and not isOwner)
		end
	end
end)

local toastToken = 0
local function showToast(msg, rgb)
	toastToken += 1
	local my = toastToken
	local accent = rgb and Color3.fromRGB(rgb[1], rgb[2], rgb[3]) or THEME.Sky
	toast.Text = tostring(msg)
	toast.BackgroundColor3 = Color3.fromRGB(16, 24, 38)
	local stroke = toast:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = accent
		stroke.Transparency = 0.1
	end
	toast.Position = UDim2.new(0.5, 0, 0, 50)
	toast.BackgroundTransparency = 1
	toast.TextTransparency = 1
	toast.Visible = true
	TweenService:Create(toast, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0, 60),
		BackgroundTransparency = 0.08,
		TextTransparency = 0,
	}):Play()
	task.delay(2.6, function()
		if my ~= toastToken then return end
		local tw = TweenService:Create(toast, TweenInfo.new(0.32), {
			BackgroundTransparency = 1,
			TextTransparency = 1,
		})
		if stroke then
			TweenService:Create(stroke, TweenInfo.new(0.32), { Transparency = 1 }):Play()
		end
		tw:Play()
		tw.Completed:Connect(function()
			if my == toastToken then toast.Visible = false end
		end)
	end)
end

local ls = player:WaitForChild("leaderstats", 10)
if ls then
	local cash = ls:WaitForChild("Cash")
	local inc = ls:WaitForChild("Income")
	local reb = ls:WaitForChild("Rebirths")
	local function refresh()
		cashLbl.Text = "$" .. formatNumber(cash.Value)
		incLbl.Text = "+" .. formatNumber(inc.Value) .. "$/s"
		rebLbl.Text = "Rebirth: " .. tostring(reb.Value)

		local attrMax = player:GetAttribute("MaxSlots")
		local maxSlots = (type(attrMax) == "number" and attrMax > 0) and attrMax or BaseConfig.GetMaxSlots(reb.Value)

		local attrCount = player:GetAttribute("FishCount")
		local count = 0
		if type(attrCount) == "number" then
			count = attrCount
		else
			local base = Workspace:FindFirstChild("StealAFishWorld") and Workspace.StealAFishWorld.Bases:FindFirstChild("Base_" .. tostring(player:GetAttribute("BaseId")))
			if base then
				for _, t in ipairs(base.Tanks:GetChildren()) do
					if t:FindFirstChild("TankFishVisual") then count += 1 end
				end
			end
		end
		fishCntLbl.Text = string.format("Cá: %d/%d", count, maxSlots)
	end
	cash.Changed:Connect(refresh)
	inc.Changed:Connect(refresh)
	reb.Changed:Connect(refresh)
	player:GetAttributeChangedSignal("BaseId"):Connect(refresh)
	player:GetAttributeChangedSignal("FishCount"):Connect(refresh)
	player:GetAttributeChangedSignal("MaxSlots"):Connect(refresh)
	refresh()
end

-- ViewportFrame 3D Fish Preview Rotation
local previewModel = nil
local vpCam = Instance.new("Camera")
vp.CurrentCamera = vpCam
vpCam.Parent = vp

RunService.RenderStepped:Connect(function(dt)
	if modal.Visible and previewBox.Visible and previewModel and previewModel.PrimaryPart then
		previewModel:PivotTo(previewModel:GetPivot() * CFrame.Angles(0, dt * 1.1, 0))
	end
end)

local function showFishInViewport(species, rec)
	if previewModel then previewModel:Destroy() previewModel = nil end
	for _, ch in ipairs(previewBox:GetChildren()) do
		if ch.Name == "FishIconPreview" then ch:Destroy() end
	end
	local rInfo = RarityConfig.Tiers[species.Rarity] or RarityConfig.Tiers["Common"]
	local mutName = rec and (rec.BestMutation or "Normal") or "Normal"
	local imgId = FishConfig.Images and FishConfig.Images[species.Id]
	if imgId then
		vp.Visible = false
		local img = Instance.new("ImageLabel")
		img.Name = "FishIconPreview"
		img.Position = vp.Position
		img.Size = vp.Size
		img.BackgroundColor3 = Color3.fromRGB(11, 18, 30)
		img.BackgroundTransparency = 0.15
		img.ScaleType = Enum.ScaleType.Fit
		img.Image = imgId
		img.ImageColor3 = rec and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(14, 18, 28)
		img.Parent = previewBox
		Instance.new("UICorner", img).CornerRadius = UDim.new(0, 8)
	else
		vp.Visible = true
		previewModel = FishModelBuilder.Build(species, mutName, "None", Vector3.zero, 0.72)
		previewModel.Parent = vp
		local dist = math.max(3.0, (species.Scale or 1) * 2.2)
		vpCam.CFrame = CFrame.lookAt(Vector3.new(dist * 0.85, dist * 0.3, -dist * 0.58), Vector3.zero)
	end

	if rec then
		vp.Ambient = Color3.fromRGB(175, 195, 220)
		vp.LightColor = Color3.fromRGB(255, 255, 255)
		vp.ImageColor3 = Color3.fromRGB(255, 255, 255)
		pvLbl.TextColor3 = rInfo.Color
		pvLbl.Text = string.format("%s\n[%s] • %s\nThu nhập: +%s$/s\nGiá gốc: $%s",
			species.Name, species.Rarity, mutName, formatNumber(rec.BestIncome or species.Income), formatNumber(species.Price))
	else
		vp.Ambient = Color3.new(0, 0, 0)
		vp.LightColor = Color3.new(0, 0, 0)
		vp.ImageColor3 = Color3.fromRGB(16, 22, 34)
		pvLbl.TextColor3 = THEME.TextMuted
		pvLbl.Text = string.format("??? (Chưa mở khóa)\n[%s]\nThu nhập gốc: +%s$/s\nGiá: $%s",
			species.Rarity, formatNumber(species.Income), formatNumber(species.Price))
	end
end

local defaultScrollPos = UDim2.fromOffset(16, 60)
local indexFilterBar = nil
local indexGridLayout = nil
local currentIndexFilter = "Tất cả"
local modalScale = ensureScale(modal)
local modalAnimToken = 0

local function closeModal()
	if not modal.Visible then return end
	modalAnimToken += 1
	local my = modalAnimToken
	TweenService:Create(backdrop, TweenInfo.new(0.15), { BackgroundTransparency = 1 }):Play()
	local tw = TweenService:Create(modalScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.94 })
	tw:Play()
	tw.Completed:Connect(function()
		if my == modalAnimToken then
			modal.Visible = false
			backdrop.Visible = false
		end
	end)
end

local function showModalAnimated()
	modalAnimToken += 1
	local wasVisible = modal.Visible
	backdrop.Visible = true
	modal.Visible = true
	if not wasVisible then
		backdrop.BackgroundTransparency = 1
		modalScale.Scale = 0.92
		TweenService:Create(backdrop, TweenInfo.new(0.18), { BackgroundTransparency = 0.45 }):Play()
		TweenService:Create(modalScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	else
		backdrop.BackgroundTransparency = 0.45
		modalScale.Scale = 1
	end
end

local function clearScroll()
	if indexFilterBar then
		indexFilterBar:Destroy()
		indexFilterBar = nil
	end
	if indexGridLayout then
		indexGridLayout:Destroy()
		indexGridLayout = nil
	end
	local listLayout = scroll:FindFirstChildOfClass("UIListLayout")
	if not listLayout then
		listLayout = Instance.new("UIListLayout")
		listLayout.FillDirection = Enum.FillDirection.Vertical
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Padding = UDim.new(0, 8)
		listLayout.Parent = scroll
	end
	for _, c in ipairs(scroll:GetChildren()) do
		if not c:IsA("UIListLayout") then
			c:Destroy()
		end
	end
	scroll.Position = defaultScrollPos
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasPosition = Vector2.zero
end

local function buildIndexGrid(idxData, filterRarity)
	for _, c in ipairs(scroll:GetChildren()) do
		if not c:IsA("UIGridLayout") and not c:IsA("UIListLayout") then
			c:Destroy()
		end
	end

	local firstShown = false
	for order, sp in ipairs(FishConfig.Species) do
		if filterRarity == "Tất cả" or sp.Rarity == filterRarity then
			local rec = idxData[sp.Id]
			local rInfo = RarityConfig.Tiers[sp.Rarity] or RarityConfig.Tiers["Common"]

			local card = Instance.new("TextButton")
			card.Name = "Card_" .. sp.Id
			card.LayoutOrder = order
			card.Text = ""
			card.AutoButtonColor = false
			card.BackgroundColor3 = rec and THEME.CardBg or THEME.SubCardBg
			card.Parent = scroll
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

			local stroke = Instance.new("UIStroke")
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Thickness = rec and 1.6 or 1
			stroke.Color = rec and rInfo.Color or Color3.fromRGB(44, 58, 82)
			stroke.Transparency = rec and 0.2 or 0.4
			stroke.Parent = card

			local badge = Instance.new("TextLabel")
			badge.Position = UDim2.fromOffset(8, 5)
			badge.Size = UDim2.new(1, -16, 0, 15)
			badge.BackgroundTransparency = 1
			badge.Font = Enum.Font.GothamBlack
			badge.TextSize = 10
			badge.TextXAlignment = Enum.TextXAlignment.Left
			badge.TextColor3 = rInfo.Color
			badge.Text = string.upper(sp.Rarity)
			badge.Parent = card

			local imgId = FishConfig.Images and FishConfig.Images[sp.Id]
			if imgId then
				local cardImg = Instance.new("ImageLabel")
				cardImg.Position = UDim2.fromOffset(8, 22)
				cardImg.Size = UDim2.new(1, -16, 0, 76)
				cardImg.BackgroundColor3 = Color3.fromRGB(11, 18, 30)
				cardImg.BackgroundTransparency = 0.15
				cardImg.ScaleType = Enum.ScaleType.Fit
				cardImg.Image = imgId
				cardImg.ImageColor3 = rec and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(14, 18, 28)
				cardImg.Parent = card
				Instance.new("UICorner", cardImg).CornerRadius = UDim.new(0, 6)
			else
				local cardVp = Instance.new("ViewportFrame")
				cardVp.Position = UDim2.fromOffset(8, 22)
				cardVp.Size = UDim2.new(1, -16, 0, 76)
				cardVp.BackgroundColor3 = Color3.fromRGB(11, 18, 30)
				cardVp.BackgroundTransparency = 0.15
				cardVp.Parent = card
				Instance.new("UICorner", cardVp).CornerRadius = UDim.new(0, 6)

				local cardCam = Instance.new("Camera")
				cardVp.CurrentCamera = cardCam
				cardCam.Parent = cardVp
				local thumbModel = FishModelBuilder.Build(sp, rec and (rec.BestMutation or "Normal") or "Normal", "None", Vector3.zero, 0.65)
				thumbModel.Parent = cardVp
				local d = math.max(2.7, (sp.Scale or 1) * 2.05)
				cardCam.CFrame = CFrame.lookAt(Vector3.new(d * 0.85, d * 0.3, -d * 0.58), Vector3.zero)

				if rec then
					cardVp.Ambient = Color3.fromRGB(175, 195, 220)
					cardVp.LightColor = Color3.fromRGB(255, 255, 255)
					cardVp.ImageColor3 = Color3.fromRGB(255, 255, 255)
				else
					cardVp.Ambient = Color3.new(0, 0, 0)
					cardVp.LightColor = Color3.new(0, 0, 0)
					cardVp.ImageColor3 = Color3.fromRGB(15, 20, 30)
				end
			end

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Position = UDim2.fromOffset(8, 102)
			nameLbl.Size = UDim2.new(1, -16, 0, 18)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBold
			nameLbl.TextSize = 12
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.TextColor3 = rec and THEME.TextMain or THEME.LockedText
			nameLbl.Text = rec and sp.Name or "???"
			nameLbl.Parent = card

			local statLbl = Instance.new("TextLabel")
			statLbl.Position = UDim2.fromOffset(8, 121)
			statLbl.Size = UDim2.new(1, -16, 0, 16)
			statLbl.BackgroundTransparency = 1
			statLbl.Font = Enum.Font.GothamMedium
			statLbl.TextSize = 11
			statLbl.TextColor3 = rec and THEME.Emerald or Color3.fromRGB(96, 112, 136)
			statLbl.Text = rec and ("+" .. formatNumber(rec.BestIncome or sp.Income) .. "$/s") or "Chưa bắt được"
			statLbl.Parent = card

			bindButtonFeedback(card, card.BackgroundColor3, THEME.CardHover)

			card.MouseButton1Click:Connect(function()
				showFishInViewport(sp, rec)
			end)

			if not firstShown and (rec or filterRarity ~= "Tất cả") then
				firstShown = true
				showFishInViewport(sp, rec)
			end
		end
	end
end

local function makePill(parent, text, textCol, bgCol, order)
	local p = Instance.new("TextLabel")
	p.LayoutOrder = order or 1
	p.AutomaticSize = Enum.AutomaticSize.X
	p.Size = UDim2.fromOffset(0, 22)
	p.BackgroundColor3 = bgCol
	p.Font = Enum.Font.GothamBold
	p.TextSize = 11
	p.TextColor3 = textCol
	p.Text = text
	p.Parent = parent
	Instance.new("UICorner", p).CornerRadius = UDim.new(0, 6)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = p
	return p
end

local function openModal(kind)
	clearScroll()
	previewBox.Visible = (kind == "Index")
	scroll.Size = (kind == "Index") and UDim2.new(0.68, -36, 1, -112) or UDim2.new(1, -32, 1, -74)

	local res = getDataFunc:InvokeServer()
	local data = res and res.Data
	local lb = res and res.Leaderboard or {}
	local playerCash = (data and data.Cash) or 0

	if kind == "Shop" then
		mTitle.Text = "CỬA HÀNG TRANG BỊ ĐẠI DƯƠNG"

		local balBar = Instance.new("Frame")
		balBar.LayoutOrder = 0
		balBar.Size = UDim2.new(1, -4, 0, 36)
		balBar.BackgroundColor3 = THEME.SubCardBg
		balBar.Parent = scroll
		Instance.new("UICorner", balBar).CornerRadius = UDim.new(0, 9)
		local balStroke = Instance.new("UIStroke")
		balStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		balStroke.Color = THEME.CardBorder
		balStroke.Thickness = 1
		balStroke.Transparency = 0.35
		balStroke.Parent = balBar

		local balLbl = Instance.new("TextLabel")
		balLbl.Position = UDim2.fromOffset(12, 0)
		balLbl.Size = UDim2.new(1, -24, 1, 0)
		balLbl.BackgroundTransparency = 1
		balLbl.Font = Enum.Font.GothamBold
		balLbl.TextSize = 13
		balLbl.TextXAlignment = Enum.TextXAlignment.Left
		balLbl.TextColor3 = THEME.Emerald
		balLbl.Text = "Số dư hiện tại: $" .. formatNumber(playerCash) .. "  •  Trang bị dùng để chống kẻ trộm cá"
		balLbl.Parent = balBar

		local gearTags = { "I", "II", "III", "IV" }
		for idx, g in ipairs(GearConfig.Items) do
			local owned = false
			if data and data.OwnedGear then
				for _, id in ipairs(data.OwnedGear) do
					if id == g.Id then owned = true break end
				end
			end
			local canAfford = playerCash >= g.Price

			local row = Instance.new("Frame")
			row.LayoutOrder = idx
			row.Size = UDim2.new(1, -4, 0, 78)
			row.BackgroundColor3 = THEME.CardBg
			row.Parent = scroll
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)
			local rStroke = Instance.new("UIStroke")
			rStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			rStroke.Thickness = 1.2
			rStroke.Color = owned and THEME.Emerald or (canAfford and THEME.Sky or THEME.CardBorder)
			rStroke.Transparency = 0.35
			rStroke.Parent = row

			local iconBox = Instance.new("TextLabel")
			iconBox.AnchorPoint = Vector2.new(0, 0.5)
			iconBox.Position = UDim2.new(0, 12, 0.5, 0)
			iconBox.Size = UDim2.fromOffset(44, 44)
			iconBox.BackgroundColor3 = owned and Color3.fromRGB(24, 62, 48) or Color3.fromRGB(26, 46, 76)
			iconBox.Font = Enum.Font.GothamBlack
			iconBox.TextSize = 15
			iconBox.TextColor3 = owned and THEME.Emerald or THEME.Sky
			iconBox.Text = gearTags[idx] or tostring(idx)
			iconBox.Parent = row
			Instance.new("UICorner", iconBox).CornerRadius = UDim.new(0, 9)

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Position = UDim2.fromOffset(68, 8)
			nameLbl.Size = UDim2.new(1, -192, 0, 20)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBold
			nameLbl.TextSize = 14
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.TextColor3 = THEME.TextMain
			nameLbl.Text = g.Name
			nameLbl.Parent = row

			local descLbl = Instance.new("TextLabel")
			descLbl.Position = UDim2.fromOffset(68, 28)
			descLbl.Size = UDim2.new(1, -192, 0, 18)
			descLbl.BackgroundTransparency = 1
			descLbl.Font = Enum.Font.GothamMedium
			descLbl.TextSize = 11
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.TextTruncate = Enum.TextTruncate.AtEnd
			descLbl.TextColor3 = THEME.TextMuted
			descLbl.Text = g.Description
			descLbl.Parent = row

			local chipRow = Instance.new("Frame")
			chipRow.Position = UDim2.fromOffset(68, 49)
			chipRow.Size = UDim2.new(1, -192, 0, 22)
			chipRow.BackgroundTransparency = 1
			chipRow.Parent = row
			local chipList = Instance.new("UIListLayout")
			chipList.FillDirection = Enum.FillDirection.Horizontal
			chipList.SortOrder = Enum.SortOrder.LayoutOrder
			chipList.Padding = UDim.new(0, 6)
			chipList.Parent = chipRow

			makePill(chipRow, "Tầm " .. tostring(g.Range), THEME.Sky, Color3.fromRGB(20, 36, 58), 1)
			makePill(chipRow, "Hồi " .. tostring(g.Cooldown) .. "s", THEME.Gold, Color3.fromRGB(46, 38, 20), 2)
			makePill(chipRow, "Choáng " .. tostring(g.StunTime) .. "s", THEME.Violet, Color3.fromRGB(40, 26, 62), 3)

			local btn = Instance.new("TextButton")
			btn.AnchorPoint = Vector2.new(1, 0.5)
			btn.Position = UDim2.new(1, -12, 0.5, 0)
			btn.Size = UDim2.fromOffset(108, 40)
			btn.AutoButtonColor = false
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 13
			btn.Parent = row
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

			if owned then
				btn.BackgroundColor3 = Color3.fromRGB(32, 54, 48)
				btn.TextColor3 = THEME.Emerald
				btn.Text = "ĐÃ SỞ HỮU"
			elseif not canAfford then
				btn.BackgroundColor3 = THEME.LockedBg
				btn.TextColor3 = THEME.LockedText
				btn.Text = "$" .. formatNumber(g.Price)
				local lockStroke = Instance.new("UIStroke")
				lockStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				lockStroke.Color = Color3.fromRGB(96, 110, 134)
				lockStroke.Thickness = 1
				lockStroke.Parent = btn
				btn.MouseButton1Click:Connect(function()
					actionRemote:FireServer("BuyGear", g.Id)
				end)
			else
				btn.BackgroundColor3 = THEME.Emerald
				btn.TextColor3 = Color3.fromRGB(10, 24, 18)
				btn.Text = "MUA $" .. formatNumber(g.Price)
				bindButtonFeedback(btn, THEME.Emerald, THEME.EmeraldHover)
				btn.MouseButton1Click:Connect(function()
					actionRemote:FireServer("BuyGear", g.Id)
					closeModal()
				end)
			end
		end
	elseif kind == "Rebirth" then
		mTitle.Text = "HỆ THỐNG REBIRTH"
		local curReb = data and data.Rebirths or 0
		local curBonuses = RebirthConfig.GetBonuses(curReb)
		local nextReq = RebirthConfig.GetNext(curReb)

		-- Card 1: Current Status & Active Bonuses
		local statusCard = Instance.new("Frame")
		statusCard.LayoutOrder = 1
		statusCard.Size = UDim2.new(1, -4, 0, 74)
		statusCard.BackgroundColor3 = THEME.CardBg
		statusCard.Parent = scroll
		Instance.new("UICorner", statusCard).CornerRadius = UDim.new(0, 10)
		local stStroke = Instance.new("UIStroke")
		stStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stStroke.Color = THEME.Violet
		stStroke.Thickness = 1.4
		stStroke.Transparency = 0.3
		stStroke.Parent = statusCard

		local curTitle = Instance.new("TextLabel")
		curTitle.Position = UDim2.fromOffset(14, 10)
		curTitle.Size = UDim2.new(1, -28, 0, 22)
		curTitle.BackgroundTransparency = 1
		curTitle.Font = Enum.Font.GothamBlack
		curTitle.TextSize = 15
		curTitle.TextXAlignment = Enum.TextXAlignment.Left
		curTitle.TextColor3 = Color3.fromRGB(210, 168, 255)
		curTitle.Text = "CẤP REBIRTH HIỆN TẠI: " .. tostring(curReb)
		curTitle.Parent = statusCard

		local bonusRow = Instance.new("Frame")
		bonusRow.Position = UDim2.fromOffset(14, 38)
		bonusRow.Size = UDim2.new(1, -28, 0, 24)
		bonusRow.BackgroundTransparency = 1
		bonusRow.Parent = statusCard
		local bList = Instance.new("UIListLayout")
		bList.FillDirection = Enum.FillDirection.Horizontal
		bList.SortOrder = Enum.SortOrder.LayoutOrder
		bList.Padding = UDim.new(0, 8)
		bList.Parent = bonusRow

		makePill(bonusRow, string.format("Thu nhập: x%.1f", curBonuses.IncomeMultiplier), THEME.Gold, Color3.fromRGB(48, 38, 18), 1)
		makePill(bonusRow, string.format("Khiên: +%ds", curBonuses.ExtraShieldSec), THEME.Sky, Color3.fromRGB(20, 38, 62), 2)
		makePill(bonusRow, string.format("Số bể mở khóa: %d", curBonuses.MaxSlots), THEME.Emerald, Color3.fromRGB(20, 48, 40), 3)

		if nextReq then
			local hasCash = playerCash >= nextReq.CashRequired
			local minTier = RarityConfig.Tiers[nextReq.MinRarity]
			local minIdx = minTier and minTier.Index or 1
			local hasReqFish = false
			if data and data.Tanks then
				for _, t in ipairs(data.Tanks) do
					local sp = FishConfig.ById[t.SpeciesId]
					local rT = sp and RarityConfig.Tiers[sp.Rarity]
					if rT and rT.Index >= minIdx then
						hasReqFish = true
						break
					end
				end
			end

			-- Card 2: Requirements Checklist + Progress Bar
			local reqCard = Instance.new("Frame")
			reqCard.LayoutOrder = 2
			reqCard.Size = UDim2.new(1, -4, 0, 134)
			reqCard.BackgroundColor3 = THEME.CardBg
			reqCard.Parent = scroll
			Instance.new("UICorner", reqCard).CornerRadius = UDim.new(0, 10)
			local rqStroke = Instance.new("UIStroke")
			rqStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			rqStroke.Color = THEME.CardBorder
			rqStroke.Thickness = 1.2
			rqStroke.Transparency = 0.25
			rqStroke.Parent = reqCard

			local reqHdr = Instance.new("TextLabel")
			reqHdr.Position = UDim2.fromOffset(14, 10)
			reqHdr.Size = UDim2.new(1, -28, 0, 20)
			reqHdr.BackgroundTransparency = 1
			reqHdr.Font = Enum.Font.GothamBold
			reqHdr.TextSize = 14
			reqHdr.TextXAlignment = Enum.TextXAlignment.Left
			reqHdr.TextColor3 = THEME.TextMain
			reqHdr.Text = "Điều kiện lên Rebirth " .. tostring(nextReq.Level)
			reqHdr.Parent = reqCard

			local cashStatusLbl = Instance.new("TextLabel")
			cashStatusLbl.Position = UDim2.fromOffset(14, 36)
			cashStatusLbl.Size = UDim2.new(1, -28, 0, 18)
			cashStatusLbl.BackgroundTransparency = 1
			cashStatusLbl.Font = Enum.Font.GothamBold
			cashStatusLbl.TextSize = 12
			cashStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
			cashStatusLbl.TextColor3 = hasCash and THEME.Emerald or THEME.TextMuted
			cashStatusLbl.Text = string.format("%s Tiền: $%s / $%s",
				hasCash and "[ĐẠT]" or "[CHƯA ĐỦ]", formatNumber(playerCash), formatNumber(nextReq.CashRequired))
			cashStatusLbl.Parent = reqCard

			local barBg = Instance.new("Frame")
			barBg.Position = UDim2.fromOffset(14, 58)
			barBg.Size = UDim2.new(1, -28, 0, 10)
			barBg.BackgroundColor3 = THEME.SubCardBg
			barBg.Parent = reqCard
			Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

			local barFill = Instance.new("Frame")
			barFill.Size = UDim2.new(math.clamp(playerCash / math.max(1, nextReq.CashRequired), 0, 1), 0, 1, 0)
			barFill.BackgroundColor3 = hasCash and THEME.Emerald or THEME.Violet
			barFill.Parent = barBg
			Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

			local fishStatusLbl = Instance.new("TextLabel")
			fishStatusLbl.Position = UDim2.fromOffset(14, 78)
			fishStatusLbl.Size = UDim2.new(1, -28, 0, 20)
			fishStatusLbl.BackgroundTransparency = 1
			fishStatusLbl.Font = Enum.Font.GothamBold
			fishStatusLbl.TextSize = 12
			fishStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
			fishStatusLbl.TextColor3 = hasReqFish and THEME.Emerald or THEME.TextMuted
			fishStatusLbl.Text = string.format("%s Sở hữu trong bể 1 sinh vật bậc %s trở lên",
				hasReqFish and "[ĐẠT]" or "[CHƯA CÓ]", nextReq.MinRarity)
			fishStatusLbl.Parent = reqCard

			local warnNote = Instance.new("TextLabel")
			warnNote.Position = UDim2.fromOffset(14, 102)
			warnNote.Size = UDim2.new(1, -28, 0, 20)
			warnNote.BackgroundTransparency = 1
			warnNote.Font = Enum.Font.GothamMedium
			warnNote.TextSize = 11
			warnNote.TextXAlignment = Enum.TextXAlignment.Left
			warnNote.TextColor3 = Color3.fromRGB(235, 175, 95)
			warnNote.Text = "Lưu ý: Rebirth sẽ đặt lại tiền về $100 và làm trống các bể cá hiện tại."
			warnNote.Parent = reqCard

			-- Card 3: Permanent Rewards
			local rewCard = Instance.new("Frame")
			rewCard.LayoutOrder = 3
			rewCard.Size = UDim2.new(1, -4, 0, 66)
			rewCard.BackgroundColor3 = THEME.SubCardBg
			rewCard.Parent = scroll
			Instance.new("UICorner", rewCard).CornerRadius = UDim.new(0, 10)
			local rwStroke = Instance.new("UIStroke")
			rwStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			rwStroke.Color = THEME.Gold
			rwStroke.Thickness = 1.2
			rwStroke.Transparency = 0.4
			rwStroke.Parent = rewCard

			local rewLbl = Instance.new("TextLabel")
			rewLbl.Position = UDim2.fromOffset(14, 8)
			rewLbl.Size = UDim2.new(1, -28, 1, -16)
			rewLbl.BackgroundTransparency = 1
			rewLbl.Font = Enum.Font.GothamBold
			rewLbl.TextSize = 13
			rewLbl.TextWrapped = true
			rewLbl.TextXAlignment = Enum.TextXAlignment.Left
			rewLbl.TextColor3 = THEME.Gold
			rewLbl.Text = "Phần thưởng vĩnh viễn:\n" .. nextReq.UnlockNote
			rewLbl.Parent = rewCard

			local canRebirth = hasCash and hasReqFish
			local rbBtn = Instance.new("TextButton")
			rbBtn.LayoutOrder = 4
			rbBtn.Size = UDim2.new(1, -4, 0, 44)
			rbBtn.AutoButtonColor = false
			rbBtn.Font = Enum.Font.GothamBlack
			rbBtn.TextSize = 15
			rbBtn.Parent = scroll
			Instance.new("UICorner", rbBtn).CornerRadius = UDim.new(0, 10)

			if canRebirth then
				rbBtn.BackgroundColor3 = THEME.Violet
				rbBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
				rbBtn.Text = "THỰC HIỆN REBIRTH CẤP " .. tostring(nextReq.Level)
				bindButtonFeedback(rbBtn, THEME.Violet, THEME.VioletHover)
				rbBtn.MouseButton1Click:Connect(function()
					actionRemote:FireServer("DoRebirth")
					closeModal()
				end)
			else
				rbBtn.BackgroundColor3 = THEME.LockedBg
				rbBtn.TextColor3 = THEME.LockedText
				rbBtn.Text = "CHƯA ĐỦ ĐIỀU KIỆN REBIRTH"
				local lkStroke = Instance.new("UIStroke")
				lkStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				lkStroke.Color = Color3.fromRGB(92, 106, 130)
				lkStroke.Thickness = 1.2
				lkStroke.Parent = rbBtn
				rbBtn.MouseButton1Click:Connect(function()
					actionRemote:FireServer("DoRebirth")
				end)
			end
		else
			local maxCard = Instance.new("Frame")
			maxCard.LayoutOrder = 2
			maxCard.Size = UDim2.new(1, -4, 0, 88)
			maxCard.BackgroundColor3 = THEME.SubCardBg
			maxCard.Parent = scroll
			Instance.new("UICorner", maxCard).CornerRadius = UDim.new(0, 10)
			local maxLbl = Instance.new("TextLabel")
			maxLbl.Size = UDim2.fromScale(1, 1)
			maxLbl.BackgroundTransparency = 1
			maxLbl.Font = Enum.Font.GothamBlack
			maxLbl.TextSize = 16
			maxLbl.TextColor3 = THEME.Gold
			maxLbl.Text = "Bạn đã đạt cấp Rebirth tối đa (" .. tostring(curReb) .. ")!"
			maxLbl.Parent = maxCard
		end
	elseif kind == "Index" then
		local idx = data and data.FishIndex or {}
		local unlockedCount = 0
		local totalCount = #FishConfig.Species
		for _, sp in ipairs(FishConfig.Species) do
			if idx[sp.Id] then unlockedCount += 1 end
		end
		local pct = math.floor((unlockedCount / math.max(1, totalCount)) * 100)
		mTitle.Text = string.format("FISH INDEX • %d/%d (%d%%)", unlockedCount, totalCount, pct)

		local listLayout = scroll:FindFirstChildOfClass("UIListLayout")
		if listLayout then
			listLayout.Parent = nil
		end
		indexGridLayout = Instance.new("UIGridLayout")
		indexGridLayout.CellSize = UDim2.fromOffset(128, 146)
		indexGridLayout.CellPadding = UDim2.fromOffset(8, 8)
		indexGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
		indexGridLayout.Parent = scroll

		scroll.Position = UDim2.fromOffset(16, 98)

		-- Rarity Filter Bar
		indexFilterBar = Instance.new("ScrollingFrame")
		indexFilterBar.Name = "IndexFilterBar"
		indexFilterBar.Position = UDim2.fromOffset(16, 60)
		indexFilterBar.Size = UDim2.new(0.68, -36, 0, 32)
		indexFilterBar.BackgroundTransparency = 1
		indexFilterBar.ScrollBarThickness = 2
		indexFilterBar.ScrollingDirection = Enum.ScrollingDirection.X
		indexFilterBar.AutomaticCanvasSize = Enum.AutomaticSize.X
		indexFilterBar.CanvasSize = UDim2.new(0, 0, 0, 0)
		indexFilterBar.Parent = modal

		local fLayout = Instance.new("UIListLayout")
		fLayout.FillDirection = Enum.FillDirection.Horizontal
		fLayout.SortOrder = Enum.SortOrder.LayoutOrder
		fLayout.Padding = UDim.new(0, 6)
		fLayout.Parent = indexFilterBar

		local filters = { "Tất cả" }
		for _, rName in ipairs(RarityConfig.Order) do
			table.insert(filters, rName)
		end

		local filterButtons = {}
		local function refreshFilterStyles()
			for rName, btn in pairs(filterButtons) do
				local selected = (rName == currentIndexFilter)
				btn.BackgroundColor3 = selected and Color3.fromRGB(46, 86, 146) or THEME.SubCardBg
				local st = btn:FindFirstChildOfClass("UIStroke")
				if st then
					st.Transparency = selected and 0 or 0.45
				end
			end
		end

		for order, rName in ipairs(filters) do
			local fBtn = Instance.new("TextButton")
			fBtn.LayoutOrder = order
			fBtn.AutomaticSize = Enum.AutomaticSize.X
			fBtn.Size = UDim2.fromOffset(0, 28)
			fBtn.AutoButtonColor = false
			fBtn.Font = Enum.Font.GothamBold
			fBtn.TextSize = 11
			local rInfo = RarityConfig.Tiers[rName]
			fBtn.TextColor3 = rInfo and rInfo.Color or THEME.TextMain
			fBtn.Text = rName
			fBtn.Parent = indexFilterBar
			Instance.new("UICorner", fBtn).CornerRadius = UDim.new(0, 7)
			local fPad = Instance.new("UIPadding")
			fPad.PaddingLeft = UDim.new(0, 10)
			fPad.PaddingRight = UDim.new(0, 10)
			fPad.Parent = fBtn
			local fStroke = Instance.new("UIStroke")
			fStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			fStroke.Thickness = 1.3
			fStroke.Color = rInfo and rInfo.Color or Color3.fromRGB(84, 120, 172)
			fStroke.Parent = fBtn
			filterButtons[rName] = fBtn

			fBtn.MouseButton1Click:Connect(function()
				currentIndexFilter = rName
				refreshFilterStyles()
				buildIndexGrid(idx, currentIndexFilter)
			end)
		end

		refreshFilterStyles()
		buildIndexGrid(idx, currentIndexFilter)
	elseif kind == "RobuxCoins" then
		mTitle.Text = "💎 MUA GÓI XU BẰNG ROBUX"
		local packs = {
			{ Name = "Gói Khởi Đầu (+500 Xu)", Robux = 25, Coins = 500, ProductId = nil },
			{ Name = "Gói Đại Dương (+5,000 Xu)", Robux = 99, Coins = 5000, ProductId = nil },
			{ Name = "Gói Vua Biển (+50,000 Xu)", Robux = 299, Coins = 50000, ProductId = nil },
			{ Name = "Gói Tỷ Phú (+500,000 Xu)", Robux = 799, Coins = 500000, ProductId = nil },
		}
		for _, pk in ipairs(packs) do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 62)
			row.BackgroundColor3 = Color3.fromRGB(22, 38, 62)
			row.Parent = scroll
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

			local lbl = Instance.new("TextLabel")
			lbl.Position = UDim2.fromOffset(12, 4)
			lbl.Size = UDim2.new(1, -136, 1, -8)
			lbl.BackgroundTransparency = 1
			lbl.TextColor3 = Color3.fromRGB(255, 235, 135)
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 14
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Text = string.format("%s\nNhận ngay +$%d vào tài khoản", pk.Name, pk.Coins)
			lbl.Parent = row

			local buyBtn = Instance.new("TextButton")
			buyBtn.AnchorPoint = Vector2.new(1, 0.5)
			buyBtn.Position = UDim2.new(1, -10, 0.5, 0)
			buyBtn.Size = UDim2.fromOffset(112, 38)
			buyBtn.BackgroundColor3 = Color3.fromRGB(45, 185, 110)
			buyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			buyBtn.Font = Enum.Font.GothamBlack
			buyBtn.TextSize = 14
			buyBtn.Text = "R$ " .. pk.Robux
			buyBtn.Parent = row
			Instance.new("UICorner", buyBtn).CornerRadius = UDim.new(0, 6)
			buyBtn.MouseButton1Click:Connect(function()
				if pk.ProductId then
					game:GetService("MarketplaceService"):PromptProductPurchase(player, pk.ProductId)
				else
					showToast("Chưa gắn Developer Product ID thật cho gói " .. pk.Name .. "!", {255, 175, 65})
				end
			end)
		end
	elseif kind == "Equip" then
		mTitle.Text = "🎒 TRANG BỊ CỦA BẠN"
		local owned = data and data.OwnedGear or {}
		for _, gId in ipairs(owned) do
			local g = GearConfig.ById[gId]
			if g then
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -8, 0, 56)
				row.BackgroundColor3 = Color3.fromRGB(22, 38, 62)
				row.Parent = scroll
				Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
				local lbl = Instance.new("TextLabel")
				lbl.Position = UDim2.fromOffset(12, 4)
				lbl.Size = UDim2.new(1, -24, 1, -8)
				lbl.BackgroundTransparency = 1
				lbl.TextColor3 = Color3.fromRGB(165, 225, 255)
				lbl.Font = Enum.Font.GothamBold
				lbl.TextSize = 14
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.Text = "✓ " .. g.Name .. " — " .. g.Description
				lbl.Parent = row
			end
		end
	elseif kind == "Quests" then
		mTitle.Text = "📜 NHIỆM VỤ ĐẠI DƯƠNG"
		local idxCount = 0
		if data and data.FishIndex then
			for _ in pairs(data.FishIndex) do idxCount += 1 end
		end
		local quests = {
			{ Title = "Sưu tầm 5 loài cá khác nhau", Cur = idxCount, Goal = 5 },
			{ Title = "Đạt +$100/s thu nhập thụ động", Cur = (player:FindFirstChild("leaderstats") and player.leaderstats.Income.Value or 0), Goal = 100 },
			{ Title = "Thực hiện Rebirth lần đầu", Cur = data and data.Rebirths or 0, Goal = 1 },
		}
		for _, q in ipairs(quests) do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 58)
			row.BackgroundColor3 = Color3.fromRGB(22, 38, 62)
			row.Parent = scroll
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
			local lbl = Instance.new("TextLabel")
			lbl.Position = UDim2.fromOffset(12, 4)
			lbl.Size = UDim2.new(1, -24, 1, -8)
			lbl.BackgroundTransparency = 1
			local done = q.Cur >= q.Goal
			lbl.TextColor3 = done and Color3.fromRGB(105, 255, 155) or Color3.fromRGB(235, 245, 255)
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 14
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Text = string.format("%s %s (%d/%d)", done and "✓" or "•", q.Title, math.min(q.Cur, q.Goal), q.Goal)
			lbl.Parent = row
		end
	elseif kind == "Codes" then
		mTitle.Text = "🎟 NHẬP CODE QUÀ TẶNG"
		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -8, 0, 48)
		box.BackgroundColor3 = Color3.fromRGB(16, 28, 48)
		box.TextColor3 = Color3.fromRGB(255, 255, 255)
		box.PlaceholderText = "Nhập mã code (VD: STEALAFISH, OCEAN2026)..."
		box.Font = Enum.Font.GothamBold
		box.TextSize = 15
		box.Text = ""
		box.Parent = scroll
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

		local subBtn = Instance.new("TextButton")
		subBtn.Size = UDim2.new(1, -8, 0, 46)
		subBtn.BackgroundColor3 = Color3.fromRGB(45, 200, 110)
		subBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		subBtn.Font = Enum.Font.GothamBlack
		subBtn.TextSize = 16
		subBtn.Text = "NHẬN QUÀ NGAY"
		subBtn.Parent = scroll
		Instance.new("UICorner", subBtn).CornerRadius = UDim.new(0, 6)
		subBtn.MouseButton1Click:Connect(function()
			if box.Text ~= "" then
				actionRemote:FireServer("RedeemCode", box.Text)
			end
		end)
	elseif kind == "Settings" then
		mTitle.Text = "⚙ CÀI ĐẶT ĐỒ HỌA"
		for _, lvl in ipairs({ "High", "Medium", "Low" }) do
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -8, 0, 52)
			btn.BackgroundColor3 = (GraphicsSettings.CurrentLevel == lvl) and Color3.fromRGB(45, 135, 215) or Color3.fromRGB(22, 38, 62)
			btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 15
			btn.Text = "Chất lượng đồ họa: " .. lvl
			btn.Parent = scroll
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
			btn.MouseButton1Click:Connect(function()
				GraphicsSettings.Apply(lvl)
				showToast("Đã chuyển chất lượng đồ họa: " .. lvl, {95, 210, 255})
				openModal("Settings")
			end)
		end
	elseif kind == "Leaderboard" then
		mTitle.Text = "BẢNG XẾP HẠNG SERVER"
		for rank, entry in ipairs(lb) do
			local isMe = (entry.Name == player.Name)
			local row = Instance.new("Frame")
			row.LayoutOrder = rank
			row.Size = UDim2.new(1, -4, 0, 50)
			row.BackgroundColor3 = isMe and Color3.fromRGB(26, 44, 72) or THEME.CardBg
			row.Parent = scroll
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

			local rStroke = Instance.new("UIStroke")
			rStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			rStroke.Thickness = isMe and 1.6 or 1
			rStroke.Color = (rank == 1 and THEME.Gold) or (isMe and THEME.Sky) or THEME.CardBorder
			rStroke.Transparency = (rank == 1 or isMe) and 0.15 or 0.4
			rStroke.Parent = row

			local rankBg = (rank == 1 and THEME.Gold) or (rank == 2 and Color3.fromRGB(190, 204, 222)) or (rank == 3 and Color3.fromRGB(205, 134, 78)) or Color3.fromRGB(42, 56, 80)
			local rankBadge = Instance.new("TextLabel")
			rankBadge.AnchorPoint = Vector2.new(0, 0.5)
			rankBadge.Position = UDim2.new(0, 10, 0.5, 0)
			rankBadge.Size = UDim2.fromOffset(32, 32)
			rankBadge.BackgroundColor3 = rankBg
			rankBadge.Font = Enum.Font.GothamBlack
			rankBadge.TextSize = 13
			rankBadge.TextColor3 = (rank <= 3) and Color3.fromRGB(18, 22, 30) or THEME.TextMain
			rankBadge.Text = "#" .. tostring(rank)
			rankBadge.Parent = row
			Instance.new("UICorner", rankBadge).CornerRadius = UDim.new(0, 8)

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Position = UDim2.fromOffset(52, 0)
			nameLbl.Size = UDim2.new(0.42, -52, 1, 0)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBold
			nameLbl.TextSize = 14
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.TextColor3 = isMe and THEME.Sky or THEME.TextMain
			nameLbl.Text = entry.Name .. (isMe and " (Bạn)" or "")
			nameLbl.Parent = row

			local statsRow = Instance.new("Frame")
			statsRow.AnchorPoint = Vector2.new(1, 0.5)
			statsRow.Position = UDim2.new(1, -10, 0.5, 0)
			statsRow.Size = UDim2.new(0.56, 0, 0, 24)
			statsRow.BackgroundTransparency = 1
			statsRow.Parent = row
			local sList = Instance.new("UIListLayout")
			sList.FillDirection = Enum.FillDirection.Horizontal
			sList.HorizontalAlignment = Enum.HorizontalAlignment.Right
			sList.VerticalAlignment = Enum.VerticalAlignment.Center
			sList.SortOrder = Enum.SortOrder.LayoutOrder
			sList.Padding = UDim.new(0, 6)
			sList.Parent = statsRow

			makePill(statsRow, "$" .. formatNumber(entry.Cash), THEME.Emerald, Color3.fromRGB(20, 48, 40), 1)
			makePill(statsRow, "+" .. formatNumber(entry.Income) .. "$/s", THEME.Gold, Color3.fromRGB(48, 38, 18), 2)
			makePill(statsRow, "Reb " .. tostring(entry.Rebirths), Color3.fromRGB(204, 156, 255), Color3.fromRGB(40, 26, 62), 3)
			makePill(statsRow, "Trộm " .. tostring(entry.Steals), THEME.TextMuted, THEME.SubCardBg, 4)
		end
	elseif kind == "FishSell" then
		mTitle.Text = "QUẦY BÁN CÁ HẢI SẢN"
		local tanks = (data and data.Tanks) or {}
		if #tanks == 0 then
			local emptyCard = Instance.new("Frame")
			emptyCard.LayoutOrder = 1
			emptyCard.Size = UDim2.new(1, -4, 0, 84)
			emptyCard.BackgroundColor3 = THEME.SubCardBg
			emptyCard.Parent = scroll
			Instance.new("UICorner", emptyCard).CornerRadius = UDim.new(0, 10)
			local emptyLbl = Instance.new("TextLabel")
			emptyLbl.Size = UDim2.fromScale(1, 1)
			emptyLbl.BackgroundTransparency = 1
			emptyLbl.Font = Enum.Font.GothamBold
			emptyLbl.TextSize = 14
			emptyLbl.TextWrapped = true
			emptyLbl.TextColor3 = THEME.TextMuted
			emptyLbl.Text = "Hiện bạn chưa có cá trong bể.\nHãy ra dòng sông bắt cá rồi quay lại quầy nhé!"
			emptyLbl.Parent = emptyCard
		else
			for idx, item in ipairs(tanks) do
				local sp = FishConfig.ById[item.SpeciesId]
				if sp then
					local rInfo = RarityConfig.Tiers[sp.Rarity] or RarityConfig.Tiers["Common"]
					local sellEst = math.max(5, math.floor(sp.Price * 0.5))
					local row = Instance.new("Frame")
					row.LayoutOrder = idx
					row.Size = UDim2.new(1, -4, 0, 60)
					row.BackgroundColor3 = THEME.CardBg
					row.Parent = scroll
					Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

					local nameLbl = Instance.new("TextLabel")
					nameLbl.Position = UDim2.fromOffset(14, 8)
					nameLbl.Size = UDim2.new(1, -138, 0, 22)
					nameLbl.BackgroundTransparency = 1
					nameLbl.Font = Enum.Font.GothamBold
					nameLbl.TextSize = 14
					nameLbl.TextXAlignment = Enum.TextXAlignment.Left
					nameLbl.TextColor3 = rInfo.Color
					nameLbl.Text = string.format("Bể #%s • %s [%s]", tostring(item.Slot or idx), sp.Name, sp.Rarity)
					nameLbl.Parent = row

					local subLbl = Instance.new("TextLabel")
					subLbl.Position = UDim2.fromOffset(14, 32)
					subLbl.Size = UDim2.new(1, -138, 0, 18)
					subLbl.BackgroundTransparency = 1
					subLbl.Font = Enum.Font.GothamMedium
					subLbl.TextSize = 12
					subLbl.TextXAlignment = Enum.TextXAlignment.Left
					subLbl.TextColor3 = THEME.TextMuted
					subLbl.Text = string.format("Đột biến: %s • Giá thu mua: ~$%s", tostring(item.Mutation or "Normal"), formatNumber(sellEst))
					subLbl.Parent = row

					local sellBtn = Instance.new("TextButton")
					sellBtn.AnchorPoint = Vector2.new(1, 0.5)
					sellBtn.Position = UDim2.new(1, -12, 0.5, 0)
					sellBtn.Size = UDim2.fromOffset(108, 36)
					sellBtn.BackgroundColor3 = THEME.Emerald
					sellBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
					sellBtn.Font = Enum.Font.GothamBlack
					sellBtn.TextSize = 13
					sellBtn.Text = "BÁN $" .. formatNumber(sellEst)
					sellBtn.Parent = row
					Instance.new("UICorner", sellBtn).CornerRadius = UDim.new(0, 8)
					sellBtn.MouseButton1Click:Connect(function()
						showToast("Hệ thống bán tại quầy đang hoàn thiện — hãy nhấn [E] tại bể cá để bán ngay!", {95, 210, 255})
					end)
				end
			end
		end
	end

	showModalAnimated()
end

menuBar.ShopBtn.MouseButton1Click:Connect(function() openModal("Shop") end)
menuBar.RebirthBtn.MouseButton1Click:Connect(function() openModal("Rebirth") end)
menuBar.IndexBtn.MouseButton1Click:Connect(function() openModal("Index") end)
menuBar.LbBtn.MouseButton1Click:Connect(function() openModal("Leaderboard") end)
menuBar.EquipBtn.MouseButton1Click:Connect(function() openModal("Equip") end)
menuBar.QuestBtn.MouseButton1Click:Connect(function() openModal("Quests") end)
menuBar.CodeBtn.MouseButton1Click:Connect(function() openModal("Codes") end)
menuBar.GfxBtn.MouseButton1Click:Connect(function() openModal("Settings") end)

modal.CloseBtn.MouseButton1Click:Connect(closeModal)
backdrop.MouseButton1Click:Connect(closeModal)

gameEvent.OnClientEvent:Connect(function(kind, a, b)
	if kind == "Toast" then
		showToast(a, b)
	elseif kind == "OpenRobuxCoins" then
		showToast(string.format("Thiếu $%d để mua %s! Mở gói Xu Robux...", tonumber(a) or 0, tostring(b or "cá")), {255, 185, 65})
		openModal("RobuxCoins")
	elseif kind == "SpecialSpawn" then
		eventBanner.Text = "SINH VẬT HIẾM [" .. string.upper(tostring(a)) .. "]: " .. tostring(b) .. " VỪA XUẤT HIỆN!"
		eventBanner.BackgroundTransparency = 1
		eventBanner.TextTransparency = 1
		eventBanner.Visible = true
		TweenService:Create(eventBanner, TweenInfo.new(0.22), {
			BackgroundTransparency = 0.08,
			TextTransparency = 0,
		}):Play()
		task.delay(3.5, function()
			local tw = TweenService:Create(eventBanner, TweenInfo.new(0.3), {
				BackgroundTransparency = 1,
				TextTransparency = 1,
			})
			tw:Play()
			tw.Completed:Connect(function()
				eventBanner.Visible = false
			end)
		end)
	end
end)

-- Harbor Market NPC & 3D Leaderboard connections
local ProximityPromptService = game:GetService("ProximityPromptService")
ProximityPromptService.PromptTriggered:Connect(function(prompt, triggerPlayer)
	if triggerPlayer ~= player then return end
	if prompt.Name == "OpenItemShopPrompt" then
		openModal("Shop")
	elseif prompt.Name == "OpenLeaderboardPrompt" then
		openModal("Leaderboard")
	elseif prompt.Name == "OpenFishSellPrompt" then
		openModal("FishSell")
	end
end)

task.spawn(function()
	while task.wait(3) do
		local world = Workspace:FindFirstChild("StealAFishWorld")
		local pier = world and world:FindFirstChild("ArrivalHarborPier")
		local lbModel = pier and pier:FindFirstChild("HarborLeaderboard")
		local board = lbModel and lbModel:FindFirstChild("LBBoard")
		local rowsLbl = board and board:FindFirstChild("BoardSurface") and board.BoardSurface:FindFirstChild("Frame") and board.BoardSurface.Frame:FindFirstChild("RowsLabel")
		if rowsLbl and rowsLbl:IsA("TextLabel") then
			local list = {}
			for _, p in ipairs(Players:GetPlayers()) do
				local pLs = p:FindFirstChild("leaderstats")
				local cVal = pLs and pLs:FindFirstChild("Cash") and pLs.Cash.Value or 0
				local iVal = pLs and pLs:FindFirstChild("Income") and pLs.Income.Value or 0
				table.insert(list, { Name = p.Name, Cash = cVal, Income = iVal })
			end
			table.sort(list, function(a, b) return a.Cash > b.Cash end)
			local lines = {}
			for r = 1, math.min(5, #list) do
				local e = list[r]
				table.insert(lines, string.format("#%d  %s   —   $%s  (+%s$/s)", r, e.Name, formatNumber(e.Cash), formatNumber(e.Income)))
			end
			if #lines == 0 then
				table.insert(lines, "Chưa có dữ liệu người chơi")
			end
			table.insert(lines, "\nNhấn [E] để mở Bảng Xếp Hạng chi tiết")
			rowsLbl.Text = table.concat(lines, "\n")
		end
	end
end)
