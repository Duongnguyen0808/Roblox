local b=workspace.StealAFishWorld.Bases.Base_1
for j=1,4 do
 local deck=game.ReplicatedStorage.HouseUpperPreview:Clone()
 deck.Name="Floor_"..j
 deck:PivotTo(deck:GetPivot()+Vector3.new(0,17*(j-1),0))
 deck.Parent=b.Floors
end
b:SetAttribute("UnlockedFloors",5)
return #b.Floors:GetChildren()