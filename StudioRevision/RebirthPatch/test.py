from pathlib import Path
import subprocess,sys
root=Path(__file__).parent
def read(name): return (root/(name+'.luau')).read_text(encoding='utf8')
config=read('RebirthConfig').split('\n',1)[1]
action=read('ProgressionManager').split('function ProgressionManager.DoRebirth',1)[1].split('function ProgressionManager.FusePair',1)[0]
test='''local BaseConfig=(function()
local BaseConfig={SlotsPerFloor=8,FloorHeight=17,TotalFloors=5,MaxSlots=40}
function BaseConfig.GetMaxSlots(rebirths)
	return math.min(40,8+rebirths)
end
function BaseConfig.GetUnlockedFloorCount(rebirths)
	return math.ceil(BaseConfig.GetMaxSlots(rebirths)/8)
end
return BaseConfig

end)()
local RebirthConfig=(function()
'''+config+'''
end)()
local data={Rebirths=0,HeldFish={a={StoredCash=15}}}
local player={}
local tanks={{},{},{},{}}
local base={Tanks={GetChildren=function() return tanks end}}
local BaseManager={PlayerBase={[player]=base},TankState={},
 GetMaxSlots=function() return math.max(data.LegacyCapacity or 0,8+data.Rebirths) end,
 UpdateTankVisual=function() end, RefreshBank=function() end,
 UpdateBaseFloors=function(_,n) assert(n==math.ceil((data.LegacyCapacity or 8+data.Rebirths)/8)) end,
 SyncPlayerTanksToData=function() end}
local game={GetService=function() return {IsStudio=function() return true end} end}
local gameEvent={FireClient=function() end}
local DataManager={Get=function() return data end}
local RarityConfig={Tiers={}}
for i,r in {"Rare","Epic","Legendary","Mythic","Sea God","Secret","OG","Titan"} do RarityConfig.Tiers[r]={Index=i} end
local FishRegistry={ById={{Rarity="Titan"}}}
local ProgressionManager={}
function ProgressionManager.DoRebirth'''+action+'''
local run=ProgressionManager.DoRebirth
local last=0
for i=1,32 do
 local r=RebirthConfig.GetNext(i-1)
 assert(r.CashRequired>last and r.MaxSlots==8+i and r.Count==(i-1)%4+1)
 assert((r.UnlockNote:find("Mở tầng")~=nil)==((i-1)%8==0))
 last=r.CashRequired
 data.Cash=last
 BaseManager.TankState={}
 run(player,i)
 assert(data.Rebirths==i-1 and data.Cash==last)
 for _,t in tanks do BaseManager.TankState[t]={FishData={SpeciesId=1,StoredCash=5},StoredCash=8} end
 local a=BaseManager.TankState[tanks[1]]
 a.Arrives=true run(player,i) a.Arrives=nil
 assert(data.Rebirths==i-1 and a.StoredCash==8)
 data.Cash-=1 run(player,i)
 assert(data.Rebirths==i-1 and data.Cash==last-1)
 data.Cash+=51 run(player,i)
 assert(data.Cash==0 and data.Rebirths==i and data.HeldFish.a.StoredCash==0)
 for _,t in tanks do local st=BaseManager.TankState[t] assert(st.StoredCash==0 and st.FishData.StoredCash==0 and st.FishData.SpeciesId==1) end
 data.Cash=1e14 run(player,i) assert(data.Rebirths==i and data.Cash==1e14)
 if i%8==1 or i==32 then print(i,last,r.UnlockNote) end
end
assert(not RebirthConfig.GetNext(32))
data.Rebirths=1 data.LegacyCapacity=16 run(player,2)
assert(data.LegacyCapacity==17)
data.LegacyCapacity=40 data.Cash=1e14 run(player,3)
assert(data.Cash==1e14 and data.Rebirths==2)
print("PASS")
'''
import tempfile
with tempfile.TemporaryDirectory() as tmp:
 p=Path(tmp)/'test.luau'
 p.write_text(test,encoding='utf8')
 subprocess.run([sys.argv[1],str(p)],check=True)
