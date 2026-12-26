-- Isolated Studio server command VM with its own mock DataManager cache.
local p=game.Players:GetPlayers()[1]
local b=workspace.StealAFishWorld.Bases.Base_1
local m=game.ServerScriptService.Modules
local h=require(m.HouseManager)
local dm=require(m.DataManager)
local d=dm.Get(p)
require(m.BaseManager).PlayerBase[p]=b
b:SetAttribute("OwnerUserId",0)
assert(not h.handle(p,"State"))
h.release(p,b)
assert(b:GetAttribute("HouseTier")==1 and not b.Floors.Floor_0:FindFirstChild("HouseTrim"))
b:SetAttribute("OwnerUserId",p.UserId)
d.Cash=249
local r=h.handle(p,"Buy",2,1,1)
assert(r.tier==1 and r.cash==249)
d.Cash=250
local writes=0
dm.Save=function() writes+=1 return writes>1 end
task.wait(.2)
r=h.handle(p,"Buy",2,1,1)
assert(r.tier==2 and r.cash==0)
task.wait(.2)
assert(h.handle(p,"State").saving)
task.wait(2.2)
assert(not h.handle(p,"State").saving and writes==2)
local saved=table.clone(d)
h.release(p,b)
h.attach(b,saved)
assert(b:GetAttribute("HouseTier")==2 and h.cooldown(b)==14 and h.duration(saved)==64)
p.Character:PivotTo(CFrame.new(0,3,0))
task.wait(.3)
assert(not h.handle(p,"State"))
return "PASS owner, insufficient, retry, range, reset, reattach, cooldown"