-- farm_forca.lua - Arasaka Premium tab file
__ARASAKA_FARM_PARTS = __ARASAKA_FARM_PARTS or {}
local function __ARASAKA_PART(order, fn)
    __ARASAKA_FARM_PARTS[#__ARASAKA_FARM_PARTS + 1] = { order = order, fn = fn }
end
__ARASAKA_PART(5096, function()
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
        MAX_EQUIPPED_PETS = 13 
end)
__ARASAKA_PART(5285, function()
    function CriarFarmScroll(parentTab)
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
    farmForcaScroll = CriarFarmScroll(tabFarmForca)
    farmRebirthScroll = CriarFarmScroll(tabFarmRebirth)
    farmBossScroll = CriarFarmScroll(tabFarmBoss)
    natalScroll = CriarFarmScroll(tabNatal)
    farmScrolls = {
        farmForcaScroll,
        farmRebirthScroll,
        farmBossScroll,
        natalScroll,
    }
    function CriarBotaoFarmScroll(parent, texto, order)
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

end)
__ARASAKA_PART(5710, function()
    autoFarmActive, autoRepsActive, autoUnifiedFarmActive, travarLocalActive = false, false, false, false
end)
__ARASAKA_PART(6254, function()
	farmJumpGuardConnections={}
	function farmJumpMustBeBlocked()
		local farming=targetRebirthActive or customRebirthActive or autoRepsActive or autoUnifiedFarmActive or farmOpActive or mainStrengthOpActive
		if not farming then return false end
		local travelAllowed=autoFarmActive or Core.QuestFarmPaused or Core.QuestAgilityTrainingPaused or Core.HarvestActionBusy or Core.HarvestBossBusy or Core.MasteryTravelling or Core.MasteryReturning or Core.PortalTravelInProgress
		return not travelAllowed
	end
	function bindFarmJumpGuard(character)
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
	farmJumpCharacterConnection=player.CharacterAdded:Connect(function(character) task.defer(bindFarmJumpGuard,character) end)
	Core:AddCleanup("FarmJumpGuard",function()
		farmJumpCharacterConnection:Disconnect()
		for _,connection in ipairs(farmJumpGuardConnections) do pcall(function() connection:Disconnect() end) end
		table.clear(farmJumpGuardConnections)
	end)
    targetRebirthButton = nil
    startTargetRebirthWorker = nil
    startCustomRebirthWorker = nil
    startAutoRepsWorker = nil
    startUnifiedFarmWorker = nil
    startOverlordWorker = nil
    startFarmOp = nil
    startMainStrengthOp = nil
    refreshTrainingWatchdog = function() end
end)
__ARASAKA_PART(6294, function()
    function CriarSeparadorFarm(parent, texto, order)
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
    lockedCFrame, lockConnection, noclipConnection = nil, nil, nil
    currentOffsetY = 45
    customFarmingSlots = {}
    customRebirthSlots = {}
    saveFileName = "ArasakaHub_PetsConfig_" .. player.UserId .. ".json"
    function SalvarConfiguracaoPets()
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
    function ArasakaVisualCatalog(onSelect)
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
    function CarregarConfiguracaoPets()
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
    function GetUserPetsCounts()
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
    function GetUserPetsList()
        local counts = GetUserPetsCounts()
        local petNames = {}
        for name, _ in pairs(counts) do
            table.insert(petNames, name)
        end
        table.sort(petNames)
        return petNames
    end
    function unequipAllPetsGeneral()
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
    function equipCustomSlotsTeam(slotsTable)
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
end)
__ARASAKA_PART(6573, function()
    CriarSeparadorFarm(farmForcaScroll, "// FARM DE FORÇA", 1)
    btnRepsOnly = CriarBotaoFarmScroll(farmForcaScroll, "MY FORÇA 🏋️", 2)
    btnFarmOp = CriarBotaoFarmScroll(farmForcaScroll, "CICLO CONTROLADOR ⚙️", 3)
    btnFarmOpControlled = CriarBotaoFarmScroll(farmForcaScroll, "MODO CONTROLADO", 5)
    btnFarmOpControlled.Text = "MODO CONTROLADO: ON 🟢"
    btnFarmOpControlled.BackgroundColor3 = Color3.fromRGB(40, 160, 40)
    btnMainStrengthOp = CriarBotaoFarmScroll(farmForcaScroll, "MAX FORÇA 💪", 6)
end)
__ARASAKA_PART(6584, function()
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
end)
__ARASAKA_PART(6626, function()
    btnTravarLocal = CriarBotaoFarmScroll(farmForcaScroll, "TRAVAR LOCAL 📍", 7)
end)
__ARASAKA_PART(7013, function()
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
end)
__ARASAKA_PART(7077, function()
    (function()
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
end)
__ARASAKA_PART(7110, function()
    PackTeam=(function()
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
end)
__ARASAKA_PART(7367, function()
    SILENCE_FARM_PETS = {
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
    FARM_OP_MAX_PETS = MAX_EQUIPPED_PETS
    FARM_OP_TARGET_REP_SPEED = 100
    function getFarmOpEquipEvent()
        local rEvents = ReplicatedStorage:FindFirstChild("rEvents")
        return rEvents and rEvents:FindFirstChild("equipPetEvent")
    end
    function unequipFarmOpConfiguredPets()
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
    function getOwnedSilenceFarmPets()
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
    function equipBestSilenceFarmPets12()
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
    function getCurrentPingMs()
        local ok, value = pcall(function()
            local stats = game:GetService("Stats")
            local item = stats.Network.ServerStatsItem["Data Ping"]
            return item:GetValue()
        end)
        return ok and tonumber(value) or 0
    end
    function getSilenceControlledBatch(ping)
        if ping < 80 then
            return 500
        elseif ping < 150 then
            return 300
        elseif ping < 250 then
            return 100
        end
        return 50
    end
    function stopFarmOp()
        farmOpActive = false
        Core:StopWorker("Farms.FarmOp")
    end
end)
__ARASAKA_PART(7499, function()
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
end)
__ARASAKA_PART(7566, function()
    MainStrengthAdaptive=(function()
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
    mainStrengthState=MainStrengthAdaptive.New(os.clock())
    function resetMainStrengthController()
        mainStrengthState=MainStrengthAdaptive.New(os.clock())
    end
    function readMainStrengthPing()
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
end)
__ARASAKA_PART(9018, function()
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
end)
__ARASAKA_PART(9053, function()
    function getPromptWorldPosition(prompt)
        if not prompt or not prompt.Parent then return nil end
        local parent = prompt.Parent
        if parent:IsA("Attachment") then
            local bp = parent.Parent
            return (bp and bp:IsA("BasePart")) and bp.Position or nil
        end
        return parent:IsA("BasePart") and parent.Position or nil
    end
    function findNearestFarmPrompt(position, radius)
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
    function captureFarmContext(name)
        local snapshot=Core:CaptureTrainingReturn(player)
        if snapshot then snapshot.FarmName=tostring(name or "FARM");FarmResumeContext=snapshot end
    end
    RestoreFarmContext=function(abort)
        return Core:RestoreTrainingReturn(player,FarmResumeContext,abort)
    end
end)
__ARASAKA_PART(9092, function()
    farmCaptureConnections = setmetatable({}, {__mode = "k"})
    function attachFarmContextCapture(obj)
        if not obj:IsA("TextButton") or farmCaptureConnections[obj] then return end
        farmCaptureConnections[obj] = true
        local conn = obj.MouseButton1Down:Connect(function()
            local txt = tostring(obj.Text or "")
            if txt:find("OFF", 1, true) then
                captureFarmContext(txt:gsub("%s*:%s*OFF.*$", ""))
            end
        end)
    end
end)
__ARASAKA_PART(9103, function()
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
    farmPauseSnapshot = nil
end)
__ARASAKA_PART(9116, function()
    questReturnContext=nil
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

end)
__ARASAKA_PART(9132, function()
    function stopBossRuntimeForQuest()
        Core:SetBossInverted("Normal", false)
        disconnectBossDamageChecks()
        Core:StopWorker("Farms.BossPosition")
        Core:StopWorker("Farms.BossAttack")
        setNoclip(false)
    end
    function startBossRuntimeAfterQuest()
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
end)
__ARASAKA_PART(9156, function()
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
end)
__ARASAKA_PART(9220, function()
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
end)

__ARASAKA_CHAIN("farm_rebirth.lua")
