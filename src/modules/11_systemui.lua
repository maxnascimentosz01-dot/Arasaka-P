    function SystemUIModule:Init()
        local minimizado = false
        local TAMANHO_NORMAL = isMobileUI and UDim2.new(0, 720, 0, 520) or UDim2.new(0, 820, 0, 520)
        local miniLogo = Instance.new("ImageButton")
        miniLogo.Name = "ArasakaMinimizedLogo"
        miniLogo.Size = UDim2.fromOffset(52, 52)
        miniLogo.AnchorPoint = Vector2.new(0, 0)
        miniLogo.Position = UDim2.new(0, 22, 0.5, -26)
        miniLogo.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
        miniLogo.BorderSizePixel = 0
        miniLogo.Image = "rbxassetid://132397224962668"
        miniLogo.ScaleType = Enum.ScaleType.Fit
        miniLogo.AutoButtonColor = true
        miniLogo.Active = true
        miniLogo.Visible = false
        miniLogo.ZIndex = 100
        miniLogo.Parent = screenGui
        Instance.new("UICorner", miniLogo).CornerRadius = UDim.new(0, 12)
        local logoStroke = Instance.new("UIStroke", miniLogo)
        logoStroke.Color = Color3.fromRGB(220, 36, 60)
        logoStroke.Thickness = 1.5
        local function RestaurarPainel()
            minimizado = false
            miniLogo.Visible = false
            frame.Visible = true
            frame.Size = TAMANHO_NORMAL
            if Core.UpdatePanelSize then Core.UpdatePanelSize()end
            btnMinimizar.Text = "—"
            task.defer(clampMainWindow)
        end
        local function MinimizarPainel()
            minimizado = true
            frame.Visible = false
            miniLogo.Visible = true
        end
        btnMinimizar.Activated:Connect(function()
            playClickSound()
            if minimizado then RestaurarPainel() else MinimizarPainel() end
        end)
        local miniDragging = false
        local miniMoved = false
        local miniPressPosition = nil
        local miniStartPosition = nil
        local miniDragInput = nil
        local miniIgnoreClick = false
        miniLogo.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Touch then return end
            miniDragging = true
            miniMoved = false
            miniIgnoreClick = false
            miniPressPosition = input.Position
            miniStartPosition = miniLogo.AbsolutePosition
            miniDragInput = input
        end)
        Core:TrackConnection("UI",UserInputService.InputChanged:Connect(function(input)
            if not miniDragging or not miniPressPosition or not miniStartPosition then return end
            if miniDragInput and miniDragInput.UserInputType == Enum.UserInputType.Touch then
                if input ~= miniDragInput then return end
            elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
                return
            end
            local delta = input.Position - miniPressPosition
            if delta.Magnitude > 7 then miniMoved = true end
            if not miniMoved then return end
            local camera = workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
            local size = miniLogo.AbsoluteSize
            local x = math.clamp(miniStartPosition.X + delta.X, 0, math.max(0, viewport.X - size.X))
            local y = math.clamp(miniStartPosition.Y + delta.Y, 0, math.max(0, viewport.Y - size.Y))
            miniLogo.Position = UDim2.fromOffset(x, y)
        end))
        Core:TrackConnection("UI",UserInputService.InputEnded:Connect(function(input)
            if not miniDragging then return end
            if miniDragInput and miniDragInput.UserInputType == Enum.UserInputType.Touch then
                if input ~= miniDragInput then return end
            elseif input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                return
            end
            miniDragging = false
            if miniMoved then miniIgnoreClick = true end
            miniDragInput = nil
            miniPressPosition = nil
            miniStartPosition = nil
        end))
        miniLogo.Activated:Connect(function()
            if miniMoved or miniIgnoreClick then
                miniIgnoreClick = false
                return
            end
            playClickSound()
            screenGui.Enabled = true
            RestaurarPainel()
        end)
        local oldHud = targetGui:FindFirstChild("ArasakaPersistentHUD")
        if oldHud then oldHud:Destroy() end
        local licenseGui = Instance.new("ScreenGui")
        licenseGui.AutoLocalize = false
        licenseGui.Name = "ArasakaPersistentHUD"
        licenseGui.IgnoreGuiInset = true
        licenseGui.ResetOnSpawn = false
        licenseGui.DisplayOrder = 2147483000
        licenseGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        licenseGui.Parent = targetGui
        self.HudGui = licenseGui
        local damageBadge = Instance.new("Frame")
        damageBadge.Name = "BossDamageBadge"
        damageBadge.AnchorPoint = Vector2.new(0.5, 1)
        damageBadge.Position = UDim2.new(0.5, 0, 1, -82)
        damageBadge.Size = UDim2.new(0, 225, 0, 50)
        damageBadge.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
        damageBadge.BackgroundTransparency = 0.04
        damageBadge.BorderSizePixel = 0
        damageBadge.Parent = licenseGui
        damageBadge.Visible = false
        Instance.new("UICorner", damageBadge).CornerRadius = UDim.new(0, 7)
        local damageStroke = Instance.new("UIStroke")
        damageStroke.Color = Color3.fromRGB(125, 20, 25)
        damageStroke.Thickness = 1
        damageStroke.Parent = damageBadge
        local damageLogo = Instance.new("ImageLabel")
        damageLogo.BackgroundTransparency = 1
        damageLogo.Position = UDim2.new(0, 8, 0.5, -18)
        damageLogo.Size = UDim2.new(0, 36, 0, 36)
        damageLogo.Image = "rbxassetid://132397224962668"
        damageLogo.ScaleType = Enum.ScaleType.Fit
        damageLogo.Parent = damageBadge
        local damageTitle = Instance.new("TextLabel")
        damageTitle.BackgroundTransparency = 1
        damageTitle.Position = UDim2.new(0, 51, 0, 7)
        damageTitle.Size = UDim2.new(1, -58, 0, 15)
        damageTitle.Text = "ARASAKA // BOSS"
        damageTitle.TextColor3 = Color3.fromRGB(220, 220, 220)
        damageTitle.Font = Enum.Font.GothamBold
        damageTitle.TextSize = 10
        damageTitle.TextXAlignment = Enum.TextXAlignment.Left
        damageTitle.Parent = damageBadge
        local damageText = Instance.new("TextLabel")
        damageText.BackgroundTransparency = 1
        damageText.Position = UDim2.new(0, 51, 0, 24)
        damageText.Size = UDim2.new(1, -58, 0, 17)
        damageText.Text = "DANO BOSS: --"
        damageText.TextColor3 = Color3.fromRGB(236, 64, 88)
        damageText.Font = Enum.Font.Code
        damageText.TextSize = 10
        damageText.TextXAlignment = Enum.TextXAlignment.Left
        damageText.Parent = damageBadge
        local DAMAGE_BOSS_NAMES = {
            "Boss1", "Boss2", "Boss3", "Boss4",
            "Boss5", "Boss6", "BossAdmin", "BossRainbow"
        }
        local function formatBossDamage(value)
            local n = math.max(0, math.floor(tonumber(value) or 0))
            local s = tostring(n)
            local formatted = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
            if formatted:sub(1, 1) == "." then
                formatted = formatted:sub(2)
            end
            return formatted
        end
        local function getActiveBossDamageFolder()
            local events = workspace:FindFirstChild("Events")
            local arena = events and events:FindFirstChild("BossArena")
            if not arena then return nil, nil end
            for _, bossName in ipairs(DAMAGE_BOSS_NAMES) do
                local boss = arena:FindFirstChild(bossName)
                if boss then
                    local damageValues = boss:FindFirstChild("damageValues")
                    if damageValues then
                        return boss, damageValues
                    end
                end
            end
            return nil, nil
        end
        local function readBossDamage()
            local boss, damageValues = getActiveBossDamageFolder()
            if not boss then return nil end
            if not damageValues then return nil end
            for _, key in ipairs({
                player.Name,
                player.DisplayName,
                tostring(player.UserId)
            }) do
                local valueObj = damageValues:FindFirstChild(key)
                if valueObj and (valueObj:IsA("NumberValue") or valueObj:IsA("IntValue")) then
                    return tonumber(valueObj.Value) or 0
                end
            end
            local numericValues = {}
            for _, obj in ipairs(damageValues:GetChildren()) do
                if obj:IsA("NumberValue") or obj:IsA("IntValue") then
                    table.insert(numericValues, obj)
                end
            end
            if #numericValues == 1 then
                return tonumber(numericValues[1].Value) or 0
            end
            if #numericValues > 1 then
                local total = 0
                for _, obj in ipairs(numericValues) do
                    total += tonumber(obj.Value) or 0
                end
                return total
            end
            return 0
        end
        local function refreshBossDamageBadge()
            local bossAliveForAutoFarm =
                BossDamageHudState.AutoBossEnabled == true
                and BossDamageHudState.BossAlive == true
            damageBadge.Visible = bossAliveForAutoFarm
            if not bossAliveForAutoFarm then
                return
            end
            local damage, label = readBossDamage()
            label = label or "DANO BOSS"
            if damage == nil then
                damageText.Text = label .. ": --"
            else
                damageText.Text = label .. ": " .. formatBossDamage(damage)
            end
        end
        Core:StartWorker("UI.BossDamageHud", function(isAlive)
            while isAlive() and licenseGui.Parent do
                if not Core:GetConfig("memPauseHud", false) then
                    pcall(refreshBossDamageBadge)
                end
                task.wait(0.10)
            end
        end)
        refreshBossDamageBadge()
        task.defer(clampMainWindow)
    end
    function SystemUIModule:Stop()
        Core:StopWorker("UI.BossDamageHud")
        if self.HudGui then
            pcall(function() self.HudGui:Destroy() end)
            self.HudGui = nil
        end
        Core:CleanupOwner("SystemUI")
    end
    if Core then
        Core:RegisterModule("SystemUI", SystemUIModule)
        local okSystem, errSystem = Core:StartModule("SystemUI")
        if not okSystem then
            warn("[ARASAKA][MODULE:SystemUI] Falha:", errSystem)
        end
    else
        SystemUIModule:Init()
    end
end
function UI:Stop()
    for _, workerName in ipairs({
        "UI.DashboardStats", "UI.Calculator",
        "UI.FortuneWheel", "UI.Consumables", "UI.BossDamageHud",
        "UI.Donations.Refresh", "UI.Donations.Send", "Enchantments.PetAutoSpin",
    }) do
        Core:StopWorker(workerName)
    end
    for _, moduleName in ipairs({"ProcessPanel", "Dashboard", "SystemUI"}) do
        if Core:IsRunning(moduleName) then
            Core:StopModule(moduleName)
        end
    end
    for _, owner in ipairs({"ChatLoader", "NotificacoesUniversais", "Farms.ContextCapture", "Donations", "PetAutoSpin", "UI"}) do
        Core:CleanupOwner(owner)
    end
    if self.ScreenGui then
        pcall(function() self.ScreenGui:Destroy() end)
        self.ScreenGui = nil
    end
    for _, guiName in ipairs({"ArasakaNotificationGui", "ArasakaPersistentHUD"}) do
        local gui = targetGui:FindFirstChild(guiName)
        if gui then pcall(function() gui:Destroy() end) end
    end
end
ProcessControlModule = {
    Name = "ProcessControl"
}
function ProcessControlModule:StopAllManagedWorkers()
    Core:StopAllWorkers()
     
end
function ProcessControlModule:GetSnapshot()
    return Core:GetWorkerSnapshot()
end
