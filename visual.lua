-- visual.lua - Arasaka Premium tab file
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
    visualOk, visualErr = Core:StartModule("Visual")
    if not visualOk then warn("[ARASAKA][MODULE:Visual] Falha:", visualErr) end

__ARASAKA_CHAIN("configuracoes.lua")
