local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("FishRemotes")
local adminCheck = remotes:WaitForChild("AdminCheck", 25)
local adminAction = remotes:WaitForChild("AdminAction", 25)
if not adminCheck or not adminAction then return end

local ok, allowed = pcall(function() return adminCheck:InvokeServer() end)
if not ok or not allowed then return end

local pg = player:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "AdminPanelHUD"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 50
gui.Parent = pg

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = parent
	return c
end

local function stroke(parent, col, th)
	local s = Instance.new("UIStroke")
	s.Color = col or Color3.fromRGB(255, 200, 65)
	s.Thickness = th or 2
	s.Parent = parent
	return s
end

-- Floating Top-Right Admin Toggle Button
local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "AdminToggleBtn"
toggleBtn.AnchorPoint = Vector2.new(1, 0)
toggleBtn.Position = UDim2.new(1, -18, 0, 14)
toggleBtn.Size = UDim2.fromOffset(132, 38)
toggleBtn.BackgroundColor3 = Color3.fromRGB(24, 30, 52)
toggleBtn.Font = Enum.Font.FredokaOne
toggleBtn.TextSize = 18
toggleBtn.TextColor3 = Color3.fromRGB(255, 220, 75)
toggleBtn.Text = "⚡ ADMIN (F2)"
toggleBtn.Parent = gui
corner(toggleBtn, 12)
stroke(toggleBtn, Color3.fromRGB(255, 200, 60), 2)

-- Main Admin Panel
local panel = Instance.new("Frame")
panel.Name = "AdminPanel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.new(0.5, 0, 0.5, 0)
panel.Size = UDim2.fromOffset(560, 420)
panel.BackgroundColor3 = Color3.fromRGB(14, 20, 34)
panel.BackgroundTransparency = 0.04
panel.Visible = false
panel.Parent = gui
corner(panel, 16)
stroke(panel, Color3.fromRGB(255, 205, 70), 2.5)

local panelScale = Instance.new("UIScale")
panelScale.Scale = 1
panelScale.Parent = panel

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = Color3.fromRGB(22, 32, 56)
header.BorderSizePixel = 0
header.Parent = panel
corner(header, 16)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(16, 0)
title.Size = UDim2.new(0.65, 0, 1, 0)
title.Font = Enum.Font.FredokaOne
title.TextSize = 22
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(255, 225, 85)
title.Text = "⚡ BẢNG ĐIỀU KHIỂN ADMIN"
title.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.AnchorPoint = Vector2.new(1, 0.5)
closeBtn.Position = UDim2.new(1, -12, 0.5, 0)
closeBtn.Size = UDim2.fromOffset(34, 34)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 65, 75)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Text = "X"
closeBtn.Parent = header
corner(closeBtn, 10)

-- Target Player Bar
local targetName = player.Name
local targetBar = Instance.new("Frame")
targetBar.Position = UDim2.fromOffset(14, 56)
targetBar.Size = UDim2.new(1, -28, 0, 34)
targetBar.BackgroundColor3 = Color3.fromRGB(20, 28, 48)
targetBar.Parent = panel
corner(targetBar, 10)

local targetLbl = Instance.new("TextLabel")
targetLbl.BackgroundTransparency = 1
targetLbl.Position = UDim2.fromOffset(12, 0)
targetLbl.Size = UDim2.new(0.68, 0, 1, 0)
targetLbl.Font = Enum.Font.GothamBold
targetLbl.TextSize = 14
targetLbl.TextXAlignment = Enum.TextXAlignment.Left
targetLbl.TextColor3 = Color3.fromRGB(165, 235, 255)
targetLbl.Text = "Mục tiêu: " .. targetName .. " (Bạn)"
targetLbl.Parent = targetBar

local cycleTargetBtn = Instance.new("TextButton")
cycleTargetBtn.AnchorPoint = Vector2.new(1, 0.5)
cycleTargetBtn.Position = UDim2.new(1, -6, 0.5, 0)
cycleTargetBtn.Size = UDim2.fromOffset(126, 26)
cycleTargetBtn.BackgroundColor3 = Color3.fromRGB(45, 115, 215)
cycleTargetBtn.Font = Enum.Font.GothamBold
cycleTargetBtn.TextSize = 13
cycleTargetBtn.TextColor3 = Color3.new(1, 1, 1)
cycleTargetBtn.Text = "🔄 Đổi người chơi"
cycleTargetBtn.Parent = targetBar
corner(cycleTargetBtn, 8)

local function updateTargetLabel()
	local suffix = (targetName == player.Name) and " (Bạn)" or ""
	targetLbl.Text = "Mục tiêu: " .. targetName .. suffix
end

cycleTargetBtn.MouseButton1Click:Connect(function()
	local list = Players:GetPlayers()
	if #list == 0 then return end
	local idx = 1
	for i, p in ipairs(list) do
		if p.Name == targetName then idx = i break end
	end
	local nextP = list[(idx % #list) + 1]
	targetName = nextP.Name
	updateTargetLabel()
end)

-- Tab Bar
local tabBar = Instance.new("Frame")
tabBar.Position = UDim2.fromOffset(14, 98)
tabBar.Size = UDim2.new(1, -28, 0, 34)
tabBar.BackgroundTransparency = 1
tabBar.Parent = panel
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)
tabLayout.Parent = tabBar

local contentHolder = Instance.new("Frame")
contentHolder.Position = UDim2.fromOffset(14, 140)
contentHolder.Size = UDim2.new(1, -28, 1, -154)
contentHolder.BackgroundColor3 = Color3.fromRGB(18, 25, 42)
contentHolder.Parent = panel
corner(contentHolder, 12)

local pages = {}
local tabButtons = {}
local function switchTab(tabId)
	for id, pgFrame in pairs(pages) do
		pgFrame.Visible = (id == tabId)
	end
	for id, b in pairs(tabButtons) do
		b.BackgroundColor3 = (id == tabId) and Color3.fromRGB(245, 175, 40) or Color3.fromRGB(30, 42, 70)
		b.TextColor3 = (id == tabId) and Color3.fromRGB(20, 22, 30) or Color3.fromRGB(220, 232, 250)
	end
end

local function makeTab(id, label)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.25, -5, 1, 0)
	b.BackgroundColor3 = Color3.fromRGB(30, 42, 70)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.TextColor3 = Color3.fromRGB(220, 232, 250)
	b.Text = label
	b.Parent = tabBar
	corner(b, 8)
	tabButtons[id] = b

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -16, 1, -16)
	scroll.Position = UDim2.fromOffset(8, 8)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollBarThickness = 5
	scroll.Visible = false
	scroll.Parent = contentHolder
	pages[id] = scroll

	b.MouseButton1Click:Connect(function() switchTab(id) end)
	return scroll
end

local function makeBtn(parent, text, col, size, onClick)
	local b = Instance.new("TextButton")
	b.Size = size or UDim2.fromOffset(120, 34)
	b.BackgroundColor3 = col or Color3.fromRGB(45, 135, 225)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Text = text
	b.TextWrapped = true
	b.Parent = parent
	corner(b, 8)
	b.MouseButton1Click:Connect(onClick)
	return b
end

local function makeRow(parent, order, h)
	local row = Instance.new("Frame")
	row.LayoutOrder = order
	row.Size = UDim2.new(1, -8, 0, h or 36)
	row.BackgroundTransparency = 1
	row.Parent = parent
	local hl = Instance.new("UIListLayout")
	hl.FillDirection = Enum.FillDirection.Horizontal
	hl.Padding = UDim.new(0, 8)
	hl.VerticalAlignment = Enum.VerticalAlignment.Center
	hl.Parent = row
	return row
end

local function makeSectionTitle(parent, order, text)
	local l = Instance.new("TextLabel")
	l.LayoutOrder = order
	l.Size = UDim2.new(1, -8, 0, 22)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.TextSize = 13
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = Color3.fromRGB(165, 200, 235)
	l.Text = text
	l.Parent = parent
end

-- === TAB 1: TIỀN & CHỈ SỐ ===
local pStats = makeTab("Stats", "💰 Tiền & Chỉ Số")
local sl1 = Instance.new("UIListLayout", pStats)
sl1.Padding = UDim.new(0, 8)

makeSectionTitle(pStats, 1, "Cộng Tiền Nhanh:")
local rCash = makeRow(pStats, 2, 36)
makeBtn(rCash, "+$1,000", Color3.fromRGB(38, 168, 95), UDim2.fromOffset(115, 34), function() adminAction:FireServer("AddCash", {Target = targetName, Amount = 1000}) end)
makeBtn(rCash, "+$50,000", Color3.fromRGB(32, 155, 115), UDim2.fromOffset(115, 34), function() adminAction:FireServer("AddCash", {Target = targetName, Amount = 50000}) end)
makeBtn(rCash, "+$1,000,000", Color3.fromRGB(28, 140, 175), UDim2.fromOffset(122, 34), function() adminAction:FireServer("AddCash", {Target = targetName, Amount = 1000000}) end)
makeBtn(rCash, "+$100M", Color3.fromRGB(190, 125, 25), UDim2.fromOffset(115, 34), function() adminAction:FireServer("AddCash", {Target = targetName, Amount = 100000000}) end)

local rCustomCash = makeRow(pStats, 3, 36)
local cashBox = Instance.new("TextBox")
cashBox.Size = UDim2.fromOffset(220, 34)
cashBox.BackgroundColor3 = Color3.fromRGB(28, 38, 62)
cashBox.Font = Enum.Font.GothamBold
cashBox.TextSize = 14
cashBox.TextColor3 = Color3.new(1, 1, 1)
cashBox.PlaceholderText = "Nhập số tiền bất kỳ..."
cashBox.Text = ""
cashBox.Parent = rCustomCash
corner(cashBox, 8)
makeBtn(rCustomCash, "Cộng Tiền", Color3.fromRGB(45, 165, 95), UDim2.fromOffset(120, 34), function()
	local n = tonumber(cashBox.Text)
	if n then adminAction:FireServer("AddCash", {Target = targetName, Amount = n}) end
end)
makeBtn(rCustomCash, "Đặt Đúng Số", Color3.fromRGB(70, 120, 220), UDim2.fromOffset(120, 34), function()
	local n = tonumber(cashBox.Text)
	if n then adminAction:FireServer("SetCash", {Target = targetName, Amount = n}) end
end)

makeSectionTitle(pStats, 4, "Rebirth, Khiên & Trang Bị:")
local rReb = makeRow(pStats, 5, 36)
makeBtn(rReb, "+1 Rebirth", Color3.fromRGB(145, 70, 225), UDim2.fromOffset(115, 34), function() adminAction:FireServer("AddRebirth", {Target = targetName, Amount = 1}) end)
makeBtn(rReb, "+5 Rebirth (Full)", Color3.fromRGB(175, 65, 200), UDim2.fromOffset(130, 34), function() adminAction:FireServer("AddRebirth", {Target = targetName, Amount = 5}) end)
makeBtn(rReb, "Bật Khiên 120s", Color3.fromRGB(35, 165, 205), UDim2.fromOffset(120, 34), function() adminAction:FireServer("ToggleShield", {Target = targetName, Enable = true}) end)
makeBtn(rReb, "Tắt Khiên", Color3.fromRGB(200, 75, 75), UDim2.fromOffset(105, 34), function() adminAction:FireServer("ToggleShield", {Target = targetName, Enable = false}) end)

makeSectionTitle(pStats, 6, "Tốc Độ Chạy & Vũ Khí:")
local rSpd = makeRow(pStats, 7, 36)
makeBtn(rSpd, "Speed 22", Color3.fromRGB(55, 85, 130), UDim2.fromOffset(100, 34), function() adminAction:FireServer("SetSpeed", {Target = targetName, Speed = 22}) end)
makeBtn(rSpd, "Speed 45", Color3.fromRGB(50, 130, 210), UDim2.fromOffset(100, 34), function() adminAction:FireServer("SetSpeed", {Target = targetName, Speed = 45}) end)
makeBtn(rSpd, "Speed 80", Color3.fromRGB(220, 125, 35), UDim2.fromOffset(100, 34), function() adminAction:FireServer("SetSpeed", {Target = targetName, Speed = 80}) end)
makeBtn(rSpd, "🔱 Full Vũ Khí", Color3.fromRGB(215, 155, 35), UDim2.fromOffset(165, 34), function() adminAction:FireServer("GiveAllGear", {Target = targetName}) end)

-- === TAB 2: SPAWN CÁ ===
local pFish = makeTab("Fish", "🐟 Spawn Cá")
local sl2 = Instance.new("UIListLayout", pFish)
sl2.Padding = UDim.new(0, 8)

makeSectionTitle(pFish, 1, "Triệu Hồi Nhanh Theo Bậc Hiếm (Ra Sông):")
local rT1 = makeRow(pFish, 2, 34)
makeBtn(rT1, "Common", Color3.fromRGB(115, 130, 145), UDim2.fromOffset(115, 32), function() adminAction:FireServer("SpawnRarity", {Rarity = "Common"}) end)
makeBtn(rT1, "Rare", Color3.fromRGB(55, 145, 235), UDim2.fromOffset(115, 32), function() adminAction:FireServer("SpawnRarity", {Rarity = "Rare"}) end)
makeBtn(rT1, "Epic", Color3.fromRGB(155, 65, 225), UDim2.fromOffset(115, 32), function() adminAction:FireServer("SpawnRarity", {Rarity = "Epic"}) end)
makeBtn(rT1, "Legendary", Color3.fromRGB(220, 160, 30), UDim2.fromOffset(115, 32), function() adminAction:FireServer("SpawnRarity", {Rarity = "Legendary"}) end)

local rT2 = makeRow(pFish, 3, 34)
makeBtn(rT2, "Mythic", Color3.fromRGB(225, 55, 105), UDim2.fromOffset(115, 32), function() adminAction:FireServer("SpawnRarity", {Rarity = "Mythic"}) end)
makeBtn(rT2, "Sea God", Color3.fromRGB(15, 185, 175), UDim2.fromOffset(115, 32), function() adminAction:FireServer("SpawnRarity", {Rarity = "Sea God"}) end)
makeBtn(rT2, "Secret", Color3.fromRGB(225, 80, 30), UDim2.fromOffset(115, 32), function() adminAction:FireServer("SpawnRarity", {Rarity = "Secret"}) end)
makeBtn(rT2, "👑 OG (33 studs)", Color3.fromRGB(220, 175, 25), UDim2.fromOffset(115, 32), function() adminAction:FireServer("SpawnRarity", {Rarity = "OG"}) end)

makeSectionTitle(pFish, 4, "Chọn Đúng Loài Cá (trong 150 loài) & Đột Biến:")
local selectedMut = "Normal"
local rSpec = makeRow(pFish, 5, 36)
local fishBox = Instance.new("TextBox")
fishBox.Size = UDim2.fromOffset(230, 34)
fishBox.BackgroundColor3 = Color3.fromRGB(28, 38, 62)
fishBox.Font = Enum.Font.GothamBold
fishBox.TextSize = 14
fishBox.TextColor3 = Color3.new(1, 1, 1)
fishBox.PlaceholderText = "VD: leviathan, megalodon, orca..."
fishBox.Text = "leviathan"
fishBox.Parent = rSpec
corner(fishBox, 8)

local tides=require(ReplicatedStorage.Modules.Config.MutationConfig)
local chosen={}
local reset=makeBtn(rSpec,"Xóa đột biến",Color3.fromRGB(100,75,185),UDim2.fromOffset(218,34),function() end)
local buttons={}
local function sync()
 selectedMut=tides.Resolve(table.concat(chosen,"+")).Name
 reset.Text="Xóa  •  "..#chosen.."/3  "..tides.Resolve(selectedMut).Icons
 for id,b in buttons do
  b.BackgroundColor3=table.find(chosen,id) and Color3.fromHex("157A79") or Color3.fromHex("293957")
 end
end
reset.MouseButton1Click:Connect(function() table.clear(chosen) sync() end)
makeSectionTitle(pFish,20,"Chọn tối đa 3 đột biến, nhấn lần nữa để bỏ")
local row
for i,m in tides.List do
 if i==1 then continue end
 if (i-2)%3==0 then row=makeRow(pFish,21+math.floor((i-2)/3),37) end
 buttons[m.Name]=makeBtn(row,m.Icon.." "..m.Title,Color3.fromHex("293957"),UDim2.fromOffset(152,34),function()
  local j=table.find(chosen,m.Name)
  if j then table.remove(chosen,j) elseif #chosen<3 then table.insert(chosen,m.Name) end
  sync()
 end)
end
sync()

local rSpecAct = makeRow(pFish, 6, 36)
makeBtn(rSpecAct, "🎁 Tặng Vào Bể", Color3.fromRGB(40, 175, 110), UDim2.fromOffset(155, 34), function()
	adminAction:FireServer("SpawnSpecific", {Query = fishBox.Text, Mutation = selectedMut, Target = targetName, Mode = "tank"})
end)
makeBtn(rSpecAct, "🌊 Gọi Ra Sông", Color3.fromRGB(45, 130, 225), UDim2.fromOffset(155, 34), function()
	adminAction:FireServer("SpawnSpecific", {Query = fishBox.Text, Mutation = selectedMut, Target = targetName, Mode = "river"})
end)
makeBtn(rSpecAct, "🧹 Xóa Cá Sông", Color3.fromRGB(190, 65, 75), UDim2.fromOffset(155, 34), function()
	adminAction:FireServer("ClearRiver", {})
end)

-- === TAB 3: SỰ KIỆN ===
local pEvents = makeTab("Events", "🎉 Sự Kiện")
local sl3 = Instance.new("UIListLayout", pEvents)
sl3.Padding = UDim.new(0, 10)

makeSectionTitle(pEvents, 1, "🔥 ADMIN ABUSE (Cho Mọi Người Trong Server):")
local rEv1 = makeRow(pEvents, 2, 38)
makeBtn(rEv1, "🌩️ Mưa 10 Cá Siêu Hiếm", Color3.fromRGB(215, 145, 30), UDim2.fromOffset(235, 36), function()
	adminAction:FireServer("RareRain", {Mode = "rare"})
end)
makeBtn(rEv1, "👑 Bão 5 Con OG / Secret", Color3.fromRGB(220, 60, 95), UDim2.fromOffset(235, 36), function()
	adminAction:FireServer("RareRain", {Mode = "og"})
end)

local rEvAbuse = makeRow(pEvents, 3, 38)
makeBtn(rEvAbuse, "💸 Phát $100K Cả Server", Color3.fromRGB(35, 175, 105), UDim2.fromOffset(155, 36), function()
	adminAction:FireServer("AbuseCashAll", {Amount = 100000})
end)
makeBtn(rEvAbuse, "⚡ Siêu Tốc Cả Server", Color3.fromRGB(35, 145, 225), UDim2.fromOffset(155, 36), function()
	adminAction:FireServer("AbuseSpeedAll", {Speed = 55})
end)
makeBtn(rEvAbuse, "🔓 Mở Khóa All Căn Cứ", Color3.fromRGB(210, 60, 75), UDim2.fromOffset(155, 36), function()
	adminAction:FireServer("AbuseUnlockAll", {})
end)

local rEv2 = makeRow(pEvents, 4, 36)
makeBtn(rEv2, "⏳ Ép Ra Cá Hiếm Pity Sau 3s", Color3.fromRGB(35, 165, 185), UDim2.fromOffset(235, 34), function()
	adminAction:FireServer("TriggerPityNow", {})
end)

makeSectionTitle(pEvents, 5, "Phát Banner Thông Báo Toàn Server:")
local rBc = makeRow(pEvents, 6, 38)
local bcBox = Instance.new("TextBox")
bcBox.Size = UDim2.fromOffset(330, 36)
bcBox.BackgroundColor3 = Color3.fromRGB(28, 38, 62)
bcBox.Font = Enum.Font.GothamBold
bcBox.TextSize = 14
bcBox.TextColor3 = Color3.new(1, 1, 1)
bcBox.PlaceholderText = "Gõ thông báo gửi toàn server..."
bcBox.Text = ""
bcBox.Parent = rBc
corner(bcBox, 8)
makeBtn(rBc, "📢 Gửi Ngay", Color3.fromRGB(230, 150, 35), UDim2.fromOffset(140, 36), function()
	if bcBox.Text ~= "" then
		adminAction:FireServer("Broadcast", {Message = bcBox.Text})
		bcBox.Text = ""
	end
end)

-- === TAB 4: NGƯỜI CHƠI ===
makeSectionTitle(pEvents,7,"ĐỘT BIẾN  •  150 GIÂY  /  MÁY CHỦ NÀY")
local tideRow
for i,id in tides.Events do
 if i%3==1 then tideRow=makeRow(pEvents,8+math.floor(i/3),38) end
 local m=tides.ByName[id]
 makeBtn(tideRow,m.Title.."  "..tides.Chance[id]/100 .."%",m.Color:Lerp(Color3.fromHex("172346"),.53),UDim2.fromOffset(155,34),function()
  adminAction:FireServer("Tide",{Name=id})
 end)
end
makeBtn(tideRow,"Dừng sự kiện",Color3.fromHex("A83C58"),UDim2.fromOffset(155,34),function() adminAction:FireServer("Tide",{Name="Stop"}) end)
local pPlayers = makeTab("Players", "👥 Người Chơi")
local sl4 = Instance.new("UIListLayout", pPlayers)
sl4.Padding = UDim.new(0, 6)

local function refreshPlayers()
	for _, c in ipairs(pPlayers:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	for idx, p in ipairs(Players:GetPlayers()) do
		local row = makeRow(pPlayers, idx, 36)
		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.fromOffset(175, 34)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.TextSize = 14
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.TextColor3 = Color3.fromRGB(235, 245, 255)
		nameLbl.Text = p.Name .. (p == player and " (Bạn)" or "")
		nameLbl.Parent = row

		makeBtn(row, "Chọn", Color3.fromRGB(50, 155, 110), UDim2.fromOffset(68, 30), function()
			targetName = p.Name
			updateTargetLabel()
		end)
		makeBtn(row, "Tới gần", Color3.fromRGB(45, 125, 215), UDim2.fromOffset(75, 30), function()
			adminAction:FireServer("TeleportTo", {Target = p.Name})
		end)
		makeBtn(row, "Kéo về", Color3.fromRGB(155, 90, 220), UDim2.fromOffset(72, 30), function()
			adminAction:FireServer("BringPlayer", {Target = p.Name})
		end)
		if p ~= player then
			makeBtn(row, "Kick", Color3.fromRGB(205, 55, 65), UDim2.fromOffset(60, 30), function()
				adminAction:FireServer("KickPlayer", {Target = p.Name})
			end)
		end
	end
end
Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(refreshPlayers)
refreshPlayers()

switchTab("Stats")

local isOpen = false
local function setOpen(v)
	isOpen = v
	if v then
		refreshPlayers()
		panel.Visible = true
		panelScale.Scale = 0.88
		TweenService:Create(panelScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	else
		local tw = TweenService:Create(panelScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.9 })
		tw:Play()
		tw.Completed:Connect(function()
			if not isOpen then panel.Visible = false end
		end)
	end
end

toggleBtn.MouseButton1Click:Connect(function() setOpen(not isOpen) end)
closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)
UserInputService.InputBegan:Connect(function(inp, gp)
	if not gp and inp.KeyCode == Enum.KeyCode.F2 then
		setOpen(not isOpen)
	end
end)
player.Chatted:Connect(function(msg)
	local m = string.lower(msg)
	if m == "/admin" or m == "!admin" then
		setOpen(not isOpen)
	end
end)
