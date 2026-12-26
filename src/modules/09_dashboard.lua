    iniciarNotificacoesUniversais()
    local DashboardModule = {
        Name = "Dashboard",
        Connections = {},
        Initialized = false
    }
    function DashboardModule:Init()
        if self.Initialized then return end
        self.Initialized = true
        local card = Instance.new("Frame")
        card.Name = "ArasakaDashboard"
        card.Parent = tabInicio
        card.BackgroundColor3 = Color3.fromRGB(7, 7, 7)
        card.BorderSizePixel = 0
        card.Position = UDim2.new(0, 14, 0, 310)
        card.Size = UDim2.new(1, -28, 0, 145)
        local stroke = Instance.new("UIStroke")
        stroke.Parent = card
        stroke.Color = Color3.fromRGB(70, 18, 18)
        stroke.Thickness = 1
        local title = Instance.new("TextLabel")
        title.Parent = card
        title.BackgroundTransparency = 1
        title.Position = UDim2.new(0, 14, 0, 5)
        title.Size = UDim2.new(1, -28, 0, 20)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 13
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextColor3 = Color3.fromRGB(244, 247, 252)
        title.Text = "ARASAKA // PAINEL DO SISTEMA"
        local info = Instance.new("TextLabel")
        info.Parent = card
        info.BackgroundTransparency = 1
        info.Position = UDim2.new(0, 16, 0, 34)
        info.Size = UDim2.new(1, -32, 0, 105)
        info.Font = Enum.Font.GothamMedium
        info.TextSize = 13
        info.TextXAlignment = Enum.TextXAlignment.Left
        info.TextYAlignment = Enum.TextYAlignment.Top
        info.TextColor3 = Color3.fromRGB(222, 222, 222)
        info.TextWrapped = true
        local fpsFrames, fpsElapsed, fpsValue = 0, 0, 0
        local function formatUptime(seconds)
            seconds = math.max(0, math.floor(seconds))
            local h = math.floor(seconds / 3600)
            local m = math.floor((seconds % 3600) / 60)
            local s = seconds % 60
            return string.format("%02d:%02d:%02d", h, m, s)
        end
        local function refresh()
            if not Core or Core:GetConfig("memPauseDashboard", false) then return end
            local workerCount = 0
            for _, worker in pairs(Core.Workers) do
                if worker.running then workerCount += 1 end
            end
            local playersNow = #Players:GetPlayers()
            local maxPlayers = Players.MaxPlayers
            info.Text = string.format(
                "VERSAO  // %s\nTEMPO ATIVO  // %s\nFPS  // %d    JOGADORES  // %d/%d\nPROCESSOS  // %d em execucao\nCONEXOES  // %d\nCHAT  // %s",
                tostring(Core.Version),
                formatUptime(os.clock() - Core.StartedAt),
                fpsValue,
                playersNow,
                maxPlayers,
                workerCount,
                Core:GetConnectionCount(),
                (Core.Modules.Chat and Core.States.Chat) and "CARREGADO" or "EM ESPERA"
            )
        end
        local conn = RunService.RenderStepped:Connect(function(dt)
            fpsFrames += 1
            fpsElapsed += dt
            if fpsElapsed >= 0.5 then
                fpsValue = math.floor((fpsFrames / fpsElapsed) + 0.5)
                fpsFrames = 0
                fpsElapsed = 0
                refresh()
            end
        end)
        if Core then
            Core:TrackConnection("Dashboard", conn)
        else
            table.insert(self.Connections, conn)
        end
        refresh()
         
    end
    function DashboardModule:Stop()
        if Core then
            Core:CleanupOwner("Dashboard")
        end
        for _, connection in ipairs(self.Connections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(self.Connections)
    end
    if Core then
        Core:RegisterModule("Dashboard", DashboardModule)
        local okDash, errDash = Core:StartModule("Dashboard")
        if not okDash then
            warn("[ARASAKA][MODULE:Dashboard] Falha:", errDash)
        end
    else
