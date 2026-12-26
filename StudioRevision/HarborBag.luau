-- The server owns all tools. This client only orders and equips replicated tools.
local P=game.Players.LocalPlayer
local playerGui=P:WaitForChild("PlayerGui")
local starter=game:GetService("StarterGui")
local input=game:GetService("UserInputService")
local service=game:GetService("GuiService")
local registry=require(game.ReplicatedStorage.Modules.Fish.FishRegistry)
local art=require(game.ReplicatedStorage.Modules.UI.Art)
local C,U=Color3.fromHex,UDim2.fromOffset
local gui=Instance.new("ScreenGui")
gui.Name="HarborBag"
gui.ResetOnSpawn=false
gui.DisplayOrder=14
gui.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets
gui.Parent=playerGui
local function box(parent,kind,pos,size,color,text)
    local x=Instance.new(kind)
    x.Position,x.Size=pos,size
    x.BorderSizePixel=0
    x.BackgroundColor3=C(color)
    if text then
        x.Font=Enum.Font.GothamBold
        x.TextColor3=C("FFFFFF")
        x.TextScaled=true
        x.Text=text
        Instance.new("UITextSizeConstraint",x).MaxTextSize=16
    end
    Instance.new("UICorner",x).CornerRadius=UDim.new(0,9)
    x.Parent=parent
    return x
end
local function label(parent,pos,size,text)
    local l=box(parent,"TextLabel",pos,size,"123555",text)
    l.BackgroundTransparency=1
    return l
end
local draw=require(game.ReplicatedStorage.Modules.UI.GearArt)
local panel=box(gui,"Frame",UDim2.fromScale(.5,.46),U(556,451),"F7FAFF")
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Visible=false
panel.Name="Inventory"
local scale=Instance.new("UIScale",panel)
local function gradient(o,a,b)
    local g=Instance.new("UIGradient",o)
    g.Rotation=90
    g.Color=ColorSequence.new(C(a),C(b))
end
gradient(panel,"FFFFFF","DDE8FF")
Instance.new("UIStroke",panel).Color=C("FFFFFF")
local header=box(panel,"Frame",U(4,4),U(548,37),"FFFFFF")
gradient(header,"238AFF","5543CF")
local logo=box(header,"Frame",U(5,2),U(33,33),"FFFFFF")
logo.BackgroundTransparency=1
draw(logo,"Pack")
local title=label(header,U(44,2),U(448,32),"TRANG BỊ CỦA BẠN")
title.TextXAlignment=Enum.TextXAlignment.Left
local close=box(panel,"TextButton",U(510,7),U(35,32),"EE4A62","×")
local previous=box(panel,"TextButton",U(12,408),U(45,32),"0A85BC","‹")
local nextPage=box(panel,"TextButton",U(499,408),U(45,32),"0A85BC","›")
nextPage.Name="Next"
previous.Name="Previous"
local help=label(panel,U(60,409),U(436,30),"Chọn vật phẩm để cầm hoặc cất")
help.TextColor3=C("194785")
local bar=box(gui,"Frame",UDim2.new(.5,0,1,-7),U(510,54),"062848")
bar.Name="QuickSlots"
bar.AnchorPoint=Vector2.new(.5,1)
bar.BackgroundTransparency=1
local hotScale=Instance.new("UIScale",bar)
local heldName=label(bar,UDim2.new(.5,-150,0,-30),U(300,26),"")
heldName.TextStrokeColor3=C("092747")
heldName.TextStrokeTransparency=.08
heldName.Name="HeldName"
panel:GetPropertyChangedSignal("Visible"):Connect(function()
    heldName.Visible=not panel.Visible
end)
local page,perPage=1,30
local items={}
local function use(t)
    if not t or P:GetAttribute("RiverCatch") then return end
    local char=P.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if t.Parent==char then hum:UnequipTools()
    elseif t.Parent==P:FindFirstChild("Backpack") then hum:EquipTool(t) end
    panel.Visible=false
end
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
}
local function slot(parent,index,pos,size,hot)
    local b=box(parent,"TextButton",pos,size,"17517A","")
    b.Name="Slot"..index
    local rim=Instance.new("UIStroke",b)
    rim.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    local pic=box(b,"Frame",UDim2.fromScale(.13,.04),UDim2.fromScale(.74,.62),"FFFFFF")
    pic.AnchorPoint=Vector2.one*.5
    pic.Position=UDim2.fromScale(.5,hot and .5 or .37)
    pic.Size=U(hot and 40 or 42,hot and 40 or 42)
    pic.BackgroundTransparency=1
    local name=label(b,UDim2.fromScale(.04,.66),UDim2.fromScale(.92,.30),"")
    name.Visible=not hot
    name.TextColor3=C("123E63")
    local key=label(b,U(2,1),U(14,14),hot and tostring(index) or "")
    key.ZIndex=10
    key.TextStrokeTransparency=.1
    key.TextColor3=C("FFDF82")
    local item
    b.Activated:Connect(function() use(item) end)
    return function(t)
        if t~=item then
            pic:ClearAllChildren()
            item=t
            name.Text=t and (translations[t.Name] or t.Name) or ""
            if t then
                local fish=registry.ById[t:GetAttribute("SpeciesId")]
                if fish then art.Paint(pic,fish)
                else draw(pic,t:GetAttribute("GearId") or "Pack") end
            end
        end
        local held=t and t.Parent==P.Character
        if not hot then
            b.BackgroundColor3=C(held and "ACF9D8" or "FFFFFF")
            b.BackgroundTransparency=0
            rim.Color=C(held and "14BE7C" or "84CFFF")
            rim.Thickness=held and 2 or 1
            return
        end
        rim.Color=C(held and "FFDB55" or "63D6E9")
        rim.Thickness=held and 3 or 1
        rim.Transparency=t and 0 or .72
        b.BackgroundColor3=C(held and "097E88" or "123E63")
        b.BackgroundTransparency=t and .04 or .55
    end
end
local slots,quick={},{}
for i=1,perPage do
    slots[i]=slot(panel,i,U(13+(i-1)%6*89,47+math.floor((i-1)/6)*72),U(83,66),false)
end
for i=1,9 do quick[i]=slot(bar,i,U((i-1)*57,0),U(52,52),true) end
local function update()
    local pack,char=P:FindFirstChild("Backpack"),P.Character
    local present={}
    local all={}
    local flying=P:GetAttribute("RiverCatch")
    for _,container in {pack,char} do
        for _,tool in container:GetChildren() do
            if tool:IsA("Tool") and not tool:GetAttribute("InTransit") then
                present[tool]=true
                table.insert(all,tool)
            end
        end
    end
    for i=#items,1,-1 do if not present[items[i]] then table.remove(items,i) end end
    for _,tool in all do if not table.find(items,tool) then table.insert(items,tool) end end
    local pages=math.max(1,math.ceil(#items/perPage))
    page=math.clamp(page,1,pages)
    title.Text=("TRANG BỊ CỦA BẠN    •    %d vật phẩm    •    %d/%d"):format(#items,page,pages)
    for i,render in slots do render(items[(page-1)*perPage+i]) end
    for i,render in quick do render(items[i]) end
    if flying then panel.Visible=false end
    bar.Visible=not flying
    local tool=char and char:FindFirstChildOfClass("Tool")
    heldName.Text=tool and (translations[tool.Name] or tool.Name) or ""
end
local function toggle()
    if not bar.Visible or not gui.Enabled then return end
    panel.Visible=not panel.Visible
    update()
end

close.Activated:Connect(toggle)
previous.Activated:Connect(function() page-=1 update() end)
nextPage.Activated:Connect(function() page+=1 update() end)
local function layout()
    local s=gui.AbsoluteSize
    local top=math.max(52,service.TopbarInset.Height)+4
    local bottom=s.Y-72
    panel.Position=U(s.X*.5,(top+bottom)*.5)
    scale.Scale=math.clamp(math.min((s.X-20)/556,(bottom-top)/451),.3,1)
    hotScale.Scale=math.clamp(math.min((s.X-14)/510,(s.X-500)/515),.57,1)
    if s.X<815 then
        hotScale.Scale=math.min(.79,(s.X-15)/510)
        bar.Position=UDim2.new(.5,0,1,-4)
    end

end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
service:GetPropertyChangedSignal("TopbarInset"):Connect(layout)
layout()
local function observe(container)
    local function changed(tool)
        if tool:IsA("Tool") then task.defer(update) end
        if tool.Name=="SnatchCatch" and tool:IsA("ProximityPrompt") then tool.Enabled=false end
    end
    container.DescendantAdded:Connect(changed)
    container.ChildRemoved:Connect(changed)
    for _,v in container:GetDescendants() do changed(v) end
    task.defer(update)
end
P.CharacterAdded:Connect(observe)
P.ChildAdded:Connect(function(p) if p:IsA("Backpack") then observe(p) end end)
if P.Character then observe(P.Character) end
observe(P:WaitForChild("Backpack"))
P:GetAttributeChangedSignal("RiverCatch"):Connect(function() task.defer(update) end)
local modal=playerGui:WaitForChild("StealAFishHUD"):WaitForChild("Modal")
modal.Parent:WaitForChild("MenuBar"):WaitForChild("EquipBtn").Activated:Connect(toggle)
local function visibility()
    gui.Enabled=not modal.Visible
    if modal.Visible then panel.Visible=false end
    starter:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false)
end
modal:GetPropertyChangedSignal("Visible"):Connect(function() task.defer(visibility) end)
visibility()
input.InputBegan:Connect(function(key,processed)
    if processed or not gui.Enabled or input:GetFocusedTextBox() then return end
    if key.KeyCode==Enum.KeyCode.Backquote or key.KeyCode==Enum.KeyCode.B then toggle() return end
    local i=key.KeyCode.Value-Enum.KeyCode.One.Value+1
    if i>=1 and i<=9 then use(items[i]) end
end)
update()
