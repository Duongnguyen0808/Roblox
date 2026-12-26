local V=require("./Voyage")
local draws=0
local function run(s,n,x,y,hold,pulse)
 for i=1,n do
  V.step(s,x or 0,y or 0,hold,pulse and i==1,function()
   draws+=1
   return 99
  end)
 end
end
local function dive(x,y)
 local s=V.new(0)
 s.mode="dive" s.x=x s.y=y return s
end
local function go(s,x,y)
 for _=1,800 do
  local dx,dy=x-s.x,s.y-y
  if math.abs(dx)<.28 and math.abs(dy)<.28 then return end
  run(s,1,if math.abs(dx)<.28 then 0 else math.sign(dx),if math.abs(dy)<.28 then 0 else math.sign(dy))
 end
 error("no path")
end
for k=0,4 do
 local s=V.new(k)
 run(s,320,0,1)
 run(s,25,0,0,true)
 assert(s.mode=="dive")
 go(s,17,13)
 run(s,24,0,0,true)
 assert(s.fish)
 go(s,17,5) go(s,55,5) go(s,55,17) run(s,30,0,0,true)
 assert(s.tablet)
 go(s,55,5) go(s,87,5) go(s,87,22) run(s,80,0,0,true)
 assert(s.shell and s.pearl==(k==4) and draws==k+1)
 go(s,87,5) go(s,4,4)
 run(s,10,0,0,true)
 assert(s.mode=="return")
 run(s,320,0,-1) run(s,25,0,0,true)
 assert(s.mode=="home" and s.hit==0 and s.stamp)
 print("safe trip",k,s.time,s.ox)
end
for _,m in {{34,17,6},{72,22,5}} do
 local a=dive(m[1],m[2])
 run(a,20)
 assert(a.hit==0)
 run(a,30)
 assert(a.hit==1 and math.abs(a.ox-(97.5-m[3]))<.01)
 run(a,40)
 assert(a.hit==1)
 local b=dive(m[1],m[2])
 run(b,10) run(b,40,0,1)
 assert(b.hit==0)
 local c=dive(m[1],m[2])
 run(c,10) run(c,40,0,0,false,true)
 assert(c.hit==0 and c.pulse>0)
end
for x=0,94 do
 local s=dive(x,7)
 run(s,200)
 assert(s.hit==0)
end
local s=dive(72,22)
s.ox=19
run(s,80)
assert(s.hit==0)
run(s,400)
assert(s.mode=="return" and s.exhausted)
local t=dive(87,22)
run(t,60,0,0,true)
assert(not t.shell)
t.time=299.99
run(t,1)
assert(t.mode=="rescue")
print("PASS • route, odds, hits, warning, escape, pulse, refuge, exhaustion, timeout")

-- Sweep reaction delays at 20 Hz. Delay starts before the triggering simulation tick.
for _,m in {{34,17},{72,22}} do
 local last=-1
 for ticks=0,50 do
  local trial=dive(m[1],m[2])
  run(trial,ticks)
  run(trial,60,0,1)
  if trial.hit==0 then last=ticks end
 end
 print("last safe upward response",m[1],last*V.dt)
end
local reached=0
for ix=0,94 do
 for depth=2,27 do
  local trial=dive(ix,depth)
  run(trial,1)
  local count=0
  for _,m in trial.mobs do
   if m.state=="warn" then count+=1 end
  end
  assert(count<=1)
  if count>0 then
   reached+=1
   run(trial,11)
   run(trial,60,0,1)
   assert(trial.hit==0, "failed escape at "..ix..","..depth)
  end
 end
end
print("warning positions",reached)
