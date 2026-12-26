"""Print a Studio Edit command for an isolated controller integration check."""
from pathlib import Path
import sys

sys.stdout.reconfigure(encoding="utf-8")
root = Path(__file__).resolve().parent
stub = r'''local function event()
 return {Connect=function(self,fn) self.fire=fn end}
end
local t=20
local os={clock=function() return t end}
local folder=game.ReplicatedStorage.ReefTrial:Clone()
local fakeGui=Instance.new("Folder")
local player={Character={},CharacterRemoving=event(),WaitForChild=function() return fakeGui end,
 GetAttribute=function() return nil end,GetAttributeChangedSignal=function() return event() end}
local uis={InputBegan=event(),InputEnded=event(),WindowFocusReleased=event()}
local cas={BindActionAtPriority=function(self,name,fn) self.fn=fn end,UnbindAction=function(self)self.fn=nil end}
local run={IsStudio=function()return true end,RenderStepped=event(),Heartbeat=event()}
local pl={LocalPlayer=player,PlayerRemoving=event()}
local net={OnClientEvent=event(),OnServerEvent=event()}
function net:FireClient(p,state) assert(p==player) self.OnClientEvent.fire(state and table.clone(state) or false) end
function net:FireServer(...) self.OnServerEvent.fire(player,...) end
local pkg={WaitForChild=function(_,name) if name=="Pilot" then return net end return folder[name] end}
local services={RunService=run,ContextActionService=cas,UserInputService=uis,Players=pl,ReplicatedStorage={WaitForChild=function() return pkg end}}
local game={GetService=function(_,k)return services[k]end}
local workspace=Instance.new("Folder")
do
local Instance={new=function(k)assert(k=="RemoteEvent")return net end}
__SERVER__
end
do
__CLIENT__
end
local function step(n)
 for i=1,n do
  t+=.051
  run.RenderStepped.fire()
  run.Heartbeat.fire(.05)
 end
end
local function key(k,n)
 cas.fn("",Enum.UserInputState.Begin,{KeyCode=Enum.KeyCode[k]})
 step(n)
 cas.fn("",Enum.UserInputState.End,{KeyCode=Enum.KeyCode[k]})
 step(4)
end
local function toggle() uis.InputBegan.fire({KeyCode=Enum.KeyCode.F6},false) end
toggle()
local win=fakeGui.ReefTrialHUD.Dive
assert(win.Visible)
key("W",315) step(12)
key("E",15)
local a=win.Title.Text
assert(a:find("Oxy"),a)
key("D",33) key("S",22) key("E",30)
local bag=win.Bag.Text
assert(bag:find("1/1"),bag)
key("W",22) key("A",33) key("E",12)
key("S",315) step(12) key("E",14)
local h=win.Help.Text
assert(h:find("Đã về"),h)
toggle()
assert(not win.Visible and not cas.fn)
folder:Destroy() fakeGui:Destroy() workspace:Destroy()
return {a,bag,h}'''
print(stub.replace("__SERVER__", (root/"ReefTrial.server.luau").read_text(encoding="utf-8"))
      .replace("__CLIENT__", (root/"ReefPilot.client.luau").read_text(encoding="utf-8")))
