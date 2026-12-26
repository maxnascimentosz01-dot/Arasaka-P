function Core:TrainRebirthStep(targetPlayer, requested, owner)
    local questOwns = owner == "PetSlotQuest" and self.HarvestActionBusy == true
    if (self.QuestAgilityTrainingPaused or self.QuestFarmPaused or self.BossFarmPaused) and not questOwns then return false end
    local character = targetPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return false end
    local now = os.clock()
    local config = self.RebirthTrainingConfig
    local rateCap = config.MaxRate
    for _, cap in pairs(self.RebirthTrainingRateCaps or {}) do
        if type(cap) == "number" then rateCap = math.min(rateCap, math.clamp(cap, 1, config.MaxRate)) end
    end
    local state = self.RebirthTrainingState
    if not state or state.character ~= character then
        state = {character = character, tokens = 0, lastAt = now, lastToolAt = -math.huge}
        self.RebirthTrainingState = state
    end
    local current = self:EnsureFarmTrainingTool(targetPlayer, owner)
    local machine = targetPlayer:FindFirstChild("machineInUse")
    local belt = targetPlayer:FindFirstChild("treadmillInUse")
    local machineTarget = machine and machine.Value or humanoid.SeatPart
    local mounted = humanoid.SeatPart ~= nil or character:GetAttribute("MachineStandingMount")==true or machineTarget ~= nil
    if belt and belt.Value then return true end
    if not mounted and (not current or current.Name:lower() == "punch" or current.Parent ~= character) then return false end
    if not mounted and current and current.Name:lower() ~= "punch" and now-state.lastToolAt >= config.ToolInterval then
        state.lastToolAt = now
        pcall(function() current:Activate() end)
    end
    local ls=targetPlayer:FindFirstChild("leaderstats")
    local strengthValue=ls and(ls:FindFirstChild("Strength")or ls:FindFirstChild("Muscle"))
    local durabilityValue=targetPlayer:FindFirstChild("Durability")or(ls and ls:FindFirstChild("Durability"))
    local strength=strengthValue and tonumber(strengthValue.Value)or 0
    local durability=durabilityValue and tonumber(durabilityValue.Value)or 0
    if not state.rate then
        state.rate=math.min(config.Rate,config.MaxRate);state.controlAt=now
        state.lastStrength=strength;state.lastDurability=durability;state.stalls=0
    elseif now-state.controlAt>=.5 then
        if strength<state.lastStrength then
            state.stalls=0 -- força zerou por causa do rebirth: novo baseline, mantém a velocidade
        elseif strength>state.lastStrength or durability>state.lastDurability then
            state.stalls=0;state.rate=math.min(rateCap,state.rate*1.12)
        else state.stalls+=1 end
        if state.stalls>=2 then state.rate=math.max(math.min(config.Rate,rateCap),state.rate*.65);state.tokens=0 end
        state.controlAt=now;state.lastStrength=strength;state.lastDurability=durability
    end
    state.rate=math.min(state.rate,rateCap)
    -- One shared token budget for every caller; no stacking multiple farms.
    state.tokens=math.min(config.MaxBurst,state.tokens+math.clamp(now-state.lastAt,0,.05)*state.rate)
    state.lastAt = now
    local event = targetPlayer:FindFirstChild("muscleEvent")
    if not event or not event:IsA("RemoteEvent") then return false end
    local count=math.min(config.MaxBurst,math.floor(state.tokens))
    for _ = 1, count do
        if targetPlayer.Character ~= character or humanoid.Health <= 0 then break end
        local ok = pcall(function() event:FireServer("rep", machineTarget) end)
        state.tokens = math.max(0, state.tokens-1)
        if not ok then return false end
    end
    return true
end
-- Shared strength requirement taken from PACK REBIRTH.
function Core:GetFarmRebirthProgress(targetPlayer)
    local stats = targetPlayer:FindFirstChild("leaderstats")
    local rebirths = stats and (stats:FindFirstChild("Rebirths") or stats:FindFirstChild("Rebirth"))
    local strength = stats and (stats:FindFirstChild("Strength") or stats:FindFirstChild("Muscle"))
    if not strength then strength = targetPlayer:FindFirstChild("Strength") or targetPlayer:FindFirstChild("Muscle") end
    local count = rebirths and tonumber(rebirths.Value)
    local amount = strength and tonumber(strength.Value)
    if not count or not amount then return false, nil, rebirths, strength end
    local required = 5000 + (count * 2550)
    return amount >= required, required, rebirths, strength
end
function Core:RequestFarmRebirth(targetPlayer, remote, owner)
    local harvestOwns=(owner=="Harvest" or owner=="PetSlotQuest") and self.HarvestActionBusy==true
    if not self:IsAlive() or self.QuestAgilityTrainingPaused or self.BossFarmPaused or self.BossReturnPending then return false end
    if self.QuestFarmPaused and not harvestOwns then return false end
    if not remote or not self:GetFarmRebirthProgress(targetPlayer) then return false end
    local character=targetPlayer.Character
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health<=0 then return false end

    -- The server owns the cooldown. Poll its request endpoint briefly instead of
    -- imposing another local 6.25-second delay after the server becomes ready.
    local environment=getgenv and getgenv()or _G
    local gate=environment.ArasakaSharedRebirthGate
    if not gate or gate.core~=self then
        gate={busy=false,lastAttemptAt=-math.huge,core=self}
        environment.ArasakaSharedRebirthGate=gate
    end
    local now=os.clock()
    local pollInterval=tonumber(self.RebirthTrainingConfig.RebirthPollInterval)or 0.2
    if gate.busy or now-(gate.lastAttemptAt or -math.huge)<pollInterval then return false end

    gate.busy=true
    gate.lastAttemptAt=now
    self.LastFarmRebirthAt=now
    self.RebirthRequestBusy=true
    local ok,accepted=pcall(function()return remote:InvokeServer("rebirthRequest")end)
    gate.busy=false
    self.RebirthRequestBusy=false
    return ok and accepted==true
end
-- Target/Unified keep training while the server processes a rebirth.
function Core:QueueFarmRebirth(targetPlayer, remote, stillActive)
    if self.ContinuousRebirthPending or not remote or not self:GetFarmRebirthProgress(targetPlayer) then return false end
    if stillActive and not stillActive() then return false end
    self.ContinuousRebirthPending = true
    task.spawn(function()
        local ok, err = pcall(function()
            if self:IsAlive() and (not stillActive or stillActive()) then
                self:RequestFarmRebirth(targetPlayer, remote)
            end
        end)
        self.ContinuousRebirthPending = false
        if not ok then warn("[ARASAKA][REBIRTH]", err) end
    end)
    return true
end

function Core:AddCleanup(owner, callback)
    if type(callback) ~= "function" then return false end
    self.Cleanups[owner] = self.Cleanups[owner] or {}
    table.insert(self.Cleanups[owner], callback)
    return true
end
function Core:CleanupOwner(owner)
    local connections = self.Connections[owner]
    if connections then
        for _, connection in ipairs(connections) do
            pcall(function() connection:Disconnect() end)
        end
        self.Connections[owner] = nil
    end
    local cleanups = self.Cleanups[owner]
    if cleanups then
        for _, callback in ipairs(cleanups) do pcall(callback) end
        self.Cleanups[owner] = nil
    end
end
function Core:StartModule(name)
    if not self:IsAlive() then return false, "Execucao invalidada" end
    local module = self.Modules[name]
    if not module then return false, "Modulo nao registrado" end
    if self.States[name] then return true end
    local ok, err = pcall(function()
        if module.Init and not module.__initialized then
            module:Init()
            module.__initialized = true
        end
        if module.Start then module:Start() end
    end)
    if ok then self.States[name] = true end
    return ok, err
end
function Core:StopModule(name)
    local module = self.Modules[name]
    if not module then return false, "Modulo nao registrado" end
    local ok, err = pcall(function()
        if module.Stop then module:Stop() end
    end)
    self.States[name] = false
    self:CleanupOwner(name)
    return ok, err
end
function Core:StopAll()
    self:StopAllWorkers()
    for name in pairs(self.Modules) do
        if self.States[name] then self:StopModule(name) end
    end
end
function Core:ResetModules(names)
    for _, name in ipairs(names or {}) do
        local module = self.Modules[name]
        if module and self.States[name] and module.Stop then
            pcall(function() module:Stop() end)
        end
        self:CleanupOwner(name)
        self.States[name] = false
        if module then
            module.__initialized = nil
            if name == "Chat" then
                module.Initialized = false
                module.Loading = false
            end
        end
    end
end
function Core:GetWorkerSnapshot()
    local snapshot = {}
    for name, worker in pairs(self.Workers) do
        snapshot[name] = {
            running = worker.running == true,
            generation = worker.generation,
            uptime = os.clock() - (worker.startedAt or os.clock())
        }
    end
    return snapshot
end
function Core:GetRunningWorkerNames()
    local names = {}
    for name, worker in pairs(self.Workers) do
        if worker.running then table.insert(names, name) end
    end
    table.sort(names)
    return names
end
function Core:GetConnectionCount()
    local count = 0
    for _, connections in pairs(self.Connections) do count += #connections end
    return count
end
function Core:GetSystemSnapshot()
    local workerCount = 0
    for _, worker in pairs(self.Workers) do
        if worker.running then workerCount += 1 end
    end
    return {
        workers = workerCount,
        connections = self:GetConnectionCount(),
        modules = self.Modules,
        manifest = self.Manifest,
    }
end
function Core:SetConfig(key, value)
    self.Config[key] = value
end
function Core:GetConfig(key, fallback)
    local value = self.Config[key]
    if value == nil then return fallback end
    return value
end
function Core:Notify(title, message, duracao)
    if self:GetConfig("notifications", true) ~= true then return end
    pcall(function()
        local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
        local gui = playerGui:FindFirstChild("ArasakaNotificationGui")
        if not gui then
            gui = Instance.new("ScreenGui")
            gui.AutoLocalize = false
            gui.Name = "ArasakaNotificationGui"
            gui.ResetOnSpawn = false
            gui.DisplayOrder = 2500
            gui.IgnoreGuiInset = true
            gui.Parent = playerGui
            local holder = Instance.new("Frame")
            holder.Name = "Holder"
            holder.AnchorPoint = Vector2.new(1, 1)
            holder.Position = UDim2.new(1, -18, 1, -18)
            holder.Size = UDim2.new(0, 330, 0, 300)
            holder.BackgroundTransparency = 1
            holder.Parent = gui
            local layout = Instance.new("UIListLayout")
            layout.Parent = holder
            layout.FillDirection = Enum.FillDirection.Vertical
            layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
            layout.Padding = UDim.new(0, 8)
        end
        local holder = gui:FindFirstChild("Holder")
        if not holder then return end
        local notices = {}
        for _, item in ipairs(holder:GetChildren()) do
            if item:IsA("Frame") and item.Name == "Notificacao" then table.insert(notices, item) end
        end
        while #notices >= 3 do
            local old = table.remove(notices, 1)
            if old then old:Destroy() end
        end
        local card = Instance.new("Frame", holder)
        card.Name = "Notificacao"
        card:SetAttribute("ArasakaExpireAt", os.clock() + (tonumber(duracao) or 3.2) + 2)
        card.Size = UDim2.new(0, 320, 0, 72)
        card.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 5)
        local stroke = Instance.new("UIStroke", card)
        stroke.Color = Color3.fromRGB(185, 25, 35)
        stroke.Thickness = 1
        local accent = Instance.new("Frame", card)
        accent.Size = UDim2.new(0, 4, 1, 0)
        accent.BackgroundColor3 = Color3.fromRGB(235, 35, 45)
        accent.BorderSizePixel = 0
        local titleLabel = Instance.new("TextLabel", card)
        titleLabel.BackgroundTransparency = 1
        titleLabel.Position = UDim2.new(0, 16, 0, 9)
        titleLabel.Size = UDim2.new(1, -28, 0, 20)
        titleLabel.Font = Enum.Font.GothamBold
        titleLabel.TextSize = 13
        titleLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.Text = tostring(title or "ARASAKA")
        local body = Instance.new("TextLabel", card)
        body.BackgroundTransparency = 1
        body.Position = UDim2.new(0, 16, 0, 31)
        body.Size = UDim2.new(1, -28, 0, 30)
        body.Font = Enum.Font.Gotham
        body.TextSize = 11
        body.TextWrapped = true
        body.TextColor3 = Color3.fromRGB(175, 175, 175)
        body.TextXAlignment = Enum.TextXAlignment.Left
        body.TextYAlignment = Enum.TextYAlignment.Top
        body.Text = tostring(message or "")
        card.Position = UDim2.new(1, 350, 0, 0)
        TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 0, 0, 0)
        }):Play()
        task.delay(tonumber(duracao) or 3.2, function()
            if not card.Parent then return end
            local tween = TweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
                BackgroundTransparency = 1
            })
            tween:Play()
            tween.Completed:Wait()
            if card then card:Destroy() end
        end)
    end)
end
function Core:NotificarToggle(nome, ativo)
    self:Notify(tostring(nome or "FUNÇÃO"), ativo and "Função ativada 🟢" or "Função desativada 🔴", 2)
end
Bridge.cleanup = function()
    Runtime.Running = false
    pcall(function() Core:StopAll() end)
    local owners = {}
    for owner in pairs(Core.Connections) do table.insert(owners, owner) end
    for owner in pairs(Core.Cleanups) do
        if not table.find(owners, owner) then table.insert(owners, owner) end
    end
    for _, owner in ipairs(owners) do
        pcall(function() Core:CleanupOwner(owner) end)
    end
    Bridge.memAudit = nil
end
Bridge.memAudit = {
    SetPaused = function(area, paused)
        local mapping = {
            notices = "memPauseNotices", shop = "memPauseShop",
            dashboard = "memPauseDashboard", process = "memPauseProcessPanel",
            hud = "memPauseHud",
        }
        local key = mapping[area]
        if not key or not Core:IsAlive() then return false end
        Core:SetConfig(key, paused == true)
        return true
    end,
    Snapshot = function()
        if not Core:IsAlive() then return nil end
        local owners = {}
        for name, connections in pairs(Core.Connections) do
            owners[name] = #connections
        end
        return {
            workers = Core:GetRunningWorkerNames(),
            owners = owners, counters = Core.MemAuditCounters,
            memory = Core.MemoryHousekeepingStats,
            pause = {
                notices = Core.Config.memPauseNotices,
                shop = Core.Config.memPauseShop,
                dashboard = Core.Config.memPauseDashboard,
                process = Core.Config.memPauseProcessPanel,
                hud = Core.Config.memPauseHud,
            },
        }
    end,
}
 
Core.Manifest = {
    Core = { ModuleManager = true, WorkerManager = true, ConnectionManager = true, ProcessControl = true },
    Modules = { UI = true, Farms = true, Pets = true, Visual = true, Chat = true, Utils = true, SecurityGuard = false }
}
function Utils.PerfBegin(name)
    Utils.PerfMarks[name] = os.clock()
end
function Utils.PerfEnd(name)
    local started = Utils.PerfMarks[name]
    if not started then return 0 end
    local elapsed = os.clock() - started
    Utils.PerfMarks[name] = nil
     
    return elapsed
end
function Utils.FormatNumber(n, kDecimals)
    n = tonumber(n) or 0
    local absN = math.abs(n)
    if absN >= 1e24 then return string.format("%.2fSep", n / 1e24)
    elseif absN >= 1e21 then return string.format("%.2fSx", n / 1e21)
    elseif absN >= 1e18 then return string.format("%.2fQi", n / 1e18)
    elseif absN >= 1e15 then return string.format("%.2fQa", n / 1e15)
    elseif absN >= 1e12 then return string.format("%.2fT", n / 1e12)
    elseif absN >= 1e9 then return string.format("%.2fB", n / 1e9)
    elseif absN >= 1e6 then return string.format("%.2fM", n / 1e6)
    elseif absN >= 1e3 then
        return string.format(kDecimals == 2 and "%.2fK" or "%.1fK", n / 1e3)
    else
        return tostring(math.floor(n + 0.5))
    end
end
function Utils.ReadStat(targetPlayer, primary, secondary)
    local leader = targetPlayer and targetPlayer:FindFirstChild("leaderstats")
    local stats = targetPlayer and (targetPlayer:FindFirstChild("stats") or targetPlayer:FindFirstChild("privateStats"))
    local function read(parent, name)
        local value = parent and name and parent:FindFirstChild(name)
        return value and tonumber(value.Value) or nil
    end
    return read(leader, primary) or read(leader, secondary)
        or read(stats, primary) or read(stats, secondary)
        or read(targetPlayer, primary) or read(targetPlayer, secondary) or 0
end
function Utils.GetMuscleEvent(targetPlayer)
    return targetPlayer:FindFirstChild("muscleEvent") or targetPlayer:WaitForChild("muscleEvent", 5)
end
function Utils.GetRebirthRemote(storage)
    local events = storage:FindFirstChild("rEvents")
    return events and events:FindFirstChild("rebirthRemote")
end
function Utils.CreateTextButton(parent, properties)
    local button = Instance.new("TextButton")
    button.Parent = parent
    for key, value in pairs(properties or {}) do
        if key ~= "CornerRadius" then
            button[key] = value
        end
    end
    if properties and properties.CornerRadius then
        Instance.new("UICorner", button).CornerRadius = properties.CornerRadius
    end
    return button
end
Core:TrackConnection("Core", player.Idled:Connect(function()
    if not Core:IsAlive() then return end
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end))
local targetGui = player:WaitForChild("PlayerGui")
ArasakaI18n:Start(targetGui)
local function ArasakaLoadingScreen()
	local parent=player:WaitForChild("PlayerGui")
	local previous=parent:FindFirstChild("ArasakaChat_Gui")
	for _,name in ipairs({"ArasakaSecureLoader","ArasakaLoadingScreen","ArasakaCinematic"}) do
		local old=parent:FindFirstChild(name)
		if old then old:Destroy() end
	end
	local gui=Instance.new("ScreenGui")
	gui.Name="ArasakaLoadingScreen";gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false
	gui.DisplayOrder=2147483646;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.Parent=parent
	local bg=Instance.new("Frame");bg.Name="BlackBackground";bg.Size=UDim2.fromScale(1,1)
	bg.BackgroundColor3=Color3.new(0,0,0);bg.BorderSizePixel=0;bg.Parent=gui
	local logo=Instance.new("ImageLabel");logo.Name="ArasakaLogo"
	logo.AnchorPoint=Vector2.new(.5,.5);logo.Position=UDim2.fromScale(.5,.5)
	logo.Size=UDim2.fromScale(.68,.68);logo.BackgroundTransparency=1
	logo.Image="rbxassetid://94136960589083";logo.ScaleType=Enum.ScaleType.Fit;logo.Parent=bg
	local limit=Instance.new("UISizeConstraint");limit.MaxSize=Vector2.new(760,760);limit.Parent=logo
	task.spawn(function()
		local deadline=os.clock()+60
		repeat
			task.wait(.1)
			local current=parent:FindFirstChild("ArasakaChat_Gui")
			if current and current~=previous then
				task.wait(.35)
				if gui.Parent then gui:Destroy() end
				return
			end
		until not Core:IsAlive() or os.clock()>=deadline
		if gui.Parent then gui:Destroy() end
	end)
end
do
    local ok, err = pcall(ArasakaLoadingScreen)
    if not ok then warn("[ARASAKA][ABERTURA]", err) end
end
if not Core:IsAlive() then return end
local uiName = "ArasakaChat_Gui"
for _, oldGui in ipairs(targetGui:GetChildren()) do
    if oldGui.Name == uiName or oldGui.Name == "ArasakaLoading_Gui" or oldGui.Name == "ArasakaAntiLag_Gui" or oldGui.Name == "ArasakaDropdown_Gui" or oldGui.Name == "ArasakaConfigRebirth_Gui" or oldGui.Name == "ArasakaBlackScreen_Gui" then
        oldGui:Destroy()
    end
end
local ArasakaDev=(function()
    local D={OwnerId=2391832464}
    D.IsOwner=player.UserId==D.OwnerId
    local verified={[4490224998]=true,[2391832464]=true,[2666151338]=true,[1482534029]=true,[1207171299]=true}
    local registry=setmetatable({},{__mode="k"})
    local function escape(s)
        return tostring(s):gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;"):gsub('"',"&quot;")
    end
    function D.Verified(id) return verified[tonumber(id)]==true end
    local TextService=game:GetService("TextService")
    local red=Color3.fromRGB(242,45,65)
    local white=Color3.fromRGB(245,245,248)
    local function make(kind,props,parent)
        local o=Instance.new(kind);o:SetAttribute("ArasakaNoTranslate",true)
        for k,v in pairs(props)do o[k]=v end;o.Parent=parent;return o
    end
    function D.Title(name,id,suffix)
        -- Space is reserved for a drawn badge, never an emoji/font glyph.
        return escape(name)..(D.Verified(id)and"     "or"")..escape(suffix or "")
    end
    function D.Frame(t)
        local cycle=t%3.5
        local base=t%7<3.5 and"Presas"or"Dev"
        local frame=math.floor(t*13)%3
        local names=base=="Dev"and{"D_v","D#v","Dev"}or{"Pr_sas","Pr#sas","Presas"}
        return cycle<.3 and names[frame+1]or base,base,cycle<.3
    end
    local function badge(parent,z)
        local root=make("Frame",{Name="ArasakaVerifiedBadge",Size=UDim2.fromOffset(14,14),AnchorPoint=Vector2.new(0,.5),BackgroundTransparency=1,ZIndex=z},parent)
        for _,angle in ipairs({0,45})do
            local shape=make("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(10,10),Rotation=angle,BackgroundColor3=Color3.fromRGB(29,155,240),BorderSizePixel=0,ZIndex=z},root)
            make("UICorner",{CornerRadius=UDim.new(0,2)},shape)
        end
        for _,part in ipairs({{5,8,2,4,-43},{8,6.6,2,7,39}})do
            local stroke=make("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(part[1],part[2]),Size=UDim2.fromOffset(part[3],part[4]),Rotation=part[5],BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=z+1},root)
            make("UICorner",{CornerRadius=UDim.new(0,1)},stroke)
        end
        return root
    end
    local function measure(label,text)
        return TextService:GetTextSize(text,label.TextSize,label.Font,Vector2.new(10000,1000)).X
    end
    local function update(entry,t)
        local label=entry.label
        local text,base,burst=entry.name,entry.name,false
        if entry.id==D.OwnerId then text,base,burst=D.Frame(t)end
        label.Text=D.Title(text,entry.id,entry.suffix)
        local total=measure(label,text.."     "..entry.suffix)
        local x=0
        if label.TextXAlignment==Enum.TextXAlignment.Center then x=math.max(0,(label.AbsoluteSize.X-total)/2)
        elseif label.TextXAlignment==Enum.TextXAlignment.Right then x=math.max(0,label.AbsoluteSize.X-total)end
        local height=math.max(label.TextSize*1.3,label.TextBounds.Y)
        local y=(label.AbsoluteSize.Y-height)/2
        if label.TextYAlignment==Enum.TextYAlignment.Top then y=0
        elseif label.TextYAlignment==Enum.TextYAlignment.Bottom then y=label.AbsoluteSize.Y-height end
        entry.badge.Position=UDim2.fromOffset(x+measure(label,text)+4,y+height/2)
        if entry.ghost then
            -- Same 13 Hz substitutions, 0.3 s burst, +2 px red ghost and
            -- +2/+1 px black shadow as prototype 06, at the existing text size.
            for _,o in ipairs({entry.ghost,entry.shadow,entry.main})do
                o.Text=base;o.Font=label.Font;o.TextSize=label.TextSize
                o.Size=UDim2.fromOffset(measure(label,base)+6,height)
            end
            entry.ghost.Position=UDim2.fromOffset(x+2,y);entry.ghost.Visible=burst
            entry.shadow.Position=UDim2.fromOffset(x+2,y+1)
            entry.main.Text=text;entry.main.TextColor3=burst and red or white
            entry.main.Position=UDim2.fromOffset(x,y)
        end
    end
    function D.Decorate(label,userId,name,username,suffix)
        local id=tonumber(userId)
        if not D.Verified(id)then return end
        label:SetAttribute("ArasakaNoTranslate",true);label.RichText=true
        name=id==D.OwnerId and"Presas"or tostring(name)
        local entry=registry[label]
        if not entry then
            local root=make("Frame",{Name="ArasakaIdentityOverlay",Size=UDim2.fromOffset(0,0),BackgroundTransparency=1,Active=false,ZIndex=label.ZIndex+1},label)
            entry={label=label,root=root,badge=badge(root,label.ZIndex+5)};registry[label]=entry
            if id==D.OwnerId then
                local function copy(name,color,alpha,z)
                    return make("TextLabel",{Name=name,BackgroundTransparency=1,Text="",RichText=false,TextColor3=color,TextTransparency=alpha,Font=label.Font,TextSize=label.TextSize,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,ZIndex=z},root)
                end
                entry.shadow=copy("DigitalBlackShadow",Color3.fromRGB(0,0,0),0,label.ZIndex)
                entry.ghost=copy("DigitalRedGhost",red,.8,label.ZIndex+1)
                entry.main=copy("DigitalName",white,0,label.ZIndex+3)
                label.TextTransparency=1
            end
        end
        entry.id=id;entry.name=name;entry.suffix=suffix or""
        update(entry,0)
    end
    local elapsed,accumulator=0,0
    Core:TrackConnection("DevIdentity",RunService.Heartbeat:Connect(function(dt)
        elapsed+=dt;accumulator+=dt;if accumulator<1/30 then return end;accumulator=0
        for label,entry in pairs(registry)do
            if not label.Parent then registry[label]=nil
            else update(entry,elapsed)end
        end
    end))
    return D
end)()

function Chat:Build(tabChat, playClickSound)
    local Http = game:GetService("HttpService")
    local player = game:GetService("Players").LocalPlayer
    local endpoint = "wss://chatprivado-cwu3.onrender.com/chat"
    local edition = "Grátis"
    local alive, connected, socket, connecting = true, false, nil, false
    local epoch, retryAt, backoff, lastSend = 0, 0, 2, -math.huge
    local openTask,lastWireAt,lastPingAt=nil,0,0
    local diagnostic={attempts=0,retries=0,last="Nenhum erro registrado"}
    local allConnections, socketConnections, messages, seen, seenOrder = {}, {}, {}, {}, {}
    local Invite=(function()
local I={Prefix="ARASAKA // CONVITE DE SERVIDOR\n"}
local function validJob(job)
    return type(job)=="string"and #job==36
        and job:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$")~=nil
end
local function validPlace(place)
    return type(place)=="number"and place==place and place>0 and place<=9007199254740991 and place%1==0
end
function I.Encode(place,job)
    if not validPlace(place)or not validJob(job)then return nil end
    return I.Prefix.."https://www.roblox.com/games/start?placeId="..string.format("%.0f",place).."&gameInstanceId="..job
end
function I.Decode(text)
    if type(text)~="string"or #text>512 or text:sub(1,#I.Prefix)~=I.Prefix then return nil end
    local place,job=text:sub(#I.Prefix+1):match("^https://www%.roblox%.com/games/start%?placeId=(%d+)&gameInstanceId=([%x%-]+)$")
    place=tonumber(place)
    if not validPlace(place)or not validJob(job)then return nil end
    return{placeId=place,jobId=job}
end
function I.CanJoin(invite,place,job)
    if type(invite)~="table"or not validPlace(invite.placeId)or not validJob(invite.jobId)then return false,"Convite inválido."end
    if invite.placeId~=place then return false,"Este convite é de outro jogo/local."end
    if invite.jobId==job then return false,"Você já está nesse servidor."end
    return true
end
return I

    end)()
    local HISTORY_LIMIT = 75
    local cacheEnv = (getgenv and getgenv()) or _G
    cacheEnv.ArasakaChatHistoryV1 = cacheEnv.ArasakaChatHistoryV1 or {}
    local cacheKey = endpoint .. ":" .. tostring(player.UserId)
    local cacheFile = "Arasaka_Chat_Historico_" .. tostring(player.UserId) .. ".json"
    local history, historyById = {}, {}
    local function remember(data)
        if type(data) ~= "table" or type(data.id) ~= "string" or #data.id > 160
            or type(data.text) ~= "string" or #data.text > 3200 or historyById[data.id] then return false end
        local stamp = tonumber(data.at) or 0
        if stamp ~= stamp or math.abs(stamp) == math.huge then stamp = 0 end
        local entry = {id=data.id, text=data.text, at=stamp,
            userId=tostring(data.userId or ""):sub(1,32), name=tostring(data.name or "Jogador"):sub(1,64),
            displayName=tostring(data.displayName or data.name or "Jogador"):sub(1,200),
            edition=tostring(data.edition or "Grátis"):sub(1,32)}
        historyById[entry.id] = entry
        local index = #history + 1
        while index > 1 and history[index-1].at > stamp do index -= 1 end
        table.insert(history, index, entry)
        while #history > HISTORY_LIMIT do historyById[table.remove(history,1).id] = nil end
        return historyById[entry.id] ~= nil
    end
    local function restore(entries)
        if type(entries) ~= "table" then return end
        for _, entry in ipairs(entries) do remember(entry) end
    end
    pcall(function()
        if type(isfile)=="function" and type(readfile)=="function" and isfile(cacheFile) then
            local raw=readfile(cacheFile)
            if #raw <= 400000 then
                local saved=Http:JSONDecode(raw)
                if type(saved)=="table" and saved.endpoint==endpoint then restore(saved.messages) end
            end
        end
    end)
    restore(cacheEnv.ArasakaChatHistoryV1[cacheKey])
    cacheEnv.ArasakaChatHistoryV1[cacheKey] = history
    local function flushHistory()
        if type(writefile)=="function" then
            pcall(function() writefile(cacheFile,Http:JSONEncode({endpoint=endpoint,messages=history})) end)
        end
    end
    local savePending = false
    local function saveHistory()
        if savePending then return end
        savePending=true
        task.delay(0.4,function()
            savePending=false
            if alive then flushHistory() end
        end)
    end

    local function make(class, props, parent)
        local obj = Instance.new(class)
        for k,v in pairs(props) do obj[k]=v end
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            obj.Font, obj.TextSize, obj.RichText = Enum.Font.GothamBold, 15, false
        end
        if props.Name=="ChatSender" or props.Name=="ChatMessageBody" then obj:SetAttribute("ArasakaNoTranslate",true) end
        obj.Parent=parent
        return obj
    end
    local holder=make("Frame",{Name="ArasakaSharedChat",Size=UDim2.new(1,-20,1,-20),Position=UDim2.fromOffset(10,10),BackgroundTransparency=1},tabChat)
    local function label(text,pos,size,color)
        return make("TextLabel",{Text=text,Position=pos,Size=size,BackgroundTransparency=1,
            TextColor3=color or Color3.fromRGB(245,245,245),TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true},holder)
    end
    label("ARASAKA // CHAT GLOBAL",UDim2.fromOffset(4,0),UDim2.new(1,-8,0,28))
    local status=label("Conectando...",UDim2.fromOffset(4,29),UDim2.new(1,-8,0,38),Color3.fromRGB(180,180,180))
    local list=make("ScrollingFrame",{Name="ChatMessages",Position=UDim2.fromOffset(0,70),Size=UDim2.new(1,0,1,-128),
        BackgroundColor3=Color3.fromRGB(10,10,10),BorderSizePixel=0,ScrollBarThickness=4,
        CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarImageColor3=Color3.fromRGB(180,30,30)},holder)
    make("UICorner",{CornerRadius=UDim.new(0,10)},list)
    list.Active=true;list.ScrollingEnabled=true;list.ScrollingDirection=Enum.ScrollingDirection.Y
    make("UIListLayout",{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder},list)
    list.ClipsDescendants=true
    local previousChatBottom=0
    table.insert(allConnections,list:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
        local follow=list.CanvasPosition.Y>=previousChatBottom-32
        previousChatBottom=math.max(0,list.AbsoluteCanvasSize.Y-list.AbsoluteWindowSize.Y)
        if follow then
            task.defer(function()
                if alive and list.Parent then
                    list.CanvasPosition=Vector2.new(0,math.max(0,list.AbsoluteCanvasSize.Y-list.AbsoluteWindowSize.Y))
                end
            end)
        end
    end))

    make("UIPadding",{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)},list)
    local input=make("TextBox",{Name="ChatInput",Position=UDim2.new(0,0,1,-47),Size=UDim2.new(1,-152,0,43),
        Text="",PlaceholderText="Escreva sua mensagem...",ClearTextOnFocus=false,MultiLine=false,
        BackgroundColor3=Color3.fromRGB(20,20,20),TextColor3=Color3.fromRGB(245,245,245),BorderSizePixel=0},holder)
    local send=make("TextButton",{Name="ChatSend",Position=UDim2.new(1,-96,1,-47),Size=UDim2.fromOffset(96,43),
        Text="ENVIAR",BackgroundColor3=Color3.fromRGB(180,30,30),TextColor3=Color3.fromRGB(245,245,245),BorderSizePixel=0},holder)
    make("UICorner",{CornerRadius=UDim.new(0,5)},input);make("UICorner",{CornerRadius=UDim.new(0,5)},send)
    local function connect(signal,fn,bucket)
        local c=signal:Connect(fn);table.insert(bucket or allConnections,c);return c
    end
    local function setStatus(text)
        if alive and status.Parent then status.Text=text end
    end
    local inviteModal
    local joinBusy=false
    local joinAttempt=0
    local function closeInviteModal()
        local old=inviteModal;inviteModal=nil
        if old then old:Destroy()end
    end
    local function confirmInviteAction(question,confirmText,confirmed)
        if not alive then return end
        closeInviteModal()
        local screen=holder:FindFirstAncestorOfClass("ScreenGui")
        if not screen then setStatus("Não foi possível abrir a confirmação.");return end
        local modal=make("ScreenGui",{Name="ArasakaChatInviteConfirm",ResetOnSpawn=false,DisplayOrder=screen.DisplayOrder+100,IgnoreGuiInset=false},screen.Parent)
        inviteModal=modal
        local shade=make("TextButton",{Name="InviteShade",Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=.35,Text="",AutoButtonColor=false},modal)
        local panel=make("Frame",{Name="InviteConfirmPanel",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(1,-24,0,238),BackgroundColor3=Color3.fromRGB(17,17,22),BorderSizePixel=0,Active=true},modal)
        make("UISizeConstraint",{MaxSize=Vector2.new(430,238)},panel)
        make("UICorner",{CornerRadius=UDim.new(0,12)},panel)
        make("TextLabel",{Position=UDim2.fromOffset(18,14),Size=UDim2.new(1,-36,0,30),BackgroundTransparency=1,Text="ARASAKA // CONFIRMAÇÃO",TextColor3=Color3.fromRGB(235,65,80),TextXAlignment=Enum.TextXAlignment.Left},panel)
        make("TextLabel",{Name="InviteQuestion",Position=UDim2.fromOffset(18,54),Size=UDim2.new(1,-36,0,108),BackgroundTransparency=1,Text=question,TextColor3=Color3.fromRGB(235,235,240),TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top},panel)
        local cancel=make("TextButton",{Name="InviteCancel",Position=UDim2.new(0,18,1,-62),Size=UDim2.new(.5,-24,0,44),Text="CANCELAR",BackgroundColor3=Color3.fromRGB(43,35,41),TextColor3=Color3.new(1,1,1),BorderSizePixel=0},panel)
        local yes=make("TextButton",{Name="InviteConfirm",Position=UDim2.new(.5,6,1,-62),Size=UDim2.new(.5,-24,0,44),Text="SIM (3)",Active=false,AutoButtonColor=false,BackgroundColor3=Color3.fromRGB(88,32,42),TextColor3=Color3.fromRGB(190,180,185),BorderSizePixel=0},panel)
        yes.TextSize=14;yes.TextWrapped=true
        make("UICorner",{CornerRadius=UDim.new(0,8)},cancel);make("UICorner",{CornerRadius=UDim.new(0,8)},yes)
        local localConnections={};local used=false;local readyAt=os.clock()+3
        local function bind(signal,fn)table.insert(localConnections,signal:Connect(fn))end
        local function close()
            if inviteModal==modal then inviteModal=nil end
            modal:Destroy()
        end
        bind(modal.Destroying,function()for _,c in ipairs(localConnections)do c:Disconnect()end end)
        bind(cancel.Activated,close);bind(shade.Activated,close)
        bind(yes.Activated,function()
            if used or not alive or inviteModal~=modal or os.clock()<readyAt then return end
            used=true;close()
            task.spawn(function()
                if not alive then return end
                local ok,err=pcall(confirmed)
                if not ok and alive then setStatus("Ação não concluída: "..tostring(err))end
            end)
        end)
        task.spawn(function()
            while alive and inviteModal==modal and modal.Parent and os.clock()<readyAt do
                yes.Text="SIM ("..math.ceil(readyAt-os.clock())..")";task.wait(.05)
            end
            if alive and inviteModal==modal and modal.Parent then
                yes.Text=confirmText;yes.Active=true;yes.AutoButtonColor=true
                yes.BackgroundColor3=Color3.fromRGB(180,30,45);yes.TextColor3=Color3.new(1,1,1)
            end
        end)
    end
    local function joinChatInvite(invite)
        local allowed,reason=Invite.CanJoin(invite,game.PlaceId,game.JobId)
        if not allowed then setStatus(reason);return end
        if joinBusy then setStatus("Uma entrada em servidor já está em andamento.");return end
        confirmInviteAction("Você está prestes a entrar em outro servidor e sair do servidor atual. Tem certeza?","SIM, ENTRAR",function()
            local can,why=Invite.CanJoin(invite,game.PlaceId,game.JobId)
            if not can then setStatus(why);return end
            if joinBusy then return end
            joinBusy=true;joinAttempt+=1;local attempt=joinAttempt;setStatus("Entrando no servidor convidado...")
            local ok,err=pcall(function()game:GetService("TeleportService"):TeleportToPlaceInstance(invite.placeId,invite.jobId,player)end)
            if not ok then joinBusy=false;setStatus("Não foi possível entrar: "..tostring(err));return end
            task.delay(20,function()if alive and joinBusy and joinAttempt==attempt then joinBusy=false;setStatus("Entrada não confirmada. O servidor pode estar cheio, fechado ou sem acesso.")end end)
        end)
    end
    connect(game:GetService("TeleportService").TeleportInitFailed,function(who,result,message)
        if alive and joinBusy and who==player then joinBusy=false;setStatus("Não foi possível entrar no servidor: "..tostring(message or result))end
    end)
    local share=make("TextButton",{Name="ChatShareServer",Position=UDim2.new(1,-146,1,-47),Size=UDim2.fromOffset(44,43),Text="↗",BackgroundColor3=Color3.fromRGB(96,25,38),TextColor3=Color3.fromRGB(250,230,235),BorderSizePixel=0},holder)
    share.TextSize=24
    -- Bounded multiline composer: the text scrolls inside its own clipped area.
    do
        local composer=make("ScrollingFrame",{Name="ChatComposerScroll",BackgroundColor3=Color3.fromRGB(20,20,20),BorderSizePixel=0,
            ClipsDescendants=true,ScrollBarThickness=3,ScrollBarImageColor3=Color3.fromRGB(180,30,45),
            ScrollingDirection=Enum.ScrollingDirection.Y,CanvasSize=UDim2.new(),Active=true},holder)
        make("UICorner",{CornerRadius=UDim.new(0,6)},composer)
        input.Parent=composer;input.BackgroundTransparency=1;input.MultiLine=true;input.TextWrapped=true
        input.TextXAlignment=Enum.TextXAlignment.Left;input.TextYAlignment=Enum.TextYAlignment.Top
        input.TextSize=15;input.ClipsDescendants=true
        input:SetAttribute("ArasakaNoTranslate",true)
        local pad=make("UIPadding",{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10),PaddingTop=UDim.new(0,11),PaddingBottom=UDim.new(0,10)},input)
        local measure=game:GetService("TextService")
        local updating=false
        local function layoutComposer(followCaret)
            if updating or not alive or not composer.Parent then return end
            updating=true
            local narrow=holder.AbsoluteSize.X<430
            local sendWidth=narrow and 70 or 96
            local reserved=sendWidth+56
            local width=math.max(50,holder.AbsoluteSize.X-reserved-24)
            local text=input.Text~=""and input.Text or input.PlaceholderText
            local bounds=measure:GetTextSize(text.." ",input.TextSize,input.Font,Vector2.new(width,100000))
            local height=math.max(43,bounds.Y+24)
            local maxHeight=math.clamp(math.floor(holder.AbsoluteSize.Y*.32),64,142)
            local visible=math.min(height,maxHeight)
            composer.Size=UDim2.new(1,-reserved,0,visible)
            composer.Position=UDim2.new(0,0,1,-visible-4)
            composer.CanvasSize=UDim2.fromOffset(0,height)
            input.Position=UDim2.new();input.Size=UDim2.new(1,-4,0,height)
            send.Size=UDim2.fromOffset(sendWidth,43);send.Position=UDim2.new(1,-sendWidth,1,-47)
            share.Position=UDim2.new(1,-sendWidth-50,1,-47)
            list.Size=UDim2.new(1,0,1,-(70+visible+12))
            local mentions=holder:FindFirstChild("ChatMentions")
            if mentions then mentions.Position=UDim2.new(0,0,1,-visible-12)end
            if followCaret and input.CursorPosition>0 then
                local prefix=input.Text:sub(1,input.CursorPosition-1)
                local caretY=measure:GetTextSize(prefix.." ",input.TextSize,input.Font,Vector2.new(width,100000)).Y+11
                local y=composer.CanvasPosition.Y
                if caretY>y+visible-8 then y=caretY-visible+8 elseif caretY-20<y then y=caretY-20 end
                composer.CanvasPosition=Vector2.new(0,math.clamp(y,0,math.max(0,height-visible)))
            end
            updating=false
        end
        connect(input:GetPropertyChangedSignal("Text"),function()layoutComposer(true)end)
        connect(input:GetPropertyChangedSignal("CursorPosition"),function()layoutComposer(true)end)
        connect(holder:GetPropertyChangedSignal("AbsoluteSize"),function()layoutComposer(false)end)
        task.defer(layoutComposer)
    end

    make("UICorner",{CornerRadius=UDim.new(0,5)},share)
    connect(share.Activated,function()
        if not connected or not socket then setStatus("Aguarde a conexão antes de compartilhar.");return end
        local place,job=game.PlaceId,game.JobId
        local payload=Invite.Encode(place,job)
        if not payload then setStatus("Este servidor não tem uma identificação válida para compartilhar.");return end
        confirmInviteAction("Você está prestes a compartilhar o link do seu servidor atual com todos no chat. Tem certeza?","SIM, COMPARTILHAR",function()
            if not connected or not socket then setStatus("Conexão perdida; tente compartilhar novamente.");return end
            if game.PlaceId~=place or game.JobId~=job then setStatus("O servidor mudou. Confirme um novo convite.");return end
            if os.clock()-lastSend<.5 then setStatus("Aguarde um instante para compartilhar.");return end
            lastSend=os.clock()
            local ok=pcall(function()socket:Send(Http:JSONEncode({type="MESSAGE",text=payload}))end)
            if ok then setStatus("Convite enviado ao chat.");playClickSound()else setStatus("Não foi possível enviar o convite. Verifique a conexão.")end
        end)
    end)

    local function chatEdition(data)
        local edition=tostring(data.edition or "Grátis"):lower()
        return edition=="premium"and "Premium"or "Grátis"
    end
    local function senderSuffix(data)
        if tonumber(data.userId)==ArasakaDev.OwnerId then return "" end
        local account=ArasakaDev.IsOwner and(" (@"..tostring(data.name or "?")..")")or""
        return account.." // "..chatEdition(data)
    end
    local function senderTitle(data)
        local name=tonumber(data.userId)==ArasakaDev.OwnerId and"Presas"or tostring(data.displayName or data.name or "Jogador")
        return ArasakaDev.Title(name,data.userId,senderSuffix(data))
    end
    local function brasiliaTime(stamp)
        local value=tonumber(stamp)
        if not value or value<=0 then return "--:--" end
        if value>100000000000 then value=value/1000 end
        return os.date("!%H:%M",math.floor(value)-10800)
    end
    -- Independent overlay: remains visible while the hub is minimized.
    local toastGui=make("ScreenGui",{AutoLocalize=false,Name="ArasakaChatNotifications",ResetOnSpawn=false,DisplayOrder=900,IgnoreGuiInset=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},tabChat:FindFirstAncestorOfClass("ScreenGui").Parent)
    local Tween=game:GetService("TweenService")
    local queue,showing={},false
    local function readingChat()
        local node=tabChat
        while node do
            if node:IsA("GuiObject") and not node.Visible then return false end
            if node:IsA("ScreenGui") then return node.Enabled end
            node=node.Parent
        end
        return false
    end
    local function notifyMessage(data)
        if tostring(data.userId)==tostring(player.UserId) or readingChat() then return end
        if #queue>=5 then table.remove(queue,1) end
        table.insert(queue,{userId=data.userId,displayName=data.displayName,username=data.name,suffix=senderSuffix(data),name=senderTitle(data),text=data.text,time=brasiliaTime(data.at)})
        if showing then return end
        showing=true
        task.spawn(function()
            while alive and #queue>0 do
                local item=table.remove(queue,1)
                if not readingChat() then
                    local bubble=make("TextButton",{Name="ChatNotification",AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,-130),Size=UDim2.new(1,-24,0,82),Text="",AutoButtonColor=false,BackgroundColor3=Color3.fromRGB(24,30,32),BackgroundTransparency=.04,BorderSizePixel=0,ClipsDescendants=true},toastGui)
                    make("UISizeConstraint",{MaxSize=Vector2.new(420,82)},bubble)
                    make("UICorner",{CornerRadius=UDim.new(0,16)},bubble)
                    make("UIStroke",{Color=Color3.fromRGB(68,80,78),Transparency=.35,Thickness=1,LineJoinMode=Enum.LineJoinMode.Round},bubble)
                    make("ImageLabel",{Name="ArasakaLogo",Image="rbxassetid://132397224962668",BackgroundTransparency=1,Position=UDim2.fromOffset(14,23),Size=UDim2.fromOffset(36,36),ScaleType=Enum.ScaleType.Fit},bubble)
                    local name=make("TextLabel",{Name="ChatSender",RichText=true,Text=item.name,Position=UDim2.fromOffset(64,10),Size=UDim2.new(1,-125,0,24),BackgroundTransparency=1,TextColor3=Color3.fromRGB(246,248,247),TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},bubble)
                    ArasakaDev.Decorate(name,item.userId,item.displayName or item.username,item.username,item.suffix)
                    local body=make("TextLabel",{Name="ChatMessageBody",Text=item.text,Position=UDim2.fromOffset(64,36),Size=UDim2.new(1,-80,0,34),BackgroundTransparency=1,TextColor3=Color3.fromRGB(198,210,205),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,TextTruncate=Enum.TextTruncate.AtEnd},bubble)
                    name.TextSize=16;body.TextSize=14;body.Font=Enum.Font.Gotham
                    local time=make("TextLabel",{Name="ChatTimestamp",Text=item.time,Position=UDim2.new(1,-59,0,13),Size=UDim2.fromOffset(45,18),BackgroundTransparency=1,TextColor3=Color3.fromRGB(155,169,163),TextXAlignment=Enum.TextXAlignment.Right},bubble)
                    time.TextSize=11;time.Font=Enum.Font.Gotham

                    local dismissed=false
                    local click=bubble.Activated:Connect(function()dismissed=true end)
                    Tween:Create(bubble,TweenInfo.new(.38,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Position=UDim2.new(.5,0,0,12)}):Play()
                    local deadline=os.clock()+5
                    repeat task.wait(.1) until not alive or dismissed or readingChat() or os.clock()>=deadline
                    if alive then
                        Tween:Create(bubble,TweenInfo.new(.28,Enum.EasingStyle.Quart,Enum.EasingDirection.In),{Position=UDim2.new(.5,0,0,-130)}):Play()
                        task.wait(.3)
                    end
                    click:Disconnect();bubble:Destroy()
                end
            end
            showing=false
        end)
    end
    Core:AddCleanup("Chat",function()queue={};toastGui:Destroy()end)

    local sequence=0
    local cardsById = {}
    local Translation=(function()
        local T={Cache={},Order={},Busy=false,LastAt=-math.huge}
        local strings={
            en={"Translate","Show original","Translating…","Translation unavailable. Tap to retry.","Translated","Wait for the previous translation."},
            pt={"Traduzir","Ver original","Traduzindo…","Tradução indisponível. Toque para tentar novamente.","Traduzido","Aguarde a tradução anterior."},
            es={"Traducir","Ver original","Traduciendo…","Traducción no disponible. Toca para reintentar.","Traducido","Espera la traducción anterior."},
            fr={"Traduire","Voir l’original","Traduction…","Traduction indisponible. Réessayer.","Traduit","Attendez la traduction précédente."},
            de={"Übersetzen","Original anzeigen","Übersetzung…","Übersetzung nicht verfügbar. Erneut versuchen.","Übersetzt","Vorherige Übersetzung abwarten."},
            ru={"Перевести","Показать оригинал","Перевод…","Перевод недоступен. Повторите попытку.","Переведено","Дождитесь предыдущего перевода."},
            ja={"翻訳","原文を表示","翻訳中…","翻訳できません。再試行してください。","翻訳済み","前の翻訳をお待ちください。"},
            zh={"翻译","显示原文","翻译中…","暂时无法翻译，请重试。","已翻译","请等待上一次翻译完成。"},
            ko={"번역","원문 보기","번역 중…","번역할 수 없습니다. 다시 시도하세요.","번역됨","이전 번역이 끝날 때까지 기다려 주세요."},
        }
        function T.Locale()
            local locale
            pcall(function()locale=game:GetService("LocalizationService").RobloxLocaleId end)
            if type(locale)~="string"or locale==""then pcall(function()locale=player.LocaleId end)end
            locale=tostring(locale or"en-us"):lower():gsub("_","-")
            if locale:sub(1,2)=="zh"then
                if locale:find("tw",1,true)or locale:find("hant",1,true)or locale:find("hk",1,true)then return"zh-TW"end
                return"zh-CN"
            end
            local language=locale:match("^([a-z][a-z])")or"en"
            if language=="fi"and locale:sub(1,3)=="fil"then return"tl"end
            return language
        end
        function T.Decode(raw)
            if type(raw)~="string"or #raw>200000 then return nil end
            local ok,data=pcall(Http.JSONDecode,Http,raw)
            if not ok or type(data)~="table"or type(data[1])~="table"then return nil end
            local pieces={}
            for _,segment in ipairs(data[1])do
                if type(segment)=="table"and type(segment[1])=="string"then table.insert(pieces,segment[1])end
            end
            local result=table.concat(pieces)
            if result==""or #result>20000 then return nil end
            return result
        end
        function T.Fetch(text,target)
            T.Backoff=T.Backoff or {}
            local fn=request or http_request or(syn and syn.request)
            local function get(url,provider)
                if (T.Backoff[provider]or 0)>os.clock()then return nil,"rateLimited"end
                local ok,response=pcall(function()
                    if type(fn)=="function"then return fn({Url=url,Method="GET",Timeout=15})end
                    return {StatusCode=200,Body=game:HttpGet(url)}
                end)
                if not ok or type(response)~="table"then return nil,"unavailable"end
                local status=tonumber(response.StatusCode)
                if status==429 then T.Backoff[provider]=os.clock()+60;return nil,"rateLimited"end
                if status~=200 then return nil,"unavailable"end
                return response.Body
            end
            local raw,reason=get("https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&dt=t&tl="..Http:UrlEncode(target).."&q="..Http:UrlEncode(text),"Google")
            local value=raw and T.Decode(raw)
            if value then return value,nil,"Google"end
            -- Independent backup, with its own limits; no retries against a blocked provider.
            local chunks,chunk={},""
            for _,codepoint in utf8.codes(text)do
                local char=utf8.char(codepoint)
                if #chunk+#char>450 then table.insert(chunks,chunk);chunk=""end
                chunk..=char
            end
            if chunk~=""then table.insert(chunks,chunk)end
            local translated={}
            for _,part in ipairs(chunks)do
                local body,problem=get("https://api.mymemory.translated.net/get?q="..Http:UrlEncode(part).."&langpair="..Http:UrlEncode("autodetect|"..target),"MyMemory")
                if not body then return nil,problem or reason end
                local ok,data=pcall(Http.JSONDecode,Http,body)
                if not ok or type(data)~="table"then return nil,"unavailable"end
                if data.quotaFinished or tonumber(data.responseStatus)==429 then
                    T.Backoff.MyMemory=os.clock()+60;return nil,"rateLimited"
                end
                local result=data.responseData and data.responseData.translatedText
                if tonumber(data.responseStatus)~=200 or type(result)~="string"or result==""then return nil,"unavailable"end
                result=result:gsub("&#(%d+);",function(n)local cp=tonumber(n);if cp and cp<=1114111 and not(cp>=55296 and cp<=57343)then return utf8.char(cp)end;return "&#"..n..";"end)
                for entity,char in pairs({["&quot;"]='"',["&#39;"]="'",["&lt;"]="<",["&gt;"]=">",["&amp;"]="&"})do result=result:gsub(entity,function()return char end)end
                table.insert(translated,result)
            end
            return table.concat(translated," "),nil,"MyMemory"
        end
        function T.Remember(key,value)
            if not T.Cache[key]then table.insert(T.Order,key)end
            T.Cache[key]=value
            while #T.Order>150 do local old=table.remove(T.Order,1);T.Cache[old]=nil end
        end
        function T.Attach(header,body,content,data)
            local original=data.text
            local target=T.Locale()
            local ui=strings[target:match("^([a-z]+)")]or strings.en
            local shown=false
            local translated=nil
            local busy=false
            local provider="Google"
            local key=target..":"..tostring(data.id)..":"..original
            local button=make("TextButton",{Name="ChatTranslate",Text="文A",Position=UDim2.new(1,-34,0,0),Size=UDim2.fromOffset(32,28),BackgroundColor3=Color3.fromRGB(35,35,43),BorderSizePixel=0,TextColor3=Color3.fromRGB(210,215,225),AutoButtonColor=true},header)
            button.Font=Enum.Font.SourceSansBold;button.TextSize=17
            button:SetAttribute("ArasakaNoTranslate",true);button:SetAttribute("TranslationTarget",target)
            button:SetAttribute("ArasakaChatTranslationUI",true)
            button:SetAttribute("ActionLabel",ui[1]);button:SetAttribute("TranslationProvider","Google")
            make("UICorner",{CornerRadius=UDim.new(0,6)},button)
            local note=make("TextLabel",{Name="ChatTranslationNote",Text="",LayoutOrder=3,Visible=false,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,TextColor3=Color3.fromRGB(150,160,170),TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left},content)
            note.Font=Enum.Font.Gotham;note.TextSize=11;note:SetAttribute("ArasakaNoTranslate",true)
            local function info(text)if note.Parent then note.Text=text;note.Visible=text~=""end end
            local function apply()
                if not alive or not body.Parent or not button.Parent then return end
                body.RichText=false
                body.Text=shown and translated or original
                button.Text=shown and"↶"or"文A"
                button.TextColor3=shown and Color3.fromRGB(105,210,170)or Color3.fromRGB(210,215,225)
                button:SetAttribute("ActionLabel",shown and ui[2]or ui[1])
                info(shown and(ui[5].." · "..target.." · "..provider.." · "..ui[2])or"")
            end
            local function toggle()
                if busy or not alive then return end
                if shown then shown=false;apply();return end
                target=T.Locale();ui=strings[target:match("^([a-z]+)")]or strings.en
                key=target..":"..tostring(data.id)..":"..original
                button:SetAttribute("TranslationTarget",target)
                translated=T.Cache[key]
                if translated then shown=true;apply();return end
                if T.Busy or os.clock()-T.LastAt<1 then info(ui[6]);return end
                busy=true;T.Busy=true;T.LastAt=os.clock()
                button.Text="…";info(ui[3])
                -- A slow request keeps its lock: another click never duplicates it.
                task.delay(16,function()if busy and alive and button.Parent then info(ui[3].." · Google")end end)
                task.spawn(function()
                    local ok,value,reason,usedProvider=pcall(T.Fetch,original,target)
                    T.Busy=false;busy=false
                    if not alive or not button.Parent or not body.Parent then return end
                    if ok and type(value)=="string"and value~=""then
                        provider=usedProvider or "Google";T.Remember(key,value);translated=value;shown=true;apply()
                    else button.Text="文A";body.Text=original;button:SetAttribute("TranslationError",reason or "unavailable");info(ui[4]..(reason=="rateLimited"and" · HTTP 429"or""))end
                end)
            end
            -- Owned by this message's GUI; destroying the card disconnects it.
            button.Activated:Connect(toggle)
            return{Button=button,Toggle=toggle,Note=note}
        end
        return T
    end)()

    -- Explicit heights avoid stale nested AutomaticSize results when opening history.
    local function bindChatCardLayout(card)
        local content=card:FindFirstChild("MessageContent")
        local header=content and content:FindFirstChild("ChatMessageHeader")
        local sender=header and header:FindFirstChild("ChatSender")
        if not sender then return end
        local body=content:FindFirstChild("ChatMessageBody")
        local note=content:FindFirstChild("ChatTranslationNote")
        local stamp=content:FindFirstChild("ChatTimestamp")
        local joinButton=content:FindFirstChild("ChatInviteJoin")
        local textService=game:GetService("TextService")
        local connections={}
        local queued=false
        local disposed=false
        card.ClipsDescendants=true
        card.AutomaticSize=Enum.AutomaticSize.None
        content.AutomaticSize=Enum.AutomaticSize.None
        header.AutomaticSize=Enum.AutomaticSize.None
        for _,label in ipairs({sender,body,note,stamp})do
            label.AutomaticSize=Enum.AutomaticSize.None
        end
        local function height(label,width,minimum)
            local text=label.Text
            if label.RichText then text=text:gsub("<[^>]->","")end
            local bounds=textService:GetTextSize(text,label.TextSize,label.Font,Vector2.new(math.max(1,width),100000))
            return math.max(minimum,math.ceil(bounds.Y)+2)
        end
        local function resize()
            queued=false
            if disposed or not card.Parent then return end
            local width=math.max(1,content.AbsoluteSize.X)
            local headHeight=height(sender,width-42,28)
            sender.Size=UDim2.new(1,-42,0,headHeight)
            header.Size=UDim2.new(1,0,0,headHeight)
            local bodyHeight=height(body,width,body.TextSize)
            body.Size=UDim2.new(1,0,0,bodyHeight)
            local noteHeight=note.Visible and height(note,width,note.TextSize)or 0
            note.Size=UDim2.new(1,0,0,noteHeight)
            local stampHeight=math.max(16,stamp.TextSize+2)
            stamp.Size=UDim2.new(1,0,0,stampHeight)
            local total=headHeight+bodyHeight+stampHeight+10
            if note.Visible then total+=noteHeight+5 end
            if joinButton and joinButton.Visible then total+=joinButton.Size.Y.Offset+5 end
            content.Size=UDim2.new(1,-54,0,math.max(42,total))
            card.Size=UDim2.new(1,-4,0,math.max(42,total)+16)
        end
        local function schedule()
            if disposed or queued then return end
            queued=true;task.defer(resize)
        end
        local function watch(object,property)
            table.insert(connections,object:GetPropertyChangedSignal(property):Connect(schedule))
        end
        watch(content,"AbsoluteSize")
        for _,label in ipairs({sender,body,note,stamp})do
            for _,property in ipairs({"Text","TextSize","Font","RichText","Visible"})do watch(label,property)end
        end
        table.insert(connections,card.Destroying:Connect(function()
            disposed=true
            for _,connection in ipairs(connections)do connection:Disconnect()end
        end))
        resize();schedule()
    end

    -- Suggestions use the authors of the last ten messages, without changing the server protocol.
    local mentionPopup=make("Frame",{Name="ChatMentions",AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,0,1,-54),Size=UDim2.new(1,0,0,180),Visible=false,BackgroundColor3=Color3.fromRGB(23,23,28),BorderSizePixel=0,ZIndex=25,ClipsDescendants=true},holder)
    make("UICorner",{CornerRadius=UDim.new(0,9)},mentionPopup)
    local mentionTitle=make("TextLabel",{Text="MENCIONAR // ÚLTIMAS 10 MENSAGENS",Position=UDim2.fromOffset(10,0),Size=UDim2.new(1,-20,0,30),BackgroundTransparency=1,TextColor3=Color3.fromRGB(235,80,95),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=26},mentionPopup)
    mentionTitle.TextSize=12
    local mentionList=make("ScrollingFrame",{Name="MentionChoices",Position=UDim2.fromOffset(6,32),Size=UDim2.new(1,-12,1,-38),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Active=true,ScrollingEnabled=true,ScrollingDirection=Enum.ScrollingDirection.Y,ZIndex=26},mentionPopup)
    make("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},mentionList)
    local suppressedMentionText
    local function recentMentions(query)
        local result,users={},{}
        query=(query or ""):lower()
        for i=#history,math.max(1,#history-9),-1 do
            local entry=history[i]
            local key=tostring(entry.userId or entry.name or "")
            if key==""then key=tostring(entry.name)end
            if not users[key]then
                users[key]=true
                local name=tostring(entry.displayName or entry.name or "Jogador"):gsub("[\r\n@]","")
                if query==""or name:lower():find(query,1,true)then table.insert(result,{id=tostring(entry.userId or ""),name=name})end
            end
        end
        return result
    end
    local function refreshMentions()
        local text=input.Text
        local start,query=text:match("()@([^@\r\n]*)$")
        if not start or suppressedMentionText==text then mentionPopup.Visible=false;return end
        local choices=recentMentions(query)
        for _,row in ipairs(mentionList:GetChildren())do if row:IsA("GuiObject")then row:Destroy()end end
        if #choices==0 then mentionPopup.Visible=false;return end
        mentionPopup.Size=UDim2.new(1,0,0,math.min(32+#choices*46,math.max(90,holder.AbsoluteSize.Y-88)))
        for i,entry in ipairs(choices)do
            local row=make("TextButton",{Name="MentionChoice",Text="",LayoutOrder=i,Size=UDim2.new(1,-6,0,42),BackgroundColor3=Color3.fromRGB(31,30,35),BorderSizePixel=0,ZIndex=27},mentionList)
            make("UICorner",{CornerRadius=UDim.new(0,6)},row)
            local image=make("ImageLabel",{Size=UDim2.fromOffset(30,30),Position=UDim2.fromOffset(6,6),BackgroundTransparency=1,Image=entry.id:match("^%d+$")and("rbxthumb://type=AvatarHeadShot&id="..entry.id.."&w=150&h=150")or"",ZIndex=28},row)
            make("UICorner",{CornerRadius=UDim.new(1,0)},image)
            local name=make("TextLabel",{Text="@"..entry.name,Position=UDim2.fromOffset(44,0),Size=UDim2.new(1,-50,1,0),BackgroundTransparency=1,TextColor3=Color3.fromRGB(240,240,245),TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=28},row)
            name:SetAttribute("ArasakaNoTranslate",true);name.AutoLocalize=false
            row.Activated:Connect(function()
                local prefix=input.Text:match("^(.*)@[^@\r\n]*$")
                if not prefix then mentionPopup.Visible=false;return end
                local value=prefix.."@"..entry.name.." "
                suppressedMentionText=value;input.Text=value;mentionPopup.Visible=false
                input:CaptureFocus();input.CursorPosition=#input.Text+1
            end)
        end
        mentionList.CanvasPosition=Vector2.zero;mentionPopup.Visible=true
    end
    connect(input:GetPropertyChangedSignal("Text"),refreshMentions)
    connect(input.FocusLost,function()
        task.delay(.2,function()if alive and not input:IsFocused()then mentionPopup.Visible=false end end)
    end)

    local function addMessage(data, live)
        if not alive or type(data)~="table" or type(data.id)~="string" or seen[data.id] or type(data.text)~="string" then return end
        if not historyById[data.id] and not remember(data) then return end
        saveHistory()
        refreshMentions()
        local wasAtBottom = #messages == 0 or list.CanvasPosition.Y >= math.max(0,list.AbsoluteCanvasSize.Y-list.AbsoluteWindowSize.Y)-32
        seen[data.id]=true;table.insert(seenOrder,data.id)
        if #seenOrder>160 then seen[table.remove(seenOrder,1)]=nil end
        local invite=Invite.Decode(data.text)
        if live then
            local notification=data
            if invite then notification=table.clone(data);notification.text=tostring(data.displayName or data.name or "Jogador").." está convidando você para se juntar a ele!"end
            notifyMessage(notification)
        end
        sequence+=1
        local card=make("Frame",{Name="ChatMessage",LayoutOrder=sequence,Size=UDim2.new(1,-4,0,0),AutomaticSize=Enum.AutomaticSize.Y,
            BackgroundColor3=Color3.fromRGB(18,18,18),BorderSizePixel=0},list)
        make("UICorner",{CornerRadius=UDim.new(0,10)},card)
        make("UIPadding",{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9)},card)
        local userId=tostring(data.userId or "")
        local avatar=make("ImageLabel",{Name="PlayerAvatar",Position=UDim2.fromOffset(0,0),Size=UDim2.fromOffset(42,42),
            BackgroundColor3=Color3.fromRGB(32,32,32),BorderSizePixel=0,ScaleType=Enum.ScaleType.Crop,
            Image=userId:match("^%d+$") and ("rbxthumb://type=AvatarHeadShot&id="..userId.."&w=150&h=150") or ""},card)
        make("UICorner",{CornerRadius=UDim.new(1,0)},avatar)
        make("UIStroke",{Color=Color3.fromRGB(65,35,35),Thickness=1},avatar)
        local content=make("Frame",{Name="MessageContent",Position=UDim2.fromOffset(54,0),Size=UDim2.new(1,-54,0,42),
            AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1},card)
        make("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},content)
        local messageHeader=make("Frame",{Name="ChatMessageHeader",LayoutOrder=1,Size=UDim2.new(1,0,0,28),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1},content)
        local sender=make("TextLabel",{Name="ChatSender",RichText=true,Text=senderTitle(data),
            LayoutOrder=1,Size=UDim2.new(1,-42,0,28),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,BackgroundTransparency=1,
            TextColor3=Color3.fromRGB(230,85,85),TextXAlignment=Enum.TextXAlignment.Left},messageHeader)
        ArasakaDev.Decorate(sender,data.userId,tostring(data.displayName or data.name or "Jogador"),data.name,senderSuffix(data))
        local sentTime=make("TextLabel",{Name="ChatTimestamp",Text=brasiliaTime(data.at),LayoutOrder=4,Size=UDim2.new(1,0,0,16),BackgroundTransparency=1,TextColor3=Color3.fromRGB(140,145,151),TextXAlignment=Enum.TextXAlignment.Right},content)
        sentTime.TextSize=11;sentTime.Font=Enum.Font.Gotham
        local messageBody=make("TextLabel",{Name="ChatMessageBody",Text=invite and(tostring(data.displayName or data.name or "Jogador").." está convidando você para se juntar a ele!")or data.text,LayoutOrder=2,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,
            BackgroundTransparency=1,TextColor3=Color3.fromRGB(235,235,235),TextXAlignment=Enum.TextXAlignment.Left},content)
        if invite then
            card.Name="ChatServerInvite"
            card:SetAttribute("InvitePlaceId",invite.placeId);card:SetAttribute("InviteJobId",invite.jobId)
            local note=make("TextLabel",{Name="ChatTranslationNote",Text="",Visible=false,Size=UDim2.new(),BackgroundTransparency=1},content)
            local can,why=Invite.CanJoin(invite,game.PlaceId,game.JobId)
            local enter=make("TextButton",{Name="ChatInviteJoin",Text=can and"ENTRAR ↗"or(invite.placeId==game.PlaceId and"VOCÊ JÁ ESTÁ AQUI"or"OUTRO JOGO"),LayoutOrder=3,Size=UDim2.new(1,0,0,44),BackgroundColor3=can and Color3.fromRGB(180,30,45)or Color3.fromRGB(72,34,43),TextColor3=Color3.new(1,1,1),BorderSizePixel=0,AutoButtonColor=can},content)
            make("UICorner",{CornerRadius=UDim.new(0,8)},enter)
            enter.TextSize=14;enter.TextWrapped=true
            enter.Activated:Connect(function()if can then joinChatInvite(invite)else setStatus(why)end end)
        else Translation.Attach(messageHeader,messageBody,content,data)end
        card:SetAttribute("ChatMessageId",data.id)
        bindChatCardLayout(card)
        table.insert(messages,card)
        cardsById[data.id]=card
        for id, oldCard in pairs(cardsById) do
            if not historyById[id] then oldCard:Destroy();cardsById[id]=nil end
        end
        messages={}
        for order, entry in ipairs(history) do
            local existing=cardsById[entry.id]
