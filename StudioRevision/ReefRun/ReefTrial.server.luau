-- Disposable Studio rehearsal only. No profile, cash or live fish dependencies.
local Run=game:GetService("RunService")
if not Run:IsStudio() then return end
local Players=game:GetService("Players")
local folder=game:GetService("ReplicatedStorage"):WaitForChild("ReefTrial")
local V=require(folder:WaitForChild("Voyage"))
local channel=Instance.new("RemoteEvent")
channel.Name="Pilot"
local runs,logs={},{}
local rng=Random.new()
local function roll() return rng:NextInteger(0,99) end
local function close(p)
 runs[p]=nil
 channel:FireClient(p,false)
end
local function axis(n) return n==1 and 1 or n==-1 and -1 or 0 end
channel.OnServerEvent:Connect(function(p,cmd,x,y,hold,signal)
 local now=os.clock()
 local r=runs[p]
 if cmd=="stop" then
  if r then close(p) end
 elseif cmd=="start" and not r then
  local log=logs[p] or {misses=0,last=-10}
  if now-log.last<.6 or not p.Character then return end
  log.last=now logs[p]=log
  local s=V.new(log.misses)
  runs[p]={state=s,dx=0,up=0,last=now-1,character=p.Character}
  channel:FireClient(p,s)
 elseif cmd=="steer" and r and now-r.last>=.025 then
  r.last=now r.dx=axis(x) r.up=axis(y) r.hold=hold==true
  if signal==true then r.signal=true end
 end
end)
channel.Parent=folder
Players.PlayerRemoving:Connect(function(p) runs[p]=nil logs[p]=nil end)
local acc=0
local tickCount=0
Run.Heartbeat:Connect(function(delta)
 acc+=math.min(delta,.25)
 while acc>=V.dt do
  acc-=V.dt tickCount+=1
  local now=os.clock()
  for p,r in runs do
   local s=r.state
   if p.Character~=r.character or now-r.last>12 then
    close(p)
   elseif not r.done then
    if now-r.last>.45 then r.dx=0 r.up=0 r.hold=false end
    V.step(s,r.dx,r.up,r.hold,r.signal,roll)
    r.signal=false
    logs[p].misses=s.misses
    r.done=s.mode=="home" or s.mode=="rescue"
    if tickCount%2==0 or r.done then channel:FireClient(p,s) end
   end
  end
 end
end)
