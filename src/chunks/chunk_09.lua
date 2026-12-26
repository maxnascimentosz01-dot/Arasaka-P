PetAutoSpin.PassiveNames = {Might = "Força", Fortitude = "Durabilidade", Swiftness = "Agilidade",
    Ferocity = "Ferocidade", Juggernaut = "Colosso", Frenzy = "Frenesi", Endurance = "Resistência"}
PetAutoSpin.StatNames = {strength = "Força", durability = "Durabilidade", agility = "Agilidade", damage = "Dano"}
function PetAutoSpin.number(value)
    return (string.format("%.2f", value):gsub("0+$", ""):gsub("%.$", ""):gsub("%.", ","))
end
function PetAutoSpin.effects(config, result)
    local lines = {}
    if type(result) ~= "table" then return lines end
    for _, definition in ipairs(config.ENCHANTMENTS) do
        if definition.Key == result.Key then
            local value = definition.Values[result.Tier]
            if type(value) ~= "number" then return lines end
            for _, stat in ipairs(definition.Stats) do
                local effect = definition.Kind == "Multiplier"
                    and ("×" .. PetAutoSpin.number(value) .. " (+" .. PetAutoSpin.number((value - 1) * 100) .. "%)")
                    or ("+" .. PetAutoSpin.number(value) .. "%")
                table.insert(lines, {stat = stat, text = (PetAutoSpin.StatNames[stat] or stat) .. " " .. effect})
            end
            return lines
        end
    end
    return lines
end
function PetAutoSpin.matches(result, key, targetTier)
    return type(result) == "table" and result.Key == key
        and type(result.Tier) == "number" and result.Tier % 1 == 0 and result.Tier >= 1 and result.Tier <= 4
        and result.Tier == targetTier
end
function PetAutoSpin.matchesAny(result, targets)
    for _, target in ipairs(targets) do
        if PetAutoSpin.matches(result, target.Key, target.Tier) then return true end
    end
    return false
end
function PetAutoSpin.run(ctx, pet, key, alive, targetTier)
    local attempts, rejects = 0, 0
    local targets = type(key)=="table" and key or {{Key=key,Tier=targetTier}}
    if #targets==0 then return false,"Selecione pelo menos uma passiva e nível.",attempts end
    for _,target in ipairs(targets) do
        if type(target)~="table" or type(target.Key)~="string" or not PetAutoSpin.PassiveNames[target.Key]
            or type(target.Tier)~="number" or target.Tier%1~=0 or target.Tier<1 or target.Tier>4 then
            return false,"Selecione o nível desejado da passiva.",attempts
        end
    end
    if ctx.pending then return false, "Aguarde o giro anterior terminar.", attempts end
    while alive() do
        if not ctx.owned(pet) then return false, "O pet saiu do seu inventário.", attempts end
        if PetAutoSpin.matchesAny(ctx.read(pet), targets) then return true, "Passiva desejada encontrada!", attempts end
        for _,target in ipairs(targets) do
            if not ctx.eligible(pet,target.Key) then return false,"Esta passiva não é compatível com o pet.",attempts end
        end
        local job = {done = false, pet = pet, key = key, tier = targetTier}
        ctx.pending = job
        ctx.spawn(function()
            job.ok, job.response = pcall(ctx.invoke, pet)
            job.done = true
        end)
        local deadline = ctx.clock() + 12
        while not job.done and alive() and ctx.clock() < deadline do ctx.wait(0.05) end
        if not job.done then
            -- Keep the lock: a timeout cannot cancel a server request.
            return false, alive() and "O jogo não respondeu. Aguarde antes de iniciar novamente." or "Auto Spin parado. O giro já enviado ainda pode terminar.", attempts
        end
        ctx.pending = nil
        if not job.ok or type(job.response) ~= "table" or type(job.response.Ok) ~= "boolean" then
            return false, "Resposta do giro não reconhecida. Auto Spin interrompido.", attempts
        end
        local response = job.response
        ctx.state(response.State)
        if response.Ok then
            attempts += 1
            rejects = 0
            local result = response.Result
            ctx.update(attempts, result)
            -- A successful server result is authoritative even before attributes
            -- replicate. Stop before any subsequent request can overwrite it.
            if PetAutoSpin.matchesAny(result, targets) or PetAutoSpin.matchesAny(ctx.read(pet), targets) then
                return true, "Passiva desejada encontrada!", attempts
            end
            if not alive() then return false, "Auto Spin parado.", attempts end
            if type(result) ~= "table" or type(result.Key) ~= "string" or type(result.Tier) ~= "number" then
                return false, "Giro sem resultado confirmado. Auto Spin interrompido.", attempts
            end
        else
            local reason = response.Reason
            if reason ~= "cooldown" and reason ~= "rateLimited" and reason ~= "busy" then
                return false, ctx.reason(reason), attempts
            end
            rejects += 1
            if rejects >= 5 then return false, "O jogo continua ocupado. Tente novamente em instantes.", attempts end
        end
        local retry = tonumber(response.RetryAfter) or 0
        if retry ~= retry or retry == math.huge or retry < 0 then retry = 1 end
        local untilAt = ctx.clock() + math.max(ctx.cooldown, retry) + 0.1
        while alive() and ctx.clock() < untilAt do
            if PetAutoSpin.matchesAny(ctx.read(pet), targets) then return true, "Passiva desejada encontrada!", attempts end
            ctx.wait(0.05)
        end
    end
    return false, "Auto Spin parado.", attempts
end

local function MountPetAutoSpin(questScroll, Core, player, ReplicatedStorage, targetGui, playClickSound)
    local config, api
    local loaded, loadError = pcall(function()
        config = require(ReplicatedStorage.shared.config.PetEnchantConfig)
    end)
    -- Use the supplied module's read-only rules locally. Calling exported
    -- Instance helpers from an executor can inherit incompatible capabilities.
    api = {}
    function api.IsOwnedPet(owner, pet)
        if typeof(pet) ~= "Instance" or not pet:IsA("StringValue") then return false end
        local rarity = pet.Parent
        local folder = rarity and rarity.Parent
        return folder ~= nil and folder.Name == "petsFolder" and folder.Parent == owner
    end
    function api.GetDefinition(key)
        for _, definition in ipairs(config.ENCHANTMENTS) do if definition.Key == key then return definition end end
    end
    function api.Read(pet)
        local key, tier = pet:GetAttribute(config.ENCHANT_ATTRIBUTE), pet:GetAttribute(config.TIER_ATTRIBUTE)
        if type(key) == "string" and api.GetDefinition(key) and type(tier) == "number"
            and tier % 1 == 0 and tier >= 1 and tier <= #config.TIERS then return {Key = key, Tier = tier} end
    end
    function api.IsEligible(pet, definition)
        local perks = pet:FindFirstChild("perksFolder")
        if perks then
            for _, name in ipairs(definition.Stats) do
                local stat = perks:FindFirstChild(name)
                if stat and (stat:IsA("IntValue") or stat:IsA("NumberValue")) and stat.Value > 0 then return true end
            end
        end
        return false
    end
    function api.DescribeName(result)
        local tier = config.TIERS[result.Tier]
        return (PetAutoSpin.PassiveNames[result.Key] or tostring(result.Key)) .. " · Nível " .. (tier and tier.Numeral or tostring(result.Tier))
    end
    function api.DescribeStats(definition)
        local labels = {}
        for _, name in ipairs(definition.Stats) do table.insert(labels, PetAutoSpin.StatNames[name] or name) end
        return table.concat(labels, " e ")
    end
    function api.GetTierColor(tier) return config.TIERS[tier] and config.TIERS[tier].Color or Color3.new(1, 1, 1) end
    local statIcons = {strength = "rbxassetid://3552034095", durability = "rbxassetid://3851027485",
        agility = "rbxassetid://3206589902", damage = "rbxassetid://3649607608"}
    -- Resolve the same image catalog used by the game's enchantment UI.
    pcall(function()
        local priceTypes = ReplicatedStorage.shared.catalogs.priceTypes
        for stat in pairs(statIcons) do
            local entry = priceTypes:FindFirstChild(config.STAT_LABELS[stat])
            local image = entry and entry:FindFirstChild("image")
            if image and (image:IsA("ImageLabel") or image:IsA("ImageButton")) and image.Image ~= "" then statIcons[stat] = image.Image end
        end
    end)
    local C = {red = Color3.fromRGB(180,30,30), white = Color3.fromRGB(245,245,245),
        gray = Color3.fromRGB(180,180,180), bg = Color3.fromRGB(10,10,10),
        card = Color3.fromRGB(14,14,14), selected = Color3.fromRGB(45,15,18),
        green = Color3.fromRGB(40,160,40), line = Color3.fromRGB(42,42,42)}
    local mounted, busy, stopRequested = true, false, false
    local selectedPet, selectedKey, selectedTier, popup = nil, nil, nil, nil
    local selectedTargets = {}
    local function targetList()
        local list={}
        for key,tiers in pairs(selectedTargets) do
            for tier,enabled in pairs(tiers) do if enabled then table.insert(list,{Key=key,Tier=tier}) end end
        end
        table.sort(list,function(a,b)return a.Key==b.Key and a.Tier<b.Tier or a.Key<b.Key end)
        return list
    end
    local connections, popupConnections = {}, {}
    local ids, nextId = setmetatable({}, {__mode = "k"}), 0
    local lastResult, spinBalance, refreshPopup, clearGrid = nil, nil, nil, nil
    local function mk(class, props, parent)
        local object = Instance.new(class)
        object:SetAttribute("ArasakaPetSpinUI", true)
        for name, value in pairs(props or {}) do object[name] = value end
        -- Match the enchantment inventory heading in both panels.
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            object.Font = Enum.Font.GothamBold
            object.TextSize = 15
        end
        object.Parent = parent
        return object
    end
    local function corner(object, radius) mk("UICorner", {CornerRadius = UDim.new(0, radius or 6)}, object) end
    local function connect(signal, fn, temporary)
        local c = signal:Connect(fn)
        table.insert(temporary and popupConnections or connections, c)
        return c
    end
    local function text(parent, value, pos, size, color, fontSize)
        return mk("TextLabel", {Position = pos, Size = size, BackgroundTransparency = 1,
            Text = value, TextColor3 = color or C.white, Font = Enum.Font.GothamMedium,
            TextSize = fontSize or 11, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd}, parent)
    end
    local function button(parent, value, pos, size, color)
        local b = mk("TextButton", {Position = pos, Size = size, Text = value,
            BackgroundColor3 = color or C.card, TextColor3 = C.white, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 11}, parent)
        corner(b)
        return b
    end
    local function statIcon(parent, stat, x, y, size)
        return mk("ImageLabel", {Name = "PassivaIcon_" .. stat, Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(size or 14, size or 14), BackgroundTransparency = 1,
            Image = statIcons[stat] or "", ScaleType = Enum.ScaleType.Fit}, parent)
    end
    local function owned(pet) return loaded and pet ~= nil and api.IsOwnedPet(player, pet) end
    local function read(pet) return owned(pet) and api.Read(pet) or nil end
    local function describe(result)
        if not result then return "Sem passiva" end
        local ok, name = pcall(api.DescribeName, result)
        return ok and name or "Sem passiva"
    end
    local function eligible(pet, key)
        if not owned(pet) then return false end
        local definition = api.GetDefinition(key)
        return definition ~= nil and api.IsEligible(pet, definition)
    end
    local card = mk("Frame", {Name = "ArasakaPetAutoSpin", LayoutOrder = 0,
        Size = UDim2.new(1, -6, 0, 128), BackgroundTransparency = 1, BorderSizePixel = 0}, questScroll)
    corner(card)
    -- Neutral section header matches Auto Quest below.
    local sectionTitle=text(card,"📖 AUTO SPIN // PASSIVAS DOS PETS",UDim2.fromOffset(0,8),UDim2.new(1,-6,0,21),Color3.fromRGB(244,247,252),14)
    sectionTitle.TextSize=14
    local summary = text(card, "Escolha o pet e as passivas no inventário.", UDim2.fromOffset(12, 33), UDim2.new(1, -24, 0, 19), C.gray, 10)
    local open = button(card, "ABRIR INVENTÁRIO DE ENCANTAMENTO", UDim2.fromOffset(12, 65), UDim2.new(1, -24, 0, 34), C.selected)
    summary.Font,summary.TextSize=Enum.Font.Gotham,14
    summary.Position,summary.Size=UDim2.fromOffset(0,33),UDim2.new(1,-6,0,36)
    summary.TextWrapped=true
    open.Position,open.Size=UDim2.fromOffset(0,79),UDim2.new(1,-6,0,38)
    open.BackgroundColor3,open.TextSize=Color3.fromRGB(31,41,55),14
    local function status(message, success)
        if not mounted then return end
        summary.Text = message
        summary.TextColor3 = success and C.green or C.gray
        if refreshPopup then refreshPopup() end
    end
    if not loaded then
        status("Encantamento indisponível nesta versão do jogo.")
        warn("[ARASAKA][PET SPIN]", loadError)
        return function() mounted = false end
    end
    local messages = {
        noSpins = "Seus giros acabaram. Auto Spin parado.", tooFar = "Aproxime-se da máquina de encantamento.",
        notOwned = "O pet não está mais no seu inventário.", tradeLocked = "O pet está preso em uma troca.",
        noStats = "O pet não tem atributos compatíveis.", hidden = "Este pet ainda não pode ser encantado.",
        disabled = "O encantamento está desativado no jogo.", notReady = "Seus dados ainda estão carregando.",
        empty = "Selecione um pet.", invalidRequest = "O jogo recusou o pedido de giro.",
    }
    local ctx = {owned = owned, read = read, eligible = eligible, cooldown = math.max(1, tonumber(config.SPIN_COOLDOWN) or 1),
        spawn = task.spawn, clock = os.clock, wait = task.wait,
        reason = function(reason) return messages[reason] or ("Giro recusado pelo jogo: " .. tostring(reason)) end,
        invoke = function(pet)
            local events = ReplicatedStorage:FindFirstChild("rEvents")
            local remote = events and events:FindFirstChild(config.REMOTE_NAME)
            if not remote or not remote:IsA("RemoteFunction") then error("petEnchantRemote indisponível") end
            return remote:InvokeServer("spin", pet)
        end,
        state = function(state)
            if type(state) == "table" and type(state.Spins) == "number" then spinBalance = state.Spins end
        end,
        update = function(attempts, result)
            lastResult = result
            status(string.format("Giro %d // %s", attempts, describe(result)))
        end,
    }
    local function stop()
        stopRequested = true
        if busy then status("Parando após o giro que já foi enviado...") end
    end
    local function start()
        if busy then return end
        if ctx.pending then
            if not ctx.pending.done then status("Aguarde a resposta do giro anterior."); return end
            local job = ctx.pending
            ctx.pending = nil
            -- Check the late result before permitting another request.
            if job.pet == selectedPet and job.ok and type(job.response) == "table" and job.response.Ok then
                lastResult = job.response.Result
                if PetAutoSpin.matchesAny(lastResult, targetList()) then status("Passiva desejada encontrada!", true); return end
            end
        end
        local pet, targets = selectedPet, targetList()
        if not owned(pet) then status("Selecione uma cópia do pet no inventário."); return end
        if #targets==0 then status("Marque uma ou mais passivas e níveis."); return end
        for _,target in ipairs(targets) do
            if not eligible(pet,target.Key) then status("Selecione passivas compatíveis com este pet."); return end
        end
        if PetAutoSpin.matchesAny(read(pet),targets) then status("Este pet já tem uma das passivas escolhidas.",true); return end
        busy, stopRequested, lastResult = true, false, nil
        status("Auto Spin iniciado // " .. pet.Name .. " // ALVOS SELECIONADOS: " .. #targets)
        local started = Core:StartWorker("Enchantments.PetAutoSpin", function(isAlive)
            local ok, success, message = pcall(PetAutoSpin.run, ctx, pet, targets, function()
                return mounted and busy and not stopRequested and isAlive() and Core:IsAlive()
            end)
            busy = false
            if not ok then status("Erro ao girar. Auto Spin interrompido."); warn("[ARASAKA][PET SPIN]", success)
            else status(message, success) end
        end)
        if not started then busy = false; status("Não foi possível iniciar o Auto Spin.") end
    end
    local function closePopup()
        stop()
        refreshPopup = nil
        if clearGrid then clearGrid(); clearGrid = nil end
        for _, c in ipairs(popupConnections) do c:Disconnect() end
        popupConnections = {}
        if popup then popup:Destroy(); popup = nil end
    end
    local function openInventory()
        if popup then return end
        popup = mk("ScreenGui", {AutoLocalize=false,Name = "ArasakaEnchantInventory", ResetOnSpawn = false,
            IgnoreGuiInset = true, DisplayOrder = 8500, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, targetGui)
        local shade = button(popup, "", UDim2.new(), UDim2.fromScale(1, 1), Color3.new(0, 0, 0))
        shade.BackgroundTransparency = 0.3
        local panel = mk("Frame", {Name = "EnchantInventoryPanel", AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(800, 600), BackgroundColor3 = C.bg, BorderSizePixel = 0}, popup)
        corner(panel); mk("UIStroke", {Color = C.red}, panel)
        local scale = mk("UIScale", {}, panel)
        local function resize()
            local camera = workspace.CurrentCamera
            if camera then scale.Scale = math.max(0.25, math.min(1, (camera.ViewportSize.X - 24) / 800, (camera.ViewportSize.Y - 24) / 600)) end
        end
        resize()
        if workspace.CurrentCamera then connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), resize, true) end
        mk("ImageLabel", {Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(34, 34), BackgroundTransparency = 1,
            Image = "rbxassetid://132397224962668", ScaleType = Enum.ScaleType.Fit}, panel)
        text(panel, "ARASAKA // INVENTÁRIO DE ENCANTAMENTO", UDim2.fromOffset(58, 9), UDim2.fromOffset(660, 22), C.white, 15).Font = Enum.Font.GothamBold
        text(panel, "Escolha o pet e marque as passivas e níveis aceitos.", UDim2.fromOffset(58, 33), UDim2.fromOffset(690, 22), C.gray, 15)
        local close = button(panel, "×", UDim2.new(1, -44, 0, 12), UDim2.fromOffset(30, 30), C.selected)
        connect(close.Activated, closePopup, true)
        local search = mk("TextBox", {Name = "PetSearch", Position = UDim2.fromOffset(12, 65), Size = UDim2.fromOffset(494, 30),
            BackgroundColor3 = C.card, TextColor3 = C.white, PlaceholderColor3 = C.gray, PlaceholderText = "Buscar pet...",
            Text = "", ClearTextOnFocus = false, Font = Enum.Font.Gotham, TextSize = 11, BorderSizePixel = 0}, panel)
        corner(search)
        local grid = mk("ScrollingFrame", {Name = "EnchantPetsGrid", Position = UDim2.fromOffset(12, 105),
            Size = UDim2.fromOffset(494, 433), BackgroundTransparency = 1, BorderSizePixel = 0,
            Active = true, ScrollingEnabled = true, ScrollingDirection = Enum.ScrollingDirection.Y,
            ElasticBehavior = Enum.ElasticBehavior.Never,
            ScrollBarThickness = UserInputService.TouchEnabled and 7 or 4, ScrollBarImageColor3 = C.red,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, panel)
        mk("UIGridLayout", {CellSize = UDim2.fromOffset(238, 173), CellPadding = UDim2.fromOffset(7, 7), SortOrder = Enum.SortOrder.LayoutOrder}, grid)
        local pageText = text(panel, "", UDim2.fromOffset(14, 554), UDim2.fromOffset(340, 25), C.gray, 10)
        local back = button(panel, "<", UDim2.fromOffset(405, 550), UDim2.fromOffset(44, 29))
        local nextButton = button(panel, ">", UDim2.fromOffset(462, 550), UDim2.fromOffset(44, 29))
        local detail = mk("Frame", {Position = UDim2.fromOffset(518, 65), Size = UDim2.fromOffset(270, 523), BackgroundColor3 = C.card, BorderSizePixel = 0}, panel)
        corner(detail)
        local petLabel = text(detail, "NENHUM PET SELECIONADO", UDim2.fromOffset(12, 10), UDim2.new(1, -24, 0, 22), C.white, 12)
        petLabel.Font = Enum.Font.GothamBold
        local currentLabel = text(detail, "", UDim2.fromOffset(12, 36), UDim2.new(1, -24, 0, 36), C.gray, 15)
        currentLabel.TextWrapped, currentLabel.TextTruncate = true, Enum.TextTruncate.None
        local detailEffects = {}
        for i = 1, 2 do
            detailEffects[i] = {icon = statIcon(detail, "strength", 12, 75 + (i - 1) * 20, 14),
                label = text(detail, "", UDim2.fromOffset(32, 74 + (i - 1) * 20), UDim2.new(1, -44, 0, 21), C.green, 10)}
            detailEffects[i].icon.Visible = false
        end
        text(detail, "PASSIVA E NÍVEL", UDim2.fromOffset(12, 116), UDim2.new(1, -24, 0, 40), C.red, 9)
        local tree = mk("ScrollingFrame", {Name = "PastasDePassivas", Position = UDim2.fromOffset(10, 151),
            Size = UDim2.new(1, -20, 0, 243), BackgroundTransparency = 1, BorderSizePixel = 0,
            Active = true, ScrollingEnabled = true, ElasticBehavior = Enum.ElasticBehavior.Never,
            ScrollBarThickness = UserInputService.TouchEnabled and 7 or 3, ScrollBarImageColor3 = C.red, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y}, detail)
        mk("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, tree)
        mk("UIPadding", {PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 6)}, tree)
        local folders, expandedKey = {}, selectedKey
        local paintFolders
        for i, definition in ipairs(config.ENCHANTMENTS) do
            local key = definition.Key
            local folder = mk("Frame", {Name = "Pasta_" .. key, LayoutOrder = i,
                Size = UDim2.new(1, -2, 0, 32), BackgroundTransparency = 1}, tree)
            local header = button(folder, "", UDim2.new(), UDim2.new(1, 0, 0, 32))
            local arrow = text(header, "▸", UDim2.fromOffset(6, 5), UDim2.fromOffset(14, 20), C.red, 13)
            for j, stat in ipairs(definition.Stats) do statIcon(header, stat, 23 + (j - 1) * 18, 8, 16) end
            local title = text(header, key == "Ferocity" and "Dano / Ferocidade" or (PetAutoSpin.PassiveNames[key] or key),
                UDim2.fromOffset(64, 5), UDim2.new(1, -70, 0, 24), C.white, 15)
            local levels = mk("Frame", {Name = "Niveis", Position = UDim2.fromOffset(8, 38),
                Size = UDim2.new(1, -8, 0, 280), BackgroundTransparency = 1, Visible = false}, folder)
            local tierRows = {}
            for tier, tierConfig in ipairs(config.TIERS) do
                local desiredTier = tier
                local row = button(levels, "", UDim2.fromOffset(0, (tier - 1) * 70), UDim2.new(1, 0, 0, 66), C.bg)
                row.Name = "EscolherNivel_" .. tostring(tier)
                local levelName = text(row, (PetAutoSpin.PassiveNames[key] or key) .. " " .. tierConfig.Numeral,
                    UDim2.fromOffset(8, 3), UDim2.new(1, -16, 0, 23), tierConfig.Color, 10)
                levelName.Name="PassiveTierTitle"
                local effects = PetAutoSpin.effects(config, {Key = key, Tier = tier})
                for effectIndex, effect in ipairs(effects) do
                    local y = 27 + (effectIndex - 1) * 19
                    statIcon(row, effect.stat, 7, y, 16)
                    text(row, effect.text, UDim2.fromOffset(29, y - 2), UDim2.new(1, -36, 0, 21), C.green, 15)
                end
                tierRows[tier] = row
                connect(row.Activated, function()
                    if busy or not eligible(selectedPet, key) then return end
                    playClickSound()
                    selectedKey, selectedTier = key, desiredTier
                    selectedTargets[key]=selectedTargets[key] or {}
                    selectedTargets[key][desiredTier]=not selectedTargets[key][desiredTier]
                    status("ALVOS SELECIONADOS: " .. #targetList() .. " // para ao obter qualquer um")
                end, true)
            end
            folders[key] = {root = folder, header = header, arrow = arrow, title = title, levels = levels, rows = tierRows}
            connect(header.Activated, function()
                playClickSound()
                if expandedKey == key then expandedKey = nil else expandedKey = key end
                paintFolders()
                if expandedKey then
                    task.defer(function()
                        if folder.Parent and tree.Parent then
                            tree.CanvasPosition = Vector2.new(0, math.max(0, folder.AbsolutePosition.Y - tree.AbsolutePosition.Y + tree.CanvasPosition.Y - 2))
                        end
                    end)
                end
            end, true)
        end
        paintFolders = function()
            for key, folder in pairs(folders) do
                local expanded, allowed = expandedKey == key, eligible(selectedPet, key)
                folder.levels.Visible = expanded
                folder.root.Size = UDim2.new(1, -2, 0, expanded and 318 or 32)
                folder.arrow.Text = expanded and "▾" or "▸"
                local selectedCount=0
                for _,enabled in pairs(selectedTargets[key] or {}) do if enabled then selectedCount+=1 end end
                folder.header.BackgroundColor3 = selectedCount>0 and C.selected or C.bg
                folder.title.Text=(key=="Ferocity" and "Dano / Ferocidade" or PetAutoSpin.PassiveNames[key] or key)..(selectedCount>0 and (" ["..selectedCount.."]") or "")
                folder.title.TextColor3 = allowed and C.white or C.gray
                for tier, row in pairs(folder.rows) do
                    local checked=selectedTargets[key] and selectedTargets[key][tier]
                    row.BackgroundColor3 = checked and C.selected or C.bg
                    local title=row:FindFirstChild("PassiveTierTitle")
                    if title then title.Text=(checked and "☑ " or "☐ ")..(PetAutoSpin.PassiveNames[key] or key).." "..config.TIERS[tier].Numeral end
                    row.AutoButtonColor = allowed and not busy
                end
            end
        end
        paintFolders()
        local resultLabel = text(detail, summary.Text, UDim2.fromOffset(12, 401), UDim2.new(1, -24, 0, 44), C.gray, 10)
        resultLabel.TextWrapped, resultLabel.TextTruncate = true, Enum.TextTruncate.None
        local spinLabel = text(detail, "", UDim2.fromOffset(12, 450), UDim2.new(1, -24, 0, 19), C.gray, 10)
        local auto = button(detail, "AUTO SPIN: OFF", UDim2.fromOffset(12, 477), UDim2.new(1, -96, 0, 36), C.red)
        local halt = button(detail, "PARAR", UDim2.new(1, -79, 0, 477), UDim2.fromOffset(67, 36), C.selected)
        connect(auto.Activated, function() playClickSound(); if busy then stop() else start() end end, true)
        connect(halt.Activated, stop, true)
        local page, renderedCards, gridConnections = 1, {}, {}
        clearGrid = function()
            for _, c in ipairs(gridConnections) do c:Disconnect() end
            gridConnections = {}
        end
        local rankColors = {Basic = Color3.fromRGB(60, 65, 72), Advanced = Color3.fromRGB(52, 117, 89),
            Rare = Color3.fromRGB(55, 105, 170), Epic = Color3.fromRGB(118, 66, 174),
            Unique = Color3.fromRGB(178, 116, 47)}
        local function refreshDetails()
            petLabel.Text = owned(selectedPet) and selectedPet.Name or "NENHUM PET SELECIONADO"
            local selectedId = selectedPet and ids[selectedPet]
            currentLabel.Text = (selectedId and ("Cópia #" .. selectedId .. " // ") or "") .. describe(lastResult or read(selectedPet))
            local effects = PetAutoSpin.effects(config, lastResult or read(selectedPet))
            for i, pair in ipairs(detailEffects) do
                local effect = effects[i]
                pair.icon.Visible = effect ~= nil
                pair.label.Text = effect and effect.text or ""
                if effect then pair.icon.Image = statIcons[effect.stat] or "" end
            end
            resultLabel.Text, resultLabel.TextColor3 = summary.Text, summary.TextColor3
            spinLabel.Text = spinBalance ~= nil and ("GIROS RESTANTES: " .. spinBalance) or "Usa os giros do jogo."
            auto.Text = busy and "AUTO SPIN: ON" or "AUTO SPIN: OFF"
            auto.BackgroundColor3 = busy and C.green or C.red
            paintFolders()
            for pet, pair in pairs(renderedCards) do
                pair[1].Color = pet == selectedPet and C.red or pair[2]
            end
        end
        local function render()
            for _, c in ipairs(gridConnections) do c:Disconnect() end
            gridConnections, renderedCards = {}, {}
            for _, child in ipairs(grid:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
            local entries, folder = {}, player:FindFirstChild("petsFolder")
            if folder then
                for _, rarity in ipairs(folder:GetChildren()) do
                    for _, pet in ipairs(rarity:GetChildren()) do
                        if owned(pet) and pet.Name:lower():find(search.Text:lower(), 1, true) then
                            if not ids[pet] then nextId += 1; ids[pet] = nextId end
                            table.insert(entries, pet)
                        end
                    end
                end
            end
            table.sort(entries, function(a, b) if a.Name == b.Name then return ids[a] < ids[b] end return a.Name:lower() < b.Name:lower() end)
            local pages = math.max(1, math.ceil(#entries / 18))
            page = math.clamp(page, 1, pages)
            for i = (page - 1) * 18 + 1, math.min(page * 18, #entries) do
                local pet = entries[i]
                local b = button(grid, "", UDim2.new(), UDim2.new())
                b.LayoutOrder = i
                local color = rankColors[pet.Parent.Name] or C.line
                local outline = mk("UIStroke", {Color = color, Thickness = 1.5}, b)
                renderedCards[pet] = {outline, color}
                mk("ImageLabel", {Position = UDim2.new(0.5, -30, 0, 3), Size = UDim2.fromOffset(60, 58),
                    BackgroundTransparency = 1, Image = pet.Value, ScaleType = Enum.ScaleType.Fit}, b)
                text(b, "#" .. ids[pet], UDim2.fromOffset(5, 4), UDim2.fromOffset(55, 21), C.gray, 9)
                local level = pet:FindFirstChild("level")
                local lv = text(b, "Nv. " .. tostring(level and level.Value or 1), UDim2.new(1, -65, 0, 4), UDim2.fromOffset(60, 21), C.gray, 9)
                lv.TextXAlignment = Enum.TextXAlignment.Right
                local name = text(b, pet.Name, UDim2.fromOffset(5, 63), UDim2.new(1, -10, 0, 32), C.white, 10)
                name.TextWrapped, name.TextTruncate = true, Enum.TextTruncate.None
                local result = read(pet)
                text(b, describe(result), UDim2.fromOffset(5, 96), UDim2.new(1, -10, 0, 22), result and api.GetTierColor(result.Tier) or C.gray, 9)
                for index, effect in ipairs(PetAutoSpin.effects(config, result)) do
                    local y = 122 + (index - 1) * 23
                    statIcon(b, effect.stat, 5, y, 18)
                    text(b, effect.text, UDim2.fromOffset(29, y - 1), UDim2.new(1, -34, 0, 22), C.green, 9)
                end
                table.insert(gridConnections, b.Activated:Connect(function()
                    if busy or not owned(pet) then return end
                    playClickSound(); selectedPet = pet; lastResult = nil
                    for key in pairs(selectedTargets) do if not eligible(pet,key) then selectedTargets[key]=nil end end
                    if selectedKey and not eligible(pet, selectedKey) then selectedKey, selectedTier = nil, nil end
                    status("Pet selecionado: " .. pet.Name .. " // cópia #" .. ids[pet])
                end))
            end
            pageText.Text = string.format("%d PETS // PÁGINA %d/%d", #entries, page, pages)
            refreshDetails()
        end
        refreshPopup = refreshDetails
        connect(search:GetPropertyChangedSignal("Text"), function() page = 1; render() end, true)
        connect(back.Activated, function() page -= 1; grid.CanvasPosition = Vector2.zero; render() end, true)
        connect(nextButton.Activated, function() page += 1; grid.CanvasPosition = Vector2.zero; render() end, true)
        connect(popup.Destroying, function()
            for _, c in ipairs(gridConnections) do c:Disconnect() end
        end, true)
        local folder = player:FindFirstChild("petsFolder")
        if folder then
            connect(folder.DescendantAdded, function(obj) if obj:IsA("StringValue") and owned(obj) then render() end end, true)
            connect(folder.DescendantRemoving, function(obj)
                if obj == selectedPet then stop(); selectedPet = nil; lastResult = nil end
                if obj:IsA("StringValue") then task.defer(function() if popup then render() end end) end
            end, true)
        end
        render()
    end
    connect(open.Activated, function() playClickSound(); openInventory() end)
    local function cleanup()
        mounted, stopRequested = false, true
        Core:StopWorker("Enchantments.PetAutoSpin")
        closePopup()
        for _, c in ipairs(connections) do c:Disconnect() end
    end
    Core:AddCleanup("PetAutoSpin", cleanup)
    connect(card.Destroying, cleanup)
    return cleanup
end

            Enchantments.StopPetAutoSpin = MountPetAutoSpin(questScroll, Core, player, ReplicatedStorage, targetGui, playClickSound)
        end)()
        local title = Instance.new("TextLabel", questScroll)
        title.LayoutOrder = 1
        title.Size = UDim2.new(1, -6, 0, 34)
        title.BackgroundTransparency = 1
        title.Text = "📖 AUTO QUEST // ENCHANTAMENTOS"
        title.TextColor3 = Color3.fromRGB(244, 247, 252)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 14
        title.TextXAlignment = Enum.TextXAlignment.Left
        local status = Instance.new("TextLabel", questScroll)
        status.LayoutOrder = 2
        status.Size = UDim2.new(1, -6, 0, 76)
        status.BackgroundColor3 = Color3.fromRGB(20, 27, 39)
        status.BorderSizePixel = 0
        status.Text = "Status: aguardando ativação"
        status.TextWrapped = true
        status.TextColor3 = Color3.fromRGB(170, 170, 170)
        status.Font = Enum.Font.Gotham
        status.TextSize = 15
        status.TextXAlignment = Enum.TextXAlignment.Left
        Instance.new("UICorner", status).CornerRadius = UDim.new(0, 3)
        local statusPadding=Instance.new("UIPadding",status)
        statusPadding.PaddingLeft=UDim.new(0,10);statusPadding.PaddingRight=UDim.new(0,10)
        statusPadding.PaddingTop=UDim.new(0,8);statusPadding.PaddingBottom=UDim.new(0,8)
        local btnAutoQuest = Instance.new("TextButton", questScroll)
        btnAutoQuest.LayoutOrder = 3
        btnAutoQuest.Size = UDim2.new(1, -6, 0, 38)
        btnAutoQuest.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
        btnAutoQuest.BorderSizePixel = 0
        btnAutoQuest.Text = "AUTO QUEST: OFF 🔴"
        btnAutoQuest.TextColor3 = Color3.fromRGB(255, 255, 255)
        btnAutoQuest.Font = Enum.Font.GothamBold
        btnAutoQuest.TextSize = 12
        Instance.new("UICorner", btnAutoQuest).CornerRadius = UDim.new(0, 3)
        local questNames = {
            "Arcane Slayer", "Mystic Evolution", "Charmed Brawler",
            "Spellbound Reps", "Rune Agility", "Rune Durability",
        }
        local questSelection = Enchantments.QuestSelection or {}
        Enchantments.QuestSelection = questSelection
        for _, name in ipairs(questNames) do
            if questSelection[name] == nil then questSelection[name] = true end
        end
        local function isQuestSelected(quest)
            return quest ~= nil and questSelection[quest.Name] == true
        end
        local selectButton = Instance.new("TextButton", questScroll)
        selectButton.Name = "ConfigureEnchantQuests"
        selectButton.LayoutOrder = 4
        selectButton.Size = UDim2.new(1, -6, 0, 34)
        selectButton.BackgroundColor3 = Color3.fromRGB(33, 44, 59)
        selectButton.TextColor3 = Color3.fromRGB(240, 240, 240)
        selectButton.Font = Enum.Font.GothamBold
        selectButton.TextSize = 11
        Instance.new("UICorner", selectButton).CornerRadius = UDim.new(0, 3)
        local selectPanel = Instance.new("Frame", questScroll)
        selectPanel.Name = "EnchantQuestSelection"
        selectPanel.LayoutOrder = 5
        selectPanel.Size = UDim2.new(1, -6, 0, 260)
        selectPanel.BackgroundTransparency = 1
        selectPanel.Visible = false
        local selectLayout = Instance.new("UIListLayout", selectPanel)
        selectLayout.Padding = UDim.new(0, 4)
        selectLayout.SortOrder = Enum.SortOrder.LayoutOrder
        local rows = {}
        local function paintSelection()
            local count = 0
            for _, name in ipairs(questNames) do
                local enabled = questSelection[name] == true
                if enabled then count += 1 end
                local row = rows[name]
                if row then
                    row.Text = (enabled and "[✓] FAZER  //  " or "[×] IGNORAR  //  ") .. name
                    row.BackgroundColor3 = enabled and Color3.fromRGB(28, 85, 28) or Color3.fromRGB(35, 18, 18)
                end
            end
            selectButton.Text = string.format("CONFIGURAR QUESTS // %d/%d SELECIONADAS", count, #questNames)
        end
        local function selectionRow(text, order)
            local button = Instance.new("TextButton", selectPanel)
            button.LayoutOrder = order
            button.Size = UDim2.new(1, 0, 0, 29)
            button.BorderSizePixel = 0
            button.BackgroundColor3 = Color3.fromRGB(33, 44, 59)
            button.TextColor3 = Color3.fromRGB(240, 240, 240)
            button.Font = Enum.Font.GothamBold
            button.TextSize = 10
            button.Text = text
            Instance.new("UICorner", button).CornerRadius = UDim.new(0, 3)
            return button
        end
        for i, name in ipairs(questNames) do
            local questName = name
            local row = selectionRow(name, i)
            rows[questName] = row
            row.Activated:Connect(function()
                playClickSound()
                questSelection[questName] = not questSelection[questName]
                paintSelection()
            end)
        end
        selectionRow("MARCAR TODAS", 7).Activated:Connect(function()
            for _, name in ipairs(questNames) do questSelection[name] = true end
            paintSelection()
        end)
        selectionRow("DESMARCAR TODAS", 8).Activated:Connect(function()
            for _, name in ipairs(questNames) do questSelection[name] = false end
            paintSelection()
        end)
        selectButton.Activated:Connect(function()
            playClickSound()
            selectPanel.Visible = not selectPanel.Visible
        end)
        paintSelection()
        local AUTO = false
        local runToken = 0
        local blockedQuest = nil
        local sessionOwnsFarm = false
        local questBossTeamInUse=false
        local questReleaseBusy = false
        local questReturnPending=false
        local MACHINE_POWER = Vector3.new(-52, 38, 14)
        local MACHINE_AGILITY = Vector3.new(45, 5, 1935)
        local BLUE_BIRDIE = "Blue Birdie"
        local questMachineTeleported = false
        local function jumpForQuest()
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not hum or not root or hum.Health <= 0 then return false end
            pcall(function()
                hum.Sit = false
                hum.Jump = true
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end)
            pcall(function()
                local v = root.AssemblyLinearVelocity
                root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, 28), v.Z)
            end)
            task.wait(0.18)
            return true
        end
        local rEvents = ReplicatedStorage:WaitForChild("rEvents")
        local questsEvent = rEvents:WaitForChild("questsEvent")
        local brawlEvent = rEvents:FindFirstChild("brawlEvent")
        local evolveEvent = rEvents:FindFirstChild("petEvolveEvent")
        local sellPetEvent = rEvents:FindFirstChild("sellPetEvent")
        local petShopRemote = rEvents:FindFirstChild("cPetShopRemote")
            or ReplicatedStorage:FindFirstChild("cPetShopRemote")
        local questWorkDeadline = math.huge
        local QUEST_MAX_SECONDS = 35
        local QUEST_RETRY_COOLDOWN = 8
        local questRetryAfter = 0
        local function setStatus(text)
            status.Text = "Status: " .. tostring(text)
             
        end
        local function getQuestFolder()
            local quests = player:FindFirstChild("Quests")
            return quests and quests:FindFirstChild("Enchant Quests")
        end
        local function getActiveQuest()
            local folder = getQuestFolder()
            if not folder then return nil end
            for _, quest in ipairs(folder:GetChildren()) do
                if quest:IsA("Folder") and quest:FindFirstChild("originalQuest") and isQuestSelected(quest) then
                    return quest
                end
            end
            return nil
        end
        local function getRequirements(quest)
            local out = {}
            local folder = quest and quest:FindFirstChild("requirements")
            if not folder then return out end
            for _, req in ipairs(folder:GetChildren()) do
                if req:IsA("IntValue") or req:IsA("NumberValue") then
                    table.insert(out, {
                        object = req,
                        name = req.Name,
                        goal = tonumber(req.Value) or 0,
                        progress = req:FindFirstChild("progress"),
                    })
                end
            end
            return out
        end
        local function isComplete(quest)
            local reqs = getRequirements(quest)
            if #reqs == 0 then return false end
            for _, req in ipairs(reqs) do
                if not req.progress
                    or not (req.progress:IsA("IntValue") or req.progress:IsA("NumberValue"))
                    or req.progress.Value < req.goal then
                    return false
                end
            end
            return true
        end
        local function getCharacter()
            local char = player.Character or player.CharacterAdded:Wait()
            return char,
                char:FindFirstChildOfClass("Humanoid"),
                char:FindFirstChild("HumanoidRootPart")
        end
        local function equipTool(name)
            local char, hum = getCharacter()
            if not hum then return nil end
            local backpack = player:FindFirstChild("Backpack")
            local tool = char:FindFirstChild(name) or (backpack and backpack:FindFirstChild(name))
            if not tool then
                for _, parent in ipairs({char, backpack}) do
                    if parent then
                        for _, obj in ipairs(parent:GetChildren()) do
                            if obj:IsA("Tool") and string.find(string.lower(obj.Name), string.lower(name), 1, true) then
                                tool = obj
                                break
                            end
                        end
                    end
                    if tool then break end
                end
            end
            if tool and tool:IsA("Tool") and tool.Parent ~= char then
                pcall(function() hum:EquipTool(tool) end)
                task.wait()
            end
            return tool
        end
        local function questMuscleEvent()
            return player:FindFirstChild("muscleEvent")
                or (player.Character and player.Character:FindFirstChild("muscleEvent"))
                or rEvents:FindFirstChild("muscleEvent")
        end
        local function promptPosition(prompt)
            if not prompt or not prompt.Parent then return nil end
            local parent = prompt.Parent
            if parent:IsA("Attachment") then
                local bp = parent.Parent
                return bp and bp:IsA("BasePart") and bp.Position or nil
            end
            return parent:IsA("BasePart") and parent.Position or nil
        end
        local function nearestPrompt(position, radius)
            local bestPrompt, bestDist = nil, math.huge
            radius = radius or 28
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") then
                    local pos = promptPosition(obj)
                    if pos then
                        local dist = (pos - position).Magnitude
                        if dist <= radius and dist < bestDist then
                            bestPrompt, bestDist = obj, dist
                        end
                    end
                end
            end
            return bestPrompt
        end
        local function pressE(inputKey)
            inputKey=inputKey or Enum.KeyCode.E
            local ok, vim = pcall(function()
                return game:GetService("VirtualInputManager")
            end)
            if not ok or not vim then return false end
            local pressed=pcall(function()
                vim:SendKeyEvent(true, inputKey, false, game)
                task.wait(0.08)
            end)
            local released=pcall(function()vim:SendKeyEvent(false,inputKey,false,game)end)
            return pressed and released
        end
        local function ensureQuestSizeOne(quest,token,label)
            local function active()
                return Core:IsAlive()and AUTO and token==runToken and quest and quest.Parent
                    and isQuestSelected(quest)and not isComplete(quest)and not BossPriorityNow()
            end
            if not active()then return false end
            local _,hum=getCharacter()
            local scale=hum and hum:FindFirstChild("BodyHeightScale")
            if not scale then setStatus("Tamanho do personagem indisponível");return false end
            if scale.Value<=1.001 then return true end
            setStatus((label or "Quest").." // reduzindo tamanho para 1")
            local remote=rEvents:FindFirstChild("changeSpeedSizeRemote")
            if not remote then return false end
            local ok=pcall(function()remote:InvokeServer("changeSize",1)end)
            if not ok then return false end
            local deadline=os.clock()+3
            while active()and scale.Parent and scale.Value>1.001 and os.clock()<deadline do task.wait(.1)end
            return active()and scale.Parent~=nil and scale.Value<=1.001
        end

        local function activateMachine(position, moveForwardOnce, token, quest)
            local function questStillActive()
                return AUTO and token == runToken and isQuestSelected(quest) and not BossPriorityNow()
            end
            if not questStillActive() then return false end
            local _, hum, root = getCharacter()
            if not root or not hum or hum.Health <= 0 or not questStillActive() then return false end
            if not ensureQuestSizeOne(quest,token,"Agilidade / esteira")then return false end
            local originalRotation = root.CFrame.Rotation
            root.CFrame = CFrame.new(position + Vector3.new(0, 2.5, 0)) * originalRotation
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            if moveForwardOnce then
                task.wait(0.15)
                if not questStillActive() then return false end
                local startCFrame = root.CFrame
                for step = 1, 5 do
                    if not questStillActive() then return false end
                    root.CFrame = startCFrame + startCFrame.LookVector * (step / 5)
                    task.wait(0.035)
                end
            end
            task.wait(0.65)
            if not questStillActive() then return false end
            if not questStillActive() then return false end
            -- The treadmill now requires the A interaction; success is confirmed below.
            if not pressE(Enum.KeyCode.A) then return false end
            local untilAt=os.clock()+3
            while questStillActive() and os.clock()<untilAt do
                local char,humanoid=getCharacter()
                local belt=player:FindFirstChild("treadmillInUse")
                if char and humanoid and ((belt and belt.Value~=nil) or humanoid.SeatPart~=nil or char:GetAttribute("MachineStandingMount")==true) then return true end
                task.wait(.1)
            end
            return false
        end
        local POWER_STATION_ROOT=CFrame.new(-80.86891174316406,3.865781307220459,1890.7939453125,0.4020770490169525,7.988172967543506e-8,0.9156058430671692,-1.2011638794717783e-8,1,-8.196990819442363e-8,-0.9156058430671692,2.196029136314337e-8,0.4020770490169525)
        local POWER_STATION_CAMERA=CFrame.new(-75.5653076171875,10.869890213012696,1895.244140625,0.6427869200706482,-0.47671616077423098,0.5996388792991638,0,0.7827723622322083,0.6223082542419434,-0.7660450339317322,-0.4000115990638733,0.5031558275222778)
        local POWER_STATION_FOCUS=CFrame.new(-80.86891174316406,5.365781307220459,1890.7939453125)
        local function activatePowerStation(quest,token)
            local function active()
                return Core:IsAlive()and AUTO and token==runToken and quest.Parent
                    and isQuestSelected(quest)and not isComplete(quest)and not BossPriorityNow()
            end
            if not active()then return false end
            local char,hum,root=getCharacter()
            if not char or not hum or not root or hum.Health<=0 then return false end
            local function mounted()
                return hum.SeatPart~=nil or char:GetAttribute("MachineStandingMount")==true
                    or char:GetAttribute("MachineScaleFrozen")==true
            end
            if mounted()then
                jumpForQuest()
                local finish=os.clock()+2.5
                while active()and mounted()and os.clock()<finish do task.wait(.1)end
                if not active()or mounted()then return false end
            end
            if not ensureQuestSizeOne(quest,token,"Durabilidade / reps")then return false end
            if not active()then return false end
            root.CFrame=POWER_STATION_ROOT
            root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
            local camera=workspace.CurrentCamera
            if not camera then return false end
            local previous={Type=camera.CameraType,CFrame=camera.CFrame,Focus=camera.Focus,FOV=camera.FieldOfView}
            local pinConnection
            local function releaseCamera()
                if pinConnection then pinConnection:Disconnect();pinConnection=nil end
                if camera.Parent then
                    camera.CameraType=previous.Type;camera.FieldOfView=previous.FOV
                    camera.CFrame=previous.CFrame;camera.Focus=previous.Focus
                end
            end
            local ok,result=pcall(function()
                local function pin()
                    if not active()or not camera.Parent then return end
                    camera.CameraType=Enum.CameraType.Scriptable
                    camera.CFrame=POWER_STATION_CAMERA;camera.Focus=POWER_STATION_FOCUS;camera.FieldOfView=70
                end
                pin();pinConnection=RunService.RenderStepped:Connect(pin)
                -- Let the normal machine input cooldown settle before pressing E.
                local readyAt=os.clock()+4
                while active()and os.clock()<readyAt do task.wait(.1)end
                for _=1,2 do
                    if not active()then return false end
                    if mounted()then return true end
                    if(root.Position-POWER_STATION_ROOT.Position).Magnitude>8 then return false end
                    setStatus("Durabilidade / reps // câmera posicionada // pegando máquina")
                    if not pressE()then return false end
                    local finish=os.clock()+2.5
                    while active()and not mounted()and os.clock()<finish do task.wait(.1)end
                    if mounted()then return true end
                end
                return false
            end)
            releaseCamera()
            if not ok then warn("[ARASAKA][QUEST MACHINE]",result);return false end
            return result==true
        end

        local function sendReps(amount)
            local event = questMuscleEvent()
            if not event then return false end
            for _ = 1, (amount or 4) do
                pcall(function()
                    event:FireServer("rep")
                end)
            end
            return true
        end
        local function trainingSupportsQuest(quest)
            local keys=quest.Name=="Rune Agility"and{"Agility"}
                or(quest.Name=="Rune Durability"and{"Durability"}or{"Strength","Durability"})
            if quest.Name=="Spellbound Reps"then
                local char,hum=getCharacter()
                if not char or not hum or not(hum.SeatPart or char:GetAttribute("MachineStandingMount")==true
                    or char:GetAttribute("MachineScaleFrozen")==true)then return false end
            end
            return Core:TrainingGainsRecent(keys,8)
        end
        local agilityEmptyHandsConnection
        local function stopAgilityEmptyHands()
            if agilityEmptyHandsConnection then agilityEmptyHandsConnection:Disconnect();agilityEmptyHandsConnection=nil end
        end
        local function unequipAgilityTools()
            local char=player.Character
            local hum=char and char:FindFirstChildOfClass("Humanoid")
            if not char or not hum or hum.Health<=0 then return false end
            if char:FindFirstChildOfClass("Tool")then hum:UnequipTools()end
            return char:FindFirstChildOfClass("Tool")==nil
        end
        local function startAgilityEmptyHands(quest,token)
            stopAgilityEmptyHands()
            if not unequipAgilityTools()then return false end
            agilityEmptyHandsConnection=RunService.Heartbeat:Connect(function()
                if not Core:IsAlive()or not AUTO or token~=runToken or not quest.Parent
                    or not isQuestSelected(quest)or isComplete(quest)or BossPriorityNow()then
                    stopAgilityEmptyHands();return
                end
                unequipAgilityTools()
            end)
            Core:TrackConnection("Enchantments.AgilityEmptyHands",agilityEmptyHandsConnection)
            return true
        end
        local function farmMachine(quest, token, position, label)
            setStatus("sem progresso // pulando e indo para " .. label)
            jumpForQuest()
            task.wait(2)
            if not AUTO or token ~= runToken or not quest.Parent
                or not isQuestSelected(quest) or isComplete(quest) or BossPriorityNow() then return end
            if label=="AGILIDADE"and not startAgilityEmptyHands(quest,token)then
                setStatus("Agilidade // não foi possível desequipar as ferramentas");return false
            end
            questMachineTeleported = true
            (function()
                if label=="AGILIDADE"then return activateMachine(position,true,token,quest)end
                return activatePowerStation(quest,token)
            end)()
            local reqs = getRequirements(quest)
            local last = {}
            for _, req in ipairs(reqs) do
                last[req.object] = req.progress and req.progress.Value or 0
            end
            local lastGain = os.clock()
            while AUTO and token == runToken and quest.Parent and isQuestSelected(quest) and not isComplete(quest)
                and not BossPriorityNow() do
                if label=="AGILIDADE"then unequipAgilityTools()else sendReps(4)end
                local gained = false
                for _, req in ipairs(reqs) do
                    if req.progress then
                        local now = req.progress.Value
                        if now ~= last[req.object] then
                            last[req.object] = now
                            gained = true
                            setStatus(string.format(
                                "%s // %s: %s/%s",
                                label,
                                req.name,
                                tostring(now),
                                tostring(req.goal)
                            ))
                        end
                    end
                end
                if gained then
                    lastGain = os.clock()
                elseif os.clock() - lastGain >= (label=="AGILIDADE"and 15 or 5) then
                    setStatus("progresso parou // pulando e reposicionando")
                    jumpForQuest()
                    task.wait(2)
                    if not AUTO or token ~= runToken or not quest.Parent
                        or not isQuestSelected(quest) or isComplete(quest) or BossPriorityNow() then break end
                    (function()
                if label=="AGILIDADE"then return activateMachine(position,true,token,quest)end
                return activatePowerStation(quest,token)
            end)()
                    lastGain = os.clock()
                end
                RunService.Heartbeat:Wait()
            end
        end
        local function questProgressingNow(quest, token, seconds)
            seconds = seconds or 5
            local reqs = getRequirements(quest)
            local before = {}
            for _, req in ipairs(reqs) do
                if req.progress then
                    before[req.object] = req.progress.Value
                end
            end
            setStatus("verificando progresso atual por " .. tostring(seconds) .. "s")
            local deadline = os.clock() + seconds
            while AUTO and token == runToken and quest.Parent and isQuestSelected(quest)
                and not BossPriorityNow() and not isComplete(quest) and os.clock() < deadline do
                for _, req in ipairs(reqs) do
                    if req.progress then
                        local initial = before[req.object]
                        if initial ~= nil and req.progress.Value > initial then
                            setStatus("progresso já detectado // mantendo player no local atual")
                            return true
                        end
                    end
                end
                task.wait(0.20)
            end
            return quest.Name=="Rune Agility"and trainingSupportsQuest(quest)or false
        end
        local function monitorMachineQuestInPlace(quest, token, label)
            local reqs = getRequirements(quest)
            local last = {}
            for _, req in ipairs(reqs) do
                last[req.object] = req.progress and req.progress.Value or 0
            end
            local lastGain=os.clock()
            while AUTO and token == runToken and quest.Parent and isQuestSelected(quest) and not isComplete(quest)
                and not BossPriorityNow() do
                for _, req in ipairs(reqs) do
                    if req.progress then
                        local now = req.progress.Value
                        if now ~= last[req.object] then
                            lastGain=os.clock()
                            last[req.object] = now
                            setStatus(string.format(
                                "%s // mantendo local // %s: %s/%s",
                                label,
                                req.name,
                                tostring(now),
                                tostring(req.goal)
                            ))
                        end
                    end
                end
                if os.clock()-lastGain>=(quest.Name=="Rune Agility"and 15 or 5)then return false end
                task.wait(0.25)
            end
        end
        local function getBossPart()
            local read = Farms.ReadNormalBossTarget
            if not read then error("Detector de boss ainda indisponível") end
            local _, boss = read()
            if not boss then return nil end
            if boss:IsA("BasePart") then return boss, boss end
            return boss.PrimaryPart or boss:FindFirstChild("HumanoidRootPart")
                or boss:FindFirstChild("Head") or boss:FindFirstChildWhichIsA("BasePart"), boss
        end
        -- Never interrupt the strength farm for a boss that has not been
        -- continuously available. This check does not move, jump or equip.
        local function bossConfirmedBeforeLeavingWeight(quest, token)
            local firstPart, firstBoss = getBossPart()
            if not firstPart or not firstBoss then return false end
            local deadline = os.clock() + 2
            while os.clock() < deadline do
                if not AUTO or token ~= runToken or not quest.Parent
                    or not isQuestSelected(quest) or isComplete(quest) or BossPriorityNow() then
                    return false
                end
                local part, boss = getBossPart()
                if not part or boss ~= firstBoss then return false end
                task.wait(0.2)
            end
            local part, boss = getBossPart()
            return part ~= nil and boss == firstBoss
        end
        local questNoclipConn = nil
        local function setQuestNoclip(on)
            if on then
                if questNoclipConn then return end
                questNoclipConn = RunService.Stepped:Connect(function()
                    if not AUTO then return end
                    local char = player.Character
                    if char then
                        for _, obj in ipairs(char:GetDescendants()) do
                            if obj:IsA("BasePart") then
                                obj.CanCollide = false
                            end
                        end
                    end
                end)
            elseif questNoclipConn then
                questNoclipConn:Disconnect()
                questNoclipConn = nil
            end
        end
        local function prepareQuestBossTeam(quest,token)
            if not QuestBossDamageTeam or not getBossPart() then return false end
            if questBossTeamInUse and QuestBossDamageTeam.Ready then return true end
            -- Retentar a preparação com o mesmo snapshot. A versão antiga
            -- devolvia false indefinidamente após uma primeira tentativa parcial.
            if not questBossTeamInUse and QuestBossDamageTeam.Snapshot then return false end
            questBossTeamInUse=true
            local ok,result=pcall(QuestBossDamageTeam.Prepare,function()
                return not Core:IsAlive()or not AUTO or token~=runToken or not quest.Parent
                    or not isQuestSelected(quest)or isComplete(quest)or BossPriorityNow()or not getBossPart()
            end,{Force=true,UnequipBeforeJump=true})
            if not ok then warn("[ARASAKA][QUEST BOSS TEAM]",result)end
            return ok and result==true
        end
        local function restoreQuestBossTeam()
            if not questBossTeamInUse then return true end
            if not QuestBossDamageTeam then return false end
            local restored=QuestBossDamageTeam.Restore(function()return not Core:IsAlive()end)
            if restored then questBossTeamInUse=false end
            return restored
        end
        local function farmBoss(quest, token)
            setStatus("Arcane Slayer // aguardando boss")
            local event = questMuscleEvent()
            local bossWeightReleased = false
            local questBossUseLeftHand = true
            local prepareFailedSince = nil
            while AUTO and token == runToken and quest.Parent and isQuestSelected(quest) and not isComplete(quest)
                and not BossPriorityNow() and os.clock() < questWorkDeadline do
                local boss, bossObject = getBossPart()
                local _, hum, root = getCharacter()
                if boss and root and hum and hum.Health > 0 then
                    if not prepareQuestBossTeam(quest,token) then
                        prepareFailedSince = prepareFailedSince or os.clock()
                        setStatus("Arcane Slayer // aguardando confirmação dos pets de dano")
                        if os.clock() - prepareFailedSince >= 12 then
                            warn("[ARASAKA][QUEST BOSS] Preparação não confirmada em 12s; liberando farm.",
                                "Ready=", QuestBossDamageTeam and QuestBossDamageTeam.Ready,
                                "Snapshot=", QuestBossDamageTeam and QuestBossDamageTeam.Snapshot ~= nil)
                            break
                        end
                        -- Não restaurar time nem peso por falha transitória.
                        task.wait(0.5)
                        continue
                    end
                    prepareFailedSince = nil
                    boss,bossObject=getBossPart()
                    if not boss then break end

                    if not bossWeightReleased then
                        setStatus("Arcane Slayer // pulando para soltar o peso // aguardando 2s")
                        jumpForQuest()
                        task.wait(2)
                        if not AUTO or token ~= runToken or not quest.Parent
                            or not isQuestSelected(quest) or isComplete(quest) or BossPriorityNow()
                            or os.clock() >= questWorkDeadline then
                            break
                        end
                        bossWeightReleased = true
                        boss, bossObject = getBossPart()
                        _, hum, root = getCharacter()
                        if not boss or not root or not hum or hum.Health <= 0 then
                            setQuestNoclip(false)
                            task.wait(0.25)
                            continue
                        end
                    end
                    setQuestNoclip(true)
                    local altitude = Core:UpdateBossAltitude("EnchantQuest", hum, bossObject, 45)
                    root.CFrame = CFrame.new(boss.Position + Vector3.new(0, altitude, 0))
                    Core:SetBossInverted("EnchantQuest", true)
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                    local punch = equipPunch()
                    if punch then pcall(function() punch:Activate() end) end
                    event = event or questMuscleEvent()
                    if event then
                        local hand = questBossUseLeftHand and "leftHand" or "rightHand"
                        pcall(function()
                            event:FireServer("punch", hand)
                        end)
                        questBossUseLeftHand = not questBossUseLeftHand
                    end
                    queueBossWeight(function()
                        return AUTO and token == runToken and isQuestSelected(quest)
                            and quest.Parent ~= nil and not isComplete(quest)
                            and not BossPriorityNow() and getBossPart() ~= nil
                            and os.clock() < questWorkDeadline
                    end)
                    task.wait(0.1)
                else
                    -- The boss despawned or the character is temporarily unavailable.
                    -- Do not hold the farm pause for the entire combat deadline.
