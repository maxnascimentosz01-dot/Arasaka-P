-- farm_rebirth.lua - Arasaka Premium tab file
__ARASAKA_FARM_PARTS = __ARASAKA_FARM_PARTS or {}
local function __ARASAKA_PART(order, fn)
    __ARASAKA_FARM_PARTS[#__ARASAKA_FARM_PARTS + 1] = { order = order, fn = fn }
end
__ARASAKA_PART(6543, function()
    CriarSeparadorFarm(farmRebirthScroll, "// REBIRTH PERSONALIZADO", 1)
    rebirthTargetBox = Instance.new("TextBox", farmRebirthScroll)
    rebirthTargetBox.LayoutOrder = 2
    rebirthTargetBox.Size = UDim2.new(1, -6, 0, 32)
    rebirthTargetBox.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
    rebirthTargetBox.BorderSizePixel = 0
    rebirthTargetBox.PlaceholderText = "REBIRTH META — digite a meta"
    rebirthTargetBox.Text = ""
    rebirthTargetBox.TextColor3 = Color3.fromRGB(244, 247, 252)
    rebirthTargetBox.PlaceholderColor3 = Color3.fromRGB(110, 110, 110)
    rebirthTargetBox.Font = Enum.Font.GothamBold
    rebirthTargetBox.TextSize = 12
    rebirthTargetBox.ClearTextOnFocus = false
    rebirthTargetBox.TextXAlignment = Enum.TextXAlignment.Left
    Instance.new("UICorner", rebirthTargetBox).CornerRadius = UDim.new(0, 2)
    rebirthTargetStroke = Instance.new("UIStroke", rebirthTargetBox)
    rebirthTargetStroke.Color = Color3.fromRGB(42, 42, 42)
    rebirthTargetStroke.Thickness = 1
    rebirthTargetBox.FocusLost:Connect(function()
        local newValue = tonumber(rebirthTargetBox.Text)
        if newValue and newValue > 0 then
            targetRebirthValue = math.floor(newValue)
            rebirthTargetBox.Text = tostring(targetRebirthValue)
        else
            rebirthTargetBox.Text = ""
        end
    end)
    targetRebirthButton = CriarBotaoFarmScroll(farmRebirthScroll, "AUTO REBIRTH TARGET", 3)
    btnUnifiedFarm = CriarBotaoFarmScroll(farmRebirthScroll, "FORÇA + REBIRTH 🏋️🔄", 4)
    btnOverlordRebirth = CriarBotaoFarmScroll(farmRebirthScroll, "PACK REBIRTH 👑", 5)
end)
__ARASAKA_PART(6616, function()
    btnConfigRebirth = Instance.new("TextButton", farmRebirthScroll)
    btnConfigRebirth.LayoutOrder = 6
    btnConfigRebirth.Size = UDim2.new(1, -6, 0, 32)
    btnConfigRebirth.BackgroundColor3 = Color3.fromRGB(236, 64, 88)
    btnConfigRebirth.Text = "CONFIGURAR REBIRTH ⚙️"
    btnConfigRebirth.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnConfigRebirth.Font = Enum.Font.GothamBold
    btnConfigRebirth.TextSize = 11
    Instance.new("UICorner", btnConfigRebirth).CornerRadius = UDim.new(0, 6)
    btnCustomRebirthToggle = CriarBotaoFarmScroll(farmRebirthScroll, "CUSTOM REBIRTH AUTO 🔄", 7)
end)
__ARASAKA_PART(6627, function()
    function AbrirJanelaConfigRebirth()
        local oldGui = targetGui:FindFirstChild("ArasakaConfigRebirth_Gui")
        if oldGui then oldGui:Destroy() end
        local configGui = Instance.new("ScreenGui", targetGui)
        configGui.AutoLocalize = false
        configGui.Name = "ArasakaConfigRebirth_Gui"
        configGui.IgnoreGuiInset = false
        pcall(function()configGui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets end)
        configGui.ResetOnSpawn = false
        configGui.DisplayOrder = 5000
        configGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        local bgOverlay = Instance.new("TextButton", configGui)
        bgOverlay.Size = UDim2.new(1, 0, 1, 0)
        bgOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        bgOverlay.BackgroundTransparency = 0.28
        bgOverlay.BorderSizePixel = 0
        bgOverlay.Text = ""
        bgOverlay.AutoButtonColor = false
        local mainFrame = Instance.new("Frame", configGui)
        mainFrame.Size = UDim2.new(0, 500, 0, 440)
        mainFrame.AnchorPoint=Vector2.new(.5,.5)
        mainFrame.Position=UDim2.fromScale(.5,.5)
        local fit=Instance.new("UIScale",mainFrame)
        local function fitConfig()
            local camera=workspace.CurrentCamera;local v=camera and camera.ViewportSize or Vector2.new(800,600)
            local top,bottom=game:GetService("GuiService"):GetGuiInset()
            local available=Vector2.new(v.X-top.X-bottom.X,v.Y-top.Y-bottom.Y)
            if bgOverlay.AbsoluteSize.X>0 and bgOverlay.AbsoluteSize.Y>0 then available=bgOverlay.AbsoluteSize end
            local width=math.max(100,math.min(500,available.X-24))
            local height=math.max(100,math.min(440,available.Y-24))
            fit.Scale=math.min(1,height/240,width/260)
            mainFrame.Size=UDim2.fromOffset(width/fit.Scale,height/fit.Scale)
            mainFrame.Position=UDim2.fromScale(.5,.5)
        end
        fitConfig()
        task.defer(fitConfig)
        local safeResize=bgOverlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitConfig)
        configGui.Destroying:Connect(function()safeResize:Disconnect()end)
        if workspace.CurrentCamera then
            local fitConnection=workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitConfig)
            configGui.Destroying:Connect(function()fitConnection:Disconnect()end)
        end
        mainFrame.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
        mainFrame.BorderSizePixel = 0
        mainFrame.Active, mainFrame.Draggable = true, false
        Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 4)
        local stroke = Instance.new("UIStroke", mainFrame)
        stroke.Color = Color3.fromRGB(150, 25, 25)
        stroke.Thickness = 1
        local topLine = Instance.new("Frame", mainFrame)
        topLine.Size = UDim2.new(1, 0, 0, 3)
        topLine.BackgroundColor3 = Color3.fromRGB(236, 64, 88)
        topLine.BorderSizePixel = 0
        local header = Instance.new("Frame", mainFrame)
        header.Size = UDim2.new(1, 0, 0, 58)
        header.Position = UDim2.new(0, 0, 0, 3)
        header.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
        header.BorderSizePixel = 0
        local logo = Instance.new("ImageLabel", header)
        logo.Size = UDim2.new(0, 30, 0, 30)
        logo.Position = UDim2.new(0, 14, 0.5, -15)
        logo.BackgroundTransparency = 1
        logo.Image = "rbxassetid://132397224962668"
        logo.ScaleType = Enum.ScaleType.Fit
        local titleLbl = Instance.new("TextLabel", header)
        titleLbl.Size = UDim2.new(1, -90, 0, 22)
        titleLbl.Position = UDim2.new(0, 52, 0, 8)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = "ARASAKA // REBIRTH CONFIG"
        titleLbl.TextColor3 = Color3.fromRGB(244, 247, 252)
        titleLbl.Font = Enum.Font.GothamBlack
        titleLbl.TextSize = 13
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        local subLbl = Instance.new("TextLabel", header)
        subLbl.Size = UDim2.new(1, -90, 0, 14)
        subLbl.Position = UDim2.new(0, 52, 0, 31)
        subLbl.BackgroundTransparency = 1
        subLbl.Text = "CORPORATION // PET LOADOUT MATRIX"
        subLbl.TextColor3 = Color3.fromRGB(155, 35, 35)
        subLbl.Font = Enum.Font.Code
        subLbl.TextSize = 8
        subLbl.TextXAlignment = Enum.TextXAlignment.Left
        local closeBtn = Instance.new("TextButton", mainFrame)
        closeBtn.Size = UDim2.new(0, 28, 0, 28)
        closeBtn.Position = UDim2.new(1, -46, 0, 12)
        closeBtn.Size=UDim2.fromOffset(36,36)
        closeBtn.BackgroundColor3 = Color3.fromRGB(23, 31, 43)
        closeBtn.BorderSizePixel = 0
        closeBtn.Text = "×"
        closeBtn.TextColor3 = Color3.fromRGB(236, 64, 88)
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 16
        Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 4)
        closeBtn.Activated:Connect(function() configGui:Destroy() end)
        bgOverlay.Activated:Connect(function() configGui:Destroy() end)
        local separator = Instance.new("Frame", mainFrame)
        separator.Size = UDim2.new(1, -24, 0, 1)
        separator.Position = UDim2.new(0, 12, 0, 65)
        separator.BackgroundColor3 = Color3.fromRGB(48, 60, 76)
        separator.BorderSizePixel = 0
        local matrixLabel = Instance.new("TextLabel", mainFrame)
        matrixLabel.Size = UDim2.new(1, -24, 0, 18)
        matrixLabel.Position = UDim2.new(0, 12, 0, 72)
        matrixLabel.BackgroundTransparency = 1
        matrixLabel.Text = "// 13 SLOTS    TRAINING / REBIRTH"
        matrixLabel.TextColor3 = Color3.fromRGB(90, 90, 90)
        matrixLabel.Font = Enum.Font.Code
        matrixLabel.TextSize = 8
        matrixLabel.TextXAlignment = Enum.TextXAlignment.Left
        local scrollSlots = Instance.new("ScrollingFrame", mainFrame)
        scrollSlots.Size = UDim2.new(1, -24, 1, -178)
        scrollSlots.Position = UDim2.new(0, 12, 0, 94)
        scrollSlots.BackgroundTransparency = 1
        scrollSlots.ScrollBarThickness = UserInputService.TouchEnabled and 7 or 4
        scrollSlots.ScrollingEnabled = true
        scrollSlots.ScrollingDirection = Enum.ScrollingDirection.Y
        scrollSlots.ElasticBehavior = Enum.ElasticBehavior.Never
        scrollSlots.Active = true
        local layoutSlots = Instance.new("UIListLayout", scrollSlots)
        layoutSlots.Padding = UDim.new(0, 6)
        layoutSlots:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            scrollSlots.CanvasSize = UDim2.new(0, 0, 0, layoutSlots.AbsoluteContentSize.Y + 10)
        end)
        local function GetAvailablePetsForSlot(slots,index)
            return CustomPetIdentity.options(slots,index,player:FindFirstChild("petsFolder"),MAX_EQUIPPED_PETS)
        end
        CustomPetIdentity.prepare(customFarmingSlots,player:FindFirstChild("petsFolder"),MAX_EQUIPPED_PETS)
        CustomPetIdentity.prepare(customRebirthSlots,player:FindFirstChild("petsFolder"),MAX_EQUIPPED_PETS)
        for i = 1, MAX_EQUIPPED_PETS do
            local slotFrame = Instance.new("Frame", scrollSlots)
            slotFrame.Size = UDim2.new(1, -6, 0, 64)
            slotFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
            slotFrame.BorderSizePixel = 0
            local slotStroke = Instance.new("UIStroke", slotFrame)
            slotStroke.Color = Color3.fromRGB(28, 28, 28)
            slotStroke.Thickness = 1
            Instance.new("UICorner", slotFrame).CornerRadius = UDim.new(0, 4)
            local btnSlotTrain = Instance.new("TextButton", slotFrame)
            btnSlotTrain.Size = UDim2.new(0.48, 0, 1, 0)
            btnSlotTrain.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
            btnSlotTrain.BorderSizePixel = 0
            btnSlotTrain.Text = "Tr. S" .. i .. ": " .. CustomPetIdentity.label(customFarmingSlots[i])
            btnSlotTrain.TextColor3 = Color3.fromRGB(220, 220, 220)
            btnSlotTrain.Font = Enum.Font.GothamBold
            btnSlotTrain.TextSize = 12
            Instance.new("UICorner", btnSlotTrain).CornerRadius = UDim.new(0, 4)
            btnSlotTrain.TextWrapped=true;btnSlotTrain.TextXAlignment=Enum.TextXAlignment.Left
            local padding=Instance.new("UIPadding",btnSlotTrain);padding.PaddingLeft=UDim.new(0,54);padding.PaddingRight=UDim.new(0,5)
            local photo=Instance.new("ImageLabel",btnSlotTrain);photo.Name="CustomRebirthPetPicture"
            photo.BackgroundTransparency=1;photo.Size=UDim2.fromOffset(44,44);photo.Position=UDim2.fromOffset(5,10)
            photo.ScaleType=Enum.ScaleType.Fit;photo.Image=ArasakaPetPicture(customFarmingSlots[i])
            btnSlotTrain:GetPropertyChangedSignal("Text"):Connect(function()photo.Image=ArasakaPetPicture(customFarmingSlots[i])end)

            btnSlotTrain.MouseEnter:Connect(function()
                btnSlotTrain.BackgroundColor3 = Color3.fromRGB(34, 9, 9)
            end)
            btnSlotTrain.MouseLeave:Connect(function()
                btnSlotTrain.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
            end)
            btnSlotTrain.Activated:Connect(function()
                playClickSound()
                local options = GetAvailablePetsForSlot(customFarmingSlots, i)
                AbrirMenuSelecao("Slot " .. i .. " - Time Treino", options, function(val)
                    customFarmingSlots[i] = val
                    btnSlotTrain.Text = "Tr. S" .. i .. ": " .. CustomPetIdentity.label(val)
                end)
            end)
            local btnSlotRebirth = Instance.new("TextButton", slotFrame)
            btnSlotRebirth.Size = UDim2.new(0.48, 0, 1, 0)
            btnSlotRebirth.Position = UDim2.new(0.52, 0, 0, 0)
            btnSlotRebirth.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
            btnSlotRebirth.BorderSizePixel = 0
            btnSlotRebirth.Text = "Rb. S" .. i .. ": " .. CustomPetIdentity.label(customRebirthSlots[i])
            btnSlotRebirth.TextColor3 = Color3.fromRGB(220, 220, 220)
            btnSlotRebirth.Font = Enum.Font.GothamBold
            btnSlotRebirth.TextSize = 12
            Instance.new("UICorner", btnSlotRebirth).CornerRadius = UDim.new(0, 4)
            btnSlotRebirth.TextWrapped=true;btnSlotRebirth.TextXAlignment=Enum.TextXAlignment.Left
            local padding=Instance.new("UIPadding",btnSlotRebirth);padding.PaddingLeft=UDim.new(0,54);padding.PaddingRight=UDim.new(0,5)
            local photo=Instance.new("ImageLabel",btnSlotRebirth);photo.Name="CustomRebirthPetPicture"
            photo.BackgroundTransparency=1;photo.Size=UDim2.fromOffset(44,44);photo.Position=UDim2.fromOffset(5,10)
            photo.ScaleType=Enum.ScaleType.Fit;photo.Image=ArasakaPetPicture(customRebirthSlots[i])
            btnSlotRebirth:GetPropertyChangedSignal("Text"):Connect(function()photo.Image=ArasakaPetPicture(customRebirthSlots[i])end)

            btnSlotRebirth.MouseEnter:Connect(function()
                btnSlotRebirth.BackgroundColor3 = Color3.fromRGB(34, 9, 9)
            end)
            btnSlotRebirth.MouseLeave:Connect(function()
                btnSlotRebirth.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
            end)
            btnSlotRebirth.Activated:Connect(function()
                playClickSound()
                local options = GetAvailablePetsForSlot(customRebirthSlots, i)
                AbrirMenuSelecao("Slot " .. i .. " - Time Rebirth", options, function(val)
                    customRebirthSlots[i] = val
                    btnSlotRebirth.Text = "Rb. S" .. i .. ": " .. CustomPetIdentity.label(val)
                end)
            end)
        end
        local btnSaveAndStart = Instance.new("TextButton", mainFrame)
        btnSaveAndStart.Name="RebirthConfirmButton"
        btnSaveAndStart.Size = UDim2.new(1, -24, 0, 52)
        btnSaveAndStart.Position = UDim2.new(0, 12, 1, -72)
        btnSaveAndStart.TextWrapped=true;btnSaveAndStart.Active=true
        btnSaveAndStart.BackgroundColor3 = Color3.fromRGB(150, 28, 28)
        btnSaveAndStart.BorderSizePixel = 0
        btnSaveAndStart.Text = "SALVAR & INICIAR FARM 💾"
        btnSaveAndStart.TextColor3 = Color3.fromRGB(255, 255, 255)
        btnSaveAndStart.Font = Enum.Font.GothamBold
        btnSaveAndStart.TextSize = 14
        Instance.new("UICorner", btnSaveAndStart).CornerRadius = UDim.new(0, 6)
        btnSaveAndStart.Activated:Connect(function()
            playClickSound()
            SalvarConfiguracaoPets()
            configGui:Destroy()
            customRebirthActive = true
            btnCustomRebirthToggle.Text = "CUSTOM REBIRTH AUTO: ON 🟢"
            btnCustomRebirthToggle.BackgroundColor3 = Color3.fromRGB(40, 160, 40)
            if startCustomRebirthWorker then startCustomRebirthWorker() end
            refreshTrainingWatchdog()
        end)
    end
end)
__ARASAKA_PART(6849, function()
    startTargetRebirthWorker = function()
	if not targetRebirthActive or targetRebirthValue <= 0 then
		Core:StopWorker("Farms.TargetRebirth")
		return false
	end
	if Core:IsWorkerRunning("Farms.TargetRebirth") then return true end
	return Core:StartWorker("Farms.TargetRebirth", function(isAlive)
		Core:BeginFarmTraining(player)
		local lastRequestAt = -math.huge
		while isAlive() and targetRebirthActive and targetRebirthValue > 0 do
			local ok, finished = pcall(function()
				local leaderstats = player:FindFirstChild("leaderstats")
				local rebirthsVal = leaderstats and (leaderstats:FindFirstChild("Rebirths") or leaderstats:FindFirstChild("Rebirth"))
				if not rebirthsVal then task.wait(0.15); return false end
				local currentRebirths = tonumber(rebirthsVal.Value) or 0
				if currentRebirths >= targetRebirthValue then
					targetRebirthActive = false
                    targetRebirthButton.Text = "AUTO REBIRTH TARGET: OFF"
					targetRebirthButton.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
					return true
				end

				local canRebirth = Core:GetFarmRebirthProgress(player)
				if canRebirth then
					local now = os.clock()
					if now - lastRequestAt >= 0.25 then
						lastRequestAt = now
						local rebirthRemote = getRebirthRemote()
						if rebirthRemote then
							local accepted = Core:RequestFarmRebirth(player, rebirthRemote)
						if accepted then
							local deadline = os.clock() + 8
							repeat
								if not isAlive() or not targetRebirthActive then return false end
								local latestStats = player:FindFirstChild("leaderstats")
								local latestRebirths = latestStats and (latestStats:FindFirstChild("Rebirths") or latestStats:FindFirstChild("Rebirth"))
								if latestRebirths and (tonumber(latestRebirths.Value) or 0) > currentRebirths then
									Core:BeginFarmTraining(player)
									return false
								end
								task.wait(0.1)
							until os.clock() >= deadline
						end
					end
                    end
				else
					Core:TrainRebirthStep(player, 4)
				end
				return false
			end)
			if not ok then
				warn("[ARASAKA][TARGET REBIRTH] Worker recuperou de erro:", finished)
				task.wait(0.25)
			elseif finished then
				break
			else
				RunService.Heartbeat:Wait()
			end
		end
	end)
end
targetRebirthButton.Activated:Connect(function()
	playClickSound()
	if targetRebirthActive then
		if Core:IsWorkerRunning("Farms.TargetRebirth") then
			targetRebirthActive = false
            targetRebirthButton.Text = "AUTO REBIRTH TARGET: OFF"
			targetRebirthButton.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
			Core:StopWorker("Farms.TargetRebirth")
		else
			startTargetRebirthWorker()
		end
	else
		if targetRebirthValue <= 0 then return end
		targetRebirthActive = true
        targetRebirthButton.Text = "AUTO REBIRTH TARGET: ON"
		targetRebirthButton.BackgroundColor3 = Color3.fromRGB(40, 120, 40)
		startTargetRebirthWorker()
	end
end)

function claimDailyLoginIfReady()
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	local dailyGui = playerGui and playerGui:FindFirstChild("dailyRewardsGui")
	local dailyPanel = dailyGui and dailyGui:FindFirstChild("DailyRewards")
	local content = dailyPanel and dailyPanel:FindFirstChild("Content")
	local rewards = content and content:FindFirstChild("Rewards")
	local events = ReplicatedStorage:FindFirstChild("rEvents")
	local remote = events and events:FindFirstChild("dailyRewardRemote")
	if not rewards or not remote or not remote:IsA("RemoteFunction") then return false, false end
	for _, day in ipairs(rewards:GetChildren()) do
		if day.Name:match("^Day%d+$") then
			local base = day:FindFirstChild("Base")
			local ready = base and base:FindFirstChild("ReadyText", true)
			local claimed = base and base:FindFirstChild("Claimed", true)
			if ready and ready.Visible and claimed and not claimed.Visible then
				local ok, result = pcall(function() return remote:InvokeServer("claim") end)
				return true, ok and result == true
			end
		end
	end
	return false, false
end
Core:StartWorker("Rewards.DailyLogin", function(isAlive)
	local lastClaimAttemptAt = -math.huge
	while isAlive() do
		if os.clock() - lastClaimAttemptAt >= 30 then
			local attempted = claimDailyLoginIfReady()
			if attempted then
				lastClaimAttemptAt = os.clock()
			end
		end
		task.wait(5)
	end
end)
btnConfigRebirth.Activated:Connect(function()
        playClickSound()
        AbrirJanelaConfigRebirth()
    end)
end)
__ARASAKA_PART(6968, function()
    startCustomRebirthWorker = function()
        if not customRebirthActive then
            Core:StopWorker("Farms.CustomRebirth")
            return
        end
        Core:StartWorker("Farms.CustomRebirth", function(isAlive)
            Core:BeginFarmTraining(player)
            local lastEquippedState = ""
            while isAlive() and customRebirthActive do
                local _, targetStr, rebirthsVal, strengthVal = Core:GetFarmRebirthProgress(player)
                if targetStr and rebirthsVal and strengthVal then
                    local repsBurst = player.MembershipType == Enum.MembershipType.Premium and 6 or 12
                    if lastEquippedState ~= "train" then
                        equipCustomSlotsTeam(customFarmingSlots)
                        lastEquippedState = "train"
                    end
                    while isAlive() and customRebirthActive and not Core:GetFarmRebirthProgress(player) do
                        Core:TrainRebirthStep(player, repsBurst)
                        task.wait(0.01)
                    end
                    if isAlive() and customRebirthActive and Core:GetFarmRebirthProgress(player) then
                        if lastEquippedState ~= "rebirth" then
                            equipCustomSlotsTeam(customRebirthSlots)
                            lastEquippedState = "rebirth"
                        end
                        local startR = rebirthsVal.Value
                        local rebirthRemote = getRebirthRemote()
                        repeat
                            Core:RequestFarmRebirth(player, rebirthRemote)
                            task.wait(0.1)
                        until rebirthsVal.Value > startR or not customRebirthActive or not isAlive()
                    end
                end
                RunService.Heartbeat:Wait()
            end
        end)
    end
    btnCustomRebirthToggle.Activated:Connect(function()
        playClickSound()
        customRebirthActive = not customRebirthActive
        btnCustomRebirthToggle.Text = "CUSTOM REBIRTH AUTO: " .. (customRebirthActive and "ON 🟢" or "OFF 🔴")
        btnCustomRebirthToggle.BackgroundColor3 = customRebirthActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if customRebirthActive then startCustomRebirthWorker() else Core:StopWorker("Farms.CustomRebirth") end
        refreshTrainingWatchdog()
    end)
end)
__ARASAKA_PART(7038, function()
    startUnifiedFarmWorker = function()
        if not autoUnifiedFarmActive then
            Core:StopWorker("Farms.AutoUnified")
            return
        end
        Core.RebirthTrainingRateCaps = Core.RebirthTrainingRateCaps or {}
        Core.RebirthTrainingRateCaps.AutoUnified = 250
        Core:StartWorker("Farms.AutoUnified", function(isAlive)
            Core:BeginFarmTraining(player)
            local lastRebirthTime = 0
            while isAlive() and autoUnifiedFarmActive do
                local event = getMuscleEvent()
                local rebirthRemote = getRebirthRemote()
                if event then
                    Core:TrainRebirthStep(player, 4)
                    if rebirthRemote and Core:GetFarmRebirthProgress(player) and (tick() - lastRebirthTime >= 0.25) then
                        Core:QueueFarmRebirth(player, rebirthRemote, function() return isAlive() and autoUnifiedFarmActive end)
                        lastRebirthTime = tick()
                    end
                    RunService.Heartbeat:Wait()
                else
                    task.wait(0.05)
                end
            end
            if Core.RebirthTrainingRateCaps then Core.RebirthTrainingRateCaps.AutoUnified = nil end
        end)
    end
    btnUnifiedFarm.Activated:Connect(function()
        playClickSound()
        autoUnifiedFarmActive = not autoUnifiedFarmActive
        Core.AutoUnifiedFarmActive = autoUnifiedFarmActive
        btnUnifiedFarm.Text = "FORÇA + REBIRTH: " .. (autoUnifiedFarmActive and "ON 🟢" or "OFF 🔴")
        btnUnifiedFarm.BackgroundColor3 = autoUnifiedFarmActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if autoUnifiedFarmActive then startUnifiedFarmWorker() else
            Core:StopWorker("Farms.AutoUnified")
            if Core.RebirthTrainingRateCaps then Core.RebirthTrainingRateCaps.AutoUnified = nil end
        end
        refreshTrainingWatchdog()
    end)
end)
__ARASAKA_PART(7314, function()
    function equipFarmingPetsOverlord(alive)
        return PackTeam.Equip("TREINO",alive)
    end
    function equipRebirthPetsOverlord(alive)
        return PackTeam.Equip("REBIRTH",alive)
    end

end)
__ARASAKA_PART(7321, function()
    startOverlordWorker = function()
        if not overlordRebirthActive then
            Core:StopWorker("Farms.Overlord")
            return
        end
        Core:StartWorker("Farms.Overlord", function(isAlive)
            Core:BeginFarmTraining(player)
            while isAlive() and overlordRebirthActive do
                if not equipFarmingPetsOverlord(isAlive)then task.wait(1);continue end
                local _, targetStr, rebirthsVal, strengthVal = Core:GetFarmRebirthProgress(player)
                if targetStr and rebirthsVal and strengthVal then
                    local repsBurst = player.MembershipType == Enum.MembershipType.Premium and 6 or 12
                    while isAlive() and overlordRebirthActive do
                        local ready, liveTarget, liveRebirths, liveStrength = Core:GetFarmRebirthProgress(player)
                        if not liveTarget or not liveRebirths or not liveStrength then break end
                        targetStr, rebirthsVal, strengthVal = liveTarget, liveRebirths, liveStrength
                        if ready then break end
                        Core:TrainRebirthStep(player, repsBurst)
                        task.wait(0.01)
                    end
                    local ready = Core:GetFarmRebirthProgress(player)
                    if isAlive() and overlordRebirthActive and ready then
                        while isAlive() and overlordRebirthActive and Core:GetFarmRebirthProgress(player)
                            and not equipRebirthPetsOverlord(isAlive) do task.wait(0.1) end
                        if not isAlive() or not overlordRebirthActive or not Core:GetFarmRebirthProgress(player) then continue end
                        local startR = rebirthsVal.Value
                        local rebirthRemote = getRebirthRemote()
                        repeat
                            Core:RequestFarmRebirth(player, rebirthRemote)
                            task.wait(0.1)
                        until rebirthsVal.Value > startR or not overlordRebirthActive or not isAlive()

                    end
                end
                task.wait(0.01)
            end
        end)
    end
    btnOverlordRebirth.Activated:Connect(function()
        playClickSound()
        overlordRebirthActive = not overlordRebirthActive
        PackTeam.SetActive(overlordRebirthActive)
        btnOverlordRebirth.Text = "PACK REBIRTH: " .. (overlordRebirthActive and "ON 🟢" or "OFF 🔴")
        btnOverlordRebirth.BackgroundColor3 = overlordRebirthActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if overlordRebirthActive then startOverlordWorker() else Core:StopWorker("Farms.Overlord") end
    end)
end)

__ARASAKA_CHAIN("farm_boss.lua")
