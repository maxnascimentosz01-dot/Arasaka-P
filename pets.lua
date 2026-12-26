-- pets.lua - Arasaka Premium tab file
    function Pets:Init()
        Utils.PerfBegin("PETS_UI")
    local petScroll = Instance.new("ScrollingFrame", tabPets)
    petScroll.Size = UDim2.new(1, -20, 1, -30)
    petScroll.Position = UDim2.new(0, 10, 0, 10)
    petScroll.BackgroundTransparency = 1
    petScroll.ScrollBarThickness = UserInputService.TouchEnabled and 7 or 4
    petScroll.ScrollingEnabled = true
    petScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    petScroll.ElasticBehavior = Enum.ElasticBehavior.Never
    petScroll.Active = true
    local petLayout = Instance.new("UIListLayout", petScroll)
    petLayout.Padding = UDim.new(0, 5)
    petLayout.SortOrder = Enum.SortOrder.LayoutOrder
    petLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        petScroll.CanvasSize = UDim2.new(0, 0, 0, petLayout.AbsoluteContentSize.Y + 20)
    end)
    local function CriarSecaoTitulo(txt, order)
        local lbl = Instance.new("TextLabel", petScroll)
        lbl.LayoutOrder = order
        lbl.Size = UDim2.new(1, 0, 0, 20)
        lbl.BackgroundTransparency = 1
        lbl.Text = txt
        lbl.TextColor3 = Color3.fromRGB(236, 64, 88)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
    end
    local TradeData = {SelectedPlayer = nil, SelectedPet = nil}
    local function GetUserPetsList()
        local petsFolder = player:FindFirstChild("petsFolder")
        local seen = {}
        local petNames = {}
        if petsFolder then
            for _, folder in ipairs(petsFolder:GetChildren()) do
                if folder:IsA("Folder") then
                    for _, pet in ipairs(folder:GetChildren()) do
                        local petName = tostring(pet.Name)
                        if petName ~= "" and not seen[petName] then
                            seen[petName] = true
                            table.insert(petNames, petName)
                        end
                    end
                end
            end
        end
        table.sort(petNames)
        return petNames
    end
    CriarSecaoTitulo("🧬 Evolução Automática:", 1)
    local SelectedEvolvePet = nil
    local btnSelectEvolve = Instance.new("TextButton", petScroll)
    btnSelectEvolve.LayoutOrder = 2
    btnSelectEvolve.Size = UDim2.new(1, -6, 0, 28)
    btnSelectEvolve.BackgroundColor3 = Color3.fromRGB(33, 44, 59)
    btnSelectEvolve.Text = "Escolher Pet p/ Evoluir: Nenhum"
    btnSelectEvolve.TextColor3 = Color3.fromRGB(220, 220, 220)
    btnSelectEvolve.Font = Enum.Font.GothamBold
    btnSelectEvolve.TextSize = 11
    Instance.new("UICorner", btnSelectEvolve).CornerRadius = UDim.new(0, 4)
    btnSelectEvolve.Activated:Connect(function()
        playClickSound()
        local userPets = GetUserPetsList()
        if #userPets > 0 then
            AbrirMenuSelecao("Selecione o Pet para Evoluir", userPets, function(val, text)
                SelectedEvolvePet = tostring(val)
                btnSelectEvolve.Text = "Pet p/ Evoluir: " .. tostring(val)
            end)
        else
            btnSelectEvolve.Text = "Nenhum Pet encontrado no inventário!"
        end
    end)
    local autoEvolveActive = false
    local btnEvolvePet = Instance.new("TextButton", petScroll)
    btnEvolvePet.LayoutOrder = 3
    btnEvolvePet.Size = UDim2.new(1, -6, 0, 28)
    btnEvolvePet.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
    btnEvolvePet.Text = "Auto Evoluir: OFF 🔴"
    btnEvolvePet.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnEvolvePet.Font = Enum.Font.GothamBold
    btnEvolvePet.TextSize = 11
    Instance.new("UICorner", btnEvolvePet).CornerRadius = UDim.new(0, 4)
    btnEvolvePet.Activated:Connect(function()
        playClickSound()
        autoEvolveActive = not autoEvolveActive
        btnEvolvePet.Text = "Auto Evoluir: " .. (autoEvolveActive and "ON 🟢" or "OFF 🔴")
        btnEvolvePet.BackgroundColor3 = autoEvolveActive
            and Color3.fromRGB(40, 160, 40)
            or Color3.fromRGB(180, 30, 30)
        if autoEvolveActive then
            task.spawn(function()
                local rEvents = ReplicatedStorage:FindFirstChild("rEvents")
                local evolveEvent = rEvents and rEvents:FindFirstChild("petEvolveEvent")
                if not evolveEvent then
                    warn("[ARASAKA][EVOLVE] petEvolveEvent nao encontrado")
                    autoEvolveActive = false
                    btnEvolvePet.Text = "Auto Evoluir: OFF 🔴"
                    btnEvolvePet.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
                    return
                end
                while autoEvolveActive and Core:IsAlive() do
                    local petName = SelectedEvolvePet
                    if petName and petName ~= "" then
                         
                        local ok, err = pcall(function()
                            evolveEvent:FireServer("evolvePet", petName)
                        end)
                        if not ok then
                            warn("[ARASAKA][EVOLVE] Erro:", err)
                        end
                    else
                        warn("[ARASAKA][EVOLVE] Nenhum pet selecionado")
                    end
                    task.wait(0.5)
                end
            end)
        end
    end)
    CriarSecaoTitulo("🤝 Trocas Automáticas:", 4)
    local btnSelectPlayer = Instance.new("TextButton", petScroll)
    btnSelectPlayer.LayoutOrder = 5
    btnSelectPlayer.Size = UDim2.new(1, -6, 0, 28)
    btnSelectPlayer.BackgroundColor3 = Color3.fromRGB(33, 44, 59)
    btnSelectPlayer.Text = "Escolher Jogador: Nenhum"
    btnSelectPlayer.TextColor3 = Color3.fromRGB(220, 220, 220)
    btnSelectPlayer.Font = Enum.Font.GothamBold
    btnSelectPlayer.TextSize = 11
    Instance.new("UICorner", btnSelectPlayer).CornerRadius = UDim.new(0, 4)
    btnSelectPlayer.Activated:Connect(function()
        playClickSound()
        local plist = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player then table.insert(plist, {Text = p.DisplayName .. " (@" .. p.Name .. ")", Value = p}) end
        end
        if #plist > 0 then
            AbrirMenuSelecao("Selecione o Jogador", plist, function(val, text)
                TradeData.SelectedPlayer = val
                btnSelectPlayer.Text = "Jogador: " .. text
            end)
        else
            btnSelectPlayer.Text = "Sem jogadores disponíveis!"
        end
    end)
    local btnSelectTradePet = Instance.new("TextButton", petScroll)
    btnSelectTradePet.LayoutOrder = 6
    btnSelectTradePet.Size = UDim2.new(1, -6, 0, 28)
    btnSelectTradePet.BackgroundColor3 = Color3.fromRGB(33, 44, 59)
    btnSelectTradePet.Text = "Escolher Pet p/ Troca: Nenhum"
    btnSelectTradePet.TextColor3 = Color3.fromRGB(220, 220, 220)
    btnSelectTradePet.Font = Enum.Font.GothamBold
    btnSelectTradePet.TextSize = 11
    Instance.new("UICorner", btnSelectTradePet).CornerRadius = UDim.new(0, 4)
    btnSelectTradePet.Activated:Connect(function()
        playClickSound()
        local userPets = GetUserPetsList()
        if #userPets > 0 then
            AbrirMenuSelecao("Selecione o Pet para Troca", userPets, function(val, text)
                TradeData.SelectedPet = val
                btnSelectTradePet.Text = "Pet p/ Troca: " .. val
            end)
        else
            btnSelectTradePet.Text = "Nenhum Pet encontrado!"
        end
    end)
    local autoTradeActive = false
    local tradeRequestState = "Preparando solicitação de troca."
    local btnTradePet = Instance.new("TextButton", petScroll)
    btnTradePet.LayoutOrder = 7
    btnTradePet.Size = UDim2.new(1, -6, 0, 28)
    btnTradePet.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
    btnTradePet.Text = "Auto Troca: OFF 🔴"
    btnTradePet.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnTradePet.Font = Enum.Font.GothamBold
    btnTradePet.TextSize = 11
    Instance.new("UICorner", btnTradePet).CornerRadius = UDim.new(0, 4)
    btnTradePet.Activated:Connect(function()
        playClickSound()
        autoTradeActive = not autoTradeActive
        btnTradePet.Text = "Auto Troca: " .. (autoTradeActive and "ON 🟢" or "OFF 🔴")
        btnTradePet.BackgroundColor3 = autoTradeActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if autoTradeActive then
            task.spawn(function()
                while autoTradeActive and Core:IsAlive() do
                    if TradeData.SelectedPlayer and TradeData.SelectedPet then
                        local tradingEvent = ReplicatedStorage:FindFirstChild("rEvents") and ReplicatedStorage.rEvents:FindFirstChild("tradingEvent")
                        local petsFolder = player:FindFirstChild("petsFolder")
                        if tradingEvent and petsFolder then
                            local requested=pcall(function() tradingEvent:FireServer("sendTradeRequest", TradeData.SelectedPlayer) end)
                            tradeRequestState=requested and "Solicitação enviada; aguardando o jogador aceitar."or"Falha ao enviar solicitação de troca."
                            task.wait(0.01)
                            local offered = 0
                            for _, folder in ipairs(petsFolder:GetChildren()) do
                                if folder:IsA("Folder") then
                                    for _, petObj in ipairs(folder:GetChildren()) do
                                        if not autoTradeActive then break end
                                        if petObj.Name == TradeData.SelectedPet then
                                            pcall(function() tradingEvent:FireServer("offerItem", petObj) end)
                                            offered += 1
                                            task.wait(0.01)
                                            if offered >= 10 then break end
                                        end
                                    end
                                end
                                if offered >= 10 then break end
                            end
                            task.wait(0.01)
                            if autoTradeActive then pcall(function() tradingEvent:FireServer("acceptTrade") end) end
                        end
                    end
                    task.wait(1)
                end
            end)
        end
    end)
    ;(function()
        local status=Instance.new("TextLabel",petScroll)
        status.Name="TradeRuntimeStatus";status.LayoutOrder=8;status.Size=UDim2.new(1,-6,0,58)
        status.BackgroundTransparency=1;status.Font=Enum.Font.Gotham;status.TextSize=14
        status.TextColor3=Color3.fromRGB(190,195,205);status.TextWrapped=true;status.TextXAlignment=Enum.TextXAlignment.Left
        Core:StartWorker("UI.TradeStatus",function(isAlive)
            while isAlive()do
                local message="Desativado"
                if autoTradeActive then
                    if not TradeData.SelectedPlayer then message="Escolha o jogador para a troca."
                    elseif TradeData.SelectedPlayer.Parent~=Players then message="O jogador selecionado saiu do servidor."
                    elseif not TradeData.SelectedPet then message="Escolha o tipo de pet para a troca."
                    else
                        local folder=player:FindFirstChild("petsFolder");local count=0
                        if folder then for _,tier in ipairs(folder:GetChildren())do for _,pet in ipairs(tier:GetChildren())do if pet.Name==TradeData.SelectedPet then count+=1 end end end end
                        local events=ReplicatedStorage:FindFirstChild("rEvents")
                        local remote=events and events:FindFirstChild("tradingEvent")
                        message=not folder and "Aguardando inventário..."or(not remote and "Evento de troca indisponível."or(count==0 and "Sem cópias desse pet no inventário."or tradeRequestState))
                    end
                end
                status.Text="Status: "..message;task.wait(1)
            end
        end)
    end)()

    CriarSecaoTitulo("💰 Venda automática:", 9)
    local sellPetNames, sellAuraNames, sellAuraLabels = {}, {}, {}
    local sellActive, sentPetsTotal, sentAurasTotal, preferAuraNext = false, 0, 0, false
    local function selectedCount(selection)
        local count = 0
        for _, selected in pairs(selection) do
            if selected then count += 1 end
        end
        return count
    end
    local btnChooseSellPets = Instance.new("TextButton", petScroll)
    btnChooseSellPets.LayoutOrder = 10
    btnChooseSellPets.Size = UDim2.new(1, -6, 0, 28)
    btnChooseSellPets.BackgroundColor3 = Color3.fromRGB(33, 44, 59)
    btnChooseSellPets.Text = "Escolher pets p/ vender: 0"
    btnChooseSellPets.TextColor3 = Color3.fromRGB(220, 220, 220)
    btnChooseSellPets.Font = Enum.Font.GothamBold
    btnChooseSellPets.TextSize = 11
    Instance.new("UICorner", btnChooseSellPets).CornerRadius = UDim.new(0, 4)
    local btnChooseSellAuras = Instance.new("TextButton", petScroll)
    btnChooseSellAuras.LayoutOrder = 11
    btnChooseSellAuras.Size = UDim2.new(1, -6, 0, 28)
    btnChooseSellAuras.BackgroundColor3 = Color3.fromRGB(33, 44, 59)
    btnChooseSellAuras.Text = "Escolher auras p/ vender: 0"
    btnChooseSellAuras.TextColor3 = Color3.fromRGB(220, 220, 220)
    btnChooseSellAuras.Font = Enum.Font.GothamBold
    btnChooseSellAuras.TextSize = 11
    Instance.new("UICorner", btnChooseSellAuras).CornerRadius = UDim.new(0, 4)
    local btnAutoSell = Instance.new("TextButton", petScroll)
    btnAutoSell.LayoutOrder = 12
    btnAutoSell.Size = UDim2.new(1, -6, 0, 28)
    btnAutoSell.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
    btnAutoSell.Text = "Auto vender: OFF 🔴"
    btnAutoSell.TextColor3 = Color3.new(1, 1, 1)
    btnAutoSell.Font = Enum.Font.GothamBold
    btnAutoSell.TextSize = 11
    Instance.new("UICorner", btnAutoSell).CornerRadius = UDim.new(0, 4)
    local sellStatus = Instance.new("TextLabel", petScroll)
    sellStatus.LayoutOrder = 0
    sellStatus.Size = UDim2.new(1, -6, 0, 48)
    sellStatus.BackgroundColor3 = Color3.fromRGB(25, 27, 34)
    sellStatus.BackgroundTransparency = 0
    sellStatus.Font = Enum.Font.Gotham
    sellStatus.TextSize = 12
    sellStatus.TextWrapped = true
    sellStatus.TextXAlignment = Enum.TextXAlignment.Left
    sellStatus.TextYAlignment = Enum.TextYAlignment.Center
    sellStatus.TextColor3 = Color3.fromRGB(190, 195, 205)
    sellStatus.Text = "Status: aguardando seleção de pets e/ou auras."
    Instance.new("UICorner", sellStatus).CornerRadius = UDim.new(0, 8)
    local sellStatusPadding = Instance.new("UIPadding", sellStatus)
    sellStatusPadding.PaddingLeft = UDim.new(0, 10)
    sellStatusPadding.PaddingRight = UDim.new(0, 10)
    local function setSellStatus(message)
        sellStatus.Text = "Status: " .. message
    end
    local function paintAutoSell()
        btnChooseSellPets.Text = "Escolher pets p/ vender: " .. selectedCount(sellPetNames)
        btnChooseSellAuras.Text = "Escolher auras p/ vender: " .. selectedCount(sellAuraNames)
        btnAutoSell.Text = "Auto vender: " .. (sellActive and "ON 🟢" or "OFF 🔴")
        btnAutoSell.BackgroundColor3 = sellActive
            and Color3.fromRGB(40, 160, 40)
            or Color3.fromRGB(180, 30, 30)
    end
    local function getAuraRanks()
        local found = {}
        local folder = player:FindFirstChild("powerUpsFolder")
        if folder then
            for _, rankFolder in ipairs(folder:GetChildren()) do
                if rankFolder:IsA("Folder") then found[rankFolder.Name] = true end
            end
        end
        for key, label in pairs(sellAuraLabels) do
            if sellAuraNames[key] and label.rank then found[label.rank] = true end
        end
        local ranks = {}
        for rank in pairs(found) do table.insert(ranks, rank) end
        local order = {Basic = 1, Advanced = 2, Rare = 3, Epic = 4, Legendary = 5, Unique = 6}
        table.sort(ranks, function(a, b)
            local orderA, orderB = order[a] or 99, order[b] or 99
            if orderA == orderB then return a:lower() < b:lower() end
            return orderA < orderB
        end)
        return ranks
    end
    local function isAuraEvolved(aura)
        local marker = aura:FindFirstChild("evolved", true)
        if marker and marker:IsA("BoolValue") then return marker.Value end
        local evolvedPercent = tonumber(aura:GetAttribute("EvolvedMomentumGainPercent"))
        local perks = aura:FindFirstChild("perksFolder", true)
        local currentPercent = perks and perks:FindFirstChild("momentumGainPercent")
        if currentPercent and currentPercent:IsA("ValueBase") and evolvedPercent then
            return (tonumber(currentPercent.Value) or 0) >= evolvedPercent
        end
        return false
    end
    local function getAuraOptions(rank)
        local grouped, seen = {}, {}
        local folder = player:FindFirstChild("powerUpsFolder")
        local rankFolder = folder and folder:FindFirstChild(rank)
        if rankFolder then
            for _, aura in ipairs(rankFolder:GetChildren()) do
                local evolved = isAuraEvolved(aura)
                local variant = evolved and "Evoluída" or "Normal"
                local key = rank .. "|" .. aura.Name .. "|" .. (evolved and "evolved" or "normal")
                local displayName = aura.Name .. " (" .. variant .. ")"
                sellAuraLabels[key] = {
                    rank = rank,
                    name = displayName,
                    auraName = aura.Name,
                    evolved = evolved
                }
                seen[key] = true
                local entry = grouped[key]
                if not entry then
                    entry = {Text = displayName, Value = key, Aura = aura, AuraName = aura.Name, Count = 0}
                    grouped[key] = entry
                end
                entry.Count += 1
            end
        end
        local options = {}
        for _, entry in pairs(grouped) do table.insert(options, entry) end
        for key, label in pairs(sellAuraLabels) do
            if sellAuraNames[key] and label.rank == rank and not seen[key] then
                table.insert(options, {Text = label.name, Value = key, AuraName = label.auraName, Count = 0})
            end
        end
        table.sort(options, function(a, b) return a.Text:lower() < b.Text:lower() end)
        return options
    end
    local openAuraRanks
    local function openAuraOptions(rank)
        local options = getAuraOptions(rank)
        AbrirMenuSelecao("Selecione auras: " .. rank, options, function(value)
            local key = tostring(value)
            if sellAuraNames[key] then
                sellAuraNames[key] = nil
                sellAuraLabels[key] = nil
            else
                sellAuraNames[key] = true
            end
            paintAutoSell()
            setSellStatus("Selecionados: " .. selectedCount(sellPetNames) .. " pets e " .. selectedCount(sellAuraNames) .. " auras.")
        end, sellAuraNames, openAuraRanks)
    end
    openAuraRanks = function()
        local options = {}
        for _, rank in ipairs(getAuraRanks()) do
            table.insert(options, {Text = rank, Value = rank})
        end
        AbrirMenuSelecao("Escolha o rank", options, function(rank)
            openAuraOptions(tostring(rank))
        end)
    end
    local function sellBatch()
        local events = ReplicatedStorage:FindFirstChild("rEvents")
        local remote = events and events:FindFirstChild("sellPetEvent")
        if not remote then return 0, 0, 0, 0, false, "Evento de venda indisponível; tentando novamente..." end
        local batch, petQueue, auraQueue = {}, {}, {}
        local petsTotal, aurasTotal = 0, 0
        local function queue(kind, item)
            local target = kind == "Pet" and petQueue or auraQueue
            if #target < 10 then table.insert(target, item) end
        end
        local petsFolder = player:FindFirstChild("petsFolder")
        if petsFolder then
            for _, tier in ipairs(petsFolder:GetChildren()) do
                if tier:IsA("Folder") then
                    for _, pet in ipairs(tier:GetChildren()) do
                        if sellPetNames[pet.Name] then
                            petsTotal += 1
                            queue("Pet", pet)
                        end
                    end
                end
            end
        end
        local aurasFolder = player:FindFirstChild("powerUpsFolder")
        if aurasFolder then
            for _, rankFolder in ipairs(aurasFolder:GetChildren()) do
                if rankFolder:IsA("Folder") then
                    for _, aura in ipairs(rankFolder:GetChildren()) do
                        local key = rankFolder.Name .. "|" .. aura.Name .. "|" .. (isAuraEvolved(aura) and "evolved" or "normal")
                        if sellAuraNames[key] then
                            aurasTotal += 1
                            queue("Aura", aura)
                        end
                    end
                end
            end
        end
        local petIndex, auraIndex = 1, 1
        local useAura = preferAuraNext
        while #batch < 10 and (petQueue[petIndex] or auraQueue[auraIndex]) do
            if useAura and auraQueue[auraIndex] then
                table.insert(batch, {kind = "Aura", item = auraQueue[auraIndex]})
                auraIndex += 1
            elseif petQueue[petIndex] then
                table.insert(batch, {kind = "Pet", item = petQueue[petIndex]})
                petIndex += 1
            elseif auraQueue[auraIndex] then
                table.insert(batch, {kind = "Aura", item = auraQueue[auraIndex]})
                auraIndex += 1
            end
            useAura = not useAura
        end
        preferAuraNext = useAura
        local sentPets, sentAuras = 0, 0
        for _, entry in ipairs(batch) do
            if entry.item.Parent then
                local ok, err = pcall(function()
                    remote:FireServer("sellPet", entry.item)
                end)
                if ok then
                    if entry.kind == "Pet" then
                        sentPets += 1
                    else
                        sentAuras += 1
                    end
                else
                    warn("[ARASAKA][PETS][AUTOSELL] Falha ao solicitar venda de " .. entry.kind .. ":", err)
                end
            end
        end
        sentPetsTotal += sentPets
        sentAurasTotal += sentAuras
        return sentPets, sentAuras, petsTotal, aurasTotal, true
    end
    btnChooseSellPets.Activated:Connect(function()
        playClickSound()
        local names = GetUserPetsList()
        local seen = {}
        for _, name in ipairs(names) do seen[name] = true end
        for name, selected in pairs(sellPetNames) do
            if selected and not seen[name] then
                table.insert(names, name)
                seen[name] = true
            end
        end
        table.sort(names)
        if #names == 0 then
            setSellStatus("nenhum pet encontrado no inventário.")
            return
        end
        local options = {}
        for _, name in ipairs(names) do
            table.insert(options, {Text = name, Value = name})
        end
        AbrirMenuSelecao("Selecione pets para vender", options, function(value)
            local name = tostring(value)
            if sellPetNames[name] then sellPetNames[name] = nil else sellPetNames[name] = true end
            paintAutoSell()
            setSellStatus("Selecionados: " .. selectedCount(sellPetNames) .. " pets e " .. selectedCount(sellAuraNames) .. " auras.")
        end, sellPetNames)
    end)
    btnChooseSellAuras.Activated:Connect(function()
        playClickSound()
        openAuraRanks()
    end)
    btnAutoSell.Activated:Connect(function()
        playClickSound()
        if not sellActive and selectedCount(sellPetNames) + selectedCount(sellAuraNames) == 0 then
            setSellStatus("escolha pelo menos um pet ou uma aura antes de ativar.")
            return
        end
        sellActive = not sellActive
        paintAutoSell()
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
    petsOk, petsErr = Core:StartModule("Pets")
    if not petsOk then warn("[ARASAKA][MODULE:Pets] Falha:", petsErr) end

__ARASAKA_CHAIN("visual.lua")
