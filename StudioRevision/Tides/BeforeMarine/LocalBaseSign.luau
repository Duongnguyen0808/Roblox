local player=game.Players.LocalPlayer
local bases=workspace:WaitForChild("StealAFishWorld"):WaitForChild("Bases")
local function watch(base)
 local function refresh()
  local post=base:FindFirstChild("SignPost")
  local surface=post and post:FindFirstChild("OwnerSurface")
  local label=surface and surface:FindFirstChild("Label")
  if not label then return end
  local owner=base:GetAttribute("OwnerUserId") or 0
  if owner==player.UserId then
   label.Text="Căn cứ của bạn"
  elseif owner==0 then
   label.Text="Căn cứ trống"
  else
   local other=game.Players:GetPlayerByUserId(owner)
   if other then label.Text="Căn cứ của "..other.Name end
  end
 end
 base:GetAttributeChangedSignal("OwnerUserId"):Connect(function() task.defer(refresh) end)
 base.DescendantAdded:Connect(function(v) if v.Name=="Label" then task.defer(refresh) end end)
 refresh()
end
bases.ChildAdded:Connect(watch)
for _,base in bases:GetChildren() do watch(base) end