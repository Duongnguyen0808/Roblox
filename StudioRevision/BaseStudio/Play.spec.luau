local api=game.ReplicatedStorage.FishRemotes.HouseAction
local function call(...)
 task.wait(.2)
 return api:InvokeServer(...)
end
assert(call("Buy",6,1,1).tier==1)
assert(call("Buy",2,1,1).cash==999999750)
assert(call("Buy",2,1,1).cash==999999750)
for i=3,6 do assert(call("Buy",i,i-1,i-1).tier==i) end
local r=call("Equip",2,6,6)
assert(r.duration==80 and r.cash==85382330 and r.look==2)
r=call("Equip",6,6,2)
return r