    introTop.Position = UDim2.new(0, 10, 0, 8)
    introTop.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    introTop.BorderSizePixel = 0
    Instance.new("UICorner", introTop).CornerRadius = UDim.new(0, 4)
    local introStroke = Instance.new("UIStroke", introTop)
    introStroke.Color = Color3.fromRGB(42, 42, 42)
    local introAccent = Instance.new("Frame", introTop)
    introAccent.Size = UDim2.new(0, 3, 1, 0)
    introAccent.BackgroundColor3 = Color3.fromRGB(236, 64, 88)
    introAccent.BorderSizePixel = 0
    local introLabel = Instance.new("TextLabel", introTop)
    introLabel.Size = UDim2.new(1, -32, 0, 25)
    introLabel.Position = UDim2.new(0, 17, 0, 11)
    introLabel.BackgroundTransparency = 1
    introLabel.Text = "BEM-VINDO DE VOLTA // @" .. player.Name
    introLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
    introLabel.Font = Enum.Font.GothamBlack
    introLabel.TextSize = 15
    introLabel.TextXAlignment = Enum.TextXAlignment.Left
    local introSub = Instance.new("TextLabel", introTop)
    introSub.Size = UDim2.new(1, -32, 0, 16)
    introSub.Position = UDim2.new(0, 17, 0, 39)
    introSub.BackgroundTransparency = 1
    introSub.Text = "REDE ARASAKA // STATUS DO CLIENTE: ONLINE"
    introSub.TextColor3 = Color3.fromRGB(145, 35, 35)
    introSub.Font = Enum.Font.Code
    introSub.TextSize = 12
    introSub.TextXAlignment = Enum.TextXAlignment.Left
    local sessionBadge = Instance.new("TextLabel", introTop)
    sessionBadge.Size = UDim2.new(0, 190, 0, 28)
    sessionBadge.Position = UDim2.new(1, -205, 0.5, -14)
    sessionBadge.BackgroundColor3 = Color3.fromRGB(21, 21, 21)
    sessionBadge.BorderSizePixel = 0
    sessionBadge.Text = "●  " .. Core.Version
    sessionBadge.TextColor3 = Color3.fromRGB(230, 170, 70)
    sessionBadge.Font = Enum.Font.Code
    sessionBadge.TextSize = 11
    sessionBadge.TextWrapped = true
    Instance.new("UICorner", sessionBadge).CornerRadius = UDim.new(0, 3)
    local statsGrid = Instance.new("Frame", tabInicio)
    statsGrid.Size = UDim2.new(1, -20, 0, 205)
    statsGrid.Position = UDim2.new(0, 10, 0, 88)
    statsGrid.BackgroundTransparency = 1
    local grid = Instance.new("UIGridLayout", statsGrid)
    grid.CellSize = UDim2.new(0.5, -6, 0, 96)
    grid.CellPadding = UDim2.new(0, 8, 0, 8)
    grid.SortOrder = Enum.SortOrder.LayoutOrder
    local function CriarStatCard(titulo, icone, order)
        local card = Instance.new("Frame", statsGrid)
        card.LayoutOrder = order
        card.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
        card.BorderSizePixel = 0
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 4)
        local stroke = Instance.new("UIStroke", card)
        stroke.Color = Color3.fromRGB(35, 35, 35)
        local accent = Instance.new("Frame", card)
        accent.Size = UDim2.new(0, 2, 0, 52)
        accent.Position = UDim2.new(0, 0, 0.5, -26)
        accent.BackgroundColor3 = Color3.fromRGB(150, 28, 28)
        accent.BorderSizePixel = 0
        local icon = Instance.new("TextLabel", card)
        icon.Size = UDim2.new(0, 30, 0, 30)
        icon.Position = UDim2.new(0, 12, 0, 13)
        icon.BackgroundColor3 = Color3.fromRGB(22, 10, 10)
        icon.BorderSizePixel = 0
        icon.Text = icone
        icon.TextSize = 15
        Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 3)
        local title = Instance.new("TextLabel", card)
        title.Size = UDim2.new(1, -56, 0, 16)
        title.Position = UDim2.new(0, 50, 0, 14)
        title.BackgroundTransparency = 1
        title.Text = string.upper(titulo)
        title.TextColor3 = Color3.fromRGB(105, 105, 105)
        title.Font = Enum.Font.Code
        title.TextSize = 12
        title.TextXAlignment = Enum.TextXAlignment.Left
        local value = Instance.new("TextLabel", card)
        value.Size = UDim2.new(1, -56, 0, 27)
        value.Position = UDim2.new(0, 50, 0, 32)
        value.BackgroundTransparency = 1
        value.Text = "CARREGANDO..."
        value.TextColor3 = Color3.fromRGB(244, 247, 252)
        value.Font = Enum.Font.GothamBold
        value.TextSize = 16
        value.TextXAlignment = Enum.TextXAlignment.Left
        value.RichText = true
        return value
    end
    local lblForca = CriarStatCard("Forca", "💪", 1)
    local lblDura = CriarStatCard("Durabilidade", "🛡", 2)
    local lblAgil = CriarStatCard("Agilidade", "⚡", 3)
    local lblRebirths = CriarStatCard("Rebirths", "🔄️", 4)
    local sessionPanel = Instance.new("Frame", tabInicio)
    sessionPanel.Size = UDim2.new(1, -20, 0, 67)
    sessionPanel.Position = UDim2.new(0, 10, 0, 304)
    sessionPanel.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
    sessionPanel.BorderSizePixel = 0
    Instance.new("UICorner", sessionPanel).CornerRadius = UDim.new(0, 4)
    local sessionStroke = Instance.new("UIStroke", sessionPanel)
    sessionStroke.Color = Color3.fromRGB(35, 35, 35)
    local playIcon = Instance.new("TextLabel", sessionPanel)
    playIcon.Size = UDim2.new(0, 35, 0, 35)
    playIcon.Position = UDim2.new(0, 12, 0.5, -17)
    playIcon.BackgroundColor3 = Color3.fromRGB(22, 10, 10)
    playIcon.BorderSizePixel = 0
    playIcon.Text = "◷"
    playIcon.TextColor3 = Color3.fromRGB(236, 64, 88)
    playIcon.TextSize = 17
    Instance.new("UICorner", playIcon).CornerRadius = UDim.new(0, 3)
    local playTitle = Instance.new("TextLabel", sessionPanel)
    playTitle.Size = UDim2.new(0.5, 0, 0, 15)
    playTitle.Position = UDim2.new(0, 58, 0, 12)
    playTitle.BackgroundTransparency = 1
    playTitle.Text = "TEMPO DE SESSAO"
    playTitle.TextColor3 = Color3.fromRGB(105, 105, 105)
    playTitle.Font = Enum.Font.Code
    playTitle.TextSize = 8
    playTitle.TextXAlignment = Enum.TextXAlignment.Left
    local lblPlaytime = Instance.new("TextLabel", sessionPanel)
    lblPlaytime.Size = UDim2.new(0.6, 0, 0, 24)
    lblPlaytime.Position = UDim2.new(0, 58, 0, 29)
    lblPlaytime.BackgroundTransparency = 1
    lblPlaytime.Text = "00h 00m 00s"
    lblPlaytime.TextColor3 = Color3.fromRGB(244, 247, 252)
    lblPlaytime.Font = Enum.Font.GothamBold
    lblPlaytime.TextSize = 13
    lblPlaytime.TextXAlignment = Enum.TextXAlignment.Left
    local sessionCode = Instance.new("TextLabel", sessionPanel)
    sessionCode.Size = UDim2.new(0, 190, 0, 18)
    sessionCode.Position = UDim2.new(1, -202, 0.5, -9)
    sessionCode.BackgroundTransparency = 1
    sessionCode.Text = "SYS://ARASAKA/CLIENTE\nID://" .. tostring(player.UserId)
    sessionCode.TextColor3 = Color3.fromRGB(70, 70, 70)
    sessionCode.Font = Enum.Font.Code
    sessionCode.TextSize = 7
    sessionCode.TextXAlignment = Enum.TextXAlignment.Right
    local initialStats = { Forca = nil, Dura = nil, Agil = nil, Rebirths = nil }
    local function getRawStat(nome1, nome2)
        return Utils.ReadStat(player, nome1, nome2)
    end
    initialStats.Forca = getRawStat("Muscle", "Strength")
    initialStats.Dura = getRawStat("Durability")
    initialStats.Agil = getRawStat("Agility", "Speed")
    initialStats.Rebirths = getRawStat("Rebirths", "Rebirth")
    Core:StartWorker("UI.DashboardStats", function(isAlive)
        while isAlive() do
            if abas["Início"] and abas["Início"].container.Visible then
                pcall(function()
                    local curForca = getRawStat("Muscle", "Strength")
                    local curDura = getRawStat("Durability")
                    local curAgil = getRawStat("Agility", "Speed")
                    local curRebirths = getRawStat("Rebirths", "Rebirth")
                    local gainForca = curForca - (initialStats.Forca or curForca)
                    local gainDura = curDura - (initialStats.Dura or curDura)
                    local gainAgil = curAgil - (initialStats.Agil or curAgil)
                    local gainRebirths = curRebirths - (initialStats.Rebirths or curRebirths)
                    lblForca.Text = string.format("%s <font color='#50ff50'>(+%s)</font>", FormatNumber(curForca), FormatNumber(gainForca))
                    lblDura.Text = string.format("%s <font color='#50ff50'>(+%s)</font>", FormatNumber(curDura), FormatNumber(gainDura))
                    lblAgil.Text = string.format("%s <font color='#50ff50'>(+%s)</font>", FormatNumber(curAgil), FormatNumber(gainAgil))
                    lblRebirths.Text = string.format("%s <font color='#50ff50'>(+%s)</font>", FormatNumber(curRebirths), FormatNumber(gainRebirths))
                    local elapsed = os.time() - startTime
                    local hours = math.floor(elapsed / 3600)
                    local mins = math.floor((elapsed % 3600) / 60)
                    local secs = elapsed % 60
                    lblPlaytime.Text = string.format("%02dh %02dm %02ds", hours, mins, secs)
                end)
            end
            task.wait(1)
        end
    end)
    local FarmResumeContext = {
        Saved = false,
        FarmName = nil,
        CFrame = nil,
        ToolName = nil,
        Prompt = nil,
        SavedAt = 0,
    }
    local BossDamageHudState = {
        AutoBossEnabled = false,
        BossAlive = false,
    }
    local QuestBossDamageTeam
    local PauseFarmsForQuest = function() end
    local ResumeFarmsAfterQuest = function() end
    local RestoreFarmContext = function() return false end
    local RestoreQuestFarmContext = function() return false end
    local CaptureBossReturnContext = function() return false end
    local FarmQuestPaused = false
    local BossPriorityNow = function() return false end
    local BossAutoEnabled = function() return false end
    -- Shared with Enchantments: these helpers must outlive Farms:Init's scope.
    local getBossTargetForFarm, equipPunch, queueBossWeight
    function Farms:Init()
(function()
    local recent,previous={},{}
    local function stats(p)
        local ls=p:FindFirstChild("leaderstats");local result={}
        for _,key in ipairs({"Strength","Durability","Agility"})do
            local v=(ls and ls:FindFirstChild(key))or p:FindFirstChild(key)
            if key=="Strength"and not v then v=ls and ls:FindFirstChild("Muscle")end
            if v then result[key]=tonumber(v.Value)end
        end
        return result
    end
    Core:StartWorker("Farms.TrainingReturnObserve",function(alive)
        while alive()do
            local current=stats(player)
            for key,value in pairs(current)do if previous[key]and value>previous[key]then recent[key]=os.clock()end end
            previous=current;task.wait(.25)
        end
    end)
    local function mounted(c,h)
        return h.SeatPart~=nil or c:GetAttribute("MachineStandingMount")==true or c:GetAttribute("MachineScaleFrozen")==true
    end
    local function nearestSeat(position)
        local folder=workspace:FindFirstChild("machinesFolder");local best,distance=nil,30
        if folder then for _,m in ipairs(folder:GetChildren())do
            local seat=m:FindFirstChild("interactSeat",true)
            if seat and seat:IsA("Seat")then
                local d=(seat.Position-position).Magnitude
                local vertical=math.abs(seat.Position.Y-position.Y)
                if vertical<=100 then
                    local horizontal=(Vector3.new(seat.Position.X,position.Y,seat.Position.Z)-position).Magnitude
                    d=math.min(d,horizontal+vertical*.1)
                end
                if m:IsA("Model")then d=math.min(d,(m:GetPivot().Position-position).Magnitude)end
                if d<distance then best,distance=seat,d end
            end
        end end
        return best
    end
    function Core:TrainingGainsRecent(keys,seconds)
        for _,key in ipairs(keys)do if recent[key]and os.clock()-recent[key]<(seconds or 8)then return true end end
        return false
    end
    function Core:CaptureTrainingReturn(p)
        Core:StopWorker("Farms.TrainingReturnVerify")
        local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
        if not r or not h or h.Health<=0 then return nil end
        local tool=c:FindFirstChildOfClass("Tool");local belt=p:FindFirstChild("treadmillInUse");local machine=p:FindFirstChild("machineInUse")
        local snapshot={Saved=true,CFrame=r.CFrame,Tool=tool,ToolName=tool and tool.Name or nil,Kind="Local",GainingKeys={},SavedAt=os.clock()}
        snapshot.TrainingWeight=tool~=nil and (tool.Name:lower():find("weight",1,true)~=nil or tool.Name:lower():find("peso",1,true)~=nil)
        for key,at in pairs(recent)do if os.clock()-at<5 then snapshot.GainingKeys[key]=true end end
        if belt and belt.Value and belt.Value.Parent then snapshot.Kind="Esteira";snapshot.Belt=belt.Value
        elseif mounted(c,h)or(machine and machine.Value and machine.Value.Parent)then snapshot.Kind="Máquina";snapshot.Seat=(machine and machine.Value)or h.SeatPart or nearestSeat(r.Position)
        elseif tool and tool.Name:lower()~="punch"then snapshot.Kind="Ferramenta"end
        if snapshot.Kind~="Esteira" and snapshot.Kind~="Máquina" then
            local bp=p:FindFirstChild("Backpack")
            local function findWeightTool(container)
                if not container then return nil end
                for _,candidate in ipairs(container:GetChildren())do
                    if candidate:IsA("Tool")then
                        local n=candidate.Name:lower()
                        if n:find("weight",1,true)or n:find("peso",1,true)then return candidate end
                    end
                end
            end
            local heldWeight=findWeightTool(c)or findWeightTool(bp)
            if heldWeight then
                snapshot.Kind="Ferramenta";snapshot.Tool=heldWeight;snapshot.ToolName=heldWeight.Name;snapshot.TrainingWeight=true
            end
        end
        if Core.AutoUnifiedFarmActive then
            local backpack=p:FindFirstChild("Backpack")
            local weight=c:FindFirstChild("Weight")or(backpack and backpack:FindFirstChild("Weight"))
            if weight and weight:IsA("Tool")then
                snapshot.Kind="Ferramenta";snapshot.Tool=weight;snapshot.ToolName=weight.Name;snapshot.TrainingWeight=true
            end
        end
        snapshot.Expected=next(snapshot.GainingKeys)~=nil
        return snapshot
    end
    function Core:RestoreTrainingReturn(p,saved,abort)
        if self.MasteryRunning and not self.MasteryReturning and not self.QuestFarmPaused and not self.QuestAgilityTrainingPaused
            and not self.BossFarmPaused and not self.HarvestActionBusy then return false end
        if not saved or not saved.Saved or not saved.CFrame then return false end
        local function cancelled()return abort and abort()end
        local function waitUntil(check,seconds)
            local finish=os.clock()+seconds
            repeat if cancelled()then return false end;if check()then return true end;task.wait(.1)until os.clock()>=finish
            return not cancelled()and check()
        end
        local c,h,r
        if not waitUntil(function()
            c=p.Character;h=c and c:FindFirstChildOfClass("Humanoid");r=c and c:FindFirstChild("HumanoidRootPart")
            return r and h and h.Health>0
        end,12)then return false end
        if cancelled()then return false end
        local activeBelt=p:FindFirstChild("treadmillInUse")
        if activeBelt and activeBelt.Value and not(saved.Kind=="Esteira"and activeBelt.Value==saved.Belt)then
            h.Sit=false;h.Jump=true;h:ChangeState(Enum.HumanoidStateType.Jumping)
            h:UnequipTools()
            r.Anchored=false;h.PlatformStand=false
            -- Leaving the contact area lets the game's treadmill controller release it.
            r.CFrame=r.CFrame+Vector3.new(10,12,0)
            r.AssemblyLinearVelocity=Vector3.zero;r.AssemblyAngularVelocity=Vector3.zero
            if not waitUntil(function()return not activeBelt.Parent or activeBelt.Value==nil end,3)then return false end
        end
        -- Leave a quest's machine before moving. Never teleport a mounted root.
        if mounted(c,h)and(r.Position-saved.CFrame.Position).Magnitude>12 then
            h.Jump=true;h.Sit=false;h:ChangeState(Enum.HumanoidStateType.Jumping)
            if not waitUntil(function()return not mounted(c,h)end,2)then return false end
        end
        r.Anchored=false;h.PlatformStand=false
        r.CFrame=saved.CFrame;r.AssemblyLinearVelocity=Vector3.zero;r.AssemblyAngularVelocity=Vector3.zero
        if saved.Kind=="Ferramenta"then
            local backpack=p:FindFirstChild("Backpack")
            local tool=saved.Tool
            if not tool or(tool.Parent~=c and tool.Parent~=backpack)then
                tool=(saved.ToolName and c:FindFirstChild(saved.ToolName))or(saved.ToolName and backpack and backpack:FindFirstChild(saved.ToolName))
            end
            if(not tool or not tool:IsA("Tool"))and(saved.TrainingWeight or Core.AutoUnifiedFarmActive)then
                local function findWeight(container)
                    if not container then return nil end
                    local exact=container:FindFirstChild("Weight")
                    if exact and exact:IsA("Tool")then return exact end
                    for _,candidate in ipairs(container:GetChildren())do
                        if candidate:IsA("Tool")then
                            local name=candidate.Name:lower()
                            if name:find("weight",1,true)or name:find("peso",1,true)then return candidate end
                        end
                    end
                end
                tool=findWeight(c)or findWeight(backpack)
            end
            if not tool or not tool:IsA("Tool")then return false end
            if tool.Parent~=c then h:EquipTool(tool)end
            if saved.Expected then pcall(function()tool:Activate()end)end
            if tool.Parent~=c then return false end
        elseif saved.Kind=="Máquina"then
            local seat=saved.Seat
            if not seat or not seat.Parent then return false end
            if not mounted(c,h)then
                -- The client gates machine interaction after leaving/changing
                -- activities. Let that gate settle before issuing a new E.
                local canInteractAt=os.clock()+4
                if not waitUntil(function()return mounted(c,h)or os.clock()>=canInteractAt end,4.2)then return false end
                -- E is sent only while unmounted, at the exact saved machine.
                -- The game's client owns useMachine and its animation/state.
                local vim=game:GetService("VirtualInputManager")
                for _=1,2 do
                    if cancelled()then return false end
                    if mounted(c,h)then break end
                    if(r.Position-saved.CFrame.Position).Magnitude>15 then return false end
                    vim:SendKeyEvent(true,Enum.KeyCode.E,false,game);task.wait(.08)
                    vim:SendKeyEvent(false,Enum.KeyCode.E,false,game)
                    if waitUntil(function()return mounted(c,h)end,2.5)then break end
                end
            end
            if not mounted(c,h)then return false end
        elseif saved.Kind=="Esteira"then
            if not saved.Belt or not saved.Belt.Parent then return false end
            -- Belt contact handles this activity. E could mount a different machine.
            if not waitUntil(function()
                local belt=p:FindFirstChild("treadmillInUse");return belt and belt.Value==saved.Belt
            end,3)then return false end
        end
        self.LastTrainingReturn=saved
        return not cancelled()and(r.Position-saved.CFrame.Position).Magnitude<=15
    end
    function Core:VerifyTrainingReturn(p,abort,report)
        local saved=self.LastTrainingReturn;if not saved then return end
        self.LastTrainingReturn=nil
        if not saved.Expected and saved.Kind=="Local"then if report then report("Local anterior restaurado.")end;return end
        self:StartWorker("Farms.TrainingReturnVerify",function(alive)
            local before=stats(p);local gains=0;local finish=os.clock()+8
            while alive()and(not abort or not abort())and os.clock()<finish do
                task.wait(.3)
                local current=stats(p);local increased=false
                for key,value in pairs(current)do
                    if(next(saved.GainingKeys)==nil or saved.GainingKeys[key])and before[key]and value>before[key]then increased=true end
                end
                if increased then gains+=1 end;before=current
                if gains>=2 then if report then report("Treino retomado // ganhos de status confirmados.")end;return end
            end
            if alive()and(not abort or not abort())and report then report("Local restaurado; ganhos de treino ainda não confirmados.")end
        end)
    end
end)()

        Utils.PerfBegin("FARMS_UI")
        local MAX_EQUIPPED_PETS = 13 
    local function CriarFarmScroll(parentTab)
        local scroll = Instance.new("ScrollingFrame", parentTab)
        scroll.Size = UDim2.new(1, -20, 1, -10)
        scroll.Position = UDim2.new(0, 10, 0, 5)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = 4
        scroll.ScrollBarImageColor3 = Color3.fromRGB(110, 20, 20)
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        local layout = Instance.new("UIListLayout", scroll)
        layout.Padding = UDim.new(0, 6)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 20)
        end)
        return scroll
    end
    local farmForcaScroll = CriarFarmScroll(tabFarmForca)
    local farmRebirthScroll = CriarFarmScroll(tabFarmRebirth)
    local farmBossScroll = CriarFarmScroll(tabFarmBoss)
    local natalScroll = CriarFarmScroll(tabNatal)
    -- ARASAKA_NORTHEN_LIGHTS_AUTO_BEGIN
    local NL_MACHINE_TAG = "TimedEventMachine"
    local NL_EVENT_ID = "NorthernLights"
    local nlAutoActive = false
    local nlGeneration = 0
    local btnNatalLightsAuto = CriarBotaoFarmScroll(natalScroll, "NORTHEN LIGHTS AUTO", 11)
    local natalLightsStatus = Instance.new("TextLabel", natalScroll)
    natalLightsStatus.Name = "NatalLightsStatus"; natalLightsStatus.LayoutOrder = 12
    natalLightsStatus.Size = UDim2.new(1, -6, 0, 44); natalLightsStatus.BackgroundTransparency = 1
    natalLightsStatus.Text = "Northen Lights Auto: OFF. Ative para ir a maquina do evento e voltar ao peso depois."
    natalLightsStatus.TextColor3 = Color3.fromRGB(170, 170, 178); natalLightsStatus.Font = Enum.Font.Gotham
    natalLightsStatus.TextSize = 11; natalLightsStatus.TextWrapped = true
    natalLightsStatus.TextXAlignment = Enum.TextXAlignment.Left; natalLightsStatus.TextYAlignment = Enum.TextYAlignment.Center
    local function setNLStatus(text)
        pcall(function() if natalLightsStatus.Parent then natalLightsStatus.Text = text end end)
    end
    local function updateNatalLightsButton()
        btnNatalLightsAuto.Text = nlAutoActive and "NORTHEN LIGHTS AUTO: ON" or "NORTHEN LIGHTS AUTO: OFF"
        btnNatalLightsAuto.BackgroundColor3 = nlAutoActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(14, 14, 14)
    end
    updateNatalLightsButton()

    local NL_TE = nil
    local function nlGetTimedEvents()
        if NL_TE == nil then
            local ok, mod = pcall(function()
                return require(ReplicatedStorage.shared.modules.TimedEvents)
            end)
            if ok and type(mod) == "table" then NL_TE = mod end
        end
        return NL_TE
    end
    local function nlGetStatus()
        local TE = nlGetTimedEvents()
        if not TE then return nil end
        local ok, ev = pcall(function() return TE.Get("NorthernLights") end)
        if not ok or not ev then return nil end
        local now = workspace:GetServerTimeNow()
        local ok2, st = pcall(function() return TE.GetStatus(ev, now) end)
        if not ok2 or type(st) ~= "table" then return nil end
        local active = false
        pcall(function() active = TE.IsActive(ev, now) == true end)
        st.ActiveNow = active
        st.Now = now
        return st
    end
    local function nlCollectMachines()
        local list = {}
        local ok, tagged = pcall(function()
            return CollectionService:GetTagged(NL_MACHINE_TAG)
        end)
        if not ok or type(tagged) ~= "table" then return list end
        for _, m in ipairs(tagged) do
            if m and m:IsA("Model") and m:IsDescendantOf(workspace) then
                local id = m:GetAttribute("TimedEventId")
                if id == nil or id == NL_EVENT_ID then
                    table.insert(list, m)
                end
            end
        end
        return list
    end
    local function nlMachineSeat(m)
        local seat = m:FindFirstChild("interactSeat", true)
        if seat and seat:IsA("Seat") then return seat end
        seat = m:FindFirstChildWhichIsA("Seat", true)
        if seat then return seat end
        local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
        return part
    end
    local function nlMachinePos(m)
        local seat = nlMachineSeat(m)
        if seat then return seat.Position, seat end
        local ok, cf = pcall(function() return m:GetPivot() end)
        if ok and cf then return cf.Position, nil end
        return nil, nil
    end
    local function nlNearestMachine()
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local best, bestD = nil, math.huge
        for _, m in ipairs(nlCollectMachines()) do
            local pos = nlMachinePos(m)
            if pos then
                local d = hrp and (hrp.Position - pos).Magnitude or 0
                if d < bestD then bestD = d; best = m end
            end
        end
        return best, bestD
    end
    local function nlIsMountedOn(machine)
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return false end
        local mi = player:FindFirstChild("machineInUse")
        local mv = mi and mi.Value
        if mv and mv.Parent then
            if not machine or mv.Parent == machine or mv:IsDescendantOf(machine) then return true end
        end
        if machine then
            if hum.SeatPart and hum.SeatPart:IsDescendantOf(machine) then return true end
            if char:GetAttribute("MachineStandingMount") == true or char:GetAttribute("MachineScaleFrozen") == true then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                local pos = nlMachinePos(machine)
                if hrp and pos and (hrp.Position - pos).Magnitude <= 20 then return true end
            end
        end
        return false
    end
    local function nlMountedAnywhere()
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return false end
        local mi = player:FindFirstChild("machineInUse")
        local belt = player:FindFirstChild("treadmillInUse")
        return hum.SeatPart ~= nil or (mi and mi.Value ~= nil) or (belt and belt.Value ~= nil)
            or char:GetAttribute("MachineStandingMount") == true or char:GetAttribute("MachineScaleFrozen") == true
    end
    local function nlPressE()
        pcall(function()
            local vim = game:GetService("VirtualInputManager")
            vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
            task.wait(0.08)
            vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
        end)
    end
    local function nlTeleportToMachine(machine, abort)
        if not machine or not machine:IsDescendantOf(workspace) then return false end
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp or hum.Health <= 0 then return false end
        local pos, seat = nlMachinePos(machine)
        if not pos then return false end
        if nlMountedAnywhere() then
            pcall(function() hum.Jump = true; hum.Sit = false; hum:ChangeState(Enum.HumanoidStateType.Jumping); hum:UnequipTools() end)
            local belt = player:FindFirstChild("treadmillInUse")
            if belt and belt.Value ~= nil then
                pcall(function() hrp.CFrame = hrp.CFrame + Vector3.new(12, 12, 0) end)
            end
            local deadline = os.clock() + 2.5
            while os.clock() < deadline and nlMountedAnywhere() do
                if abort and abort() then return false end
                task.wait(0.08)
            end
            if nlMountedAnywhere() then return false end
        end
        if abort and abort() then return false end
        local c2 = player.Character
        hum = c2 and c2:FindFirstChildOfClass("Humanoid")
        hrp = c2 and c2:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then return false end
        pcall(function() hum:UnequipTools() end)
        task.wait(0.15)
        c2 = player.Character
        hum = c2 and c2:FindFirstChildOfClass("Humanoid")
        hrp = c2 and c2:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then return false end
        hrp.Anchored = false; hum.PlatformStand = false
        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3.2, 0))
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        task.wait(0.35)
        for _ = 1, 14 do
            if abort and abort() then return false end
            if nlIsMountedOn(machine) then return true end
            c2 = player.Character
            hum = c2 and c2:FindFirstChildOfClass("Humanoid")
            hrp = c2 and c2:FindFirstChild("HumanoidRootPart")
            if not hum or not hrp or hum.Health <= 0 then return false end
            local p2 = nlMachinePos(machine)
            if p2 and (hrp.Position - (p2 + Vector3.new(0, 3.2, 0))).Magnitude > 12 then
                hrp.CFrame = CFrame.new(p2 + Vector3.new(0, 3.2, 0))
                hrp.AssemblyLinearVelocity = Vector3.zero
                task.wait(0.25)
            end
            nlPressE()
            task.wait(0.35)
        end
        return nlIsMountedOn(machine)
    end
    local NL_REP_INTERVAL = 0.12
    local function nlTrace(...)
        local parts = {}
        for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
        print("[ARASAKA][NL] " .. table.concat(parts, " "))
    end
    local nlLastUserInputAt = nil
    Core:TrackConnection("Farms.NorthernLightsAuto", UserInputService.InputBegan:Connect(function(input)
        local t = input.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or t == Enum.UserInputType.Gamepad1 then
            nlLastUserInputAt = os.clock()
        end
    end))
    local function nlRunSession(firstMachine, generation)
        -- O farm continua rodando: a maquina do evento tambem e um peso,
        -- entao os workers de treino/rebirth seguem ativos durante o evento.
        local saved = Core:CaptureTrainingReturn(player)
        if not saved then nlTrace("sem snapshot; sessao cancelada"); return false end
        nlTrace("sessao iniciada (farm segue rodando); snapshot=", saved.Kind, saved.ToolName)
        local function cancelled()
            return not Core:IsAlive() or nlGeneration ~= generation or not nlAutoActive
        end
        local ok, err = pcall(function()
            setNLStatus("Evento Northern Lights ativo! Saindo do peso e indo para a maquina...")
            local machine = firstMachine
            local mounted = false
            for attempt = 1, 6 do
                if cancelled() then break end
                local ms = nlCollectMachines()
                if #ms == 0 then break end
                local m = nlNearestMachine()
                if not m then m = machine end
                if not m then break end
                if nlTeleportToMachine(m, cancelled) then
                    mounted = true
                    machine = m
                    break
                end
                setNLStatus("Tentando montar na maquina do evento (" .. attempt .. "/6)...")
                task.wait(0.5)
            end
            if not mounted then
                nlTrace("nao montou")
                setNLStatus("Nao consegui montar na maquina do evento. Tentando de novo...")
                return
            end
            nlTrace("montado em", machine:GetFullName())
            setNLStatus("Treinando na maquina do Northern Lights. Ficando ate o evento acabar.")
            local nextRep = 0
            while not cancelled() do
                local st = nlGetStatus()
                local active = st and st.ActiveNow == true
                local ms = nlCollectMachines()
                if not active or #ms == 0 or not machine or not machine:IsDescendantOf(workspace) then
                    nlTrace("fim do loop: active=", active, "maquinas=", #ms, "maquinaViva=", tostring(machine ~= nil and machine:IsDescendantOf(workspace)), "cancelado=", cancelled())
                    break
                end
                local c2 = player.Character
                local h2 = c2 and c2:FindFirstChildOfClass("Humanoid")
                if not h2 or h2.Health <= 0 then
                    setNLStatus("Personagem morreu; aguardando respawn...")
                    task.wait(0.5)
                else
                    if not nlIsMountedOn(machine) then
                        nlTeleportToMachine(machine, cancelled)
                    end
                    local now = os.clock()
                    if now >= nextRep then
                        nextRep = now + NL_REP_INTERVAL
                        local ev = Utils.GetMuscleEvent(player)
                        local seat = nlMachineSeat(machine)
                        if ev then
                            pcall(function()
                                if seat and seat.Parent then ev:FireServer("rep", seat) else ev:FireServer("rep") end
                            end)
                        end
                    end
                    task.wait(0.05)
                end
            end
            setNLStatus("Evento Northern Lights terminou. Voltando ao peso/treino anterior...")
        end)
        if not ok then
            nlTrace("erro na sessao:", err)
            warn("[ARASAKA][WORKER:Farms.NorthernLightsAuto] Erro na sessao:", err)
        end
        local function abort()
            return not Core:IsAlive()
        end
        local function stillAtSaved()
            local c = player.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if not r or not h or not saved or not saved.CFrame then return false end
            if (r.Position - saved.CFrame.Position).Magnitude > 15 then return false end
            if saved.Kind == "Ferramenta" then
                local tool = c:FindFirstChildWhichIsA("Tool")
                if not tool or (saved.ToolName and tool.Name ~= saved.ToolName) then return false end
                if saved.Expected and not Core:TrainingGainsRecent({"Strength", "Durability", "Agility"}, 6) then return false end
            elseif saved.Kind == "Máquina" then
                local currentMachine = player:FindFirstChild("machineInUse")
                if not (currentMachine and currentMachine.Value == saved.Seat) then return false end
            elseif saved.Kind == "Esteira" then
                local currentBelt = player:FindFirstChild("treadmillInUse")
                if not (currentBelt and currentBelt.Value == saved.Belt) then return false end
            end
            return true
        end
        local function beginSavedWeightTraining()
            if saved.Kind ~= "Ferramenta" or not saved.TrainingWeight then return false end
            local c = player.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            local backpack = player:FindFirstChild("Backpack")
            local tool = c and c:FindFirstChild(saved.ToolName or "Weight")
                or (backpack and backpack:FindFirstChild(saved.ToolName or "Weight"))
            local event = Utils.GetMuscleEvent(player)
            if not c or not h or h.Health <= 0 or not tool or not tool:IsA("Tool") or not event then return false end
            if tool.Parent ~= c then h:EquipTool(tool) end
            if tool.Parent ~= c then return false end
            if saved.Expected then pcall(function() tool:Activate() end) end
            local root = c:FindFirstChild("HumanoidRootPart")
            local before = {}
            for _, key in ipairs({"Strength", "Durability", "Agility"}) do
                local v = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild(key)
                    or player:FindFirstChild(key)
                if v then before[key] = tonumber(v.Value) end
            end
            local finish = os.clock() + 5
            repeat
                if abort() or not Core:IsAlive() then return false end
                c = player.Character
                h = c and c:FindFirstChildOfClass("Humanoid")
                root = c and c:FindFirstChild("HumanoidRootPart")
                if not c or not h or h.Health <= 0 or not root then return false end
                tool = c:FindFirstChild(saved.ToolName or "Weight")
                if not tool then
                    local bp = player:FindFirstChild("Backpack")
                    tool = bp and bp:FindFirstChild(saved.ToolName or "Weight")
                    if tool then h:EquipTool(tool) end
                end
                if not tool or tool.Parent ~= c then return false end
                if (root.Position - saved.CFrame.Position).Magnitude > 15 then return false end
                pcall(function() event:FireServer("rep") end)
                task.wait(0.12)
            until os.clock() >= finish
            local gains = false
            for _, key in ipairs({"Strength", "Durability", "Agility"}) do
                local v = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild(key)
                    or player:FindFirstChild(key)
                if v and before[key] and tonumber(v.Value) > before[key] then gains = true end
            end
            return gains
        end
        local function ensureSavedTraining()
            if saved.Kind == "Ferramenta" and saved.TrainingWeight then
                return beginSavedWeightTraining()
            end
            return stillAtSaved()
        end
        local restored = false
        for attempt = 1, 6 do
            if abort() then break end
            local rOk, rRes = pcall(function()
                return Core:RestoreTrainingReturn(player, saved, abort)
            end)
            nlTrace("restore tentativa", attempt, "ok=", rOk, "resultado=", rRes)
            if rOk and rRes then
                restored = true
                task.wait(1.2)
                if stillAtSaved() then break end
                nlTrace("jogador saiu do local restaurado; restaurando de novo")
                restored = false
            end
            task.wait(0.8)
        end
        if restored and saved.Kind == "Ferramenta" and saved.TrainingWeight then
            local confirmed = false
            for attempt = 1, 6 do
                if abort() then break end
                local c = player.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                local root = c and c:FindFirstChild("HumanoidRootPart")
                local weight = c and c:FindFirstChild(saved.ToolName or "Weight")
                if not weight then
                    local backpack = player:FindFirstChild("Backpack")
                    weight = backpack and backpack:FindFirstChild(saved.ToolName or "Weight")
                    if weight and h then h:EquipTool(weight) end
                end
                if h and h.Health > 0 and root and weight and weight.Parent == c
                    and (root.Position - saved.CFrame.Position).Magnitude <= 15 then
                    if saved.Expected then pcall(function() weight:Activate() end) end
                    local event = Utils.GetMuscleEvent(player)
                    local before = {}
                    for _, key in ipairs({"Strength", "Durability", "Agility"}) do
                        local ls = player:FindFirstChild("leaderstats")
                        local value = (ls and ls:FindFirstChild(key)) or player:FindFirstChild(key)
                        if value then before[key] = tonumber(value.Value) end
                    end
                    local finish = os.clock() + 3
                    while os.clock() < finish and not abort() do
                        if event then pcall(function() event:FireServer("rep") end) end
                        task.wait(0.12)
                    end
                    for _, key in ipairs({"Strength", "Durability", "Agility"}) do
                        local ls = player:FindFirstChild("leaderstats")
                        local value = (ls and ls:FindFirstChild(key)) or player:FindFirstChild(key)
                        if value and before[key] and tonumber(value.Value) > before[key] then confirmed = true end
                    end
                end
                if confirmed then break end
                task.wait(0.5)
            end
            if not confirmed then
                restored = false
                nlTrace("peso equipado, mas ganho nao confirmou treino")
            else
                nlTrace("treino no peso confirmado por ganho de status")
            end
        end
        if restored then
            pcall(function() Core:VerifyTrainingReturn(player, nil) end)
            nlTrace("restaurado com sucesso")
            setNLStatus("Voltou ao peso/treino anterior. Northern Lights Auto aguardando o proximo evento.")
        else
            nlTrace("restore nao confirmado")
            setNLStatus("Evento terminou; retorno ao treino anterior nao confirmado.")
        end
        if restored and saved.Kind == "Ferramenta" and saved.TrainingWeight then
            local trainingOk = false
            for attempt = 1, 3 do
                if abort() then break end
                local okTrain, resultTrain = pcall(ensureSavedTraining)
                nlTrace("retomar treino no peso", attempt, "ok=", okTrain, "resultado=", resultTrain)
                if okTrain and resultTrain then trainingOk = true; break end
                task.wait(0.5)
            end
            if not trainingOk then
                restored = false
                nlTrace("peso restaurado, mas treino nao confirmou ganho")
                setNLStatus("Voltei ao peso, mas o treino não confirmou ganho; mantendo tentativa de recuperação.")
            end
        end
        return restored
    end
    local function nlStartWorker()
        local generation = nlGeneration
        local started = Core:StartWorker("Farms.NorthernLightsAuto", function(isAlive)
            while isAlive() and nlAutoActive and nlGeneration == generation do
                local st = nlGetStatus()
                if st and st.ActiveNow == true then
                    local ms = nlCollectMachines()
                    if #ms > 0 then
                        nlRunSession(nlNearestMachine(), generation)
                        task.wait(0.5)
                    else
                        setNLStatus("Evento ativo, aguardando a maquina do Northern Lights aparecer...")
                        task.wait(0.5)
                    end
                else
                    local now = st and st.Now or workspace:GetServerTimeNow()
                    if st and st.StartsAt and st.StartsAt < math.huge then
                        local untilStart = math.max(0, st.StartsAt - now)
                        if st.Phase == "Warning" then
                            setNLStatus(string.format("Northern Lights comeca em %ds. Aguardando a maquina...", math.floor(untilStart)))
                        else
                            setNLStatus(string.format("Northern Lights Auto: aguardando evento (em %dm %02ds).", math.floor(untilStart / 60), math.floor(untilStart % 60)))
                        end
                    else
                        setNLStatus("Northern Lights Auto: aguardando evento...")
                    end
                    task.wait(1)
                end
            end
        end)
        if not started then
            setNLStatus("Nao foi possivel iniciar o worker do Northern Lights Auto.")
        end
    end
    btnNatalLightsAuto.Activated:Connect(function()
        playClickSound()
        nlAutoActive = not nlAutoActive
        nlGeneration += 1
        nlTrace("toggle ->", nlAutoActive and "ON" or "OFF", "inputHa=", nlLastUserInputAt and string.format("%.2fs", os.clock() - nlLastUserInputAt) or "nunca")
        updateNatalLightsButton()
        if nlAutoActive then
            setNLStatus("Northern Lights Auto: ON. Procurando o evento...")
            nlStartWorker()
        else
            Core:StopWorker("Farms.NorthernLightsAuto")
            setNLStatus("Northern Lights Auto: OFF.")
        end
    end)
    if getgenv then
        getgenv().__ARASAKA_NL_DEBUG = {
            capture = function() return Core:CaptureTrainingReturn(player) end,
            forceRestore = function(saved, ab) return Core:RestoreTrainingReturn(player, saved, ab) end,
        }
    end
    -- ARASAKA_NORTHEN_LIGHTS_AUTO_END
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
