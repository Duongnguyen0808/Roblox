return function(ctx)
	local FishRegistry=ctx.FishRegistry
	local RarityConfig=ctx.RarityConfig
	local RebirthConfig=ctx.RebirthConfig
	local THEME=ctx.THEME
	local actionRemote=ctx.actionRemote
	local bindButtonFeedback=ctx.bindButtonFeedback
	local closeModal=ctx.closeModal
	local data=ctx.data
	local formatNumber=ctx.formatNumber
	local mTitle=ctx.mTitle
	local makePill=ctx.makePill
	local player=ctx.player
	local playerCash=ctx.playerCash
	local scroll=ctx.scroll
		mTitle.Text = "HỆ THỐNG REBIRTH"
		local curReb = data and data.Rebirths or 0
		local curBonuses = RebirthConfig.GetBonuses(curReb)
		curBonuses.MaxSlots=player:GetAttribute("MaxSlots") or curBonuses.MaxSlots
		local nextReq = RebirthConfig.GetNext(curReb, curBonuses.MaxSlots)

		-- Card 1: Current Status & Active Bonuses
		local statusCard = Instance.new("Frame")
		statusCard.LayoutOrder = 1
		statusCard.Size = UDim2.new(1, -4, 0, 74)
		statusCard.BackgroundColor3 = THEME.CardBg
		statusCard.Parent = scroll
		Instance.new("UICorner", statusCard).CornerRadius = UDim.new(0, 10)
		local stStroke = Instance.new("UIStroke")
		stStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stStroke.Color = THEME.Violet
		stStroke.Thickness = 1.4
		stStroke.Transparency = 0.3
		stStroke.Parent = statusCard

		local curTitle = Instance.new("TextLabel")
		curTitle.Position = UDim2.fromOffset(14, 10)
		curTitle.Size = UDim2.new(1, -28, 0, 22)
		curTitle.BackgroundTransparency = 1
		curTitle.Font = Enum.Font.GothamBlack
		curTitle.TextSize = 15
		curTitle.TextXAlignment = Enum.TextXAlignment.Left
		curTitle.TextColor3 = Color3.fromRGB(210, 168, 255)
		curTitle.Text = "CẤP REBIRTH HIỆN TẠI: " .. tostring(curReb)
		curTitle.Parent = statusCard

		local bonusRow = Instance.new("Frame")
		bonusRow.Position = UDim2.fromOffset(14, 38)
		bonusRow.Size = UDim2.new(1, -28, 0, 24)
		bonusRow.BackgroundTransparency = 1
		bonusRow.Parent = statusCard
		local bList = Instance.new("UIListLayout")
		bList.FillDirection = Enum.FillDirection.Horizontal
		bList.SortOrder = Enum.SortOrder.LayoutOrder
		bList.Padding = UDim.new(0, 8)
		bList.Parent = bonusRow

		makePill(bonusRow, string.format("Thu nhập: x%.1f", curBonuses.IncomeMultiplier), THEME.Gold, Color3.fromRGB(48, 38, 18), 1)
		makePill(bonusRow, string.format("Khiên: +%ds", curBonuses.ExtraShieldSec), THEME.Sky, Color3.fromRGB(20, 38, 62), 2)
		makePill(bonusRow, string.format("Số ô: %d", curBonuses.MaxSlots), THEME.Emerald, Color3.fromRGB(20, 48, 40), 3)

		if nextReq then
			local hasCash = playerCash >= nextReq.CashRequired
			local minTier = RarityConfig.Tiers[nextReq.MinRarity]
			local minIdx = minTier and minTier.Index or 1
			local matches=0
			if data and data.Tanks then
				for _, t in ipairs(data.Tanks) do
					local sp = FishRegistry.ById[t.SpeciesId]
					local rT = sp and RarityConfig.Tiers[sp.Rarity]
					if rT and rT.Index >= minIdx then
						matches+=1
					end
				end
			end

			local hasReqFish=matches>=nextReq.Count
			-- Card 2: Requirements Checklist + Progress Bar
			local reqCard = Instance.new("Frame")
			reqCard.LayoutOrder = 2
			reqCard.Size = UDim2.new(1, -4, 0, 134)
			reqCard.BackgroundColor3 = THEME.CardBg
			reqCard.Parent = scroll
			Instance.new("UICorner", reqCard).CornerRadius = UDim.new(0, 10)
			local rqStroke = Instance.new("UIStroke")
			rqStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			rqStroke.Color = THEME.CardBorder
			rqStroke.Thickness = 1.2
			rqStroke.Transparency = 0.25
			rqStroke.Parent = reqCard

			local reqHdr = Instance.new("TextLabel")
			reqHdr.Position = UDim2.fromOffset(14, 10)
			reqHdr.Size = UDim2.new(1, -28, 0, 20)
			reqHdr.BackgroundTransparency = 1
			reqHdr.Font = Enum.Font.GothamBold
			reqHdr.TextSize = 14
			reqHdr.TextXAlignment = Enum.TextXAlignment.Left
			reqHdr.TextColor3 = THEME.TextMain
			reqHdr.Text = "Điều kiện lên Rebirth " .. tostring(nextReq.Level)
			reqHdr.Parent = reqCard

			local cashStatusLbl = Instance.new("TextLabel")
			cashStatusLbl.Position = UDim2.fromOffset(14, 36)
			cashStatusLbl.Size = UDim2.new(1, -28, 0, 18)
			cashStatusLbl.BackgroundTransparency = 1
			cashStatusLbl.Font = Enum.Font.GothamBold
			cashStatusLbl.TextScaled = true
			cashStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
			cashStatusLbl.TextColor3 = hasCash and THEME.Emerald or THEME.TextMuted
			cashStatusLbl.Text = string.format("%s Tiền: $%s / $%s",
				hasCash and "[ĐẠT]" or "[CHƯA ĐỦ]", formatNumber(playerCash), formatNumber(nextReq.CashRequired))
			cashStatusLbl.Parent = reqCard

			local barBg = Instance.new("Frame")
			barBg.Position = UDim2.fromOffset(14, 58)
			barBg.Size = UDim2.new(1, -28, 0, 10)
			barBg.BackgroundColor3 = THEME.SubCardBg
			barBg.Parent = reqCard
			Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

			local barFill = Instance.new("Frame")
			barFill.Size = UDim2.new(math.clamp(playerCash / math.max(1, nextReq.CashRequired), 0, 1), 0, 1, 0)
			barFill.BackgroundColor3 = hasCash and THEME.Emerald or THEME.Violet
			barFill.Parent = barBg
			Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

			local fishStatusLbl = Instance.new("TextLabel")
			fishStatusLbl.Position = UDim2.fromOffset(14, 78)
			fishStatusLbl.Size = UDim2.new(1, -28, 0, 20)
			fishStatusLbl.BackgroundTransparency = 1
			fishStatusLbl.Font = Enum.Font.GothamBold
			fishStatusLbl.TextSize = 12
			fishStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
			fishStatusLbl.TextColor3 = hasReqFish and THEME.Emerald or THEME.TextMuted
			fishStatusLbl.Text = string.format("%s Cá bậc %s trở lên  ("..matches.."/"..nextReq.Count..")",
				hasReqFish and "[ĐẠT]" or "[CHƯA CÓ]", nextReq.MinRarity)
			fishStatusLbl.Parent = reqCard

			local warnNote = Instance.new("TextLabel")
			warnNote.Position = UDim2.fromOffset(14, 102)
			warnNote.Size = UDim2.new(1, -28, 0, 20)
			warnNote.BackgroundTransparency = 1
			warnNote.Font = Enum.Font.GothamMedium
			warnNote.TextSize = 11
			warnNote.TextXAlignment = Enum.TextXAlignment.Left
			warnNote.TextColor3 = Color3.fromRGB(235, 175, 95)
			warnNote.Text = "Ví và tiền chưa thu về $0. Giữ toàn bộ cá."
			warnNote.Parent = reqCard

			-- Card 3: Permanent Rewards
			local rewCard = Instance.new("Frame")
			rewCard.LayoutOrder = 3
			rewCard.Size = UDim2.new(1, -4, 0, 66)
			rewCard.BackgroundColor3 = THEME.SubCardBg
			rewCard.Parent = scroll
			Instance.new("UICorner", rewCard).CornerRadius = UDim.new(0, 10)
			local rwStroke = Instance.new("UIStroke")
			rwStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			rwStroke.Color = THEME.Gold
			rwStroke.Thickness = 1.2
			rwStroke.Transparency = 0.4
			rwStroke.Parent = rewCard

			local rewLbl = Instance.new("TextLabel")
			rewLbl.Position = UDim2.fromOffset(14, 8)
			rewLbl.Size = UDim2.new(1, -28, 1, -16)
			rewLbl.BackgroundTransparency = 1
			rewLbl.Font = Enum.Font.GothamBold
			rewLbl.TextSize = 13
			rewLbl.TextWrapped = true
			rewLbl.TextXAlignment = Enum.TextXAlignment.Left
			rewLbl.TextColor3 = THEME.Gold
			rewLbl.Text = nextReq.UnlockNote
			rewLbl.Parent = rewCard

			local canRebirth = hasCash and hasReqFish
			local rbBtn = Instance.new("TextButton")
			rbBtn.LayoutOrder = 4
			rbBtn.Size = UDim2.new(1, -4, 0, 44)
			rbBtn.AutoButtonColor = false
			rbBtn.Font = Enum.Font.GothamBlack
			rbBtn.TextSize = 15
			rbBtn.Parent = scroll
			Instance.new("UICorner", rbBtn).CornerRadius = UDim.new(0, 10)

			if canRebirth then
				rbBtn.BackgroundColor3 = THEME.Violet
				rbBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
				rbBtn.Text = "THỰC HIỆN REBIRTH CẤP " .. tostring(nextReq.Level)
				bindButtonFeedback(rbBtn, THEME.Violet, THEME.VioletHover)
				rbBtn.MouseButton1Click:Connect(function()
					actionRemote:FireServer("DoRebirth", nextReq.Level)
					closeModal()
				end)
			else
				rbBtn.BackgroundColor3 = THEME.LockedBg
				rbBtn.TextColor3 = THEME.LockedText
				rbBtn.Text = "CHƯA ĐỦ ĐIỀU KIỆN REBIRTH"
				local lkStroke = Instance.new("UIStroke")
				lkStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				lkStroke.Color = Color3.fromRGB(92, 106, 130)
				lkStroke.Thickness = 1.2
				lkStroke.Parent = rbBtn
				rbBtn.Interactable = false
			end
		else
			local maxCard = Instance.new("Frame")
			maxCard.LayoutOrder = 2
			maxCard.Size = UDim2.new(1, -4, 0, 88)
			maxCard.BackgroundColor3 = THEME.SubCardBg
			maxCard.Parent = scroll
			Instance.new("UICorner", maxCard).CornerRadius = UDim.new(0, 10)
			local maxLbl = Instance.new("TextLabel")
			maxLbl.Size = UDim2.fromScale(1, 1)
			maxLbl.BackgroundTransparency = 1
			maxLbl.Font = Enum.Font.GothamBlack
			maxLbl.TextSize = 16
			maxLbl.TextColor3 = THEME.Gold
			maxLbl.Text = "Đã mở đủ " .. curBonuses.MaxSlots .. " ô cá!"
			maxLbl.Parent = maxCard
		end

end
