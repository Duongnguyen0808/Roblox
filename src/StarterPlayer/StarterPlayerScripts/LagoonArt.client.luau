local w=workspace:WaitForChild("StealAFishWorld")
local M,V,C=Enum.Material,Vector3.new,Color3.fromHex
local function finish(p,c,m)
    p.Color=C(c)
    p.Material=m
    p.TopSurface=Enum.SurfaceType.Smooth
    p.BottomSurface=Enum.SurfaceType.Smooth
end
local rng=Random.new(329)
local function gateDetail(p)
    if not p:IsA("BasePart") then return end
    local n=p.Name
    if n=="Light" or n=="Rail" or n=="Gold" or n=="Sun" or n=="Nameplate" then
        finish(p,"E2B463",M.Metal)
        p.Reflectance=.12
    elseif n=="Glow" or n=="Spray" or n=="Vent" or n=="Foam" then
        finish(p,"65D5E3",M.SmoothPlastic)
    elseif n=="Panel" or n=="Base" or n=="Inset" then
        finish(p,n=="Panel" and "175278" or "123751",M.Metal)
    elseif n=="Current" then finish(p,"0B426E",M.SmoothPlastic)
    elseif n=="PortalVeil" then finish(p,"0C4D79",M.SmoothPlastic)
    elseif n=="Depth" then
        p.Color=C("041835"):Lerp(C("115587"),p.Size.Y/18)
    elseif n=="PortalSign" then
        finish(p,"0D304F",M.Metal)
        for _,l in p:GetDescendants() do
            if l:IsA("TextLabel") then l.Font=Enum.Font.GothamBold l.TextStrokeTransparency=.76 end
        end
    elseif n=="Core" then finish(p,"97E8F1",M.SmoothPlastic)
    elseif n=="Orbit" then finish(p,"F6CE80",M.Metal)
    elseif n=="ReefRock" then finish(p,"687D86",M.Slate)
    end
end
local function landscape(p)
    if not p:IsA("BasePart") then return end
    local n=p.Name
    if n:find("PlanterShrub") or n=="ShrubLayer" then
        finish(p,({"268467","399957","5DAA55"})[rng:NextInteger(1,3)],M.Grass)
        p.LocalTransparencyModifier=1
        -- Replace the toy shrub silhouette with a fan rooted in the planter.
        for i=-2,2 do
            local leaf=Instance.new("Part")
            leaf.Name="Fern"
            leaf.Size=Vector3.one
            leaf.Anchored,leaf.CanQuery,leaf.CanTouch,leaf.CanCollide=true,false,false,false
            local mesh=Instance.new("SpecialMesh",leaf)
            mesh.MeshType=Enum.MeshType.Sphere
            local height=rng:NextNumber(1.29,1.92)
            mesh.Scale=V(.59,height,.27)
            local rot=CFrame.Angles(0,i*2.4,0)*CFrame.Angles(.34+math.abs(i)*.38,0,0)
            leaf.CFrame=CFrame.new(p.Position-V(0,.62,0))*rot*CFrame.new(0,height*.45,0)
            finish(leaf,i==0 and "87BC51" or p.Color:ToHex(),M.SmoothPlastic)
            leaf.Parent=p
        end
    elseif n:find("PlanterBox") or n:find("BenchSeat") or n:find("WoodTrim") then finish(p,"A77952",M.Wood)
    elseif n:find("Soil") then finish(p,"584337",M.Ground)
    elseif n:find("Curb") or n:find("Plinth") then finish(p,"D4CBB6",M.Limestone)
    elseif n:find("Runner") or n=="MainPromenade" then finish(p,"C3986B",M.WoodPlanks)
    elseif n:find("MarketTile") then finish(p,"CBDADB",M.Marble)
    elseif n=="Canal" then finish(p,"3B7986",M.Slate)
    elseif n=="Meadow" then finish(p,"62B98A",M.Grass)
    elseif n=="Sandstone" then finish(p,"E4D0A5",M.Sandstone)
    elseif n:match("^RiverJetty_") or n:match("^BridgePier_") then finish(p,"B9875D",M.WoodPlanks)
    elseif n=="Coconut" then
        finish(p,"D8A444",M.SmoothPlastic)
        local mesh=p:FindFirstChildOfClass("SpecialMesh")
        if mesh then mesh.Scale*=rng:NextNumber(.74,.94) end
    elseif n=="Bark" then finish(p,({"986139","A96F42","B97A45"})[rng:NextInteger(1,3)],M.Wood)
    elseif n=="Leaf" or n=="LeafTip" then
        finish(p,"2A9154",M.Grass)
        p.Reflectance=0
        local mesh=p:FindFirstChildOfClass("SpecialMesh")
        if mesh then mesh.Scale*=V(rng:NextNumber(1,1.18),.86,1.08) end
    end
end
for _,p in w:GetChildren() do
    if p.Name=="BasePlazaDeck" then finish(p,"E0D8C3",M.Limestone) end
end
for _,name in {"BasePlazaDecor","TitanQuay","ArrivalHarborPier","OceanDecor"} do
    local root=w:WaitForChild(name)
    local function apply(p)
        if p:FindFirstAncestor("RiverPortal_North") or p:FindFirstAncestor("RiverPortal_South") then gateDetail(p)
        else landscape(p) end
    end
    for _,v in root:GetDescendants() do apply(v) end
    root.DescendantAdded:Connect(apply)
end
local grove=w.TitanQuay:WaitForChild("CoconutGrove")
for _,tree in grove:GetChildren() do
    local pivot=tree:GetPivot()
    local foot=CFrame.new(pivot.X,.62,pivot.Z)
    tree:PivotTo(foot*CFrame.Angles(0,rng:NextNumber(-.44,.44),0)*foot:ToObjectSpace(pivot))
end
