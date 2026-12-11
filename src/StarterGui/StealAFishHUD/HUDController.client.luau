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
local modal = gui:WaitForChild("Modal")
local mTitle = modal:WaitForChild("Title")
local scroll = modal:WaitForChild("Content")
local previewBox = modal:WaitForChild("PreviewBox")
local vp = previewBox:WaitForChild("FishViewport")
local pvLbl = previewBox:WaitForChild("Info")

local Modules = ReplicatedStorage:WaitForChild("Modules")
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
	toast.Text = msg
	toast.BackgroundColor3 = rgb and Color3.fromRGB(rgb[1], rgb[2], rgb[3]) or Color3.fromRGB(14, 28, 48)
	toast.Visible = true
	toast.BackgroundTransparency = 0.12
	toast.TextTransparency = 0
	task.delay(2.6, function()
		if my ~= toastToken then return end
		local tw = TweenService:Create(toast, TweenInfo.new(0.35), { BackgroundTransparency = 1, TextTransparency = 1 })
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
		cashLbl.Text = "Tiền: $" .. tostring(cash.Value)
		incLbl.Text = "+" .. tostring(inc.Value) .. "$/s"
		rebLbl.Text = "Rebirth: " .. tostring(reb.Value)
		local maxSlots = math.min(10, 6 + (RebirthConfig.GetBonuses(reb.Value).ExtraSlots or 0))
		local base = Workspace:FindFirstChild("StealAFishWorld") and Workspace.StealAFishWorld.Bases:FindFirstChild("Base_" .. tostring(player:GetAttribute("BaseId")))
		local count = 0
		if base then
			for _, t in ipairs(base.Tanks:GetChildren()) do
				if t:FindFirstChild("TankFishVisual") then count += 1 end
			end
		end
		fishCntLbl.Text = string.format("Cá: %d/%d", count, maxSlots)
	end
	cash.Changed:Connect(refresh)
	inc.Changed:Connect(refresh)
	reb.Changed:Connect(refresh)
	player:GetAttributeChangedSignal("BaseId"):Connect(refresh)
	refresh()
end

-- ViewportFrame 3D Fish Preview Rotation
local previewModel = nil
local vpCam = Instance.new("Camera")
vp.CurrentCamera = vpCam
vpCam.Parent = vp

RunService.RenderStepped:Connect(function(dt)
	if previewBox.Visible and previewModel and previewModel.PrimaryPart then
		previewModel:PivotTo(previewModel:GetPivot() * CFrame.Angles(0, dt * 1.1, 0))
	end
end)

local function showFishInViewport(species, rec)
	if previewModel then previewModel:Destroy() previewModel = nil end
	local rInfo = RarityConfig.Tiers[species.Rarity] or RarityConfig.Tiers["Common"]
	local mutName = rec and (rec.BestMutation or "Normal") or "Normal"
	previewModel = FishModelBuilder.Build(species, mutName, "None", Vector3.zero, 0.72)
	previewModel.Parent = vp
	local dist = math.max(3.0, (species.Scale or 1) * 2.2)
	vpCam.CFrame = CFrame.lookAt(Vector3.new(dist * 0.85, dist * 0.3, -dist * 0.58), Vector3.zero)

	if rec then
		vp.Ambient = Color3.fromRGB(175, 195, 220)
		vp.LightColor = Color3.fromRGB(255, 255, 255)
		vp.ImageColor3 = Color3.fromRGB(255, 255, 255)
		pvLbl.TextColor3 = rInfo.Color
		pvLbl.Text = string.format("%s\n[%s]\nBest: %s\n+%d$/s • Giá: $%d", species.Name, species.Rarity, mutName, rec.BestIncome or species.Income, species.Price)
	else
		vp.Ambient = Color3.new(0, 0, 0)
		vp.LightColor = Color3.new(0, 0, 0)
		vp.ImageColor3 = Color3.fromRGB(16, 22, 34)
		pvLbl.TextColor3 = Color3.fromRGB(150, 165, 185)
		pvLbl.Text = string.format("??? (Chưa mở khóa)\n[%s]\nThu nhập gốc: +%d$/s\nGiá: $%d", species.Rarity, species.Income, species.Price)
	end
end

local defaultScrollPos = scroll.Position
local indexFilterBar = nil
local indexGridLayout = nil
local currentIndexFilter = "Tất cả"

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
	if listLayout then
		listLayout.Parent = scroll
	end
	for _, c in ipairs(scroll:GetChildren()) do
		if not c:IsA("UIListLayout") then
			c:Destroy()
		end
	end
	scroll.Position = defaultScrollPos
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
end

local function buildIndexGrid(idxData, filterRarity)
	for _, c in ipairs(scroll:GetChildren()) do
		if not c:IsA("UIGridLayout") and not c:IsA("UIListLayout") then
			c:Destroy()
		end
	end

	local firstShown = false
	for _, sp in ipairs(FishConfig.Species) do
		if filterRarity == "Tất cả" or sp.Rarity == filterRarity then
			local rec = idxData[sp.Id]
			local rInfo = RarityConfig.Tiers[sp.Rarity] or RarityConfig.Tiers["Common"]

			local card = Instance.new("TextButton")
			card.Name = "Card_" .. sp.Id
			card.Text = ""
			card.AutoButtonColor = true
			card.BackgroundColor3 = rec and Color3.fromRGB(20, 36, 62) or Color3.fromRGB(14, 20, 32)
			card.Parent = scroll
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 3)

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = rec and 2 or 1
			stroke.Color = rec and rInfo.Color or Color3.fromRGB(45, 58, 78)
			stroke.Parent = card

			local badge = Instance.new("TextLabel")
			badge.Position = UDim2.fromOffset(6, 4)
			badge.Size = UDim2.new(1, -12, 0, 16)
			badge.BackgroundTransparency = 1
			badge.Font = Enum.Font.GothamBold
			badge.TextSize = 10
			badge.TextXAlignment = Enum.TextXAlignment.Left
			badge.TextColor3 = rInfo.Color
			badge.Text = string.upper(sp.Rarity)
			badge.Parent = card

			local cardVp = Instance.new("ViewportFrame")
			cardVp.Position = UDim2.fromOffset(6, 20)
			cardVp.Size = UDim2.new(1, -12, 0, 82)
			cardVp.BackgroundColor3 = Color3.fromRGB(10, 18, 32)
			cardVp.BackgroundTransparency = 0.25
			cardVp.Parent = card
			Instance.new("UICorner", cardVp).CornerRadius = UDim.new(0, 2)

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

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Position = UDim2.fromOffset(6, 104)
			nameLbl.Size = UDim2.new(1, -12, 0, 20)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBold
			nameLbl.TextSize = 12
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.TextColor3 = rec and Color3.fromRGB(240, 248, 255) or Color3.fromRGB(110, 125, 145)
			nameLbl.Text = rec and sp.Name or "???"
			nameLbl.Parent = card

			local statLbl = Instance.new("TextLabel")
			statLbl.Position = UDim2.fromOffset(6, 124)
			statLbl.Size = UDim2.new(1, -12, 0, 18)
			statLbl.BackgroundTransparency = 1
			statLbl.Font = Enum.Font.GothamMedium
			statLbl.TextSize = 11
			statLbl.TextColor3 = rec and Color3.fromRGB(115, 245, 155) or Color3.fromRGB(85, 98, 118)
			statLbl.Text = rec and string.format("+%d$/s", rec.BestIncome or sp.Income) or "Chưa bắt được"
			statLbl.Parent = card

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

local function openModal(kind)
	clearScroll()
	previewBox.Visible = (kind == "Index")
	scroll.Size = (kind == "Index") and UDim2.new(1, -236, 1, -98) or UDim2.new(1, -28, 1, -64)

	local res = getDataFunc:InvokeServer()
	local data = res and res.Data
	local lb = res and res.Leaderboard or {}

	if kind == "Shop" then
		mTitle.Text = "CỬA HÀNG TRANG BỊ ĐẠI DƯƠNG"
		for _, g in ipairs(GearConfig.Items) do
			local owned = false
			if data and data.OwnedGear then
				for _, id in ipairs(data.OwnedGear) do
					if id == g.Id then owned = true break end
				end
			end
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 62)
			row.BackgroundColor3 = Color3.fromRGB(22, 38, 62)
			row.Parent = scroll
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 9)

			local lbl = Instance.new("TextLabel")
			lbl.Position = UDim2.fromOffset(12, 4)
			lbl.Size = UDim2.new(1, -126, 1, -8)
			lbl.BackgroundTransparency = 1
			lbl.TextColor3 = Color3.fromRGB(235, 245, 255)
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 13
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextWrapped = true
			lbl.Text = g.Name .. "\n" .. g.Description
			lbl.Parent = row

			local btn = Instance.new("TextButton")
			btn.AnchorPoint = Vector2.new(1, 0.5)
			btn.Position = UDim2.new(1, -10, 0.5, 0)
			btn.Size = UDim2.fromOffset(100, 36)
			btn.BackgroundColor3 = owned and Color3.fromRGB(68, 82, 102) or Color3.fromRGB(45, 175, 115)
			btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 13
			btn.Text = owned and "ĐÃ CÓ" or ("$" .. g.Price)
			btn.Parent = row
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
			if not owned then
				btn.MouseButton1Click:Connect(function()
					actionRemote:FireServer("BuyGear", g.Id)
					modal.Visible = false
				end)
			end
		end
	elseif kind == "Rebirth" then
		mTitle.Text = "HỆ THỐNG REBIRTH"
		local curReb = data and data.Rebirths or 0
		local nextReq = RebirthConfig.GetNext(curReb)
		local info = Instance.new("TextLabel")
		info.Size = UDim2.new(1, -8, 0, 170)
		info.BackgroundColor3 = Color3.fromRGB(22, 36, 60)
		info.TextColor3 = Color3.fromRGB(240, 245, 255)
		info.Font = Enum.Font.GothamBold
		info.TextSize = 15
		info.TextWrapped = true
		if nextReq then
			info.Text = string.format("Cấp Rebirth hiện tại: %d\n\nYêu cầu Rebirth %d:\n• Tiền: $%d\n• Sinh vật tối thiểu: %s\n\nPhần thưởng vĩnh viễn:\n%s",
				curReb, nextReq.Level, nextReq.CashRequired, nextReq.MinRarity, nextReq.UnlockNote)
		else
			info.Text = "Bạn đã đạt cấp Rebirth tối đa (" .. curReb .. ")!"
		end
		info.Parent = scroll
		Instance.new("UICorner", info).CornerRadius = UDim.new(0, 10)

		if nextReq then
			local rbBtn = Instance.new("TextButton")
			rbBtn.Size = UDim2.new(1, -8, 0, 44)
			rbBtn.BackgroundColor3 = Color3.fromRGB(140, 75, 215)
			rbBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			rbBtn.Font = Enum.Font.GothamBold
			rbBtn.TextSize = 16
			rbBtn.Text = "THỰC HIỆN REBIRTH"
			rbBtn.Parent = scroll
			Instance.new("UICorner", rbBtn).CornerRadius = UDim.new(0, 9)
			rbBtn.MouseButton1Click:Connect(function()
				actionRemote:FireServer("DoRebirth")
				modal.Visible = false
			end)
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

		-- Temporarily detach UIListLayout and use UIGridLayout for card grid
		local listLayout = scroll:FindFirstChildOfClass("UIListLayout")
		if listLayout then
			listLayout.Parent = nil
		end
		indexGridLayout = Instance.new("UIGridLayout")
		indexGridLayout.CellSize = UDim2.fromOffset(136, 152)
		indexGridLayout.CellPadding = UDim2.fromOffset(8, 8)
		indexGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
		indexGridLayout.Parent = scroll

		scroll.Position = UDim2.new(defaultScrollPos.X.Scale, defaultScrollPos.X.Offset, 0, 90)

		-- Rarity Filter Bar
		indexFilterBar = Instance.new("ScrollingFrame")
		indexFilterBar.Name = "IndexFilterBar"
		indexFilterBar.Position = UDim2.new(defaultScrollPos.X.Scale, defaultScrollPos.X.Offset, 0, 52)
		indexFilterBar.Size = UDim2.new(1, -236, 0, 32)
		indexFilterBar.BackgroundTransparency = 1
		indexFilterBar.ScrollBarThickness = 2
		indexFilterBar.ScrollingDirection = Enum.ScrollingDirection.X
		indexFilterBar.AutomaticCanvasSize = Enum.AutomaticSize.X
		indexFilterBar.CanvasSize = UDim2.new(0, 0, 0, 0)
		indexFilterBar.Parent = modal

		local fLayout = Instance.new("UIListLayout")
		fLayout.FillDirection = Enum.FillDirection.Horizontal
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
				btn.BackgroundColor3 = selected and Color3.fromRGB(42, 95, 165) or Color3.fromRGB(20, 32, 54)
			end
		end

		for _, rName in ipairs(filters) do
			local fBtn = Instance.new("TextButton")
			fBtn.Size = UDim2.fromOffset(78, 28)
			fBtn.Font = Enum.Font.GothamBold
			fBtn.TextSize = 11
			local rInfo = RarityConfig.Tiers[rName]
			fBtn.TextColor3 = rInfo and rInfo.Color or Color3.fromRGB(235, 245, 255)
			fBtn.Text = rName
			fBtn.Parent = indexFilterBar
			Instance.new("UICorner", fBtn).CornerRadius = UDim.new(0, 3)
			local fStroke = Instance.new("UIStroke")
			fStroke.Thickness = 1.5
			fStroke.Color = rInfo and rInfo.Color or Color3.fromRGB(90, 130, 185)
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
	elseif kind == "Leaderboard" then
		mTitle.Text = "BẢNG XẾP HẠNG SERVER"
		for rank, entry in ipairs(lb) do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 42)
			row.BackgroundColor3 = Color3.fromRGB(22, 38, 62)
			row.Parent = scroll
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

			local lbl = Instance.new("TextLabel")
			lbl.Position = UDim2.fromOffset(12, 0)
			lbl.Size = UDim2.new(1, -24, 1, 0)
			lbl.BackgroundTransparency = 1
			lbl.TextColor3 = rank == 1 and Color3.fromRGB(255, 220, 85) or Color3.fromRGB(235, 245, 255)
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 14
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Text = string.format("#%d %s • $%d (+%d$/s) • Reb:%d • Trộm:%d", rank, entry.Name, entry.Cash, entry.Income, entry.Rebirths, entry.Steals)
			lbl.Parent = row
		end
	end

	modal.Visible = true
end

menuBar.ShopBtn.MouseButton1Click:Connect(function() openModal("Shop") end)
menuBar.RebirthBtn.MouseButton1Click:Connect(function() openModal("Rebirth") end)
menuBar.IndexBtn.MouseButton1Click:Connect(function() openModal("Index") end)
menuBar.LbBtn.MouseButton1Click:Connect(function() openModal("Leaderboard") end)

local gfxOrder = { "High", "Medium", "Low" }
local gfxIdx = 1
menuBar.GfxBtn.MouseButton1Click:Connect(function()
	gfxIdx = (gfxIdx % #gfxOrder) + 1
	local lvl = gfxOrder[gfxIdx]
	GraphicsSettings.Apply(lvl)
	menuBar.GfxBtn.Text = "Đồ họa: " .. lvl
	showToast("Đã chuyển chất lượng đồ họa: " .. lvl, {95, 210, 255})
end)

modal.CloseBtn.MouseButton1Click:Connect(function() modal.Visible = false end)

gameEvent.OnClientEvent:Connect(function(kind, a, b)
	if kind == "Toast" then
		showToast(a, b)
	elseif kind == "SpecialSpawn" then
		eventBanner.Text = "🌊 " .. string.upper(tostring(a)) .. ": " .. tostring(b) .. " VỪA XUẤT HIỆN!"
		eventBanner.Visible = true
		task.delay(3.5, function()
			eventBanner.Visible = false
		end)
	end
end)
