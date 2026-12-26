                                local ok, err = pcall(function()
                                    firesignal(button.Activated)
                                end)
                                if not ok then
                                    natalShopStatus.Text = "Status: falha ao acionar a compra de " .. itemName .. "."
                                    warn("[ARASAKA NATAL SHOP]", err)
                                else
                                    local confirmed = false
                                    local deadline = os.clock() + 1.5
                                    while Core:IsAlive() and natalShop.Enabled and natalShop.Generation == generation and os.clock() < deadline do
                                        task.wait(0.1)
                                        local currentOwned = tonumber(player:GetAttribute(ownedAttribute)) or beforeOwned
                                        local currentCurrency = currency and tonumber(currency.Value)
                                        local currentLabel = buttonLabel and string.upper(tostring(buttonLabel.Text or "")) or ""
                                        local stockChanged = string.find(currentLabel, "OUT OF STOCK", 1, true) ~= nil
                                        local ownedChanged = currentOwned > beforeOwned
                                        local currencySpent = beforeCurrency and currentCurrency and currentCurrency < beforeCurrency - 1
                                        if stockChanged or ownedChanged or currencySpent then
                                            confirmed = true
                                            break
                                        end
                                    end
                                    if confirmed then
                                        natalShopStatus.Text = "Status: compra confirmada — " .. itemName .. "."
                                    else
                                        natalShopStatus.Text = "Status: compra não confirmada — confira estoque e Candy Canes."
                                    end
                                    if natalShop.RenderItems then natalShop.RenderItems() end
                                end
                            end
                        end
                    end
                end
                if not hasSelection then natalShopStatus.Text = "Status: marque os itens que deseja comprar." end
                task.wait(1.5)
            end
        end)
    end

    btnNatalShopOpen.Activated:Connect(function()
        playClickSound()
        openNatalShopModal()
    end)
    btnNatalShopToggle.Activated:Connect(function()
        playClickSound()
        setNatalShopEnabled(not natalShop.Enabled)
    end)
    scanNatalShopCatalog()
    updateNatalShopControls()
-- ARASAKA_NATAL_AUTOSHOP_END

    local autoFarmActive, autoRepsActive, autoUnifiedFarmActive, travarLocalActive = false, false, false, false
    local btnNatalCorridorTest = CriarBotaoFarmScroll(natalScroll, "AUTO BOSS CORREDOR // TESTE", 9)
    local natalCorridorTestStatus = Instance.new("TextLabel", natalScroll)
    natalCorridorTestStatus.Name = "NatalCorridorTestStatus"; natalCorridorTestStatus.LayoutOrder = 10
    natalCorridorTestStatus.Size = UDim2.new(1, -6, 0, 30); natalCorridorTestStatus.BackgroundTransparency = 1
    natalCorridorTestStatus.Text = "Teste separado: Gilded Gingerbread Wanderer."
    natalCorridorTestStatus.TextColor3 = Color3.fromRGB(170, 170, 178); natalCorridorTestStatus.Font = Enum.Font.Gotham
    natalCorridorTestStatus.TextSize = 11; natalCorridorTestStatus.TextWrapped = true
    natalCorridorTestStatus.TextXAlignment = Enum.TextXAlignment.Left
    local natalCorridorTestActive = false
    local natalCorridorTestGeneration = 0
    local natalCorridorSavedCharacter, natalCorridorSavedCFrame = nil, nil
    local natalCorridorCapturedFarm = false
    local function updateNatalCorridorTestButton()
        btnNatalCorridorTest.Text = natalCorridorTestActive and "AUTO BOSS CORREDOR // ON 🟢" or "AUTO BOSS CORREDOR // TESTE: OFF 🔴"
        btnNatalCorridorTest.BackgroundColor3 = natalCorridorTestActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
    end
    updateNatalCorridorTestButton()

    local farmScrolls = {
        farmForcaScroll,
        farmRebirthScroll,
        farmBossScroll,
        natalScroll,
    }
    local function CriarBotaoFarmScroll(parent, texto, order)
        local btn = Utils.CreateTextButton(parent, {
            LayoutOrder = order,
            Size = UDim2.new(1, -6, 0, 32),
            BackgroundColor3 = Color3.fromRGB(14, 14, 14),
            BorderSizePixel = 0,
            Text = texto .. ": OFF 🔴",
            TextColor3 = Color3.fromRGB(205, 205, 205),
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            CornerRadius = UDim.new(0, 2),
        })
        local stroke = Instance.new("UIStroke", btn)
        stroke.Color = Color3.fromRGB(42, 42, 42)
        stroke.Thickness = 1
        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(35, 10, 10)}):Play()
            TweenService:Create(stroke, TweenInfo.new(0.12), {Color = Color3.fromRGB(215, 50, 50)}):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(14, 14, 14)}):Play()
            TweenService:Create(stroke, TweenInfo.new(0.12), {Color = Color3.fromRGB(42, 42, 42)}):Play()
        end)
        return btn
    end

    local btnNatalAutoBoss = CriarBotaoFarmScroll(natalScroll, "MATAR BOSSES DE NATAL ⚔️", 2)
    local btnNatalBossConfig = CriarBotaoFarmScroll(natalScroll, "ESCOLHER BOSS NATAL ⚙️", 3)
    local natalBossInfo = Instance.new("TextLabel", natalScroll)
    natalBossInfo.Name = "NatalBossInfo";natalBossInfo.LayoutOrder = 4
    natalBossInfo.Size = UDim2.new(1,-6,0,48);natalBossInfo.BackgroundTransparency = 1
    natalBossInfo.Text = "Derrote cada boss natalino, colete o baú correspondente e avance ao próximo."
    natalBossInfo.TextColor3 = Color3.fromRGB(170,170,178);natalBossInfo.Font = Enum.Font.Gotham
    natalBossInfo.TextSize = 11;natalBossInfo.TextWrapped = true
    natalBossInfo.TextXAlignment = Enum.TextXAlignment.Left;natalBossInfo.TextYAlignment = Enum.TextYAlignment.Center
-- ARASAKA_NATAL_AUTOSHOP_BEGIN
    local natalShop = { Enabled = false, Generation = 0, Items = {}, Order = {}, Selected = {}, NextAttempt = {}, ModalGui = nil, RenderItems = nil, ModalInfo = nil }
    local btnNatalShopOpen = CriarBotaoFarmScroll(natalScroll, "SHOP", 5)
    btnNatalShopOpen.Text = "SHOP // VER ITENS"
    local btnNatalShopToggle = CriarBotaoFarmScroll(natalScroll, "AUTO BUY", 6)
    local natalShopStatus = Instance.new("TextLabel", natalScroll)
    natalShopStatus.Name = "NatalShopStatus"; natalShopStatus.LayoutOrder = 7
    natalShopStatus.Size = UDim2.new(1, -6, 0, 30); natalShopStatus.BackgroundTransparency = 1
    natalShopStatus.Text = "Status: carregando loja de Natal."
    natalShopStatus.TextColor3 = Color3.fromRGB(170, 170, 178); natalShopStatus.Font = Enum.Font.Gotham
    natalShopStatus.TextSize = 11; natalShopStatus.TextWrapped = true
    natalShopStatus.TextXAlignment = Enum.TextXAlignment.Left
    local natalShopSelectionInfo = Instance.new("TextLabel", natalScroll)
    natalShopSelectionInfo.Name = "NatalShopSelectionInfo"; natalShopSelectionInfo.LayoutOrder = 8
    natalShopSelectionInfo.Size = UDim2.new(1, -6, 0, 24); natalShopSelectionInfo.BackgroundTransparency = 1
    natalShopSelectionInfo.Text = "Selecionados: 0 // escolha pelo botão SHOP"
    natalShopSelectionInfo.TextColor3 = Color3.fromRGB(205, 205, 205); natalShopSelectionInfo.Font = Enum.Font.GothamBold
    natalShopSelectionInfo.TextSize = 11; natalShopSelectionInfo.TextXAlignment = Enum.TextXAlignment.Left

    local function getNatalShopRows()
        local playerGui = player:FindFirstChild("PlayerGui") or player:FindFirstChildOfClass("PlayerGui")
        local shopGui = playerGui and playerGui:FindFirstChild("christmasShopGui")
        local upgrades = shopGui and shopGui:FindFirstChild("Upgrades")
        return upgrades and upgrades:FindFirstChild("Rows")
    end

    local function getNatalShopCard(itemId)
        local rows = getNatalShopRows()
        return rows and rows:FindFirstChild(itemId)
    end

    local function selectedNatalShopCount()
        local count = 0
        for _, itemId in ipairs(natalShop.Order) do
            if natalShop.Selected[itemId] then count += 1 end
        end
        return count
    end

    local function updateNatalShopControls()
        local count = selectedNatalShopCount()
        natalShopSelectionInfo.Text = "Selecionados: " .. tostring(count) .. " // escolha pelo botão SHOP"
        if natalShop.ModalInfo then
            natalShop.ModalInfo.Text = tostring(count) .. " item(ns) selecionado(s)."
        end
        if natalShop.Enabled then
            btnNatalShopToggle.Text = "AUTO BUY: ON 🟢"
            btnNatalShopToggle.BackgroundColor3 = Color3.fromRGB(40, 160, 40)
            btnNatalShopToggle.Active = true
        elseif count > 0 then
            btnNatalShopToggle.Text = "AUTO BUY: OFF 🔴"
            btnNatalShopToggle.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
            btnNatalShopToggle.Active = true
        else
            btnNatalShopToggle.Text = "AUTO BUY: ESCOLHA ITENS"
            btnNatalShopToggle.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
            btnNatalShopToggle.Active = false
        end
    end

    local function scanNatalShopCatalog()
        local rows = getNatalShopRows()
        if not rows then
            natalShopStatus.Text = "Status: loja de Natal não carregada; abra a loja e tente novamente."
            return 0
        end
        local found = {}
        for _, card in ipairs(rows:GetChildren()) do
            if card:IsA("Frame") then
                local title = card:FindFirstChild("Title", true)
                local description = card:FindFirstChild("Description", true)
                local icon = card:FindFirstChild("Icon", true)
                local amount = card:FindFirstChild("Amount", true)
                local buyButton = card:FindFirstChild("UpgradeButton", true)
                local itemId = tostring(card.Name or "")
                if title and title:IsA("TextLabel") and buyButton and itemId ~= "" and string.match(itemId, "^[%w]+$") then
                    table.insert(found, {
                        id = itemId,
                        name = tostring(title.Text or itemId),
                        description = tostring(description and description.Text or "Sem descrição disponível."),
                        image = icon and (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) and tostring(icon.Image or "") or "",
                        cost = tostring(amount and amount.Text or ""),
                        order = card.LayoutOrder or 0,
                    })
                end
            end
        end
        table.sort(found, function(a, b)
            if a.order == b.order then return a.id < b.id end
            return a.order < b.order
        end)
        natalShop.Items, natalShop.Order = {}, {}
        for _, item in ipairs(found) do
            natalShop.Items[item.id] = item
            table.insert(natalShop.Order, item.id)
            if natalShop.Selected[item.id] == nil then natalShop.Selected[item.id] = false end
        end
        updateNatalShopControls()
        if natalShop.RenderItems then natalShop.RenderItems() end
        natalShopStatus.Text = "Status: " .. tostring(#natalShop.Order) .. " itens encontrados na loja de Natal."
        return #natalShop.Order
    end

    local function itemStockText(itemId)
        local card = getNatalShopCard(itemId)
        local button = card and card:FindFirstChild("UpgradeButton", true)
        local label = button and button:FindFirstChild("ButtonLabel", true)
        local overlay = card and card:FindFirstChild("StockOverlay", true)
        local buttonText = string.upper(tostring(label and label.Text or ""))
        if not card then return "AGUARDANDO LOJA", false end
        if string.find(buttonText, "OUT OF STOCK", 1, true) or (overlay and overlay.Visible) then return "SEM ESTOQUE", false end
        if string.find(buttonText, "BUY", 1, true) then return "DISPONÍVEL", true end
        return buttonText ~= "" and buttonText or "INDISPONÍVEL", false
    end

    local function closeNatalShopModal()
        natalShop.RenderItems = nil
        natalShop.ModalInfo = nil
        if natalShop.ModalGui then pcall(function() natalShop.ModalGui:Destroy() end) end
        natalShop.ModalGui = nil
    end

    local function openNatalShopModal()
        scanNatalShopCatalog()
        local playerGui = player:FindFirstChild("PlayerGui") or player:FindFirstChildOfClass("PlayerGui")
        if not playerGui then
            natalShopStatus.Text = "Status: interface do jogador indisponível."
            return
        end
        local old = playerGui:FindFirstChild("ArasakaNatalShopModal")
        if old then pcall(function() old:Destroy() end) end
        local modalGui = Instance.new("ScreenGui")
        modalGui.Name = "ArasakaNatalShopModal"; modalGui.IgnoreGuiInset = true
        modalGui.ResetOnSpawn = false; modalGui.DisplayOrder = 1000
        modalGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; modalGui.Parent = playerGui
        natalShop.ModalGui = modalGui

        local dim = Instance.new("Frame", modalGui)
        dim.Name = "Dim"; dim.Size = UDim2.fromScale(1, 1); dim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        dim.BackgroundTransparency = 0.42; dim.BorderSizePixel = 0; dim.Active = true; dim.ZIndex = 20
        local panel = Instance.new("Frame", dim)
        panel.Name = "Panel"; panel.AnchorPoint = Vector2.new(0.5, 0.5); panel.Position = UDim2.fromScale(0.5, 0.5)
        panel.Size = UDim2.new(0.72, 0, 0.76, 0); panel.BackgroundColor3 = Color3.fromRGB(7, 7, 8)
        panel.BorderSizePixel = 0; panel.ZIndex = 21
        local sizeConstraint = Instance.new("UISizeConstraint", panel)
        sizeConstraint.MinSize = Vector2.new(340, 360); sizeConstraint.MaxSize = Vector2.new(620, 590)
        Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 8)
        local panelStroke = Instance.new("UIStroke", panel)
        panelStroke.Color = Color3.fromRGB(205, 31, 42); panelStroke.Thickness = 1.5

        local title = Instance.new("TextLabel", panel)
        title.Name = "Title"; title.Position = UDim2.new(0, 16, 0, 10); title.Size = UDim2.new(1, -72, 0, 26)
        title.BackgroundTransparency = 1; title.Text = "ARASAKA // SHOP NATAL"
        title.TextColor3 = Color3.fromRGB(245, 245, 248); title.Font = Enum.Font.GothamBlack
        title.TextSize = 14; title.TextXAlignment = Enum.TextXAlignment.Left; title.ZIndex = 22
        local close = Instance.new("TextButton", panel)
        close.Name = "Close"; close.Position = UDim2.new(1, -42, 0, 8); close.Size = UDim2.new(0, 30, 0, 28)
        close.BackgroundColor3 = Color3.fromRGB(35, 15, 17); close.BorderSizePixel = 0; close.Text = "X"
        close.TextColor3 = Color3.fromRGB(235, 80, 85); close.Font = Enum.Font.GothamBlack
        close.TextSize = 12; close.ZIndex = 22; Instance.new("UICorner", close).CornerRadius = UDim.new(0, 5)
        close.Activated:Connect(closeNatalShopModal)

        local list = Instance.new("ScrollingFrame", panel)
        list.Name = "Items"; list.Position = UDim2.new(0, 12, 0, 48); list.Size = UDim2.new(1, -24, 1, -132)
        list.BackgroundTransparency = 1; list.BorderSizePixel = 0; list.ScrollBarThickness = 4
        list.ScrollBarImageColor3 = Color3.fromRGB(180, 35, 45); list.CanvasSize = UDim2.new(0, 0, 0, 0)
        list.ScrollingDirection = Enum.ScrollingDirection.Y; list.ZIndex = 22
        local layout = Instance.new("UIListLayout", list)
        layout.Padding = UDim.new(0, 7); layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            list.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)
        end)
        local listPadding = Instance.new("UIPadding", list)
        listPadding.PaddingLeft = UDim.new(0, 2); listPadding.PaddingRight = UDim.new(0, 5)
        local info = Instance.new("TextLabel", panel)
        info.Name = "SelectionInfo"; info.Position = UDim2.new(0, 16, 1, -75); info.Size = UDim2.new(1, -32, 0, 20)
        info.BackgroundTransparency = 1; info.TextColor3 = Color3.fromRGB(180, 180, 188)
        info.Font = Enum.Font.Gotham; info.TextSize = 10; info.TextXAlignment = Enum.TextXAlignment.Left; info.ZIndex = 22
        natalShop.ModalInfo = info

        local function makeFooterButton(textValue, xScale, widthScale, color)
            local button = Instance.new("TextButton", panel)
            button.Size = UDim2.new(widthScale, -18, 0, 32); button.Position = UDim2.new(xScale, xScale == 0 and 12 or 6, 1, -44)
            button.BackgroundColor3 = color; button.BorderSizePixel = 0; button.Text = textValue
            button.TextColor3 = Color3.fromRGB(245, 245, 245); button.Font = Enum.Font.GothamBold
            button.TextSize = 10; button.ZIndex = 22; Instance.new("UICorner", button).CornerRadius = UDim.new(0, 5)
            return button
        end
        local refresh = makeFooterButton("ATUALIZAR ITENS", 0, 0.5, Color3.fromRGB(55, 18, 21))
        local done = makeFooterButton("FECHAR // DEPOIS ATIVE AUTO BUY", 0.5, 0.5, Color3.fromRGB(145, 25, 35))
        refresh.Activated:Connect(function()
            playClickSound()
            scanNatalShopCatalog()
        end)
        done.Activated:Connect(function()
            playClickSound()
            closeNatalShopModal()
        end)

        local function renderItems()
            for _, child in ipairs(list:GetChildren()) do
                if child:IsA("GuiObject") and child ~= layout and child ~= listPadding then
                    child:Destroy()
                end
            end
            for index, itemId in ipairs(natalShop.Order) do
                local capturedId = itemId
                local item = natalShop.Items[capturedId]
                local selected = natalShop.Selected[capturedId] == true
                local stockText, available = itemStockText(capturedId)
                local row = Instance.new("TextButton", list)
                row.Name = "Item_" .. capturedId; row.LayoutOrder = index
                row.Size = UDim2.new(1, -8, 0, 96); row.BackgroundColor3 = selected and Color3.fromRGB(18, 49, 25) or Color3.fromRGB(16, 16, 18)
                row.BorderSizePixel = 0; row.Text = ""; row.AutoButtonColor = false; row.ZIndex = 23
                Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
                local outline = Instance.new("UIStroke", row)
                outline.Color = selected and Color3.fromRGB(55, 175, 70) or Color3.fromRGB(55, 55, 60)
                outline.Thickness = selected and 1.5 or 1
                local image = Instance.new("ImageLabel", row)
                image.Name = "ItemImage"; image.Position = UDim2.new(0, 8, 0, 8); image.Size = UDim2.new(0, 70, 0, 70)
                image.BackgroundColor3 = Color3.fromRGB(25, 25, 28); image.BorderSizePixel = 0
                image.Image = item.image or ""; image.ScaleType = Enum.ScaleType.Fit; image.ZIndex = 24
                Instance.new("UICorner", image).CornerRadius = UDim.new(0, 5)
                local name = Instance.new("TextLabel", row)
                name.Name = "ItemName"; name.Position = UDim2.new(0, 88, 0, 5); name.Size = UDim2.new(1, -172, 0, 23)
                name.BackgroundTransparency = 1; name.Text = item.name or capturedId
                name.TextColor3 = Color3.fromRGB(245, 245, 248); name.Font = Enum.Font.GothamBold
                name.TextSize = 16; name.TextXAlignment = Enum.TextXAlignment.Left; name.TextTruncate = Enum.TextTruncate.AtEnd; name.ZIndex = 24
                local description = Instance.new("TextLabel", row)
                description.Name = "Description"; description.Position = UDim2.new(0, 88, 0, 30); description.Size = UDim2.new(1, -100, 0, 36)
                description.BackgroundTransparency = 1; description.Text = item.description or "Sem descrição disponível."
                description.TextColor3 = Color3.fromRGB(183, 183, 190); description.Font = Enum.Font.Gotham
                description.TextSize = 13; description.TextWrapped = true; description.TextXAlignment = Enum.TextXAlignment.Left
                description.TextYAlignment = Enum.TextYAlignment.Top; description.ZIndex = 24
                local details = Instance.new("TextLabel", row)
                details.Name = "CostAndStock"; details.Position = UDim2.new(0, 88, 0, 70); details.Size = UDim2.new(1, -100, 0, 17)
                details.BackgroundTransparency = 1; details.Text = "Custo: " .. ((item.cost and item.cost ~= "") and item.cost or "—") .. "   //   " .. stockText
                details.TextColor3 = available and Color3.fromRGB(105, 215, 120) or Color3.fromRGB(225, 105, 105)
                details.Font = Enum.Font.GothamBold; details.TextSize = 9; details.TextXAlignment = Enum.TextXAlignment.Left; details.ZIndex = 24
                local badge = Instance.new("TextLabel", row)
                badge.Name = "Selection"; badge.Position = UDim2.new(1, -78, 0, 6); badge.Size = UDim2.new(0, 70, 0, 17)
                badge.BackgroundTransparency = 1; badge.Text = selected and "MARCADO" or "ESCOLHER"
                badge.TextColor3 = selected and Color3.fromRGB(95, 220, 115) or Color3.fromRGB(170, 170, 178)
                badge.Font = Enum.Font.GothamBold; badge.TextSize = 8; badge.TextXAlignment = Enum.TextXAlignment.Right; badge.ZIndex = 24
                row.Activated:Connect(function()
                    playClickSound()
                    natalShop.Selected[capturedId] = not natalShop.Selected[capturedId]
                    updateNatalShopControls()
                    renderItems()
                end)
            end
            updateNatalShopControls()
        end
        natalShop.RenderItems = renderItems
        renderItems()
    end

    local function getNatalShopCurrency()
        local currencies = player:FindFirstChild("GymCurrencies")
        return currencies and currencies:FindFirstChild("CandyCanes")
    end

    local function setNatalShopEnabled(enabled)
        if enabled and selectedNatalShopCount() == 0 then
            natalShopStatus.Text = "Status: abra SHOP e marque os itens que deseja comprar."
            updateNatalShopControls()
            return
        end
        natalShop.Generation += 1
        local generation = natalShop.Generation
        natalShop.Enabled = enabled == true
        updateNatalShopControls()
        if not natalShop.Enabled then
            natalShopStatus.Text = "Status: Auto Buy natalino desativado."
            return
        end
        if #natalShop.Order == 0 then scanNatalShopCatalog() end
        task.spawn(function()
            while Core:IsAlive() and natalShop.Enabled and natalShop.Generation == generation do
                local hasSelection = false
                for _, itemId in ipairs(natalShop.Order) do
                    if not (Core:IsAlive() and natalShop.Enabled and natalShop.Generation == generation) then break end
                    if natalShop.Selected[itemId] then
                        hasSelection = true
                        local now = os.clock()
                        if now >= (natalShop.NextAttempt[itemId] or 0) then
                            local item = natalShop.Items[itemId]
                            local itemName = type(item) == "table" and item.name or itemId
                            local card = getNatalShopCard(itemId)
                            local button = card and card:FindFirstChild("UpgradeButton", true)
                            local buttonLabel = button and button:FindFirstChild("ButtonLabel", true)
                            local stockOverlay = card and card:FindFirstChild("StockOverlay", true)
                            local buttonText = string.upper(tostring(buttonLabel and buttonLabel.Text or ""))
                            local currentMap = player:FindFirstChild("currentMap")
                            if not card or not button or not buttonLabel then
                                natalShopStatus.Text = "Status: aguardando a loja de Natal carregar."
                            elseif not currentMap or currentMap.Value ~= "ChristmasGym" then
                                natalShopStatus.Text = "Status: entre na ChristmasGym para comprar os itens."
                            elseif string.find(buttonText, "OUT OF STOCK", 1, true) or (stockOverlay and stockOverlay.Visible) then
                                natalShopStatus.Text = "Status: aguardando estoque de " .. itemName .. "."
                            elseif not string.find(buttonText, "BUY", 1, true) then
                                natalShopStatus.Text = "Status: item indisponível — " .. itemName .. "."
                            elseif type(firesignal) ~= "function" then
                                natalShopStatus.Text = "Status: o executor não disponibilizou o acionamento da loja."
                            else
                                local currency = getNatalShopCurrency()
                                local beforeCurrency = currency and tonumber(currency.Value)
                                local ownedAttribute = "ChristmasShop_" .. itemId
                                local beforeOwned = tonumber(player:GetAttribute(ownedAttribute)) or 0
                                natalShop.NextAttempt[itemId] = now + 10
                                natalShopStatus.Text = "Status: comprando " .. itemName .. "."
                                local ok, err = pcall(function()
                                    firesignal(button.Activated)
                                end)
                                if not ok then
                                    natalShopStatus.Text = "Status: falha ao acionar a compra de " .. itemName .. "."
                                    warn("[ARASAKA NATAL SHOP]", err)
                                else
                                    local confirmed = false
                                    local deadline = os.clock() + 1.5
                                    while Core:IsAlive() and natalShop.Enabled and natalShop.Generation == generation and os.clock() < deadline do
                                        task.wait(0.1)
                                        local currentOwned = tonumber(player:GetAttribute(ownedAttribute)) or beforeOwned
                                        local currentCurrency = currency and tonumber(currency.Value)
                                        local currentLabel = buttonLabel and string.upper(tostring(buttonLabel.Text or "")) or ""
                                        local stockChanged = string.find(currentLabel, "OUT OF STOCK", 1, true) ~= nil
                                        local ownedChanged = currentOwned > beforeOwned
                                        local currencySpent = beforeCurrency and currentCurrency and currentCurrency < beforeCurrency - 1
                                        if stockChanged or ownedChanged or currencySpent then
                                            confirmed = true
                                            break
                                        end
                                    end
                                    if confirmed then
                                        natalShopStatus.Text = "Status: compra confirmada — " .. itemName .. "."
                                    else
                                        natalShopStatus.Text = "Status: compra não confirmada — confira estoque e Candy Canes."
                                    end
                                    if natalShop.RenderItems then natalShop.RenderItems() end
                                end
                            end
                        end
                    end
                end
                if not hasSelection then natalShopStatus.Text = "Status: marque os itens que deseja comprar." end
                task.wait(1.5)
            end
        end)
    end

    btnNatalShopOpen.Activated:Connect(function()
        playClickSound()
        openNatalShopModal()
    end)
    btnNatalShopToggle.Activated:Connect(function()
        playClickSound()
        setNatalShopEnabled(not natalShop.Enabled)
    end)
    scanNatalShopCatalog()
    updateNatalShopControls()
-- ARASAKA_NATAL_AUTOSHOP_END

    -- ARASAKA_CHRISTMAS_PASS_BEGIN
    do
        local passSection = Instance.new("TextLabel", natalScroll)
        passSection.Name = "ChristmasPassSection"
        passSection.LayoutOrder = 20
        passSection.Size = UDim2.new(1, -6, 0, 26)
        passSection.BackgroundTransparency = 1
        passSection.Text = "PASSE NATAL"
        passSection.TextColor3 = Color3.fromRGB(205, 205, 205)
        passSection.Font = Enum.Font.GothamBold
        passSection.TextSize = 12
        passSection.TextXAlignment = Enum.TextXAlignment.Left

        local passRemote = ReplicatedStorage:WaitForChild("rEvents"):WaitForChild("christmasPassRemote")
        local passEnabled = {Prestige = false, Missions = false, Rewards = false}
        local passBusy = false
        local passNextRequest = 0
        local passRetryAfter = {}

        local function setPassButton(button, enabled)
            button.Text = button:GetAttribute("PassLabel") .. (enabled and ": ON 🟢" or ": OFF 🔴")
            button.BackgroundColor3 = enabled and Color3.fromRGB(40, 15, 15) or Color3.fromRGB(14, 14, 14)
        end

        local btnPassPrestige = CriarBotaoFarmScroll(natalScroll, "PRESTIGE AUTOMATICO", 21)
        local btnPassMissions = CriarBotaoFarmScroll(natalScroll, "MISSOES AUTOMATICAS", 22)
        local btnPassRewards = CriarBotaoFarmScroll(natalScroll, "COLETAR RECOMPENSAS", 23)
        btnPassPrestige:SetAttribute("PassLabel", "PRESTIGE AUTOMATICO")
        btnPassMissions:SetAttribute("PassLabel", "MISSOES AUTOMATICAS")
        btnPassRewards:SetAttribute("PassLabel", "COLETAR RECOMPENSAS")

        local function passInvoke(action, a, b)
            if passBusy then return nil end
            passBusy = true
            local now = os.clock()
            if now < passNextRequest then task.wait(passNextRequest - now) end
            local ok, result = pcall(function()
                if a ~= nil and b ~= nil then
                    return passRemote:InvokeServer(action, a, b)
                elseif a ~= nil then
                    return passRemote:InvokeServer(action, a)
                end
                return passRemote:InvokeServer(action)
            end)
            passBusy = false
            if ok and type(result) == "table" and tostring(result.Reason):lower() == "busy" then
                passNextRequest = os.clock() + 30
            else
                passNextRequest = os.clock() + 1
            end
            return ok and result or nil
        end

        local function passGetState()
            local result = passInvoke("GetState")
            if type(result) == "table" and result.Ok and type(result.State) == "table" then
                return result.State
            end
            return nil
        end

        local function passCollectMissions(state)
            for _, field in ipairs({"Daily", "Season"}) do
                local quests = state[field]
                if type(quests) == "table" then
                    for _, quest in pairs(quests) do
                        if type(quest) == "table" and quest.Category and quest.Key
                            and (quest.Progress or 0) >= (quest.Count or math.huge)
                            and not quest.Claimed then
                            local retryKey = tostring(quest.Category) .. "/" .. tostring(quest.Key)
                            local retryAt = passRetryAfter[retryKey] or 0
                            if os.clock() >= retryAt then
                                local result = passInvoke("ClaimQuest", quest.Category, quest.Key)
                                if type(result) == "table" and not result.Ok then
                                    passRetryAfter[retryKey] = os.clock() + 30
                                elseif type(result) == "table" and result.Ok then
                                    passRetryAfter[retryKey] = nil
                                end
                            end
                        end
                    end
                end
            end
        end

        local function passCollectRewards(state)
            for tier = 1, 25 do
                passInvoke("ClaimTier", "Free", tier)
                if state.Premium then
                    passInvoke("ClaimTier", "Premium", tier)
                end
            end
        end

        local function passPrestige(state)
            if (state.Prestige or 0) < 3 and (state.Exp or 0) >= 25000 then
                passInvoke("Prestige")
            end
        end

        local passButtons = {
            [btnPassPrestige] = "Prestige",
            [btnPassMissions] = "Missions",
            [btnPassRewards] = "Rewards",
        }

        for button, key in pairs(passButtons) do
            setPassButton(button, false)
            Core:TrackConnection("UI", button.Activated:Connect(function()
                playClickSound()
                if key == "Prestige" then
                    passEnabled.Prestige = not passEnabled.Prestige
                    setPassButton(button, passEnabled.Prestige)
                elseif key == "Missions" then
                    passEnabled.Missions = not passEnabled.Missions
                    setPassButton(button, passEnabled.Missions)
                else
                    passEnabled.Rewards = not passEnabled.Rewards
                    setPassButton(button, passEnabled.Rewards)
                end
            end))
        end

        Core:StartWorker("ChristmasPassAuto", function(isAlive)
            while isAlive() and Core:IsAlive() do
                if passEnabled.Prestige or passEnabled.Missions or passEnabled.Rewards then
                    local state = passGetState()
                    if state then
                        if passEnabled.Missions then passCollectMissions(state) end
                        if passEnabled.Rewards then passCollectRewards(state) end
                        if passEnabled.Prestige then passPrestige(state) end
                    end
                end
                task.wait(5)
            end
        end)

        Core:AddCleanup("ChristmasPassAuto", function()
            passEnabled.Prestige = false
            passEnabled.Missions = false
            passEnabled.Rewards = false
            Core:StopWorker("ChristmasPassAuto")
        end)
    end
    -- ARASAKA_CHRISTMAS_PASS_END

    local autoFarmActive, autoRepsActive, autoUnifiedFarmActive, travarLocalActive = false, false, false, false
    local btnNatalCorridorTest = CriarBotaoFarmScroll(natalScroll, "AUTO BOSS CORREDOR // TESTE", 9)
    local natalCorridorTestStatus = Instance.new("TextLabel", natalScroll)
    natalCorridorTestStatus.Name = "NatalCorridorTestStatus"; natalCorridorTestStatus.LayoutOrder = 10
    natalCorridorTestStatus.Size = UDim2.new(1, -6, 0, 30); natalCorridorTestStatus.BackgroundTransparency = 1
    natalCorridorTestStatus.Text = "Teste separado: Gilded Gingerbread Wanderer."
    natalCorridorTestStatus.TextColor3 = Color3.fromRGB(170, 170, 178); natalCorridorTestStatus.Font = Enum.Font.Gotham
    natalCorridorTestStatus.TextSize = 11; natalCorridorTestStatus.TextWrapped = true
    natalCorridorTestStatus.TextXAlignment = Enum.TextXAlignment.Left
    local natalCorridorTestActive = false
    local natalCorridorTestGeneration = 0
    local natalCorridorSavedCharacter, natalCorridorSavedCFrame = nil, nil
    local natalCorridorCapturedFarm = false
    local function updateNatalCorridorTestButton()
        btnNatalCorridorTest.Text = natalCorridorTestActive and "AUTO BOSS CORREDOR // ON 🟢" or "AUTO BOSS CORREDOR // TESTE: OFF 🔴"
        btnNatalCorridorTest.BackgroundColor3 = natalCorridorTestActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
    end
    updateNatalCorridorTestButton()

    local bossEventMode = "Normal"
    local bossRuntimeEpoch = 0
    local activeBossChestTargetName = nil
    local function updateNatalBossButton()
        local active=autoFarmActive and bossEventMode=="Natal"
        btnNatalAutoBoss.Text=active and "AUTO BOSS NATAL: ON 🟢"or"AUTO BOSS NATAL: OFF 🔴"
        btnNatalAutoBoss.BackgroundColor3=active and Color3.fromRGB(40,160,40)or Color3.fromRGB(180,30,30)
    end
    local function getActiveBossChestPrompt()
        if activeBossChestTargetName and CHRISTMAS_BOSSES_BY_NAME[activeBossChestTargetName]then
            local prompt=getChristmasBossChestPrompt(activeBossChestTargetName)
            if prompt and prompt.Enabled then return prompt end
            return nil
        end
        if bossEventMode=="Natal"then return nil end
        local chest=workspace:FindFirstChild("BossChest")
        local prompt=chest and chest:FindFirstChildWhichIsA("ProximityPrompt",true)
        if prompt and prompt.Enabled then return prompt end
        return nil
    end
    local NORMAL_BOSS_SELECTION_KEYS={"Boss1","Boss2","Boss3","Boss4","Boss5","Boss6"}
    local NATAL_BOSS_SELECTION_KEYS={}
    for _,def in ipairs(CHRISTMAS_BOSSES)do table.insert(NATAL_BOSS_SELECTION_KEYS,def.key)end
    local BossSelection,NatalBossSelection={},{}
    for _,key in ipairs(NORMAL_BOSS_SELECTION_KEYS)do BossSelection[key]=true end
    for _,key in ipairs(NATAL_BOSS_SELECTION_KEYS)do NatalBossSelection[key]=true end
    local function isBossAllowedBySelection(name)
        if name=="BossAdmin"or name=="BossRainbow"then return false end
        if CHRISTMAS_BOSSES_BY_KEY[name]then return bossEventMode=="Natal"and NatalBossSelection[name]==true end
        return bossEventMode=="Normal"and BossSelection[name]==true
    end
    local overlordRebirthActive = false
    local farmOpActive = false
    local mainStrengthOpActive = false
    local farmOpControlledCycle = true
    local customRebirthActive = false
    local targetRebirthValue = 0
    local targetRebirthActive = false
	local farmJumpGuardConnections={}
	local function farmJumpMustBeBlocked()
		local farming=targetRebirthActive or customRebirthActive or autoRepsActive or autoUnifiedFarmActive or farmOpActive or mainStrengthOpActive
		if not farming then return false end
		local travelAllowed=autoFarmActive or Core.QuestFarmPaused or Core.QuestAgilityTrainingPaused or Core.HarvestActionBusy or Core.HarvestBossBusy or Core.MasteryTravelling or Core.MasteryReturning or Core.PortalTravelInProgress
		return not travelAllowed
	end
	local function bindFarmJumpGuard(character)
		for _,connection in ipairs(farmJumpGuardConnections) do pcall(function() connection:Disconnect() end) end
		table.clear(farmJumpGuardConnections)
		local humanoid=character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid then return end
		local function suppressJump()
			if not farmJumpMustBeBlocked() then return end
			humanoid.Jump=false
			if humanoid:GetState()==Enum.HumanoidStateType.Jumping then
				pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.Running) end)
			end
		end
		table.insert(farmJumpGuardConnections,humanoid:GetPropertyChangedSignal("Jump"):Connect(suppressJump))
		table.insert(farmJumpGuardConnections,humanoid.StateChanged:Connect(function(_,state)
			if state==Enum.HumanoidStateType.Jumping then suppressJump() end
		end))
	end
	bindFarmJumpGuard(player.Character)
	local farmJumpCharacterConnection=player.CharacterAdded:Connect(function(character) task.defer(bindFarmJumpGuard,character) end)
	Core:AddCleanup("FarmJumpGuard",function()
		farmJumpCharacterConnection:Disconnect()
		for _,connection in ipairs(farmJumpGuardConnections) do pcall(function() connection:Disconnect() end) end
		table.clear(farmJumpGuardConnections)
	end)
    local targetRebirthButton
    local startTargetRebirthWorker
    local startCustomRebirthWorker
    local startAutoRepsWorker
    local startUnifiedFarmWorker
    local startOverlordWorker
    local startFarmOp
    local startMainStrengthOp
    local refreshTrainingWatchdog = function() end
    local function CriarSeparadorFarm(parent, texto, order)
        local sep = Instance.new("TextLabel", parent)
        sep.LayoutOrder = order
        sep.Size = UDim2.new(1, -6, 0, 24)
        sep.BackgroundTransparency = 1
        sep.Text = texto
        sep.TextColor3 = Color3.fromRGB(236, 64, 88)
        sep.Font = Enum.Font.GothamBold
        sep.TextSize = 12
        sep.TextXAlignment = Enum.TextXAlignment.Left
        return sep
    end
    local lockedCFrame, lockConnection, noclipConnection = nil, nil, nil
    local currentOffsetY = 45
    local customFarmingSlots = {}
    local customRebirthSlots = {}
    local saveFileName = "ArasakaHub_PetsConfig_" .. player.UserId .. ".json"
    local function SalvarConfiguracaoPets()
        if writefile then
            pcall(function()
                local data = {
                    farming = customFarmingSlots,
                    rebirth = customRebirthSlots
                }
                writefile(saveFileName, HttpService:JSONEncode(data))
            end)
        end
    end
    local function ArasakaVisualCatalog(onSelect)
        local plr = game:GetService("Players").LocalPlayer
        local pg = (gethui and gethui()) or plr:WaitForChild("PlayerGui")
        local previous = pg:FindFirstChild("ArasakaVisualCatalogPremium")
        if previous then previous:Destroy() end
        local screen = Instance.new("ScreenGui")
        screen.AutoLocalize = false
        screen.Name = "ArasakaVisualCatalogPremium"
        screen.ResetOnSpawn = false
        screen.Parent = pg
        local frame = Instance.new("Frame",screen)
        frame.Size = UDim2.fromOffset(430,410)
        frame.Position = UDim2.new(.5,-215,.5,-205)
        frame.BackgroundColor3 = Color3.fromRGB(13,14,22)
        frame.BorderSizePixel=0
        frame.Active=true
        frame.Draggable=true
        Instance.new("UICorner",frame).CornerRadius=UDim.new(0,9)
        local stroke=Instance.new("UIStroke",frame)
        stroke.Color=Color3.fromRGB(152,30,50)
        local function label(parent,text,pos,size,txtsize)
            local t=Instance.new("TextLabel",parent)
            t.Position=pos t.Size=size t.BackgroundTransparency=1
            t.Text=text t.Font=Enum.Font.GothamBold t.TextSize=txtsize
            t.TextColor3=Color3.new(1,1,1)
            t.TextWrapped=true
            return t
        end
        local function btn(text,x,y,w,h)
            local b=Instance.new("TextButton",frame)
            b.Position=UDim2.fromOffset(x,y) b.Size=UDim2.fromOffset(w,h)
            b.BackgroundColor3=Color3.fromRGB(44,39,54)
            b.TextColor3=Color3.new(1,1,1) b.Text=text
            b.Font=Enum.Font.GothamBold b.TextSize=11
            Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
            return b
        end
        label(frame,"ARASAKA | CATÁLOGO VISUAL",UDim2.fromOffset(14,7),UDim2.fromOffset(340,29),13)
        btn("X",390,7,28,26).Activated:Connect(function() screen:Destroy() end)
        local petTab=btn("PETS",12,43,90,28)
        local auraTab=btn("AURAS",109,43,90,28)
        local search=Instance.new("TextBox",frame)
        search.Size=UDim2.fromOffset(405,30) search.Position=UDim2.fromOffset(12,77)
        search.BackgroundColor3=Color3.fromRGB(28,30,42)
        search.PlaceholderText="Pesquisar..." search.Text=""
        search.TextColor3=Color3.new(1,1,1) search.Font=Enum.Font.Gotham
        search.TextSize=12
        Instance.new("UICorner",search).CornerRadius=UDim.new(0,5)
        local holder=Instance.new("ScrollingFrame",frame)
        holder.Size=UDim2.fromOffset(405,241) holder.Position=UDim2.fromOffset(12,112)
        holder.ScrollBarThickness=4 holder.BackgroundTransparency=1
        holder.BorderSizePixel=0
        local layout=Instance.new("UIGridLayout",holder)
        layout.CellSize=UDim2.fromOffset(121,112)
        layout.CellPadding=UDim2.fromOffset(9,9)
        layout.SortOrder=Enum.SortOrder.LayoutOrder
        local footer=label(frame,"",UDim2.fromOffset(16,360),UDim2.fromOffset(398,30),11)
        local ranks={Basic=1,Advanced=2,Rare=3,Epic=4,Legendary=5,Unique=6}
        local colors={Basic=Color3.fromRGB(100,110,127),Advanced=Color3.fromRGB(44,171,92),Rare=Color3.fromRGB(38,123,231),Epic=Color3.fromRGB(148,71,211),Legendary=Color3.fromRGB(255,170,0),Unique=Color3.fromRGB(230,166,16)}
        local function asset(s)
            if type(s)=="string" and s:match("^rbxassetid://%d+$") then return s end
            return ""
        end
        local all={Pets={},Auras={}}
        local function scan()
            all={Pets={},Auras={}}
            for _,kind in ipairs({"Pets","Auras"}) do
                local root=plr:FindFirstChild(kind=="Pets" and "petsFolder" or "powerUpsFolder")
                local cache={}
                if root then
                    for _,folder in ipairs(root:GetChildren()) do
                        if folder:IsA("Folder") then
                            for _,obj in ipairs(folder:GetChildren()) do
                                local name=obj.Name
                                local rank=ranks[name:match("^(%a+)")] and name:match("^(%a+)") or folder.Name
                                if not ranks[rank] then rank="Unique" end
                                local key=rank.."|"..name
                                if not cache[key] then
                                    local texture=""
                                    local tint=Color3.new(1,1,1)
                                    if kind=="Pets" then
                                        if obj:IsA("StringValue") then texture=asset(obj.Value) end
                                    else
                                        local img=obj:FindFirstChild("image")
                                        if img then
                                            if img:IsA("StringValue") then texture=asset(img.Value)
                                            elseif img:IsA("ParticleEmitter") then texture=asset(img.Texture) tint=img.Color.Keypoints[1].Value end
                                        end
                                        if texture=="" then
                                            for _,child in ipairs(obj:GetChildren()) do
                                                if child:IsA("ParticleEmitter") then texture=asset(child.Texture) tint=child.Color.Keypoints[1].Value break end
                                            end
                                        end
                                        if obj:IsA("ParticleEmitter") then texture=asset(obj.Texture) tint=obj.Color.Keypoints[1].Value end
                                    end
                                    cache[key]=true
                                    table.insert(all[kind],{name=name,rank=rank,image=texture,tint=tint})
                                end
                            end
                        end
                    end
                end
                table.sort(all[kind],function(a,b)
                    if ranks[a.rank]~=ranks[b.rank] then return ranks[a.rank]<ranks[b.rank] end
                    return a.name:lower()<b.name:lower()
                end)
            end
        end
        local current="Pets"
        local page=1
        local function render()
            for _,child in ipairs(holder:GetChildren()) do if child~=layout then child:Destroy() end end
            local matches={}
            local q=search.Text:lower()
            for _,item in ipairs(all[current]) do
                if q=="" or item.name:lower():find(q,1,true) then table.insert(matches,item) end
            end
            local pages=math.max(1,math.ceil(#matches/6))
            page=math.clamp(page,1,pages)
            for i=(page-1)*6+1,math.min(page*6,#matches) do
                local item=matches[i]
                local card=Instance.new("TextButton",holder)
                card.Text="" card.BackgroundColor3=colors[item.rank] or colors.Unique
                card.BorderSizePixel=0
                Instance.new("UICorner",card).CornerRadius=UDim.new(0,6)
                local picture=Instance.new("ImageLabel",card)
                picture.BackgroundTransparency=1 picture.Size=UDim2.fromOffset(75,73)
                picture.Position=UDim2.new(.5,-37,0,4)
                picture.Image=item.image picture.ImageColor3=item.tint
                picture.ScaleType=Enum.ScaleType.Fit
                label(card,item.name,UDim2.fromOffset(3,78),UDim2.new(1,-6,0,29),10)
                card.Activated:Connect(function()
                    if onSelect then onSelect(item.name) screen:Destroy() end
                end)
            end
            holder.CanvasSize=UDim2.fromOffset(0,math.ceil(math.min(6,#matches)/3)*121+10)
            footer.Text=string.format("%s: %d tipos | Página %d/%d",current,#matches,page,pages)
        end
        local back=btn("<",286,362,54,31)
        local next=btn(">",350,362,54,31)
        back.Activated:Connect(function() page=page-1 render() end)
        next.Activated:Connect(function() page=page+1 render() end)
        petTab.Activated:Connect(function() current="Pets" page=1 render() end)
        auraTab.Activated:Connect(function() current="Auras" page=1 render() end)
        search:GetPropertyChangedSignal("Text"):Connect(function() page=1 render() end)
        scan() render()
    end
    (getgenv and getgenv() or _G).ArasakaVisualCatalog = ArasakaVisualCatalog
    local function CarregarConfiguracaoPets()
        if readfile and isfile and isfile(saveFileName) then
            pcall(function()
                local raw = readfile(saveFileName)
                local data = HttpService:JSONDecode(raw)
                if data then
                    if data.farming then customFarmingSlots = data.farming end
                    if data.rebirth then customRebirthSlots = data.rebirth end
                end
            end)
        end
    end
    CarregarConfiguracaoPets()
    Core:StartWorker("Farms.ConfigAutosave", function(isAlive)
        while isAlive() do
            task.wait(60)
            if isAlive() then SalvarConfiguracaoPets() end
        end
    end)
    local function GetUserPetsCounts()
        local petsFolder = player:FindFirstChild("petsFolder")
        local petCounts = {}
        if petsFolder then
            for _, folder in ipairs(petsFolder:GetChildren()) do
                if folder:IsA("Folder") then
                    for _, pet in ipairs(folder:GetChildren()) do
                        local pName = pet.Name
                        petCounts[pName] = (petCounts[pName] or 0) + 1
                    end
                end
            end
        end
        return petCounts
    end
    local function GetUserPetsList()
        local counts = GetUserPetsCounts()
        local petNames = {}
        for name, _ in pairs(counts) do
            table.insert(petNames, name)
        end
        table.sort(petNames)
        return petNames
    end
    local function unequipAllPetsGeneral()
        if targetRebirthActive then return end
        local petsFolder = player:FindFirstChild("petsFolder")
        if not petsFolder then return end
        for _, folder in pairs(petsFolder:GetChildren()) do
            if folder:IsA("Folder") then
                for _, pet in pairs(folder:GetChildren()) do
                    pcall(function() ReplicatedStorage.rEvents.equipPetEvent:FireServer("unequipPet", pet) end)
                end
            end
        end
    end
    local function equipCustomSlotsTeam(slotsTable)
        if targetRebirthActive then return end
        local folder=player:FindFirstChild("petsFolder")
        if not folder then return end
        CustomPetIdentity.prepare(slotsTable,folder,MAX_EQUIPPED_PETS)
        unequipAllPetsGeneral()
        local used={}
        for i=1,MAX_EQUIPPED_PETS do
            local value=slotsTable[i]
            local pet=CustomPetIdentity.resolve(value,folder,used)
            if pet then
                used[pet]=true
                pcall(function()ReplicatedStorage.rEvents.equipPetEvent:FireServer("equipPet",pet)end)
            elseif value and value~="Nenhum"then
                warn("[ARASAKA CUSTOM] Selecione novamente o pet do slot "..i..": "..CustomPetIdentity.label(value))
            end
        end
    end
    CriarSeparadorFarm(farmRebirthScroll, "// REBIRTH PERSONALIZADO", 1)
    local rebirthTargetBox = Instance.new("TextBox", farmRebirthScroll)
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
    local rebirthTargetStroke = Instance.new("UIStroke", rebirthTargetBox)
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
    local btnUnifiedFarm = CriarBotaoFarmScroll(farmRebirthScroll, "FORÇA + REBIRTH 🏋️🔄", 4)
    local btnOverlordRebirth = CriarBotaoFarmScroll(farmRebirthScroll, "PACK REBIRTH 👑", 5)
    CriarSeparadorFarm(farmForcaScroll, "// FARM DE FORÇA", 1)
    local btnRepsOnly = CriarBotaoFarmScroll(farmForcaScroll, "MY FORÇA 🏋️", 2)
    local btnFarmOp = CriarBotaoFarmScroll(farmForcaScroll, "CICLO CONTROLADOR ⚙️", 3)
    local btnFarmOpControlled = CriarBotaoFarmScroll(farmForcaScroll, "MODO CONTROLADO", 5)
    btnFarmOpControlled.Text = "MODO CONTROLADO: ON 🟢"
    btnFarmOpControlled.BackgroundColor3 = Color3.fromRGB(40, 160, 40)
    local btnMainStrengthOp = CriarBotaoFarmScroll(farmForcaScroll, "MAX FORÇA 💪", 6)
    CriarSeparadorFarm(farmBossScroll, "// FARM BOSS", 1)
    local btnFarm = CriarBotaoFarmScroll(farmBossScroll, "AUTO FARM BOSS ⚔️", 2)
    local btnBossConfig = CriarBotaoFarmScroll(farmBossScroll, "CONFIGURAR BOSSES ⚙️", 3)
    btnBossConfig.Text = "CONFIGURAR BOSSES ⚙️ // TODOS"
    do
        local box = Instance.new("TextBox", farmForcaScroll)
        box.Name = "ArasakaFarmOpRepsBox"
        box.LayoutOrder = 4
        box.Size = UDim2.new(1, -6, 0, 32)
        box.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
        box.BorderSizePixel = 0
        box.PlaceholderText = "DIGITE A QUANTIDADE DE REPS POR CICLO"
        box.Text = ""
        box.TextColor3 = Color3.fromRGB(244, 247, 252)
        box.PlaceholderColor3 = Color3.fromRGB(110, 110, 110)
        box.Font = Enum.Font.GothamBold
        box.TextSize = 11
        box.ClearTextOnFocus = false
        box.TextXAlignment = Enum.TextXAlignment.Left
        box:SetAttribute("RepsPerCycle", 350)
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 2)
        local stroke = Instance.new("UIStroke", box)
        stroke.Color = Color3.fromRGB(42, 42, 42)
        stroke.Thickness = 1
        box.FocusLost:Connect(function()
            local value = tonumber(box.Text)
            if value and value >= 1 then
                value = math.clamp(math.floor(value), 1, 1000)
                box:SetAttribute("RepsPerCycle", value)
                box.Text = tostring(value)
            else
                box:SetAttribute("RepsPerCycle", 350)
                box.Text = ""
            end
        end)
    end
    local btnConfigRebirth = Instance.new("TextButton", farmRebirthScroll)
    btnConfigRebirth.LayoutOrder = 6
    btnConfigRebirth.Size = UDim2.new(1, -6, 0, 32)
    btnConfigRebirth.BackgroundColor3 = Color3.fromRGB(236, 64, 88)
    btnConfigRebirth.Text = "CONFIGURAR REBIRTH ⚙️"
    btnConfigRebirth.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnConfigRebirth.Font = Enum.Font.GothamBold
    btnConfigRebirth.TextSize = 11
    Instance.new("UICorner", btnConfigRebirth).CornerRadius = UDim.new(0, 6)
    local btnCustomRebirthToggle = CriarBotaoFarmScroll(farmRebirthScroll, "CUSTOM REBIRTH AUTO 🔄", 7)
    local btnTravarLocal = CriarBotaoFarmScroll(farmForcaScroll, "TRAVAR LOCAL 📍", 7)
    local function AbrirJanelaConfigRebirth()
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
