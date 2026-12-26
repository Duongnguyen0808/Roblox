local Vector3={zero=0}
local CFrame={lookAt=function(a)return {Position=a} end}
Vector3.new=function(x,y,z)return {X=x,Y=y,Z=z}end
local carry={Pending=function(p)return p.pending end}
local steal={IsCarrying=function(p)return p.steal end}
local toast={FireClient=function()end}
local remote={OnServerEvent={Connect=function(self,f) self.run=f end},FireClient=function()end}
local workspace={FindFirstChild=function()return true end}
remote.OnServerEvent:Connect(function(player)
 local char=player.Character
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 local root=char and char:FindFirstChild("HumanoidRootPart")
 if not root or not hum or hum.Health<=0 or hum.Sit or not workspace:FindFirstChild("OceanLab") then return end
 local now=os.clock()
 if now<(player:GetAttribute("NextLabRequest") or 0) then return end
 player:SetAttribute("NextLabRequest",now+1)
 local function warnUser(t) toast:FireClient(player,"Toast",t,{255,200,80}) end
 if carry.Pending(player) or steal.IsCarrying(player) or player:GetAttribute("StealingTank") then
  warnUser("Hãy trả cá về bể trước khi đến máy.") return
 end
 local waitLeft=(player:GetAttribute("NextPortHome") or 0)-now
 if waitLeft>0 then warnUser("Chờ "..math.ceil(waitLeft).." giây để di chuyển.") return end
 player:SetAttribute("NextPortHome",now+5)
 root.AssemblyLinearVelocity=Vector3.zero
 char:PivotTo(CFrame.lookAt(Vector3.new(25,4,0),Vector3.new(34,4,0)))
 remote:FireClient(player)
end)

local root={}
local moves=0
local p={Character={FindFirstChildOfClass=function()return {Health=100}end,FindFirstChild=function()return root end,PivotTo=function(_,cf)assert(cf.Position.X==25 and cf.Position.Z==0) moves+=1 end},GetAttribute=function(self,k)return self[k]end,SetAttribute=function(self,k,v)self[k]=v end}
for _,key in {"pending","steal","StealingTank"} do p[key]=true p.NextLabRequest=0 remote.OnServerEvent.run(p) p[key]=nil assert(moves==0) end
p.NextLabRequest=0 remote.OnServerEvent.run(p) assert(moves==1)
p.NextLabRequest=0 remote.OnServerEvent.run(p) assert(moves==1)
print("PASS")
