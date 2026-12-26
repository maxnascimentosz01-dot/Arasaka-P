        if not sellActive then
            Core:StopWorker("UI.AutoSellPets")
            setSellStatus("parado. Pedidos enviados nesta sessão: " .. sentPetsTotal .. " pets e " .. sentAurasTotal .. " auras.")
            return
        end
        local started, workerErr = Core:StartWorker("UI.AutoSellPets", function(isAlive)
            while isAlive() and sellActive do
                if selectedCount(sellPetNames) + selectedCount(sellAuraNames) == 0 then
                    setSellStatus("selecione pets e/ou auras para vender.")
                else
                    local sentPets, sentAuras, petsTotal, aurasTotal, ready, message = sellBatch()
                    if not ready then
                        setSellStatus(message)
                    elseif petsTotal + aurasTotal == 0 then
                        setSellStatus(string.format(
                            "aguardando pets/auras selecionados reaparecerem. Pedidos enviados: %d pets e %d auras.",
                            sentPetsTotal, sentAurasTotal
                        ))
                    else
                        setSellStatus(string.format(
                            "vendendo // pets: %d pedidos, %d restantes // auras: %d pedidos, %d restantes // enviados: %d pets, %d auras.",
                            sentPets, petsTotal - sentPets, sentAuras, aurasTotal - sentAuras, sentPetsTotal, sentAurasTotal
                        ))
                    end
                end
                task.wait(1)
            end
        end)
        if not started then
            sellActive = false
            paintAutoSell()
            setSellStatus("falha ao iniciar auto-venda: " .. tostring(workerErr))
            warn("[ARASAKA][PETS][AUTOSELL] Falha ao iniciar:", workerErr)
        end
    end)
    paintAutoSell()

        Utils.PerfEnd("PETS_UI")
    end
    Core:RegisterModule("Pets", Pets)
    local petsOk, petsErr = Core:StartModule("Pets")
    if not petsOk then warn("[ARASAKA][MODULE:Pets] Falha:", petsErr) end
    function Visual:Init()
        Utils.PerfBegin("VISUAL_UI")
    local rtxActive, vibeActive, antiLagActive, terrorActive, fotorealistaActive, blackScreenActive = false, false, false, false, false, false
    local defaultLighting = {
        Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness,
        FogEnd = Lighting.FogEnd, FogColor = Lighting.FogColor, ClockTime = Lighting.ClockTime, GlobalShadows = Lighting.GlobalShadows,
        GeographicLatitude = Lighting.GeographicLatitude, ShadowSoftness = Lighting.ShadowSoftness
    }
    local function CriarBotaoVisual(parent, texto, posY)
        local index=math.floor((posY-10)/35)+1
        local descriptions={
            {"Modo RTX", "Realca a iluminacao com brilho, raios de sol e desfoque.", Color3.fromRGB(243,211,132)},
            {"Vibe ambiente + meteoros", "Noite em tons roxos com meteoros animados no cenario.", Color3.fromRGB(191,159,255)},
            {"Modo anti-lag", "Remove texturas e sombras. Reentre no jogo para recuperar as texturas.", Color3.fromRGB(127,219,187)},
            {"Modo terror", "Atmosfera escura, tons vermelhos e audio de terror.", Color3.fromRGB(244,117,133)},
            {"Fotorrealista ultra", "Ajusta luz, sombras e efeitos para uma cena mais detalhada.", Color3.fromRGB(155,199,244)},
            {"Modo tela preta", "Cobre o jogo com fundo preto e mantem o painel acessivel.", Color3.fromRGB(187,197,215)},
        }
        local info=descriptions[index]
        local btn=Instance.new("TextButton",parent)
        btn.Size=UDim2.new(1,0,0,74)
        btn.Position=UDim2.fromOffset(0,54+(index-1)*78)
        btn.BackgroundTransparency=1
        btn.BorderSizePixel=0
        btn.AutoButtonColor=false
        btn.Text=texto..": OFF 🔴"
        btn.TextTransparency=1
        local surface=Instance.new("Frame",btn)
        surface.Name="VisualCardSurface"
        surface.Size=UDim2.fromScale(1,1)
        surface.BorderSizePixel=0
        surface.BackgroundColor3=Color3.fromRGB(16,16,16)
        Instance.new("UICorner",surface).CornerRadius=UDim.new(0,8)
        local stroke=Instance.new("UIStroke",surface)
        stroke.Color=Color3.fromRGB(55,45,46)
        local accent=Instance.new("Frame",surface)
        accent.Size=UDim2.new(0,3,1,-20);accent.Position=UDim2.fromOffset(0,10)
        accent.BorderSizePixel=0;accent.BackgroundColor3=info[3]
        local name=Instance.new("TextLabel",surface)
        name.BackgroundTransparency=1;name.Position=UDim2.fromOffset(14,9);name.Size=UDim2.new(1,-125,0,24)
        name.Text=info[1];name.TextColor3=info[3];name.Font=Enum.Font.GothamBold;name.TextSize=15;name.TextXAlignment=Enum.TextXAlignment.Left
        local description=Instance.new("TextLabel",surface)
        description.BackgroundTransparency=1;description.Position=UDim2.fromOffset(14,31);description.Size=UDim2.new(1,-125,0,38)
        description.Text=info[2];description.TextColor3=Color3.fromRGB(220,220,220);description.Font=Enum.Font.GothamMedium;description.TextSize=13
        description.TextXAlignment=Enum.TextXAlignment.Left;description.TextWrapped=true
        local state=Instance.new("TextLabel",surface)
        state.Name="VisualCardState"
        state.BackgroundTransparency=1;state.Size=UDim2.fromOffset(86,24);state.Position=UDim2.new(1,-100,.5,-12)
        state.Font=Enum.Font.GothamBold;state.TextSize=13;state.TextXAlignment=Enum.TextXAlignment.Right
        local function updateCard()
            local enabled=btn.Text:find("%f[%a]ON%f[%A]")~=nil
            surface.BackgroundColor3=enabled and Color3.fromRGB(39,21,24) or Color3.fromRGB(16,16,16)
            stroke.Color=enabled and info[3] or Color3.fromRGB(55,45,46)
            state.Text=enabled and "LIGADO" or "DESLIGADO"
            state.TextColor3=enabled and Color3.fromRGB(99,216,178) or Color3.fromRGB(230,230,230)
        end
        Core:TrackConnection("UI",btn:GetPropertyChangedSignal("Text"):Connect(updateCard))
        updateCard()
        return btn
    end
    local btnRTX = CriarBotaoVisual(UI.VisualControlsContainer or tabVisual, "MODO RTX 🌟", 10)
    local btnVibe = CriarBotaoVisual(UI.VisualControlsContainer or tabVisual, "VIBE AMBIENTE + METEORES 🌌", 45)
    local btnAntiLag = CriarBotaoVisual(UI.VisualControlsContainer or tabVisual, "MODO ANTI-LAG ⚡", 80)
    local btnTerror = CriarBotaoVisual(UI.VisualControlsContainer or tabVisual, "MODO TERROR 🩸", 115)
    local btnFotorealista = CriarBotaoVisual(UI.VisualControlsContainer or tabVisual, "MODO FOTORREALISTA ULTRA 📸", 150)
    local btnBlackScreen = CriarBotaoVisual(UI.VisualControlsContainer or tabVisual, "MODO TELA PRETA 🖤", 185)
    btnRTX.Activated:Connect(function()
        playClickSound()
        rtxActive = not rtxActive
        btnRTX.Text = "MODO RTX: " .. (rtxActive and "ON 🟢" or "OFF 🔴")
        btnRTX.BackgroundColor3 = rtxActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if rtxActive then
            Lighting.GlobalShadows = true; Lighting.ShadowSoftness = 0.2
            Lighting.Brightness = 3; Lighting.ClockTime = 14; Lighting.GeographicLatitude = 41.5
            Lighting.Ambient = Color3.fromRGB(150, 150, 150); Lighting.OutdoorAmbient = Color3.fromRGB(120, 120, 120)
            local sunRays = Lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect", Lighting)
            sunRays.Intensity = 0.25; sunRays.Spread = 1
            local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect", Lighting)
            bloom.Intensity = 1.2; bloom.Size = 24; bloom.Threshold = 0.8
            local blur = Lighting:FindFirstChildOfClass("BlurEffect") or Instance.new("BlurEffect", Lighting)
            blur.Size = 4
        else
            Lighting.GlobalShadows = defaultLighting.GlobalShadows; Lighting.ShadowSoftness = defaultLighting.ShadowSoftness
            Lighting.Brightness = defaultLighting.Brightness; Lighting.ClockTime = defaultLighting.ClockTime
            Lighting.GeographicLatitude = defaultLighting.GeographicLatitude; Lighting.Ambient = defaultLighting.Ambient; Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("SunRaysEffect") or v:IsA("BloomEffect") or v:IsA("BlurEffect") then v:Destroy() end
            end
        end
    end)
    local vibeLoopGeneration = 0
    btnVibe.Activated:Connect(function()
        playClickSound()
        vibeActive = not vibeActive
        vibeLoopGeneration += 1
        local ownVibeGeneration = vibeLoopGeneration
        btnVibe.Text = "VIBE AMBIENTE: " .. (vibeActive and "ON 🟢" or "OFF 🔴")
        btnVibe.BackgroundColor3 = vibeActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if vibeActive then
            Lighting.Ambient = Color3.fromRGB(80, 0, 120); Lighting.OutdoorAmbient = Color3.fromRGB(40, 0, 80); Lighting.ClockTime = 0
            task.spawn(function()
                while vibeActive and Core:IsAlive() and ownVibeGeneration == vibeLoopGeneration do
                    local m = Instance.new("Part", workspace)
                    m.Size = Vector3.new(2, 2, 2); m.Position = player.Character and player.Character.HumanoidRootPart.Position + Vector3.new(math.random(-100, 100), 100, math.random(-100, 100)) or Vector3.new(0, 100, 0)
                    m.Color = Color3.fromRGB(255, 0, 150); m.Material = Enum.Material.Neon; m.Velocity = Vector3.new(math.random(-20, 20), -50, math.random(-20, 20))
                    Debris:AddItem(m, 3)
                    task.wait(1)
                end
            end)
        else
            Lighting.Ambient = defaultLighting.Ambient; Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient; Lighting.ClockTime = defaultLighting.ClockTime
        end
    end)
    btnAntiLag.Activated:Connect(function()
        playClickSound()
        antiLagActive = not antiLagActive
        btnAntiLag.Text = "MODO ANTI-LAG: " .. (antiLagActive and "ON 🟢" or "OFF 🔴")
        btnAntiLag.BackgroundColor3 = antiLagActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if antiLagActive then
            for _, v in pairs(workspace:GetDescendants()) do
                if v:IsA("BasePart") then v.Material = Enum.Material.SmoothPlastic
                elseif v:IsA("Decal") or v:IsA("Texture") then v:Destroy() end
            end
            Lighting.GlobalShadows = false
        else
            Lighting.GlobalShadows = defaultLighting.GlobalShadows
        end
    end)
    local terrorConn = nil
    local terrorChildConn = nil
    local originalGuiStates = setmetatable({}, {__mode = "k"})
    local originalBillboardStates = setmetatable({}, {__mode = "k"})
    local originalSoundVolumes = setmetatable({}, {__mode = "k"})
    local terrorAudio = nil
    local terrorAudioList = {"rbxassetid://130233633203928", "rbxassetid://134959834418523"}
    local function EsconderBillboardObjeto(obj)
        if obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
            local isNextBoss = obj.Name:lower():find("boss") or (obj:FindFirstChildOfClass("TextLabel") and obj:FindFirstChildOfClass("TextLabel").Text:lower():find("boss"))
            if not isNextBoss then
                if originalBillboardStates[obj] == nil then
                    originalBillboardStates[obj] = obj.Enabled
                end
                obj.Enabled = false
            end
        end
    end
    local function OcultarGuisTerror()
        originalGuiStates = setmetatable({}, {__mode = "k"})
        originalBillboardStates = setmetatable({}, {__mode = "k"})
        originalSoundVolumes = setmetatable({}, {__mode = "k"})
        for _, gui in ipairs(player.PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Name ~= uiName and gui.Name ~= "ArasakaDropdown_Gui" and gui.Name ~= "ArasakaConfigRebirth_Gui" and gui.Name ~= "ArasakaBlackScreen_Gui" and gui.Name ~= "ArasakaKeyTimer_Gui" then
                originalGuiStates[gui] = gui.Enabled
                gui.Enabled = false
            end
        end
        for _, obj in ipairs(workspace:GetDescendants()) do
            EsconderBillboardObjeto(obj)
        end
        for _, snd in ipairs(game:GetDescendants()) do
            if snd:IsA("Sound") and snd ~= terrorAudio and snd ~= clickSound then
                originalSoundVolumes[snd] = snd.Volume
                snd.Volume = 0
            end
        end
    end
    local function RestaurarGuisTerror()
        for gui, wasEnabled in pairs(originalGuiStates) do
            if gui and gui.Parent then
                gui.Enabled = wasEnabled
            end
        end
        originalGuiStates = setmetatable({}, {__mode = "k"})
        for obj, wasEnabled in pairs(originalBillboardStates) do
            if obj and obj.Parent then
                obj.Enabled = wasEnabled
            end
        end
        originalBillboardStates = setmetatable({}, {__mode = "k"})
        for snd, vol in pairs(originalSoundVolumes) do
            if snd and snd.Parent then
                snd.Volume = vol
            end
        end
        originalSoundVolumes = setmetatable({}, {__mode = "k"})
    end
    btnTerror.Activated:Connect(function()
        playClickSound()
        terrorActive = not terrorActive
        btnTerror.Text = "MODO TERROR: " .. (terrorActive and "ON 🟢" or "OFF 🔴")
        btnTerror.BackgroundColor3 = terrorActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if terrorActive then
            OcultarGuisTerror()
            if terrorConn then terrorConn:Disconnect() end
            if terrorChildConn then terrorChildConn:Disconnect() end
            terrorConn = RunService.RenderStepped:Connect(function()
                if not terrorActive then return end
                Lighting.Ambient = Color3.fromRGB(100, 0, 0)
                Lighting.OutdoorAmbient = Color3.fromRGB(80, 0, 0)
                Lighting.FogColor = Color3.fromRGB(15, 0, 0)
                Lighting.FogEnd = 120
                Lighting.ClockTime = 0
            end)
            terrorChildConn = workspace.DescendantAdded:Connect(function(descendant)
                if terrorActive then
                    EsconderBillboardObjeto(descendant)
                end
            end)
            task.spawn(function()
                task.wait(5)
                if terrorActive and Core:IsAlive() then
                    if terrorAudio then terrorAudio:Destroy() end
                    terrorAudio = Instance.new("Sound", SoundService)
                    terrorAudio.SoundId = terrorAudioList[math.random(1, #terrorAudioList)]
                    terrorAudio.Volume = 1
                    terrorAudio.Looped = true
                    terrorAudio:Play()
                end
            end)
        else
            RestaurarGuisTerror()
            if terrorConn then terrorConn:Disconnect(); terrorConn = nil end
            if terrorChildConn then terrorChildConn:Disconnect(); terrorChildConn = nil end
            if terrorAudio then
                terrorAudio:Stop()
                terrorAudio:Destroy()
                terrorAudio = nil
            end
            Lighting.Ambient = defaultLighting.Ambient
            Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient
            Lighting.FogColor = defaultLighting.FogColor
            Lighting.FogEnd = defaultLighting.FogEnd
            Lighting.ClockTime = defaultLighting.ClockTime
        end
    end)
    local fotoEffects = {}
    local blurConn = nil
    local originalMaterials = setmetatable({}, {__mode = "k"})
    local fotoLoopGeneration = 0
    local function VarreduraLeveMateriais(ownFotoGeneration)
        local allDescendants = workspace:GetDescendants()
        local batchSize = 100
        local count = 0
        for i = 1, #allDescendants do
            if not fotorealistaActive or not Core:IsAlive() or ownFotoGeneration ~= fotoLoopGeneration then break end
            local part = allDescendants[i]
            if part:IsA("BasePart") and part.Size.Magnitude > 4 then
                if not part:IsDescendantOf(player.Character) and not part.Parent:FindFirstChildOfClass("Humanoid") then
                    if not originalMaterials[part] then
                        originalMaterials[part] = {Mat = part.Material, Ref = part.Reflectance}
                        if part.Material == Enum.Material.Concrete or part.Material == Enum.Material.Pavement then
                            part.Material = Enum.Material.Slate
                        elseif part.Material == Enum.Material.Grass then
                            part.Material = Enum.Material.Grass
                        elseif part.Material == Enum.Material.SmoothPlastic or part.Material == Enum.Material.Plastic then
                            part.Material = Enum.Material.SmoothPlastic
                        end
                        part.Reflectance = math.clamp(part.Reflectance + 0.05, 0, 0.3)
                    end
                end
            end
            count += 1
            if count >= batchSize then
                count = 0
                task.wait(0.01)
            end
        end
    end
    btnFotorealista.Activated:Connect(function()
        playClickSound()
        fotorealistaActive = not fotorealistaActive
        fotoLoopGeneration += 1
        local ownFotoGeneration = fotoLoopGeneration
        btnFotorealista.Text = "MODO FOTORREALISTA ULTRA: " .. (fotorealistaActive and "ON 🟢" or "OFF 🔴")
        btnFotorealista.BackgroundColor3 = fotorealistaActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if fotorealistaActive then
            Lighting.Technology = Enum.Technology.Future
            Lighting.GlobalShadows = true
            Lighting.ShadowSoftness = 0.1
            Lighting.Brightness = 2.2
            Lighting.ColorShift_Top = Color3.fromRGB(255, 245, 225)
            Lighting.ColorShift_Bottom = Color3.fromRGB(180, 200, 220)
            Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 130)
            Lighting.Ambient = Color3.fromRGB(90, 95, 100)
            Lighting.ClockTime = 14.5
            Lighting.GeographicLatitude = 35
            local cc = Instance.new("ColorCorrectionEffect", Lighting)
            cc.Name = "Arasaka_CC"
            cc.Brightness = 0.03
            cc.Contrast = 0.18
            cc.Saturation = 0.15
            cc.TintColor = Color3.fromRGB(255, 252, 245)
            table.insert(fotoEffects, cc)
            local bloom = Instance.new("BloomEffect", Lighting)
            bloom.Name = "Arasaka_Bloom"
            bloom.Intensity = 0.35
            bloom.Size = 18
            bloom.Threshold = 0.85
            table.insert(fotoEffects, bloom)
            local sunRays = Instance.new("SunRaysEffect", Lighting)
            sunRays.Name = "Arasaka_SunRays"
            sunRays.Intensity = 0.12
            sunRays.Spread = 0.8
            table.insert(fotoEffects, sunRays)
            local dof = Instance.new("DepthOfFieldEffect", Lighting)
            dof.Name = "Arasaka_DoF"
            dof.FarIntensity = 0.15
            dof.FocusDistance = 25
            dof.InFocusRadius = 30
            dof.NearIntensity = 0
            table.insert(fotoEffects, dof)
            local blur = Instance.new("BlurEffect", Lighting)
            blur.Name = "Arasaka_MotionBlur"
            blur.Size = 0
            table.insert(fotoEffects, blur)
            blurConn = RunService.RenderStepped:Connect(function()
                if not fotorealistaActive then return end
                local char = player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local speed = hrp.AssemblyLinearVelocity.Magnitude
                    blur.Size = math.clamp((speed - 15) * 0.15, 0, 6)
                end
            end)
            task.spawn(function()
                while fotorealistaActive and Core:IsAlive() and ownFotoGeneration == fotoLoopGeneration do
                    VarreduraLeveMateriais(ownFotoGeneration)
                    if ownFotoGeneration ~= fotoLoopGeneration then break end
                    task.wait(60)
                end
            end)
        else
            if blurConn then blurConn:Disconnect(); blurConn = nil end
            for _, eff in ipairs(fotoEffects) do
                if eff and eff.Parent then eff:Destroy() end
            end
            fotoEffects = {}
            for part, original in pairs(originalMaterials) do
                if part and part.Parent then
                    part.Material = original.Mat
                    part.Reflectance = original.Ref
                end
            end
            originalMaterials = setmetatable({}, {__mode = "k"})
            Lighting.GlobalShadows = defaultLighting.GlobalShadows
            Lighting.ShadowSoftness = defaultLighting.ShadowSoftness
            Lighting.Brightness = defaultLighting.Brightness
            Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient
            Lighting.Ambient = defaultLighting.Ambient
            Lighting.ClockTime = defaultLighting.ClockTime
            Lighting.GeographicLatitude = defaultLighting.GeographicLatitude
        end
    end)
    local blackScreenGui = nil
    local blackScreenConns = {}
    local blackScreenStates = {
        Gui = setmetatable({}, {__mode = "k"}),
        Billboard = setmetatable({}, {__mode = "k"}),
        Effects = setmetatable({}, {__mode = "k"}),
        Lights = setmetatable({}, {__mode = "k"}),
        Sounds = setmetatable({}, {__mode = "k"}),
        Render3DDisabled = false
    }
    local function disconnectBlackScreenConns()
        for _, c in ipairs(blackScreenConns) do
            pcall(function() c:Disconnect() end)
        end
        table.clear(blackScreenConns)
    end
    local function rememberEnabled(bucket, obj)
        if bucket[obj] == nil then
            local ok, value = pcall(function() return obj.Enabled end)
            if ok then bucket[obj] = value end
        end
    end
    local function disableForBlackScreen(obj)
        if not blackScreenActive or not obj then return end
        if obj:IsA("ScreenGui") then
            if obj.Name ~= "ArasakaBlackScreen_Gui"
                and obj.Name ~= "ArasakaPersistentHUD" then
                rememberEnabled(blackScreenStates.Gui, obj)
                pcall(function() obj.Enabled = false end)
            end
            return
        end
        if obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
            rememberEnabled(blackScreenStates.Billboard, obj)
            pcall(function() obj.Enabled = false end)
            return
        end
        if obj:IsA("ParticleEmitter")
            or obj:IsA("Trail")
            or obj:IsA("Beam")
            or obj:IsA("Smoke")
            or obj:IsA("Fire")
            or obj:IsA("Sparkles") then
            rememberEnabled(blackScreenStates.Effects, obj)
            pcall(function() obj.Enabled = false end)
            return
        end
        if obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
            rememberEnabled(blackScreenStates.Lights, obj)
            pcall(function() obj.Enabled = false end)
            return
        end
        if obj:IsA("BloomEffect")
            or obj:IsA("BlurEffect")
            or obj:IsA("ColorCorrectionEffect")
            or obj:IsA("DepthOfFieldEffect")
            or obj:IsA("SunRaysEffect") then
            rememberEnabled(blackScreenStates.Effects, obj)
            pcall(function() obj.Enabled = false end)
            return
        end
        if obj:IsA("Sound") then
            if blackScreenStates.Sounds[obj] == nil then
                blackScreenStates.Sounds[obj] = obj.Volume
            end
            pcall(function() obj.Volume = 0 end)
        end
    end
    local function restoreBucket(bucket)
        for obj, oldValue in pairs(bucket) do
            if obj and obj.Parent then
                pcall(function() obj.Enabled = oldValue end)
            end
        end
        table.clear(bucket)
    end
    local function enableBlackScreenPerformance()
        disconnectBlackScreenConns()
        for _, gui in ipairs(player.PlayerGui:GetDescendants()) do
            disableForBlackScreen(gui)
        end
        for _, obj in ipairs(workspace:GetDescendants()) do
            disableForBlackScreen(obj)
        end
        for _, obj in ipairs(Lighting:GetDescendants()) do
            disableForBlackScreen(obj)
        end
        table.insert(blackScreenConns, player.PlayerGui.DescendantAdded:Connect(function(obj)
            task.defer(disableForBlackScreen, obj)
        end))
        table.insert(blackScreenConns, workspace.DescendantAdded:Connect(function(obj)
            task.defer(disableForBlackScreen, obj)
        end))
        table.insert(blackScreenConns, Lighting.DescendantAdded:Connect(function(obj)
            task.defer(disableForBlackScreen, obj)
        end))
        pcall(function() Lighting.GlobalShadows = false end)
        pcall(function() Lighting.EnvironmentDiffuseScale = 0 end)
        pcall(function() Lighting.EnvironmentSpecularScale = 0 end)
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
        pcall(function()
            RunService:Set3dRenderingEnabled(false)
            blackScreenStates.Render3DDisabled = true
        end)
    end
    local function disableBlackScreenPerformance()
        disconnectBlackScreenConns()
        if blackScreenStates.Render3DDisabled then
            pcall(function() RunService:Set3dRenderingEnabled(true) end)
            blackScreenStates.Render3DDisabled = false
        end
        restoreBucket(blackScreenStates.Gui)
        restoreBucket(blackScreenStates.Billboard)
        restoreBucket(blackScreenStates.Effects)
        restoreBucket(blackScreenStates.Lights)
        for obj, oldVolume in pairs(blackScreenStates.Sounds) do
            if obj and obj.Parent then
                pcall(function() obj.Volume = oldVolume end)
            end
        end
        table.clear(blackScreenStates.Sounds)
        pcall(function() Lighting.GlobalShadows = defaultLighting.GlobalShadows end)
    end
    local function setBlackScreenState(enabled)
        blackScreenActive = enabled == true
        btnBlackScreen.Text = "MODO TELA PRETA: " .. (blackScreenActive and "ON 🟢" or "OFF 🔴")
        btnBlackScreen.BackgroundColor3 = blackScreenActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if blackScreenActive then
            if not blackScreenGui then
                blackScreenGui = Instance.new("ScreenGui")
                blackScreenGui.AutoLocalize = false
                blackScreenGui.Name = "ArasakaBlackScreen_Gui"
                blackScreenGui.IgnoreGuiInset = true
                blackScreenGui.ResetOnSpawn = false
                blackScreenGui.DisplayOrder = 2147483647
                blackScreenGui.Parent = targetGui
                local bg = Instance.new("Frame")
                bg.Size = UDim2.new(1, 0, 1, 0)
                bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                bg.BorderSizePixel = 0
                bg.Parent = blackScreenGui
                local label = Instance.new("TextLabel")
                label.Size = UDim2.new(1, 0, 0, 44)
                label.Position = UDim2.new(0, 0, 0.02, 0)
                label.BackgroundTransparency = 1
                label.Text = "ARASAKA // PERFORMANCE MODE"
                label.TextColor3 = Color3.fromRGB(236, 64, 88)
                label.Font = Enum.Font.GothamBold
                label.TextSize = 14
                label.Parent = bg
                local sub = Instance.new("TextLabel")
                sub.Size = UDim2.new(1, 0, 0, 34)
                sub.Position = UDim2.new(0, 0, 0.02, 42)
                sub.BackgroundTransparency = 1
                sub.Text = "3D / partículas / GUIs / efeitos reduzidos ao máximo"
                sub.TextColor3 = Color3.fromRGB(130, 130, 130)
                sub.Font = Enum.Font.Code
                sub.TextSize = 10
                sub.Parent = bg
                local exit = Instance.new("TextButton")
                exit.Size = UDim2.new(0, 180, 0, 34)
                exit.Position = UDim2.new(0.5, -90, 1, -60)
                exit.BackgroundColor3 = Color3.fromRGB(48, 40, 40)
                exit.BorderSizePixel = 0
                exit.Text = "DESATIVAR TELA PRETA"
                exit.TextColor3 = Color3.fromRGB(230, 230, 230)
                exit.Font = Enum.Font.GothamBold
                exit.TextSize = 11
                exit.Parent = bg
                Instance.new("UICorner", exit).CornerRadius = UDim.new(0, 5)
                exit.Activated:Connect(function()
                    setBlackScreenState(false)
                end)
            end
            blackScreenGui.Enabled = true
            enableBlackScreenPerformance()
        else
            disableBlackScreenPerformance()
            if blackScreenGui then
                blackScreenGui.Enabled = false
            end
        end
    end
    btnBlackScreen.Activated:Connect(function()
        playClickSound()
        setBlackScreenState(not blackScreenActive)
    end)
    Core:AddCleanup("UI", function()
        if terrorConn then terrorConn:Disconnect(); terrorConn = nil end
        if terrorChildConn then terrorChildConn:Disconnect(); terrorChildConn = nil end
        if terrorAudio then
            terrorAudio:Stop()
            terrorAudio:Destroy()
            terrorAudio = nil
        end
        if terrorActive then RestaurarGuisTerror() end
        terrorActive = false
        vibeLoopGeneration += 1
        fotoLoopGeneration += 1
        if blurConn then blurConn:Disconnect(); blurConn = nil end
        for _, effect in ipairs(fotoEffects) do
            if effect and effect.Parent then effect:Destroy() end
        end
        table.clear(fotoEffects)
        for part, original in pairs(originalMaterials) do
            if part and part.Parent then
                pcall(function()
                    part.Material = original.Mat
                    part.Reflectance = original.Ref
                end)
            end
        end
        table.clear(originalMaterials)
        if fotorealistaActive then
            pcall(function()
                Lighting.GlobalShadows = defaultLighting.GlobalShadows
                Lighting.ShadowSoftness = defaultLighting.ShadowSoftness
                Lighting.Brightness = defaultLighting.Brightness
                Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient
                Lighting.Ambient = defaultLighting.Ambient
                Lighting.ClockTime = defaultLighting.ClockTime
                Lighting.GeographicLatitude = defaultLighting.GeographicLatitude
            end)
        end
        fotorealistaActive = false
        if blackScreenActive then
            pcall(disableBlackScreenPerformance)
        else
            disconnectBlackScreenConns()
        end
        blackScreenActive = false
        if blackScreenGui then
            blackScreenGui:Destroy()
            blackScreenGui = nil
        end
    end)
        Utils.PerfEnd("VISUAL_UI")
    end
    Core:RegisterModule("Visual", Visual)
    local visualOk, visualErr = Core:StartModule("Visual")
    if not visualOk then warn("[ARASAKA][MODULE:Visual] Falha:", visualErr) end
    function System:Init()
        Utils.PerfBegin("OUTROS_UI")
    local outrosScroll = Instance.new("ScrollingFrame")
    outrosScroll.Name = "ArasakaSettingsScroll"
    outrosScroll:SetAttribute("ArasakaNativeScroll", true)
    outrosScroll.Size = UDim2.new(1, -20, 1, -10)
    outrosScroll.Position = UDim2.new(0, 10, 0, 5)
    outrosScroll.BackgroundTransparency = 1
    outrosScroll.BorderSizePixel = 0
    outrosScroll.Active = true
    outrosScroll.ScrollingEnabled = true
    outrosScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    outrosScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    outrosScroll.CanvasSize = UDim2.new()
    outrosScroll.ScrollBarThickness = UserInputService.TouchEnabled and 8 or 4
    outrosScroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
    local outrosLayout = Instance.new("UIListLayout", outrosScroll)
    outrosLayout.Padding = UDim.new(0, 6)
    outrosLayout.SortOrder = Enum.SortOrder.LayoutOrder
    local padding = Instance.new("UIPadding", outrosScroll)
    padding.PaddingBottom = UDim.new(0, 20)
    outrosScroll.Parent = tabOutros
    local function CriarBotaoOutros(texto, order)
        local btn = Instance.new("TextButton", outrosScroll)
        btn.LayoutOrder = order
        btn.Size = UDim2.new(1, -6, 0, 32)
        btn.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
        btn.BorderSizePixel = 0
        btn.Text = texto .. ": OFF 🔴"
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 11
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        return btn
    end
    local autoSpinWheelActive = false
    local sizeButton = Instance.new("TextButton", outrosScroll)
    sizeButton.Name = "ArasakaPanelSizeButton"
    sizeButton.LayoutOrder = 110
    sizeButton.Size = UDim2.new(1, -6, 0, 48)
    sizeButton.BackgroundColor3 = Color3.fromRGB(35, 25, 38)
    sizeButton.BorderSizePixel = 0
    sizeButton.TextColor3 = Color3.fromRGB(245, 225, 225)
    sizeButton.Font = Enum.Font.GothamBold
    sizeButton.TextSize = 13
    Instance.new("UICorner", sizeButton).CornerRadius = UDim.new(0, 6)
    local sizeNames = {"MENOR", "NORMAL", "MAIOR"}
    local function refreshSizeButton()
        sizeButton.Text = "TAMANHO DO PAINEL: " .. sizeNames[Core.PanelSizeMode]
    end
    Core:TrackConnection("UI", sizeButton.Activated:Connect(function()
        playClickSound()
        Core.PanelSizeMode=Core.PanelSizeMode%3+1;Core.UpdatePanelSize()
        refreshSizeButton()
    end))
    refreshSizeButton()
    -- Panel size preserves the original controls and text layout.
    ;(function()
        local hiddenHud,hiddenList=false,false
        local savedHud=setmetatable({},{__mode="k"})
        local savedList=nil
        local starter=game:GetService("StarterGui")
        local hudButton=CriarBotaoOutros("OCULTAR HUD DO TOPO",150)
        local listButton=CriarBotaoOutros("OCULTAR CLASSIFICAÇÃO",160)
		local function paint()
            hudButton.Text="OCULTAR HUD DO TOPO: "..(hiddenHud and"ON 🟢"or"OFF 🔴")
            listButton.Text="OCULTAR CLASSIFICAÇÃO: "..(hiddenList and"ON 🟢"or"OFF 🔴")
            hudButton.BackgroundColor3=hiddenHud and Color3.fromRGB(40,160,40)or Color3.fromRGB(180,30,30)
            listButton.BackgroundColor3=hiddenList and Color3.fromRGB(40,160,40)or Color3.fromRGB(180,30,30)
        end
        local function restoreHud()
            for object,visible in pairs(savedHud)do if object.Parent then object.Visible=visible end end
            table.clear(savedHud)
        end
        local function applyHud()
            local pg=player:FindFirstChild("PlayerGui")
            local gameGui=pg and pg:FindFirstChild("gameGui")
            local menu=gameGui and gameGui:FindFirstChild("hudNewMenu")
            local top=menu and menu:FindFirstChild("Top")
            local slots=top and top:FindFirstChild("InfoSlots")
            if slots and slots:IsA("GuiObject")then
                if savedHud[slots]==nil then savedHud[slots]=slots.Visible end
                slots.Visible=false
            end
        end
        Core:TrackConnection("StatsVisibility",hudButton.Activated:Connect(function()
            playClickSound();hiddenHud=not hiddenHud
            if hiddenHud then applyHud()else restoreHud()end;paint()
        end))
        Core:TrackConnection("StatsVisibility",listButton.Activated:Connect(function()
            playClickSound()
            if not hiddenList then
                local ok,visible=pcall(function()return starter:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)end)
                if not ok then return end
                local changed=pcall(function()starter:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)end)
                if changed then savedList=visible;hiddenList=true end
            else
                local changed=pcall(function()starter:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,savedList)end)
                if changed then hiddenList=false;savedList=nil end
            end
            paint()
        end))
        Core:StartWorker("UI.StatsVisibility",function(alive)
            while alive()do if hiddenHud then pcall(applyHud)end;task.wait(.3)end
        end)
        Core:AddCleanup("StatsVisibility",function()
            Core:StopWorker("UI.StatsVisibility");restoreHud()
            if hiddenList and savedList~=nil then pcall(function()starter:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,savedList)end)end
            hiddenHud,hiddenList=false,false;paint()
        end)
        paint()
    end)()

-- Gym Mastery: real activity and server-replicated progress only.
;(function()
 tabIcons["Mastery"]="🏅"
 local tab=CriarAba("Mastery","MASTERY")
 local scroll=Instance.new("ScrollingFrame",tab)
 scroll.Name="MasteryScroll";scroll.Size=UDim2.fromScale(1,1);scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0
 scroll.Active=true;scroll.ScrollingEnabled=true;scroll.ScrollingDirection=Enum.ScrollingDirection.Y;scroll.ScrollBarThickness=6
 scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.CanvasSize=UDim2.new()
 local layout=Instance.new("UIListLayout",scroll);layout.Padding=UDim.new(0,10);layout.SortOrder=Enum.SortOrder.LayoutOrder
 local pad=Instance.new("UIPadding",scroll);pad.PaddingTop=UDim.new(0,12);pad.PaddingBottom=UDim.new(0,16);pad.PaddingLeft=UDim.new(0,12);pad.PaddingRight=UDim.new(0,12)
 local function label(text,height,order)
  local o=Instance.new("TextLabel",scroll);o.Size=UDim2.new(1,-8,0,height);o.BackgroundTransparency=1;o.Text=text;o.TextSize=15;o.TextWrapped=true
  o.Font=Enum.Font.Gotham;o.TextColor3=Color3.fromRGB(225,225,230);o.TextXAlignment=Enum.TextXAlignment.Left;o.LayoutOrder=order;o.AutoLocalize=false
  return o
 end
 local heading=label("MASTERY // GRANDMASTER",32,1);heading.Font=Enum.Font.GothamBold;heading.TextColor3=Color3.fromRGB(240,60,80)
 label("Completa os cinco níveis das academias 1 a 7, treinando em cada local até conquistar Grandmaster’s Might: +50% de ganho de força. Respeita o tempo real exigido pelo jogo.",86,2)
 local button=Instance.new("TextButton",scroll);button.Name="AutoMastery";button.LayoutOrder=3;button.Size=UDim2.new(1,-8,0,46)
 button.Text="AUTO MASTERY: OFF 🔴";button.Font=Enum.Font.GothamBold;button.TextSize=15;button.TextColor3=Color3.new(1,1,1)
 button.BackgroundColor3=Color3.fromRGB(180,30,45);button.BorderSizePixel=0;button.AutoLocalize=false
 Instance.new("UICorner",button).CornerRadius=UDim.new(0,8)
 local status=label("Desativado.",64,4)
 local ok,config=pcall(function()return require(ReplicatedStorage.shared.config.GymMasteryConfig)end)
 if not ok then status.Text="Mastery indisponível nesta experiência.";button.Active=false;return end
 local data=require(ReplicatedStorage.packages.ReplicatorClient).get("Data")
 local env=(getgenv and getgenv())or _G
 local previousMastery=env.ArasakaMastery
 if previousMastery then previousMastery.Enabled=false;previousMastery.Alive=false end
 local A={Alive=true,Enabled=false,Busy=false};env.ArasakaMastery=A
 local function farmActive()
  for _,name in ipairs({"Farms.TargetRebirth","Farms.CustomRebirth","Farms.AutoReps","Farms.AutoUnified","Farms.Overlord","Farms.FarmOp","Farms.MainStrengthOp"})do
   if Core:IsWorkerRunning(name)then return true end
  end
  return false
 end
 local titles={Frost="Gelo",Mythical="Mítica",Eternal="Eterna",Legends="Lendas",Jungle="Selva",Industrial="Industrial",ZeroDegrees="Zero Graus"}
 local rows={}
 for i,id in ipairs(config.ORDER)do rows[id]=label(i.." // "..titles[id],48,4+i)end
 local function read()return config.Normalize(data:TryIndex({"gymMastery"}))end
 local function char()
  local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
  if h and h.Health>0 and r then return c,h,r end
 end
 local train
 local nextRespawnSpot=0
 local function performTravel(mapName,expectedGym,alternate)
  local circles=workspace:FindFirstChild("areaCircles");local circle
  if circles then for _,o in ipairs(circles:GetChildren())do local name=o:FindFirstChild("areaName");if name and name.Value==mapName and o:FindFirstChild("circleInner")then
    local _,_,rootPart=char()
    if not circle or(rootPart and(o.circleInner.Position-rootPart.Position).Magnitude<(circle.circleInner.Position-rootPart.Position).Magnitude)then circle=o end
   end end end
  assert(circle,"Portal não encontrado: "..tostring(mapName))
  local c,h,r=char();assert(c,"Personagem indisponível para viajar")
  if expectedGym and player:GetAttribute(config.CURRENT_GYM_ATTRIBUTE)==expectedGym then return end
  h.Sit=false;h.Jump=true;task.wait(.25)
  r.CFrame=circle.circleInner.CFrame+Vector3.new(0,3,0);r.AssemblyLinearVelocity=Vector3.zero;task.wait(.5)
  local result=ReplicatedStorage.rEvents.areaTravelRemote:InvokeServer("travelToArea",circle)
  assert(result==true or result=="local","O jogo recusou a viagem para "..mapName)
  local deadline=os.clock()+6
  repeat
   if expectedGym and(A.Enabled or Core.MasteryReturning)and A.Alive and train then pcall(train)end
   task.wait(.2)
  until not expectedGym or player:GetAttribute(config.CURRENT_GYM_ATTRIBUTE)==expectedGym or(not A.Enabled and not Core.MasteryReturning)or not A.Alive or os.clock()>=deadline
  if expectedGym then
   assert(player:GetAttribute(config.CURRENT_GYM_ATTRIBUTE)==expectedGym,"O jogo não reconheceu a academia "..mapName)
   if alternate then
    c,h,r=char()
    if c then
     local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={c};params.RespectCanCollide=true
     nextRespawnSpot=nextRespawnSpot+1
     local offsets={Vector3.new(24,0,18),Vector3.new(-24,0,18),Vector3.new(18,0,-24)}
     for i=1,#offsets do
      local offset=offsets[(nextRespawnSpot+i-2)%#offsets+1]
      local origin=r.Position+offset+Vector3.new(0,35,0)
      local hit=workspace:Raycast(origin,Vector3.new(0,-90,0),params)
      if hit and hit.Normal.Y>.65 and hit.Instance.CanCollide then r.CFrame=CFrame.new(hit.Position+Vector3.new(0,h.HipHeight+r.Size.Y*.5+1,0));r.AssemblyLinearVelocity=Vector3.zero;break end
     end
    end
   end
  end
 end
 local function travel(...)
  Core.MasteryTravelling=true
  local ok,err=pcall(performTravel,...)
  Core.MasteryTravelling=false
  if not ok then error(err,0)end
 end
 local function selected(s)
  for _,id in ipairs(config.ORDER)do if s.Levels[id]<config.MAX_LEVEL then return id end end
 end
 train=function()
  if not A.Alive or not A.Enabled or not Core:IsAlive() or env.ArasakaMastery~=A or Core.MasteryReturning then return false end
  if Core.QuestFarmPaused or Core.QuestAgilityTrainingPaused or Core.BossFarmPaused or Core.HarvestActionBusy or Core.HarvestBossBusy then return false end
  local c,h=char();if not c then return false end
  -- Active farms own their tools and training; Mastery only observes progress.
  for _,name in ipairs({"Farms.TargetRebirth","Farms.CustomRebirth","Farms.AutoReps","Farms.AutoUnified","Farms.Overlord","Farms.FarmOp","Farms.MainStrengthOp"})do
   if Core:IsWorkerRunning(name)then return true end
  end
  local tool = Core:EnsureFarmTrainingTool(player)
  local machine=player:FindFirstChild("machineInUse")
  local belt=player:FindFirstChild("treadmillInUse")
  if belt and belt.Value then return true end
  if h.SeatPart or c:GetAttribute("MachineStandingMount")==true or(machine and machine.Value)then
   local event=player:FindFirstChild("muscleEvent");if event then event:FireServer("rep",machine and machine.Value or h.SeatPart)end
   return true
  end
  if not tool or tool.Name:lower()=="punch" then return false end
  A.TrainingTool=tool
  tool:Activate()
  local event=player:FindFirstChild("muscleEvent");if event then event:FireServer("rep")end
  return true
 end
		local function paint()
  button.Text=A.Enabled and"AUTO MASTERY: ON 🟢"or"AUTO MASTERY: OFF 🔴"
  button.BackgroundColor3=A.Enabled and Color3.fromRGB(40,140,60)or Color3.fromRGB(180,30,45)
 end
 function A.Stop()
  A.Enabled=false
  if A.TrainingTool and A.TrainingTool.Parent and not farmActive() then pcall(function()A.TrainingTool:Deactivate()end)end
  A.TrainingTool=nil
  paint();if A.Busy then status.Text="Parando // restaurando local anterior…"end
 end
 function A.Start()
  if A.Busy or not A.Alive then return end
  local harvest=env.ArasakaHarvestQuests
  if Core.QuestFarmPaused or Core.QuestAgilityTrainingPaused or Core.BossFarmPaused or Core.HarvestActionBusy or Core.HarvestBossBusy then
   A.Enabled=true;A.Busy=true;paint();status.Text="Aguardando a ação atual retornar ao treino para iniciar Maestria…"
   task.spawn(function()
    while A.Alive and A.Enabled and Core:IsAlive()and(Core.QuestFarmPaused or Core.QuestAgilityTrainingPaused or Core.BossFarmPaused or Core.HarvestActionBusy or Core.HarvestBossBusy)do task.wait(.2)end
    A.Busy=false
    if A.Alive and A.Enabled and Core:IsAlive()then A.Enabled=false;A.Start()else A.Enabled=false;paint()end
   end)
   return
  end
  local c,h,r=char();if not c then status.Text="Aguardando personagem.";return end
  local home=r.CFrame;local homeGym=player:GetAttribute(config.CURRENT_GYM_ATTRIBUTE);local homeMap=homeGym and config.GYMS[homeGym]and config.GYMS[homeGym].MapName or "Beach";local originalTool=c:FindFirstChildOfClass("Tool")
  local homeContext=Core:CaptureTrainingReturn(player)
  if not homeContext then status.Text="Não foi possível registrar o local anterior.";return end
  if not farmActive() then Core:BeginFarmTraining(player) end
  A.Enabled=true;A.Busy=true;Core.MasteryRunning=true;paint()
  task.spawn(function()
   local restored=false
   local success,err=pcall(function()
    local current,lastProgress,lastAt
    local travelFailures=0;local respawned=false;local previousCharacter=c
    while A.Alive and A.Enabled and Core:IsAlive()do
     if Core.QuestFarmPaused or Core.QuestAgilityTrainingPaused or Core.BossFarmPaused or Core.HarvestActionBusy or Core.HarvestBossBusy then
      status.Text="Missão em andamento // Maestria retoma no mesmo ponto após o retorno"
      lastAt=os.clock();task.wait(.2);continue
     end
     local readOk,s=pcall(read)
     if not readOk then
      status.Text="Aguardando atualização do progresso // Auto Mastery continua ativo."
      task.wait(2);continue
     end
     local id=selected(s)
     if not id then status.Text="Concluído // sete academias no nível 5. Grandmaster’s Might desbloqueado!";break end
     c,h,r=char()
     if not c then status.Text="Aguardando renascimento do personagem…";current=nil;respawned=true;task.wait(.5);continue end
     if c~=previousCharacter then previousCharacter=c;current=nil;respawned=true end
     if current~=id then
      if not A.Enabled or not A.Alive then break end
      status.Text="Indo para "..titles[id].." // próxima academia pendente."
      local moved,moveError=pcall(travel,config.GYMS[id].MapName,id,respawned)
      if not A.Enabled or not A.Alive then break end
      if not moved then
       current=nil;travelFailures+=1;A.LastTravelError=tostring(moveError)
       local now=char();if not now or now~=c then respawned=true end
       status.Text="Aguardando acesso ao portal "..titles[id].." // tentando novamente.\n"..tostring(moveError):sub(1,180)
       task.wait(math.min(10,travelFailures*2));continue
      end
      -- Commit the target only AFTER the game confirms arrival.
      current=id;Core.MasteryTargetGym=id;lastProgress=s.Seconds[id];lastAt=os.clock();travelFailures=0;respawned=false;A.LastTravelError=nil
     end
     local trained,trainError=pcall(train)
     if not trained then
      status.Text="Aguardando ferramenta de treino // Auto Mastery continua ativo."
      A.LastTrainingError=tostring(trainError);task.wait(2);continue
     end
     status.Text=string.format("%s // nível %d/5 // %s de %s\nTreinando; ao completar, segue para a próxima academia.",titles[id],s.Levels[id],config.FormatTime(s.Seconds[id]),config.FormatTime(config.Threshold(id,5)))
     if s.Seconds[id]>lastProgress then lastProgress=s.Seconds[id];lastAt=os.clock()end
     if os.clock()-lastAt>30 then
      if player:GetAttribute(config.CURRENT_GYM_ATTRIBUTE)~=id then
       current=nil
       status.Text="Fora da academia "..titles[id].." // retornando ao portal."
      else
       status.Text="Aguardando progresso em "..titles[id].." // mantendo o farm ativo."
      end
      lastAt=os.clock()
     end
     task.wait(.25)
    end
   end)
   if not Core:IsAlive() or not A.Alive or env.ArasakaMastery~=A then return end
   A.Stop()
   -- Returning restores position/tool only; never replay saved training activation.
   homeContext.Expected=false
   while Core:IsAlive()and(Core.QuestFarmPaused or Core.QuestAgilityTrainingPaused or Core.BossFarmPaused or Core.HarvestActionBusy or Core.HarvestBossBusy)do
    status.Text="Aguardando retorno da quest para restaurar o local anterior…";task.wait(.2)
   end
   if not Core:IsAlive() or not A.Alive or env.ArasakaMastery~=A then return end
   Core.MasteryReturning=true
   local travelOk,travelError=pcall(travel,homeMap,homeGym)
   if not travelOk then warn("[ARASAKA MASTERY RETURN PORTAL]",travelError)end
   local returnOk,returnResult=pcall(function()Core.MasteryReturning=true;return Core:RestoreTrainingReturn(player,homeContext,function()return not Core:IsAlive()end)end)
   restored=returnOk and returnResult==true
   if not restored then
    c,h,r=char();if c then h:UnequipTools();h.Sit=false;h.Jump=true;task.wait(.2);r.CFrame=home;r.AssemblyLinearVelocity=Vector3.zero;if originalTool and originalTool.Parent then h:EquipTool(originalTool)end end
   end
   Core.MasteryReturning=false;Core.MasteryTargetGym=nil;A.Busy=false;Core.MasteryRunning=false
   if not success then status.Text="Interrompido: "..tostring(err);warn("[ARASAKA MASTERY]",err)
   elseif status.Text:find("Parando",1,true)then status.Text="Desativado // retorno ao treino anterior solicitado."end
  end)
 end
 Core:TrackConnection("UI",button.Activated:Connect(function()playClickSound();if A.Enabled then A.Stop()else A.Start()end end))
 Core:AddCleanup("Mastery",function()A.Alive=false;A.Stop();if env.ArasakaMastery==A then env.ArasakaMastery=nil end end)
 Core:StartWorker("UI.MasteryProgress",function(alive)
  while alive()and A.Alive do
   if not tab.Visible then task.wait(2);continue end
   local ok,s=pcall(read)
   if ok then for i,id in ipairs(config.ORDER)do rows[id].Text=string.format("%d // %s · NÍVEL %d/5\n%s / %s",i,titles[id],s.Levels[id],config.FormatTime(s.Seconds[id]),config.FormatTime(config.Threshold(id,5)))end end
   task.wait(1)
  end
 end)
end)()

;(function()
 tabIcons["Status"]="📊"
 local tab=CriarAba("Status","STATUS")
 local chosen=player
 local page=Instance.new("Frame",tab);page.Size=UDim2.fromScale(1,1);page.BackgroundTransparency=1
 local function text(parent,value,pos,size,fontSize)
  local o=Instance.new("TextLabel",parent);o.Text=value;o.Position=pos;o.Size=size;o.TextSize=fontSize or 15;o.Font=Enum.Font.GothamBold;o.TextColor3=Color3.fromRGB(235,235,240);o.BackgroundTransparency=1;o.TextXAlignment=Enum.TextXAlignment.Left;o.TextWrapped=true;o.AutoLocalize=false;return o
 end
 local title=text(page,"STATUS // JOGADOR",UDim2.fromOffset(12,4),UDim2.new(1,-24,0,30),17)
 title.TextColor3=Color3.fromRGB(240,60,80)
 local function button(name,x)
  local o=Instance.new("TextButton",page);o.Text=name;o.Position=UDim2.new(x,12,0,40);o.Size=UDim2.new(.5,-18,0,40);o.TextSize=15;o.Font=Enum.Font.GothamBold;o.TextColor3=Color3.new(1,1,1);o.BackgroundColor3=Color3.fromRGB(31,30,35);o.BorderSizePixel=0;o.AutoLocalize=false;Instance.new("UICorner",o).CornerRadius=UDim.new(0,8);return o
 end
 local mine=button("EU",0);local people=button("JOGADORES",.5)
 local function scrolling(name)
  local o=Instance.new("ScrollingFrame",page);o.Name=name;o.Position=UDim2.fromOffset(12,90);o.Size=UDim2.new(1,-24,1,-100);o.BackgroundTransparency=1;o.BorderSizePixel=0;o.Active=true;o.ScrollingEnabled=true;o.ScrollingDirection=Enum.ScrollingDirection.Y;o.ScrollBarThickness=6;o.AutomaticCanvasSize=Enum.AutomaticSize.Y;o.CanvasSize=UDim2.new()
  local l=Instance.new("UIListLayout",o);l.Padding=UDim.new(0,8);l.SortOrder=Enum.SortOrder.LayoutOrder
  local pad=Instance.new("UIPadding",o);pad.PaddingBottom=UDim.new(0,12)
  return o
 end
 local stats=scrolling("PlayerStatsScroll");local users=scrolling("StatusPlayersScroll");users.Visible=false
 local identity=Instance.new("Frame",stats);identity.Name="StatusIdentity";identity.Size=UDim2.new(1,-8,0,70);identity.BackgroundColor3=Color3.fromRGB(24,23,29);identity.BorderSizePixel=0;identity.LayoutOrder=0
 Instance.new("UICorner",identity).CornerRadius=UDim.new(0,9)
 local avatar=Instance.new("ImageLabel",identity);avatar.Size=UDim2.fromOffset(48,48);avatar.Position=UDim2.fromOffset(10,10);avatar.BackgroundTransparency=1;Instance.new("UICorner",avatar).CornerRadius=UDim.new(1,0)
 local who=text(identity,"",UDim2.fromOffset(70,6),UDim2.new(1,-80,0,58),15)
 local fields={
  {"💪 Força","Strength"},{"🛡️ Durabilidade","Durability"},{"⚡ Agilidade","Agility"},
  {"⚔️ Kills totais","Kills"},{"😇 Good Karma","goodKarma"},{"😈 Bad Karma","evilKarma"},
  {"🔄 Renascimentos","Rebirths"},{"🥊 Brawls","Brawls"},{"👑 Tempo de Muscle King","muscleKingTime"},
 }
 local rows={}
 for i,f in ipairs(fields)do
  local card=Instance.new("Frame",stats);card.Name="Status_"..f[2];card.Size=UDim2.new(1,-8,0,72);card.BackgroundColor3=Color3.fromRGB(24,23,29);card.BorderSizePixel=0;card.LayoutOrder=i
  Instance.new("UICorner",card).CornerRadius=UDim.new(0,8)
  text(card,f[1],UDim2.fromOffset(12,5),UDim2.new(1,-24,0,24),14)
  local value=text(card,"—",UDim2.fromOffset(12,32),UDim2.new(1,-24,0,32),16)
  rows[i]={card=card,value=value}
 end
 local function full(value)
  local n=tonumber(value);if not n or n~=n or math.abs(n)==math.huge then return "Não disponível"end
  local raw=string.format("%.0f",n)
  local sign=raw:sub(1,1)=="-"and"-"or"";if sign~=""then raw=raw:sub(2)end
  return sign..raw:reverse():gsub("(%d%d%d)","%1."):reverse():gsub("^%.","")
 end
 local function read(p,key)
  if not p or p.Parent~=Players then return nil end
  local root=p:FindFirstChild(key);if root and root:IsA("ValueBase")then return root.Value end
  local leader=p:FindFirstChild("leaderstats");local stat=leader and leader:FindFirstChild(key)
  if stat and stat:IsA("ValueBase")then return stat.Value end
 end
 local function show(p)
  chosen=p or player;stats.Visible=true;users.Visible=false;stats.CanvasPosition=Vector2.zero
  mine.BackgroundColor3=chosen==player and Color3.fromRGB(160,27,46)or Color3.fromRGB(31,30,35)
  people.BackgroundColor3=chosen~=player and Color3.fromRGB(160,27,46)or Color3.fromRGB(31,30,35)
  who.Text=chosen.DisplayName.." (@"..chosen.Name..")"..(chosen==player and" (eu)"or"")
  avatar.Image="rbxthumb://type=AvatarHeadShot&id="..chosen.UserId.."&w=150&h=150"
 end
 local function rebuild()
  for _,o in ipairs(users:GetChildren())do if o:IsA("GuiObject")then o:Destroy()end end
  local list=Players:GetPlayers();table.sort(list,function(a,b)return a.Name:lower()<b.Name:lower()end)
  for i,p in ipairs(list)do
   local row=Instance.new("TextButton",users);row.Name="StatusPlayerChoice";row.Text="";row.Size=UDim2.new(1,-8,0,64);row.BackgroundColor3=Color3.fromRGB(24,23,29);row.BorderSizePixel=0;row.LayoutOrder=i;Instance.new("UICorner",row).CornerRadius=UDim.new(0,8)
   local image=Instance.new("ImageLabel",row);image.Position=UDim2.fromOffset(8,10);image.Size=UDim2.fromOffset(42,42);image.BackgroundTransparency=1;image.Image="rbxthumb://type=AvatarHeadShot&id="..p.UserId.."&w=150&h=150";Instance.new("UICorner",image).CornerRadius=UDim.new(1,0)
   text(row,p.DisplayName.."\n@"..p.Name..(p==player and" (eu)"or""),UDim2.fromOffset(62,4),UDim2.new(1,-74,1,-8),14)
   row.Activated:Connect(function()show(p)end)
  end
 end
 Core:TrackConnection("UI",mine.Activated:Connect(function()playClickSound();show(player)end))
 Core:TrackConnection("UI",people.Activated:Connect(function()playClickSound();rebuild();stats.Visible=false;users.Visible=true;mine.BackgroundColor3=Color3.fromRGB(31,30,35);people.BackgroundColor3=Color3.fromRGB(160,27,46)end))
 Core:TrackConnection("UI",Players.PlayerAdded:Connect(function()if users.Visible then rebuild()end end))
 Core:TrackConnection("UI",Players.PlayerRemoving:Connect(function(p)if chosen==p then show(player)end;if users.Visible then task.defer(rebuild)end end))
 show(player)
 Core:StartWorker("UI.PlayerStatus",function(alive)
  local measure=game:GetService("TextService")
  while alive()do
   if not tab.Visible then task.wait(2);continue end
   if chosen.Parent~=Players then show(player)end
   for i,f in ipairs(fields)do
    local value=read(chosen,f[2]);local formatted=full(value)
    if f[2]=="muscleKingTime"and tonumber(value)then
     local seconds=math.max(0,math.floor(tonumber(value)))
     formatted=full(seconds).." segundos\n"..math.floor(seconds/86400).." dias, "..math.floor(seconds/3600)%24 .." horas, "..math.floor(seconds/60)%60 .." minutos e "..seconds%60 .." segundos"
    end
    local row=rows[i];row.value.Text=formatted
    local width=math.max(80,row.value.AbsoluteSize.X)
    local height=math.max(32,measure:GetTextSize(formatted,row.value.TextSize,row.value.Font,Vector2.new(width,100000)).Y+6)
    row.value.Size=UDim2.new(1,-24,0,height);row.card.Size=UDim2.new(1,-8,0,40+height)
   end
   task.wait(1)
  end
 end)
end)()

    local btnSpinWheel = CriarBotaoOutros("GIRAR ROLETA 🎰", 210)

 ;(function()
    tabIcons["Quests"] = "📜"
    local questTab = CriarAba("Quests", "QUEST")
    local RS = game:GetService("ReplicatedStorage")
    local me = player
    local alive, busy = true, false
    local states = {}
    local colors = {bg=Color3.fromRGB(15,16,20), card=Color3.fromRGB(25,27,33), red=Color3.fromRGB(196,38,52), green=Color3.fromRGB(43,145,76), muted=Color3.fromRGB(180,184,194)}
    local scroll = Instance.new("ScrollingFrame")
    scroll.Name="PetSlotQuestList"; scroll.Size=UDim2.new(1,-12,1,-12); scroll.Position=UDim2.fromOffset(6,6)
    scroll.BackgroundTransparency=1; scroll.BorderSizePixel=0; scroll.ScrollBarThickness=5
    scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y; scroll.CanvasSize=UDim2.new(); scroll.ScrollingDirection=Enum.ScrollingDirection.Y; scroll.Parent=questTab
    local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,8); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Parent=scroll
    local function makeLabel(parent,text,size,pos,height,font,color)
        local x=Instance.new("TextLabel"); x.BackgroundTransparency=1; x.Position=pos; x.Size=UDim2.new(1,-20,0,height)
        x.Text=text; x.TextColor3=color or Color3.new(1,1,1); x.TextSize=size; x.Font=font or Enum.Font.Gotham; x.TextXAlignment=Enum.TextXAlignment.Left; x.Parent=parent; return x
    end
    local specs={
        {id="Industrial", chainName="Industrial Gains", npcName="Industrial Foreman", areaName="Industrial Gym", portalReq=150, slotAttr="IndustrialPetSlot", title="INDUSTRIAL // +1 PET SLOT"},
        {id="Glacial", chainName="Zero Degrees Training", npcName="Frost Warden", areaName="ZeroDegreesGym", portalReq=300, slotAttr="ZeroDegreesPetSlot", title="GLACIAL // +1 PET SLOT"},
    }
    local function setStatus(st,text) st.status.Text=text end
    local function countRebirths()
        local ls=me:FindFirstChild("leaderstats"); local v=ls and (ls:FindFirstChild("Rebirths") or ls:FindFirstChild("Rebirth"))
        return v and tonumber(v.Value) or 0
    end
    local function waitFor(check,seconds,st,token)
        local endAt=os.clock()+(seconds or 5)
        repeat
            if not alive or not st.enabled or st.token~=token then return false end
            if check() then return true end
            task.wait(.1)
        until os.clock()>=endAt
        return check()
    end
    local function questData(spec)
        local story=RS:FindFirstChild("shared") and RS.shared:FindFirstChild("catalogs") and RS.shared.catalogs:FindFirstChild("Quests") and RS.shared.catalogs.Quests:FindFirstChild("Story Quests")
        local chain=story and story:FindFirstChild(spec.chainName)
        local quests=chain and chain:FindFirstChild("Quests")
        local playerQuests=me:FindFirstChild("Quests")
        local activeFolder=playerQuests and playerQuests:FindFirstChild("Story Quests")
        local completed=playerQuests and playerQuests:FindFirstChild("completedQuests") and playerQuests.completedQuests:FindFirstChild(spec.chainName)
        return chain,quests,activeFolder,completed
    end
    local function stageDone(completed,index)
        local flag=completed and completed:FindFirstChild(tostring(index)); return flag and flag:IsA("BoolValue") and flag.Value==true
    end
    local function activeFor(activeFolder,stage)
        if not activeFolder then return nil end
        for _,q in ipairs(activeFolder:GetChildren()) do
            local original=q:FindFirstChild("originalQuest")
            if original and original.Value and (original.Value==stage or original.Value.Name==stage.Name) then return q end
        end
    end
    local function anyOtherActive(activeFolder,chainName)
        if not activeFolder then return nil end
        for _,q in ipairs(activeFolder:GetChildren()) do
            local original=q:FindFirstChild("originalQuest"); local value=original and original.Value
            local parent=value and value.Parent and value.Parent.Parent
            if value and (not parent or parent.Name~=chainName) then return q end
        end
    end
    local function getPortal(areaName)
        local circles=workspace:FindFirstChild("areaCircles")
        if circles then for _,circle in ipairs(circles:GetChildren()) do
            local name=circle:FindFirstChild("areaName")
            if name and name.Value==areaName and circle:FindFirstChild("circleInner") then return circle end
        end end
    end
    local function travelPortal(spec,st,token)
        local circle=getPortal(spec.areaName); assert(circle,"Portal não encontrado: "..spec.areaName)
        local char=me.Character; local hum=char and char:FindFirstChildOfClass("Humanoid"); local root=char and char:FindFirstChild("HumanoidRootPart")
        assert(hum and root and hum.Health>0,"Personagem indisponível")
        local mounted=hum.SeatPart~=nil or char:GetAttribute("MachineStandingMount")==true
        local machine=me:FindFirstChild("machineInUse"); mounted=mounted or (machine and machine.Value~=nil)
        if mounted then hum.Sit=false; hum.Jump=true; task.wait(.25) end
        root.CFrame=circle.circleInner.CFrame+Vector3.new(0,3,0); root.AssemblyLinearVelocity=Vector3.zero; task.wait(.5)
        local remote=RS:WaitForChild("rEvents"):WaitForChild("areaTravelRemote")
        local result=remote:InvokeServer("travelToArea",circle)
        assert(result==true or result=="local","Não foi possível entrar no portal "..spec.areaName)
        return waitFor(function() return true end,.2,st,token)
    end
    local function goNpc(spec,st,token)
        local folder=workspace:FindFirstChild("questsNpcs"); local npc=folder and folder:FindFirstChild(spec.npcName)
        assert(npc,"NPC não encontrado: "..spec.npcName)
        local link=npc:FindFirstChild("questLink"); assert(link and link.Value and link.Value.Name==spec.chainName,"Vínculo da quest não encontrado no NPC")
        local part=npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart or npc:FindFirstChild("Head") or npc:FindFirstChildWhichIsA("BasePart")
        assert(part,"Ponto de interação do NPC não encontrado")
        local char=me.Character; local hum=char and char:FindFirstChildOfClass("Humanoid"); local root=char and char:FindFirstChild("HumanoidRootPart")
        assert(hum and root and hum.Health>0,"Personagem indisponível")
        local mounted=hum.SeatPart~=nil or char:GetAttribute("MachineStandingMount")==true
        local machine=me:FindFirstChild("machineInUse"); mounted=mounted or (machine and machine.Value~=nil)
        if mounted then hum.Sit=false; hum.Jump=true; task.wait(.25) end
        root.CFrame=CFrame.new(part.Position+Vector3.new(0,0,3),part.Position); root.AssemblyLinearVelocity=Vector3.zero
        task.wait(.25)
        return link.Value
    end
    local function ensurePortalRebirths(spec,st,token)
        local current=countRebirths()
        while current<spec.portalReq do
            if not alive or not st.enabled or st.token~=token then return false end
            setStatus(st,"Liberando portal: "..current.."/"..spec.portalReq.." renascimentos")
            Core:TrainRebirthStep(me,4,"PetSlotQuest")
            local ready=Core:GetFarmRebirthProgress(me)
            if ready then Core:RequestFarmRebirth(me,RS.rEvents.rebirthRemote,"PetSlotQuest") end
            task.wait(.05); current=countRebirths()
        end
        return true
    end
    local function doChain(spec,st,token)
        local chain,stages,activeFolder,completed=questData(spec)
        assert(chain and stages and activeFolder and completed,"Dados da quest não carregaram")
        if not ensurePortalRebirths(spec,st,token) then return false end
        setStatus(st,"Entrando no portal "..spec.areaName.."..."); travelPortal(spec,st,token)
        for index=1,3 do
            if not alive or not st.enabled or st.token~=token then return false end
            if stageDone(completed,index) then continue end
            local stage=stages:FindFirstChild(tostring(index)); assert(stage,"Etapa "..index.." não encontrada")
            local reqFolder=stage:FindFirstChild("requirements"); local reqValue=reqFolder and reqFolder:FindFirstChild("Rebirths")
            local needed=reqValue and tonumber(reqValue.Value) or 0
            local activeQuest=activeFor(activeFolder,stage)
            if not activeQuest then
                local other=anyOtherActive(activeFolder,spec.chainName)
                assert(not other,"Conclua a quest ativa antes de iniciar "..spec.chainName)
                local npcChain=goNpc(spec,st,token)
                local ev=RS:WaitForChild("rEvents"):WaitForChild("questsEvent")
                local before=countRebirths(); ev:FireServer("createNewStoryQuest",npcChain)
                waitFor(function() activeQuest=activeFor(activeFolder,stage); return activeQuest~=nil end,6,st,token)
                assert(activeQuest,"O servidor não confirmou a etapa "..index)
                st.baseline=before
            end
            local progressValue=activeQuest:FindFirstChild("progress")
            local baseline=st.baseline or countRebirths()
            while alive and st.enabled and st.token==token do
                if stageDone(completed,index) then break end
                local progress=progressValue and tonumber(progressValue.Value)
                if not progress then progress=math.max(0,countRebirths()-baseline) end
                if progress>=needed then break end
                setStatus(st,"Etapa "..index.."/3 // renascimentos "..progress.."/"..needed)
                Core:TrainRebirthStep(me,4,"PetSlotQuest")
                local ready=Core:GetFarmRebirthProgress(me)
                if ready then Core:RequestFarmRebirth(me,RS.rEvents.rebirthRemote,"PetSlotQuest") end
                task.wait(.05)
            end
            if not alive or not st.enabled or st.token~=token then return false end
            if not stageDone(completed,index) then
                setStatus(st,"Resgatando recompensa da etapa "..index.."...")
                RS.rEvents.questsEvent:FireServer("collectQuest",activeQuest)
                waitFor(function() return stageDone(completed,index) or activeQuest.Parent==nil end,6,st,token)
                assert(stageDone(completed,index),"O servidor ainda não confirmou o resgate da etapa "..index)
            end
            st.baseline=nil
        end
        setStatus(st,"Quest concluída // recompensas resgatadas.")
        return true
    end
    local function start(st)
        if busy then setStatus(st,"A outra quest está usando o personagem."); return end
        busy=true; st.enabled=true; st.token+=1; local token=st.token; st.button.Text="PARAR QUEST"
        task.spawn(function()
            local saved=Core:CaptureTrainingReturn(me)
            Core.HarvestActionBusy=true
            local paused=PauseFarmsForQuest()
            local ok,err=false,nil
            if paused then
                ok,err=pcall(function() doChain(st.spec,st,token) end)
            else err="Não foi possível pausar a farm atual." end
            if paused then
                if saved then pcall(function() Core:RestoreTrainingReturn(me,saved,function() return not Core:IsAlive() end) end) end
                Core.HarvestActionBusy=false
                ResumeFarmsAfterQuest()
            else
                Core.HarvestActionBusy=false
