return function(ctx)
	local kind=ctx.kind
	local Art=ctx.Art
	local GearConfig=ctx.GearConfig
	local THEME=ctx.THEME
	local actionRemote=ctx.actionRemote
	local bindButtonFeedback=ctx.bindButtonFeedback
	local closeModal=ctx.closeModal
	local data=ctx.data
	local formatNumber=ctx.formatNumber
	local lettering=ctx.lettering
	local mTitle=ctx.mTitle
	local makePill=ctx.makePill
	local navigation=ctx.navigation
	local playerCash=ctx.playerCash
	local scroll=ctx.scroll
	navigation(kind)

mTitle.Text = "CỬA HÀNG TRANG BỊ ĐẠI DƯƠNG"

		local balBar = Instance.new("Frame")
		balBar.LayoutOrder = 0
		balBar.Size = UDim2.new(1, -4, 0, 36)
		balBar.BackgroundColor3 = THEME.SubCardBg
		balBar.Parent = scroll
		Instance.new("UICorner", balBar).CornerRadius = UDim.new(0, 9)
		local balStroke = Instance.new("UIStroke")
		balStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		balStroke.Color = THEME.CardBorder
		balStroke.Thickness = 1
		balStroke.Transparency = 0.35
		balStroke.Parent = balBar

		local balLbl = Instance.new("TextLabel")
		balLbl.Position = UDim2.fromOffset(12, 0)
		balLbl.Size = UDim2.new(1, -24, 1, 0)
		balLbl.BackgroundTransparency = 1
		balLbl.Font = Enum.Font.GothamBold
		balLbl.TextSize = 13
		balLbl.TextXAlignment = Enum.TextXAlignment.Left
		balLbl.TextColor3 = THEME.Emerald
		balLbl.Text = "Số dư hiện tại: $" .. formatNumber(playerCash) .. "  •  Trang bị dùng để chống kẻ trộm cá"
		balLbl.Parent = balBar

		local gearTags = { "I", "II", "III", "IV" }
		for idx, g in ipairs(GearConfig.Items) do
			local owned = false
			if data and data.OwnedGear then
				for _, id in ipairs(data.OwnedGear) do
					if id == g.Id then owned = true break end
				end
			end
			local canAfford = playerCash >= g.Price

			local row = Instance.new("Frame")
			row.LayoutOrder = idx
			row.Size = UDim2.new(1, -4, 0, 78)
			row.BackgroundColor3 = THEME.CardBg
			row.Parent = scroll
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)
			local rStroke = Instance.new("UIStroke")
			rStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			rStroke.Thickness = 1.2
			rStroke.Color = owned and THEME.Emerald or (canAfford and THEME.Sky or THEME.CardBorder)
			rStroke.Transparency = 0.35
			rStroke.Parent = row

			local iconBox = Instance.new("TextLabel")
			iconBox.AnchorPoint = Vector2.new(0, 0.5)
			iconBox.Position = UDim2.new(0, 12, 0.5, 0)
			iconBox.Size = UDim2.fromOffset(44, 44)
			iconBox.BackgroundColor3 = owned and Color3.fromRGB(24, 62, 48) or Color3.fromRGB(26, 46, 76)
			iconBox.Font = Enum.Font.GothamBlack
			iconBox.TextSize = 15
			iconBox.TextColor3 = owned and THEME.Emerald or THEME.Sky
			iconBox.Name="GearIllustration"
            iconBox.Text=""
            require(game.ReplicatedStorage.Modules.UI.GearArt)(iconBox,g.Id)
			iconBox.Parent = row
			Instance.new("UICorner", iconBox).CornerRadius = UDim.new(0, 9)

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Position = UDim2.fromOffset(68, 8)
			nameLbl.Size = UDim2.new(1, -192, 0, 20)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBold
			nameLbl.TextSize = 14
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.TextColor3 = THEME.TextMain
			nameLbl.Text = g.Name
			nameLbl.Name="GearName"
            nameLbl.Parent = row

			local descLbl = Instance.new("TextLabel")
			descLbl.Position = UDim2.fromOffset(68, 28)
			descLbl.Size = UDim2.new(1, -192, 0, 18)
			descLbl.BackgroundTransparency = 1
			descLbl.Font = Enum.Font.GothamMedium
			descLbl.TextSize = 11
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.TextTruncate = Enum.TextTruncate.AtEnd
			descLbl.TextColor3 = THEME.TextMuted
			descLbl.Text = g.Id=="GoldenSlap" and "Gậy tát vàng hất văng đối thủ cực mạnh!" or g.Description
			descLbl.Name="GearDescription"
            descLbl.Parent = row

			local chipRow = Instance.new("Frame")
			chipRow.Position = UDim2.fromOffset(68, 49)
			chipRow.Size = UDim2.new(1, -192, 0, 22)
			chipRow.BackgroundTransparency = 1
			chipRow.Parent = row
			local chipList = Instance.new("UIListLayout")
			chipList.FillDirection = Enum.FillDirection.Horizontal
			chipList.SortOrder = Enum.SortOrder.LayoutOrder
			chipList.Padding = UDim.new(0, 6)
			chipList.Parent = chipRow

			makePill(chipRow, "Tầm " .. tostring(g.Range), THEME.Sky, Color3.fromRGB(20, 36, 58), 1)
			makePill(chipRow, "Hồi " .. tostring(g.Cooldown) .. "s", THEME.Gold, Color3.fromRGB(46, 38, 20), 2)
			makePill(chipRow, "Choáng " .. tostring(g.StunTime) .. "s", THEME.Violet, Color3.fromRGB(40, 26, 62), 3)

			local btn = Instance.new("TextButton")
			btn.AnchorPoint = Vector2.new(1, 0.5)
			btn.Position = UDim2.new(1, -12, 0.5, 0)
			btn.Size = UDim2.fromOffset(108, 40)
			btn.AutoButtonColor = false
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 13
			btn.Parent = row
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

			if owned then
				btn.BackgroundColor3 = Color3.fromRGB(32, 54, 48)
				btn.TextColor3 = THEME.Emerald
				btn.Text = "ĐÃ SỞ HỮU"
			elseif not canAfford then
				btn.BackgroundColor3 = THEME.LockedBg
				btn.TextColor3 = THEME.LockedText
				btn.Text = "$" .. formatNumber(g.Price)
				local lockStroke = Instance.new("UIStroke")
				lockStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				lockStroke.Color = Color3.fromRGB(96, 110, 134)
				lockStroke.Thickness = 1
				lockStroke.Parent = btn
				btn.MouseButton1Click:Connect(function()
					actionRemote:FireServer("BuyGear", g.Id)
				end)
			else
				btn.BackgroundColor3 = THEME.Emerald
				btn.TextColor3 = Color3.fromRGB(10, 24, 18)
				btn.Text = "MUA $" .. formatNumber(g.Price)
				bindButtonFeedback(btn, THEME.Emerald, THEME.EmeraldHover)
				btn.MouseButton1Click:Connect(function()
					actionRemote:FireServer("BuyGear", g.Id)
					closeModal()
				end)
			end
		end

end
