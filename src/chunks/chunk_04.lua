        iconLabel.TextXAlignment = Enum.TextXAlignment.Center
        iconLabel.ZIndex = tabBtn.ZIndex + 1
        local titleLabel = Instance.new("TextLabel", tabBtn)
        titleLabel.Name = "ArasakaTabTitle"
        titleLabel.BackgroundTransparency = 1
        titleLabel.Position = UDim2.fromOffset(34, 0)
        titleLabel.Size = UDim2.new(1, -37, 1, 0)
        titleLabel.Text = textoExibido or string.upper(nome)
        titleLabel.TextColor3 = Color3.fromRGB(212, 212, 212)
        titleLabel.Font = Enum.Font.GothamBold
        titleLabel.TextSize = #titleLabel.Text >= 12 and 11 or 12
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.TextTruncate = Enum.TextTruncate.None
        titleLabel.TextWrapped = true
        titleLabel.ZIndex = tabBtn.ZIndex + 1
        local tabLine = Instance.new("Frame", tabBtn)
        tabLine.Name = "ActiveLine"
        tabLine.Size = UDim2.new(0, 2, 0.65, 0)
        tabLine.Position = UDim2.new(0, 0, 0.175, 0)
        tabLine.BackgroundColor3 = Color3.fromRGB(236, 64, 88)
        tabLine.BorderSizePixel = 0
        tabLine.Visible = false
        local tabContent = Instance.new("Frame", contentArea)
        tabContent.Size = UDim2.new(1, 0, 1, 0)
        tabContent.BackgroundTransparency = 1
        tabContent.Visible = false
        abas[nome] = {btn = tabBtn, container = tabContent, line = tabLine, title = titleLabel}
        table.insert(orderedTabNames,nome)
        -- Keep settings immediately before credits, even when later tabs are registered.
        for _,lastName in ipairs({"Configurações","Créditos"})do
            local index=table.find(orderedTabNames,lastName)
            if index then table.remove(orderedTabNames,index);table.insert(orderedTabNames,lastName)end
        end
        for index,tabName in ipairs(orderedTabNames)do
            abas[tabName].btn.Position=UDim2.new(0,11,0,48+(index-1)*40)
        end
        tabBtn.MouseEnter:Connect(function()
            if not tabContent.Visible then
                TweenService:Create(tabBtn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(29, 19, 21)}):Play()
            end
        end)
        tabBtn.MouseLeave:Connect(function()
            if not tabContent.Visible then
                TweenService:Create(tabBtn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(17, 17, 17)}):Play()
            end
        end)
        tabBtn.Activated:Connect(function()
            playClickSound()
            for _, tab in pairs(abas) do
                tab.container.Visible = false
                tab.btn.BackgroundColor3 = Color3.fromRGB(17, 17, 17)
                tab.btn.TextColor3 = Color3.fromRGB(212, 212, 212)
                tab.title.TextColor3 = Color3.fromRGB(212, 212, 212)
                if tab.line then tab.line.Visible = false end
            end
            tabContent.Visible = true
            tabBtn.BackgroundColor3 = Color3.fromRGB(45, 15, 18)
            tabBtn.TextColor3 = Color3.fromRGB(245, 245, 245)
            titleLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
            tabLine.Visible = true
        end)
        return tabContent
    end
    local tabInicio = CriarAba("Início", "INICIO")
    local tabFarmForca = CriarAba("Farm Força", "FARM FORCA")
    local tabFarmRebirth = CriarAba("Farm Rebirth", "FARM REBIRTH")
    local tabFarmBoss = CriarAba("Farm Boss", "FARM BOSS")
    local tabEnchant = CriarAba("Encantamentos", "ENCANTAMENTOS")
    local tabTeleports = CriarAba("Teleportes", "TELEPORTES")
    local tabPets = CriarAba("Pets", "PETS")
    local tabNatal = CriarAba("Natal", "NATAL")
    local tabDoar = CriarAba("Doar", "DOAR")
    ;(function()
-- Integrated in the Premium window. No gifts are sent during initialization.
local DonationTransport = {}
function DonationTransport.canGift(item)
    if not item or not item:IsA("StringValue")then return false end
    -- Match the game's per-copy origin checks, not the BoolValue contents.
    -- Gifts and fortune-wheel copies remain blocked even with Value=false.
    return item:FindFirstChild("isFortune")==nil and item:FindFirstChild("isGift")==nil
end
function DonationTransport.countAll(folder,name)
    local total=0
    if folder then for _,item in ipairs(folder:GetChildren())do
        if item:IsA("StringValue")and item.Name==name then total+=1 end
    end end
    return total
end

function DonationTransport.count(folder, name)
    local count = 0
    if folder then
        for _, item in ipairs(folder:GetChildren()) do
            if item.Name == name and DonationTransport.canGift(item) then count += 1 end
        end
    end
    return count
end
function DonationTransport.find(folder, name)
    if folder then
        for _, item in ipairs(folder:GetChildren()) do
            if item.Name == name and DonationTransport.canGift(item) then return item end
        end
    end
end
function DonationTransport.validate(quantityText, intervalText, stock)
    local quantity, interval = tonumber(quantityText), tonumber(intervalText)
    local function finite(n) return n ~= nil and n == n and math.abs(n) < math.huge end
    if not finite(quantity) or quantity < 1 or quantity % 1 ~= 0 then
        return nil, "Informe uma quantidade inteira maior que zero."
    end
    if not finite(interval) or interval < 100 then
        return nil, "O intervalo mínimo é de 100 ms."
    end
    if quantity > stock then return nil, "Estoque insuficiente: " .. tostring(stock) .. " disponível(is)." end
    return {quantity = quantity, interval = interval / 1000}
end
function DonationTransport.transfer(context, target, name, isAlive)
    if context.pending then return false, "Aguarde a confirmação do envio anterior." end
    if not isAlive() or target.Parent ~= context.players then return false, "Destinatário indisponível." end
    local source = context.source()
    local destination = target:FindFirstChild("consumablesFolder")
    if not source or not destination then return false, "Inventário do destinatário indisponível." end
    local item = DonationTransport.find(source, name)
    if not item then return false, "O estoque deste item acabou." end
    local sourceBefore = DonationTransport.countAll(source, name)
    local targetBefore = DonationTransport.countAll(destination, name)
    local job = {finished = false, startedAt = context.clock()}
    context.pending = job
    context.spawn(function()
        job.ok, job.result = pcall(context.invoke, target, item)
        job.finishedAt = context.clock()
        job.finished = true
    end)
    local slowShown = false
    while isAlive() do
        local removed = item.Parent ~= source
            and DonationTransport.countAll(source, name) < sourceBefore
        local received = DonationTransport.countAll(destination, name) > targetBefore
        if job.finished then
            if removed and received then
                context.pending = nil
                return true, "Entrega confirmada nos dois inventários."
            end
            if not job.ok or job.result == false then
                context.pending = nil
                return false, "O jogo recusou o envio. Nenhum novo item foi enviado."
            end
            if context.clock() - job.finishedAt >= 8 then
                context.pending = nil
                return false, "Entrega sem confirmação completa. O lote foi interrompido."
            end
        elseif context.clock() - job.startedAt >= 8 and not slowShown then
            slowShown = true
            context.slow()
        end
        -- A pending invocation is never retried, even if slow or stopped.
        -- PARAR finishes this one operation and prevents the next gift.
        context.wait(0.05)
    end
    return false, "Envio interrompido. Verifique os inventários antes de iniciar outro lote."
end

local function MountDonationTab(parent, Core, Players, player, ReplicatedStorage, playClickSound)
    local C = {
        bg = Color3.fromRGB(9, 9, 11), panel = Color3.fromRGB(17, 17, 20),
        card = Color3.fromRGB(24, 23, 27), line = Color3.fromRGB(45, 36, 40),
        red = Color3.fromRGB(236, 64, 88), selected = Color3.fromRGB(49, 21, 28),
        white = Color3.fromRGB(244, 244, 248), gray = Color3.fromRGB(155, 150, 164),
        green = Color3.fromRGB(111, 219, 174), amber = Color3.fromRGB(237, 192, 112),
    }
    local ITEMS = {"Protein Egg", "Tropical Shake", "Spooky XP Elixir I", "Spooky XP Elixir II",
        "Spooky XP Elixir III", "Momentum Boost I", "Momentum Boost II", "Momentum Boost III"}
    local ICONS = {
        ["Protein Egg"] = "rbxassetid://16842794611",
        ["Tropical Shake"] = "rbxassetid://76488218649101",
        ["Spooky XP Elixir I"] = "rbxassetid://91212119461951",
        ["Spooky XP Elixir II"] = "rbxassetid://94214208347710",
        ["Spooky XP Elixir III"] = "rbxassetid://92653164742542",
        ["Momentum Boost I"] = "rbxassetid://95614756437428",
    }
    local mounted, busy, stopRequested = true, false, false
    local selectedPlayer, selectedItem = nil, nil
    local dirtyPlayers, dirtyItems = true, true
    local connections, playerRows, itemRows = {}, {}, {}
    local function new(class, props, owner)
        local object = Instance.new(class)
        object:SetAttribute("ArasakaDonationUI", true)
        for property, value in pairs(props or {}) do object[property] = value end
        -- Match the enchantment inventory heading in both panels.
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            object.Font = Enum.Font.GothamBold
            object.TextSize = 15
        end
        object.Parent = owner
        return object
    end
    local function connect(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(connections, connection)
        return connection
    end
    local function corner(object, radius) new("UICorner", {CornerRadius = UDim.new(0, radius or 5)}, object) end
    local function stroke(object, color) return new("UIStroke", {Color = color or C.line, Thickness = 1}, object) end
    local function label(owner, text, position, size, color, textSize)
        return new("TextLabel", {Position = position, Size = size, BackgroundTransparency = 1,
            Text = text, TextColor3 = color or C.white, TextSize = textSize or 11,
            Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd}, owner)
    end
    local function button(owner, text, position, size, color)
        local object = new("TextButton", {Position = position, Size = size, BackgroundColor3 = color or C.card,
            BorderSizePixel = 0, Text = text, TextColor3 = C.white, TextSize = 11,
            Font = Enum.Font.GothamBold, AutoButtonColor = true}, owner)
        corner(object)
        return object
    end
    local function inventory() return player:FindFirstChild("consumablesFolder") end
    local root = new("Frame", {Name = "ArasakaDonationRoot", Position = UDim2.fromOffset(12, 10),
        Size = UDim2.new(1, -24, 1, -38), BackgroundTransparency = 1}, parent)
    local columns = new("Frame", {Name = "GiftColumns", Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 1, -198), BackgroundTransparency = 1}, root)
    local recipients = new("Frame", {Name = "Recipients", Size = UDim2.new(0.34, -5, 1, 0),
        BackgroundColor3 = C.panel, BorderSizePixel = 0}, columns)
    local items = new("Frame", {Name = "Items", Position = UDim2.new(0.34, 5, 0, 0),
        Size = UDim2.new(0.66, -5, 1, 0), BackgroundColor3 = C.panel, BorderSizePixel = 0}, columns)
    corner(recipients); corner(items); stroke(recipients); stroke(items)
    local recipientCount = label(recipients, "01  DESTINATÁRIO", UDim2.fromOffset(10, 8), UDim2.new(1, -20, 0, 18), C.red, 10)
    label(items, "02  ITENS DISPONÍVEIS", UDim2.fromOffset(10, 8), UDim2.new(1, -20, 0, 18), C.red, 10)
    local function search(owner, placeholder)
        local box = new("TextBox", {Position = UDim2.fromOffset(10, 32), Size = UDim2.new(1, -20, 0, 28),
            BackgroundColor3 = C.bg, BorderSizePixel = 0, Text = "", PlaceholderText = placeholder,
            PlaceholderColor3 = C.gray, TextColor3 = C.white, Font = Enum.Font.Gotham,
            TextSize = 10, ClearTextOnFocus = false}, owner)
        corner(box)
        return box
    end
    local playerSearch, itemSearch = search(recipients, "Buscar jogador..."), search(items, "Buscar item...")
    local function list(owner)
        local scroll = new("ScrollingFrame", {Position = UDim2.fromOffset(8, 68), Size = UDim2.new(1, -16, 1, -76),
            BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
            ScrollBarImageColor3 = C.red, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y}, owner)
        new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, scroll)
        new("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 5)}, scroll)
        return scroll
    end
    local playerList, itemList = list(recipients), list(items)
    local emptyPlayers = label(playerList, "Nenhum jogador encontrado.", UDim2.new(), UDim2.new(1, -8, 0, 38), C.gray, 10)
    emptyPlayers.TextWrapped = true
    emptyPlayers.TextTruncate = Enum.TextTruncate.None
    local emptyItems = label(itemList, "Nenhum item encontrado.", UDim2.new(), UDim2.new(1, -8, 0, 32), C.gray, 10)
    local footer = new("Frame", {Name = "GiftControls", Position = UDim2.new(0, 0, 1, -188),
        Size = UDim2.new(1, 0, 0, 188), BackgroundColor3 = C.panel, BorderSizePixel = 0}, root)
    corner(footer); stroke(footer)
    local selection = label(footer, "03  CONFIGURAR ENVIO", UDim2.fromOffset(12, 7), UDim2.new(1, -24, 0, 34), C.red, 10)
    selection.TextWrapped, selection.TextTruncate = true, Enum.TextTruncate.None
    local function field(title, x, default)
        label(footer, title, UDim2.fromOffset(x, 43), UDim2.fromOffset(94, 20), C.gray, 9)
        local input = new("TextBox", {Position = UDim2.fromOffset(x, 66), Size = UDim2.fromOffset(88, 30),
            BackgroundColor3 = C.bg, BorderSizePixel = 0, Text = tostring(default), TextColor3 = C.white,
            Font = Enum.Font.GothamBold, TextSize = 12, ClearTextOnFocus = false}, footer)
        corner(input)
        return input
    end
    local quantityBox, intervalBox = field("QUANTIDADE", 12, 1), field("PAUSA (ms)", 110, 100)
    local allButton = button(footer, "MÁX.", UDim2.fromOffset(206, 66), UDim2.fromOffset(48, 30))
    local sendButton = button(footer, "DOAR ITENS  →", UDim2.new(0.5, 0, 0, 58), UDim2.new(0.5, -88, 0, 38), C.red)
    local stopButton = button(footer, "PARAR", UDim2.new(1, -78, 0, 58), UDim2.fromOffset(66, 38), C.selected)
    local progress = label(footer, "0 / 0", UDim2.fromOffset(12, 105), UDim2.new(1, -24, 0, 16), C.gray, 10)
    local rail = new("Frame", {Position = UDim2.fromOffset(12, 126), Size = UDim2.new(1, -24, 0, 4),
        BackgroundColor3 = C.card, BorderSizePixel = 0}, footer)
    corner(rail, 2)
    local fill = new("Frame", {Name = "GiftProgress", Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.red, BorderSizePixel = 0}, rail)
    corner(fill, 2)
    local status = label(footer, "Selecione um destinatário e um item para começar.", UDim2.fromOffset(12, 136), UDim2.new(1, -24, 0, 42), C.gray, 10)
    status.TextWrapped, status.TextTruncate = true, Enum.TextTruncate.None
    local function setStatus(text, color)
        if mounted then status.Text = text; status.TextColor3 = color or C.gray end
    end
    local function setProgress(done, total)
        if not mounted then return end
        local ratio = total > 0 and math.clamp(done / total, 0, 1) or 0
        fill.Size = UDim2.new(ratio, 0, 1, 0)
        progress.Text = string.format("%d / %d ITENS ENTREGUES  //  %d%%", done, total, math.floor(ratio * 100))
    end
    local function paintSelection()
        selection.Text = string.format("03  %s  //  %s", selectedPlayer and ("@" .. selectedPlayer.Name) or "SEM DESTINATÁRIO", selectedItem or "SEM ITEM")
        for target, row in pairs(playerRows) do
            row.button.BackgroundColor3 = selectedPlayer == target and C.selected or C.card
            row.outline.Color = selectedPlayer == target and C.red or C.line
        end
        for name, row in pairs(itemRows) do
            row.button.BackgroundColor3 = selectedItem == name and C.selected or C.card
            row.outline.Color = selectedItem == name and C.red or C.line
        end
    end
    local function renderPlayers()
        local online = Players:GetPlayers()
        table.sort(online, function(a, b) return a.Name:lower() < b.Name:lower() end)
        local seen, visible = {}, 0
        local filter = playerSearch.Text:lower()
        for i, target in ipairs(online) do
            if target ~= player then
                seen[target] = true
                local row = playerRows[target]
                if not row then
                    local control = button(playerList, "", UDim2.new(), UDim2.new(1, -2, 0, 60))
                    control.Name = "GiftRecipient_" .. target.UserId
                    local outline = stroke(control)
                    local avatar = new("ImageLabel", {Position = UDim2.fromOffset(5, 7), Size = UDim2.fromOffset(38, 38),
                        BackgroundColor3 = C.bg, Image = "rbxthumb://type=AvatarHeadShot&id=" .. target.UserId .. "&w=150&h=150"}, control)
                    corner(avatar, 6)
                    label(control, target.DisplayName, UDim2.fromOffset(49, 7), UDim2.new(1, -55, 0, 21), C.white, 10)
                    label(control, "@" .. target.Name, UDim2.fromOffset(49, 32), UDim2.new(1, -55, 0, 21), C.gray, 9)
                    local click = control.Activated:Connect(function()
                        if busy then return end
                        playClickSound(); selectedPlayer = target; paintSelection()
                    end)
                    row = {button = control, outline = outline, click = click}
                    playerRows[target] = row
                end
                row.button.LayoutOrder = i
                local matches = target.Name:lower():find(filter, 1, true) ~= nil or target.DisplayName:lower():find(filter, 1, true) ~= nil
                row.button.Visible = matches
                if matches then visible += 1 end
            end
        end
        for target, row in pairs(playerRows) do
            if not seen[target] then row.click:Disconnect(); row.button:Destroy(); playerRows[target] = nil end
        end
        emptyPlayers.Visible = visible == 0
        recipientCount.Text = "01  DESTINATÁRIO / " .. tostring(math.max(0, #online - 1))
        paintSelection()
    end
    local function itemImage(name)
        local item = DonationTransport.find(inventory(), name)
        if item and type(item.Value) == "string" and item.Value:find("%d") then return item.Value end
        local backpack = player:FindFirstChild("Backpack")
        local tool = backpack and backpack:FindFirstChild(name)
        if tool and tool:IsA("Tool") and tool.TextureId ~= "" then return tool.TextureId end
        return ICONS[name] or ""
    end
    local function renderItems()
        local filter, visible = itemSearch.Text:lower(), 0
        for i, name in ipairs(ITEMS) do
            local row = itemRows[name]
            if not row then
                local control = button(itemList, "", UDim2.new(), UDim2.new(1, -2, 0, 79))
                control.Name = "GiftItem_" .. tostring(i)
                control.LayoutOrder = i
                local outline = stroke(control)
                local image = new("ImageLabel", {Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(52, 52),
                    BackgroundColor3 = C.bg, ScaleType = Enum.ScaleType.Fit, Image = ""}, control)
                corner(image)
                local fallback = label(image, "✦", UDim2.new(), UDim2.fromScale(1, 1), C.red, 22)
                fallback.TextXAlignment = Enum.TextXAlignment.Center
                local title = label(control, name, UDim2.fromOffset(66, 7), UDim2.new(1, -124, 0, 38), C.white, 11)
                title.TextWrapped, title.TextTruncate = true, Enum.TextTruncate.None
                local count = label(control, "", UDim2.fromOffset(66, 52), UDim2.new(1, -76, 0, 20), C.gray, 9)
                local badge = label(control, "", UDim2.new(1, -60, 0, 11), UDim2.fromOffset(50, 22), C.gray, 10)
                badge.TextXAlignment = Enum.TextXAlignment.Right
                local click = control.Activated:Connect(function()
                    if busy then return end
                    playClickSound(); selectedItem = name; paintSelection()
                end)
                row = {button = control, outline = outline, image = image, fallback = fallback, count = count, badge = badge, click = click}
                itemRows[name] = row
            end
            local stock, image = DonationTransport.count(inventory(), name), itemImage(name)
            local blocked=DonationTransport.countAll(inventory(),name)-stock
            row.count.Text = stock > 0 and("DISPONÍVEL PARA DOAR"..(blocked>0 and(" // NÃO DOÁVEIS: "..blocked)or""))or(blocked>0 and "ITENS BLOQUEADOS // NÃO DOÁVEIS"or"SEM ESTOQUE")
            row.count.TextColor3 = stock > 0 and C.green or C.gray
            row.badge.Text = "×" .. tostring(stock)
            row.badge.TextColor3 = stock > 0 and C.white or C.gray
            if row.image.Image ~= image then row.image.Image = image end
            row.fallback.Visible = image == ""
            row.button.Visible = name:lower():find(filter, 1, true) ~= nil
            if row.button.Visible then visible += 1 end
        end
        emptyItems.Visible = visible == 0
        paintSelection()
    end
    local function setBusy(value)
        busy = value
        if not mounted then return end
        sendButton.Text = value and "ENVIANDO..." or "DOAR ITENS  →"
        sendButton.BackgroundColor3 = value and C.selected or C.red
        for _, input in ipairs({playerSearch, itemSearch, quantityBox, intervalBox}) do input.TextEditable = not value end
        allButton.Active = not value
        dirtyItems = true
    end
    local context = {
        players = Players, source = inventory, clock = os.clock, spawn = task.spawn, wait = task.wait,
        slow = function() setStatus("O jogo está demorando a responder. Aguardando o envio atual...", C.amber) end,
        invoke = function(target, item)
            local events = ReplicatedStorage:FindFirstChild("rEvents")
            local remote = events and events:FindFirstChild("giftRemote")
            if not remote or not remote:IsA("RemoteFunction") then error("giftRemote indisponível") end
            return remote:InvokeServer("giftRequest", target, item)
        end,
    }
    local function startDonation()
        if busy then return end
        if context.pending then
            if context.pending.finished then context.pending = nil
            else setStatus("Aguarde o jogo responder ao envio anterior.", C.amber); return end
        end
        local target, name = selectedPlayer, selectedItem
        if not target or target == player or target.Parent ~= Players then setStatus("Selecione um jogador online.", C.red); return end
        if not name then setStatus("Selecione o item que deseja doar.", C.red); return end
        local settings, reason = DonationTransport.validate(quantityBox.Text, intervalBox.Text, DonationTransport.count(inventory(), name))
        if not settings then setStatus(reason, C.red); return end
        stopRequested = false
        setBusy(true); setProgress(0, settings.quantity)
        local started = Core:StartWorker("UI.Donations.Send", function(isAlive)
            local done, failure = 0, nil
            local function alive() return mounted and Core:IsAlive() and isAlive() end
            local ok, err = pcall(function()
                for _ = 1, settings.quantity do
                    if not alive() or stopRequested then break end
                    if target.Parent ~= Players then failure = "O destinatário saiu da partida."; break end
                    setStatus(string.format("Enviando %d/%d: %s para @%s", done + 1, settings.quantity, name, target.Name), C.amber)
                    local delivered, message = DonationTransport.transfer(context, target, name, alive)
                    dirtyItems = true
                    if not delivered then failure = message; break end
                    done += 1
                    setProgress(done, settings.quantity)
                    if done < settings.quantity then
                        local deadline = os.clock() + settings.interval
                        while alive() and not stopRequested and os.clock() < deadline do task.wait(0.05) end
                    end
                end
            end)
            if not ok then failure = "Falha ao enviar o lote. Confira o inventário antes de continuar."; warn("[ARASAKA][DOAR]", err) end
            setBusy(false)
            if not mounted then return end
            if done == settings.quantity then setStatus(string.format("Concluído: %dx %s entregues para @%s.", done, name, target.Name), C.green)
            elseif stopRequested then setStatus(string.format("Lote parado: %d/%d entrega(s) confirmada(s).", done, settings.quantity), C.amber)
            else setStatus(failure or "Lote interrompido.", C.red) end
        end)
        if not started then setBusy(false); setStatus("O painel está encerrando. Reabra o script para doar.", C.red) end
    end
    connect(sendButton.Activated, function() playClickSound(); startDonation() end)
    connect(stopButton.Activated, function()
        playClickSound()
        if busy then stopRequested = true; setStatus("Parada solicitada. Finalizando apenas o envio atual...", C.amber)
        else setStatus("Nenhuma doação em andamento.") end
    end)
    connect(allButton.Activated, function()
        if not busy and selectedItem then quantityBox.Text = tostring(DonationTransport.count(inventory(), selectedItem)) end
    end)
    connect(playerSearch:GetPropertyChangedSignal("Text"), function() dirtyPlayers = true end)
    connect(itemSearch:GetPropertyChangedSignal("Text"), function() dirtyItems = true end)
    connect(Players.PlayerAdded, function() dirtyPlayers = true end)
    connect(Players.PlayerRemoving, function(target)
        if selectedPlayer == target then
            selectedPlayer = nil
            if busy then stopRequested = true end
            setStatus("O destinatário saiu da partida.", C.amber)
        end
        dirtyPlayers = true
    end)
    local boundInventory, inventoryConnections = nil, {}
    local itemConnections={}
    local function unwatchItem(item)
        local list=itemConnections[item]
        if list then for _,c in ipairs(list)do c:Disconnect()end;itemConnections[item]=nil end
    end
    local function clearItemWatches()
        for item in pairs(itemConnections)do unwatchItem(item)end
    end
    local function watchItem(item)
        if not item:IsA("StringValue")or itemConnections[item]then return end
        local function changed()dirtyItems=true end
        itemConnections[item]={
            item.ChildAdded:Connect(changed),item.ChildRemoved:Connect(changed),
            item:GetPropertyChangedSignal("Name"):Connect(changed),
        }
    end
    local function bindInventory()
        local folder = inventory()
        if folder == boundInventory then return end
        for _, connection in ipairs(inventoryConnections) do connection:Disconnect() end
        inventoryConnections = {};clearItemWatches()
        boundInventory = folder
        if folder then
            for _,item in ipairs(folder:GetChildren())do watchItem(item)end
            table.insert(inventoryConnections,folder.ChildAdded:Connect(function(item)watchItem(item);dirtyItems=true end))
            table.insert(inventoryConnections,folder.ChildRemoved:Connect(function(item)unwatchItem(item);dirtyItems=true end))
        end
        dirtyItems = true
    end
    local stopped = false
    local function cleanup()
        if stopped then return end
        stopped, mounted, stopRequested = true, false, true
        Core:StopWorker("UI.Donations.Refresh")
        Core:StopWorker("UI.Donations.Send")
        for _, connection in ipairs(connections) do connection:Disconnect() end
        for _, connection in ipairs(inventoryConnections) do connection:Disconnect() end
        clearItemWatches()
        for _, row in pairs(playerRows) do row.click:Disconnect() end
        for _, row in pairs(itemRows) do row.click:Disconnect() end
    end
    Core:AddCleanup("Donations", cleanup)
    connect(root.Destroying, cleanup)
    bindInventory(); renderPlayers(); renderItems(); setProgress(0, 0)
    dirtyPlayers, dirtyItems = false, false
    Core:StartWorker("UI.Donations.Refresh", function(isAlive)
        while mounted and isAlive() do
            bindInventory()
            if parent.Visible then
                if dirtyPlayers then dirtyPlayers = false; renderPlayers() end
                if dirtyItems then dirtyItems = false; renderItems() end
            end
            task.wait(0.15)
        end
    end)
    return {root = root, cleanup = cleanup}
end

        MountDonationTab(tabDoar, Core, Players, player, ReplicatedStorage, playClickSound)
    end)()
    local tabVisual = CriarAba("Visual", "VISUAL")
    UI:BuildArasakaStyles(tabVisual)
    local tabOutros = CriarAba("Configurações", "CONFIGURAÇÕES")
    local ArasakaOptionSizing = {
        Root = contentArea,
        Mode = UserInputService.TouchEnabled and 2 or 1,
        Originals = setmetatable({}, {__mode = "k"}),
        Connected = false,
    }
    function ArasakaOptionSizing:Apply(obj)
        if not obj or not obj.Parent or not obj:IsDescendantOf(self.Root) then return end
        if obj:FindFirstAncestor("ArasakaSharedChat")then return end
        if obj:GetAttribute("ArasakaChatTranslationUI") == true or obj:GetAttribute("ArasakaDonationUI") == true or obj:GetAttribute("ArasakaPetSpinUI") == true then return end
        if not (obj:IsA("TextButton") or obj:IsA("TextLabel") or obj:IsA("TextBox")) then return end
        local original = self.Originals[obj]
        if not original then
            original = { textSize = obj.TextSize, size = obj.Size, wrapped = obj.TextWrapped }
            self.Originals[obj] = original
        end
        local mode = self.Mode
        if mode == 1 then
            if obj.TextSize ~= original.textSize then obj.TextSize = original.textSize end
            if obj.Size ~= original.size then obj.Size = original.size end
            if obj.TextWrapped ~= original.wrapped then obj.TextWrapped = original.wrapped end
            return
        end
        local factor = mode == 2 and 1.48 or 1.75
        local minFont = mode == 2 and 16 or 19
        local targetFont = math.max(original.textSize, math.clamp(math.floor(original.textSize * factor + 0.5), minFont, 28))
        local baseHeight = original.size.Y.Offset
        local parent = obj.Parent
        local inVerticalList = parent:IsA("ScrollingFrame")
            and parent:FindFirstChildOfClass("UIListLayout") ~= nil
            and original.size.Y.Scale == 0
            and baseHeight >= 24 and baseHeight <= 66
        if inVerticalList and (obj:IsA("TextButton") or obj:IsA("TextBox")) then
            local minHeight = mode == 2 and 52 or 62
            local height = math.min(98, math.max(minHeight, math.floor(baseHeight * factor + 0.5)))
            obj.Size = UDim2.new(original.size.X.Scale, original.size.X.Offset, 0, height)
            obj.TextWrapped = true
        else
            obj.Size = original.size
            obj.TextWrapped = original.wrapped
            if original.size.Y.Scale == 0 and baseHeight > 0 then
                targetFont = math.min(targetFont, math.max(original.textSize, baseHeight - 4))
            end
        end
        if obj.TextScaled then
            return
        end
        if obj.TextSize ~= targetFont then obj.TextSize = targetFont end
    end
    function ArasakaOptionSizing:SetMode(mode)
        self.Mode = math.clamp(tonumber(mode) or 1, 1, 3)
        for _, obj in ipairs(self.Root:GetDescendants()) do
            self:Apply(obj)
        end
    end
    function ArasakaOptionSizing:Start()
        if self.Connected then return end
        self.Connected = true
        Core:TrackConnection("UI", self.Root.DescendantAdded:Connect(function(obj)
            if obj:IsA("TextButton") or obj:IsA("TextLabel") or obj:IsA("TextBox") then
                task.defer(function()
                    if obj.Parent and ArasakaOptionSizing.Connected then
                        ArasakaOptionSizing:Apply(obj)
                    end
                end)
            end
        end))
        self:SetMode(self.Mode)
    end
    local tabChat = CriarAba("Chat", "CHAT")
    CriarAba("Calculadora", "CALCULADORA")
    tabIcons["Ranking"] = "🏆"
    CriarAba("Ranking", "RANKING")
    ;(function()
local function MountRanking(tab,Core,player,edition)
 local ENDPOINT="https://arasaka-ranking.maxnascimentosz01.workers.dev"
 local Http=game:GetService("HttpService")
 local Players=game:GetService("Players")
 local UserService=game:GetService("UserService")
 local touch=game:GetService("UserInputService").TouchEnabled
 local env=(getgenv and getgenv())or _G
 if env.ArasakaRanking then pcall(env.ArasakaRanking.Stop)end
 local alive=true;local controller={};env.ArasakaRanking=controller
 local session=env.ArasakaRankingSession
 if not session or session.userId~=player.UserId then session={userId=player.UserId,id=Http:GenerateGUID(false),seq=0};env.ArasakaRankingSession=session end
 local connections={};local function connect(signal,fn)local c=signal:Connect(fn);table.insert(connections,c);return c end
 local function make(kind,props,parent)local o=Instance.new(kind);for k,v in pairs(props)do o[k]=v end;o.Parent=parent;return o end
 local red=Color3.fromRGB(236,62,85)
 local function label(text,pos,size,font,parent)
  return make("TextLabel",{Text=text,Position=pos,Size=size,TextSize=font or 14,Font=Enum.Font.GothamBold,TextColor3=Color3.fromRGB(235,235,240),BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,RichText=false},parent or tab)
 end
 label("RANKING // COMUNIDADE ARASAKA",UDim2.fromOffset(12,7),UDim2.new(1,-24,0,28),16).TextColor3=red
 local status=label("Conectando ao ranking...",UDim2.fromOffset(12,66),UDim2.new(1,-24,0,35),12)
 local nav=make("ScrollingFrame",{Name="RankingCategories",Position=UDim2.fromOffset(12,108),Size=UDim2.new(1,-24,0,45),BackgroundTransparency=1,BorderSizePixel=0,ScrollingDirection=Enum.ScrollingDirection.X,ScrollingEnabled=true,ElasticBehavior=Enum.ElasticBehavior.Never,ScrollBarThickness=touch and 5 or 3,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new(),Active=true},tab)
 make("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},nav)
 local list=make("ScrollingFrame",{Name="RankingPlayers",Position=UDim2.fromOffset(12,161),Size=UDim2.new(1,-24,1,-199),BackgroundTransparency=1,BorderSizePixel=0,ScrollingDirection=Enum.ScrollingDirection.Y,ScrollingEnabled=true,ElasticBehavior=Enum.ElasticBehavior.Never,ScrollBarThickness=touch and 7 or 4,ScrollBarImageColor3=red,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Active=true},tab)
 make("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},list)
 make("UIPadding",{PaddingBottom=UDim.new(0,12)},list)
 local footer=label("Lendo valores da conta; tempo conta enquanto o Arasaka funciona.",UDim2.new(0,12,1,-33),UDim2.new(1,-24,0,28),11)
 local selected="rebirths";local data;local buttons={};local reportText="Aguardando primeiro envio"
 local profiles,profileLabels,profileUserLabels={},{},{}
 local function displayName(entry)
  local id=tonumber(entry.userId)
  local online=id and Players:GetPlayerByUserId(id)
  if online then return online.DisplayName end
  local cached=profiles[id]
  return cached and cached.name or "Carregando nome..."
 end
 local function loadProfiles(entries)
  local ids,seenIds={},{}
  for _,entry in ipairs(entries)do
   local id=tonumber(entry.userId)
   if id and not seenIds[id] and not Players:GetPlayerByUserId(id)
    and(not profiles[id]or profiles[id].expires<=os.clock())then
    seenIds[id]=true;table.insert(ids,id);profiles[id]={name="Jogador",expires=os.clock()+60}
   end
  end
  if #ids==0 then return end
  task.spawn(function()
   local ok,infos=pcall(function()return UserService:GetUserInfosByUserIdsAsync(ids)end)
   if not alive then return end
   if ok and type(infos)=="table"then for _,info in ipairs(infos)do
    if type(info.DisplayName)=="string"and info.DisplayName~=""then
     profiles[info.Id]={name=info.DisplayName,username=info.Username or info.Name,expires=os.clock()+900}
     local nameLabel=profileLabels[info.Id]
     if nameLabel and nameLabel.Parent then nameLabel.Text=info.DisplayName;ArasakaDev.Decorate(nameLabel,info.Id,info.DisplayName,info.Username or info.Name)end
     local userLabel=profileUserLabels[info.Id]
     if ArasakaDev.IsOwner and userLabel and userLabel.Parent and profiles[info.Id].username then userLabel.Text="@"..profiles[info.Id].username end
    end
   end end
   -- The cache covers at most the current five top-25 lists plus short-lived leftovers.
   local count=0;for id,cached in pairs(profiles)do
    if cached.expires<=os.clock()then profiles[id]=nil else count+=1 end
   end
   if count>256 then for id in pairs(profiles)do if not profileLabels[id]then profiles[id]=nil;count-=1;if count<=256 then break end end end end
  end)
 end
 local categories={{"rebirths","Renascimentos"},{"strength","Força"},{"brawls","Brawls"},{"kills","Kills"},{"usage","Tempo de uso"}}
 local function short(value)
  local s=tostring(value or"0"):gsub("^0+(%d)","%1")
  if #s<=3 then return s end
  local group=math.floor((#s-1)/3);local head=#s-group*3
  local suffix=({"K","M","B","T","Qa","Qi","Sx","Sp","Oc","No","Dc"})[group]or("e"..group*3)
  return s:sub(1,head).."."..s:sub(head+1,head+2)..suffix
 end
 local function render()
  if not alive then return end
  local previousPosition=list.CanvasPosition
  profileLabels={};profileUserLabels={}
  for key,b in pairs(buttons)do b.BackgroundColor3=key==selected and Color3.fromRGB(110,23,39)or Color3.fromRGB(26,26,32)end
  for _,o in ipairs(list:GetChildren())do if o:IsA("GuiObject")then o:Destroy()end end
  local entries={}
  for _,entry in ipairs(data and data.rankings and data.rankings[selected]or{})do
   if tostring(entry.userId)~="5781163322"then entries[#entries+1]=entry end
  end
  if #entries==0 then
   local empty=label(data and"Nenhum registro nesta categoria ainda."or"Aguardando a classificação...",UDim2.new(),UDim2.new(1,-8,0,80),14,list);empty.LayoutOrder=1
  end
  for i,entry in ipairs(entries)do
   local row=make("Frame",{Name="RankingPlayerRow",LayoutOrder=i,Size=UDim2.new(1,-8,0,ArasakaDev.IsOwner and 76 or 60),BackgroundColor3=Color3.fromRGB(23,23,29),BorderSizePixel=0},list)
   make("UICorner",{CornerRadius=UDim.new(0,6)},row)
   local rank=label("#"..i,UDim2.fromOffset(9,12),UDim2.fromOffset(46,36),15,row)
   rank.Name="RankingPosition";rank.AutoLocalize=false;rank:SetAttribute("ArasakaNoTranslate",true)
   rank.TextWrapped=false;rank.TextScaled=true
   local rankLimit=make("UITextSizeConstraint",{MinTextSize=10,MaxTextSize=15},rank)
   row:SetAttribute("RankingPosition",i)
   rank.TextColor3=i<=3 and Color3.fromRGB(245,195,85)or Color3.fromRGB(165,165,180)
   local id=tonumber(entry.userId)
   local avatar=make("ImageLabel",{Name="PlayerAvatar",Image=id and("rbxthumb://type=AvatarHeadShot&id="..tostring(id).."&w=150&h=150")or"",Position=UDim2.fromOffset(60,9),Size=UDim2.fromOffset(42,42),BackgroundColor3=Color3.fromRGB(37,37,44),BorderSizePixel=0,ScaleType=Enum.ScaleType.Crop,Active=false},row)
   make("UICorner",{CornerRadius=UDim.new(1,0)},avatar)
   local name=label(displayName(entry),UDim2.fromOffset(113,8),UDim2.new(.70,-113,0,44),14,row)
   name.Name="PlayerDisplayName";name:SetAttribute("ArasakaNoTranslate",true);name.TextWrapped=false;name.TextTruncate=Enum.TextTruncate.AtEnd
   ArasakaDev.Decorate(name,id,displayName(entry),entry.username)
   if id then profileLabels[id]=name end
   if ArasakaDev.IsOwner then
    local online=id and Players:GetPlayerByUserId(id)
    local username=online and online.Name or(profiles[id]and profiles[id].username)or entry.username or "carregando..."
    if id==ArasakaDev.OwnerId then
     ArasakaDev.Decorate(name,id,online and online.DisplayName or displayName(entry),username)
    else
     name.Position=UDim2.fromOffset(113,3);name.Size=UDim2.new(.70,-113,0,28)
     local account=label("@"..username,UDim2.fromOffset(113,34),UDim2.new(.70,-113,0,22),12,row)
     account.Name="DevRankingUsername";account:SetAttribute("ArasakaNoTranslate",true)
     account.TextWrapped=false;account.TextTruncate=Enum.TextTruncate.AtEnd
     account.TextColor3=Color3.fromRGB(150,154,170)
     if id then profileUserLabels[id]=account end
    end
   end

   if tostring(entry.userId)==tostring(player.UserId)then name.TextColor3=red end
   local value=selected=="usage"and string.format("%dh %02dm",math.floor((tonumber(entry.value)or 0)/3600),math.floor((tonumber(entry.value)or 0)%3600/60))or short(entry.value)
   local score=label(value,UDim2.new(.70,0,0,12),UDim2.new(.30,-12,0,36),14,row);score.TextXAlignment=Enum.TextXAlignment.Right
  end
  loadProfiles(entries)
  task.defer(function()if alive and list.Parent then list.CanvasPosition=previousPosition end end)
 end
 for i,cat in ipairs(categories)do
  local key=cat[1];local b=make("TextButton",{LayoutOrder=i,Size=UDim2.fromOffset(116,37),Text=cat[2],TextSize=13,Font=Enum.Font.GothamBold,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(26,26,32),BorderSizePixel=0},nav)
  make("UICorner",{CornerRadius=UDim.new(0,5)},b);buttons[key]=b
  connect(b.Activated,function()selected=key;list.CanvasPosition=Vector2.zero;render()end)
 end
 local paths={rebirths="Rebirths",strength="Strength",brawls="Brawls",kills="Kills"}
 local peaks={}
 local rankingData
 local function sample()
  if player.UserId==5781163322 then return false end
  if not rankingData then
   local ok,data=pcall(function()
    local rs=game:GetService("ReplicatedStorage")
    local packages=rs:FindFirstChild("packages")
    local module=packages and packages:FindFirstChild("ReplicatorClient")
    return module and require(module).get("Data")
   end)
   if ok then rankingData=data end
  end
  if not rankingData then return false end
  local found=false
  for key,path in pairs(paths)do
   -- Read the native replicated profile, never leaderstats, labels or GUI text.
   local ok,value=pcall(function()return rankingData:TryIndex({path})end)
   if ok and type(value)=="number"and value==value and value>=0 and value<math.huge then
    local digits=string.format("%.0f",math.floor(value))
    local previous=peaks[key]
    if not previous or #digits>#previous or(#digits==#previous and digits>previous)then peaks[key]=digits end
    found=true
   end
  end
  return found
 end
 local function sendRequest(path,body)
  local fn=request or http_request or(syn and syn.request)
  if type(fn)~="function"then return nil,"Executor sem suporte HTTP"end
  local ok,response=pcall(fn,{Url=ENDPOINT..path,Method=body and"POST"or"GET",Headers={['Content-Type']='application/json'},Body=body and Http:JSONEncode(body)or nil})
  if ok and response and response.StatusCode==403 then
   local valid,body=pcall(Http.JSONDecode,Http,response.Body or "")
   if valid and type(body)=="table"and body.blocked==true then controller.Blocked=true;return nil,"Conta impedida de participar do ranking."end
  end
  if not ok or not response or response.StatusCode~=200 or type(response.Body)~="string"or #response.Body>250000 then return nil,"Ranking temporariamente indisponível"end
  local decoded,result=pcall(Http.JSONDecode,Http,response.Body)
  if not decoded or type(result)~="table"or result.ok~=true then return nil,"Resposta indisponível"end
  return result
 end
 function controller.Stop()
  if not alive then return end;alive=false
  Core:StopWorker("Ranking.Report");Core:StopWorker("Ranking.View")
  for _,c in ipairs(connections)do c:Disconnect()end
  if env.ArasakaRanking==controller then env.ArasakaRanking=nil end
 end
 Core:AddCleanup("Ranking",controller.Stop)
 connect(tab.Destroying,controller.Stop)
 render()
 Core:StartWorker("Ranking.Report",function(isAlive)
  if player.UserId==5781163322 then reportText="Conta impedida de participar do ranking.";return end
  local nextSample,nextSend,failures=0,0,0;local pending
  while isAlive()and alive do
   local now=os.clock()
   if now>=nextSample then sample();nextSample=now+60 end
   if now>=nextSend then
    if not pending and next(peaks)then
     session.seq+=1;local metrics={};for k,v in pairs(peaks)do metrics[k]=v end
     pending={userId=tostring(player.UserId),username=player.Name,edition=edition,sessionId=session.id,sequence=session.seq,metrics=metrics}
    end
    if pending then
     local result,err=sendRequest("/v1/report",pending)
     if not alive then break end
     if controller.Blocked then reportText=err;break end
     if result then
      failures=0;pending=nil
      local seconds=math.clamp(tonumber(result.nextReportIn)or 300,1,3600)
      nextSend=os.clock()+seconds
      reportText=result.deferred and"Aguardando próximo envio"or("Dados enviados // intervalo "..math.ceil(seconds/60).." min")
     else
      failures=math.min(failures+1,4);nextSend=os.clock()+math.min(300,30*2^(failures-1));reportText=err
     end
    else nextSend=os.clock()+10;reportText="Aguardando os status carregarem"end
   end
   task.wait(2)
  end
 end)
 Core:StartWorker("Ranking.View",function(isAlive)
  local nextRead=0
  while isAlive()and alive do
   if tab.Visible and os.clock()>=nextRead then
    nextRead=os.clock()+60
    local result,err=sendRequest("/v1/rankings")
    if not alive then break end
    if result then
     local changed=not data or data.generatedAt~=result.generatedAt
     data=result;if changed then render()end
    else status.Text=err end
   end
   if tab.Visible then
    local updated=data and tonumber(data.generatedAt)or 0
    status.Text=reportText.."\n"..(updated>0 and("Ranking atualizado às "..os.date("%H:%M",updated))or"Primeira classificação em preparação")
   end
   task.wait(2)
  end
 end)
 return controller
end

MountRanking(abas["Ranking"].container,Core,player,"Grátis")
end)()

    
    tabIcons["Créditos"]="❤️"
    ;(function()
        local creditsTab=CriarAba("Créditos","CRÉDITOS")
        local tab=Instance.new("ScrollingFrame",creditsTab)
        tab.Name="CreditsScroll";tab.Position=UDim2.fromOffset(0,8);tab.Size=UDim2.new(1,0,1,-16)
        tab.BackgroundTransparency=1;tab.BorderSizePixel=0;tab.CanvasSize=UDim2.fromOffset(0,400)
        tab.ScrollBarThickness=4;tab.ScrollingDirection=Enum.ScrollingDirection.Y
        tab.Active=true;tab.ScrollingEnabled=true
        local function text(value,y,height,size)
            local label=Instance.new("TextLabel",tab)
            label.Position=UDim2.fromOffset(20,y);label.Size=UDim2.new(1,-40,0,height)
            label.BackgroundTransparency=1;label.Text=value;label.TextColor3=Color3.fromRGB(238,238,242)
            label.Font=Enum.Font.GothamBold;label.TextSize=size;label.TextWrapped=true
            return label
        end
        local logo=Instance.new("ImageLabel",tab);logo.Size=UDim2.fromOffset(70,70)
        logo.Position=UDim2.new(.5,-35,0,24);logo.BackgroundTransparency=1
        logo.Image="rbxassetid://132397224962668";logo.ScaleType=Enum.ScaleType.Fit
        text("ARASAKA",106,32,22)
        text("Obrigado por fazer parte da nossa comunidade.",148,44,16)
        local invite="https://discord.gg/ZQtQBT7HVc"
        local link=Instance.new("TextBox",tab);link.Position=UDim2.new(0,20,0,208)
        link.Size=UDim2.new(1,-40,0,44);link.Text=invite;link.ClearTextOnFocus=false
        link.TextEditable=false;link.Font=Enum.Font.Gotham;link.TextSize=15
        link.TextColor3=Color3.fromRGB(215,215,225);link.BackgroundColor3=Color3.fromRGB(23,23,28);link.BorderSizePixel=0
        Instance.new("UICorner",link).CornerRadius=UDim.new(0,10)
        local copy=Instance.new("TextButton",tab);copy.Position=UDim2.new(0,20,0,268)
        copy.Size=UDim2.new(1,-40,0,46);copy.Text="COPIAR LINK DO DISCORD"
        copy.Font=Enum.Font.GothamBold;copy.TextSize=15;copy.TextColor3=Color3.new(1,1,1)
        copy.BackgroundColor3=Color3.fromRGB(185,32,53);copy.BorderSizePixel=0
        Instance.new("UICorner",copy).CornerRadius=UDim.new(0,10)
        local status=text("Entre no servidor para novidades e suporte.",326,54,14)
        Core:TrackConnection("UI",copy.Activated:Connect(function()
            playClickSound()
            local clipboard=setclipboard or toclipboard
            local ok=type(clipboard)=="function" and pcall(clipboard,invite)
            status.Text=ok and "Link copiado! Cole no Discord ou navegador." or "Cópia automática indisponível. Selecione o link acima para copiar."
        end))
    end)()


    abas["Início"].container.Visible = true
    abas["Início"].btn.BackgroundColor3 = Color3.fromRGB(45, 15, 18)
    abas["Início"].btn.TextColor3 = Color3.fromRGB(245, 245, 245)
    abas["Início"].title.TextColor3 = Color3.fromRGB(245, 245, 245)
    abas["Início"].line.Visible = true
    -- Resolve touch from the global input event, even when it begins on a card/label.
    ;(function()
        local scrollers=setmetatable({},{__mode="k"})
        local active,start,origin,drag,nativeEnabled
        local function owned(object)
            local gui=object:FindFirstAncestorOfClass("ScreenGui")
            return gui and gui.Name:sub(1,7)=="Arasaka"
        end
        local function shown(object)
            local p=object
            while p and p~=targetGui do
                if p:IsA("GuiObject")and not p.Visible then return false end
                if p:IsA("ScreenGui")and not p.Enabled then return false end
                p=p.Parent
            end
            return p==targetGui
        end
        local function overflow(object)
            local size,window=object.AbsoluteCanvasSize,object.AbsoluteWindowSize
            local direction=object.ScrollingDirection
            return ((direction==Enum.ScrollingDirection.Y or direction==Enum.ScrollingDirection.XY)and size.Y>window.Y+1)
                or((direction==Enum.ScrollingDirection.X or direction==Enum.ScrollingDirection.XY)and size.X>window.X+1)
        end
        local function nearest(object)
            while object and object~=targetGui do
                if scrollers[object]and object.ScrollingEnabled and shown(object)and overflow(object)then return object end
                object=object.Parent
            end
        end
        local function resolve(position)
            local ok,hits=pcall(function()return targetGui:GetGuiObjectsAtPosition(position.X,position.Y)end)
            if ok and type(hits)=="table"and #hits>0 then
                -- The front-most GUI also prevents dragging a list behind a modal.
                if not owned(hits[1])then return nil end
                return nearest(hits[1])
            end
            -- Geometry fallback for executors that cannot query GUI hit testing.
            local best,bestDepth,bestOrder=nil,-1,-math.huge
            for object in pairs(scrollers)do
                if object.Parent and object.ScrollingEnabled and shown(object)and overflow(object)then
                    local p,size=object.AbsolutePosition,object.AbsoluteWindowSize
                    if position.X>=p.X and position.X<=p.X+size.X and position.Y>=p.Y and position.Y<=p.Y+size.Y then
                        local ancestor,depth,inside=object.Parent,0,true
                        while ancestor and ancestor~=targetGui do
                            depth+=1
                            if ancestor:IsA("GuiObject")and ancestor.ClipsDescendants then
                                local q,z=ancestor.AbsolutePosition,ancestor.AbsoluteSize
                                if position.X<q.X or position.X>q.X+z.X or position.Y<q.Y or position.Y>q.Y+z.Y then inside=false;break end
                            end
                            ancestor=ancestor.Parent
                        end
                        local gui=object:FindFirstAncestorOfClass("ScreenGui");local order=gui and gui.DisplayOrder or 0
                        if inside and(order>bestOrder or(order==bestOrder and depth>bestDepth))then best,bestDepth,bestOrder=object,depth,order end
                    end
                end
            end
            return best
        end
        local function finish(input)
            if input and input~=drag then return end
            if active and active.Parent and nativeEnabled~=nil then active.ScrollingEnabled=nativeEnabled end
            active,start,origin,drag,nativeEnabled=nil,nil,nil,nil,nil
        end
        local function begin(input)
            if input.UserInputType~=Enum.UserInputType.Touch or drag then return end
            local object=resolve(input.Position)
            if not object then return end
            active,start,origin,drag=object,input.Position,object.CanvasPosition,input
        end
        local function move(input)
            if input~=drag or not active or not active.Parent then return end
            if not shown(active)then finish();return end
            local delta=input.Position-start
            if nativeEnabled==nil then
                if delta.Magnitude<6 then return end
                nativeEnabled=active.ScrollingEnabled;active.ScrollingEnabled=false
            end
            local direction=active.ScrollingDirection
            local horizontal=direction==Enum.ScrollingDirection.X or direction==Enum.ScrollingDirection.XY
            local vertical=direction==Enum.ScrollingDirection.Y or direction==Enum.ScrollingDirection.XY
            active.CanvasPosition=Vector2.new(
                horizontal and math.clamp(origin.X-delta.X,0,math.max(0,active.AbsoluteCanvasSize.X-active.AbsoluteWindowSize.X))or origin.X,
                vertical and math.clamp(origin.Y-delta.Y,0,math.max(0,active.AbsoluteCanvasSize.Y-active.AbsoluteWindowSize.Y))or origin.Y)
        end
        local function bind(object)
            if not object:IsA("ScrollingFrame")or scrollers[object]or not owned(object)then return end
            if object:GetAttribute("ArasakaNativeScroll") then return end
            scrollers[object]=true
            object.Active=true;object.ScrollingEnabled=true
            object.ElasticBehavior=Enum.ElasticBehavior.Never
            if UserInputService.TouchEnabled then object.ScrollBarThickness=math.max(6,object.ScrollBarThickness)end
        end
        for _,object in ipairs(targetGui:GetDescendants())do bind(object)end
        Core:TrackConnection("UI.Scroll",targetGui.DescendantAdded:Connect(function(object)
            if object:IsA("ScrollingFrame")then task.defer(function()if object.Parent then bind(object)end end)end
        end))
        Core:TrackConnection("UI.Scroll",UserInputService.InputBegan:Connect(begin))
        Core:TrackConnection("UI.Scroll",UserInputService.InputChanged:Connect(move))
        Core:TrackConnection("UI.Scroll",UserInputService.TouchMoved:Connect(move))
        Core:TrackConnection("UI.Scroll",UserInputService.InputEnded:Connect(finish))
        Core:TrackConnection("UI.Scroll",UserInputService.WindowFocusReleased:Connect(function()finish()end))
        Core.TouchScrollController={Begin=begin,Move=move,Finish=finish,Resolve=resolve}
        Core:AddCleanup("UI.Scroll",function()finish();Core.TouchScrollController=nil end)
    end)()


    Core:TrackConnection("UI", UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not gameProcessed and input.KeyCode == Enum.KeyCode.F1 and screenGui.Parent then
            screenGui.Enabled = not screenGui.Enabled
        end
    end))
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
    local calcOk, calcErr = Core:StartModule("Calculator")
    if not calcOk then warn("[ARASAKA][MODULE:Calculator] Falha:", calcErr) end
    Chat.Initialized = false
    Chat.Loading = false
    function Chat:Init()
        if self.Initialized or self.Loading then
            return
        end
        self.Loading = true
        Utils.PerfBegin("CHAT_LAZY_INIT")
        local ok, err = pcall(function()
            Chat:Build(tabChat, playClickSound)
        end)
        Utils.PerfEnd("CHAT_LAZY_INIT")
        self.Loading = false
        if ok then
            self.Initialized = true
             
        else
            warn("[ARASAKA][MODULE:Chat] Falha:", err)
        end
    end
    if Core then
        Core:RegisterModule("Chat", Chat)
    end
    local function EnsureChatLoaded()
        if Chat.Initialized or Chat.Loading then
            return
        end
        if Core then
            local okChat, errChat = Core:StartModule("Chat")
            if not okChat then
                warn("[ARASAKA][MODULE:Chat] Falha ao iniciar:", errChat)
            end
        else
            Chat:Init()
        end
    end
    local chatVisibilityConnection
    chatVisibilityConnection = tabChat:GetPropertyChangedSignal("Visible"):Connect(function()
        if tabChat.Visible then
            EnsureChatLoaded()
            if chatVisibilityConnection then
                chatVisibilityConnection:Disconnect()
                chatVisibilityConnection = nil
            end
        end
    end)
    if Core then
        Core:TrackConnection("ChatLoader", chatVisibilityConnection)
    end
    function Chat:Stop()
        Core:StopWorker("Chat.ConnectionGuard")
        Core:CleanupOwner("ChatLoader")
        Core:CleanupOwner("Chat")
        if self.Socket then
            pcall(function()
                if self.Socket.Close then self.Socket:Close() end
            end)
            self.Socket = nil
        end
        self.Loading = false
        self.Initialized = false
    end
    task.defer(EnsureChatLoaded)
    local introTop = Instance.new("Frame", tabInicio)
    introTop.Size = UDim2.new(1, -20, 0, 70)
