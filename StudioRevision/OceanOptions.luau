local C,U=Color3.fromHex,UDim2.fromOffset
return function(scroll,G)
 local function cell(parent,kind,pos,size,text,col)
    local o=Instance.new(kind)
    o.Position,o.Size=pos,size
    o.BackgroundColor3=C(col or "FFFFFF")
    o.BorderSizePixel=0
    if text then
        o.Text=text o.TextColor3=C("FFFFFF") o.TextSize=16 o.Font=Enum.Font.GothamBold
    end
    Instance.new("UICorner",o).CornerRadius=UDim.new(0,11)
    o.Parent=parent
    return o
 end
 local function row(order,title)
    local r=cell(scroll,"Frame",U(0,0),UDim2.new(1,-8,0,55))
    r.LayoutOrder=order
    local l=cell(r,"TextLabel",U(16,0),UDim2.new(.55,0,1,0),title)
    l.TextXAlignment=Enum.TextXAlignment.Left
    l.BackgroundTransparency=1
    Instance.new("UIStroke",r).Color=C("90DBFC")
    return r
 end
 local function button(r,right,width,text)
    local b=cell(r,"TextButton",UDim2.new(1,-right,.5,-18),U(width,36),text,"097EDA")
    return b
 end
 local refresh={}
 local function sync()
    for _,fn in refresh do fn() end
 end
 local quality=row(1,"Chất lượng đồ họa")
 local drop=button(quality,189,178,"")
 local names={High="Cao",Medium="Vừa",Low="Thấp"}
 local options={}
 local function expand(open)
    for _,b in options do b.Visible=open end
    drop.Text=names[G.CurrentLevel]..(open and "   ▲" or "   ▼")
 end
 for i,k in {"High","Medium","Low"} do
    local b=cell(scroll,"TextButton",U(0,0),UDim2.new(1,-8,0,37),names[k],"2177CE")
    b.LayoutOrder=1+i
    options[i]=b
    b.Activated:Connect(function() G.Apply(k) expand(false) sync() end)
 end
 drop.Name="Quality"
 drop.Activated:Connect(function() expand(not options[1].Visible) end)
 expand(false)
 local audio=row(5,"Âm lượng trò chơi")
 local minus=button(audio,189,38,"−")
 local value=button(audio,144,88,"")
 local plus=button(audio,49,38,"+")
 local last=1
 local function volume(n)
    G.Volume=math.clamp(math.round(n*10),0,10)/10
    G.Apply() sync()
 end
 minus.Activated:Connect(function() volume(G.Volume-.1) end)
 plus.Activated:Connect(function() volume(G.Volume+.1) end)
 value.Activated:Connect(function() if G.Volume>0 then last=G.Volume volume(0) else volume(last) end end)
 table.insert(refresh,function() value.Text=math.round(G.Volume*100).."%" end)
 for i,v in {{"Shadows","Bóng đổ"},{"Glow","Ánh sáng rực"},{"Particles","Hạt sáng và bong bóng"}} do
    local b=button(row(i+5,v[2]),125,114,"")
    b.Name=v[1]
    b.Activated:Connect(function() G[v[1]]=not G[v[1]] G.Apply() sync() end)
    table.insert(refresh,function()
        b.Text=G[v[1]] and "Bật" or "Tắt"
        b.BackgroundColor3=C(G[v[1]] and "14B780" or "526F94")
    end)
 end
 sync() task.delay(.3,sync)
end
