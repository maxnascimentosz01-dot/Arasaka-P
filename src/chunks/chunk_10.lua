                    end)
                    task.wait(0.1)
                else
                    -- The boss despawned or the character is temporarily unavailable.
                    -- Do not hold the farm pause for the entire combat deadline.
                    Core:SetBossInverted("EnchantQuest", false)
                    setQuestNoclip(false)
                    if not boss then
                        setStatus("Arcane Slayer // boss ausente // retornando ao treino")
                        break
                    end
                    task.wait(0.25)
                end
            end
            Core:SetBossInverted("EnchantQuest", false)
            setQuestNoclip(false)
        end
        local function petShopFolder()
            local shared = ReplicatedStorage:FindFirstChild("shared")
            local runtime = shared and shared:FindFirstChild("runtime")
            return (runtime and runtime:FindFirstChild("cPetShopFolder"))
                or ReplicatedStorage:FindFirstChild("cPetShopFolder")
        end
        local function blueBirdies()
            local result = {}
            local petsFolder = player:FindFirstChild("petsFolder")
            if not petsFolder then return result end
            for _, folder in ipairs(petsFolder:GetChildren()) do
                if folder:IsA("Folder") then
                    for _, pet in ipairs(folder:GetChildren()) do
                        if pet.Name == BLUE_BIRDIE then
                            table.insert(result, pet)
                        end
                    end
                end
            end
            return result
        end
        local function countBlueBirdies()
            return #blueBirdies()
        end
        local function buyBlueBirdie()
            local folder = petShopFolder()
            local pet = folder and folder:FindFirstChild(BLUE_BIRDIE)
            if not petShopRemote or not pet then return false end
            return pcall(function()
                petShopRemote:InvokeServer(pet)
            end)
        end
        local function evolveBlueBirdie()
            if not evolveEvent then return false end
            return pcall(function()
                evolveEvent:FireServer("evolvePet", BLUE_BIRDIE)
            end)
        end
        local pendingPetSales = {}
        local equipPetEvent = rEvents:FindFirstChild("equipPetEvent")
        local function isEvolvedBlueBirdie(pet)
            local evolved = pet and pet:FindFirstChild("evolved")
            return pet ~= nil and pet.Name == BLUE_BIRDIE and evolved ~= nil and evolved.Value == true
        end
        local function queueEvolvedBlueBirdies()
            for _, pet in ipairs(blueBirdies()) do
                if isEvolvedBlueBirdie(pet) then pendingPetSales[pet] = pendingPetSales[pet] or 0 end
            end
        end
        local function sellEvolvedBlueBirdies(quest, token)
            if not AUTO or token ~= runToken or not isQuestSelected(quest) or BossPriorityNow() then return false end
            queueEvolvedBlueBirdies()
            -- Once the evolution objective is complete, remove also the normal
            -- Blue Birdies left by delayed purchases. Other species are untouched.
            local function saleCandidate(pet)
                return isEvolvedBlueBirdie(pet) or (isComplete(quest) and pet.Name == BLUE_BIRDIE)
            end
            if isComplete(quest) then
                for _, pet in ipairs(blueBirdies()) do pendingPetSales[pet] = pendingPetSales[pet] or 0 end
            end
            local petsFolder = player:FindFirstChild("petsFolder")
            if not petsFolder then return false end
            local deadline = math.min(questWorkDeadline, os.clock() + 3)
            repeat
                if not AUTO or token ~= runToken or not isQuestSelected(quest) or BossPriorityNow() then return false end
                local remaining = 0
                for pet, retryAt in pairs(pendingPetSales) do
                    if not pet:IsDescendantOf(petsFolder) then
                        pendingPetSales[pet] = nil
                    elseif not saleCandidate(pet) then
                        pendingPetSales[pet] = nil
                    else
                        remaining += 1
                        if not sellPetEvent then
                            setStatus("Mystic Evolution // sellPetEvent indisponível")
                            return false
                        end
                        if os.clock() >= retryAt then
                            -- Equipped pets may reject a sale; unequip this exact
                            -- instance first, then sell it on a later iteration.
                            local equipped = player:FindFirstChild("equippedPets")
                            local isEquipped = false
                            if equipped then
                                for _, slot in ipairs(equipped:GetDescendants()) do
                                    if slot:IsA("ObjectValue") and slot.Value == pet then isEquipped = true; break end
                                end
                            end
                            if isEquipped and equipPetEvent then
                                pcall(function() equipPetEvent:FireServer("unequipPet", pet) end)
                                pendingPetSales[pet] = os.clock() + 0.25
                            else
                                pcall(function() sellPetEvent:FireServer("sellPet", pet) end)
                                pendingPetSales[pet] = os.clock() + 0.5
                            end
                        end
                    end
                end
                if remaining == 0 then return true end
                setStatus(string.format("Mystic Evolution // confirmando venda de %d pet(s)", remaining))
                if not AUTO or token ~= runToken or not isQuestSelected(quest) or BossPriorityNow() then return false end
                task.wait(0.05)
                queueEvolvedBlueBirdies()
            until os.clock() >= deadline
            -- Retain the queue across retries and after quest completion.
            for pet in pairs(pendingPetSales) do
                if pet:IsDescendantOf(petsFolder) then return false end
                pendingPetSales[pet] = nil
            end
            return true
        end
        local function farmEvolution(quest, token)
            local req = getRequirements(quest)[1]
            if not req or not req.progress then
                setStatus("Mystic Evolution // progresso não encontrado")
                return
            end
            local function active()
                return AUTO and token == runToken and quest.Parent ~= nil
                    and isQuestSelected(quest) and not BossPriorityNow()
                    and os.clock() < questWorkDeadline
            end
            local function waitFor(check, timeout)
                local deadline = os.clock() + timeout
                repeat
                    if check() then return true end
                    if not active() then return false end
                    task.wait(0.05)
                until os.clock() >= deadline
                return check()
            end
            while active() do
                if not sellEvolvedBlueBirdies(quest, token) then
                    if active() then task.wait(0.25) end
                    continue
                end
                if isComplete(quest) then break end
                local count = countBlueBirdies()
                local before = req.progress.Value
                local evolved = false
                if count > 0 then
                    evolveBlueBirdie()
                    evolved = waitFor(function() return req.progress.Value > before end, 1.5)
                end
                if evolved then
                    -- Progress and the evolved instance can replicate in different
                    -- frames. Await the flag before buying another batch.
                    waitFor(function()
                        for _, pet in ipairs(blueBirdies()) do
                            if isEvolvedBlueBirdie(pet) then return true end
                        end
                        return false
                    end, 2)
                    queueEvolvedBlueBirdies()
                elseif active() and not isComplete(quest) then
                    local beforeBuy = countBlueBirdies()
                    local sent = buyBlueBirdie()
                    local bought = sent and waitFor(function() return countBlueBirdies() > beforeBuy end, 1.5)
                    setStatus(bought and "Mystic Evolution // compra confirmada // evoluindo"
                        or "Mystic Evolution // compra sem confirmação // verificando inventário")
                    if not bought and active() then task.wait(0.5) end
                end
            end
        end
        local function farmBrawl(quest, token)
            local req=getRequirements(quest)[1]
            if not req or not req.progress or not brawlEvent then
                setStatus("Brawl // progresso ou evento indisponível");return false
            end
            local shared=ReplicatedStorage:FindFirstChild("shared")
            local stateFolder=shared and shared:FindFirstChild("state")
            local state=stateFolder and stateFolder:FindFirstChild("Brawl")
            local saved,paused=nil,false
            local ownsFarmPause=false
            local attempted=false
            local watchUntil=0
            local function cancelled()return not Core:IsAlive()or BossPriorityNow()end
            local function enabled()return AUTO and token==runToken and not cancelled()end
            local function questActive()return quest.Parent and isQuestSelected(quest)and not isComplete(quest)end
            local function mounted()
                local char,hum=getCharacter()
                return char and hum and (hum.SeatPart~=nil or char:GetAttribute("MachineStandingMount")==true
                    or char:GetAttribute("MachineScaleFrozen")==true)
            end
            local function invitationOpen()
                if state then
                    return state:GetAttribute("BrawlInProgress")==true and state:GetAttribute("BrawlStarted")~=true
                end
                local pg=player:FindFirstChild("PlayerGui")
                local gui=pg and pg:FindFirstChild("gameGui")
                local prompt=gui and gui:FindFirstChild("brawlJoinLabel")
                return prompt and prompt.Visible==true
            end
            local function waitForBrawlTransition(timeout)
                local deadline=os.clock()+(timeout or 10)
                repeat
                    if not enabled()then return false end
                    local _,_,root=getCharacter()
                    local moved=root and saved and(root.Position-saved.CFrame.Position).Magnitude>30
                    local started=state and state:GetAttribute("BrawlStarted")==true
                    if moved or started then task.wait(.5);return true end
                    task.wait(.1)
                until os.clock()>=deadline
                return enabled()
            end
            local function restore()
                if not saved or cancelled()then
                    if ownsFarmPause then ResumeFarmsAfterQuest();ownsFarmPause=false end
                    paused=false
                    return false
                end
                if not ownsFarmPause then
                    if paused then
                        ownsFarmPause=true
                    else
                        if PauseFarmsForQuest()==false then return false end
                        ownsFarmPause=true
                        paused=true
                    end
                end
                setStatus("Brawl // voltando ao local e ao treino anteriores")
                local restored=false
                for attempt=1,6 do
                    if cancelled()then break end
                    local okRestore,result=pcall(function()
                        return Core:RestoreTrainingReturn(player,saved,cancelled)
                    end)
                    restored=okRestore and result==true
                    if restored then
                        local char,hum,root=getCharacter()
                        local currentTool=char and char:FindFirstChildWhichIsA("Tool")
                        local atSaved=root and (root.Position-saved.CFrame.Position).Magnitude<=15
                        local correctTool=saved.Kind~="Ferramenta" or (currentTool and currentTool.Name==saved.ToolName)
                        local confirmed=atSaved and correctTool
                        if confirmed and saved.Kind=="Ferramenta" and saved.TrainingWeight and saved.Expected then
                            local supported=saved.GainingKeys and next(saved.GainingKeys)
                            confirmed=not supported or Core:TrainingGainsRecent({"Strength","Durability","Agility"},6)
                        elseif confirmed and saved.Kind=="Máquina" then
                            local machine=player:FindFirstChild("machineInUse")
                            confirmed=machine and machine.Value==saved.Seat
                        elseif confirmed and saved.Kind=="Esteira" then
                            local belt=player:FindFirstChild("treadmillInUse")
                            confirmed=belt and belt.Value==saved.Belt
                        end
                        if confirmed then break end
                        restored=false
                    end
                    task.wait(.5)
                end
                if restored then
                    Core:VerifyTrainingReturn(player,cancelled)
                else
                    setStatus("Brawl // retorno ao treino não confirmado; mantendo nova tentativa")
                end
                if ownsFarmPause then
                    ResumeFarmsAfterQuest()
                    ownsFarmPause=false
                end
                paused=false
                return restored
            end
            local eventConnection=brawlEvent.OnClientEvent:Connect(function(action)
                if saved and (action=="joinedBrawl"or action=="playerChosen"or action=="finalCountdown")then
                    watchUntil=math.max(watchUntil,os.clock()+20)
                end
            end)
            local ok,err=pcall(function()
                while enabled()and(questActive()or os.clock()<watchUntil)do
                    local _,_,root=getCharacter()
                    -- Keep the pre-join snapshot through both lobby and delayed arena moves.
                    if saved and root and os.clock()<watchUntil
                        and(root.Position-saved.CFrame.Position).Magnitude>30 then
                        restore()
                    end
                    local open=invitationOpen()
                    if not open then attempted=false end
                    if questActive()and open and not attempted then
                        saved=Core:CaptureTrainingReturn(player)
                        if not saved then task.wait(.25);continue end
                        if PauseFarmsForQuest()==false then task.wait(.25);continue end
                        paused=true
                        ownsFarmPause=true
                        if mounted()or saved.Kind=="Esteira"then jumpForQuest()end
                        local detachDeadline=os.clock()+2.5
                        while mounted()and enabled()and os.clock()<detachDeadline do task.wait(.1)end
                        if not enabled()then break end
                        if mounted()then
                            setStatus("Brawl // não saiu do peso; entrada cancelada")
                            attempted=true;restore()
                        elseif invitationOpen()then
                            attempted=true
                            watchUntil=os.clock()+45
                            setStatus("Brawl // aguardando a transição para retornar ao treino")
                            brawlEvent:FireServer("joinBrawl")
                            waitForBrawlTransition(10)
                            restore()
                        else restore()end
                    else
                        setStatus(string.format("Brawl // treinando e aguardando próxima janela // %s/%s",tostring(req.progress.Value),tostring(req.goal)))
                        task.wait(.2)
                    end
                end
            end)
            eventConnection:Disconnect()
            if paused then
                local restoreOk=pcall(restore)
                if not restoreOk then
                    if ownsFarmPause then pcall(ResumeFarmsAfterQuest);ownsFarmPause=false end
                    paused=false
                end
            end
            if not ok then error(err)end
            return isComplete(quest)
        end
        local function questType(quest)
            if quest.Name == "Arcane Slayer" then return "BOSS" end
            if quest.Name == "Mystic Evolution" then return "EVOLVE" end
            if quest.Name == "Rune Agility" then return "AGILITY" end
            if quest.Name == "Rune Durability" or quest.Name == "Spellbound Reps" then
                return "POWER"
            end
            if quest.Name == "Charmed Brawler" then return "BRAWL" end
            for _, req in ipairs(getRequirements(quest)) do
                local n = string.lower(req.name or "")
                if n:find("agility", 1, true) then return "AGILITY" end
                if n:find("strength", 1, true)
                    or n:find("durability", 1, true)
                    or n:find("rep", 1, true)
                    or n:find("machine", 1, true) then
                    return "POWER"
                end
                if n:find("boss", 1, true) then return "BOSS" end
                if n:find("evolve", 1, true) then return "EVOLVE" end
            end
            return "UNKNOWN"
        end
        local function claimQuest(quest)
            if not quest or not quest.Parent or not isQuestSelected(quest) or not isComplete(quest) then return false end
            setStatus("Quest completa // coletando recompensa")
            pcall(function()
                questsEvent:FireServer("collectQuest", quest)
            end)
            task.wait(1.5)
            return true
        end
        local function runQuest(quest, token)
            local kind = questType(quest)
            setStatus("Detectada: " .. quest.Name .. " // " .. kind)
            if not isQuestSelected(quest) then return false end
            if kind == "EVOLVE" and not sellEvolvedBlueBirdies(quest, token) then return false end
            if isComplete(quest) then
                claimQuest(quest)
                return true
            end
            if kind == "BOSS" then
                farmBoss(quest, token)
            elseif kind == "EVOLVE" then
                farmEvolution(quest, token)
            elseif kind == "POWER" then
                farmMachine(quest, token, MACHINE_POWER, "FORÇA / DURABILIDADE / REPS")
            elseif kind == "AGILITY" then
                farmMachine(quest, token, MACHINE_AGILITY, "AGILIDADE")
            elseif kind == "BRAWL" then
                farmBrawl(quest, token)
            else
                setStatus("Quest sem handler: " .. tostring(quest.Name))
                return false, "unsupported"
            end
            if AUTO and token == runToken and quest.Parent and isQuestSelected(quest) and isComplete(quest) then
                if kind == "EVOLVE" and not sellEvolvedBlueBirdies(quest, token) then return false end
                claimQuest(quest)
                return true
            end
            return false
        end
        local function acquireQuestControl()
            if BossPriorityNow() then return false end
            if sessionOwnsFarm then return true end
            sessionOwnsFarm = true
            questWorkDeadline = os.clock() + QUEST_MAX_SECONDS
            if PauseFarmsForQuest()==false then sessionOwnsFarm=false;return false end
            return true
        end
        local function releaseQuestControl(reason)
            stopAgilityEmptyHands()
            if not sessionOwnsFarm or questReleaseBusy then return end
            questReleaseBusy = true
            local releaseOk, releaseErr = pcall(function()
            if questBossTeamInUse and not restoreQuestBossTeam()then
                setStatus("Quest de boss // aguardando restauração do time anterior")
                return
            end
            if BossPriorityNow() then
                questReturnPending=false
                setStatus("Boss prioritário // liberando quest")
                setQuestNoclip(false)
                ResumeFarmsAfterQuest()
            else
                setStatus((reason or "quest interrompida") .. " // restaurando treino anterior")
                setQuestNoclip(false)
                jumpForQuest()
                task.wait(2)
                if BossPriorityNow() then
                    setStatus("Boss prioritário // liberando quest")
                    ResumeFarmsAfterQuest()
                else
                    local restored=RestoreQuestFarmContext(function()return not Core:IsAlive()or BossPriorityNow()end)
                    if not restored and not BossPriorityNow()then
                        questReturnPending=true;setStatus("Retorno pendente // tentando recuperar o treino anterior")
                        return
                    end
                    questReturnPending=false
                    ResumeFarmsAfterQuest()
                    if restored then
                        setStatus("local e atividade anteriores restaurados // verificando ganhos")
                        Core:VerifyTrainingReturn(player,function()return not Core:IsAlive()or BossPriorityNow()end,function(message)
                            if not sessionOwnsFarm and not questReleaseBusy then setStatus(message)end
                        end)
                    elseif not BossPriorityNow()then
                        setStatus("não foi possível confirmar o retorno; confira o personagem")
                    end
                end
            end
            end)
            if not releaseOk then
                warn("[ARASAKA][AUTO QUEST] falha ao restaurar farm:", tostring(releaseErr))
                pcall(setQuestNoclip, false)
                questReturnPending=false;pcall(ResumeFarmsAfterQuest)
            end
            if questBossTeamInUse or questReturnPending then questReleaseBusy=false;return end
            questWorkDeadline = math.huge
            questMachineTeleported = false
            sessionOwnsFarm = false
            questReleaseBusy = false
        end
        local function paintAutoQuest()
            btnAutoQuest.Text = AUTO and "AUTO QUEST: ON 🟢" or "AUTO QUEST: OFF 🔴"
            btnAutoQuest.BackgroundColor3 = AUTO and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        end
        local function stopAutoQuest()
            stopAgilityEmptyHands()
            AUTO = false
            paintAutoQuest()
            runToken += 1
            Core:SetBossInverted("EnchantQuest", false)
            setQuestNoclip(false)
            releaseQuestControl()
            if questReturnPending then
                Core:StartWorker("Enchantments.PendingReturn",function(alive)
                    while alive()and questReturnPending do releaseQuestControl("Quest desativada // retomando farm");task.wait(.5)end
                end)
            else setStatus("desativado")end
        end
        local function startAutoQuest()
            if AUTO or questReleaseBusy then return false end
            AUTO = true
            runToken += 1
            local token = runToken
            blockedQuest = nil
            setStatus("ativado // procurando quest")
            paintAutoQuest()
            local function runAutoQuest(isAlive)
                while isAlive() and AUTO and token == runToken do
                    local quest = getActiveQuest()
                    if questReturnPending then
                        releaseQuestControl("Retomando farm anterior")
                        task.wait(.5);continue
                    end
                    if questBossTeamInUse and not QuestBossDamageTeam.Ready then
                        releaseQuestControl("restaurando pets anteriores")
                        task.wait(.5)
                        continue
                    end
                    local bossBusy, bossPhase = BossPriorityNow()
                    if bossBusy then
                        if sessionOwnsFarm then releaseQuestControl() end
                        setStatus(bossPhase == "live" and "Boss vivo // treino pausado"
                            or "Boss encerrado // restaurando o treino anterior")
                        task.wait(0.35)
                    elseif quest then
                        local kind = questType(quest)
                        if isComplete(quest) then
                            if kind ~= "EVOLVE" or sellEvolvedBlueBirdies(quest, token) then claimQuest(quest) end
                        elseif BossAutoEnabled() and kind == "BOSS" then
                            if sessionOwnsFarm then releaseQuestControl() end
                            setStatus("quest de boss delegada ao Auto Boss")
                            task.wait(0.6)
                        elseif kind == "BOSS" and not getBossPart() then
                            -- No live boss: the quest must not own or pause the farm.
                            if sessionOwnsFarm then
                                releaseQuestControl("Arcane Slayer // boss ausente")
                            end
                            if not questReturnPending and not questBossTeamInUse then
                                setStatus("Arcane Slayer // aguardando boss // treino liberado")
                            end
                            task.wait(0.5)
                        elseif os.clock() < questRetryAfter then
                            task.wait(0.4)
                        elseif blockedQuest == quest then
                            if sessionOwnsFarm then releaseQuestControl() end
                            task.wait(1)
                        elseif kind == "AGILITY" then
                            -- Own the farm before checking/mounting the treadmill.
                            if acquireQuestControl()then
                                Core.QuestAgilityTrainingPaused=true
                                local okQuest,result=pcall(runQuest,quest,token)
                                if not okQuest then warn("[ARASAKA][AGILITY QUEST]",tostring(result))end
                                releaseQuestControl(not okQuest and "erro na quest"or(result and "quest concluída"or"quest pendente"))
                                if not okQuest or(quest.Parent and not isComplete(quest))then questRetryAfter=os.clock()+QUEST_RETRY_COOLDOWN end
                            end
                        elseif kind == "POWER" then
                            local alreadyProgressing = questProgressingNow(quest, token, kind=="POWER"and 5 or 10)
                            if not BossPriorityNow() then
                                if alreadyProgressing then
                                    local label = kind == "AGILITY" and "AGILIDADE" or "FORÇA / DURABILIDADE / REPS"
                                    monitorMachineQuestInPlace(quest, token, label)
                                    if AUTO and token == runToken and quest.Parent and isComplete(quest) then
                                        claimQuest(quest)
                                    end
                                    if sessionOwnsFarm and (not quest.Parent or isComplete(quest)) then
                                        releaseQuestControl("quest concluída")
                                    end
                                end
                                if AUTO and token==runToken and quest.Parent and isQuestSelected(quest)
                                    and not isComplete(quest)and not BossPriorityNow()and acquireQuestControl()then
                                    local okQuest, result, reason = pcall(runQuest, quest, token)
                                    if not okQuest then
                                        warn("[ARASAKA][AUTO QUEST] " .. quest.Name .. ": " .. tostring(result))
                                        setStatus("erro ao executar quest // restaurando farms")
                                    end
                                    releaseQuestControl(not okQuest and "erro na quest" or (result and "quest concluída" or "quest pendente"))
                                    if not okQuest or (quest.Parent and not isComplete(quest)) then
                                        questRetryAfter = os.clock() + QUEST_RETRY_COOLDOWN
                                    end
                                    if reason == "unsupported" then blockedQuest = quest end
                                end
                            end
                        elseif kind == "EVOLVE" then
                            -- Pet remotes do not require movement or ownership of the farm.
                            -- Keep this selected quest running continuously, without time slices.
                            local previousDeadline=questWorkDeadline
                            questWorkDeadline=math.huge
                            local okQuest,result=pcall(runQuest,quest,token)
                            questWorkDeadline=previousDeadline
                            if not okQuest then
                                warn("[ARASAKA][AUTO QUEST][PETS]",tostring(result))
                                setStatus("falha na evolução // mantendo o treino ativo")
                                questRetryAfter=os.clock()+QUEST_RETRY_COOLDOWN
                            end
                            task.wait(.2)
                        elseif kind == "BRAWL" then
                            local okQuest, result, reason = pcall(runQuest, quest, token)
                            if not okQuest then
                                warn("[ARASAKA][AUTO QUEST] " .. quest.Name .. ": " .. tostring(result))
                                setStatus("falha em Brawl // continuando farms")
                                questRetryAfter = os.clock() + QUEST_RETRY_COOLDOWN
                            end
                            if reason == "unsupported" then blockedQuest = quest end
                        elseif (kind ~= "BOSS" or bossConfirmedBeforeLeavingWeight(quest, token))
                            and getActiveQuest() == quest
                            and (kind ~= "BOSS" or getBossPart() ~= nil)
                            and acquireQuestControl() then
                            -- Boss is confirmed for 2 seconds BEFORE pausing the
                            -- strength farm, jumping, unequipping or switching pets.
                            -- Boss quests need a continuous combat window.  The normal
                            -- Auto Boss does not dismantle its damage team every 35s.
                            if kind == "BOSS" then
                                questWorkDeadline = os.clock() + 300
                            end
                            local okQuest, result, reason = pcall(runQuest, quest, token)
                            if not okQuest then
                                warn("[ARASAKA][AUTO QUEST] " .. quest.Name .. ": " .. tostring(result))
                                setStatus("erro na quest // restaurando farms")
                            end
                            releaseQuestControl(not okQuest and "erro na quest" or (result and "quest concluída" or "quest pendente"))
                            if not okQuest or (quest.Parent and not isComplete(quest)) then
                                questRetryAfter = os.clock() + QUEST_RETRY_COOLDOWN
                            end
                            if reason == "unsupported" then blockedQuest = quest end
                        end
                    else
                        blockedQuest = nil
                        if sessionOwnsFarm then
                            setStatus("sem quest // confirmando por 2 segundos")
                            local elapsed = 0
                            while elapsed < 2 and isAlive() and AUTO and token == runToken do
                                task.wait(0.25)
                                elapsed += 0.25
                                if getActiveQuest() then break end
                            end
                            if AUTO and token == runToken and not getActiveQuest() then
                                releaseQuestControl()
                            end
                        else
                            setStatus("nenhuma quest selecionada disponível // aguardando")
                        end
                        task.wait(1)
                    end
                end
                if token == runToken then
                    setQuestNoclip(false)
                    if sessionOwnsFarm then releaseQuestControl() end
                end
            end
            local started, reason = Core:StartWorker("Enchantments.AutoQuest", function(isAlive)
                local ok, err = xpcall(function() runAutoQuest(isAlive) end, debug.traceback)
                if token ~= runToken then return end
                if not ok then
                    warn("[ARASAKA][AUTO QUEST]", err)
                    stopAutoQuest()
                    if not questReturnPending then setStatus("Auto Quest interrompida // confira o console") end
                elseif AUTO then
                    AUTO = false
                    paintAutoQuest()
                    setStatus("desativado")
                end
            end)
            if not started then
                AUTO = false
                paintAutoQuest()
                setStatus("não foi possível iniciar a Auto Quest: " .. tostring(reason))
            end
            return true
        end
        btnAutoQuest.Activated:Connect(function()
            playClickSound()
            if AUTO then
                stopAutoQuest()
                Core:StopWorker("Enchantments.AutoQuest")
            elseif not startAutoQuest() then
                setStatus("aguardando retorno para a máquina anterior")
            end
        end)
        Enchantments.StopAutoQuest = stopAutoQuest
        Utils.PerfEnd("ENCANTAMENTOS_UI")
    end
    function Enchantments:Stop()
        if self.StopPetAutoSpin then pcall(self.StopPetAutoSpin) end
        if Enchantments.StopAutoQuest then
            pcall(Enchantments.StopAutoQuest)
        end
        Core:StopWorker("Enchantments.AutoQuest")
    end
    Core:RegisterModule("Enchantments", Enchantments)
    local enchantOk, enchantErr = Core:StartModule("Enchantments")
    if not enchantOk then warn("[ARASAKA][MODULE:Enchantments] Falha:", enchantErr) end
    function Teleports:Init()
        Utils.PerfBegin("TELEPORTES_UI")
    local teleScroll = Instance.new("ScrollingFrame", tabTeleports)
    teleScroll.Size = UDim2.new(1, -20, 1, -10)
    teleScroll.Position = UDim2.new(0, 10, 0, 5)
    teleScroll.BackgroundTransparency = 1
    teleScroll.ScrollBarThickness = 4
    local teleLayout = Instance.new("UIListLayout", teleScroll)
    teleLayout.Padding = UDim.new(0, 6)
    teleLayout.SortOrder = Enum.SortOrder.LayoutOrder
    teleLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        teleScroll.CanvasSize = UDim2.new(0, 0, 0, teleLayout.AbsoluteContentSize.Y + 20)
    end)
    local locations = {
        {"Ilha Principal", CFrame.new(16, 9, 133)},
        {"Muscle King Academia", nil, "Muscle King"},
        {"Legends Academia", nil, "Legends Gym"},
        {"Jungle Academia", nil, "Jungle Gym"},
        {"Infernal Academia", nil, "Eternal Gym"},
        {"Mythical Academia", nil, "Mythical Gym"},
        {"Frost Academia", nil, "Frost Gym"},
        {"Industrial Academia", nil, "Industrial Gym"},
        {"Glacial Academia (Zero Graus)", nil, "ZeroDegreesGym"}
    }
    for idx, loc in ipairs(locations) do
        local tpBtn = Instance.new("TextButton", teleScroll)
        tpBtn.LayoutOrder = idx
        tpBtn.Size = UDim2.new(1, -6, 0, 34)
        tpBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
        tpBtn.Text = "📌 " .. loc[1]
        tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        tpBtn.Font = Enum.Font.GothamBold
        tpBtn.TextSize = 13
        Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 6)
        tpBtn.Activated:Connect(function()
            playClickSound()
            if Core.MasteryRunning then return end
                        if loc[3] then
                            task.spawn(function()
                                local ok, err = pcall(function()
                                    local circles = workspace:FindFirstChild("areaCircles")
                                    local circle
                                    if circles then
                                        for _, candidate in ipairs(circles:GetChildren()) do
                                            local areaName = candidate:FindFirstChild("areaName")
                                            if areaName and areaName.Value == loc[3] and candidate:FindFirstChild("circleInner") then
                                                circle = candidate
                                                break
                                            end
                                        end
                                    end
                                    assert(circle, "Portal não encontrado: " .. tostring(loc[3]))
                                    local character = player.Character
                                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                                    local root = character and character:FindFirstChild("HumanoidRootPart")
                                    assert(humanoid and root and humanoid.Health > 0, "Personagem indisponível")
                                    Core.PortalTravelInProgress=true
local mounted = humanoid.SeatPart ~= nil or character:GetAttribute("MachineStandingMount") == true
                                    local machine = player:FindFirstChild("machineInUse")
                                    mounted = mounted or (machine and machine.Value ~= nil)
                                    humanoid.Sit = false
                                    if mounted then humanoid.Jump = true; task.wait(0.25) end
                                    root.CFrame = circle.circleInner.CFrame + Vector3.new(0, 3, 0)
                                    root.AssemblyLinearVelocity = Vector3.zero
                                    task.wait(0.5)
                                    local result = ReplicatedStorage.rEvents.areaTravelRemote:InvokeServer("travelToArea", circle)
                                    assert(result == true or result == "local", "O jogo recusou a entrada em " .. tostring(loc[1]))
                                end)
                                Core.PortalTravelInProgress=false
                                if not ok then warn("[ARASAKA][TELEPORTES] Falha ao entrar em " .. tostring(loc[1]) .. ":", err) end
                            end)
                        elseif player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                            player.Character.HumanoidRootPart.CFrame = loc[2]
                        end
        end)
    end
        Utils.PerfEnd("TELEPORTES_UI")
    end
    Core:RegisterModule("Teleports", Teleports)
    local teleOk, teleErr = Core:StartModule("Teleports")
    if not teleOk then warn("[ARASAKA][MODULE:Teleports] Falha:", teleErr) end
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
