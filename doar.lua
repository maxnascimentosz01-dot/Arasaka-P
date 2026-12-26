-- doar.lua - Arasaka Premium tab file
    (function()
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

__ARASAKA_CHAIN("extras.lua")
