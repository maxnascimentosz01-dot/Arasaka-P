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
            -- espera 6s antes de pegar o peso ao voltar do evento
            local _w6 = os.clock()
            while os.clock() - _w6 < 6 do
                if abort() then break end
                task.wait(0.5)
            end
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
                    btnSlotRebirth.Text = "Rb. S" .. i .. ": " .. CustomPetIdentity.label(val)
                end)
            end)
        end
        local btnSaveAndStart = Instance.new("TextButton", mainFrame)
        btnSaveAndStart.Name="RebirthConfirmButton"
        btnSaveAndStart.Size = UDim2.new(1, -24, 0, 52)
        btnSaveAndStart.Position = UDim2.new(0, 12, 1, -72)
        btnSaveAndStart.TextWrapped=true;btnSaveAndStart.Active=true
        btnSaveAndStart.BackgroundColor3 = Color3.fromRGB(150, 28, 28)
        btnSaveAndStart.BorderSizePixel = 0
        btnSaveAndStart.Text = "SALVAR & INICIAR FARM 💾"
        btnSaveAndStart.TextColor3 = Color3.fromRGB(255, 255, 255)
        btnSaveAndStart.Font = Enum.Font.GothamBold
        btnSaveAndStart.TextSize = 14
        Instance.new("UICorner", btnSaveAndStart).CornerRadius = UDim.new(0, 6)
        btnSaveAndStart.Activated:Connect(function()
            playClickSound()
            SalvarConfiguracaoPets()
            configGui:Destroy()
            customRebirthActive = true
            btnCustomRebirthToggle.Text = "CUSTOM REBIRTH AUTO: ON 🟢"
            btnCustomRebirthToggle.BackgroundColor3 = Color3.fromRGB(40, 160, 40)
            if startCustomRebirthWorker then startCustomRebirthWorker() end
            refreshTrainingWatchdog()
        end)
    end
    startTargetRebirthWorker = function()
	if not targetRebirthActive or targetRebirthValue <= 0 then
		Core:StopWorker("Farms.TargetRebirth")
		return false
	end
	if Core:IsWorkerRunning("Farms.TargetRebirth") then return true end
	return Core:StartWorker("Farms.TargetRebirth", function(isAlive)
		Core:BeginFarmTraining(player)
		local lastRequestAt = -math.huge
		while isAlive() and targetRebirthActive and targetRebirthValue > 0 do
			local ok, finished = pcall(function()
				local leaderstats = player:FindFirstChild("leaderstats")
				local rebirthsVal = leaderstats and (leaderstats:FindFirstChild("Rebirths") or leaderstats:FindFirstChild("Rebirth"))
				if not rebirthsVal then task.wait(0.15); return false end
				local currentRebirths = tonumber(rebirthsVal.Value) or 0
				if currentRebirths >= targetRebirthValue then
					targetRebirthActive = false
                    targetRebirthButton.Text = "AUTO REBIRTH TARGET: OFF"
					targetRebirthButton.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
					return true
				end

				local canRebirth = Core:GetFarmRebirthProgress(player)
				if canRebirth then
					local now = os.clock()
					if now - lastRequestAt >= 0.25 then
						lastRequestAt = now
						local rebirthRemote = getRebirthRemote()
						if rebirthRemote then
							local accepted = Core:RequestFarmRebirth(player, rebirthRemote)
						if accepted then
							local deadline = os.clock() + 8
							repeat
								if not isAlive() or not targetRebirthActive then return false end
								local latestStats = player:FindFirstChild("leaderstats")
								local latestRebirths = latestStats and (latestStats:FindFirstChild("Rebirths") or latestStats:FindFirstChild("Rebirth"))
								if latestRebirths and (tonumber(latestRebirths.Value) or 0) > currentRebirths then
									Core:BeginFarmTraining(player)
									return false
								end
								task.wait(0.1)
							until os.clock() >= deadline
						end
					end
                    end
				else
					Core:TrainRebirthStep(player, 4)
				end
				return false
			end)
			if not ok then
				warn("[ARASAKA][TARGET REBIRTH] Worker recuperou de erro:", finished)
				task.wait(0.25)
			elseif finished then
				break
			else
				RunService.Heartbeat:Wait()
			end
		end
	end)
end
targetRebirthButton.Activated:Connect(function()
	playClickSound()
	if targetRebirthActive then
		if Core:IsWorkerRunning("Farms.TargetRebirth") then
			targetRebirthActive = false
            targetRebirthButton.Text = "AUTO REBIRTH TARGET: OFF"
			targetRebirthButton.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
			Core:StopWorker("Farms.TargetRebirth")
		else
			startTargetRebirthWorker()
		end
	else
		if targetRebirthValue <= 0 then return end
		targetRebirthActive = true
        targetRebirthButton.Text = "AUTO REBIRTH TARGET: ON"
		targetRebirthButton.BackgroundColor3 = Color3.fromRGB(40, 120, 40)
		startTargetRebirthWorker()
	end
end)

local function claimDailyLoginIfReady()
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	local dailyGui = playerGui and playerGui:FindFirstChild("dailyRewardsGui")
	local dailyPanel = dailyGui and dailyGui:FindFirstChild("DailyRewards")
	local content = dailyPanel and dailyPanel:FindFirstChild("Content")
	local rewards = content and content:FindFirstChild("Rewards")
	local events = ReplicatedStorage:FindFirstChild("rEvents")
	local remote = events and events:FindFirstChild("dailyRewardRemote")
	if not rewards or not remote or not remote:IsA("RemoteFunction") then return false, false end
	for _, day in ipairs(rewards:GetChildren()) do
		if day.Name:match("^Day%d+$") then
			local base = day:FindFirstChild("Base")
			local ready = base and base:FindFirstChild("ReadyText", true)
			local claimed = base and base:FindFirstChild("Claimed", true)
			if ready and ready.Visible and claimed and not claimed.Visible then
				local ok, result = pcall(function() return remote:InvokeServer("claim") end)
				return true, ok and result == true
			end
		end
	end
	return false, false
end
Core:StartWorker("Rewards.DailyLogin", function(isAlive)
	local lastClaimAttemptAt = -math.huge
	while isAlive() do
		if os.clock() - lastClaimAttemptAt >= 30 then
			local attempted = claimDailyLoginIfReady()
			if attempted then
				lastClaimAttemptAt = os.clock()
			end
		end
		task.wait(5)
	end
end)
btnConfigRebirth.Activated:Connect(function()
        playClickSound()
        AbrirJanelaConfigRebirth()
    end)
    startCustomRebirthWorker = function()
        if not customRebirthActive then
            Core:StopWorker("Farms.CustomRebirth")
            return
        end
        Core:StartWorker("Farms.CustomRebirth", function(isAlive)
            Core:BeginFarmTraining(player)
            local lastEquippedState = ""
            while isAlive() and customRebirthActive do
                local _, targetStr, rebirthsVal, strengthVal = Core:GetFarmRebirthProgress(player)
                if targetStr and rebirthsVal and strengthVal then
                    local repsBurst = player.MembershipType == Enum.MembershipType.Premium and 6 or 12
                    if lastEquippedState ~= "train" then
                        equipCustomSlotsTeam(customFarmingSlots)
                        lastEquippedState = "train"
                    end
                    while isAlive() and customRebirthActive and not Core:GetFarmRebirthProgress(player) do
                        Core:TrainRebirthStep(player, repsBurst)
                        task.wait(0.01)
                    end
                    if isAlive() and customRebirthActive and Core:GetFarmRebirthProgress(player) then
                        if lastEquippedState ~= "rebirth" then
                            equipCustomSlotsTeam(customRebirthSlots)
                            lastEquippedState = "rebirth"
                        end
                        local startR = rebirthsVal.Value
                        local rebirthRemote = getRebirthRemote()
                        repeat
                            Core:RequestFarmRebirth(player, rebirthRemote)
                            task.wait(0.1)
                        until rebirthsVal.Value > startR or not customRebirthActive or not isAlive()
                    end
                end
                RunService.Heartbeat:Wait()
            end
        end)
    end
    btnCustomRebirthToggle.Activated:Connect(function()
        playClickSound()
        customRebirthActive = not customRebirthActive
        btnCustomRebirthToggle.Text = "CUSTOM REBIRTH AUTO: " .. (customRebirthActive and "ON 🟢" or "OFF 🔴")
        btnCustomRebirthToggle.BackgroundColor3 = customRebirthActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if customRebirthActive then startCustomRebirthWorker() else Core:StopWorker("Farms.CustomRebirth") end
        refreshTrainingWatchdog()
    end)
    startAutoRepsWorker = function()
        if not autoRepsActive then
            Core:StopWorker("Farms.AutoReps")
            return
        end
        Core:StartWorker("Farms.AutoReps", function(isAlive)
            while isAlive() and autoRepsActive do
                local event = getMuscleEvent()
                if event then
                    for _ = 1, 4 do pcall(function() event:FireServer("rep") end) end
                    RunService.Heartbeat:Wait()
                else
                    task.wait(0.05)
                end
            end
        end)
    end
    btnRepsOnly.Activated:Connect(function()
        playClickSound()
        autoRepsActive = not autoRepsActive
        btnRepsOnly.Text = "MY FORÇA: " .. (autoRepsActive and "ON 🟢" or "OFF 🔴")
        btnRepsOnly.BackgroundColor3 = autoRepsActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if autoRepsActive then startAutoRepsWorker() else Core:StopWorker("Farms.AutoReps") end
        refreshTrainingWatchdog()
    end)
    startUnifiedFarmWorker = function()
        if not autoUnifiedFarmActive then
            Core:StopWorker("Farms.AutoUnified")
            return
        end
        Core.RebirthTrainingRateCaps = Core.RebirthTrainingRateCaps or {}
        Core.RebirthTrainingRateCaps.AutoUnified = 250
        Core:StartWorker("Farms.AutoUnified", function(isAlive)
            Core:BeginFarmTraining(player)
            local lastRebirthTime = 0
            while isAlive() and autoUnifiedFarmActive do
                local event = getMuscleEvent()
                local rebirthRemote = getRebirthRemote()
                if event then
                    Core:TrainRebirthStep(player, 4)
                    if rebirthRemote and Core:GetFarmRebirthProgress(player) and (tick() - lastRebirthTime >= 0.25) then
                        Core:QueueFarmRebirth(player, rebirthRemote, function() return isAlive() and autoUnifiedFarmActive end)
                        lastRebirthTime = tick()
                    end
                    RunService.Heartbeat:Wait()
                else
                    task.wait(0.05)
                end
            end
            if Core.RebirthTrainingRateCaps then Core.RebirthTrainingRateCaps.AutoUnified = nil end
        end)
    end
    btnUnifiedFarm.Activated:Connect(function()
        playClickSound()
        autoUnifiedFarmActive = not autoUnifiedFarmActive
        Core.AutoUnifiedFarmActive = autoUnifiedFarmActive
        btnUnifiedFarm.Text = "FORÇA + REBIRTH: " .. (autoUnifiedFarmActive and "ON 🟢" or "OFF 🔴")
        btnUnifiedFarm.BackgroundColor3 = autoUnifiedFarmActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if autoUnifiedFarmActive then startUnifiedFarmWorker() else
            Core:StopWorker("Farms.AutoUnified")
            if Core.RebirthTrainingRateCaps then Core.RebirthTrainingRateCaps.AutoUnified = nil end
        end
        refreshTrainingWatchdog()
    end)
    ;(function()
        local function getStrength()
            local ls = player:FindFirstChild("leaderstats")
            local v = ls and (ls:FindFirstChild("Strength") or ls:FindFirstChild("Muscle"))
            return v and tonumber(v.Value) or 0
        end
        local function equipWeightAndTrain()
            Core:EnsureFarmTrainingTool(player)
            Core:TrainRebirthStep(player, 8)
        end
        refreshTrainingWatchdog = function()
            local active = autoRepsActive or autoUnifiedFarmActive or customRebirthActive
            if not active then
                Core:StopWorker("Farms.TrainingWatchdog")
                return
            end
            if Core:IsWorkerRunning("Farms.TrainingWatchdog") then return end
            Core:StartWorker("Farms.TrainingWatchdog", function(isAlive)
                Core:ObserveFarmProgress(player)
                local previous = getStrength()
                while isAlive() and (autoRepsActive or autoUnifiedFarmActive or customRebirthActive) do
                    local elapsed = 0
                    while elapsed < 5 and isAlive() and (autoRepsActive or autoUnifiedFarmActive or customRebirthActive) do
                        task.wait(0.25)
                        elapsed += 0.25
                    end
                                        if not isAlive() or not (autoRepsActive or autoUnifiedFarmActive or customRebirthActive) then break end
                    local progress = Core:ObserveFarmProgress(player)
                    if progress.hasStats and os.clock()-progress.lastProgressAt >= 5 then equipWeightAndTrain() end
                end
            end)
        end
    end)()
    local PackTeam=(function()
        local api={Phase="Desligado",Wanted={},Note=""}
        local status=Instance.new("TextLabel",farmRebirthScroll)
        status.Name="PackRebirthPetsStatus";status.Size=UDim2.new(1,-6,0,54)
        status.BackgroundTransparency=1;status.Font=Enum.Font.Gotham;status.TextSize=14
        status.TextWrapped=true;status.TextXAlignment=Enum.TextXAlignment.Left
        status.TextColor3=Color3.fromRGB(195,200,215)
        for _,o in ipairs(farmRebirthScroll:GetChildren())do if o~=status and o:IsA("GuiObject")and o.LayoutOrder>=6 then o.LayoutOrder+=1 end end
        status.LayoutOrder=6
        local globalFunctions
        pcall(function()globalFunctions=require(ReplicatedStorage.shared.modules.GlobalFunctions)end)
        local function equipped()
            local result,seen={},{};local folder=player:FindFirstChild("petsFolder")
            local slots=player:FindFirstChild("equippedPets")
            if slots and folder then for _,slot in ipairs(slots:GetChildren())do
                local reference=slot:FindFirstChild("petReference")
                local pet=reference and reference:IsA("ObjectValue")and reference.Value
                if pet and pet:IsDescendantOf(folder)and not seen[pet]then seen[pet]=true;table.insert(result,pet)end
            end end
            return result
        end
        local function getPetCapacity()
            local slots=player:FindFirstChild("equippedPets")
            if slots then
                local count=#slots:GetChildren()
                if count>0 then return count end
            end
            local count=0
            local passes=player:FindFirstChild("ownedGamepasses")
            if player.MembershipType==Enum.MembershipType.Premium then count+=1 end
            if passes and passes:FindFirstChild("+2 Pet Slots") then count+=2 end
            if passes and passes:FindFirstChild("+3 Pet Slots") then count+=3 end
            count+=tonumber(player:GetAttribute("UltimatePetSlot")) or 0
            if player:GetAttribute("IndustrialPetSlot")==1 then count+=1 end
            if player:GetAttribute("ZeroDegreesPetSlot")==1 then count+=1 end
            return math.max(2,2+count)
        end
        local packStats = {
            ["Omega Overlord"] = {repSpeed = 20, strength = 0, durability = 0, rebirth = 0},
            ["Swift Samurai"] = {repSpeed = 15, strength = 0, durability = 0, rebirth = 0},
            ["Powercore Hound"] = {repSpeed = 0, strength = 25, durability = 15, rebirth = 0},
            ["Eclipse Devourer"] = {repSpeed = 0, strength = 0, durability = 0, rebirth = 2},
            ["Titanium Hydra"] = {repSpeed = 0, strength = 0, durability = 0, rebirth = 2},
            ["Tribal Overlord"] = {repSpeed = 0, strength = 0, durability = 0, rebirth = 2},
            ["Inferno Unicorn"] = {repSpeed = 0, strength = 25, durability = 25, rebirth = 0},
            ["Common Boss Pet"] = {repSpeed = 5, strength = 0, durability = 0, rebirth = 0},
            ["Rare Boss Pet"] = {repSpeed = 7, strength = 0, durability = 0, rebirth = 0},
            ["Epic Boss Pet"] = {repSpeed = 10, strength = 0, durability = 0, rebirth = 0},
            ["Rainbow Boss Pet"] = {repSpeed = 10, strength = 7, durability = 0, rebirth = 0},
            ["Legendary Boss Pet"] = {repSpeed = 10, strength = 10, durability = 0, rebirth = 0},
            ["Mythic Boss Pet"] = {repSpeed = 10, strength = 20, durability = 0, rebirth = 0},
            ["Inferno Drake"] = {repSpeed = 40, strength = 0, durability = 0, rebirth = 0},
        }
        local function petStats(pet)
            local base=packStats[pet.Name] or {repSpeed=0,strength=0,durability=0,rebirth=0}
            local result={repSpeed=base.repSpeed or 0,strength=base.strength or 0,
                durability=base.durability or 0,rebirth=base.rebirth or 0}
            local perks=pet:FindFirstChild("perksFolder")
            if perks then
                local function read(name)
                    local value=perks:FindFirstChild(name)
                    return value and value:IsA("ValueBase") and tonumber(value.Value) or nil
                end
                result.repSpeed=math.max(result.repSpeed,read("repTimeBoostPercent") or 0)
                result.strength=math.max(result.strength,read("strengthGainPercent") or read("strength") or 0)
                result.durability=math.max(result.durability,read("durabilityGainPercent") or read("durability") or 0)
                result.rebirth=math.max(result.rebirth,read("rebirthGainPercent") or read("rebirth") or 0)
            end
            return result
        end
        local function selectTeam(folder,phase,capacity)
            local pool,team,chosen,rep = {},{},{},0
            for _,tier in ipairs(folder:GetChildren()) do
                for _,pet in ipairs(tier:GetChildren()) do
                    local stats = petStats(pet)
                    if pet:IsA("StringValue") and (stats.repSpeed>0 or stats.strength>0 or stats.durability>0 or stats.rebirth>0) then
                        table.insert(pool,{pet=pet,rep=stats.repSpeed,score=stats.strength+stats.durability,
                            rebirth=stats.rebirth,index=#pool+1})
                    end
                end
            end
            local function pick(key)
                table.sort(pool,function(a,b)
                    if a[key]~=b[key] then return a[key]>b[key] end
                    if key=="rep" and a.score~=b.score then return a.score>b.score end
                    return a.index<b.index
                end)
                for _,item in ipairs(pool) do
                    if #team>=capacity then break end
                    if item[key]>0 and not chosen[item.pet] then
                        chosen[item.pet]=true
                        table.insert(team,item.pet)
                        rep+=item.rep
                    end
                end
            end
            if phase=="TREINO" then
                pick("rep")
            elseif phase=="REBIRTH" then
                pick("rebirth")
            end
            return team,chosen,rep
		end
		local function paint()
            local list=equipped();local compatible=0
            for _,pet in ipairs(list)do if api.Wanted[pet]then compatible+=1 end end
            local shown=overlordRebirthActive and compatible or #list
            status.Text=string.format("PACK // %s // pets confirmados: %d\nTotal equipado: %d // %s",api.Phase,shown,#list,api.Note)
        end
        function api.SetActive(active)
            if not active then api.Phase="Desligado";api.Wanted={};api.Note=""end;paint()
        end
        function api.Equip(phase,alive)
            if targetRebirthActive then api.Note="Outra farm de rebirth está ativa.";paint();return false end
            local function cancelled()return not Core:IsAlive()or not overlordRebirthActive or(alive and not alive())end
            local function waitFor(check,seconds)
                local finish=os.clock()+seconds
                repeat if cancelled()then return false end;if check()then return true end;task.wait(.01)until os.clock()>=finish
                return not cancelled()and check()
            end
            local events=ReplicatedStorage:FindFirstChild("rEvents");local event=events and events:FindFirstChild("equipPetEvent")
            local folder=player:FindFirstChild("petsFolder")
            if not event or not folder or cancelled()then return false end
            api.Phase=phase;api.Wanted={};api.Note="Selecionando as cópias do Pack..."
            local capacity=getPetCapacity()
            local eligible=0
            for _,tier in ipairs(folder:GetChildren()) do
                for _,pet in ipairs(tier:GetChildren()) do
                    local stats=petStats(pet)
                    if pet:IsA("StringValue") and (phase=="REBIRTH" and stats.rebirth>0 or phase=="TREINO" and (stats.repSpeed>0 or stats.strength>0 or stats.durability>0)) then eligible+=1 end
                end
            end
            capacity=math.min(capacity,eligible)
            local desired,wanted,rep=selectTeam(folder,phase,capacity)
            api.Wanted=wanted
            if #desired==0 then
                api.Note="Sem pet compatível. Mantendo o time atual."
                paint();return not cancelled()
            end
            -- Auras use separate slots; this routine only changes equippedPets.
            local function request(action,pet)
                if cancelled()then return false end
                local ok=pcall(function()event:FireServer(action,pet)end)
                return ok
            end
            local function pacedRequest(action,pet)
                if not request(action,pet)then return false end
                return true
            end
            for _,pet in ipairs(equipped())do
                if not wanted[pet] and not pacedRequest("unequipPet",pet)then return false end
            end
            if not waitFor(function()
                for _,pet in ipairs(equipped())do if not wanted[pet]then return false end end
                return true
            end,.6)then api.Note="Aguardando liberar os slots atuais.";paint();return false end
            local current={};for _,pet in ipairs(equipped())do current[pet]=true end
            for _,pet in ipairs(desired)do
                if cancelled()then return false end
                if not current[pet]then pacedRequest("equipPet",pet)end
            end
            local function teamConfirmed()
                local list=equipped();local actual={}
                for _,pet in ipairs(list)do if wanted[pet]then actual[pet]=true else return false end end
                for _,pet in ipairs(desired)do if not actual[pet]then return false end end
                return #list==#desired
            end
            if not waitFor(teamConfirmed,.35)then
                for attempt=1,2 do
                    local actualNow={};for _,pet in ipairs(equipped())do actualNow[pet]=true end
                    local missing=0
                    for _,pet in ipairs(desired)do if not actualNow[pet]then
                        missing+=1
                        if not pacedRequest("equipPet",pet)then return false end
                    end end
                    if missing==0 or waitFor(teamConfirmed,0.25)then break end
                end
            end
            if not teamConfirmed()then
                -- Some servers expose an empty extra slot. Proceed with the confirmed
                -- team instead of retrying the impossible requested count forever.
                local actual,actualRep={},0
                for _,pet in ipairs(equipped())do
                    if wanted[pet]then
                        actual[pet]=true
                    local stats=petStats(pet);actualRep+=stats.repSpeed or 0
                    else api.Note="Aguardando remover pets da fase anterior.";paint();return false end
                end
                local requiredRep=math.min(100,rep)
                if #equipped()==0 or (phase=="TREINO" and actualRep<requiredRep)then
                    api.Note=string.format("Time parcial %d/%d; aguardando confirmacao suficiente.",#equipped(),#desired);paint();return false
                end
                api.Wanted=actual
                api.Note=string.format("Servidor confirmou %d de %d pets; usando o time confirmado.",#equipped(),#desired)
            else
                api.Note=(phase=="TREINO" and ("Rep estimada: "..rep.." / 100") or "Time de renascimento confirmado.")
            end
            paint();return true
        end
        Core:StartWorker("Farms.PackPetStatus",function(alive)
            while alive()do paint();task.wait(.3)end
        end)
        paint();return api
    end)()
    local function equipFarmingPetsOverlord(alive)
        return PackTeam.Equip("TREINO",alive)
    end
    local function equipRebirthPetsOverlord(alive)
        return PackTeam.Equip("REBIRTH",alive)
    end

    startOverlordWorker = function()
        if not overlordRebirthActive then
            Core:StopWorker("Farms.Overlord")
            return
        end
        Core:StartWorker("Farms.Overlord", function(isAlive)
            Core:BeginFarmTraining(player)
            while isAlive() and overlordRebirthActive do
                if not equipFarmingPetsOverlord(isAlive)then task.wait(1);continue end
                local _, targetStr, rebirthsVal, strengthVal = Core:GetFarmRebirthProgress(player)
                if targetStr and rebirthsVal and strengthVal then
                    local repsBurst = player.MembershipType == Enum.MembershipType.Premium and 6 or 12
                    while isAlive() and overlordRebirthActive do
                        local ready, liveTarget, liveRebirths, liveStrength = Core:GetFarmRebirthProgress(player)
                        if not liveTarget or not liveRebirths or not liveStrength then break end
                        targetStr, rebirthsVal, strengthVal = liveTarget, liveRebirths, liveStrength
                        if ready then break end
                        Core:TrainRebirthStep(player, repsBurst)
                        task.wait(0.01)
                    end
                    local ready = Core:GetFarmRebirthProgress(player)
                    if isAlive() and overlordRebirthActive and ready then
                        while isAlive() and overlordRebirthActive and Core:GetFarmRebirthProgress(player)
                            and not equipRebirthPetsOverlord(isAlive) do task.wait(0.1) end
                        if not isAlive() or not overlordRebirthActive or not Core:GetFarmRebirthProgress(player) then continue end
                        local startR = rebirthsVal.Value
                        local rebirthRemote = getRebirthRemote()
                        repeat
                            Core:RequestFarmRebirth(player, rebirthRemote)
                            task.wait(0.1)
                        until rebirthsVal.Value > startR or not overlordRebirthActive or not isAlive()

                    end
                end
                task.wait(0.01)
            end
        end)
    end
    btnOverlordRebirth.Activated:Connect(function()
        playClickSound()
        overlordRebirthActive = not overlordRebirthActive
        PackTeam.SetActive(overlordRebirthActive)
        btnOverlordRebirth.Text = "PACK REBIRTH: " .. (overlordRebirthActive and "ON 🟢" or "OFF 🔴")
        btnOverlordRebirth.BackgroundColor3 = overlordRebirthActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if overlordRebirthActive then startOverlordWorker() else Core:StopWorker("Farms.Overlord") end
    end)
    local SILENCE_FARM_PETS = {
        ["Omega Overlord"] = {repSpeed = 20, strength = 0, durability = 0, rebirth = 0},
        ["Swift Samurai"] = {repSpeed = 15, strength = 0, durability = 0, rebirth = 0},
        ["Powercore Hound"] = {repSpeed = 0, strength = 25, durability = 15, rebirth = 0},
        ["Titanium Hydra"] = {repSpeed = 0, strength = 0, durability = 0, rebirth = 2},
        ["Tribal Overlord"] = {repSpeed = 0, strength = 0, durability = 0, rebirth = 2},
        ["Inferno Unicorn"] = {repSpeed = 0, strength = 25, durability = 25, rebirth = 0},
        ["Common Boss Pet"] = {repSpeed = 5, strength = 0, durability = 0, rebirth = 0},
        ["Rare Boss Pet"] = {repSpeed = 7, strength = 0, durability = 0, rebirth = 0},
        ["Epic Boss Pet"] = {repSpeed = 10, strength = 0, durability = 0, rebirth = 0},
        ["Rainbow Boss Pet"] = {repSpeed = 10, strength = 7, durability = 0, rebirth = 0},
        ["Legendary Boss Pet"] = {repSpeed = 10, strength = 10, durability = 0, rebirth = 0},
        ["Mythic Boss Pet"] = {repSpeed = 10, strength = 20, durability = 0, rebirth = 0},
        ["Inferno Drake"] = {repSpeed = 40, strength = 0, durability = 0, rebirth = 0},
    }
    local FARM_OP_MAX_PETS = MAX_EQUIPPED_PETS
    local FARM_OP_TARGET_REP_SPEED = 100
    local function getFarmOpEquipEvent()
        local rEvents = ReplicatedStorage:FindFirstChild("rEvents")
        return rEvents and rEvents:FindFirstChild("equipPetEvent")
    end
    local function unequipFarmOpConfiguredPets()
        local petsFolder = player:FindFirstChild("petsFolder")
        local equipEvent = getFarmOpEquipEvent()
        if not petsFolder or not equipEvent then return end
        for _, folder in ipairs(petsFolder:GetChildren()) do
            if folder:IsA("Folder") then
                for _, pet in ipairs(folder:GetChildren()) do
                    if SILENCE_FARM_PETS[pet.Name] then
                        pcall(function()
                            equipEvent:FireServer("unequipPet", pet)
                        end)
                    end
                end
            end
        end
        task.wait(0.1)
    end
    local function getOwnedSilenceFarmPets()
        local result = {}
        local petsFolder = player:FindFirstChild("petsFolder")
        if not petsFolder then return result end
        for _, folder in ipairs(petsFolder:GetChildren()) do
            if folder:IsA("Folder") then
                for _, pet in ipairs(folder:GetChildren()) do
                    local config = SILENCE_FARM_PETS[pet.Name]
                    if config then
                        table.insert(result, {
                            instance = pet,
                            name = pet.Name,
                            repSpeed = config.repSpeed or 0,
                            strength = config.strength or 0,
                            durability = config.durability or 0,
                            rebirth = config.rebirth or 0,
                        })
                    end
                end
            end
        end
        return result
    end
    local function equipBestSilenceFarmPets12()
        local equipEvent = getFarmOpEquipEvent()
        if not equipEvent then return 0, 0 end
        unequipFarmOpConfiguredPets()
        local pets = getOwnedSilenceFarmPets()
        local equipped = {}
        local equippedCount = 0
        local currentRepSpeed = 0
        table.sort(pets, function(a, b)
            return a.repSpeed > b.repSpeed
        end)
        for _, pet in ipairs(pets) do
            if equippedCount >= FARM_OP_MAX_PETS or currentRepSpeed >= FARM_OP_TARGET_REP_SPEED then
                break
            end
            if pet.repSpeed > 0 then
                pcall(function()
                    equipEvent:FireServer("equipPet", pet.instance)
                end)
                equipped[pet.instance] = true
                equippedCount += 1
                currentRepSpeed += pet.repSpeed
                task.wait(0.02)
            end
        end
        local remaining = {}
        for _, pet in ipairs(pets) do
            if not equipped[pet.instance] then
                table.insert(remaining, pet)
            end
        end
        table.sort(remaining, function(a, b)
            return (a.strength + a.durability) > (b.strength + b.durability)
        end)
        for _, pet in ipairs(remaining) do
            if equippedCount >= FARM_OP_MAX_PETS then
                break
            end
            if pet.strength > 0 or pet.durability > 0 then
                pcall(function()
                    equipEvent:FireServer("equipPet", pet.instance)
                end)
                equipped[pet.instance] = true
                equippedCount += 1
                task.wait(0.02)
            end
        end
        return currentRepSpeed, equippedCount
    end
    local function getCurrentPingMs()
        local ok, value = pcall(function()
            local stats = game:GetService("Stats")
            local item = stats.Network.ServerStatsItem["Data Ping"]
            return item:GetValue()
        end)
        return ok and tonumber(value) or 0
    end
    local function getSilenceControlledBatch(ping)
        if ping < 80 then
            return 500
        elseif ping < 150 then
            return 300
        elseif ping < 250 then
            return 100
        end
        return 50
    end
    local function stopFarmOp()
        farmOpActive = false
        Core:StopWorker("Farms.FarmOp")
    end
    startFarmOp = function()
        if Core:IsWorkerRunning("Farms.FarmOp") then return end
        Core:StartWorker("Farms.FarmOp", function(isAlive)
            while isAlive() and farmOpActive do
                local event = getMuscleEvent()
                if not event then
                    RunService.Heartbeat:Wait()
                    continue
                end
                local repsBox = farmForcaScroll:FindFirstChild("ArasakaFarmOpRepsBox")
                local configuredCycle = math.clamp(
                    math.floor(tonumber(repsBox and repsBox:GetAttribute("RepsPerCycle")) or 350),
                    1,
                    1000
                )
                local ping = getCurrentPingMs()
                local repsThisCycle = configuredCycle
                local cycleDelay = 0
                if farmOpControlledCycle then
                    repsThisCycle = math.min(configuredCycle, getSilenceControlledBatch(ping))
                    cycleDelay = math.clamp(ping / 2500, 0.001, 0.1)
                end
                for i = 1, repsThisCycle do
                    if not isAlive() or not farmOpActive then break end
                    pcall(function()
                        event:FireServer("rep")
                    end)
                    if i % 500 == 0 then
                        task.wait()
                    end
                end
                if cycleDelay > 0 then
                    task.wait(cycleDelay)
                else
                    RunService.Heartbeat:Wait()
                end
            end
        end)
    end
    btnFarmOpControlled.Activated:Connect(function()
        playClickSound()
        farmOpControlledCycle = not farmOpControlledCycle
        btnFarmOpControlled.Text = "MODO CONTROLADO: "
            .. (farmOpControlledCycle and "ON 🟢" or "OFF 🔴")
        btnFarmOpControlled.BackgroundColor3 = farmOpControlledCycle
            and Color3.fromRGB(40, 160, 40)
            or Color3.fromRGB(14, 14, 14)
    end)
    btnFarmOp.Activated:Connect(function()
        playClickSound()
        if farmOpActive then
            stopFarmOp()
            btnFarmOp.Text = "CICLO CONTROLADOR: OFF 🔴"
            btnFarmOp.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
        else
            if mainStrengthOpActive then
                mainStrengthOpActive = false
                Core:StopWorker("Farms.MainStrengthOp")
                btnMainStrengthOp.Text = "MAX FORÇA: OFF 🔴"
                btnMainStrengthOp.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
            end
            farmOpActive = true
            btnFarmOp.Text = "CICLO CONTROLADOR: ON 🟢"
            btnFarmOp.BackgroundColor3 = Color3.fromRGB(40, 160, 40)
            startFarmOp()
        end
    end)
    local MainStrengthAdaptive=(function()
-- Adaptive Fast Rep behavior from the supplied Strength (Auto) implementation.
local A={}
function A.New(now)
    return{initialSendRate=300,maxSendRate=450,sendRate=300,maxBurst=24,Tokens=0,LastAt=now,
        pingLimit=600,resumePing=450,recoverySeconds=2,rampInterval=2,rampStep=25,
        minAdaptiveRate=450,fineRampStep=2,backoffStep=4,learnedLimit=false,
        lastPingSampleAt=now,lastPingSample=nil,lastPingRise=0,stableInterval=60,
        stableStep=2,stableSince=now,pingPaused=false,lastRampAt=now}
end
function A.Update(tab,now,ping)
    if type(ping)~="number"or ping~=ping or ping<0 or ping==math.huge then ping=nil end
    tab.lastPing=ping
    tab.sendRate=math.min(tab.sendRate,tab.maxSendRate)
    if ping and now-tab.lastPingSampleAt>=1 then
        tab.lastPingRise=tab.lastPingSample and ping-tab.lastPingSample or 0
        tab.lastPingSample=ping;tab.lastPingSampleAt=now
    end
    if ping and ping>tab.pingLimit then
        if not tab.pingPaused then
            tab.sendRate=math.max(math.min(tab.minAdaptiveRate,tab.sendRate),tab.sendRate-tab.backoffStep)
            tab.learnedLimit=true
        end
        tab.pingPaused=true;tab.stableSince=now;tab.recoveryStartedAt=nil
    elseif tab.pingPaused then
        if ping<tab.resumePing then
            tab.recoveryStartedAt=tab.recoveryStartedAt or now
            if now-tab.recoveryStartedAt>=tab.recoverySeconds then
                tab.pingPaused=false;tab.recoveryStartedAt=nil;tab.lastRampAt=now
                tab.stableSince=now;tab.lastPingSample=ping;tab.lastPingRise=0
            end
        else tab.recoveryStartedAt=nil end
    elseif now-tab.lastRampAt>=tab.rampInterval then
        local pressure=ping>=tab.resumePing or(ping>=150 and tab.lastPingRise>=20)
        if pressure then
            tab.sendRate=math.max(math.min(tab.minAdaptiveRate,tab.sendRate),tab.sendRate-tab.fineRampStep)
            tab.learnedLimit=true;tab.stableSince=now
        elseif tab.sendRate<tab.minAdaptiveRate then
            tab.sendRate=math.min(tab.minAdaptiveRate,tab.sendRate+tab.rampStep);tab.stableSince=now
        elseif not tab.learnedLimit then
            tab.sendRate=math.min(tab.maxSendRate,tab.sendRate+tab.fineRampStep);tab.stableSince=now
        elseif now-tab.stableSince>=tab.stableInterval then
            tab.sendRate=math.min(tab.maxSendRate,tab.sendRate+tab.stableStep);tab.stableSince=now
        end
        tab.lastRampAt=now
    end
    if tab.pingPaused then tab.Tokens=0;tab.LastAt=now end
end
function A.Send(tab,now,canSend,send)
    local elapsed=math.clamp(now-(tab.LastAt or now),0,.1)
    tab.LastAt=now
    if tab.pingPaused or not canSend()then tab.Tokens=0;return 0 end
    tab.Tokens=math.min(tab.maxBurst,(tab.Tokens or 0)+tab.sendRate*elapsed)
    local sent=0
    while tab.Tokens>=1 and canSend()do
        send();tab.Tokens-=1;sent+=1
    end
    return sent
end
return A

    end)()
    local mainStrengthState=MainStrengthAdaptive.New(os.clock())
    local function resetMainStrengthController()
        mainStrengthState=MainStrengthAdaptive.New(os.clock())
    end
    local function readMainStrengthPing()
        local ok,value=pcall(function()return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()end)
        if ok and type(value)=="number"and value==value and value>=0 and value<math.huge then return value end
    end
    startMainStrengthOp=function()
        if Core:IsWorkerRunning("Farms.MainStrengthOp")then return end
        resetMainStrengthController()
        Core:StartWorker("Farms.MainStrengthOp",function(isAlive)
            local character
            local function canSend()
                local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid")
                return isAlive()and mainStrengthOpActive and h and h.Health>0
                    and not(Core.QuestAgilityTrainingPaused or Core.QuestFarmPaused or Core.BossFarmPaused)
            end
            while isAlive()and mainStrengthOpActive do
                local now=os.clock()
                if character~=player.Character then
                    character=player.Character;mainStrengthState.Tokens=0;mainStrengthState.LastAt=now
                end
                MainStrengthAdaptive.Update(mainStrengthState,now,readMainStrengthPing())
                local event=getMuscleEvent()
                if event then
                    MainStrengthAdaptive.Send(mainStrengthState,os.clock(),canSend,function()event:FireServer("rep")end)
                else mainStrengthState.Tokens=0;mainStrengthState.LastAt=os.clock()end
                RunService.Heartbeat:Wait()
            end
            mainStrengthState.Tokens=0
        end)
    end
    btnMainStrengthOp.Activated:Connect(function()
        playClickSound()
        mainStrengthOpActive = not mainStrengthOpActive
        if mainStrengthOpActive then
            if farmOpActive then
                stopFarmOp()
                btnFarmOp.Text = "CICLO CONTROLADOR: OFF 🔴"
                btnFarmOp.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
            end
            btnMainStrengthOp:SetAttribute("FastRepEngine","StrengthAutoPing")
            btnMainStrengthOp:SetAttribute("MaxRepsPerSecond",480)
            btnMainStrengthOp.Text = "MAX FORÇA: ON 🟢"
            btnMainStrengthOp.BackgroundColor3 = Color3.fromRGB(40, 160, 40)
            startMainStrengthOp()
        else
            Core:StopWorker("Farms.MainStrengthOp")
            btnMainStrengthOp.Text = "MAX FORÇA: OFF 🔴"
            btnMainStrengthOp.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
        end
    end)
    local bossWeightPulseId = 0
    queueBossWeight = function(stillFighting)
        bossWeightPulseId += 1
        local pulseId = bossWeightPulseId
        local character = player.Character
        task.delay(0.025, function()
            if pulseId ~= bossWeightPulseId or player.Character ~= character
                or not Core:IsAlive() or not stillFighting() then return end
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local backpack = player:FindFirstChild("Backpack")
            if not humanoid or humanoid.Health <= 0 or not backpack then return end
            local tool = backpack:FindFirstChild("Weight")
            if not tool then
                for _, candidate in ipairs(backpack:GetChildren()) do
                    local name = candidate.Name:lower()
                    if candidate:IsA("Tool") and (name:find("weight", 1, true) or name:find("peso", 1, true)) then
                        tool = candidate
                        break
                    end
                end
            end
            if tool and tool:IsA("Tool") then
                pcall(function() humanoid:EquipTool(tool) end)
            end
        end)
    end
    equipPunch = function()
        local character = player.Character
        if not character then return nil end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health > 0 then
            local currentTool = character:FindFirstChild("Punch")
            if not currentTool then
                local backpackPunch = player.Backpack:FindFirstChild("Punch")
                if backpackPunch then humanoid:EquipTool(backpackPunch); return backpackPunch end
            else return currentTool end
        end
        return nil
    end
    local function findBossChestPrompt()
        return getActiveBossChestPrompt()
    end
    local function getPromptPosition(prompt)
        if not prompt or not prompt.Parent then return nil end
        local parent = prompt.Parent
        if parent:IsA("Attachment") then
            local bp = parent.Parent
            if bp and bp:IsA("BasePart") then
                return bp.Position
            end
        elseif parent:IsA("BasePart") then
            return parent.Position
        end
        local model = parent:FindFirstAncestorOfClass("Model")
        if model then
            local part = model.PrimaryPart
                or model:FindFirstChild("HumanoidRootPart")
                or model:FindFirstChildWhichIsA("BasePart", true)
            if part then return part.Position end
        end
        return nil
    end
    local function pressEChest(holdTime)
        local ok, vim = pcall(function()
            return game:GetService("VirtualInputManager")
        end)
        if not ok or not vim then return false end
        holdTime = math.max(tonumber(holdTime) or 0.08, 0.08)
        return pcall(function()
            vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
            task.wait(holdTime)
            vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
        end)
    end
    local bossTeamStatus=Instance.new("TextLabel",farmBossScroll)
    bossTeamStatus.Name="BossDamageTeamStatus";bossTeamStatus.LayoutOrder=1
    bossTeamStatus.Size=UDim2.new(1,-6,0,58);bossTeamStatus.BackgroundTransparency=1
    bossTeamStatus.Font=Enum.Font.Gotham;bossTeamStatus.TextSize=14
    bossTeamStatus.TextWrapped=true;bossTeamStatus.TextXAlignment=Enum.TextXAlignment.Left
    bossTeamStatus.TextColor3=Color3.fromRGB(190,195,205)
    local DamageTeam
    ;(function()
local function MountBossDamageTeam(Core,p,report)
    local ctrl={Enabled=true,Ready=false,Snapshot=nil}
    local pets,auras,slots,auraValue,event,auraEvent
    local function refreshDependencies()
        pets=p:FindFirstChild("petsFolder");auras=p:FindFirstChild("powerUpsFolder")
        slots=p:FindFirstChild("equippedPets");auraValue=p:FindFirstChild("equippedPowerUp")
        local remotes=game:GetService("ReplicatedStorage"):FindFirstChild("rEvents")
        event=remotes and remotes:FindFirstChild("equipPetEvent");auraEvent=p:FindFirstChild("equipPowerUpEvent")
        return pets~=nil and slots~=nil and event~=nil
    end
    refreshDependencies()
    local serial=0
    local lastGain={};local observed={}
    local paths={Forca={"Strength","Muscle"},Durabilidade={"Durability"},Agilidade={"Agility","Speed"}}
    local function status(message)pcall(report,message)end
    local function stats()
        local out={};local leaders=p:FindFirstChild("leaderstats")
        for key,names in pairs(paths)do for _,name in ipairs(names)do
            local value=(leaders and leaders:FindFirstChild(name))or p:FindFirstChild(name)
            if value and(value:IsA("NumberValue")or value:IsA("IntValue"))then out[key]=value.Value;break end
        end end
        return out
    end
    Core:StartWorker("Farms.BossTeam.Observe",function(isAlive)
        while isAlive()do
            local now=os.clock();local current=stats()
            if not ctrl.Snapshot then for key,value in pairs(current)do if observed[key]and value>observed[key]then lastGain[key]=now end end end
            observed=current;task.wait(.2)
        end
    end)
    local function owned(item,folder)return item and item.Parent and item:IsDescendantOf(folder)end
    local function perk(item,key)
        local folder=item:FindFirstChild("perksFolder");local value=folder and folder:FindFirstChild(key)
        return value and tonumber(value.Value)or 0
    end
    local function equipped()
        if not slots then return nil end
        local out={};local seen={}
        for _,slot in ipairs(slots:GetChildren())do
            local ref=slot:FindFirstChild("petReference");local pet=ref and ref:IsA("ObjectValue")and ref.Value
            if owned(pet,pets)and not seen[pet]then seen[pet]=true;table.insert(out,pet)
            elseif slot:IsA("ObjectValue")and slot.Value and not pet then return nil end
        end
        return out
    end
    local function has(list,item)for _,v in ipairs(list or{})do if v==item then return true end end;return false end
    local function waitFor(check,seconds,abort)
        local deadline=os.clock()+seconds
        repeat if abort and abort()then return false end;if check()then return true end;task.wait(.05)until os.clock()>=deadline
        return not(abort and abort())and check()
    end
    local function petAction(pet,equip,abort)
        if not owned(pet,pets)then return false end
        event:FireServer(equip and"equipPet"or"unequipPet",pet)
        return waitFor(function()local list=equipped();return list~=nil and has(list,pet)==equip end,1.5,abort)
    end
    local function switchDamagePets(team,abort,removeAll)
        local desired={};for _,pet in ipairs(team)do if not owned(pet,pets)then return false end;desired[pet]=true end
        local current=equipped();if not current then return false end
        -- Wait for each removal before asking the server to fill the freed slot.
        for _,pet in ipairs(current)do
            if abort and abort()then return false end
            if removeAll or not desired[pet]then
                if not petAction(pet,false,abort)then return false end
            end
        end
        for _,pet in ipairs(team)do
            if abort and abort()then return false end
            local actual=equipped();if not actual then return false end
            if not has(actual,pet)and not petAction(pet,true,abort)then return false end
        end
        return waitFor(function()
            local actual=equipped();if not actual or #actual~=#team then return false end
            for _,pet in ipairs(actual)do if not desired[pet]then return false end end
            return true
        end,2,abort)
    end
    local function auraAction(aura,abort)
        if not auraValue or not auraEvent then return aura==nil end
        if aura and(not auras or not owned(aura,auras))then return false end
        if auraValue.Value==aura then return true end
        if aura then auraEvent:FireServer("equipPowerUp",aura)else auraEvent:FireServer("unequipPowerUp")end
        return waitFor(function()return auraValue.Value==aura end,2,abort)
    end
    local function capacity()
        local count=2;local passes=p:FindFirstChild("ownedGamepasses")
        if p.MembershipType==Enum.MembershipType.Premium then count+=1 end
        if passes and passes:FindFirstChild("+2 Pet Slots")then count+=2 end
        if passes and passes:FindFirstChild("+3 Pet Slots")then count+=3 end
        count+=tonumber(p:GetAttribute("UltimatePetSlot"))or 0
        if p:GetAttribute("IndustrialPetSlot")==1 then count+=1 end
        if p:GetAttribute("ZeroDegreesPetSlot")==1 then count+=1 end
        return math.clamp(count,2,13)
    end
    local function best(folder,limit)
        local list={};if not folder then return list end
        for _,tier in ipairs(folder:GetChildren())do for _,item in ipairs(tier:GetChildren())do
            if(item:IsA("StringValue")or item:IsA("ParticleEmitter"))and perk(item,"bossDamagePercent")>0 then table.insert(list,item)end
        end end
        table.sort(list,function(a,b)
            local x,y=perk(a,"bossDamagePercent"),perk(b,"bossDamagePercent");if x~=y then return x>y end
            local ad,bd=perk(a,"damage"),perk(b,"damage");if ad~=bd then return ad>bd end
            return tostring(a:GetAttribute("ProfileId")or a.Name)<tostring(b:GetAttribute("ProfileId")or b.Name)
        end)
        while #list>limit do table.remove(list)end
        return list
    end
    local function machineAt(root,hum)
        if Core.CaptureTrainingReturn then local saved=Core:CaptureTrainingReturn(p);if saved and saved.Kind=="Máquina"then return saved.Seat end end
        local folder=workspace:FindFirstChild("machinesFolder");if not folder then return nil end
        if hum.SeatPart and hum.SeatPart:IsDescendantOf(folder)then return hum.SeatPart end
        local char=p.Character
        if not char or not(char:GetAttribute("MachineStandingMount")==true or char:GetAttribute("MachineScaleFrozen")==true)then return nil end
        local found,distance=nil,25
        for _,machine in ipairs(folder:GetChildren())do
            local seat=machine:FindFirstChild("interactSeat",true)
            if seat and seat:IsA("Seat")then local d=(seat.Position-root.Position).Magnitude;local ok,pivot=pcall(function()return machine:GetPivot().Position end);if ok then d=math.min(d,(pivot-root.Position).Magnitude)end;if d<distance then found,distance=seat,d end end
        end
        return found
    end
    local function trainingSource(root,hum)
        local treadmill=p:FindFirstChild("treadmillInUse")
        local belt=treadmill and treadmill:IsA("ObjectValue")and treadmill.Value
        if belt and belt.Parent then return "Esteira",nil,belt,nil end
        local machine=machineAt(root,hum)
        if machine then return "Máquina",machine,nil,nil end
        local char=p.Character;local tool=char and char:FindFirstChildOfClass("Tool")
        if tool and tool:IsA("Tool")then return "Ferramenta",nil,nil,tool end
        return "Local",nil,nil,nil
    end
    local function performPrepare(abort,options)
        if abort and abort()then return false end
        if not refreshDependencies()then status("Aguardando os dados de pets do jogo; nova tentativa automática.");return false end
        if ctrl.Ready and ctrl.Snapshot then return true end
        local char=p.Character;local hum=char and char:FindFirstChildOfClass("Humanoid");local root=char and char:FindFirstChild("HumanoidRootPart")
        if not root or not hum or hum.Health<=0 then status("Aguardando personagem para preparar o boss.");return false end
        -- Preserve the original return context across retries; do not recapture a partial damage team.
        if not ctrl.Snapshot then
            local old=equipped()
            if not old then status("Aguardando confirmação do time atual.");return false end
            Core:StopWorker("Farms.BossTeam.Verify");serial+=1
            local required={};for key,at in pairs(lastGain)do if os.clock()-at<=5 then required[key]=true end end
            local kind,machine,treadmill,tool=trainingSource(root,hum)
            ctrl.Snapshot={pets=old,aura=auraValue and auraValue.Value or nil,position=root.CFrame,machine=machine,treadmill=treadmill,
                trainingReturn=Core:CaptureTrainingReturn(p),trainingKind=kind,tool=tool,toolName=tool and tool.Name or nil,
                wasTraining=next(required)~=nil,stats=required}
            ctrl.Ready=false
        end
        local saved=ctrl.Snapshot
        if saved.prepareCharacter~=char then saved.prepareCharacter=char;saved.detached=false;saved.jumpStarted=false end
        if not saved.detached and Core.BossEventMode~="Natal" then
            if not saved.jumpStarted then
                saved.jumpStarted=true
                status("Saindo do treino antes de preparar o time de dano...")
                hum.Jump=true;hum.Sit=false;hum:ChangeState(Enum.HumanoidStateType.Jumping);hum:UnequipTools()
                task.wait(.18);if abort and abort()then return false end
                if saved.trainingKind=="Esteira"then
                    root.CFrame=root.CFrame+Vector3.new(12,12,0);root.AssemblyLinearVelocity=Vector3.zero
                end
            end
            if not waitFor(function()
                if p.Character~=char or hum.Health<=0 then return false end
                local mount=p:FindFirstChild("machineInUse");local belt=p:FindFirstChild("treadmillInUse")
                return hum.SeatPart==nil and char:GetAttribute("MachineStandingMount")~=true
                    and(not mount or mount.Value==nil)and(not belt or belt.Value==nil)
            end,3,abort)then
                status("Aguardando sair da máquina ou esteira; mantendo a preparação atual.")
                hum.Jump=true;hum.Sit=false
                return false
            end
            saved.detached=true
        end
        local team=best(pets,capacity());local aura=best(auras,1)[1]
        if #team==0 then team=saved.pets end
        if Core.BossEventMode=="Natal" then team=saved.pets end
        if Core.BossEventMode~="Natal" and not switchDamagePets(team,abort,options and options.UnequipBeforeJump and not saved.petAttempted)then
            saved.petAttempted=true
            status("Troca de pets pendente; a próxima tentativa continua sem reiniciar o pulo.")
            return false
        end
        saved.petAttempted=true
        local auraPending=false
        if aura and not auraAction(aura,abort)then
            if abort and abort()then return false end
            saved.auraAttempts=(saved.auraAttempts or 0)+1
            if saved.auraAttempts<3 then status("Aura de dano pendente; mantendo os pets confirmados.");return false end
            -- Aura is an optional bonus, not a reason to block every attack forever.
            auraPending=true
        end
        if abort and abort()then return false end
        if p.Character~=char or hum.Health<=0 then return false end
        ctrl.Ready=true
        status((auraPending and "Pets confirmados; atacando com a aura atual"or"Time de dano confirmado").." // "..#team.." pets // retorno: "..saved.trainingKind)
        return true
    end
    function ctrl.Prepare(abort,options)
        if ctrl.Preparing or ctrl.Restoring then return false end
        ctrl.Preparing=true
        local ok,result=pcall(performPrepare,abort,options)
        ctrl.Preparing=false
        if not ok then status("Preparação do boss pendente; nova tentativa sem perder o time anterior.");warn("[ARASAKA BOSS TEAM PREPARE]",result)end
        return ok and result==true
    end
    function ctrl.Restore(abort)
        ctrl.Ready=false
        local saved=ctrl.Snapshot;if not saved then return true end
        if not refreshDependencies()then status("Aguardando dados para restaurar o time anterior.");return false end
        status("Voltando ao local anterior antes de restaurar o time...")
        local root,hum
        if not waitFor(function()
            local char=p.Character;root=char and char:FindFirstChild("HumanoidRootPart");hum=char and char:FindFirstChildOfClass("Humanoid")
            return root and hum and hum.Health>0
        end,12,abort)then return false end
        root.Anchored=false;hum.PlatformStand=false;hum:UnequipTools()
        root.CFrame=saved.position;root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
        task.wait(.25)
        if Core.BossEventMode~="Natal" and not switchDamagePets(saved.pets,abort,false)then status("Time anterior ainda não confirmado.");return false end
        if not auraAction(saved.aura,abort)then return false end
        local final=equipped();if not final then return false end
        if(root.Position-saved.position.Position).Magnitude>15 then root.CFrame=saved.position end
        if saved.trainingKind=="Ferramenta"then
            local char=p.Character;local backpack=p:FindFirstChild("Backpack")
            local tool=saved.tool
            if not tool or not tool.Parent then tool=char:FindFirstChild(saved.toolName)or(backpack and backpack:FindFirstChild(saved.toolName))end
            if not tool or not tool:IsA("Tool")then status("Time restaurado; ferramenta anterior não encontrada.");return false end
            if tool.Parent~=char then hum:EquipTool(tool)end
            if not waitFor(function()return tool.Parent==char end,1,abort)then return false end
            -- Restore only this exact activity; do not start a new auto-farm loop.
            if saved.wasTraining then pcall(function()tool:Activate()end)end
        end
        if saved.trainingReturn and not Core:RestoreTrainingReturn(p,saved.trainingReturn,abort)then
            status("Time anterior confirmado; retomada do treino pendente.");return false
        end
        ctrl.Snapshot=nil;ctrl.Returned=saved
        status("Local, pets e aura anteriores restaurados.")
        return true
    end
    function ctrl.VerifyTraining()
        local saved=ctrl.Returned;if not saved then return end
        ctrl.Returned=nil;local token=serial
        Core:StartWorker("Farms.BossTeam.Verify",function(isAlive)
            local previous=stats();local gains=0;local deadline=os.clock()+8;local interacted=false
            status("Verificando retomada do treino // máximo 8s")
            while isAlive()and token==serial and not ctrl.Snapshot and os.clock()<deadline do
                local current=stats();local positive=false
                for key,value in pairs(current)do
                    if previous[key]and value>previous[key]and(next(saved.stats)==nil or saved.stats[key])then positive=true end
                end
                if positive then gains+=1 end;previous=current
                if gains>=2 then status("Treino retomado // ganhos de status confirmados.");return end
                if saved.trainingKind=="Esteira"then
                    -- Return to the same belt. The game's contact detector owns
                    -- treadmillInUse; do not press E and accidentally mount a nearby machine.
                    local belt=p:FindFirstChild("treadmillInUse")
                    local char=p.Character;local root=char and char:FindFirstChild("HumanoidRootPart")
                    if not interacted and root and saved.treadmill and saved.treadmill.Parent
                        and(not belt or belt.Value~=saved.treadmill)then
                        interacted=true;root.CFrame=saved.position
                    end
                elseif saved.trainingKind=="Máquina"and not interacted and saved.machine and saved.machine.Parent then
                    interacted=true
                    local char=p.Character;local hum=char and char:FindFirstChildOfClass("Humanoid")
                    local mounted=hum and(hum.SeatPart==saved.machine or saved.machine.Occupant==hum or char:GetAttribute("MachineStandingMount")==true or char:GetAttribute("MachineScaleFrozen")==true)
                    if not mounted then
                        -- Use the game's normal input route. Calling a GUI connection
                        -- directly can inherit an incompatible thread capability or
                        -- block this verifier inside a server invocation.
                        pcall(function()
                            local vim=game:GetService("VirtualInputManager")
                            vim:SendKeyEvent(true,Enum.KeyCode.E,false,game);task.wait(.1)
                            vim:SendKeyEvent(false,Enum.KeyCode.E,false,game)
                        end)
                    end
                end
                task.wait(.2)
            end
            if isAlive()and token==serial and not ctrl.Snapshot then status("Time restaurado; ganhos ainda não confirmados. Auto Boss continua monitorando.")end
        end)
    end
    local performRestore=ctrl.Restore
    function ctrl.Restore(abort)
        if ctrl.Restoring then return false end
        ctrl.Restoring=true
        local ok,result=pcall(performRestore,abort)
        ctrl.Restoring=false
        if not ok then status("Erro na restauração do time; tentativa pendente.");warn("[ARASAKA BOSS TEAM RESTORE]",result)end
        return ok and result==true
    end
    Core:AddCleanup("BossDamageTeam",function()serial+=1;Core:StopWorker("Farms.BossTeam.Observe");Core:StopWorker("Farms.BossTeam.Verify")end)
    return ctrl
end

    DamageTeam=MountBossDamageTeam(Core,player,function(message)
        pcall(function()if bossTeamStatus.Parent then bossTeamStatus.Text=message end end)
    end)
    QuestBossDamageTeam=DamageTeam
    end)()
    local normalBossChestClaimed=false
    local normalBossChestRequestedAt=-math.huge
    local refusedBossChestPrompts=setmetatable({}, {__mode="k"})
    local BossReward={Cycle=0,Claimed=false,Awaiting=false,RequestedAt=-math.huge}
    local normalBossConfig={}
    pcall(function()normalBossConfig=require(ReplicatedStorage.shared.config.BossEventConfig)end)
    local function updateDamageTeamButton()DamageTeam.Enabled=true end
    bossTeamStatus.Text="Time de dano automático // ao terminar, restaura o time e o treino anteriores."
    local function restoreBossFarm(abort)
        if Core.BossEventMode=="Natal" then return true end
        if DamageTeam.Snapshot then return DamageTeam.Restore(abort)end
        return RestoreFarmContext(abort)
    end

    local bossSequence={Mode=nil,Signature=nil,Keys={},Index=1,Candidate=nil}
    local function resetBossSelectionSequence()
        bossSequence.Mode=nil;bossSequence.Signature=nil;bossSequence.Keys={};bossSequence.Index=1;bossSequence.Candidate=nil
    end


    local function beginBossRewardCycle(target,mode)
        local candidate=bossSequence.Candidate
        if target and candidate and candidate.Target==target then bossSequence.Index=candidate.Index+1;bossSequence.Candidate=nil end
        activeBossChestTargetName=target and target.Name or nil
        BossReward={Cycle=BossReward.Cycle+1,Target=target,Mode=mode,Claimed=false,Awaiting=false,RequestedAt=-math.huge}
        Core.BossRewardCycle=BossReward;normalBossChestClaimed=false;normalBossChestRequestedAt=-math.huge;Core.LastBossCycle=nil
    end
    local function confirmBossReward(chest)
        if not autoFarmActive or BossReward.Mode~=bossEventMode then return end
        if typeof(chest)=="Instance"and BossReward.Chest and chest~=BossReward.Chest then return end
        if os.clock()-BossReward.RequestedAt>10 then return end
        BossReward.Claimed=true
        normalBossChestClaimed=true
    end

    local rewardConnections={}
    local function bindBossRewardEvents()
        local remotes=ReplicatedStorage:FindFirstChild("rEvents");if not remotes then return end
        local entries={{Mode="Normal",Name=normalBossConfig.CHEST_OPENED_EVENT_NAME or "bossChestOpenedEvent"},{Mode="Natal",Name="christmasBossChestOpened"}}
        for _,entry in ipairs(entries)do
            local remote=remotes:FindFirstChild(entry.Name)
            if remote and remote:IsA("RemoteEvent")and not rewardConnections[remote]then
                rewardConnections[remote]=Core:TrackConnection("BossDamageTeam",remote.OnClientEvent:Connect(function(chest)
                    if entry.Mode==bossEventMode then
                        local seasonal=isChristmasBossTarget(BossReward.Target)
                        if (entry.Mode=="Natal"and seasonal)or(entry.Mode=="Normal"and not seasonal)then confirmBossReward(chest)end
                    end
                end))or true
            end
        end
    end
    bindBossRewardEvents()
    -- Only fresh warnings belonging to an actual request may end this cycle.
    local function observeBossRewardRefusal(label)
        if not label:IsA("TextLabel") or label.Name~="areaWarningLabel" then return end
        local function changed()
            if not BossReward.Awaiting or BossReward.Claimed or BossReward.RequestedAt==-math.huge then return end
            if os.clock()-BossReward.RequestedAt>5 or not label.Visible or label.TextTransparency>=1 then return end
            local text=string.lower(label.ContentText or label.Text)
            if text:find("you already claimed this boss reward",1,true) then
                BossReward.Unavailable=true
                if BossReward.Prompt then refusedBossChestPrompts[BossReward.Prompt]=true end
                BossReward.UnavailableReason="already_claimed_other_server"
                bossTeamStatus.Text="Recompensa já coletada em outro servidor // retornando à farm."
            end
        end
        for _,property in ipairs({"Text","Visible","TextTransparency"}) do
            Core:TrackConnection("BossDamageTeam",label:GetPropertyChangedSignal(property):Connect(changed))
        end
    end
    local bossWarningGui=player:FindFirstChildOfClass("PlayerGui")
    if bossWarningGui then
        for _,label in ipairs(bossWarningGui:GetDescendants()) do observeBossRewardRefusal(label) end
        Core:TrackConnection("BossDamageTeam",bossWarningGui.DescendantAdded:Connect(observeBossRewardRefusal))
    end
    local function bossRewardUnavailable()
        if BossReward.Unavailable then return true end
        if not BossReward.Awaiting or os.clock()-(BossReward.WaitStarted or os.clock())<8 then return false end
        if bossEventMode=="Natal" and os.clock()-(BossReward.WaitStarted or os.clock())>=25 then BossReward.Unavailable=true;BossReward.UnavailableReason="Tempo de coleta esgotado";return true end
        if bossEventMode=="Normal"then
            local eligible=player:GetAttribute(normalBossConfig.CHEST_ELIGIBLE_ATTRIBUTE or"BossChestEligible")
            local pending=player:GetAttribute(normalBossConfig.CHEST_PENDING_ATTRIBUTE or"BossChestPending")
            if eligible==false and pending~=true then
                bossTeamStatus.Text="Boss concluído; o jogo não liberou baú para esta conta. Retornando à farm."
                return true
            end
        end
        return false
    end
    local holdNearBossChest,setNoclip
    local function collectBossChest(shouldAbort)
        if shouldAbort and shouldAbort()then return false end
        bindBossRewardEvents()
        if BossReward.Cancelled or BossReward.Unavailable then return false end
        if BossReward.Claimed then return true end
        -- A previous chest must not interrupt a live fight or become this cycle's reward.
        if not BossReward.Awaiting then return false end
        if (bossEventMode=="Normal"or bossEventMode=="Natal")and normalBossChestClaimed then BossReward.Claimed=true;return true end
        local prompt=getActiveBossChestPrompt()
        if not prompt or not prompt.Parent or not prompt.Enabled then return false end
        local chest=prompt:FindFirstAncestorOfClass("Model")
        if chest and chest:GetAttribute(normalBossConfig.CHEST_EMERGING_ATTRIBUTE or"BossChestEmerging")==true then return false end
        BossReward.Chest=chest
        BossReward.Prompt=prompt
        if not holdNearBossChest()then return false end
        local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart")
        local position=getPromptPosition(prompt)
        local range=tonumber(prompt.MaxActivationDistance)or 40
        if not root or not position or(root.Position-position).Magnitude>range then return false end
        if os.clock()-BossReward.RequestedAt<.8 then return false end
        local cycle=BossReward.Cycle
        BossReward.RequestedAt=os.clock()
        normalBossChestRequestedAt=BossReward.RequestedAt
        root.Anchored=false
        task.wait(.3)
        if(shouldAbort and shouldAbort())or cycle~=BossReward.Cycle or player.Character~=char or not prompt.Parent or not prompt.Enabled then return false end
        pressEChest(math.max(.1,(tonumber(prompt.HoldDuration)or 0)+.1))
        if shouldAbort and shouldAbort()then return false end
        task.wait(.25)
        if BossReward.Unavailable or (shouldAbort and shouldAbort()) then return false end
        if not BossReward.Claimed and fireproximityprompt then pcall(function()fireproximityprompt(prompt)end)end
        return BossReward.Claimed
    end
    local function holdBossTransition()
        local char=player.Character;local hum=char and char:FindFirstChildOfClass("Humanoid");local root=char and char:FindFirstChild("HumanoidRootPart")
        if not root or not hum or hum.Health<=0 then return false end
        root.Anchored=false;hum.PlatformStand=false;hum.AutoRotate=true;hum.Sit=false
        root.AssemblyAngularVelocity=Vector3.zero
        return true
    end
    local function chooseBossChestApproach(center, size, promptPos, currentPos, range)
        -- Circumscribed horizontal radius keeps the player outside even when the
        -- chest is rotated. Only candidates inside the prompt's real range count.
        local radius = math.sqrt(size.X * size.X + size.Z * size.Z) * 0.5 + 3
        local best, bestDistance = nil, math.huge
        for index = 0, 7 do
            local angle = index * math.pi / 4
            local candidate = center + Vector3.new(math.cos(angle) * radius, 2.5, math.sin(angle) * radius)
            if (candidate - promptPos).Magnitude <= range then
                local distance = (candidate - currentPos).Magnitude
                if distance < bestDistance then best, bestDistance = candidate, distance end
            end
        end
        return best
    end
    holdNearBossChest = function()
        if BossReward.Cancelled then return false end
        local prompt=getActiveBossChestPrompt();local promptPos=prompt and getPromptPosition(prompt)
        local char=player.Character;local hum=char and char:FindFirstChildOfClass("Humanoid");local root=char and char:FindFirstChild("HumanoidRootPart")
        if not root or not hum or hum.Health<=0 then return false end
        Core:SetBossInverted("Normal",false)
        setNoclip(false)
        holdBossTransition()
        if not promptPos or not prompt.Enabled then return false end
        local chest=prompt:FindFirstAncestorOfClass("Model")
        local range=tonumber(prompt.MaxActivationDistance)or 40
        local approach=BossReward.Approach
        if not approach or approach.Prompt~=prompt or approach.Character~=char or(root.Position-approach.Position).Magnitude>8 then
            local center,size=promptPos,Vector3.new(8,6,8)
            if chest then local ok,bounds,dimensions=pcall(function()return chest:GetBoundingBox()end);if ok then center,size=bounds.Position,dimensions end end
            if(center-promptPos).Magnitude>range*.5 then center=promptPos end
            -- Reward preview WorldModels can inflate bounds; never teleport outside prompt range.
            size=Vector3.new(math.min(size.X,range),size.Y,math.min(size.Z,range))
            local stand=chooseBossChestApproach(center,size,promptPos,root.Position,range)
            if not stand then stand=promptPos+Vector3.new(math.min(8,range*.4),0,0)end
            local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances=chest and{char,chest}or{char};params.RespectCanCollide=true
            local ground=workspace:Raycast(Vector3.new(stand.X,promptPos.Y+35,stand.Z),Vector3.new(0,-250,0),params)
            if not ground or ground.Material==Enum.Material.Water or ground.Normal.Y<.5 then
                bossTeamStatus.Text="Aguardando uma posição firme ao lado do baú.";return false
            end
            stand=Vector3.new(stand.X,ground.Position.Y+hum.HipHeight+root.Size.Y*.5+.1,stand.Z)
            if(stand-promptPos).Magnitude>range then return false end
            approach={Prompt=prompt,Character=char,Position=stand};BossReward.Approach=approach
            if hum:GetState()==Enum.HumanoidStateType.Physics or hum:GetState()==Enum.HumanoidStateType.PlatformStanding then hum:ChangeState(Enum.HumanoidStateType.GettingUp)end
            root.CFrame=CFrame.lookAt(stand,Vector3.new(promptPos.X,stand.Y,promptPos.Z))
            root.AssemblyLinearVelocity=Vector3.zero
        end
        -- Leave physics unanchored so the server receives the settled character position.
        root.AssemblyAngularVelocity=Vector3.zero
        bossTeamStatus.Text="Ao lado do baú // aguardando confirmação da recompensa."
        return true
    end
    local function releaseBossChestHold()
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            root.Anchored = false
        end
    end
    local function getNormalBossTargetPosition()
        local events = workspace:FindFirstChild("Events")
        if not events then return nil end
        local bossArena = events:FindFirstChild("BossArena")
        if not bossArena then return nil end
        local targetBosses = {"Boss1", "Boss2", "Boss3", "Boss4", "Boss5", "Boss6", "BossAdmin", "BossRainbow"}
        local sawNamedBoss = false
        for _, bossName in ipairs(targetBosses) do
            local bossObj = bossArena:FindFirstChild(bossName)
            if bossObj then
                sawNamedBoss = true
                if isBossAllowedBySelection(bossName) then
                    if bossObj:IsA("Model") then
                        local humanoid = bossObj:FindFirstChildOfClass("Humanoid")
                        local health=tonumber(bossObj:GetAttribute("Health"))
                        if (health==nil or health>0)and bossObj:GetAttribute("BossEmerging")~=true and(not humanoid or humanoid.Health>0)then
                            local part = bossObj.PrimaryPart or bossObj:FindFirstChild("HumanoidRootPart") or bossObj:FindFirstChild("Head") or bossObj:FindFirstChildOfClass("BasePart")
                            if part then
                                return part.Position, bossObj
                            end
                        end
                    elseif bossObj:IsA("BasePart") then
                        local parentHumanoid = bossObj.Parent and bossObj.Parent:FindFirstChildOfClass("Humanoid")
                        if not parentHumanoid or parentHumanoid.Health > 0 then return bossObj.Position, bossObj end
                    end
                end
            end
        end
        return nil
    end

    local function getBossTargetInstancePosition(target)
        if not target or not target.Parent then return nil end
        local model=target:IsA("Model")and target or target:FindFirstAncestorOfClass("Model")
        local health=tonumber(target:GetAttribute("Health"));if health==nil and model then health=tonumber(model:GetAttribute("Health"))end
        if (health and health<=0)or target:GetAttribute("BossEmerging")==true or(model and model:GetAttribute("BossEmerging")==true)then return nil end
        local humanoid=(target:IsA("Model")and target:FindFirstChildOfClass("Humanoid"))or(model and model:FindFirstChildOfClass("Humanoid"))
        if humanoid and humanoid.Health<=0 then return nil end
        local part
        if target:IsA("BasePart")then part=target elseif target:IsA("Model")then
            part=target.PrimaryPart or target:FindFirstChild("RootPart")or target:FindFirstChild("HumanoidRootPart")
                or target:FindFirstChild("Head")or target:FindFirstChildWhichIsA("BasePart",true)
        end
        if part then return part.Position,target end
        return nil
    end
    local BOSS_ID_BY_NAME={["Cookie Crusher"]="CookieCrusher",["Frostfang Yeti"]="FrostfangYeti",["Peppermint Commander"]="PeppermintCommander",["Krampus Warlord"]="KrampusWarlord"}
    local function bossKeyReason(key)
        local def=CHRISTMAS_BOSSES_BY_KEY[key]
        if not def then return tostring(key)..": sem configuração" end
        local found,alive=false,false
        for _,m in ipairs(workspace:GetChildren())do
            if m.Name==def.name and m:IsA("Model") then
                found=true
                local hp=m:GetAttribute("Health")
                if hp==nil or hp>0 then alive=true end
            end
        end
        if alive then return def.name..": vivo, mas fora da fila" end
        if found then return def.name..": morto" end
        return def.name..": não spawnado"
    end
    local BOSS_STREAM_POS={Cookie=Vector3.new(-19067.9,151.7,-17878.9),Frostfang=Vector3.new(-20907,210.5,-17721.8),Peppermint=Vector3.new(-19231.5,280.1,-17439.9),Krampus=Vector3.new(-20827.8,350.9,-17171.9)}
    local function getBossTargetPositionForKey(key)
        local def=CHRISTMAS_BOSSES_BY_KEY[key]
        if def then local target=nil;local wantId=BOSS_ID_BY_NAME[def.name];for _,m in ipairs(workspace:GetChildren())do if m.Name==def.name and m:IsA("Model")then local id=m:GetAttribute("BossId");local idOk=(wantId==nil) or id==nil or id==wantId;local hp=m:GetAttribute("Health");if idOk and(hp==nil or hp>0)then target=m;break end end end;if target then BOSS_STREAM_POS[key]=target:GetPivot().Position;return getBossTargetInstancePosition(target)end;if bossEventMode=="Natal" then local sp=BOSS_STREAM_POS[key];if sp then task.spawn(function()pcall(function()player:RequestStreamAroundAsync(sp)end)end)end end;return nil end
        local events=workspace:FindFirstChild("Events");local arena=events and events:FindFirstChild("BossArena")
        local target=arena and arena:FindFirstChild(key);if target then local hp=target:GetAttribute("Health");if hp~=nil and hp<=0 then return nil end;return getBossTargetInstancePosition(target)end
        return nil
    end
    local function getQueuedBossTargetPosition()
        local keys={}
        if bossEventMode=="Natal"then for _,key in ipairs(NATAL_BOSS_SELECTION_KEYS)do if NatalBossSelection[key]then table.insert(keys,1,key)end end
        else for _,key in ipairs(NORMAL_BOSS_SELECTION_KEYS)do if BossSelection[key]then table.insert(keys,key)end end end
        local signature=bossEventMode..":"..table.concat(keys,"|")
        if bossSequence.Signature~=signature then bossSequence.Mode=bossEventMode;bossSequence.Signature=signature;bossSequence.Keys=keys;bossSequence.Index=1;bossSequence.Candidate=nil end
        if #bossSequence.Keys==0 then return nil end
        local candidate=bossSequence.Candidate
        if candidate then
            local position,target=getBossTargetPositionForKey(candidate.Key)
            if target==candidate.Target and position then return position,target end
            bossSequence.Candidate=nil
        end
        for i=1,#bossSequence.Keys do
            local key=bossSequence.Keys[i]
            local position,target=getBossTargetPositionForKey(key)
            if position and target then bossSequence.Index=i;bossSequence.Candidate={Key=key,Index=i,Target=target};return position,target end
        end
        return nil
    end

    Farms.ReadNormalBossTarget = getNormalBossTargetPosition
    local function getBossTargetPosition()
        return getNormalBossTargetPosition()
    end
    local bossCollisionStates = setmetatable({}, {__mode = "k"})
    setNoclip=function(_)
        -- Boss combat never disables collisions. Clear any legacy collision override.
        if noclipConnection then noclipConnection:Disconnect();noclipConnection=nil end
        for part,original in pairs(bossCollisionStates)do
            if part.Parent then part.CanCollide=original end
            bossCollisionStates[part]=nil
        end
    end
    local damageCharacterConnection = nil
    local damageCount = 0
    local function disconnectBossDamageChecks()
        Core:StopWorker("Farms.BossDamage")
        if damageCharacterConnection then
            damageCharacterConnection:Disconnect()
            damageCharacterConnection = nil
        end
    end
    local function bindBossDamageCheck()
         
         
        Core:ResetBossAltitude("Normal", true)
    end
    local function jumpBeforeFarmReturn()
        if Core.BossEventMode=="Natal" then return end
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 then return false end
        hum.Sit = false
        hum.Jump = true
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end)
        local v = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, 28), v.Z)
        task.wait(0.18)
        return true
    end
    local bossCycleInArena = false
    local bossReturnDeadline = nil
    local bossChestCollected = false
    local bossFarmPauseSnapshot = nil

    getBossTargetForFarm = function()
        if Core.HarvestBossBusy then
            local target=Core.HarvestBossTarget
            if target and target.Parent and (tonumber(target:GetAttribute("Health"))or 0)>0 and target:GetAttribute("BossEmerging")~=true then
                local part=target:FindFirstChild("Boss")or target.PrimaryPart or target:FindFirstChild("HumanoidRootPart")
                if part then return part.Position,target end
            end
            return nil
        end
        if bossCycleInArena then
            if BossReward.Target then return getBossTargetInstancePosition(BossReward.Target) end
            return nil
        end
        return getQueuedBossTargetPosition()
    end
    BossAutoEnabled = function() return autoFarmActive and (bossEventMode=="Normal"or bossEventMode=="Natal") end
    BossPriorityNow = function()
        if not autoFarmActive then return false end
        if bossReturnDeadline or Core.BossReturnPending then return true, "returning" end
        local position, boss = getBossTargetForFarm()
        if position and boss and boss.Parent then
            local health = tonumber(boss:GetAttribute("Health"))
            local humanoid = boss:FindFirstChildOfClass("Humanoid")
            if not humanoid and boss:IsA("BasePart") then
                humanoid = boss.Parent:FindFirstChildOfClass("Humanoid")
            end
            if (health and health > 0) or (health == nil and humanoid and humanoid.Health > 0) then
                return true, "live"
            end
        end
        if Core.BossFarmPaused then return true, "returning" end
        return false
    end
    local function resetBossCycleState()
        Core:SetBossInverted("Normal", false)
        bossCycleInArena = false
        bossReturnDeadline = nil
        bossChestCollected = false
        releaseBossChestHold()
    end
    local function pauseAllFarmsForBoss()
        if Core.BossEventMode=="Natal" then return end
        Core.BossFarmPaused=true
        if bossFarmPauseSnapshot then return end
        pcall(CaptureBossReturnContext)
        bossFarmPauseSnapshot = {
            nativeAutoLift=player:GetAttribute("AutoLiftEnabled"),nativeAutoRebirth=player:GetAttribute("AutoRebirthEnabled"),
            target = targetRebirthActive,
            custom = customRebirthActive,
            autoReps = autoRepsActive,
            unified = autoUnifiedFarmActive,
            overlord = overlordRebirthActive,
            farmOp = farmOpActive,
            mainStrengthOp = mainStrengthOpActive,
            travar = travarLocalActive,
        }
        player:SetAttribute("AutoLiftEnabled",false);player:SetAttribute("AutoRebirthEnabled",false)
        for _, workerName in ipairs({
            "Farms.TargetRebirth",
            "Farms.CustomRebirth",
            "Farms.AutoReps",
            "Farms.AutoUnified",
            "Farms.TrainingWatchdog",
            "Farms.Overlord",
            "Farms.FarmOp",
            "Farms.MainStrengthOp",
        }) do
            Core:StopWorker(workerName)
        end
        if lockConnection then
            lockConnection:Disconnect()
            lockConnection = nil
        end
         
    end
    local function resumeAllFarmsAfterBoss()
        Core.BossFarmPaused=false
        local snapshot = bossFarmPauseSnapshot
        bossFarmPauseSnapshot = nil
        if not snapshot then return end
        player:SetAttribute("AutoLiftEnabled",snapshot.nativeAutoLift);player:SetAttribute("AutoRebirthEnabled",snapshot.nativeAutoRebirth)
        if FarmQuestPaused then return end
        if snapshot.target and targetRebirthActive and startTargetRebirthWorker then
            startTargetRebirthWorker()
        end
        if snapshot.custom and customRebirthActive and startCustomRebirthWorker then
            startCustomRebirthWorker()
        end
        if snapshot.autoReps and autoRepsActive and startAutoRepsWorker then
            startAutoRepsWorker()
        end
        if snapshot.unified and autoUnifiedFarmActive and startUnifiedFarmWorker then
            startUnifiedFarmWorker()
        end
        if snapshot.overlord and overlordRebirthActive and startOverlordWorker then
            startOverlordWorker()
        end
        if snapshot.farmOp and farmOpActive and startFarmOp then
            startFarmOp()
        end
        if snapshot.mainStrengthOp and mainStrengthOpActive and startMainStrengthOp then
            startMainStrengthOp()
        end
        if snapshot.travar and travarLocalActive then
            local char = player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            lockedCFrame = root and root.CFrame or lockedCFrame
            if lockConnection then
                lockConnection:Disconnect()
            end
            lockConnection = RunService.RenderStepped:Connect(function()
                if not travarLocalActive or not Core:IsAlive() then
                    if lockConnection then
                        lockConnection:Disconnect()
                        lockConnection = nil
                    end
                    return
                end
                local c = player.Character
                local r = c and c:FindFirstChild("HumanoidRootPart")
                if r and lockedCFrame then
                    if not Core.MasteryRunning then r.CFrame = lockedCFrame end
                    r.AssemblyLinearVelocity = Vector3.zero
                    r.AssemblyAngularVelocity = Vector3.zero
                end
            end)
        end
        refreshTrainingWatchdog()
         
    end

    local function finishNatalCorridorTest(message, generation)
        if generation and generation ~= natalCorridorTestGeneration then return end
        natalCorridorTestActive = false
        updateNatalCorridorTestButton()
        if natalCorridorSavedCharacter and natalCorridorSavedCFrame and player.Character == natalCorridorSavedCharacter then
            local root = natalCorridorSavedCharacter:FindFirstChild("HumanoidRootPart")
            if root then
                root.CFrame = natalCorridorSavedCFrame
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end
        end
        natalCorridorSavedCharacter, natalCorridorSavedCFrame = nil, nil
        if natalCorridorCapturedFarm then
            natalCorridorCapturedFarm = false
            resumeAllFarmsAfterBoss()
        end
        if message then natalCorridorTestStatus.Text = message end
    end

    local function toggleNatalCorridorTest()
        if natalCorridorTestActive then
            natalCorridorTestGeneration += 1
            natalCorridorTestActive = false
            Core:StopWorker("Farms.NatalCorridorTest")
            finishNatalCorridorTest("Auto Boss Corredor de teste parado.", natalCorridorTestGeneration)
            return
        end
        if autoFarmActive or bossFarmPauseSnapshot or Core.BossFarmPaused or Core.HarvestBossBusy then
            natalCorridorTestStatus.Text = "Desative o Auto Boss atual e aguarde a restauração da farm para iniciar o teste."
            return
        end
        natalCorridorTestGeneration += 1
        local generation = natalCorridorTestGeneration
        natalCorridorTestActive = true
        natalCorridorCapturedFarm = false
        natalCorridorSavedCharacter, natalCorridorSavedCFrame = nil, nil
        updateNatalCorridorTestButton()
        natalCorridorTestStatus.Text = "Aguardando o Gilded Gingerbread Wanderer aparecer."
        local started = Core:StartWorker("Farms.NatalCorridorTest", function(isAlive)
            local leftHand = true
            local sawTarget = false
            local finishMessage = "Auto Boss Corredor de teste parado."
            while isAlive() and natalCorridorTestActive and natalCorridorTestGeneration == generation do
                if autoFarmActive or Core.HarvestBossBusy then
                    finishMessage = "Teste encerrado: outro Auto Boss assumiu o controle."
                    break
                end
                local target = workspace:FindFirstChild("Gilded Gingerbread Wanderer")
                local hitsLeft = target and tonumber(target:GetAttribute("GingerbreadHitsLeft"))
                if not target or hitsLeft == nil then
                    if sawTarget then
                        finishMessage = "O Wanderer saiu do corredor; teste encerrado."
                        break
                    end
                    natalCorridorTestStatus.Text = "Aguardando o Gilded Gingerbread Wanderer aparecer."
                    task.wait(0.5)
                elseif hitsLeft <= 0 then
                    finishMessage = "Wanderer atingido 20/20 vezes; teste concluído."
                    break
                else
                    sawTarget = true
                    local character = player.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    local root = character and character:FindFirstChild("HumanoidRootPart")
                    if not humanoid or humanoid.Health <= 0 or not root then
                        natalCorridorTestStatus.Text = "Aguardando o personagem ficar pronto."
                    else
                        if not natalCorridorCapturedFarm then
                            if bossFarmPauseSnapshot or Core.BossFarmPaused then
                                finishMessage = "Teste encerrado: outra rotina já pausou a farm."
                                break
                            end
                            natalCorridorSavedCharacter, natalCorridorSavedCFrame = character, root.CFrame
                            pauseAllFarmsForBoss()
                            natalCorridorCapturedFarm = true
                        elseif character ~= natalCorridorSavedCharacter then
                            natalCorridorSavedCharacter, natalCorridorSavedCFrame = character, root.CFrame
                        end

                        local targetPart = target:FindFirstChild("RootPart") or target.PrimaryPart
                            or target:FindFirstChild("HumanoidRootPart") or target:FindFirstChild("BossDamageHitbox")
                        if targetPart and targetPart:IsA("BasePart") then
                            local targetPosition = targetPart.Position
                            local attackPosition = targetPosition + Vector3.new(0, 8, 14)
                            root.CFrame = CFrame.lookAt(attackPosition, targetPosition)
                            root.AssemblyLinearVelocity = Vector3.zero
                            root.AssemblyAngularVelocity = Vector3.zero
                            local punch = equipPunch()
                            if punch then pcall(function() punch:Activate() end) end
                            local event = getMuscleEvent()
                            if event then
                                pcall(function() event:FireServer("punch", leftHand and "leftHand" or "rightHand") end)
                                leftHand = not leftHand
                            end
                            local currentHitsLeft = tonumber(target:GetAttribute("GingerbreadHitsLeft")) or hitsLeft
                            local hitsRegistered = math.clamp(20 - currentHitsLeft, 0, 20)
                            natalCorridorTestStatus.Text = string.format("Gilded Gingerbread Wanderer // golpes registrados: %d / 20", hitsRegistered)
                        else
                            natalCorridorTestStatus.Text = "Aguardando o ponto de ataque do Wanderer."
                        end
                    end
                    task.wait(0.12)
                end
            end
            finishNatalCorridorTest(finishMessage, generation)
        end)
        if not started then
            finishNatalCorridorTest("Não foi possível iniciar o worker do teste.", generation)
        end
    end

    Core:AddCleanup("NatalCorridorTest", function()
        if natalCorridorTestActive then
            natalCorridorTestGeneration += 1
            natalCorridorTestActive = false
            Core:StopWorker("Farms.NatalCorridorTest")
            finishNatalCorridorTest("Teste do corredor encerrado ao descarregar o script.", natalCorridorTestGeneration)
        end
    end)

    local function startBossFarmRuntime()
        bossRuntimeEpoch+=1;local runtimeEpoch=bossRuntimeEpoch
        Core:StopWorker("Farms.BossPosition");Core:StopWorker("Farms.BossAttack");resetBossCycleState()
        Core:StartWorker("Farms.BossPosition",function(isAlive)
            local function stopped()return not isAlive()or not autoFarmActive or FarmQuestPaused or runtimeEpoch~=bossRuntimeEpoch end
            local lastBossSeen,lastBossObject=false,nil
            while not stopped()do
                if not bossCycleInArena and(Core.MasteryTravelling or Core.MasteryReturning)then task.wait(.2);continue end
                if not bossCycleInArena and not bossReturnDeadline then
                    local prompt=getActiveBossChestPrompt();local pendingValue=player:GetAttribute(normalBossConfig.CHEST_PENDING_ATTRIBUTE or "BossChestPending")
                    if prompt and bossEventMode=="Normal"and pendingValue==true and not refusedBossChestPrompts[prompt]then
                        pauseAllFarmsForBoss();beginBossRewardCycle(nil,bossEventMode);BossReward.Prompt=prompt
                        bossCycleInArena=true;BossReward.Awaiting=true;BossReward.WaitStarted=os.clock();bossReturnDeadline=os.clock()+45
                    end
                end
                if not getBossTargetForFarm()then Core:SetBossInverted("Normal",false)end
                if collectBossChest(stopped)then bossChestCollected=true end
                if stopped()then return end
                local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart");local hum=char and char:FindFirstChildOfClass("Humanoid")
                if root and hum and hum.Health>0 then
                    local targetPos,target=getBossTargetForFarm()
                    if bossReturnDeadline then
                        Core:SetBossInverted("Normal",false);BossDamageHudState.BossAlive=false;holdNearBossChest()
                        if collectBossChest(stopped)then bossChestCollected=true end
                        if stopped()then return end
                        if DamageTeam.Enabled and bossEventMode=="Normal"and not normalBossChestClaimed and getActiveBossChestPrompt()then
                            local chest=getActiveBossChestPrompt();if not chest:GetAttribute("ArasakaTeamWaitStarted")then chest:SetAttribute("ArasakaTeamWaitStarted",os.clock())end
                            if os.clock()-chest:GetAttribute("ArasakaTeamWaitStarted")<30 then bossReturnDeadline=math.max(bossReturnDeadline,os.clock()+1)end
                        end
                        local finished=bossChestCollected or bossRewardUnavailable()
                        if finished then
                            if stopped()then return end
                            local previousPrompt=BossReward.Prompt
                            if previousPrompt and(bossEventMode=="Normal"or bossEventMode=="Natal")then refusedBossChestPrompts[previousPrompt]=true end
                            Core.LastBossCycle={Target=BossReward.Target,Mode=BossReward.Mode,Claimed=bossChestCollected,
                                UnavailableReason=BossReward.UnavailableReason,Returned=true,FinishedAt=os.clock(),Cycle=BossReward.Cycle}
                            releaseBossChestHold()
                            if bossEventMode=="Natal" then resetBossSelectionSequence() end
                            local nextPos,nextTarget=getQueuedBossTargetPosition()
                            if nextPos and nextTarget then
                                resetBossCycleState();bossTeamStatus.Text="Baú coletado // próximo boss: "..nextTarget.Name
                            elseif bossSequence.Index<=#bossSequence.Keys then
                                local key=bossSequence.Keys[bossSequence.Index];local def=CHRISTMAS_BOSSES_BY_KEY[key]
                                resetBossCycleState();bossTeamStatus.Text="Baú coletado // aguardando próximo boss: "..(def and def.name or key)
                            else
                                holdBossTransition();setNoclip(false)
                                local restored=restoreBossFarm(function()return stopped()end)
                                if not restored then bossReturnDeadline=os.clock()+2;task.wait(.5);continue end
                                if stopped()then return end
                                resetBossCycleState();resetBossSelectionSequence();resumeAllFarmsAfterBoss();DamageTeam.VerifyTraining()
                            end
                            lastBossSeen,lastBossObject=false,nil
                        elseif os.clock()>=bossReturnDeadline then
                            bossReturnDeadline=os.clock()+15;BossReward.Awaiting=true
                            bossTeamStatus.Text="Aguardando a coleta do baú de "..tostring(BossReward.Target and BossReward.Target.Name or "boss").."."
                        end
                    elseif targetPos then
                        BossDamageHudState.BossAlive=true;BossDamageHudState.Mode=bossEventMode;BossDamageHudState.Target=target
                        if lastBossObject~=target then Core:SetBossInverted("Normal",false)end
                        lastBossObject=target;lastBossSeen=true
                        if not bossCycleInArena then bossCycleInArena=true;bossChestCollected=false;pauseAllFarmsForBoss();beginBossRewardCycle(target,bossEventMode)end
                        if not DamageTeam.Ready then
                            if not DamageTeam.Prepare(stopped)then if stopped()then return end;task.wait(.5);continue end
                            jumpBeforeFarmReturn();if stopped()then return end
                        end
                        releaseBossChestHold();setNoclip(true)
                        local initialHeight,minimumHeight=45,nil
                        if isChristmasBossTarget(target)then
                            local part=target.PrimaryPart or target:FindFirstChild("RootPart")or target:FindFirstChild("HumanoidRootPart")or target:FindFirstChild("Head")
                            local ok,bounds,size=pcall(function()return target:GetBoundingBox()end);initialHeight=125
                            if ok and bounds and size then local rootY=part and part.Position.Y or targetPos.Y;initialHeight=math.max(125,math.ceil(bounds.Position.Y+size.Y/2-rootY-11))end
                            minimumHeight=initialHeight
                        end
                        currentOffsetY=Core:UpdateBossAltitude("Normal",hum,target,initialHeight,minimumHeight)
                        root.CFrame=CFrame.new(targetPos+Vector3.new(0,currentOffsetY,0));Core:SetBossInverted("Normal",true)
                        root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
                    elseif bossCycleInArena then
                        lastBossSeen=false
                        local pending=player:GetAttribute(normalBossConfig.CHEST_PENDING_ATTRIBUTE or "BossChestPending")==true
                        local chestPrompt=(bossEventMode=="Normal"or bossEventMode=="Natal")and getActiveBossChestPrompt()
                        local seasonal=isChristmasBossTarget(BossReward.Target)
                        bossReturnDeadline=os.clock()+((pending or chestPrompt or seasonal)and 45 or 6)
                        BossReward.Awaiting=true;BossReward.WaitStarted=os.clock();holdNearBossChest()
                        if collectBossChest(stopped)then bossChestCollected=true end
                    else BossDamageHudState.BossAlive=false;setNoclip(false)end
                end
                if not hum or hum.Health<=0 then Core:SetBossInverted("Normal",false)end
                RunService.Heartbeat:Wait()
            end
            if runtimeEpoch~=bossRuntimeEpoch or not isAlive()then return end
            Core:SetBossInverted("Normal",false);BossDamageHudState.BossAlive=false;releaseBossChestHold();setNoclip(false);resumeAllFarmsAfterBoss()
        end)
        Core:StartWorker("Farms.BossAttack",function(isAlive)
            local left=true
            while isAlive()and autoFarmActive and not FarmQuestPaused do
                if bossCycleInArena and not bossReturnDeadline and DamageTeam.Ready then
                    local targetPos=getBossTargetForFarm()
                    if targetPos then
                        local char=player.Character;local hum=char and char:FindFirstChildOfClass("Humanoid")
                        if hum and hum.Health>0 then
                            local tool=equipPunch();if tool then pcall(function()tool:Activate()end)end
                            local event=getMuscleEvent();if event then pcall(function()event:FireServer("punch",left and "leftHand"or"rightHand")end);left=not left end
                            queueBossWeight(function()return isAlive()and autoFarmActive and not FarmQuestPaused and bossCycleInArena and not bossReturnDeadline and getBossTargetForFarm()~=nil end)
                        end
                    end
                end
                task.wait(.1)
            end
        end)
        if not Core:IsWorkerRunning("Farms.BossSupervisor")then
            Core:StartWorker("Farms.BossSupervisor",function(isAlive)
                while isAlive()and autoFarmActive do task.wait(.5);if not isAlive()or not autoFarmActive then break end
                    if not FarmQuestPaused and(not Core:IsWorkerRunning("Farms.BossPosition")or not Core:IsWorkerRunning("Farms.BossAttack"))then startBossFarmRuntime()end
                end
            end)
        end
    end

    local function refreshBossConfigButtonText()
        local normalCount,natalCount=0,0
        for _,key in ipairs(NORMAL_BOSS_SELECTION_KEYS)do if BossSelection[key]then normalCount+=1 end end
        for _,key in ipairs(NATAL_BOSS_SELECTION_KEYS)do if NatalBossSelection[key]then natalCount+=1 end end
        btnBossConfig.Text=normalCount==#NORMAL_BOSS_SELECTION_KEYS and "CONFIGURAR BOSSES ⚙️ // TODOS"
            or string.format("CONFIGURAR BOSSES ⚙️ // %d/%d",normalCount,#NORMAL_BOSS_SELECTION_KEYS)
        btnNatalBossConfig.Text=string.format("ESCOLHER BOSS NATAL ⚙️ // %d/%d",natalCount,#NATAL_BOSS_SELECTION_KEYS)
    end
    local function openBossSelectionMenu(natalOnly)
        local old=targetGui:FindFirstChild("ArasakaBossSelection_Gui");if old then old:Destroy()end
        local gui=Instance.new("ScreenGui",targetGui);gui.AutoLocalize=false;gui.Name="ArasakaBossSelection_Gui";gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.DisplayOrder=7000
        local shade=Instance.new("TextButton",gui);shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.30;shade.BorderSizePixel=0;shade.Text="";shade.AutoButtonColor=false
        local panel=Instance.new("Frame",gui);panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.Size=UDim2.new(0,430,0,natalOnly and 395 or 438);panel.BackgroundColor3=Color3.fromRGB(7,7,7);panel.BorderSizePixel=0
        Instance.new("UICorner",panel).CornerRadius=UDim.new(0,5);local ps=Instance.new("UIStroke",panel);ps.Color=Color3.fromRGB(150,25,25);ps.Thickness=1
        if UserInputService.TouchEnabled then local scale=Instance.new("UIScale",panel);local cam=workspace.CurrentCamera;local vx=cam and cam.ViewportSize.X or 1280;local vy=cam and cam.ViewportSize.Y or 720;scale.Scale=math.clamp(math.min(vx/850,vy/620),.72,1)end
        local top=Instance.new("Frame",panel);top.Size=UDim2.new(1,0,0,3);top.BackgroundColor3=Color3.fromRGB(236,64,88);top.BorderSizePixel=0
        local logo=Instance.new("ImageLabel",panel);logo.Size=UDim2.new(0,32,0,32);logo.Position=UDim2.new(0,15,0,14);logo.BackgroundTransparency=1;logo.Image="rbxassetid://132397224962668";logo.ScaleType=Enum.ScaleType.Fit
        local title=Instance.new("TextLabel",panel);title.Size=UDim2.new(1,-105,0,24);title.Position=UDim2.new(0,56,0,10);title.BackgroundTransparency=1
        title.Text=natalOnly and "ARASAKA // SELEÇÃO DE BOSSES NATAL"or"ARASAKA // SELEÇÃO DE BOSSES";title.TextColor3=Color3.fromRGB(244,247,252);title.Font=Enum.Font.GothamBlack;title.TextSize=13;title.TextXAlignment=Enum.TextXAlignment.Left
        local sub=Instance.new("TextLabel",panel);sub.Size=UDim2.new(1,-105,0,17);sub.Position=UDim2.new(0,56,0,33);sub.BackgroundTransparency=1
        sub.Text=natalOnly and "ESCOLHA ENTRE OS BOSSES NATALINOS T1–T5"or"ESCOLHA APENAS OS BOSSES NORMAIS 1–6";sub.TextColor3=Color3.fromRGB(145,40,40);sub.Font=Enum.Font.Code;sub.TextSize=8;sub.TextXAlignment=Enum.TextXAlignment.Left
        local close=Instance.new("TextButton",panel);close.Size=UDim2.new(0,30,0,30);close.Position=UDim2.new(1,-42,0,12);close.BackgroundColor3=Color3.fromRGB(22,12,12);close.BorderSizePixel=0;close.Text="×";close.TextColor3=Color3.fromRGB(220,60,60);close.Font=Enum.Font.GothamBold;close.TextSize=18;Instance.new("UICorner",close).CornerRadius=UDim.new(0,4)
        local separator=Instance.new("Frame",panel);separator.Size=UDim2.new(1,-28,0,1);separator.Position=UDim2.new(0,14,0,59);separator.BackgroundColor3=Color3.fromRGB(42,42,42);separator.BorderSizePixel=0
        local list=Instance.new("ScrollingFrame",panel);list.Position=UDim2.new(0,14,0,70);list.Size=UDim2.new(1,-28,0,natalOnly and 230 or 276);list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ScrollBarThickness=4;list.ScrollBarImageColor3=Color3.fromRGB(150,25,25);list.ScrollingDirection=Enum.ScrollingDirection.Y
        local layout=Instance.new("UIListLayout",list);layout.Padding=UDim.new(0,5);layout.SortOrder=Enum.SortOrder.LayoutOrder
        local selection=natalOnly and NatalBossSelection or BossSelection;local rows={}
        if natalOnly then for _,def in ipairs(CHRISTMAS_BOSSES)do table.insert(rows,{key=def.key,label="NATAL T"..tostring(def.tier),internal=def.name})end
        else rows={{key="Boss1",label="COMUM",internal="Boss1"},{key="Boss2",label="RARO",internal="Boss2"},{key="Boss3",label="ÉPICO",internal="Boss3"},{key="Boss4",label="LENDÁRIO",internal="Boss4"},{key="Boss5",label="MÍSTICO",internal="Boss5"},{key="Boss6",label="BOSS 6",internal="Boss6"}}end
        list.CanvasSize=UDim2.new(0,0,0,#rows*46);local rowButtons={}
        local function repaint(row,button,status)local enabled=selection[row.key]==true;button.BackgroundColor3=enabled and Color3.fromRGB(28,85,28)or Color3.fromRGB(14,14,14);status.Text=enabled and "ATIVO  ✓"or"IGNORAR  ×";status.TextColor3=enabled and Color3.fromRGB(125,255,125)or Color3.fromRGB(220,75,75)end
        for i,row in ipairs(rows)do
            local b=Instance.new("TextButton",list);b.LayoutOrder=i;b.Size=UDim2.new(1,0,0,41);b.BackgroundColor3=Color3.fromRGB(14,14,14);b.BorderSizePixel=0;b.Text="";b.AutoButtonColor=false;Instance.new("UICorner",b).CornerRadius=UDim.new(0,3)
            local stroke=Instance.new("UIStroke",b);stroke.Color=Color3.fromRGB(48,48,48);stroke.Thickness=1
            local name=Instance.new("TextLabel",b);name.Size=UDim2.new(.58,0,1,0);name.Position=UDim2.new(0,12,0,0);name.BackgroundTransparency=1;name.Text=row.label.."  //  "..row.internal;name.TextColor3=Color3.fromRGB(244,247,252);name.Font=Enum.Font.GothamBold;name.TextSize=11;name.TextXAlignment=Enum.TextXAlignment.Left
            local status=Instance.new("TextLabel",b);status.Size=UDim2.new(.35,-12,1,0);status.Position=UDim2.new(.65,0,0,0);status.BackgroundTransparency=1;status.Font=Enum.Font.Code;status.TextSize=11;status.TextXAlignment=Enum.TextXAlignment.Right
            rowButtons[row.key]={row=row,button=b,status=status};repaint(row,b,status)
            b.Activated:Connect(function()playClickSound();selection[row.key]=not selection[row.key];repaint(row,b,status);refreshBossConfigButtonText()end)
        end
        local all=Instance.new("TextButton",panel);all.Size=UDim2.new(.5,-21,0,34);all.Position=UDim2.new(0,14,1,-48);all.BackgroundColor3=Color3.fromRGB(130,24,24);all.BorderSizePixel=0;all.Text="SELECIONAR TODOS";all.TextColor3=Color3.new(1,1,1);all.Font=Enum.Font.GothamBold;all.TextSize=10;Instance.new("UICorner",all).CornerRadius=UDim.new(0,4)
        local clear=Instance.new("TextButton",panel);clear.Size=UDim2.new(.5,-21,0,34);clear.Position=UDim2.new(.5,7,1,-48);clear.BackgroundColor3=Color3.fromRGB(21,21,21);clear.BorderSizePixel=0;clear.Text="LIMPAR SELEÇÃO";clear.TextColor3=Color3.fromRGB(220,220,220);clear.Font=Enum.Font.GothamBold;clear.TextSize=10;Instance.new("UICorner",clear).CornerRadius=UDim.new(0,4)
        local function repaintAll()for _,data in pairs(rowButtons)do repaint(data.row,data.button,data.status)end;refreshBossConfigButtonText()end
        all.Activated:Connect(function()playClickSound();for _,row in ipairs(rows)do selection[row.key]=true end;repaintAll()end)
        clear.Activated:Connect(function()playClickSound();for _,row in ipairs(rows)do selection[row.key]=false end;repaintAll()end)
        local function closeMenu()if gui then gui:Destroy()end end;close.Activated:Connect(closeMenu);shade.Activated:Connect(closeMenu)
    end
    btnBossConfig.Activated:Connect(function()playClickSound();openBossSelectionMenu(false)end)
    btnNatalBossConfig.Activated:Connect(function()playClickSound();openBossSelectionMenu(true)end)
    refreshBossConfigButtonText()
    local function setBossFarmEnabled(enabled, mode)
        if enabled and Core.BossReturnPending then bossTeamStatus.Text="Aguardando restaurar o time e treino anteriores.";return false end
        DamageTeam.Enabled=true
        autoFarmActive = enabled
        if enabled then bossEventMode = mode else bossRuntimeEpoch += 1;resetBossSelectionSequence() end
        Core.BossEventMode = bossEventMode
        if not enabled then
            btnFarm.Text = "AUTO FARM BOSS: OFF 🔴"
            btnFarm.BackgroundColor3 = Color3.fromRGB(180,30,30)
        end
        BossDamageHudState.AutoBossEnabled = autoFarmActive
        updateNatalBossButton()
        if autoFarmActive then
            currentOffsetY = 45
            damageCount = 0
            disconnectBossDamageChecks()
            bindBossDamageCheck()
            damageCharacterConnection = player.CharacterAdded:Connect(function()
                if autoFarmActive then
                    task.wait(0.5)
                    bindBossDamageCheck()
                end
            end)
            btnFarm.Text = bossEventMode == "Normal" and "AUTO FARM BOSS: ON 🟢" or "AUTO FARM BOSS: OFF 🔴"
            btnFarm.BackgroundColor3 = bossEventMode == "Normal" and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
            startBossFarmRuntime()
        else
            BossDamageHudState.BossAlive = false
            disconnectBossDamageChecks()
            Core:StopWorker("Farms.BossSupervisor")
            Core:StopWorker("Farms.BossPosition")
            Core:StopWorker("Farms.BossAttack")
            setNoclip(false)
            if bossCycleInArena or bossReturnDeadline then
                pcall(jumpBeforeFarmReturn)
                local ok,restored=pcall(restoreBossFarm,function()return not Core:IsAlive()end)
                if not ok or not restored then
                    Core.BossReturnPending=true
                    Core:StartWorker("Farms.BossReturnRecovery",function(alive)
                        local attempts=0
                        while alive()and Core.BossReturnPending do
                            local success,result=pcall(restoreBossFarm,function()return not alive()end)
                            if success and result then
                                Core.BossReturnPending=false;resetBossCycleState();resumeAllFarmsAfterBoss();DamageTeam.VerifyTraining();return
                            end
                            attempts+=1
                            if attempts>=20 then
                                Core.BossReturnPending=false;resetBossCycleState();resumeAllFarmsAfterBoss();return
                            end
                            task.wait(1)
                        end
                    end)
                    return
                end
            end
            resetBossCycleState()
            resumeAllFarmsAfterBoss()
            DamageTeam.VerifyTraining()
            damageCount = 0
            currentOffsetY = 45
            btnFarm.Text = "AUTO FARM BOSS: OFF 🔴"
            btnFarm.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
        end
        -- OFF never selects another boss mode.
    end

    -- Harvest and manual modes share the same combat, reward and return cycle.
    function Core:RunHarvestBoss(target,cancelled,report)
        cancelled=cancelled or function()return false end
        if self.HarvestBossBusy or FarmQuestPaused or self.BossReturnPending then return false end
        if not target or not target.Parent or(tonumber(target:GetAttribute("Health"))or 0)<=0 then return false end
        self.HarvestBossBusy=true
        local previous={active=autoFarmActive,mode=bossEventMode}
        local success=false
        local ok,err=pcall(function()
            if autoFarmActive then setBossFarmEnabled(false,bossEventMode)end
            if self.BossReturnPending then return end
            self.HarvestBossTarget=target
            DamageTeam.Enabled=true
            setBossFarmEnabled(true,"Normal")
            local deadline=os.clock()+300
            while self:IsAlive()and not cancelled()and os.clock()<deadline do
                local result=self.LastBossCycle
                if result and result.Target==target and result.Returned then
                    success=not target.Parent or(tonumber(target:GetAttribute("Health"))or 0)<=0;break
                end
                if report then
                    if bossReturnDeadline then report(bossChestCollected and"Boss // restaurando time e treino"or"Boss // coletando baú")
                    else report(DamageTeam.Ready and"Boss // time de dano, peso e soco"or"Boss // preparando time de dano")end
                end
                task.wait(.1)
            end
        end)
        local clean,cleanupError=pcall(setBossFarmEnabled,false,"Normal")
        self.HarvestBossTarget=nil;self.HarvestBossBusy=false
        if previous.active and self:IsAlive()and not self.BossReturnPending then setBossFarmEnabled(true,previous.mode)end
        if not ok then warn("[ARASAKA HARVEST BOSS]",err)end
        if not clean then warn("[ARASAKA HARVEST RETURN]",cleanupError)end
        return ok and clean and success
    end
    local bossToggleBusy, lastBossToggleAt = false, -math.huge
    local function toggleBossMode(mode)
        if natalCorridorTestActive then
            natalCorridorTestStatus.Text = "Desative o Auto Boss Corredor de teste antes de iniciar outro Auto Boss."
            return
        end
        if bossToggleBusy or os.clock() - lastBossToggleAt < 0.4 then return end
        bossToggleBusy, lastBossToggleAt = true, os.clock()
        playClickSound()
        local ok, err = pcall(function()
            if autoFarmActive then
                local previous = bossEventMode
                setBossFarmEnabled(false, previous)
                if previous == mode then return end
            end
            setBossFarmEnabled(true, mode)
        end)
        lastBossToggleAt, bossToggleBusy = os.clock(), false
        if not ok then
            autoFarmActive = false
            bossRuntimeEpoch += 1
            Core:StopWorker("Farms.BossSupervisor")
            Core:StopWorker("Farms.BossPosition")
            Core:StopWorker("Farms.BossAttack")
            setNoclip(false)
            pcall(resetBossCycleState)
            pcall(resumeAllFarmsAfterBoss)
            BossDamageHudState.AutoBossEnabled, BossDamageHudState.BossAlive = false, false
            btnFarm.Text = "AUTO FARM BOSS: OFF 🔴"
            btnFarm.BackgroundColor3 = Color3.fromRGB(180,30,30)
            warn("[ARASAKA][BOSS TOGGLE]", err)
        end
    end
    ;(function()
        local function statusLabel(parent,name)
            local label=Instance.new("TextLabel",parent)
            label.Name=name;label.LayoutOrder=-10;label.Size=UDim2.new(1,-6,0,62)
            label.BackgroundColor3=Color3.fromRGB(23,25,31);label.BorderSizePixel=0
            label.Font=Enum.Font.Gotham;label.TextSize=14;label.TextColor3=Color3.fromRGB(220,222,230)
            label.TextWrapped=true;label.TextXAlignment=Enum.TextXAlignment.Left
            Instance.new("UICorner",label).CornerRadius=UDim.new(0,8)
            local padding=Instance.new("UIPadding",label);padding.PaddingLeft=UDim.new(0,10);padding.PaddingRight=UDim.new(0,10)
            return label
        end
        local bossStatus=statusLabel(farmBossScroll,"BossRuntimeStatus")
        local natalBossStatus=statusLabel(natalScroll,"NatalBossRuntimeStatus")
        local rebirthStatus=statusLabel(farmRebirthScroll,"RebirthRuntimeStatus")
        local trainingStatus=statusLabel(farmForcaScroll,"TrainingRuntimeStatus")
        local function customReady()
            local folder=player:FindFirstChild("petsFolder")
            local count=0
            for i=1,MAX_EQUIPPED_PETS do
                local entry=customFarmingSlots[i]
                if entry and entry~="Nenhum"then
                    count+=1
                    if not CustomPetIdentity.resolve(entry,folder)then return "Pet do Custom não encontrado; selecione novamente."end
                end
            end
            return count==0 and "Escolha os pets do time Custom."or"Treinando com o time Custom selecionado."
        end
        Core:StartWorker("UI.FarmStatus",function(isAlive)
            while isAlive()do
                local character=player.Character
                local hum=character and character:FindFirstChildOfClass("Humanoid")
                local waiting=not hum or hum.Health<=0
                local message="Desativado"
                if autoFarmActive and (bossEventMode=="Normal"or bossEventMode=="Natal")then
                    if waiting then message="Aguardando personagem renascer."
                    elseif bossReturnDeadline then message=bossChestCollected and "Retornando à farm anterior."or"Verificando a recompensa antes do retorno."
                    elseif FarmQuestPaused then message="Aguardando a quest liberar o treino."
                    elseif not Core:IsWorkerRunning("Farms.BossPosition") then message="Rotina do Auto Boss parada. Confira o console."
                    elseif getBossTargetForFarm()then message=DamageTeam.Ready and "Atacando o boss selecionado."or"Preparando o time para atacar o boss."
                    elseif bossCycleInArena then message="Boss derrotado; aguardando o baú."
                    else
                        local selection=bossEventMode=="Natal"and NatalBossSelection or BossSelection
                        local any=false;for _,selected in pairs(selection)do if selected then any=true;break end end
                        local parts={};for key,selected in pairs(selection)do if selected then table.insert(parts,bossKeyReason(key))end end;message=any and("Aguardando um dos bosses selecionados // "..table.concat(parts," | "))or"Escolha pelo menos um boss nas configurações."
                    end
                end
                bossStatus.Text="Status: "..message
                natalBossStatus.Text="Status: "..message
                local farming=customRebirthActive or targetRebirthActive or autoRepsActive or autoUnifiedFarmActive or farmOpActive or mainStrengthOpActive
                local farmMessage="Farm desativada; ative uma função para começar."
                if farming then
                    if waiting then farmMessage="Aguardando personagem renascer."
                    elseif bossFarmPauseSnapshot then
                        local _, phase = BossPriorityNow()
                        farmMessage = phase == "live" and "Treino pausado: boss vivo."
                            or "Voltando ao treino depois do boss."
                    elseif Core.QuestFarmPaused or Core.QuestAgilityTrainingPaused then farmMessage="Treino pausado para completar a quest."
                    elseif mainStrengthOpActive then
                        local ping=mainStrengthState.lastPing
                        farmMessage=string.format("MAX FORÇA // %s // %.0f reps/s // Ping: %s",
                            mainStrengthState.pingPaused and "aguardando ping estabilizar"or"treinando",
                            mainStrengthState.sendRate,ping and string.format("%.1f ms",ping)or"indisponível")
                    elseif customRebirthActive then farmMessage=customReady()
                    elseif targetRebirthActive or overlordRebirthActive then farmMessage="Rebirth automático ativo; acompanhando a meta."
                    else farmMessage="Treino automático ativo."end
                end
                trainingStatus.Text="Status: "..farmMessage;rebirthStatus.Text="Status: "..farmMessage
                task.wait(.5)
            end
        end)
    end)()

    btnFarm.Activated:Connect(function()toggleBossMode("Normal")end)
    btnNatalAutoBoss.Activated:Connect(function()toggleBossMode("Natal")end)
    btnNatalCorridorTest.Activated:Connect(function()
        playClickSound()
        toggleNatalCorridorTest()
    end)
    btnTravarLocal.Activated:Connect(function()
        if Core.MasteryRunning then return end
        playClickSound()
        travarLocalActive = not travarLocalActive
        if travarLocalActive then
            local character = player.Character
            local hrp = character and character:FindFirstChild("HumanoidRootPart")
            if hrp then
                lockedCFrame = hrp.CFrame
                btnTravarLocal.Text = "TRAVAR LOCAL: ON 🟢"
                btnTravarLocal.BackgroundColor3 = Color3.fromRGB(40, 160, 40)
                if lockConnection then lockConnection:Disconnect() end
                lockConnection = RunService.RenderStepped:Connect(function()
                    if not travarLocalActive or not Core:IsAlive() then
                        if lockConnection then lockConnection:Disconnect(); lockConnection = nil end
                        return
                    end
                    local char = player.Character
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    if root and lockedCFrame then
                        if not Core.MasteryRunning then root.CFrame = lockedCFrame end
                        root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                        root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                    end
                end)
            else
                travarLocalActive = false
            end
        else
            if lockConnection then lockConnection:Disconnect(); lockConnection = nil end
            lockedCFrame = nil
            btnTravarLocal.Text = "TRAVAR LOCAL: OFF 🔴"
            btnTravarLocal.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
        end
    end)
    local function getPromptWorldPosition(prompt)
        if not prompt or not prompt.Parent then return nil end
        local parent = prompt.Parent
        if parent:IsA("Attachment") then
            local bp = parent.Parent
            return (bp and bp:IsA("BasePart")) and bp.Position or nil
        end
        return parent:IsA("BasePart") and parent.Position or nil
    end
    local function findNearestFarmPrompt(position, radius)
        radius = radius or 22
        local nearest, best = nil, math.huge
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") then
                local pos = getPromptWorldPosition(obj)
                if pos then
                    local dist = (pos - position).Magnitude
                    if dist <= radius and dist < best then
                        nearest, best = obj, dist
                    end
                end
            end
        end
        return nearest
    end
    CaptureBossReturnContext=function()
        local snapshot=Core:CaptureTrainingReturn(player)
        if not snapshot then return false end
        snapshot.FarmName=FarmResumeContext.FarmName or "FARM ATUAL"
        FarmResumeContext=snapshot
        return true
    end
    local function captureFarmContext(name)
        local snapshot=Core:CaptureTrainingReturn(player)
        if snapshot then snapshot.FarmName=tostring(name or "FARM");FarmResumeContext=snapshot end
    end
    RestoreFarmContext=function(abort)
        return Core:RestoreTrainingReturn(player,FarmResumeContext,abort)
    end
    local farmCaptureConnections = setmetatable({}, {__mode = "k"})
    local function attachFarmContextCapture(obj)
        if not obj:IsA("TextButton") or farmCaptureConnections[obj] then return end
        farmCaptureConnections[obj] = true
        local conn = obj.MouseButton1Down:Connect(function()
            local txt = tostring(obj.Text or "")
            if txt:find("OFF", 1, true) then
                captureFarmContext(txt:gsub("%s*:%s*OFF.*$", ""))
            end
        end)
    end
    for _, scroll in ipairs(farmScrolls) do
        for _, obj in ipairs(scroll:GetDescendants()) do
            attachFarmContextCapture(obj)
        end
        Core:TrackConnection("Farms.ContextCapture", scroll.DescendantAdded:Connect(function(obj)
            if obj:IsA("TextButton") then
                task.defer(function()
                    attachFarmContextCapture(obj)
                end)
            end
        end))
    end
    local farmPauseSnapshot = nil
    local questReturnContext=nil
    RestoreQuestFarmContext=function(shouldAbort)
        if not questReturnContext then return false end
        for attempt=1,3 do
            if shouldAbort and shouldAbort()then return false end
            local previous=FarmResumeContext
            FarmResumeContext=questReturnContext
            local ok,restored=pcall(RestoreFarmContext,shouldAbort)
            FarmResumeContext=previous
            if ok and restored then questReturnContext=nil;return true end
            if not Core:IsAlive()then return false end
            task.wait(.25)
        end
        return false
    end

    local function stopBossRuntimeForQuest()
        Core:SetBossInverted("Normal", false)
        disconnectBossDamageChecks()
        Core:StopWorker("Farms.BossPosition")
        Core:StopWorker("Farms.BossAttack")
        setNoclip(false)
    end
    local function startBossRuntimeAfterQuest()
        if not autoFarmActive then return end
        currentOffsetY = 45
        damageCount = 0
        disconnectBossDamageChecks()
        bindBossDamageCheck()
        if damageCharacterConnection then
            damageCharacterConnection:Disconnect()
        end
        damageCharacterConnection = player.CharacterAdded:Connect(function()
            if autoFarmActive and not FarmQuestPaused then
                task.wait(0.5)
                bindBossDamageCheck()
            end
        end)
        startBossFarmRuntime()
    end
    PauseFarmsForQuest = function()
        while (Core.MasteryTravelling or Core.MasteryReturning) and Core:IsAlive()do task.wait(.05)end
        if not Core:IsAlive() or Core.BossFarmPaused or Core.BossReturnPending then return false end
        if FarmQuestPaused then return false end
        -- Capture exact activity; never inherit a stale tool/prompt from another farm.
        questReturnContext=Core:CaptureTrainingReturn(player)
        if not questReturnContext then return false end
        local weightFarmActive=autoRepsActive or autoUnifiedFarmActive or targetRebirthActive
            or customRebirthActive or overlordRebirthActive or farmOpActive or mainStrengthOpActive
        if weightFarmActive and questReturnContext.Kind=="Local"then
            local char=player.Character;local backpack=player:FindFirstChild("Backpack")
            local weight=(char and char:FindFirstChild("Weight"))or(backpack and backpack:FindFirstChild("Weight"))
            if not weight then
                for _,container in ipairs({char,backpack})do
                    if container then
                        for _,item in ipairs(container:GetChildren())do
                            local name=item:IsA("Tool")and item.Name:lower()or""
                            if item:IsA("Tool")and(name:find("weight",1,true)or name:find("peso",1,true))then
                                weight=item;break
                            end
                        end
                    end
                    if weight then break end
                end
            end
            if weight then
                questReturnContext.Kind="Ferramenta";questReturnContext.Tool=weight
                questReturnContext.ToolName=weight.Name;questReturnContext.TrainingWeight=true;questReturnContext.Expected=true
            end
        end
        FarmQuestPaused = true
        Core.QuestFarmPaused=true
        farmPauseSnapshot = {
            autoFarm = autoFarmActive,
            autoReps = autoRepsActive,
            unified = autoUnifiedFarmActive,
            target = targetRebirthActive,
            custom = customRebirthActive,
            overlord = overlordRebirthActive,
            farmOp = farmOpActive,
            mainStrengthOp = mainStrengthOpActive,
            travar = travarLocalActive,
        }
        for _, workerName in ipairs({
            "Farms.TargetRebirth",
            "Farms.CustomRebirth",
            "Farms.AutoReps",
            "Farms.AutoUnified",
            "Farms.TrainingWatchdog",
            "Farms.Overlord",
            "Farms.FarmOp",
            "Farms.MainStrengthOp",
        }) do
            Core:StopWorker(workerName)
        end
        if autoFarmActive then
            stopBossRuntimeForQuest()
        end
        if lockConnection then
            lockConnection:Disconnect()
            lockConnection = nil
        end
         
    end
    ResumeFarmsAfterQuest = function()
        Core.QuestFarmPaused=false
        Core.QuestAgilityTrainingPaused=false
        local snapshot = farmPauseSnapshot
        FarmQuestPaused = false
        farmPauseSnapshot = nil
        if not snapshot then return end
        if snapshot.target and targetRebirthActive and startTargetRebirthWorker then
            startTargetRebirthWorker()
        end
        if snapshot.custom and customRebirthActive and startCustomRebirthWorker then
            startCustomRebirthWorker()
        end
        if snapshot.autoReps and autoRepsActive and startAutoRepsWorker then
            startAutoRepsWorker()
        end
        if snapshot.unified and autoUnifiedFarmActive and startUnifiedFarmWorker then
            startUnifiedFarmWorker()
        end
        if snapshot.overlord and overlordRebirthActive and startOverlordWorker then
            startOverlordWorker()
        end
        if snapshot.farmOp and farmOpActive and startFarmOp then
            startFarmOp()
        end
        if snapshot.mainStrengthOp and mainStrengthOpActive and startMainStrengthOp then
            startMainStrengthOp()
        end
        if snapshot.autoFarm and autoFarmActive then
            startBossRuntimeAfterQuest()
        end
        if snapshot.travar and travarLocalActive then
            local char = player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            lockedCFrame = root and root.CFrame or lockedCFrame
            if lockConnection then lockConnection:Disconnect() end
            lockConnection = RunService.RenderStepped:Connect(function()
                if not travarLocalActive or not Core:IsAlive() then
                    if lockConnection then lockConnection:Disconnect(); lockConnection = nil end
                    return
                end
                local c = player.Character
                local r = c and c:FindFirstChild("HumanoidRootPart")
                if r and lockedCFrame then
                    if not Core.MasteryRunning then r.CFrame = lockedCFrame end
                    r.AssemblyLinearVelocity = Vector3.zero
                    r.AssemblyAngularVelocity = Vector3.zero
                end
            end)
        end
        refreshTrainingWatchdog()
         
    end
        Utils.PerfEnd("FARMS_UI")
    end
    function Farms:Stop()
        Core:StopWorker("Farms.PackPetStatus")
        Core:StopWorker("Farms.TrainingReturnObserve")
        Core:StopWorker("Farms.TrainingReturnVerify")
        Core:CleanupOwner("BossDamageTeam")
        for _, workerName in ipairs({
            "Farms.ConfigAutosave", "Farms.TargetRebirth", "Farms.CustomRebirth",
            "Farms.AutoReps", "Farms.AutoUnified", "Farms.TrainingWatchdog", "Farms.Overlord",
            "Farms.FarmOp", "Farms.MainStrengthOp", "Farms.BossDamage", "Farms.BossPosition", "Farms.BossAttack", "Farms.BossSupervisor"
        }) do
