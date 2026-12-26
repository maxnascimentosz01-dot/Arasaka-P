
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
            Core:StopWorker(workerName)
        end
    end
    Core:RegisterModule("Farms", Farms)
    local farmsOk, farmsErr = Core:StartModule("Farms")
    if not farmsOk then warn("[ARASAKA][MODULE:Farms] Falha:", farmsErr) end
    function Enchantments:Init()
        Utils.PerfBegin("ENCANTAMENTOS_UI")
        local container = tabEnchant
        local questScroll = Instance.new("ScrollingFrame", container)
        questScroll.Name = "EnchantmentsScroll"
        questScroll.Active = true
        questScroll.ScrollingEnabled = true
        questScroll.ScrollingDirection = Enum.ScrollingDirection.Y
        questScroll.ElasticBehavior = Enum.ElasticBehavior.Never
        questScroll.BorderSizePixel = 0
        questScroll.CanvasSize = UDim2.new()
        questScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        questScroll.Size = UDim2.new(1, -20, 1, -10)
        questScroll.Position = UDim2.new(0, 10, 0, 5)
        questScroll.BackgroundTransparency = 1
        questScroll.ScrollBarThickness = UserInputService.TouchEnabled and 7 or 4
        local qLayout = Instance.new("UIListLayout", questScroll)
        qLayout.Padding = UDim.new(0, 7)
        qLayout.SortOrder = Enum.SortOrder.LayoutOrder
        -- Same native canvas sizing used by the donation/visual lists. Do not
        -- put scaled AbsoluteContentSize pixels into logical CanvasSize offsets.
        local padding = Instance.new("UIPadding", questScroll)
        padding.PaddingBottom = UDim.new(0, 20)
        ;(function()
-- Exact-instance pet selection and server-confirmed sequential enchant spins.
local PetAutoSpin = {}
PetAutoSpin.PassiveNames = {Might = "Força", Fortitude = "Durabilidade", Swiftness = "Agilidade",
