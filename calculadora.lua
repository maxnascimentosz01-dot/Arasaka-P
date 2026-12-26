-- calculadora.lua - Arasaka Premium tab file
    function Calculator:Init()
        local tab = abas["Calculadora"] and abas["Calculadora"].container
        if not tab then return end
        local scroll = Instance.new("ScrollingFrame", tab)
        scroll.Name="CalculatorScroll"
        scroll.Active=true;scroll.ScrollingEnabled=true
        scroll.ScrollingDirection=Enum.ScrollingDirection.Y
        scroll.ElasticBehavior=Enum.ElasticBehavior.Never
        scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
        scroll.ClipsDescendants=true
        scroll.Size = UDim2.new(1, -20, 1, -10)
        scroll.Position = UDim2.new(0, 10, 0, 5)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = UserInputService.TouchEnabled and 7 or 4
        scroll.ScrollBarImageColor3 = Color3.fromRGB(110, 20, 20)
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        local bottom=Instance.new("UIPadding",scroll)
        bottom.PaddingBottom=UDim.new(0,24)
        local layout = Instance.new("UIListLayout", scroll)
        layout.Padding = UDim.new(0, 7)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 24)
        end)
        local header = Instance.new("TextLabel", scroll)
        header.LayoutOrder = 1
        header.Size = UDim2.new(1, -6, 0, 42)
        header.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
        header.BorderSizePixel = 0
        header.Text = "  📊 CALCULADORA // STATUS E GANHOS DO TREINO"
        header.TextColor3 = Color3.fromRGB(244, 247, 252)
        header.Font = Enum.Font.GothamBlack
        header.TextSize = 12
        header.TextXAlignment = Enum.TextXAlignment.Left
        Instance.new("UICorner", header).CornerRadius = UDim.new(0, 4)
        local hs = Instance.new("UIStroke", header)
        hs.Color = Color3.fromRGB(55, 55, 55)
        local info = Instance.new("TextLabel", scroll)
        info.LayoutOrder = 2
        info.Size = UDim2.new(1, -6, 0, 46)
        info.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
        info.BorderSizePixel = 0
        info.Text = "AGUARDANDO PRIMEIRO GANHO"
        info.TextColor3 = Color3.fromRGB(232, 232, 232)
        info.Font = Enum.Font.GothamMedium
        info.TextSize = 13
        info.TextXAlignment = Enum.TextXAlignment.Left
        info.TextWrapped = true
        local infoPadding = Instance.new("UIPadding", info)
        infoPadding.PaddingLeft = UDim.new(0, 12)
        infoPadding.PaddingRight = UDim.new(0, 10)
        Instance.new("UICorner", info).CornerRadius = UDim.new(0, 4)
        local function rawStat(a, b)
            return Utils.ReadStat(player, a, b)
        end
        local function nice(n)
            return Utils.FormatNumber(n, 2)
        end
        local function makeCard(title, order)
            local card = Instance.new("Frame", scroll)
            card.LayoutOrder = order
            card.Size = UDim2.new(1, -6, 0, 110)
            card.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
            card.BorderSizePixel = 0
            Instance.new("UICorner", card).CornerRadius = UDim.new(0, 4)
            local stroke = Instance.new("UIStroke", card)
            stroke.Color = Color3.fromRGB(42, 42, 42)
            stroke.Thickness = 1
            local line = Instance.new("Frame", card)
            line.Size = UDim2.new(0, 3, 1, 0)
            line.BackgroundColor3 = Color3.fromRGB(190, 30, 30)
            line.BorderSizePixel = 0
            local name = Instance.new("TextLabel", card)
            name.Size = UDim2.new(1, -24, 0, 25)
            name.Position = UDim2.new(0, 14, 0, 7)
            name.BackgroundTransparency = 1
            name.Text = title
            name.TextColor3 = Color3.fromRGB(244, 247, 252)
            name.Font = Enum.Font.GothamBold
            name.TextSize = 14
            name.TextXAlignment = Enum.TextXAlignment.Left
            local values = Instance.new("TextLabel", card)
            values.Size = UDim2.new(1, -28, 0, 72)
            values.Position = UDim2.new(0, 14, 0, 31)
            values.BackgroundTransparency = 1
            values.Text = "AGUARDANDO AMOSTRA DE TREINO..."
            values.TextColor3 = Color3.fromRGB(195, 204, 218)
            values.Font = Enum.Font.GothamBold
            values.TextSize = 13
            values.TextXAlignment = Enum.TextXAlignment.Left
            values.TextWrapped = true
            values.TextYAlignment = Enum.TextYAlignment.Top
            return values
        end
        local labels = {
            Forca = makeCard("💪 FORÇA", 3),
            Dura = makeCard("🛡️ DURABILIDADE", 4),
            Agil = makeCard("⚡ AGILIDADE", 5),
            Rebirths = makeCard("🔄 RENASCIMENTOS", 6)
        }
        -- Calculadora de treino: média dos ganhos positivos pelo tempo medido.
        local samplers = {
            {read = function() return rawStat("Muscle", "Strength") end, label = labels.Forca},
            {read = function() return rawStat("Durability") end, label = labels.Dura},
            {read = function() return rawStat("Agility", "Speed") end, label = labels.Agil},
            {read = function() return rawStat("Rebirths", "Rebirth") end, label = labels.Rebirths}
        }
        local state = {enabled = true, elapsed = 0, started = false, last = os.clock(), nextAverage = 10}
        local function control(text, order)
            local button = Instance.new("TextButton", scroll)
            button.LayoutOrder = order
            button.Size = UDim2.new(1, -6, 0, 44)
            button.BackgroundColor3 = Color3.fromRGB(85, 18, 24)
            button.TextColor3 = Color3.fromRGB(245, 245, 245)
            button.Font = Enum.Font.GothamBold
            button.TextSize = 13
            button.Text = text
            Instance.new("UICorner", button).CornerRadius = UDim.new(0, 4)
            return button
        end
        local pauseButton = control("PAUSAR MEDIÇÃO", 7)
        local resetButton = control("ZERAR CÁLCULOS", 8)
        local function render()
            for _, sample in ipairs(samplers) do
                local rate = sample.rate or 0
                sample.label.Text = string.format(
                    "ATUAL %s  |  GANHO +%s\n%s/s  |  %s/min  |  %s/h\n%s/dia  |  %s/semana",
                    nice(sample.current), nice(sample.gain), nice(rate), nice(rate * 60),
                    nice(rate * 3600), nice(rate * 86400), nice(rate * 604800))
                if sample.rate == nil then
                    sample.label.Text = string.format("ATUAL %s  |  GANHO +%s\nMÉDIA: AGUARDANDO AMOSTRA DE TREINO", nice(sample.current), nice(sample.gain))
                end
            end
            info.Text = (not state.enabled and "PAUSADO" or (state.started and "MEDINDO" or "AGUARDANDO PRIMEIRO GANHO"))
                .. string.format(" // TEMPO %02dh %02dm %02ds // MÉDIA DA SESSÃO", math.floor(state.elapsed / 3600), math.floor(state.elapsed / 60) % 60, math.floor(state.elapsed) % 60)
        end
        local function reset()
            state.elapsed, state.started, state.last, state.nextAverage = 0, false, os.clock(), 10
            for _, sample in ipairs(samplers) do
                sample.current = sample.read()
                sample.previous, sample.gain, sample.rate = sample.current, 0, nil
            end
            render()
        end
        local function poll()
            local now = os.clock()
            local dt = math.max(0, now - state.last)
            state.last = now
            for _, sample in ipairs(samplers) do
                local current = sample.read()
                local delta = current - sample.previous
                sample.previous, sample.current = current, current
                if state.enabled and delta > 0 then
                    sample.gain += delta
                    state.started = true
                end
            end
            if state.enabled and state.started then
                -- Inclui o intervalo da primeira amostra para evitar divisão por zero.
                state.elapsed += dt
            end
            if state.enabled and state.elapsed >= state.nextAverage then
                for _, sample in ipairs(samplers) do
                    sample.rate = sample.gain / state.elapsed
                end
                state.nextAverage = state.elapsed + 10
            end
            if tab.Visible then render()end
        end
        reset()
        Core:TrackConnection("UI", pauseButton.Activated:Connect(function()
            poll()
            state.enabled = not state.enabled
            state.last = os.clock()
            pauseButton.Text = state.enabled and "PAUSAR MEDIÇÃO" or "CONTINUAR MEDIÇÃO"
            render()
        end))
        Core:TrackConnection("UI", resetButton.Activated:Connect(reset))
        Core:StartWorker("UI.Calculator", function(isAlive)
            while isAlive() and tab.Parent do
                local ok, err = pcall(poll)
                if not ok then info.Text = "DADOS INDISPONÍVEIS: " .. tostring(err) end
                task.wait(0.25)
            end
        end)
    end
    Core:RegisterModule("Calculator", Calculator)
    calcOk, calcErr = Core:StartModule("Calculator")
    if not calcOk then warn("[ARASAKA][MODULE:Calculator] Falha:", calcErr) end
    Chat.Initialized = false
    Chat.Loading = false

__ARASAKA_CHAIN("chat.lua")
