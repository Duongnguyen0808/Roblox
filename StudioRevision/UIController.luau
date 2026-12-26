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
local BaseConfig = require(Modules:WaitForChild("Config"):WaitForChild("BaseConfig"))
local FishRegistry = require(Modules:WaitForChild("Fish"):WaitForChild("FishRegistry"))
local RarityConfig = require(Modules:WaitForChild("Config"):WaitForChild("RarityConfig"))
local GearConfig = require(Modules:WaitForChild("Config"):WaitForChild("GearConfig"))
local RebirthConfig = require(Modules:WaitForChild("Config"):WaitForChild("RebirthConfig"))
local GraphicsSettings = require(Modules:WaitForChild("Config"):WaitForChild("GraphicsSettings"))

local remotes = ReplicatedStorage:WaitForChild("FishRemotes")
local gameEvent = remotes:WaitForChild("GameEvent")
local actionRemote = remotes:WaitForChild("PlayerAction")
local getDataFunc = remotes:WaitForChild("GetPlayerData")

local screens=gui:WaitForChild("Screens")
local components=require(screens:WaitForChild("Components"))
local gradient,shape,round,rim,lettering=components.gradient,components.shape,components.round,components.rim,components.lettering
task.spawn(require(screens:WaitForChild("Notifications")))
task.spawn(require(screens:WaitForChild("Earnings")),player,remotes:WaitForChild("GameEvent"))
local function shade(obj)
	local shadow = Instance.new("Frame")
	shadow.Name = "Depth"
	shadow.AnchorPoint = obj.AnchorPoint
	local limit = obj:FindFirstChildOfClass("UISizeConstraint")
	if limit then limit:Clone().Parent = shadow end
	shadow.BackgroundColor3 = Color3.fromHex("031730")
	shadow.BackgroundTransparency = .48
	shadow.BorderSizePixel = 0
	shadow.ZIndex = obj.ZIndex-1
	Instance.new("UICorner",shadow).CornerRadius = UDim.new(0,15)
	local function sync()
		shadow.Position = obj.Position + UDim2.fromOffset(0,5)
		shadow.Size = obj.Size
		shadow.Visible = obj.Visible
	end
	for _,key in {"Position","Size","Visible"} do obj:GetPropertyChangedSignal(key):Connect(sync) end
	sync()
	shadow.Parent = gui
end
for _,panel in {topBar,modal,previewBox} do
	panel.BackgroundColor3 = Color3.new(1,1,1)
	gradient(panel,"FFFFFF","C9F6FF")
	local line = panel:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke",panel)
	line.Color = Color3.fromHex("65DCD9")
	line.Transparency = .32
	line.Thickness = 1.5
end
shade(topBar)
shade(modal)
local rgb = Color3.fromHex
topBar.Size=UDim2.new(.94,0,0,58)
topBar.UISizeConstraint.MaxSize=Vector2.new(680,58)
topBar.UIListLayout.Padding=UDim.new(.012,0)
local Art=require(Modules:WaitForChild("UI"):WaitForChild("Art"))
topBar.Visible=false
local wallet=Instance.new("Frame",gui)
wallet.Name="Wallet"
wallet.AnchorPoint=Vector2.new(0,1) wallet.Size=UDim2.fromOffset(245,92)
wallet.Position=UDim2.new(0,12,1,-12)
wallet.BackgroundTransparency=1
local walletScale=Instance.new("UIScale",wallet)
local function coin(parent,blue)
	local col=blue and "9B57F5" or "EE9115"
	local face=blue and "C185FF" or "FFCA36"
	shape(parent,2,2,42,42,"081329",22)
	shape(parent,5,5,36,36,col,18)
	shape(parent,6,5,34,31,face,17)
	if blue then
		shape(parent,13,12,20,20,"7841DF",10)
		shape(parent,16,15,14,14,"BD9DFF",3,45)
		shape(parent,21,11,4,21,"FFFFFF",2)
		shape(parent,16,18,14,4,"FFFFFF",2)
	else
		shape(parent,10,9,26,24,"FFEE8A",12)
		lettering(parent,8,5,30,30,"$",25,rgb("AE5D14"))
	end
	shape(parent,8,7,8,4,"FFFFFF",2,-28)
end
for i,l in {cashLbl,rebLbl} do
	local row=shape(wallet,0,(i-1)*46,229,42,"091C36",13)
	row.BackgroundTransparency=0
    row.BackgroundColor3=rgb(i==1 and "FFAD16" or "9952F8")
    gradient(row,"FFFFFF","DDDAFF")
	rim(row,rgb(i==1 and "FFD56C" or "CA94FF"),1.6)
	coin(row,i==2)
	for j,v in {l,i==1 and incLbl or fishCntLbl} do
		v.Parent=row v.AnchorPoint=Vector2.zero v.Position=UDim2.fromOffset(j==1 and 50 or 146,3)
		v.Size=UDim2.fromOffset(j==1 and 95 or 77,36)
		v.BackgroundTransparency=1 v.TextColor3=rgb("FFFFFF")
		v.TextScaled=true v.Font=Enum.Font.FredokaOne
		for _,o in v:GetChildren() do o:Destroy() end
		local outline=Instance.new("UIStroke",v) outline.Color=rgb(i==1 and "87400D" or "52288E") outline.Thickness=1.7
        Instance.new("UITextSizeConstraint",v).MaxTextSize=j==1 and 22 or 15
	end
end
local plus=Instance.new("TextButton",wallet)
plus.Name="BuyCoins" plus.Position=UDim2.fromOffset(227,5) plus.Size=UDim2.fromOffset(32,32) plus.Text="+"
plus.Font=Enum.Font.FredokaOne plus.TextSize=26 plus.TextColor3=rgb("FFFFFF") plus.BackgroundColor3=rgb("0FA77A")
round(plus,10) rim(plus,rgb("09233E"),2)
local function glyph(host,n)
	local function p(x,y,w,h,c,r,a)return shape(host,x,y,w,h,c,r or 3,a) end
	local white="FFFAEA"
	if n==1 then
		p(2,6,38,28,"183A7A",5) p(4,3,16,26,white) p(22,3,16,26,"C1EEFF")
		for i=1,3 do p(7,i*5+4,10,2,"3E98EA") end p(27,3,6,17,"FF6860")
	elseif n==2 then
		p(9,0,23,21,white,10) p(12,3,17,15,"F99734",8) p(3,10,35,25,"FFF5C7",5)
		p(9,17,23,13,"FFB336",5) lettering(host,10,13,21,18,"$",16,rgb("8C4311"))
	elseif n==3 then
		p(4,2,33,33,white,18) p(9,7,23,23,"7D44CD",12) p(14,12,13,13,"FFD86F",3,45) p(3,17,11,10,"FFECAF",2,35)
	elseif n==4 then
		p(3,7,36,15,"FFD246",8) p(7,9,28,9,"D4712B",5) p(10,4,22,21,"FFF399",8)
		p(18,22,6,10,"FFBD20") p(10,30,22,5,white) lettering(host,9,4,24,20,"1",18,rgb("CC691D"))
	elseif n==5 then
		p(6,1,30,34,white,5) p(13,0,16,6,"2D4161")
		for i=1,3 do p(10,i*7+3,5,5,"0FB289") p(18,i*7+4,13,3,"445893") end
	elseif n==6 then
		p(3,8,36,26,"384583",6) p(6,4,30,20,"A8EBFF",5) p(6,19,30,4,"4788F4") p(16,14,10,10,"FFE36E",2,45)
	elseif n==7 then
		p(5,13,32,22,"FFD76C") p(2,9,38,9,white) p(18,10,6,25,"EA406B")
		p(9,0,11,12,white,4,-35) p(22,0,11,12,white,4,35)
	else
		for a=0,135,45 do p(16,1,10,36,white,2,a) end
		p(7,5,28,28,white,14) p(13,11,16,16,"33537D",8)
	end
end
local buttons={
	{"IndexBtn","Index","Sổ cá","1774DB"},{"ShopBtn","Shop","Shop","E9690D"},
	{"RebirthBtn","Rebirth","Tái sinh","903AC7"},{"LbBtn","Leaderboard","Xếp hạng","C4780D"},
	{"QuestBtn","Quests","Nhiệm vụ","079F71"},{"EquipBtn","Equip","Trang bị","345DCF"},
	{"CodeBtn","Codes","Mã quà","D23E69"},{"GfxBtn","Settings","Cài đặt","416183"}
}
local grid=menuBar.UIGridLayout
grid.CellSize=UDim2.fromOffset(127,43)
grid.CellPadding=UDim2.fromOffset(5,5)
grid.FillDirectionMaxCells=2 grid.SortOrder=Enum.SortOrder.LayoutOrder
menuBar.Size=UDim2.fromOffset(261,189)
menuBar.BackgroundTransparency=1
menuBar.AnchorPoint=Vector2.new(0,.5)
for i,def in buttons do
    local btn=menuBar[def[1]]
    btn.LayoutOrder=i btn.BackgroundTransparency=1 btn.Visible=true
    btn.ImageTransparency=0 btn.ScaleType=Enum.ScaleType.Fit
end
local headIcon=shape(modal,12,7,42,36,"FFFFFF",0)
headIcon.BackgroundTransparency=1
mTitle.Position=UDim2.fromOffset(62,10) mTitle.Size=UDim2.new(1,-125,0,33)
mTitle.Font=Enum.Font.FredokaOne mTitle.TextScaled=true
Instance.new("UITextSizeConstraint",mTitle).MaxTextSize=22
local function setSection(kind)
	headIcon:ClearAllChildren()
	for i,v in buttons do if v[2]==kind then glyph(headIcon,i) return end end
	glyph(headIcon,2)
end

local tide = Instance.new("TextLabel")
tide.Name = "TideClock"
tide.AnchorPoint = Vector2.new(.5,1)
tide.Position = UDim2.new(.5,0,1,-72)
tide.Size = UDim2.new(.54,0,0,32)
Instance.new("UISizeConstraint",tide).MaxSize = Vector2.new(345,32)
Instance.new("UICorner",tide).CornerRadius = UDim.new(.5,0)
Instance.new("UITextSizeConstraint",tide).MaxTextSize = 15
tide.BackgroundColor3 = Color3.fromHex("DFFFFB")
tide.BackgroundTransparency = .09
tide.Font = Enum.Font.GothamBold
tide.TextScaled = true
tide.Text = ""
local edge = Instance.new("UIStroke",tide)
edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
edge.Thickness = 1.6
tide.Parent = gui
local function refreshTide()
	local rem = Workspace:GetAttribute("ReefCountdown")
	tide.Visible = rem ~= nil and not modal.Visible
	if not rem then return end
	local sale = rem <= 20 and rem > 0
	edge.Color = Color3.fromHex(sale and "FFCF70" or "63F4DE")
	tide.TextColor3 = rgb(sale and "994300" or "07568C")
	if rem == 0 then tide.Text = "Cá hiếm đang tới!" return end
	tide.Text = string.format(sale and "  TRIỀU VÀNG   •   Cá mới −25%%   |   %ds  " or "  Cá hiếm sau   %d giây  ",rem)
end
Workspace:GetAttributeChangedSignal("ReefCountdown"):Connect(refreshTide)
modal:GetPropertyChangedSignal("Visible"):Connect(refreshTide)
refreshTide()

-- Color Palette (Balanced Deep Ocean Slate)
local THEME = {
	CardBg = Color3.fromRGB(18, 49, 73),
	CardHover = Color3.fromRGB(25, 75, 99),
	CardBorder = Color3.fromRGB(47, 121, 147),
	SubCardBg = Color3.fromRGB(17, 26, 42),
	TextMain = Color3.fromRGB(240, 246, 255),
	TextMuted = Color3.fromRGB(173, 207, 226),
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
	if vpSize.X < 750 then
		menuScale.Scale = math.clamp(math.min(vpSize.X / 900, vpSize.Y / 560), .49, .81)
	elseif vpSize.Y > 0 and vpSize.Y < 500 then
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
for _,def in buttons do
	local btn=menuBar[def[1]]
	bindButtonFeedback(btn,btn.BackgroundColor3,btn.BackgroundColor3:Lerp(Color3.new(1,1,1),.17))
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
local function showToast(msg, rgbTbl)
	toastToken += 1
	local my = toastToken
	local accent = rgbTbl and Color3.fromRGB(rgbTbl[1], rgbTbl[2], rgbTbl[3]) or THEME.Sky
	toast.Text = tostring(msg)
	toast.BackgroundColor3=Color3.fromHex("EEFFF7") toast.TextColor3=Color3.fromHex("086549")
	local stroke = toast:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = accent
		stroke.Transparency = 0.1
	end
	toast.Position = UDim2.new(0.5, 0, 0, 111)
	toast.BackgroundTransparency = 1
	toast.TextTransparency = 1
	toast.Visible = true
	TweenService:Create(toast, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0, 115),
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
	local last=cash.Value
 local pop=ensureScale(cashLbl)
 local function refresh()
        if cash.Value~=last then
            last=cash.Value
            pop.Scale=1.16
            TweenService:Create(pop,TweenInfo.new(.3,Enum.EasingStyle.Back),{Scale=1}):Play()
        end
        cashLbl.Text = "$" .. formatNumber(cash.Value)
		incLbl.Text = "+" .. formatNumber(inc.Value) .. "$/s"
		rebLbl.Text = "REB  " .. tostring(reb.Value)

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
		fishCntLbl.Text = string.format("Cá %d/%d", count, maxSlots)
	end
	cash.Changed:Connect(refresh)
	inc.Changed:Connect(refresh)
	reb.Changed:Connect(refresh)
	player:GetAttributeChangedSignal("BaseId"):Connect(refresh)
	player:GetAttributeChangedSignal("FishCount"):Connect(refresh)
	player:GetAttributeChangedSignal("MaxSlots"):Connect(refresh)
	refresh()
end

local painted={}
local function refreshCards()
 if not modal.Visible then return end
	local y=scroll.CanvasPosition.Y
	local h=scroll.AbsoluteSize.Y
	for _,item in painted do
		if item.box.Parent then
			local dy=item.box.AbsolutePosition.Y-scroll.AbsolutePosition.Y
			if dy>=-200 and dy<=h+125 then
				if not item.image then item.image=Art.Paint(item.box,item.sp) end
			elseif item.image then item.image:Destroy() item.image=nil end
		end
	end
end
scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(refreshCards)
scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(refreshCards)
local function showFishInViewport(sp,rec)
	vp.Visible=false
	local old=previewBox:FindFirstChild("Illustration")
	if old then old:Destroy() end
	local art=Instance.new("Frame",previewBox)
	art.Name="Illustration" art.BackgroundTransparency=1
	art.Position=UDim2.fromOffset(6,6) art.Size=UDim2.new(1,-12,.55,-6)
	Art.Paint(art,sp)
	pvLbl.TextColor3=rgb("16345B") pvLbl.TextScaled=true pvLbl.TextWrapped=true
	pvLbl.Text=string.format("%s\n%s   •   %s\n$%s   /   +$%s/s",sp.Name,sp.Rarity,rec and "Đã bắt" or "Chưa bắt",formatNumber(sp.Price),formatNumber(sp.Income)).."\nAura • "..(sp.Aura or "Biển")
end
local catchToken=0
local function caught(id,mutation,income)
	local sp=FishRegistry.ById[id]
	if not sp then return end
	catchToken+=1
	local token=catchToken
	local prev=gui:FindFirstChild("CatchCard")
	if prev then prev:Destroy() end
	local alert=gui:FindFirstChild("RareSpawnBanner") if alert then alert.Visible=false end
	local card=shape(gui,0,0,324,100,"F4FCFF",16)
	card.Name="CatchCard" card.AnchorPoint=Vector2.new(.5,0)
	card.Position=UDim2.new(.5,0,0,-120)
	local c=RarityConfig.Tiers[sp.Rarity].Color
	rim(card,c,2.5)
	local box=shape(card,4,5,105,90,"CEF5FF",12)
	Art.Paint(box,sp)
	lettering(card,116,7,198,19,"ĐÃ NHẬN  •  "..sp.Rarity,16,c:Lerp(rgb("143B63"),.52))
	lettering(card,116,31,198,31,sp.Name,20,rgb("16345B"))
	lettering(card,116,67,198,21,mutation.."   +$"..formatNumber(income or sp.Income).."/s",16,rgb("008157"))
	TweenService:Create(card,TweenInfo.new(.3,Enum.EasingStyle.Back),{Position=UDim2.new(.5,0,0,54)}):Play()
	task.delay(3,function() if token==catchToken then card:Destroy() end end)
end

local defaultScrollPos = UDim2.fromOffset(16, 60)
local indexFilterBar = nil
local indexGridLayout = nil
local currentIndexFilter = "Tất cả"
local modalScale = ensureScale(modal)
local modalAnimToken = 0
local function bright(panel)
 for _,o in panel:GetDescendants() do
  if o:IsA("TextLabel") or o:IsA("TextBox") or o:IsA("TextButton") then
   o.Font=Enum.Font.FredokaOne
   if o.BackgroundTransparency<.98 and o:IsA("TextButton") then
    if o:GetAttribute("SelectedTab")==true then o.BackgroundColor3=rgb("FFAA15") elseif o.Text=="" then o.BackgroundColor3=rgb("F4FCFF") elseif o==modal.CloseBtn then o.BackgroundColor3=rgb("F05255")
    elseif o.BackgroundColor3.G>o.BackgroundColor3.B and o.BackgroundColor3.G>.48 then o.BackgroundColor3=rgb("16BA60")
    else o.BackgroundColor3=rgb("148CD5") end
    o.TextColor3=rgb("FFFFFF")
    if not o:FindFirstChildOfClass("UICorner") then round(o,9) end
    if not o:GetAttribute("CoralTween") then
     o:SetAttribute("CoralTween",true)
     local sc=ensureScale(o)
     local function zoom(k) TweenService:Create(sc,TweenInfo.new(.12),{Scale=k}):Play() end
     o.MouseEnter:Connect(function() zoom(1.025) end)
     o.MouseLeave:Connect(function() zoom(1) end)
     o.MouseButton1Down:Connect(function() zoom(.94) end)
     o.MouseButton1Up:Connect(function() zoom(1) end)
    end
   else
    if o.BackgroundTransparency<.98 then o.BackgroundColor3=rgb("D7F6FF") end
    o.TextColor3=rgb("16345B")
    if o:IsA("TextBox") then o.PlaceholderColor3=rgb("3675A4") end
   end
   if o.Text:find("đạt cấp Rebirth tối đa") then o.BackgroundTransparency=0 o.BackgroundColor3=rgb("FFDA49") end
   if not o.AutomaticSize or o.AutomaticSize==Enum.AutomaticSize.None then
    if not o.TextScaled and o.TextSize>=12 and not o:IsA("TextBox") then
     Instance.new("UITextSizeConstraint",o).MaxTextSize=o.TextSize
     o.TextScaled=true
    end
   end
  elseif o:IsA("Frame") and not o:IsDescendantOf(headIcon) and not o:FindFirstAncestor("GearIllustration") and o.BackgroundTransparency<.99 then
   o.BackgroundColor3=rgb("F4FCFF")
   if o.Size.Y.Offset>=55 then gradient(o,"FFFFFF","B8EEFF") end
  elseif o:IsA("ScrollingFrame") then
   o.ScrollBarImageColor3=rgb("16BDE5") o.BackgroundColor3=rgb("ECFAFF")
  elseif o:IsA("UIStroke") then o.Color=rgb("15BCE1")
  elseif o:IsA("UIGradient") and o.Parent:IsA("TextLabel") then o.Enabled=false end
 end
end
local titlePlate=shape(modal,5,4,1,47,"17C4F2",14)
titlePlate.Size=UDim2.new(1,-10,0,47)
gradient(titlePlate,"FFFFFF","76B9EE")
titlePlate.ZIndex=1
mTitle.ZIndex=4 modal.CloseBtn.ZIndex=5 headIcon.ZIndex=4
local starter=game:GetService("StarterGui")
local backpackBefore=nil
local function toggleAdmin()
 if modal.Visible then
  backpackBefore=starter:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack)
  starter:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false)
 elseif backpackBefore~=nil then
  starter:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,backpackBefore)
  backpackBefore=nil
 end
 local admin=gui.Parent:FindFirstChild("AdminPanelHUD")
 local b=admin and admin:FindFirstChild("AdminToggleBtn")
 if b then b.Visible=not modal.Visible end
end
modal:GetPropertyChangedSignal("Visible"):Connect(toggleAdmin)
local function fit()
 return math.min(1,gui.AbsoluteSize.X/785,gui.AbsoluteSize.Y/522)
end
local lim=modal:FindFirstChildOfClass("UISizeConstraint")
if lim then lim:Destroy() end
modal.Size=UDim2.fromOffset(752,490)
modal.Position=UDim2.fromScale(.5,.5) modal.AnchorPoint=Vector2.new(.5,.5)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() modalScale.Scale=fit() end)
local query,sortBy="",1
local opts={"Mặc định","Thu nhập ↓","Giá ↓","Đã bắt trước"}
local function lookup(data,sp)
 return data[sp.Id] or data[sp.Id:gsub("^reef_","")] or (sp.Id=="clownfish" and data.ca_he)
end


local function closeModal()
	if not modal.Visible then return end
	modalAnimToken += 1
	local my = modalAnimToken
	TweenService:Create(backdrop, TweenInfo.new(0.15), { BackgroundTransparency = 1 }):Play()
	local tw = TweenService:Create(modalScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = .94*fit() })
	tw:Play()
	tw.Completed:Connect(function()
		if my == modalAnimToken then
			modal.Visible = false
            for _,item in painted do if item.image then item.image:Destroy() item.image=nil end end
			backdrop.Visible = false
		end
	end)
end

local function showModalAnimated(kind)
	for _,obj in scroll:GetChildren() do
		if obj:IsA("Frame") and obj.BackgroundTransparency<1 then round(obj,11) if not obj:FindFirstChildOfClass("UIStroke") then rim(obj,rgb("32577B"),1) end end
	end
	modalAnimToken += 1
	local banner=gui:FindFirstChild("RareSpawnBanner") if banner then banner.Visible=false end
	bright(modal)
 titlePlate.BackgroundColor3=rgb("1CDDF4")
 gradient(titlePlate,"FFFFFF","45B8FF")
 for _,o in headIcon:GetDescendants() do if o:IsA("GuiObject") then o.ZIndex=5 end end
 mTitle.TextColor3=rgb("FFFFFF") mTitle.TextStrokeTransparency=.25 mTitle.TextStrokeColor3=rgb("156AA9")
 if indexFilterBar then for _,b in indexFilterBar:GetChildren() do
 if b:IsA("TextButton") then local chosen=b.Text==currentIndexFilter b.BackgroundColor3=chosen and rgb("067CD9") or rgb("CAF2FF") b.TextColor3=chosen and rgb("FFFFFF") or rgb("16345B") end end end
 if kind=="Settings" then
 for _,v in scroll:GetChildren() do if v:IsA("TextButton") and v:GetAttribute("Level")==GraphicsSettings.CurrentLevel then v.BackgroundColor3=rgb("17BA70") end end
 end
 local wasVisible = modal.Visible
 if wasVisible then modalScale.Scale=fit()*.98 TweenService:Create(modalScale,TweenInfo.new(.14),{Scale=fit()}):Play() end
	backdrop.Visible = true
	modal.Visible = true
    task.defer(refreshCards)
	if not wasVisible then
		backdrop.BackgroundTransparency = 1
		modalScale.Scale = .92*fit()
		TweenService:Create(backdrop, TweenInfo.new(0.18), { BackgroundTransparency = 0.91 }):Play()
		TweenService:Create(modalScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = fit() }):Play()
	else
		backdrop.BackgroundTransparency = 0.91
		modalScale.Scale = fit()
	end
end

local function clearScroll()
 if modal:FindFirstChild("SearchRow") then modal.SearchRow:Destroy() end
	scroll.CanvasSize=UDim2.fromOffset(0,0)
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

local function buildIndexGrid(idxData,filterRarity)
	require(screens:WaitForChild("IndexGrid"))({
		painted=painted,
		scroll=scroll,
		FishRegistry=FishRegistry,
		sortBy=sortBy,
		lookup=lookup,
		idxData=idxData,
		query=query,
		filterRarity=filterRarity,
		RarityConfig=RarityConfig,
		rgb=rgb,
		round=round,
		rim=rim,
		shape=shape,
		gradient=gradient,
		lettering=lettering,
		TweenService=TweenService,
		showFishInViewport=showFishInViewport,
		previewBox=previewBox,
		pvLbl=pvLbl,
		RunService=RunService,
		refreshCards=refreshCards,
	})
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

local function sectionBanner(kind,data)
	local details={
		Rebirth={"Tái sinh","Mở thêm bục và tăng thu nhập",6},
        Equip={"Kho đồ của bạn","Mở Shop để xem thêm trang bị.",4},
		Codes={"Quà tặng","Nhập mã rồi chọn nhận quà.",5},
		Quests={"Thành tích","Theo dõi tiến độ sưu tầm và tái sinh.",4},
		
		Leaderboard={"Dẫn đầu đường đua","Xếp hạng theo số xu trong máy chủ.",5},
	}
	local info=details[kind]
	if not info then return end
	local panel=shape(scroll,0,0,1,80,"174675",13)
	panel.Size=UDim2.new(1,-8,0,80) panel.LayoutOrder=-80
	gradient(panel,"FFFFFF","C5B7EE")
	local box=shape(panel,2,0,110,79,"FFFFFF",2)
	box.BackgroundTransparency=1
	if kind=="Equip" or kind=="Leaderboard" or kind=="Rebirth" then Art.Icon(box,info[3]) else Art.Paint(box,FishRegistry.Species[info[3]]) end
	local header=lettering(panel,118,9,-130,29,info[1],22,rgb("FFDF77"))
	local detail=lettering(panel,118,40,-130,28,info[2],15)
	for _,l in {header,detail} do l.TextXAlignment=Enum.TextXAlignment.Left end
end

local requestNumber=0
local function openModal(kind)
    requestNumber+=1 local key=requestNumber
	setSection(kind)
	table.clear(painted)
	clearScroll()
	previewBox.Visible = (kind == "Index")
	scroll.Size = (kind == "Index") and UDim2.new(0.68, -36, 1, -112) or UDim2.new(1, -32, 1, -74)

	local res = getDataFunc:InvokeServer()
    if key~=requestNumber then return end
	local data = res and res.Data
	local lb = res and res.Leaderboard or {}
	local playerCash = (data and data.Cash) or 0

	sectionBanner(kind,data)
local function navigation(kind)
	local bar=Instance.new("Frame",scroll)
	bar.LayoutOrder=-100 bar.Size=UDim2.new(1,-6,0,40) bar.BackgroundTransparency=1
	for i,tab in {{"Shop","Xu Robux"},{"Gear","Cửa hàng đồ"}} do
		local b=Instance.new("TextButton",bar)
		b.Size=UDim2.new(.5,-5,1,0) b.Position=UDim2.fromScale((i-1)*.5,0)
		b:SetAttribute("SelectedTab",kind==tab[1]) b.Text=tab[2] b.TextSize=17 b.Font=Enum.Font.FredokaOne b.TextColor3=Color3.new(1,1,1)
		b.BackgroundColor3=kind==tab[1] and rgb("006FB8") or rgb("213C60")
		round(b,10)
		b.Activated:Connect(function() if kind~=tab[1] then openModal(tab[1]) end end)
	end
end
if kind=="Shop" then
	require(screens:WaitForChild("Shop"))({
		kind=kind,
		Art=Art,
		Modules=Modules,
		formatNumber=formatNumber,
		lettering=lettering,
		mTitle=mTitle,
		navigation=navigation,
		player=player,
		rgb=rgb,
		rim=rim,
		round=round,
		scroll=scroll,
		shape=shape,
	})
elseif kind=="Gear" then
	require(screens:WaitForChild("Gear"))({
		kind=kind,
		Art=Art,
		GearConfig=GearConfig,
		THEME=THEME,
		actionRemote=actionRemote,
		bindButtonFeedback=bindButtonFeedback,
		closeModal=closeModal,
		data=data,
		formatNumber=formatNumber,
		lettering=lettering,
		mTitle=mTitle,
		makePill=makePill,
		navigation=navigation,
		playerCash=playerCash,
		scroll=scroll,
	})
	elseif kind == "Rebirth" then
	require(screens:WaitForChild("Rebirth"))({
		FishRegistry=FishRegistry,
		RarityConfig=RarityConfig,
		RebirthConfig=RebirthConfig,
		THEME=THEME,
		actionRemote=actionRemote,
		bindButtonFeedback=bindButtonFeedback,
		closeModal=closeModal,
		data=data,
		formatNumber=formatNumber,
		mTitle=mTitle,
		makePill=makePill,
		player=player,
		playerCash=playerCash,
		scroll=scroll,
	})
	elseif kind == "Index" then
		local idx = data and data.FishIndex or {}
		local unlockedCount = 0
		local totalCount = #FishRegistry.Species
		for _, sp in ipairs(FishRegistry.Species) do
			if lookup(idx,sp) then unlockedCount += 1 end
		end
		local pct = math.floor((unlockedCount / math.max(1, totalCount)) * 100)
		mTitle.Text = string.format("SỔ CÁ • %d/%d (%d%%)", unlockedCount, totalCount, pct)
        local archived=0
        for id in idx do
            if FishRegistry.ById[id] and FishRegistry.ById[id].Legacy and not FishRegistry.ById["reef_"..id] then archived+=1 end
        end
        if archived>0 then mTitle.Text..="   •   "..archived.." loài lưu trữ" end

		local listLayout = scroll:FindFirstChildOfClass("UIListLayout")
		if listLayout then
			listLayout:Destroy()
		end
		indexGridLayout = Instance.new("UIGridLayout")
		indexGridLayout.CellSize = UDim2.new(1/3,-9,0,144)
		indexGridLayout.CellPadding = UDim2.fromOffset(8, 8)
		indexGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
		indexGridLayout.Parent = scroll

		scroll.Position=UDim2.fromOffset(16,134)
 scroll.Size=UDim2.new(.68,-36,1,-150)
 local bar=shape(modal,16,94,1,34,"FFFFFF",7)
 bar.Name="SearchRow" bar.Size=UDim2.new(.68,-36,0,34)
 local input=Instance.new("TextBox",bar)
 input.Size=UDim2.new(.61,-5,1,0) input.ClearTextOnFocus=false input.Text=query
 input.PlaceholderText="Tìm tên sinh vật…" input.TextSize=16 round(input,9)
 local btn=Instance.new("TextButton",bar)
 btn.Position=UDim2.fromScale(.61,0) btn.Size=UDim2.fromScale(.39,1)
 btn.Text=opts[sortBy] btn.TextSize=15
 input:GetPropertyChangedSignal("Text"):Connect(function()
  query=input.Text buildIndexGrid(idx,currentIndexFilter)
 end)
 btn.Activated:Connect(function()
  sortBy=sortBy%#opts+1 btn.Text=opts[sortBy] buildIndexGrid(idx,currentIndexFilter)
 end)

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
				btn.BackgroundColor3 = selected and rgb("067CD9") or rgb("CAF2FF")
                btn.TextColor3=selected and rgb("FFFFFF") or rgb("16345B")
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
			fPad.PaddingLeft = UDim.new(0, 5)
			fPad.PaddingRight = UDim.new(0, 5)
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
				lbl.Size=UDim2.new(1,-165,1,-8)
                lbl.Text = g.Name .. " — " .. g.Description
                local equip=Instance.new("TextButton",row)
                equip.Size=UDim2.fromOffset(123,38) equip.Position=UDim2.new(1,-133,.5,-19)
                equip.Text="Trang bị" equip.TextSize=17 equip.BackgroundColor3=rgb("25C852")
                equip.Activated:Connect(function()
                    local ch=player.Character
                    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
                    if not hum then return end
                    for _,folder in {player.Backpack,ch} do
                        for _,tool in folder:GetChildren() do
                            if tool:IsA("Tool") and tool:GetAttribute("GearId")==gId then
                                hum:EquipTool(tool) closeModal() return
                            end
                        end
                    end
                end)
				lbl.Parent = row
			end
		end
	elseif kind == "Quests" then
		mTitle.Text = "📜 NHIỆM VỤ ĐẠI DƯƠNG"
		local idxCount = 0
		if data and data.FishIndex then
			for _,sp in FishRegistry.Species do if lookup(data.FishIndex,sp) then idxCount+=1 end end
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
		mTitle.Text = "CÀI ĐẶT"
        require(Modules.UI.OceanOptions)(scroll,GraphicsSettings)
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
			emptyLbl.Text = "Hiện bạn chưa có cá trên bục.\nHãy ra dòng sông bắt cá rồi quay lại quầy nhé!"
			emptyLbl.Parent = emptyCard
		else
			for idx, item in ipairs(tanks) do
				local sp = FishRegistry.ById[item.SpeciesId]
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
					nameLbl.Text = string.format("Cá #%s • %s [%s]", tostring(item.Slot or idx), sp.Name, sp.Rarity)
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
						showToast("Hệ thống bán tại quầy đang hoàn thiện — hãy nhấn [F] gần cá để bán ngay!", {95, 210, 255})
					end)
				end
			end
		end
	end

	showModalAnimated(kind)
end

plus.Activated:Connect(function() openModal("Shop") end)
menuBar.ShopBtn.MouseButton1Click:Connect(function() openModal("Shop") end)
menuBar.RebirthBtn.MouseButton1Click:Connect(function() openModal("Rebirth") end)
menuBar.IndexBtn.MouseButton1Click:Connect(function() openModal("Index") end)
menuBar.LbBtn.MouseButton1Click:Connect(function() openModal("Leaderboard") end)
-- HarborBag handles the equipment menu and keyboard shortcut.
menuBar.QuestBtn.MouseButton1Click:Connect(function() openModal("Quests") end)
menuBar.CodeBtn.MouseButton1Click:Connect(function() openModal("Codes") end)
menuBar.GfxBtn.MouseButton1Click:Connect(function() openModal("Settings") end)

modal.CloseBtn.MouseButton1Click:Connect(closeModal)
backdrop.MouseButton1Click:Connect(closeModal)

gameEvent.OnClientEvent:Connect(function(kind, a, b, c)
	if kind=="CatchCard" then caught(a,b,c)
	elseif kind == "Toast" then
		showToast(a, b)
	elseif kind == "OpenRobuxCoins" then
		showToast(string.format("Thiếu $%d để mua %s! Mở gói Xu Robux...", tonumber(a) or 0, tostring(b or "cá")), {255, 185, 65})
		openModal("Shop")
	end
end)

-- Harbor Market NPC & 3D Leaderboard connections
local ProximityPromptService = game:GetService("ProximityPromptService")
ProximityPromptService.PromptTriggered:Connect(function(prompt, triggerPlayer)
	if triggerPlayer ~= player then return end
	if prompt.Name == "OpenItemShopPrompt" then
		openModal("Gear")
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
-- Compact side menus leave the middle of the canal visible.
do
	
	local function topButton(name,asset)
		local b=Instance.new("ImageButton")
		b.Name=name
		b.AnchorPoint=Vector2.new(.5,.5)
		b.BackgroundTransparency=1
		b.AutoButtonColor=false
		b.Image=asset
		b.ScaleType=Enum.ScaleType.Fit
		b.Parent=gui
		local scale=Instance.new("UIScale",b)
		local hover=false
		local function zoom(n)
			TweenService:Create(scale,TweenInfo.new(.13,Enum.EasingStyle.Quad),{Scale=n}):Play()
		end
		b.MouseEnter:Connect(function() hover=true zoom(1.045) end)
		b.MouseLeave:Connect(function() hover=false zoom(1) end)
		b.InputBegan:Connect(function(input)
			local touch=input.UserInputType==Enum.UserInputType.Touch
			if touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
				zoom(.94)
				input:GetPropertyChangedSignal("UserInputState"):Once(function()
					zoom(not touch and hover and 1.045 or 1)
				end)
			end
		end)
		b.Activated:Connect(function() zoom(1) end)
		return b
	end
	local home=topButton("Home","rbxassetid://94963200163088")
	home.Activated:Connect(function() actionRemote:FireServer("TitanHome") end)
	local timer=topButton("TitanTimer","rbxassetid://123945539321357")
	local clock=Instance.new("TextLabel",timer)
	clock.Name="Countdown"
	clock.AnchorPoint=Vector2.new(.5,.5)
	clock.Position=UDim2.fromScale(.85,.537)
	clock.Size=UDim2.fromScale(.197,.243)
	clock.BackgroundTransparency=1
	clock.Font=Enum.Font.FredokaOne
	clock.TextScaled=true
	clock.TextColor3=Color3.fromHex("42200A")
	clock.ZIndex=timer.ZIndex+1
	local function countdown()
		local n=Workspace:GetAttribute("TitanIn")
		clock.Text=n and string.format("%02d:%02d",math.floor(n/60),n%60) or "--:--"
	end
	countdown()
	Workspace:GetAttributeChangedSignal("TitanIn"):Connect(countdown)

local function layout()
		local screen=gui.AbsoluteSize
		local small=screen.X<860 or screen.Y<500
		local scale=math.clamp(math.min(screen.X/830,screen.Y/540),.44,1)
		tide.Position=small and UDim2.new(.5,0,1,-71) or UDim2.new(.5,0,1,-72)
		menuScale.Scale=math.min(scale,screen.X/1100+.13)
		walletScale.Scale=math.clamp(scale,.58,1)
		wallet.Visible=not modal.Visible
		wallet.Position=small and UDim2.new(0,114,1,-14) or UDim2.new(0,12,1,-38)
		menuBar.Position=UDim2.new(0,small and 6 or 12,.42,0)
		
home.Visible=not modal.Visible
				local k=math.min(1,screen.X/390,math.max(.76,screen.Y/620))
		local y=math.ceil(34*k)+1-(screen.Y<465 and 13 or 0)
		if screen.X<675 and gui.Parent:FindFirstChild("AdminPanelHUD") then y+=56 end
		home.Size=UDim2.fromOffset(141*k,math.max(44,47*k))
		timer.Size=UDim2.fromOffset(216*k,72*k)
		home.Position=UDim2.new(.5,-111*k,0,y)
		timer.Position=UDim2.new(.5,73.5*k,0,y-2*k)
		gui:SetAttribute("SpawnBannerY",math.ceil(y+24*k))



timer.Visible=home.Visible
		menuBar.Visible=home.Visible
		
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	gui.Parent.ChildAdded:Connect(function(o) if o.Name=="AdminPanelHUD" then layout() end end)
	modal:GetPropertyChangedSignal("Visible"):Connect(layout)
	player:GetAttributeChangedSignal("PortCash"):Connect(layout)
	player:GetAttributeChangedSignal("PortCaught"):Connect(layout)
	layout()
	require(screens:WaitForChild("TitanGallery"))({
		gui=gui,
		rgb=rgb,
		FishRegistry=FishRegistry,
		formatNumber=formatNumber,
		Art=Art,
		timer=timer,
		modal=modal,
		RunService=RunService,
	})
end
