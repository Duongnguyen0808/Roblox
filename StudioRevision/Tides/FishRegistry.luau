local names=require(script.Parent:WaitForChild("MarineNames"))
local config = script.Parent.Parent:WaitForChild("Config")
local catalog = require(config:WaitForChild("FishCatalog"))
local saved = require(config:WaitForChild("SavedFish"))
local rarity = require(config:WaitForChild("RarityConfig"))
local swim = require(config:WaitForChild("SwimConfig"))
local profiles = require(script.Parent:WaitForChild("MarineProfiles"))
local atlas = {"rbxassetid://132846172033748",
    "rbxassetid://137152468733016",
    "rbxassetid://72726920690720",
    "rbxassetid://126228421258214",
    "rbxassetid://119465632152508",
    "rbxassetid://73192442751881",
    "rbxassetid://104651727504071",
    "rbxassetid://82729159118643",
    "rbxassetid://109518327956803",
    "rbxassetid://136041300358744",
    "rbxassetid://124651814156058",
    "rbxassetid://122576820011113",
    "rbxassetid://128451253937417",
    "rbxassetid://140569716512771",
    "rbxassetid://131619640943933",
    "rbxassetid://118687784149931",
    "rbxassetid://139304109038902"}
local registry = {Species={}, ById={}, ByRarity={}, Images={}, Entries={},
    StreamSwimSpeed=swim.StreamSpeed, ReturnSwimSpeed=swim.ReturnSpeed}
local visuals = {}
for id,group in profiles do
    visuals[id]={ModelName=id,Group=group,Profile=assert(swim.Profiles[group])}
end

local function register(tier, row, legacy)
    local id,name,price,income,length,target,scale,profile,color,accent,aura,enabled,rate,intensity,power,art = table.unpack(row,1,16)
    assert(not registry.ById[id], id)
    local sp = {Id=id, EnglishName=name, Name=names[id] or names[art] or name, Rarity=tier, Price=price, Income=income, Length=length,
        TargetLengthStuds=target, Scale=scale, Profile=profile, Color=Color3.fromHex(color),
        Accent=Color3.fromHex(accent), Aura=aura, AuraEnabled=enabled, AuraRate=rate,
        Intensity=intensity, Power=power}
    if legacy then
        local targetFish=assert(registry.ById[art],art)
        sp.Legacy=true
        sp.Sprite,sp.Cell=targetFish.Sprite,targetFish.Cell
        visuals[id]=visuals[art]
    else
        sp.ArtId=art
        sp.Sprite,sp.Cell=assert(atlas[1+(art-1)//9]),(art-1)%9
        registry.Images[id]=sp.Sprite
        assert(not registry.Species[art],id)
        registry.Species[art]=sp
        table.insert(registry.ByRarity[tier],sp)
    end
    registry.ById[id]=sp
    local visual=assert(visuals[id],id)
    registry.Entries[id]={FishId=id, DisplayName=sp.Name, Rarity=tier, PurchasePrice=price,
        IncomePerSecond=income, SpawnWeight=rarity.Tiers[tier].Weight, ModelName=visual.ModelName,
        ModelScale=length, SwimSpeed=swim.StreamSpeed, ReturnSpeed=swim.ReturnSpeed,
        AnimationProfile=visual.Group, AssetId=sp.Sprite, Cell=sp.Cell}
end
for _,tier in rarity.Order do
    registry.ByRarity[tier]={}
    for _,row in catalog[tier] do register(tier,row,false) end
end
for tier,rows in saved do
    for _,row in rows do register(tier,row,true) end
end
registry.ById.ca_he=registry.ById.clownfish
registry.Entries.ca_he=registry.Entries.clownfish
visuals.ca_he=visuals.clownfish
function registry.Get(id) return registry.Entries[id] end
function registry.Visual(id) return visuals[id] end
return registry
