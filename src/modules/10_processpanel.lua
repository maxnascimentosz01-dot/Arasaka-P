    function ProcessPanelModule:Init()
        if self.Initialized then return end
        self.Initialized = true
        local title = Instance.new("TextLabel")
        title.Name = "ProcessManagerTitle"
        title.Parent = outrosScroll
        title.LayoutOrder = 410
        title.BackgroundTransparency = 1
        title.Size = UDim2.new(1, -12, 0, 24)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 14
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextColor3 = Color3.fromRGB(228, 234, 243)
        title.Text = "SISTEMA // GERENCIADOR DE PROCESSOS"
        local status = Instance.new("TextLabel")
        status.Name = "ProcessManagerStatus"
        status.Parent = outrosScroll
        status.LayoutOrder = 420
        status.BackgroundTransparency = 1
        status.Size = UDim2.new(1, -12, 0, 48)
        status.Font = Enum.Font.Code
        status.TextSize = 11
        status.TextWrapped = true
        status.TextTruncate = Enum.TextTruncate.AtEnd
        status.TextXAlignment = Enum.TextXAlignment.Left
        status.TextYAlignment = Enum.TextYAlignment.Top
        status.TextColor3 = Color3.fromRGB(182, 194, 209)
        status.Text = "PROCESSOS // NENHUM ATIVO"
        local stopButton = Instance.new("TextButton")
        stopButton.Name = "MasterStopButton"
        stopButton.Parent = outrosScroll
        stopButton.LayoutOrder = 430
        stopButton.Size = UDim2.new(1, -12, 0, 34)
        stopButton.BackgroundColor3 = Color3.fromRGB(45, 8, 8)
        stopButton.BorderSizePixel = 0
        stopButton.Font = Enum.Font.GothamBold
        stopButton.TextSize = 13
        stopButton.TextColor3 = Color3.fromRGB(255, 90, 90)
        stopButton.Text = "PARAR TODOS OS PROCESSOS"
        local stroke = Instance.new("UIStroke")
        stroke.Parent = stopButton
        stroke.Color = Color3.fromRGB(120, 25, 25)
        stroke.Thickness = 1
        local notifyButton = Instance.new("TextButton")
        notifyButton.Name = "NotificationToggle"
        notifyButton.Parent = outrosScroll
        notifyButton.LayoutOrder = 130
        notifyButton.Size = UDim2.new(1, -12, 0, 32)
        notifyButton.BackgroundColor3 = Color3.fromRGB(20, 27, 39)
        notifyButton.BorderSizePixel = 0
        notifyButton.Font = Enum.Font.GothamBold
        notifyButton.TextSize = 13
        notifyButton.TextColor3 = Color3.fromRGB(185, 185, 185)
        local function refreshNotifyButton()
            local enabled = Core and Core:GetConfig("notifications", true)
            notifyButton.Text = "NOTIFICAÇÕES ARASAKA // " .. (enabled and "ON" or "OFF")
        end
        local notifyConnection = notifyButton.Activated:Connect(function()
            if not Core then return end
            local nextValue = not Core:GetConfig("notifications", true)
            Core:SetConfig("notifications", nextValue)
            refreshNotifyButton()
        end)
        if Core then
            Core:TrackConnection("ProcessPanel", notifyConnection)
        end
        refreshNotifyButton()
        local compactButton = Instance.new("TextButton")
        compactButton.Name = "CompactStatusToggle"
        compactButton.Parent = outrosScroll
        compactButton.LayoutOrder = 140
        compactButton.Size = UDim2.new(1, -12, 0, 32)
        compactButton.BackgroundColor3 = Color3.fromRGB(20, 27, 39)
        compactButton.BorderSizePixel = 0
        compactButton.Font = Enum.Font.GothamBold
        compactButton.TextSize = 12
        compactButton.TextColor3 = Color3.fromRGB(185, 185, 185)
        local function atualizarBotaoCompacto()
            local ativo = Core and Core:GetConfig("compactStatus", false)
            compactButton.Text = "STATUS COMPACTO // " .. (ativo and "ON" or "OFF")
        end
        local compactConnection = compactButton.Activated:Connect(function()
            if not Core then return end
            local novoValor = not Core:GetConfig("compactStatus", false)
            Core:SetConfig("compactStatus", novoValor)
            atualizarBotaoCompacto()
        end)
        if Core then
            Core:TrackConnection("ProcessPanel", compactConnection)
        end
        atualizarBotaoCompacto()
        local function refresh()
            if Core:GetConfig("memPauseProcessPanel", false) then return end
            if not ProcessControlModule then
                status.Text = "PROCESSOS // CONTROLE OFFLINE"
                return
            end
            local running = {}
            for name, worker in pairs(Core.Workers) do
                if worker.running then
                    table.insert(running, name)
                end
            end
            table.sort(running)
            local connectionCount = 0
            if Core then
                for _, connections in pairs(Core.Connections) do
                    connectionCount += #connections
                end
            end
            local compacto = Core and Core:GetConfig("compactStatus", false)
            if compacto then
                status.Text = "PROCESSOS // " .. tostring(#running)
                    .. "   |   CONEXÕES // " .. tostring(connectionCount)
            elseif #running == 0 then
                status.Text = "PROCESSOS // 0   |   CONEXÕES // " .. tostring(connectionCount)
            else
                status.Text = "ATIVOS // " .. table.concat(running, " | ")
                    .. "   // CONEXÕES " .. tostring(connectionCount)
            end
        end
        local masterStopConnection = stopButton.Activated:Connect(function()
            if playClickSound then
                pcall(playClickSound)
            end
            if ProcessControlModule then
                ProcessControlModule:StopAllManagedWorkers()
            end
            refresh()
        end)
        if Core then
            Core:TrackConnection("ProcessPanel", masterStopConnection)
        else
            table.insert(self.Connections, masterStopConnection)
        end
        local elapsed = 0
        local refreshConnection = RunService.Heartbeat:Connect(function(dt)
            elapsed += dt
            if elapsed >= 0.5 then
                elapsed = 0
                refresh()
            end
        end)
        if Core then
            Core:TrackConnection("ProcessPanel", refreshConnection)
        else
            table.insert(self.Connections, refreshConnection)
        end
        refresh()
         
    end
    function ProcessPanelModule:Stop()
        if Core then
            Core:CleanupOwner("ProcessPanel")
        end
        for _, connection in ipairs(self.Connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        table.clear(self.Connections)
    end
    if Core then
        Core:RegisterModule("ProcessPanel", ProcessPanelModule)
        local okPanel, errPanel = Core:StartModule("ProcessPanel")
        if not okPanel then
            warn("[ARASAKA][MODULE:ProcessPanel] Falha:", errPanel)
        end
    else
        ProcessPanelModule:Init()
    end
    ;(function()
        local function section(text,order)
            local label=Instance.new("TextLabel",outrosScroll)
            label.Name="SettingsSection_"..order;label.LayoutOrder=order;label.Size=UDim2.new(1,-8,0,36)
            label.BackgroundTransparency=1;label.Font=Enum.Font.GothamBold;label.TextSize=15
            label.TextXAlignment=Enum.TextXAlignment.Left;label.TextColor3=Color3.fromRGB(236,64,88);label.Text=text
        end
        section("PAINEL E INTERFACE",100)
        section("BOOSTS E ITENS DO JOGO",200)
        section("SERVIDOR E CONFIGURAÇÃO SALVA",300)
        section("GERENCIADOR DE PROCESSOS",400)
        local button=CriarBotaoOutros("TAMANHO DAS OPÇÕES",120)
        button.Name="ArasakaOptionSizeButton";button.Size=UDim2.new(1,-6,0,48)
        local names={"NORMAL","GRANDE","EXTRA GRANDE"}
		local function paint()button.Text="TAMANHO DAS OPÇÕES: "..names[ArasakaOptionSizing.Mode]end
        Core:TrackConnection("UI",button.Activated:Connect(function()
            playClickSound();ArasakaOptionSizing:SetMode(ArasakaOptionSizing.Mode%3+1);paint()
        end))
        ArasakaOptionSizing.Mode=1;ArasakaOptionSizing:Start();paint()
    end)()

        Utils.PerfEnd("OUTROS_UI")
    end
    Core:RegisterModule("System", System)
    local systemOk, systemErr = Core:StartModule("System")
    if not systemOk then warn("[ARASAKA][MODULE:System] Falha:", systemErr) end
    local SystemUIModule = { Name = "SystemUI" }
