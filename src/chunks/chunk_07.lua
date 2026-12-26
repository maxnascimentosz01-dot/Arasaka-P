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
