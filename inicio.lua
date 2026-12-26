-- inicio.lua - Arasaka Premium tab file
    introTop = Instance.new("Frame", tabInicio)
    introTop.Size = UDim2.new(1, -20, 0, 70)
    introTop.Position = UDim2.new(0, 10, 0, 8)
    introTop.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    introTop.BorderSizePixel = 0
    Instance.new("UICorner", introTop).CornerRadius = UDim.new(0, 4)
    introStroke = Instance.new("UIStroke", introTop)
    introStroke.Color = Color3.fromRGB(42, 42, 42)
    introAccent = Instance.new("Frame", introTop)
    introAccent.Size = UDim2.new(0, 3, 1, 0)
    introAccent.BackgroundColor3 = Color3.fromRGB(236, 64, 88)
    introAccent.BorderSizePixel = 0
    introLabel = Instance.new("TextLabel", introTop)
    introLabel.Size = UDim2.new(1, -32, 0, 25)
    introLabel.Position = UDim2.new(0, 17, 0, 11)
    introLabel.BackgroundTransparency = 1
    introLabel.Text = "BEM-VINDO DE VOLTA // @" .. player.Name
    introLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
    introLabel.Font = Enum.Font.GothamBlack
    introLabel.TextSize = 15
    introLabel.TextXAlignment = Enum.TextXAlignment.Left
    introSub = Instance.new("TextLabel", introTop)
    introSub.Size = UDim2.new(1, -32, 0, 16)
    introSub.Position = UDim2.new(0, 17, 0, 39)
    introSub.BackgroundTransparency = 1
    introSub.Text = "REDE ARASAKA // STATUS DO CLIENTE: ONLINE"
    introSub.TextColor3 = Color3.fromRGB(145, 35, 35)
    introSub.Font = Enum.Font.Code
    introSub.TextSize = 12
    introSub.TextXAlignment = Enum.TextXAlignment.Left
    sessionBadge = Instance.new("TextLabel", introTop)
    sessionBadge.Size = UDim2.new(0, 190, 0, 28)
    sessionBadge.Position = UDim2.new(1, -205, 0.5, -14)
    sessionBadge.BackgroundColor3 = Color3.fromRGB(21, 21, 21)
    sessionBadge.BorderSizePixel = 0
    sessionBadge.Text = "●  " .. Core.Version
    sessionBadge.TextColor3 = Color3.fromRGB(230, 170, 70)
    sessionBadge.Font = Enum.Font.Code
    sessionBadge.TextSize = 11
    sessionBadge.TextWrapped = true
    Instance.new("UICorner", sessionBadge).CornerRadius = UDim.new(0, 3)
    statsGrid = Instance.new("Frame", tabInicio)
    statsGrid.Size = UDim2.new(1, -20, 0, 205)
    statsGrid.Position = UDim2.new(0, 10, 0, 88)
    statsGrid.BackgroundTransparency = 1
    grid = Instance.new("UIGridLayout", statsGrid)
    grid.CellSize = UDim2.new(0.5, -6, 0, 96)
    grid.CellPadding = UDim2.new(0, 8, 0, 8)
    grid.SortOrder = Enum.SortOrder.LayoutOrder
    function CriarStatCard(titulo, icone, order)
        local card = Instance.new("Frame", statsGrid)
        card.LayoutOrder = order
        card.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
        card.BorderSizePixel = 0
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 4)
        local stroke = Instance.new("UIStroke", card)
        stroke.Color = Color3.fromRGB(35, 35, 35)
        local accent = Instance.new("Frame", card)
        accent.Size = UDim2.new(0, 2, 0, 52)
        accent.Position = UDim2.new(0, 0, 0.5, -26)
        accent.BackgroundColor3 = Color3.fromRGB(150, 28, 28)
        accent.BorderSizePixel = 0
        local icon = Instance.new("TextLabel", card)
        icon.Size = UDim2.new(0, 30, 0, 30)
        icon.Position = UDim2.new(0, 12, 0, 13)
        icon.BackgroundColor3 = Color3.fromRGB(22, 10, 10)
        icon.BorderSizePixel = 0
        icon.Text = icone
        icon.TextSize = 15
        Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 3)
        local title = Instance.new("TextLabel", card)
        title.Size = UDim2.new(1, -56, 0, 16)
        title.Position = UDim2.new(0, 50, 0, 14)
        title.BackgroundTransparency = 1
        title.Text = string.upper(titulo)
        title.TextColor3 = Color3.fromRGB(105, 105, 105)
        title.Font = Enum.Font.Code
        title.TextSize = 12
        title.TextXAlignment = Enum.TextXAlignment.Left
        local value = Instance.new("TextLabel", card)
        value.Size = UDim2.new(1, -56, 0, 27)
        value.Position = UDim2.new(0, 50, 0, 32)
        value.BackgroundTransparency = 1
        value.Text = "CARREGANDO..."
        value.TextColor3 = Color3.fromRGB(244, 247, 252)
        value.Font = Enum.Font.GothamBold
        value.TextSize = 16
        value.TextXAlignment = Enum.TextXAlignment.Left
        value.RichText = true
        return value
    end
    lblForca = CriarStatCard("Forca", "💪", 1)
    lblDura = CriarStatCard("Durabilidade", "🛡", 2)
    lblAgil = CriarStatCard("Agilidade", "⚡", 3)
    lblRebirths = CriarStatCard("Rebirths", "🔄️", 4)
    sessionPanel = Instance.new("Frame", tabInicio)
    sessionPanel.Size = UDim2.new(1, -20, 0, 67)
    sessionPanel.Position = UDim2.new(0, 10, 0, 304)
    sessionPanel.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
    sessionPanel.BorderSizePixel = 0
    Instance.new("UICorner", sessionPanel).CornerRadius = UDim.new(0, 4)
    sessionStroke = Instance.new("UIStroke", sessionPanel)
    sessionStroke.Color = Color3.fromRGB(35, 35, 35)
    playIcon = Instance.new("TextLabel", sessionPanel)
    playIcon.Size = UDim2.new(0, 35, 0, 35)
    playIcon.Position = UDim2.new(0, 12, 0.5, -17)
    playIcon.BackgroundColor3 = Color3.fromRGB(22, 10, 10)
    playIcon.BorderSizePixel = 0
    playIcon.Text = "◷"
    playIcon.TextColor3 = Color3.fromRGB(236, 64, 88)
    playIcon.TextSize = 17
    Instance.new("UICorner", playIcon).CornerRadius = UDim.new(0, 3)
    playTitle = Instance.new("TextLabel", sessionPanel)
    playTitle.Size = UDim2.new(0.5, 0, 0, 15)
    playTitle.Position = UDim2.new(0, 58, 0, 12)
    playTitle.BackgroundTransparency = 1
    playTitle.Text = "TEMPO DE SESSAO"
    playTitle.TextColor3 = Color3.fromRGB(105, 105, 105)
    playTitle.Font = Enum.Font.Code
    playTitle.TextSize = 8
    playTitle.TextXAlignment = Enum.TextXAlignment.Left
    lblPlaytime = Instance.new("TextLabel", sessionPanel)
    lblPlaytime.Size = UDim2.new(0.6, 0, 0, 24)
    lblPlaytime.Position = UDim2.new(0, 58, 0, 29)
    lblPlaytime.BackgroundTransparency = 1
    lblPlaytime.Text = "00h 00m 00s"
    lblPlaytime.TextColor3 = Color3.fromRGB(244, 247, 252)
    lblPlaytime.Font = Enum.Font.GothamBold
    lblPlaytime.TextSize = 13
    lblPlaytime.TextXAlignment = Enum.TextXAlignment.Left
    sessionCode = Instance.new("TextLabel", sessionPanel)
    sessionCode.Size = UDim2.new(0, 190, 0, 18)
    sessionCode.Position = UDim2.new(1, -202, 0.5, -9)
    sessionCode.BackgroundTransparency = 1
    sessionCode.Text = "SYS://ARASAKA/CLIENTE\nID://" .. tostring(player.UserId)
    sessionCode.TextColor3 = Color3.fromRGB(70, 70, 70)
    sessionCode.Font = Enum.Font.Code
    sessionCode.TextSize = 7
    sessionCode.TextXAlignment = Enum.TextXAlignment.Right
    initialStats = { Forca = nil, Dura = nil, Agil = nil, Rebirths = nil }
    function getRawStat(nome1, nome2)
        return Utils.ReadStat(player, nome1, nome2)
    end
    initialStats.Forca = getRawStat("Muscle", "Strength")
    initialStats.Dura = getRawStat("Durability")
    initialStats.Agil = getRawStat("Agility", "Speed")
    initialStats.Rebirths = getRawStat("Rebirths", "Rebirth")
    Core:StartWorker("UI.DashboardStats", function(isAlive)
        while isAlive() do
            if abas["Início"] and abas["Início"].container.Visible then
                pcall(function()
                    local curForca = getRawStat("Muscle", "Strength")
                    local curDura = getRawStat("Durability")
                    local curAgil = getRawStat("Agility", "Speed")
                    local curRebirths = getRawStat("Rebirths", "Rebirth")
                    local gainForca = curForca - (initialStats.Forca or curForca)
                    local gainDura = curDura - (initialStats.Dura or curDura)
                    local gainAgil = curAgil - (initialStats.Agil or curAgil)
                    local gainRebirths = curRebirths - (initialStats.Rebirths or curRebirths)
                    lblForca.Text = string.format("%s <font color='#50ff50'>(+%s)</font>", FormatNumber(curForca), FormatNumber(gainForca))
                    lblDura.Text = string.format("%s <font color='#50ff50'>(+%s)</font>", FormatNumber(curDura), FormatNumber(gainDura))
                    lblAgil.Text = string.format("%s <font color='#50ff50'>(+%s)</font>", FormatNumber(curAgil), FormatNumber(gainAgil))
                    lblRebirths.Text = string.format("%s <font color='#50ff50'>(+%s)</font>", FormatNumber(curRebirths), FormatNumber(gainRebirths))
                    local elapsed = os.time() - startTime
                    local hours = math.floor(elapsed / 3600)
                    local mins = math.floor((elapsed % 3600) / 60)
                    local secs = elapsed % 60
                    lblPlaytime.Text = string.format("%02dh %02dm %02ds", hours, mins, secs)
                end)
            end
            task.wait(1)
        end
    end)
    FarmResumeContext = {
        Saved = false,
        FarmName = nil,
        CFrame = nil,
        ToolName = nil,
        Prompt = nil,
        SavedAt = 0,
    }
    BossDamageHudState = {
        AutoBossEnabled = false,
        BossAlive = false,
    }
    QuestBossDamageTeam = nil
    PauseFarmsForQuest = function() end
    ResumeFarmsAfterQuest = function() end
    RestoreFarmContext = function() return false end
    RestoreQuestFarmContext = function() return false end
    CaptureBossReturnContext = function() return false end
    FarmQuestPaused = false
    BossPriorityNow = function() return false end
    BossAutoEnabled = function() return false end
    -- Shared with Enchantments: these helpers must outlive Farms:Init's scope.
    getBossTargetForFarm, equipPunch, queueBossWeight = nil, nil, nil

__ARASAKA_CHAIN("doar.lua")
