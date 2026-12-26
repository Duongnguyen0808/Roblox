-- Fixed step, plain tables only. The server supplies a roll on settlement.
local V = {}
V.dt = 1/20
V.odds = {15,20,30,50,100}
local dt=V.dt
local function size(x,y) return math.sqrt(x*x+y*y) end
local function near(s,x,y,r) return size(s.x-x,s.y-y)<=r end
local function msg(s,text) s.message=text s.untilTime=s.time+2 end
function V.new(misses)
 return {mode="sea", time=0, x=0, y=0, speed=0, ox=100, grace=0, pulse=0,
  misses=misses or 0, held=0, hit=0, untilTime=0, lock=0, nextAttack=0,
  mobs={{x=44,y=17,home=44,kind="helm",state="idle",timer=0},
        {x=72,y=22,home=72,kind="root",state="idle",timer=0}}}
end

local function set(m,state,t)
 m.state,m.timer=state,t
end
local function coast(s)
 s.mode="return" s.x=0 s.y=180 s.speed=0 s.held=0 s.lock=s.time+.8
end
local function retreat(s,m)
 set(m,"rest",4)
 m.x=m.home
 s.nextAttack=math.max(s.nextAttack,s.time+2)
end
local function isSafe(s)
 return s.y<=8 or s.x<25 or s.x>82 or near(s,55,17,4) or s.ox<=20
end
local function strike(s,m)
 if s.grace>0 or isSafe(s) then return end
 local damage=if m.kind=="helm" then 6 else 5
 s.ox=math.max(0,s.ox-damage)
 s.hit+=1 s.grace=4 s.held=0 s.nextAttack=s.time+4
 msg(s,"Trúng đòn  −"..damage.." giây oxy")
end
local function updateMobs(s,signal)
 local safe=isSafe(s)
 if signal and s.pulse<=0 then
  s.pulse=6
  for _,m in s.mobs do
   if near(s,m.x,m.y,14) then
    retreat(s,m)
    msg(s,"Đã đẩy lùi quái")
   end
  end
 end
 for _,m in s.mobs do
  m.timer=math.max(0,m.timer-dt)
  if safe and (m.state=="warn" or m.state=="rush") then
   retreat(s,m)
  elseif m.state=="rest" then
   if m.timer==0 then set(m,"idle",0) end
  elseif m.state=="idle" then
   -- Do not tell a diver below the attack lane to ascend into it.
   local aligned=m.kind~="helm" or math.abs(s.y-m.y)<=2.5
   if aligned and not safe and s.time>=s.nextAttack and near(s,m.x,m.y,13) then
    m.tx,m.ty=s.x,s.y
    if m.kind=="helm" then
     m.dir=if s.x<m.x then -1 else 1
     m.ty=m.y
     set(m,"warn",1.5)
    else
     set(m,"warn",1.8)
    end
    s.nextAttack=s.time+5
   end
  elseif m.state=="warn" and m.timer==0 then
   if m.kind=="helm" then
    set(m,"rush",.65)
   else
    if near(s,m.tx,m.ty,4) then strike(s,m) end
    retreat(s,m)
   end
  elseif m.state=="rush" then
   m.x+=m.dir*24*dt
   if math.abs(s.y-m.y)<=2.5 and math.abs(s.x-m.x)<=2.5 then
    strike(s,m) retreat(s,m)
   elseif m.timer==0 then
    retreat(s,m)
   end
  end
 end
end

function V.target(s)
 if s.mode=="sea" then
  if near(s,0,180,12) and s.speed<=4 then return "dive",.5 end
 elseif s.mode=="return" then
  if near(s,0,0,12) and s.speed<=4 then return "dock",.5 end
 elseif s.mode=="dive" then
  if near(s,4,4,5) and s.time>=s.lock then return "rise",.4 end
  if not s.fish and near(s,17,13,8) then return "fish",1.2 end
  if not s.tablet and near(s,55,17,6) then return "tablet",1.5 end
  if s.tablet and not s.shell and near(s,87,22,6) then return "shell",1.5 end
 end
 return "",1
end

function V.step(s,dx,up,hold,signal,roll)
 if s.mode=="home" or s.mode=="rescue" then return end
 s.time+=dt
 if s.time>=300 then s.mode="rescue" return end
 local divisor=math.max(1,size(dx,up))
 dx,up=dx/divisor,up/divisor
 local length=size(dx,up)
 if s.mode=="dive" then
  s.ox=math.max(0,s.ox-dt)
  s.grace=math.max(0,s.grace-dt)
  s.pulse=math.max(0,s.pulse-dt)
  if dx~=0 then s.face=math.sign(dx) end
  s.x=math.clamp(s.x+dx*8*dt,0,94)
  s.y=math.clamp(s.y-up*8*dt,2,27)
  updateMobs(s,signal)
  if s.ox<=0 then
   coast(s) s.exhausted=true msg(s,"Hết oxy • Đã kéo về bè")
   return
  end
 else
  s.speed=math.clamp(s.speed+(if length>0 then 12 else -24)*dt,0,12)
  if length>0 then s.fx,s.fy=dx,up end
  s.x=math.clamp(s.x+(s.fx or 0)*s.speed*dt,-32,32)
  s.y=math.clamp(s.y+(s.fy or 0)*s.speed*dt,0,180)
 end
 local action,t=V.target(s)
 if s.action~=action or not hold then s.held=0 end
 s.action=action
 if not hold or action=="" then return end
 s.held+=dt
 if s.held+1e-6<t then return end
 s.held=0
 if action=="dive" then
  s.mode="dive" s.x=4 s.y=4 s.speed=0 s.lock=s.time+1.5
 elseif action=="fish" then s.fish=true msg(s,"Đã bắt cá hề • 1/1")
 elseif action=="tablet" then s.tablet=true msg(s,"Đã đọc bia • Tìm sò bên phải")
 elseif action=="shell" then
  s.shell=true
  s.pearl=roll()<V.odds[s.misses+1]
  s.misses=if s.pearl then 0 else math.min(4,s.misses+1)
  msg(s,if s.pearl then "+1 ngọc biển và 1 mảnh" else "+1 mảnh vỏ")
 elseif action=="rise" then coast(s)
 elseif action=="dock" then
  s.mode="home" s.stamp=(s.fish or s.shell or false) and not s.exhausted
 end
end
return V
