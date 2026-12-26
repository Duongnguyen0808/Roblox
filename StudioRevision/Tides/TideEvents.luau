local C=require(game.ReplicatedStorage.Modules.Config.MutationConfig)
local E={}
local manual,expires=nil,0
function E.Refresh()
 local now=workspace:GetServerTimeNow()
 local name,active,deadline=C.Schedule(now)
 if now<expires then
  if manual then name,active,deadline=manual,true,expires
  elseif active then name,active,deadline=C.Schedule(deadline) end
 end
 workspace:SetAttribute("TideName",name)
 workspace:SetAttribute("TideEnd",deadline)
 workspace:SetAttribute("TideLive",active)
 return active and name or nil
end
function E.Set(name)
 local now=workspace:GetServerTimeNow()
 if name=="Stop" then
  local _,active,deadline=C.Schedule(now)
  manual=nil expires=active and deadline or 0
 elseif C.Chance[name] then
  if manual==name and now<expires then return false end
  manual=name expires=now+C.Duration
 else return false end
 E.Refresh()
 return true
end
return E