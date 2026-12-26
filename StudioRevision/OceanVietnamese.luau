-- Display dictionary only. No dependency on registry, price or rarity modules.
local translations = {
    ["Clownfish"]="Cá hề",
    ["Anchovy"]="Cá cơm",
    ["Sardine"]="Cá mòi",
    ["Goldfish"]="Cá vàng",
    ["Herring"]="Cá trích",
    ["Mullet"]="Cá đối",
    ["Blue Tang"]="Cá đuôi gai xanh",
    ["Yellow Tang"]="Cá đuôi gai vàng",
    ["Butterflyfish"]="Cá bướm",
    ["Damselfish"]="Cá thia",
    ["Grunion"]="Cá bạc California",
    ["Round Scad"]="Cá nục tròn",
    ["Horse Mackerel"]="Cá sòng",
    ["Pacific Herring"]="Cá trích Thái Bình Dương",
    ["Threadfin Herring"]="Cá trích vây sợi",
    ["Japanese Anchovy"]="Cá cơm Nhật",
    ["Atlantic Anchovy"]="Cá cơm Đại Tây Dương",
    ["Bigeye Scad"]="Cá bạc má mắt to",
    ["Chub Mackerel"]="Cá thu Nhật",
    ["Indian Mackerel"]="Cá bạc má",
    ["Royal Gramma"]="Cá tím hoàng gia",
    ["Firefish Goby"]="Cá bống lửa",
    ["Neon Goby"]="Cá bống neon",
    ["Mandarin Dragonet"]="Cá trạng nguyên",
    ["Green Chromis"]="Cá thia xanh",
    ["Blue Green Chromis"]="Cá thia xanh ngọc",
    ["Orange Clownfish"]="Cá hề cam",
    ["Tomato Clownfish"]="Cá hề cà chua",
    ["Maroon Clownfish"]="Cá hề đỏ sẫm",
    ["Pink Skunk Clownfish"]="Cá hề hồng",
    ["Black Ocellaris"]="Cá hề đen",
    ["Banggai Cardinalfish"]="Cá sơn Banggai",
    ["Pajama Cardinalfish"]="Cá sơn đốm",
    ["Yellow Watchman Goby"]="Cá bống canh gác vàng",
    ["Bicolor Blenny"]="Cá mào gà hai màu",
    ["Bluefin Tuna"]="Cá ngừ vây xanh",
    ["Yellowfin Tuna"]="Cá ngừ vây vàng",
    ["Pufferfish"]="Cá nóc",
    ["Lionfish"]="Cá mao tiên",
    ["Swordfish"]="Cá kiếm",
    ["Mackerel"]="Cá thu",
    ["Salmon"]="Cá hồi",
    ["Barracuda"]="Cá nhồng",
    ["Parrotfish"]="Cá mó",
    ["Angelfish"]="Cá thiên thần",
    ["Emperor Angelfish"]="Cá thiên thần hoàng đế",
    ["Queen Angelfish"]="Cá thiên thần nữ hoàng",
    ["French Angelfish"]="Cá thiên thần Pháp",
    ["Regal Angelfish"]="Cá thiên thần vương giả",
    ["Flame Angelfish"]="Cá thiên thần lửa",
    ["Copperband Butterflyfish"]="Cá bướm sọc đồng",
    ["Raccoon Butterflyfish"]="Cá bướm mặt nạ",
    ["Longnose Butterflyfish"]="Cá bướm mỏ dài",
    ["Moorish Idol"]="Cá thù lù",
    ["Sailfin Tang"]="Cá đuôi gai vây buồm",
    ["Powder Blue Tang"]="Cá đuôi gai xanh phấn",
    ["Achilles Tang"]="Cá đuôi gai Achilles",
    ["Naso Tang"]="Cá đuôi gai mũi dài",
    ["Clown Triggerfish"]="Cá bò hề",
    ["Picasso Triggerfish"]="Cá bò Picasso",
    ["Titan Triggerfish"]="Cá bò khổng lồ",
    ["Blue Triggerfish"]="Cá bò xanh",
    ["Stoplight Parrotfish"]="Cá mó đèn giao thông",
    ["Rainbow Parrotfish"]="Cá mó cầu vồng",
    ["Humphead Wrasse"]="Cá bàng chài đầu gù",
    ["Red Snapper"]="Cá hồng đỏ",
    ["Yellowtail Snapper"]="Cá hồng đuôi vàng",
    ["Mutton Snapper"]="Cá hồng cừu",
    ["Mangrove Snapper"]="Cá hồng rừng ngập mặn",
    ["Black Sea Bass"]="Cá vược đen",
    ["European Sea Bass"]="Cá vược châu Âu",
    ["Striped Bass"]="Cá vược sọc",
    ["Atlantic Cod"]="Cá tuyết Đại Tây Dương",
    ["Haddock"]="Cá tuyết chấm đen",
    ["Pollock"]="Cá minh thái",
    ["Pacific Rockfish"]="Cá đá Thái Bình Dương",
    ["Coral Trout"]="Cá mú san hô",
    ["Gag Grouper"]="Cá mú xám",
    ["Red Grouper"]="Cá mú đỏ",
    ["Nassau Grouper"]="Cá mú Nassau",
    ["Stingray"]="Cá đuối gai",
    ["Manta Ray"]="Cá đuối manta",
    ["Moray Eel"]="Cá lịch biển",
    ["Electric Eel"]="Lươn điện",
    ["Octopus"]="Bạch tuộc",
    ["Cuttlefish"]="Mực nang",
    ["Flying Fish"]="Cá chuồn",
    ["Seahorse"]="Cá ngựa",
    ["Mahi Mahi"]="Cá nục heo",
    ["Wahoo"]="Cá thu ngàng",
    ["Cobia"]="Cá bớp",
    ["Greater Amberjack"]="Cá cam lớn",
    ["Giant Trevally"]="Cá khế khổng lồ",
    ["Bluefish"]="Cá lam",
    ["Tarpon"]="Cá cháo lớn",
    ["Milkfish"]="Cá măng sữa",
    ["Bonefish"]="Cá mòi đường",
    ["Permit"]="Cá chim vây dài",
    ["Zebra Moray"]="Cá lịch vằn",
    ["Snowflake Moray"]="Cá lịch bông tuyết",
    ["Green Moray"]="Cá lịch xanh",
    ["Giant Moray"]="Cá lịch khổng lồ",
    ["Ribbon Eel"]="Cá lịch ruy băng",
    ["Conger Eel"]="Cá chình biển",
    ["Garden Eel"]="Cá chình vườn",
    ["Wolf Eel"]="Cá chình sói",
    ["Blue Spotted Ribbontail Ray"]="Cá đuối chấm xanh",
    ["Spotted Eagle Ray"]="Cá đuối ó đốm",
    ["Southern Stingray"]="Cá đuối gai phương nam",
    ["Atlantic Stingray"]="Cá đuối gai Đại Tây Dương",
    ["Cownose Ray"]="Cá đuối mũi bò",
    ["Electric Ray"]="Cá đuối điện",
    ["Bat Ray"]="Cá đuối dơi",
    ["Hammerhead Shark"]="Cá mập đầu búa",
    ["Tiger Shark"]="Cá mập hổ",
    ["Mako Shark"]="Cá mập Mako",
    ["Thresher Shark"]="Cá mập đuôi dài",
    ["Sawfish"]="Cá đao",
    ["Oarfish"]="Cá mái chèo",
    ["Giant Squid"]="Mực khổng lồ",
    ["Blacktip Reef Shark"]="Cá mập rạn san hô vây đen",
    ["Whitetip Reef Shark"]="Cá mập rạn san hô vây trắng",
    ["Grey Reef Shark"]="Cá mập rạn san hô xám",
    ["Bull Shark"]="Cá mập bò",
    ["Lemon Shark"]="Cá mập chanh",
    ["Blue Shark"]="Cá mập xanh",
    ["Oceanic Whitetip Shark"]="Cá mập đại dương vây trắng",
    ["Silky Shark"]="Cá mập lụa",
    ["Dusky Shark"]="Cá mập sẫm",
    ["Sand Tiger Shark"]="Cá mập hổ cát",
    ["Nurse Shark"]="Cá mập y tá",
    ["Zebra Shark"]="Cá mập vằn",
    ["Leopard Shark"]="Cá mập báo",
    ["Port Jackson Shark"]="Cá mập cảng Jackson",
    ["Horn Shark"]="Cá mập sừng",
    ["Atlantic Blue Marlin"]="Cá cờ xanh Đại Tây Dương",
    ["Black Marlin"]="Cá cờ đen",
    ["Striped Marlin"]="Cá cờ sọc",
    ["White Marlin"]="Cá cờ trắng",
    ["Indo Pacific Sailfish"]="Cá buồm Ấn Độ Dương",
    ["Goblin Shark"]="Cá mập yêu tinh",
    ["Whale Shark"]="Cá mập voi",
    ["Basking Shark"]="Cá nhám phơi nắng",
    ["Anglerfish"]="Cá cần câu",
    ["Colossal Squid"]="Mực cực đại",
    ["Humpback Whale"]="Cá voi lưng gù",
    ["Sperm Whale"]="Cá nhà táng",
    ["Fin Whale"]="Cá voi vây",
    ["Sei Whale"]="Cá voi Sei",
    ["Minke Whale"]="Cá voi Minke",
    ["Bowhead Whale"]="Cá voi đầu cong",
    ["Beluga Whale"]="Cá voi trắng",
    ["Narwhal"]="Kỳ lân biển",
    ["Gray Whale"]="Cá voi xám",
    ["Greenland Shark"]="Cá mập Greenland",
    ["Sixgill Shark"]="Cá mập sáu mang",
    ["Megamouth Shark"]="Cá mập miệng rộng",
    ["Frilled Shark"]="Cá mập mang xếp",
    ["Cookiecutter Shark"]="Cá mập cắt bánh",
    ["Kraken"]="Kraken",
    ["Abyssal Sea Serpent"]="Rắn biển vực sâu",
    ["Storm Sea Dragon"]="Rồng biển bão tố",
    ["Coral Sea Dragon"]="Rồng biển san hô",
    ["Frost Sea Serpent"]="Rắn biển băng giá",
    ["Ember Sea Serpent"]="Rắn biển lửa",
    ["Celestial Sea Dragon"]="Rồng biển thiên giới",
    ["Mosasaurus"]="Thương long",
    ["Megalodon"]="Cá mập Megalodon",
    ["Dunkleosteus"]="Cá bọc thép Dunkleosteus",
    ["Pliosaurus"]="Bò sát biển Pliosaurus",
    ["Liopleurodon"]="Liopleurodon",
    ["Tylosaurus"]="Tylosaurus",
    ["Kronosaurus"]="Kronosaurus",
    ["Ichthyosaurus"]="Ngư long",
    ["Shonisaurus"]="Shonisaurus",
    ["Basilosaurus"]="Cá voi cổ Basilosaurus",
    ["Great White Shark"]="Cá mập trắng lớn",
    ["Orca"]="Cá voi sát thủ",
    ["Blue Whale"]="Cá voi xanh",
    ["Common"]="Thường",
    ["Uncommon"]="Không phổ biến",
    ["Rare"]="Hiếm",
    ["Epic"]="Sử thi",
    ["Legendary"]="Huyền thoại",
    ["Mythic"]="Thần thoại",
    ["Secret"]="Bí ẩn",
    ["Sea God"]="Hải thần",
    ["Normal"]="Thường",
    ["Golden"]="Hoàng kim",
    ["Diamond"]="Kim cương",
    ["Rainbow"]="Cầu vồng",
    ["Rebirth"]="Tái sinh",
    ["Sell"]="Bán",
    ["Upgrade"]="Nâng cấp",
    ["Inventory"]="Túi đồ",
    ["Collect"]="Nhận",
    ["Settings"]="Cài đặt",
    ["Loading"]="Đang tải",
    ["Server"]="Máy chủ",
    ["Shop"]="Cửa hàng",
    ["Fish"]="Cá",
    ["Index"]="Bộ sưu tập",
    ["Aura"]="Hào quang",
    ["All"]="Tất cả",
    ["Fuse"]="Ghép",
    ["Buy"]="Mua",
    ["Equip"]="Trang bị",
    ["Unequip"]="Gỡ",
    ["Owned"]="Đã có",
    ["Locked"]="Chưa mở",
    ["REB"]="Tái sinh",
    ["Quests"]="Nhiệm vụ",
    ["Reward"]="Phần thưởng",
    ["Claim"]="Nhận",
    ["Close"]="Đóng",
    ["Back"]="Quay lại",
    ["Next"]="Tiếp",
    ["Cancel"]="Hủy",
    ["Confirm"]="Xác nhận",
    ["Speed"]="Tốc độ",
}
local byFirst={}
for en,vi in translations do
    if en==vi then continue end
    for _,key in {en,en:upper()} do
        local first=key:sub(1,1)
        byFirst[first]=byFirst[first] or {}
        table.insert(byFirst[first],{key,vi})
    end
end
for _,entries in byFirst do table.sort(entries,function(a,b) return #a[1]>#b[1] end) end
local function translate(str)
    if translations[str] then return translations[str] end
    local i,result=1,{}
    while i<=#str do
        local c=str:sub(i,i)
        local choices=byFirst[c]
        local matched=false
        if choices and (i==1 or str:sub(i-1,i-1):match("[%s%p]")) then
            for _,entry in choices do
                local j=i+#entry[1]
                if str:sub(i,j-1)==entry[1] and (j>#str or str:sub(j,j):match("[%s%p%d]")) then
                    table.insert(result,entry[2])
                    i=j
                    matched=true
                    break
                end
            end
        end
        if not matched then table.insert(result,c) i+=1 end
    end
    return table.concat(result)
end
local function fishCard(info)
    local rgb=Color3.fromHex
    local card=Instance.new("Frame")
    card.Name="SpeciesDetails"
    card.BackgroundTransparency=1
    card.Size=UDim2.fromScale(1,1)
    card.ZIndex=info.ZIndex+2
    card.Parent=info
    local function preserve(obj,key,value)
        obj:GetPropertyChangedSignal(key):Connect(function()
            if obj[key]~=value then obj[key]=value end
        end)
    end
    local function tile(x,y,w,h,bg)
        local box=Instance.new("Frame")
        box.Position=UDim2.fromScale(x,y)
        box.Size=UDim2.fromScale(w,h)
        box.BackgroundColor3=rgb(bg)
        box.BorderSizePixel=0
        box.ZIndex=card.ZIndex+1
        box.Parent=card
        Instance.new("UICorner",box).CornerRadius=UDim.new(.24,0)
        preserve(box,"BackgroundTransparency",0)
        return box
    end
    local function caption(parent,y,h,color,size)
        local l=Instance.new("TextLabel")
        l.Name="OceanCaption"
        l.Position=UDim2.fromScale(.025,y)
        l.Size=UDim2.fromScale(.95,h)
        l.BackgroundTransparency=1
        l.TextColor3=rgb(color)
        l.Font=Enum.Font.GothamBold
        l.TextSize=size
        l.TextScaled=true
        l.ZIndex=parent.ZIndex+1
        Instance.new("UITextSizeConstraint",l).MaxTextSize=size
        l.Parent=parent
        preserve(l,"TextScaled",true)
        preserve(l,"TextSize",size)
        preserve(l,"Font",Enum.Font.GothamBold)
        preserve(l,"TextColor3",rgb(color))
        return l
    end
    local function polish(box,shade)
        local gradient=Instance.new("UIGradient",box)
        gradient.Rotation=90
        gradient.Color=ColorSequence.new(rgb("FFFFFF"),rgb(shade))
        local rim=Instance.new("UIStroke",box)
        rim.Color=rgb("FFFFFF")
        rim.Thickness=1.6
    end
    local ribbon=tile(0,-.04,1,.235,"157DE0")
    preserve(ribbon,"BackgroundColor3",rgb("157DE0"))
    polish(ribbon,"8594D8")
    local name=caption(ribbon,.05,.90,"FFFFFF",21)
    local rarity=tile(0,.23,.535,.18,"276692")
    local rarityText=caption(rarity,.13,.74,"FFFFFF",14)
    local caught=tile(.56,.23,.44,.18,"62F5BF")
    local status=caption(caught,.13,.74,"046949",14)
    local price=tile(0,.46,.485,.34,"FFCE39")
    local income=tile(.515,.46,.485,.34,"47F4AF")
    preserve(price,"BackgroundColor3",rgb("FFCE39"))
    preserve(income,"BackgroundColor3",rgb("47F4AF"))
    caption(price,.09,.29,"733106",12).Text="GIÁ MUA"
    caption(income,.09,.29,"05614E",12).Text="THU NHẬP"
    local cost=caption(price,.39,.52,"673000",21)
    local rate=caption(income,.39,.52,"004636",21)
    local charm=tile(0,.84,1,.17,"EADFFF")
    polish(charm,"D6DCFF")
    polish(price,"FFBD62")
    polish(income,"77EBD5")
    polish(rarity,"A6CBFF")
    polish(caught,"BCF8EC")
    local aura=caption(charm,.06,.88,"5523AE",14)
    local colors={Common="1474D5",Uncommon="147563",Rare="1266CA",Epic="7840BF",Legendary="AC5409",Mythic="BE306D",Secret="742B8E",["Sea God"]="067C91",Titan="A72E43",OG="774015"}
    local function render()
        local rows=info.Text:split("\n")
        local tier,state=(rows[2] or ""):match("^(.-)%s*•%s*(.+)$")
        local amount,gain=(rows[3] or ""):match("^(.-)%s+/%s+(.+)$")
        for _,label in card:GetDescendants() do
            if label:IsA("TextLabel") then
                label.TextScaled=true
                label.TextSize=label.UITextSizeConstraint.MaxTextSize
                label.TextScaled=true
            end
        end
        card.Visible=tier~=nil and amount~=nil
        info.TextTransparency=card.Visible and 1 or 0
        if not card.Visible then return end
        name.Text=translate(rows[1])
        rarity.BackgroundColor3=rgb(colors[tier] or "325779")
        rarityText.Text=translate(tier)
        status.Text=state=="Đã bắt" and "✓ Đã bắt" or state
        local owned=state=="Đã bắt"
        caught.BackgroundColor3=rgb(owned and "62F5BF" or "DBE5F2")
        status.TextColor3=rgb("046949")
        cost.Text=amount
        rate.Text=gain
        aura.Text=translate(rows[4] or "")
    end
    info:GetPropertyChangedSignal("Text"):Connect(render)
    info:FindFirstAncestor("Modal"):GetPropertyChangedSignal("Visible"):Connect(function() task.defer(render) end)
    render()
end
-- Translate only the live earnings overlay. The game clones Label when a fish arrives.
local function tankLine(v)
    local line=Instance.new("TextLabel")
    line.Name="OceanCaption"
    line.BackgroundTransparency=1
    line.TextScaled=true
    line.Font=Enum.Font.FredokaOne
    line.ZIndex=v.ZIndex+1
    local edge=Instance.new("UIStroke",line)
    edge.Color=Color3.fromHex("573406")
    edge.Thickness=1.55
    Instance.new("UITextSizeConstraint",line).MaxTextSize=20
    line.Parent=v.Parent
    local function hideStroke(child)
        if child:IsA("UIStroke") then child.Enabled=false end
    end
    local function refresh()
        if not v.Parent then return end
        line.Size,line.Position,line.AnchorPoint=v.Size,v.Position,v.AnchorPoint
        line.Visible=v.Visible
        line.TextColor3=v.TextColor3
        line.Text=translate(v.Text)
        v.TextTransparency=1
        v.TextStrokeTransparency=1
    end
    for _,child in v:GetChildren() do hideStroke(child) end
    v.ChildAdded:Connect(hideStroke)
    for _,key in {"Text","TextColor3","Size","Position","AnchorPoint","Visible"} do
        v:GetPropertyChangedSignal(key):Connect(refresh)
    end
    v.Destroying:Connect(function() line:Destroy() end)
    refresh()
end
local function protectGrid(grid)
    local scroll=grid.Parent
    if not scroll or scroll.Name~="Content" or not scroll:IsA("ScrollingFrame") then return end
    local modal=scroll.Parent
    if not modal or modal.Name~="Modal" or not modal:FindFirstChild("PreviewBox") then return end
    local pad=Instance.new("UIPadding")
    pad.Name="CollectionInset"
    pad.PaddingLeft=UDim.new(0,4)
    pad.PaddingRight=UDim.new(0,4)
    pad.PaddingTop=UDim.new(0,4)
    pad.PaddingBottom=UDim.new(0,4)
    pad.Parent=scroll
    grid.Destroying:Connect(function() pad:Destroy() end)
end
local seen=setmetatable({}, {__mode="k"})
local function watch(v)
    if seen[v] or not v.Parent then return end
    if v:IsA("UIGridLayout") then seen[v]=true protectGrid(v) return end
    if not (v:IsA("TextLabel") or v:IsA("TextButton")) or v.Name=="OceanCaption" then return end
    if v:FindFirstAncestor("AdminPanelHUD") or v:FindFirstAncestor("OwnerSurface") then return end
    seen[v]=true
    if v.Parent.Name=="TankBillboard" then return end
    if v.Name=="Label" and v:FindFirstAncestor("FishEarnings") then tankLine(v) return end
    local screen=v:FindFirstAncestorOfClass("ScreenGui")
    if screen then
        if screen.Name~="StealAFishHUD" or not v:FindFirstAncestor("Modal") then return end
        if v.Name=="Info" and v.Parent.Name=="PreviewBox" then fishCard(v) return end
    end
    if not screen and not v:FindFirstAncestorOfClass("BillboardGui") and not v:FindFirstAncestorOfClass("SurfaceGui") then return end
    if v.Name=="CashLbl" or v.Name=="IncomeLbl" or v.Name=="TitanTimer" or v.Name=="Amount" then return end
    local copy
    local original=v.TextTransparency
    local stroke=v:FindFirstChildOfClass("UIStroke")
    local useStroke=stroke and stroke.Enabled and stroke.ApplyStrokeMode==Enum.ApplyStrokeMode.Contextual
    local oldOutline=v.TextStrokeTransparency
    local function update()
        if v.Text=="" and not copy then return end
        local translated=translate(v.Text)
        if translated==v.Text then
            if copy then copy.Visible=false v.TextTransparency=original v.TextStrokeTransparency=oldOutline if useStroke then stroke.Enabled=true end end
            return
        end
        if not copy then
            original=v.TextTransparency
            copy=Instance.new("TextLabel")
            copy.Name="OceanCaption"
            copy.BackgroundTransparency=1
            copy.Size=UDim2.fromScale(1,1)
            copy.TextScaled=true
            copy.RichText=v.RichText
            copy.Font=Enum.Font.GothamBold
            copy.TextXAlignment=v.TextXAlignment
            copy.TextStrokeTransparency=screen and 1 or .76
            if v:IsA("TextButton") and v.AutomaticSize==Enum.AutomaticSize.X and v.Parent:IsA("ScrollingFrame") then
                local width=game:GetService("TextService"):GetTextSize(translated,14,Enum.Font.GothamBold,Vector2.new(500,28)).X
                v.Size=UDim2.new(0,math.ceil(width)+18,v.Size.Y.Scale,v.Size.Y.Offset)
                copy.TextScaled=false
                copy.TextSize=13
                copy.TextWrapped=false
            end
            copy.ZIndex=v.ZIndex+1
            local limit=Instance.new("UITextSizeConstraint",copy)
            limit.MaxTextSize=v.TextScaled and (screen and 18 or 30) or math.max(14,v.TextSize)
            copy.Parent=v
            v:GetPropertyChangedSignal("TextColor3"):Connect(function() copy.TextColor3=v.TextColor3 end)
        end
        copy.Visible=true
        copy.TextColor3=v.TextColor3
        copy.Text=translated
        v.TextTransparency=1
        v.TextStrokeTransparency=1
        if useStroke then stroke.Enabled=false end
    end
    v:GetPropertyChangedSignal("Text"):Connect(update)
    update()
end
for _,root in {game.Players.LocalPlayer:WaitForChild("PlayerGui"), workspace:WaitForChild("StealAFishWorld")} do
    root.DescendantAdded:Connect(function(v) if v:IsA("TextLabel") or v:IsA("TextButton") or v:IsA("UIGridLayout") then task.defer(watch,v) end end)
    for _,v in root:GetDescendants() do watch(v) end
end
