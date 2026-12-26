-- configuracoes.lua - Arasaka Premium tab file
    function System:Init()
        Utils.PerfBegin("OUTROS_UI")
    local outrosScroll = Instance.new("ScrollingFrame")
    outrosScroll.Name = "ArasakaSettingsScroll"
    outrosScroll:SetAttribute("ArasakaNativeScroll", true)
    outrosScroll.Size = UDim2.new(1, -20, 1, -10)
    outrosScroll.Position = UDim2.new(0, 10, 0, 5)
    outrosScroll.BackgroundTransparency = 1
    outrosScroll.BorderSizePixel = 0
    outrosScroll.Active = true
    outrosScroll.ScrollingEnabled = true
    outrosScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    outrosScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    outrosScroll.CanvasSize = UDim2.new()
    outrosScroll.ScrollBarThickness = UserInputService.TouchEnabled and 8 or 4
    outrosScroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
    local outrosLayout = Instance.new("UIListLayout", outrosScroll)
    outrosLayout.Padding = UDim.new(0, 6)
    outrosLayout.SortOrder = Enum.SortOrder.LayoutOrder
    local padding = Instance.new("UIPadding", outrosScroll)
    padding.PaddingBottom = UDim.new(0, 20)
    outrosScroll.Parent = tabOutros
    local function CriarBotaoOutros(texto, order)
        local btn = Instance.new("TextButton", outrosScroll)
        btn.LayoutOrder = order
        btn.Size = UDim2.new(1, -6, 0, 32)
        btn.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
        btn.BorderSizePixel = 0
        btn.Text = texto .. ": OFF 🔴"
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 11
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        return btn
    end
    local autoSpinWheelActive = false
    local sizeButton = Instance.new("TextButton", outrosScroll)
    sizeButton.Name = "ArasakaPanelSizeButton"
    sizeButton.LayoutOrder = 110
    sizeButton.Size = UDim2.new(1, -6, 0, 48)
    sizeButton.BackgroundColor3 = Color3.fromRGB(35, 25, 38)
    sizeButton.BorderSizePixel = 0
    sizeButton.TextColor3 = Color3.fromRGB(245, 225, 225)
    sizeButton.Font = Enum.Font.GothamBold
    sizeButton.TextSize = 13
    Instance.new("UICorner", sizeButton).CornerRadius = UDim.new(0, 6)
    local sizeNames = {"MENOR", "NORMAL", "MAIOR"}
    local function refreshSizeButton()
        sizeButton.Text = "TAMANHO DO PAINEL: " .. sizeNames[Core.PanelSizeMode]
    end
    Core:TrackConnection("UI", sizeButton.Activated:Connect(function()
        playClickSound()
        Core.PanelSizeMode=Core.PanelSizeMode%3+1;Core.UpdatePanelSize()
        refreshSizeButton()
    end))
    refreshSizeButton()
    -- Panel size preserves the original controls and text layout.
    ;(function()
        local hiddenHud,hiddenList=false,false
        local savedHud=setmetatable({},{__mode="k"})
        local savedList=nil
        local starter=game:GetService("StarterGui")
        local hudButton=CriarBotaoOutros("OCULTAR HUD DO TOPO",150)
        local listButton=CriarBotaoOutros("OCULTAR CLASSIFICAÇÃO",160)
		local function paint()
            hudButton.Text="OCULTAR HUD DO TOPO: "..(hiddenHud and"ON 🟢"or"OFF 🔴")
            listButton.Text="OCULTAR CLASSIFICAÇÃO: "..(hiddenList and"ON 🟢"or"OFF 🔴")
            hudButton.BackgroundColor3=hiddenHud and Color3.fromRGB(40,160,40)or Color3.fromRGB(180,30,30)
            listButton.BackgroundColor3=hiddenList and Color3.fromRGB(40,160,40)or Color3.fromRGB(180,30,30)
        end
        local function restoreHud()
            for object,visible in pairs(savedHud)do if object.Parent then object.Visible=visible end end
            table.clear(savedHud)
        end
        local function applyHud()
            local pg=player:FindFirstChild("PlayerGui")
            local gameGui=pg and pg:FindFirstChild("gameGui")
            local menu=gameGui and gameGui:FindFirstChild("hudNewMenu")
            local top=menu and menu:FindFirstChild("Top")
            local slots=top and top:FindFirstChild("InfoSlots")
            if slots and slots:IsA("GuiObject")then
                if savedHud[slots]==nil then savedHud[slots]=slots.Visible end
                slots.Visible=false
            end
        end
        Core:TrackConnection("StatsVisibility",hudButton.Activated:Connect(function()
            playClickSound();hiddenHud=not hiddenHud
            if hiddenHud then applyHud()else restoreHud()end;paint()
        end))
        Core:TrackConnection("StatsVisibility",listButton.Activated:Connect(function()
            playClickSound()
            if not hiddenList then
                local ok,visible=pcall(function()return starter:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)end)
                if not ok then return end
                local changed=pcall(function()starter:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)end)
                if changed then savedList=visible;hiddenList=true end
            else
                local changed=pcall(function()starter:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,savedList)end)
                if changed then hiddenList=false;savedList=nil end
            end
            paint()
        end))
        Core:StartWorker("UI.StatsVisibility",function(alive)
            while alive()do if hiddenHud then pcall(applyHud)end;task.wait(.3)end
        end)
        Core:AddCleanup("StatsVisibility",function()
            Core:StopWorker("UI.StatsVisibility");restoreHud()
            if hiddenList and savedList~=nil then pcall(function()starter:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,savedList)end)end
            hiddenHud,hiddenList=false,false;paint()
        end)
        paint()
    end)()

-- Gym Mastery: real activity and server-replicated progress only.
;(function()
 tabIcons["Mastery"]="🏅"
 local tab=CriarAba("Mastery","MASTERY")
 local scroll=Instance.new("ScrollingFrame",tab)
 scroll.Name="MasteryScroll";scroll.Size=UDim2.fromScale(1,1);scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0
 scroll.Active=true;scroll.ScrollingEnabled=true;scroll.ScrollingDirection=Enum.ScrollingDirection.Y;scroll.ScrollBarThickness=6
 scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.CanvasSize=UDim2.new()
 local layout=Instance.new("UIListLayout",scroll);layout.Padding=UDim.new(0,10);layout.SortOrder=Enum.SortOrder.LayoutOrder
 local pad=Instance.new("UIPadding",scroll);pad.PaddingTop=UDim.new(0,12);pad.PaddingBottom=UDim.new(0,16);pad.PaddingLeft=UDim.new(0,12);pad.PaddingRight=UDim.new(0,12)
 local function label(text,height,order)
  local o=Instance.new("TextLabel",scroll);o.Size=UDim2.new(1,-8,0,height);o.BackgroundTransparency=1;o.Text=text;o.TextSize=15;o.TextWrapped=true
  o.Font=Enum.Font.Gotham;o.TextColor3=Color3.fromRGB(225,225,230);o.TextXAlignment=Enum.TextXAlignment.Left;o.LayoutOrder=order;o.AutoLocalize=false
  return o
 end
 local heading=label("MASTERY // GRANDMASTER",32,1);heading.Font=Enum.Font.GothamBold;heading.TextColor3=Color3.fromRGB(240,60,80)
 label("Completa os cinco níveis das academias 1 a 7, treinando em cada local até conquistar Grandmaster’s Might: +50% de ganho de força. Respeita o tempo real exigido pelo jogo.",86,2)
 local button=Instance.new("TextButton",scroll);button.Name="AutoMastery";button.LayoutOrder=3;button.Size=UDim2.new(1,-8,0,46)
 button.Text="AUTO MASTERY: OFF 🔴";button.Font=Enum.Font.GothamBold;button.TextSize=15;button.TextColor3=Color3.new(1,1,1)
 button.BackgroundColor3=Color3.fromRGB(180,30,45);button.BorderSizePixel=0;button.AutoLocalize=false
 Instance.new("UICorner",button).CornerRadius=UDim.new(0,8)
 local status=label("Desativado.",64,4)
 local ok,config=pcall(function()return require(ReplicatedStorage.shared.config.GymMasteryConfig)end)
 if not ok then status.Text="Mastery indisponível nesta experiência.";button.Active=false;return end
 local data=require(ReplicatedStorage.packages.ReplicatorClient).get("Data")
 local env=(getgenv and getgenv())or _G
 local previousMastery=env.ArasakaMastery
 if previousMastery then previousMastery.Enabled=false;previousMastery.Alive=false end
 local A={Alive=true,Enabled=false,Busy=false};env.ArasakaMastery=A
 local function farmActive()
  for _,name in ipairs({"Farms.TargetRebirth","Farms.CustomRebirth","Farms.AutoReps","Farms.AutoUnified","Farms.Overlord","Farms.FarmOp","Farms.MainStrengthOp"})do
   if Core:IsWorkerRunning(name)then return true end
  end
  return false
 end
 local titles={Frost="Gelo",Mythical="Mítica",Eternal="Eterna",Legends="Lendas",Jungle="Selva",Industrial="Industrial",ZeroDegrees="Zero Graus"}
 local rows={}
 for i,id in ipairs(config.ORDER)do rows[id]=label(i.." // "..titles[id],48,4+i)end
 local function read()return config.Normalize(data:TryIndex({"gymMastery"}))end
 local function char()
  local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
  if h and h.Health>0 and r then return c,h,r end
 end
 local train
 local nextRespawnSpot=0
 local function performTravel(mapName,expectedGym,alternate)
  local circles=workspace:FindFirstChild("areaCircles");local circle
  if circles then for _,o in ipairs(circles:GetChildren())do local name=o:FindFirstChild("areaName");if name and name.Value==mapName and o:FindFirstChild("circleInner")then
    local _,_,rootPart=char()
    if not circle or(rootPart and(o.circleInner.Position-rootPart.Position).Magnitude<(circle.circleInner.Position-rootPart.Position).Magnitude)then circle=o end
   end end end
  assert(circle,"Portal não encontrado: "..tostring(mapName))
  local c,h,r=char();assert(c,"Personagem indisponível para viajar")
  if expectedGym and player:GetAttribute(config.CURRENT_GYM_ATTRIBUTE)==expectedGym then return end
  h.Sit=false;h.Jump=true;task.wait(.25)
  r.CFrame=circle.circleInner.CFrame+Vector3.new(0,3,0);r.AssemblyLinearVelocity=Vector3.zero;task.wait(.5)
  local result=ReplicatedStorage.rEvents.areaTravelRemote:InvokeServer("travelToArea",circle)
  assert(result==true or result=="local","O jogo recusou a viagem para "..mapName)
  local deadline=os.clock()+6
  repeat
   if expectedGym and(A.Enabled or Core.MasteryReturning)and A.Alive and train then pcall(train)end
   task.wait(.2)
  until not expectedGym or player:GetAttribute(config.CURRENT_GYM_ATTRIBUTE)==expectedGym or(not A.Enabled and not Core.MasteryReturning)or not A.Alive or os.clock()>=deadline
  if expectedGym then
   assert(player:GetAttribute(config.CURRENT_GYM_ATTRIBUTE)==expectedGym,"O jogo não reconheceu a academia "..mapName)
   if alternate then
    c,h,r=char()
    if c then
     local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={c};params.RespectCanCollide=true
     nextRespawnSpot=nextRespawnSpot+1
     local offsets={Vector3.new(24,0,18),Vector3.new(-24,0,18),Vector3.new(18,0,-24)}
     for i=1,#offsets do
      local offset=offsets[(nextRespawnSpot+i-2)%#offsets+1]
      local origin=r.Position+offset+Vector3.new(0,35,0)
      local hit=workspace:Raycast(origin,Vector3.new(0,-90,0),params)
      if hit and hit.Normal.Y>.65 and hit.Instance.CanCollide then r.CFrame=CFrame.new(hit.Position+Vector3.new(0,h.HipHeight+r.Size.Y*.5+1,0));r.AssemblyLinearVelocity=Vector3.zero;break end
     end
    end
   end
  end
 end
 local function travel(...)
  Core.MasteryTravelling=true
  local ok,err=pcall(performTravel,...)
  Core.MasteryTravelling=false
  if not ok then error(err,0)end
 end
 local function selected(s)
  for _,id in ipairs(config.ORDER)do if s.Levels[id]<config.MAX_LEVEL then return id end end
 end
 train=function()
  if not A.Alive or not A.Enabled or not Core:IsAlive() or env.ArasakaMastery~=A or Core.MasteryReturning then return false end
  if Core.QuestFarmPaused or Core.QuestAgilityTrainingPaused or Core.BossFarmPaused or Core.HarvestActionBusy or Core.HarvestBossBusy then return false end
  local c,h=char();if not c then return false end
  -- Active farms own their tools and training; Mastery only observes progress.
  for _,name in ipairs({"Farms.TargetRebirth","Farms.CustomRebirth","Farms.AutoReps","Farms.AutoUnified","Farms.Overlord","Farms.FarmOp","Farms.MainStrengthOp"})do
   if Core:IsWorkerRunning(name)then return true end
  end
  local tool = Core:EnsureFarmTrainingTool(player)
  local machine=player:FindFirstChild("machineInUse")
  local belt=player:FindFirstChild("treadmillInUse")
  if belt and belt.Value then return true end
  if h.SeatPart or c:GetAttribute("MachineStandingMount")==true or(machine and machine.Value)then
   local event=player:FindFirstChild("muscleEvent");if event then event:FireServer("rep",machine and machine.Value or h.SeatPart)end
   return true
  end
  if not tool or tool.Name:lower()=="punch" then return false end
  A.TrainingTool=tool
  tool:Activate()
  local event=player:FindFirstChild("muscleEvent");if event then event:FireServer("rep")end
  return true
 end
		local function paint()
  button.Text=A.Enabled and"AUTO MASTERY: ON 🟢"or"AUTO MASTERY: OFF 🔴"
  button.BackgroundColor3=A.Enabled and Color3.fromRGB(40,140,60)or Color3.fromRGB(180,30,45)
 end
 function A.Stop()
  A.Enabled=false
  if A.TrainingTool and A.TrainingTool.Parent and not farmActive() then pcall(function()A.TrainingTool:Deactivate()end)end
  A.TrainingTool=nil
  paint();if A.Busy then status.Text="Parando // restaurando local anterior…"end
 end
 function A.Start()
  if A.Busy or not A.Alive then return end
  local harvest=env.ArasakaHarvestQuests
  if Core.QuestFarmPaused or Core.QuestAgilityTrainingPaused or Core.BossFarmPaused or Core.HarvestActionBusy or Core.HarvestBossBusy then
   A.Enabled=true;A.Busy=true;paint();status.Text="Aguardando a ação atual retornar ao treino para iniciar Maestria…"
   task.spawn(function()
    while A.Alive and A.Enabled and Core:IsAlive()and(Core.QuestFarmPaused or Core.QuestAgilityTrainingPaused or Core.BossFarmPaused or Core.HarvestActionBusy or Core.HarvestBossBusy)do task.wait(.2)end
    A.Busy=false
    if A.Alive and A.Enabled and Core:IsAlive()then A.Enabled=false;A.Start()else A.Enabled=false;paint()end
   end)
   return
  end
  local c,h,r=char();if not c then status.Text="Aguardando personagem.";return end
  local home=r.CFrame;local homeGym=player:GetAttribute(config.CURRENT_GYM_ATTRIBUTE);local homeMap=homeGym and config.GYMS[homeGym]and config.GYMS[homeGym].MapName or "Beach";local originalTool=c:FindFirstChildOfClass("Tool")
  local homeContext=Core:CaptureTrainingReturn(player)
  if not homeContext then status.Text="Não foi possível registrar o local anterior.";return end
  if not farmActive() then Core:BeginFarmTraining(player) end
  A.Enabled=true;A.Busy=true;Core.MasteryRunning=true;paint()
  task.spawn(function()
   local restored=false
   local success,err=pcall(function()
    local current,lastProgress,lastAt
    local travelFailures=0;local respawned=false;local previousCharacter=c
    while A.Alive and A.Enabled and Core:IsAlive()do
     if Core.QuestFarmPaused or Core.QuestAgilityTrainingPaused or Core.BossFarmPaused or Core.HarvestActionBusy or Core.HarvestBossBusy then
      status.Text="Missão em andamento // Maestria retoma no mesmo ponto após o retorno"
      lastAt=os.clock();task.wait(.2);continue
     end
     local readOk,s=pcall(read)
     if not readOk then
      status.Text="Aguardando atualização do progresso // Auto Mastery continua ativo."
      task.wait(2);continue
     end
     local id=selected(s)
     if not id then status.Text="Concluído // sete academias no nível 5. Grandmaster’s Might desbloqueado!";break end
     c,h,r=char()
     if not c then status.Text="Aguardando renascimento do personagem…";current=nil;respawned=true;task.wait(.5);continue end
     if c~=previousCharacter then previousCharacter=c;current=nil;respawned=true end
     if current~=id then
      if not A.Enabled or not A.Alive then break end
      status.Text="Indo para "..titles[id].." // próxima academia pendente."
      local moved,moveError=pcall(travel,config.GYMS[id].MapName,id,respawned)
      if not A.Enabled or not A.Alive then break end
      if not moved then
       current=nil;travelFailures+=1;A.LastTravelError=tostring(moveError)
       local now=char();if not now or now~=c then respawned=true end
       status.Text="Aguardando acesso ao portal "..titles[id].." // tentando novamente.\n"..tostring(moveError):sub(1,180)
       task.wait(math.min(10,travelFailures*2));continue
      end
      -- Commit the target only AFTER the game confirms arrival.
      current=id;Core.MasteryTargetGym=id;lastProgress=s.Seconds[id];lastAt=os.clock();travelFailures=0;respawned=false;A.LastTravelError=nil
     end
     local trained,trainError=pcall(train)
     if not trained then
      status.Text="Aguardando ferramenta de treino // Auto Mastery continua ativo."
      A.LastTrainingError=tostring(trainError);task.wait(2);continue
     end
     status.Text=string.format("%s // nível %d/5 // %s de %s\nTreinando; ao completar, segue para a próxima academia.",titles[id],s.Levels[id],config.FormatTime(s.Seconds[id]),config.FormatTime(config.Threshold(id,5)))
     if s.Seconds[id]>lastProgress then lastProgress=s.Seconds[id];lastAt=os.clock()end
     if os.clock()-lastAt>30 then
      if player:GetAttribute(config.CURRENT_GYM_ATTRIBUTE)~=id then
       current=nil
       status.Text="Fora da academia "..titles[id].." // retornando ao portal."
      else
       status.Text="Aguardando progresso em "..titles[id].." // mantendo o farm ativo."
      end
      lastAt=os.clock()
     end
     task.wait(.25)
    end
   end)
   if not Core:IsAlive() or not A.Alive or env.ArasakaMastery~=A then return end
   A.Stop()
   -- Returning restores position/tool only; never replay saved training activation.
   homeContext.Expected=false
   while Core:IsAlive()and(Core.QuestFarmPaused or Core.QuestAgilityTrainingPaused or Core.BossFarmPaused or Core.HarvestActionBusy or Core.HarvestBossBusy)do
    status.Text="Aguardando retorno da quest para restaurar o local anterior…";task.wait(.2)
   end
   if not Core:IsAlive() or not A.Alive or env.ArasakaMastery~=A then return end
   Core.MasteryReturning=true
   local travelOk,travelError=pcall(travel,homeMap,homeGym)
   if not travelOk then warn("[ARASAKA MASTERY RETURN PORTAL]",travelError)end
   local returnOk,returnResult=pcall(function()Core.MasteryReturning=true;return Core:RestoreTrainingReturn(player,homeContext,function()return not Core:IsAlive()end)end)
   restored=returnOk and returnResult==true
   if not restored then
    c,h,r=char();if c then h:UnequipTools();h.Sit=false;h.Jump=true;task.wait(.2);r.CFrame=home;r.AssemblyLinearVelocity=Vector3.zero;if originalTool and originalTool.Parent then h:EquipTool(originalTool)end end
   end
   Core.MasteryReturning=false;Core.MasteryTargetGym=nil;A.Busy=false;Core.MasteryRunning=false
   if not success then status.Text="Interrompido: "..tostring(err);warn("[ARASAKA MASTERY]",err)
   elseif status.Text:find("Parando",1,true)then status.Text="Desativado // retorno ao treino anterior solicitado."end
  end)
 end
 Core:TrackConnection("UI",button.Activated:Connect(function()playClickSound();if A.Enabled then A.Stop()else A.Start()end end))
 Core:AddCleanup("Mastery",function()A.Alive=false;A.Stop();if env.ArasakaMastery==A then env.ArasakaMastery=nil end end)
 Core:StartWorker("UI.MasteryProgress",function(alive)
  while alive()and A.Alive do
   if not tab.Visible then task.wait(2);continue end
   local ok,s=pcall(read)
   if ok then for i,id in ipairs(config.ORDER)do rows[id].Text=string.format("%d // %s · NÍVEL %d/5\n%s / %s",i,titles[id],s.Levels[id],config.FormatTime(s.Seconds[id]),config.FormatTime(config.Threshold(id,5)))end end
   task.wait(1)
  end
 end)
end)()

;(function()
 tabIcons["Status"]="📊"
 local tab=CriarAba("Status","STATUS")
 local chosen=player
 local page=Instance.new("Frame",tab);page.Size=UDim2.fromScale(1,1);page.BackgroundTransparency=1
 local function text(parent,value,pos,size,fontSize)
  local o=Instance.new("TextLabel",parent);o.Text=value;o.Position=pos;o.Size=size;o.TextSize=fontSize or 15;o.Font=Enum.Font.GothamBold;o.TextColor3=Color3.fromRGB(235,235,240);o.BackgroundTransparency=1;o.TextXAlignment=Enum.TextXAlignment.Left;o.TextWrapped=true;o.AutoLocalize=false;return o
 end
 local title=text(page,"STATUS // JOGADOR",UDim2.fromOffset(12,4),UDim2.new(1,-24,0,30),17)
 title.TextColor3=Color3.fromRGB(240,60,80)
 local function button(name,x)
  local o=Instance.new("TextButton",page);o.Text=name;o.Position=UDim2.new(x,12,0,40);o.Size=UDim2.new(.5,-18,0,40);o.TextSize=15;o.Font=Enum.Font.GothamBold;o.TextColor3=Color3.new(1,1,1);o.BackgroundColor3=Color3.fromRGB(31,30,35);o.BorderSizePixel=0;o.AutoLocalize=false;Instance.new("UICorner",o).CornerRadius=UDim.new(0,8);return o
 end
 local mine=button("EU",0);local people=button("JOGADORES",.5)
 local function scrolling(name)
  local o=Instance.new("ScrollingFrame",page);o.Name=name;o.Position=UDim2.fromOffset(12,90);o.Size=UDim2.new(1,-24,1,-100);o.BackgroundTransparency=1;o.BorderSizePixel=0;o.Active=true;o.ScrollingEnabled=true;o.ScrollingDirection=Enum.ScrollingDirection.Y;o.ScrollBarThickness=6;o.AutomaticCanvasSize=Enum.AutomaticSize.Y;o.CanvasSize=UDim2.new()
  local l=Instance.new("UIListLayout",o);l.Padding=UDim.new(0,8);l.SortOrder=Enum.SortOrder.LayoutOrder
  local pad=Instance.new("UIPadding",o);pad.PaddingBottom=UDim.new(0,12)
  return o
 end
 local stats=scrolling("PlayerStatsScroll");local users=scrolling("StatusPlayersScroll");users.Visible=false
 local identity=Instance.new("Frame",stats);identity.Name="StatusIdentity";identity.Size=UDim2.new(1,-8,0,70);identity.BackgroundColor3=Color3.fromRGB(24,23,29);identity.BorderSizePixel=0;identity.LayoutOrder=0
 Instance.new("UICorner",identity).CornerRadius=UDim.new(0,9)
 local avatar=Instance.new("ImageLabel",identity);avatar.Size=UDim2.fromOffset(48,48);avatar.Position=UDim2.fromOffset(10,10);avatar.BackgroundTransparency=1;Instance.new("UICorner",avatar).CornerRadius=UDim.new(1,0)
 local who=text(identity,"",UDim2.fromOffset(70,6),UDim2.new(1,-80,0,58),15)
 local fields={
  {"💪 Força","Strength"},{"🛡️ Durabilidade","Durability"},{"⚡ Agilidade","Agility"},
  {"⚔️ Kills totais","Kills"},{"😇 Good Karma","goodKarma"},{"😈 Bad Karma","evilKarma"},
  {"🔄 Renascimentos","Rebirths"},{"🥊 Brawls","Brawls"},{"👑 Tempo de Muscle King","muscleKingTime"},
 }
 local rows={}
 for i,f in ipairs(fields)do
  local card=Instance.new("Frame",stats);card.Name="Status_"..f[2];card.Size=UDim2.new(1,-8,0,72);card.BackgroundColor3=Color3.fromRGB(24,23,29);card.BorderSizePixel=0;card.LayoutOrder=i
  Instance.new("UICorner",card).CornerRadius=UDim.new(0,8)
  text(card,f[1],UDim2.fromOffset(12,5),UDim2.new(1,-24,0,24),14)
  local value=text(card,"—",UDim2.fromOffset(12,32),UDim2.new(1,-24,0,32),16)
  rows[i]={card=card,value=value}
 end
 local function full(value)
  local n=tonumber(value);if not n or n~=n or math.abs(n)==math.huge then return "Não disponível"end
  local raw=string.format("%.0f",n)
  local sign=raw:sub(1,1)=="-"and"-"or"";if sign~=""then raw=raw:sub(2)end
  return sign..raw:reverse():gsub("(%d%d%d)","%1."):reverse():gsub("^%.","")
 end
 local function read(p,key)
  if not p or p.Parent~=Players then return nil end
  local root=p:FindFirstChild(key);if root and root:IsA("ValueBase")then return root.Value end
  local leader=p:FindFirstChild("leaderstats");local stat=leader and leader:FindFirstChild(key)
  if stat and stat:IsA("ValueBase")then return stat.Value end
 end
 local function show(p)
  chosen=p or player;stats.Visible=true;users.Visible=false;stats.CanvasPosition=Vector2.zero
  mine.BackgroundColor3=chosen==player and Color3.fromRGB(160,27,46)or Color3.fromRGB(31,30,35)
  people.BackgroundColor3=chosen~=player and Color3.fromRGB(160,27,46)or Color3.fromRGB(31,30,35)
  who.Text=chosen.DisplayName.." (@"..chosen.Name..")"..(chosen==player and" (eu)"or"")
  avatar.Image="rbxthumb://type=AvatarHeadShot&id="..chosen.UserId.."&w=150&h=150"
 end
 local function rebuild()
  for _,o in ipairs(users:GetChildren())do if o:IsA("GuiObject")then o:Destroy()end end
  local list=Players:GetPlayers();table.sort(list,function(a,b)return a.Name:lower()<b.Name:lower()end)
  for i,p in ipairs(list)do
   local row=Instance.new("TextButton",users);row.Name="StatusPlayerChoice";row.Text="";row.Size=UDim2.new(1,-8,0,64);row.BackgroundColor3=Color3.fromRGB(24,23,29);row.BorderSizePixel=0;row.LayoutOrder=i;Instance.new("UICorner",row).CornerRadius=UDim.new(0,8)
   local image=Instance.new("ImageLabel",row);image.Position=UDim2.fromOffset(8,10);image.Size=UDim2.fromOffset(42,42);image.BackgroundTransparency=1;image.Image="rbxthumb://type=AvatarHeadShot&id="..p.UserId.."&w=150&h=150";Instance.new("UICorner",image).CornerRadius=UDim.new(1,0)
   text(row,p.DisplayName.."\n@"..p.Name..(p==player and" (eu)"or""),UDim2.fromOffset(62,4),UDim2.new(1,-74,1,-8),14)
   row.Activated:Connect(function()show(p)end)
  end
 end
 Core:TrackConnection("UI",mine.Activated:Connect(function()playClickSound();show(player)end))
 Core:TrackConnection("UI",people.Activated:Connect(function()playClickSound();rebuild();stats.Visible=false;users.Visible=true;mine.BackgroundColor3=Color3.fromRGB(31,30,35);people.BackgroundColor3=Color3.fromRGB(160,27,46)end))
 Core:TrackConnection("UI",Players.PlayerAdded:Connect(function()if users.Visible then rebuild()end end))
 Core:TrackConnection("UI",Players.PlayerRemoving:Connect(function(p)if chosen==p then show(player)end;if users.Visible then task.defer(rebuild)end end))
 show(player)
 Core:StartWorker("UI.PlayerStatus",function(alive)
  local measure=game:GetService("TextService")
  while alive()do
   if not tab.Visible then task.wait(2);continue end
   if chosen.Parent~=Players then show(player)end
   for i,f in ipairs(fields)do
    local value=read(chosen,f[2]);local formatted=full(value)
    if f[2]=="muscleKingTime"and tonumber(value)then
     local seconds=math.max(0,math.floor(tonumber(value)))
     formatted=full(seconds).." segundos\n"..math.floor(seconds/86400).." dias, "..math.floor(seconds/3600)%24 .." horas, "..math.floor(seconds/60)%60 .." minutos e "..seconds%60 .." segundos"
    end
    local row=rows[i];row.value.Text=formatted
    local width=math.max(80,row.value.AbsoluteSize.X)
    local height=math.max(32,measure:GetTextSize(formatted,row.value.TextSize,row.value.Font,Vector2.new(width,100000)).Y+6)
    row.value.Size=UDim2.new(1,-24,0,height);row.card.Size=UDim2.new(1,-8,0,40+height)
   end
   task.wait(1)
  end
 end)
end)()

    local btnSpinWheel = CriarBotaoOutros("GIRAR ROLETA 🎰", 210)

 ;(function()
    tabIcons["Quests"] = "📜"
    local questTab = CriarAba("Quests", "QUEST")
    local RS = game:GetService("ReplicatedStorage")
    local me = player
    local alive, busy = true, false
    local states = {}
    local colors = {bg=Color3.fromRGB(15,16,20), card=Color3.fromRGB(25,27,33), red=Color3.fromRGB(196,38,52), green=Color3.fromRGB(43,145,76), muted=Color3.fromRGB(180,184,194)}
    local scroll = Instance.new("ScrollingFrame")
    scroll.Name="PetSlotQuestList"; scroll.Size=UDim2.new(1,-12,1,-12); scroll.Position=UDim2.fromOffset(6,6)
    scroll.BackgroundTransparency=1; scroll.BorderSizePixel=0; scroll.ScrollBarThickness=5
    scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y; scroll.CanvasSize=UDim2.new(); scroll.ScrollingDirection=Enum.ScrollingDirection.Y; scroll.Parent=questTab
    local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,8); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Parent=scroll
    local function makeLabel(parent,text,size,pos,height,font,color)
        local x=Instance.new("TextLabel"); x.BackgroundTransparency=1; x.Position=pos; x.Size=UDim2.new(1,-20,0,height)
        x.Text=text; x.TextColor3=color or Color3.new(1,1,1); x.TextSize=size; x.Font=font or Enum.Font.Gotham; x.TextXAlignment=Enum.TextXAlignment.Left; x.Parent=parent; return x
    end
    local specs={
        {id="Industrial", chainName="Industrial Gains", npcName="Industrial Foreman", areaName="Industrial Gym", portalReq=150, slotAttr="IndustrialPetSlot", title="INDUSTRIAL // +1 PET SLOT"},
        {id="Glacial", chainName="Zero Degrees Training", npcName="Frost Warden", areaName="ZeroDegreesGym", portalReq=300, slotAttr="ZeroDegreesPetSlot", title="GLACIAL // +1 PET SLOT"},
    }
    local function setStatus(st,text) st.status.Text=text end
    local function countRebirths()
        local ls=me:FindFirstChild("leaderstats"); local v=ls and (ls:FindFirstChild("Rebirths") or ls:FindFirstChild("Rebirth"))
        return v and tonumber(v.Value) or 0
    end
    local function waitFor(check,seconds,st,token)
        local endAt=os.clock()+(seconds or 5)
        repeat
            if not alive or not st.enabled or st.token~=token then return false end
            if check() then return true end
            task.wait(.1)
        until os.clock()>=endAt
        return check()
    end
    local function questData(spec)
        local story=RS:FindFirstChild("shared") and RS.shared:FindFirstChild("catalogs") and RS.shared.catalogs:FindFirstChild("Quests") and RS.shared.catalogs.Quests:FindFirstChild("Story Quests")
        local chain=story and story:FindFirstChild(spec.chainName)
        local quests=chain and chain:FindFirstChild("Quests")
        local playerQuests=me:FindFirstChild("Quests")
        local activeFolder=playerQuests and playerQuests:FindFirstChild("Story Quests")
        local completed=playerQuests and playerQuests:FindFirstChild("completedQuests") and playerQuests.completedQuests:FindFirstChild(spec.chainName)
        return chain,quests,activeFolder,completed
    end
    local function stageDone(completed,index)
        local flag=completed and completed:FindFirstChild(tostring(index)); return flag and flag:IsA("BoolValue") and flag.Value==true
    end
    local function activeFor(activeFolder,stage)
        if not activeFolder then return nil end
        for _,q in ipairs(activeFolder:GetChildren()) do
            local original=q:FindFirstChild("originalQuest")
            if original and original.Value and (original.Value==stage or original.Value.Name==stage.Name) then return q end
        end
    end
    local function anyOtherActive(activeFolder,chainName)
        if not activeFolder then return nil end
        for _,q in ipairs(activeFolder:GetChildren()) do
            local original=q:FindFirstChild("originalQuest"); local value=original and original.Value
            local parent=value and value.Parent and value.Parent.Parent
            if value and (not parent or parent.Name~=chainName) then return q end
        end
    end
    local function getPortal(areaName)
        local circles=workspace:FindFirstChild("areaCircles")
        if circles then for _,circle in ipairs(circles:GetChildren()) do
            local name=circle:FindFirstChild("areaName")
            if name and name.Value==areaName and circle:FindFirstChild("circleInner") then return circle end
        end end
    end
    local function travelPortal(spec,st,token)
        local circle=getPortal(spec.areaName); assert(circle,"Portal não encontrado: "..spec.areaName)
        local char=me.Character; local hum=char and char:FindFirstChildOfClass("Humanoid"); local root=char and char:FindFirstChild("HumanoidRootPart")
        assert(hum and root and hum.Health>0,"Personagem indisponível")
        local mounted=hum.SeatPart~=nil or char:GetAttribute("MachineStandingMount")==true
        local machine=me:FindFirstChild("machineInUse"); mounted=mounted or (machine and machine.Value~=nil)
        if mounted then hum.Sit=false; hum.Jump=true; task.wait(.25) end
        root.CFrame=circle.circleInner.CFrame+Vector3.new(0,3,0); root.AssemblyLinearVelocity=Vector3.zero; task.wait(.5)
        local remote=RS:WaitForChild("rEvents"):WaitForChild("areaTravelRemote")
        local result=remote:InvokeServer("travelToArea",circle)
        assert(result==true or result=="local","Não foi possível entrar no portal "..spec.areaName)
        return waitFor(function() return true end,.2,st,token)
    end
    local function goNpc(spec,st,token)
        local folder=workspace:FindFirstChild("questsNpcs"); local npc=folder and folder:FindFirstChild(spec.npcName)
        assert(npc,"NPC não encontrado: "..spec.npcName)
        local link=npc:FindFirstChild("questLink"); assert(link and link.Value and link.Value.Name==spec.chainName,"Vínculo da quest não encontrado no NPC")
        local part=npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart or npc:FindFirstChild("Head") or npc:FindFirstChildWhichIsA("BasePart")
        assert(part,"Ponto de interação do NPC não encontrado")
        local char=me.Character; local hum=char and char:FindFirstChildOfClass("Humanoid"); local root=char and char:FindFirstChild("HumanoidRootPart")
        assert(hum and root and hum.Health>0,"Personagem indisponível")
        local mounted=hum.SeatPart~=nil or char:GetAttribute("MachineStandingMount")==true
        local machine=me:FindFirstChild("machineInUse"); mounted=mounted or (machine and machine.Value~=nil)
        if mounted then hum.Sit=false; hum.Jump=true; task.wait(.25) end
        root.CFrame=CFrame.new(part.Position+Vector3.new(0,0,3),part.Position); root.AssemblyLinearVelocity=Vector3.zero
        task.wait(.25)
        return link.Value
    end
    local function ensurePortalRebirths(spec,st,token)
        local current=countRebirths()
        while current<spec.portalReq do
            if not alive or not st.enabled or st.token~=token then return false end
            setStatus(st,"Liberando portal: "..current.."/"..spec.portalReq.." renascimentos")
            Core:TrainRebirthStep(me,4,"PetSlotQuest")
            local ready=Core:GetFarmRebirthProgress(me)
            if ready then Core:RequestFarmRebirth(me,RS.rEvents.rebirthRemote,"PetSlotQuest") end
            task.wait(.05); current=countRebirths()
        end
        return true
    end
    local function doChain(spec,st,token)
        local chain,stages,activeFolder,completed=questData(spec)
        assert(chain and stages and activeFolder and completed,"Dados da quest não carregaram")
        if not ensurePortalRebirths(spec,st,token) then return false end
        setStatus(st,"Entrando no portal "..spec.areaName.."..."); travelPortal(spec,st,token)
        for index=1,3 do
            if not alive or not st.enabled or st.token~=token then return false end
            if stageDone(completed,index) then continue end
            local stage=stages:FindFirstChild(tostring(index)); assert(stage,"Etapa "..index.." não encontrada")
            local reqFolder=stage:FindFirstChild("requirements"); local reqValue=reqFolder and reqFolder:FindFirstChild("Rebirths")
            local needed=reqValue and tonumber(reqValue.Value) or 0
            local activeQuest=activeFor(activeFolder,stage)
            if not activeQuest then
                local other=anyOtherActive(activeFolder,spec.chainName)
                assert(not other,"Conclua a quest ativa antes de iniciar "..spec.chainName)
                local npcChain=goNpc(spec,st,token)
                local ev=RS:WaitForChild("rEvents"):WaitForChild("questsEvent")
                local before=countRebirths(); ev:FireServer("createNewStoryQuest",npcChain)
                waitFor(function() activeQuest=activeFor(activeFolder,stage); return activeQuest~=nil end,6,st,token)
                assert(activeQuest,"O servidor não confirmou a etapa "..index)
                st.baseline=before
            end
            local progressValue=activeQuest:FindFirstChild("progress")
            local baseline=st.baseline or countRebirths()
            while alive and st.enabled and st.token==token do
                if stageDone(completed,index) then break end
                local progress=progressValue and tonumber(progressValue.Value)
                if not progress then progress=math.max(0,countRebirths()-baseline) end
                if progress>=needed then break end
                setStatus(st,"Etapa "..index.."/3 // renascimentos "..progress.."/"..needed)
                Core:TrainRebirthStep(me,4,"PetSlotQuest")
                local ready=Core:GetFarmRebirthProgress(me)
                if ready then Core:RequestFarmRebirth(me,RS.rEvents.rebirthRemote,"PetSlotQuest") end
                task.wait(.05)
            end
            if not alive or not st.enabled or st.token~=token then return false end
            if not stageDone(completed,index) then
                setStatus(st,"Resgatando recompensa da etapa "..index.."...")
                RS.rEvents.questsEvent:FireServer("collectQuest",activeQuest)
                waitFor(function() return stageDone(completed,index) or activeQuest.Parent==nil end,6,st,token)
                assert(stageDone(completed,index),"O servidor ainda não confirmou o resgate da etapa "..index)
            end
            st.baseline=nil
        end
        setStatus(st,"Quest concluída // recompensas resgatadas.")
        return true
    end
    local function start(st)
        if busy then setStatus(st,"A outra quest está usando o personagem."); return end
        busy=true; st.enabled=true; st.token+=1; local token=st.token; st.button.Text="PARAR QUEST"
        task.spawn(function()
            local saved=Core:CaptureTrainingReturn(me)
            Core.HarvestActionBusy=true
            local paused=PauseFarmsForQuest()
            local ok,err=false,nil
            if paused then
                ok,err=pcall(function() doChain(st.spec,st,token) end)
            else err="Não foi possível pausar a farm atual." end
            if paused then
                if saved then pcall(function() Core:RestoreTrainingReturn(me,saved,function() return not Core:IsAlive() end) end) end
                Core.HarvestActionBusy=false
                ResumeFarmsAfterQuest()
            else
                Core.HarvestActionBusy=false
            end
            busy=false; st.enabled=false; st.button.Text="INICIAR QUEST"
            if not ok then setStatus(st,"Falha: "..tostring(err)); warn("[ARASAKA PET SLOT QUEST]",err)
            elseif st.status.Text:find("Concluído",1,true)==nil and st.status.Text:find("concluída",1,true)==nil then setStatus(st,"Parada // personagem retornou à farm") end
        end)
    end
    for i,spec in ipairs(specs) do
        local card=Instance.new("Frame"); card.Name=spec.id.."QuestCard"; card.Size=UDim2.new(1,-8,0,136); card.BackgroundColor3=colors.card; card.BorderSizePixel=0; card.LayoutOrder=i; card.Parent=scroll
        Instance.new("UICorner",card).CornerRadius=UDim.new(0,8)
        makeLabel(card,spec.title,15,UDim2.fromOffset(10,7),24,Enum.Font.GothamBold)
        makeLabel(card,spec.id=="Industrial" and "Industrial Foreman • portal com 150 renascimentos" or "Frost Warden • portal Zero Degrees com 300 renascimentos",12,UDim2.fromOffset(10,33),20,Enum.Font.Gotham,colors.muted)
        local status=makeLabel(card,"Desativado",12,UDim2.fromOffset(10,57),23,Enum.Font.Gotham,colors.muted)
        local button=Instance.new("TextButton"); button.Size=UDim2.new(1,-20,0,34); button.Position=UDim2.new(0,10,1,-43); button.BackgroundColor3=colors.red; button.Text="INICIAR QUEST"; button.TextColor3=Color3.new(1,1,1); button.Font=Enum.Font.GothamBold; button.TextSize=12; button.Parent=card
        Instance.new("UICorner",button).CornerRadius=UDim.new(0,6)
        local st={spec=spec,status=status,button=button,enabled=false,token=0}; states[spec.id]=st
        Core:TrackConnection("UI",button.Activated:Connect(function()
            playClickSound()
            if st.enabled then st.enabled=false; st.token+=1; button.Text="PARANDO..."; setStatus(st,"Parando e retornando à farm...") else start(st) end
        end))
    end
    Core:AddCleanup("PetSlotQuests",function()
        alive=false
        for _,st in pairs(states) do st.enabled=false; st.token+=1 end
    end)
end)()


    local btnEatAllBoosts = CriarBotaoOutros("AUTO BOOSTS 💊", 220)

    ;(function()
      local button=CriarBotaoOutros("USAR TODOS PROTEIN EGG + TROPICAL SHAKE",230)
      button.LayoutOrder=230
      local running=false;local alive=true;local cancel=false
      Core:AddCleanup("BulkProteinTropical",function()alive=false;cancel=true end)
      Core:TrackConnection("UI",button.Activated:Connect(function()
       if running then cancel=true;button.Text="PARANDO CONSUMO...";return end
       running=true;cancel=false
       task.spawn(function()
        local ok,err=pcall(function()
         local folder=player:FindFirstChild("consumablesFolder")
         local events=game:GetService("ReplicatedStorage"):FindFirstChild("rEvents")
         local remote=events and events:FindFirstChild("consumeBoostEvent")
         assert(folder and remote,"Inventário ou evento indisponível")
         -- Consumption has no relation to gifting, isFortune, or item origin.
         local function inventory()
          local items={}
          for _,item in ipairs(folder:GetChildren())do
           if item:IsA("StringValue")and(item.Name=="Protein Egg"or item.Name=="Tropical Shake")then table.insert(items,item)end
          end
          return items
         end
         local confirmed=0;local attempts={}
         while alive and not cancel do
          local items=inventory()
          if #items==0 then button.Text="CONCLUÍDO // TODOS USADOS ("..confirmed..")";return end
          local attempted=false
          for _,item in ipairs(items)do
           if not alive or cancel then break end
           if item.Parent==folder and (attempts[item]or 0)<5 then
            attempted=true;attempts[item]=(attempts[item]or 0)+1
            button.Text="USANDO TODOS // RESTAM "..#inventory().." // CLIQUE PARA PARAR"
            remote:FireServer(item,1)
            local deadline=os.clock()+.4
            repeat task.wait(.05)until item.Parent~=folder or os.clock()>=deadline or not alive or cancel
            if item.Parent~=folder then confirmed+=1 end
           end
          end
          if not attempted then
           button.Text="JOGO NÃO CONFIRMOU "..#inventory().." ITENS // CLIQUE PARA TENTAR NOVAMENTE";return
          end
          task.wait(.5)
         end
         if alive then button.Text="CONSUMO PARADO // CLIQUE PARA USAR TODOS"end
        end)
        if not ok and alive then button.Text="FALHA AO USAR ITENS // TENTE NOVAMENTE";warn("[ARASAKA CONSUMIR TODOS]",err)end
        running=false
       end)
      end))
    end)()

    local btnAutoBesteira = CriarBotaoOutros("AUTO BESTEIRA 🍫", 240)
    local btnServerHop = CriarBotaoOutros("SERVIDOR COM MENOS PESSOAS 🌐", 310)
    local btnRejoin = CriarBotaoOutros("REJOIN 🔄", 320)
    local btnMelhorPing = CriarBotaoOutros("PROCURAR MELHOR PING 📡", 330)
    btnServerHop.Text = "SERVIDOR COM MENOS PESSOAS 🌐"
    btnRejoin.Text = "REJOIN 🔄"
    btnMelhorPing.Text = "PROCURAR MELHOR PING 📡"
    local testPrefsFile = "Arasaka_Premium_Crystal_Test_" .. tostring(player.UserId) .. ".json"
    local testPrefs = {saveConfig = true, autoRejoin = false}
    local rejoinStateFile="Arasaka_Rejoin_State_"..tostring(player.UserId)..".json"
    local function captureRejoinState()
        local bosses={};for name,value in pairs(BossSelection)do bosses[name]=value==true end
        local natalBosses={};for name,value in pairs(NatalBossSelection)do natalBosses[name]=value==true end
        local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart")
        local position=root and {root.CFrame:GetComponents()}or nil
        return {version=1,pending=true,userId=player.UserId,placeId=game.PlaceId,position=position,
            jobId=tostring(game.JobId),savedAt=os.time(),bosses=bosses,natalBosses=natalBosses,
            farms={boss=autoFarmActive,bossMode=bossEventMode,target=targetRebirthActive,
                targetValue=targetRebirthValue,custom=customRebirthActive,reps=autoRepsActive,
                unified=autoUnifiedFarmActive,pack=overlordRebirthActive,farmOp=farmOpActive,
                mainStrength=mainStrengthOpActive,controlledCycle=farmOpControlledCycle,locked=travarLocalActive}}
    end
    local function saveRejoinState()
        if type(writefile)~="function"then return false end
        local ok=pcall(function()writefile(rejoinStateFile,HttpService:JSONEncode(captureRejoinState()))end)
        if testPrefs.saveConfig and type(SalvarConfiguracaoPets)=="function"then pcall(SalvarConfiguracaoPets)end
        return ok
    end
    local savedRejoinState
    if type(readfile)=="function"then pcall(function()
        if type(isfile)=="function"and not isfile(rejoinStateFile)then return end
        local data=HttpService:JSONDecode(readfile(rejoinStateFile))
        if type(data)=="table"and data.pending==true and tonumber(data.userId)==player.UserId
            and tonumber(data.placeId)==game.PlaceId and os.time()-(tonumber(data.savedAt)or 0)<180 then savedRejoinState=data end
    end)end
    local function saveTestPrefs()
        if type(writefile) ~= "function" then return false end
        local ok = pcall(function()
            writefile(testPrefsFile, HttpService:JSONEncode(testPrefs))
        end)
        return ok
    end
    if type(readfile) == "function" then
        pcall(function()
            if type(isfile) == "function" and not isfile(testPrefsFile) then return end
            local loaded = HttpService:JSONDecode(readfile(testPrefsFile))
            if type(loaded) == "table" then
                if type(loaded.saveConfig)=="boolean" then testPrefs.saveConfig=loaded.saveConfig end
                if type(loaded.autoRejoin)=="boolean" then testPrefs.autoRejoin=loaded.autoRejoin end
            end
        end)
    end
    local btnSaveConfig = CriarBotaoOutros("SAVE CONFIG 💾", 340)
    local btnAutoRejoin = CriarBotaoOutros("AUTO REJOIN 🔄", 350)
    local function updateTestButtons()
        btnSaveConfig.Text = "SAVE CONFIG 💾: " .. (testPrefs.saveConfig and "ON 🟢" or "OFF 🔴")
        btnAutoRejoin.Text = "AUTO REJOIN 🔄: " .. (testPrefs.autoRejoin and "ON 🟢" or "OFF 🔴")
    end
    updateTestButtons()
    btnSaveConfig.Activated:Connect(function()
        testPrefs.saveConfig = not testPrefs.saveConfig
        local ok = saveTestPrefs()
        updateTestButtons()
        if not ok then warn("[ARASAKA][SAVE] Executor sem writefile ou falha ao salvar") end
    end)
    btnAutoRejoin.Activated:Connect(function()
        testPrefs.autoRejoin = not testPrefs.autoRejoin
        local saved=saveTestPrefs()
        updateTestButtons()
        if not saved then warn("[ARASAKA][REJOIN] Nao foi possivel salvar a preferencia")end
    end)
    local rejoinPending,rejoinRetryCount=false,0
    local requestAutoRejoin
    local function restoreSavedFarms(state)
        local farms=type(state.farms)=="table"and state.farms or{}
        if type(state.position)=="table"and #state.position==12 then
            local deadline=os.clock()+10;local root
            repeat local char=player.Character;root=char and char:FindFirstChild("HumanoidRootPart");if not root then task.wait(.1)end until root or os.clock()>=deadline
            if root then pcall(function()root.CFrame=CFrame.new(table.unpack(state.position));root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero end)end
        end
        if type(state.bosses)=="table"then for name,value in pairs(state.bosses)do if BossSelection[name]~=nil then BossSelection[name]=value==true end end end
        if type(state.natalBosses)=="table"then for name,value in pairs(state.natalBosses)do if NatalBossSelection[name]~=nil then NatalBossSelection[name]=value==true end end end
        refreshBossConfigButtonText()
        farmOpControlledCycle=farms.controlledCycle~=false
        if farms.reps then autoRepsActive=true;btnRepsOnly.Text="MY FORCA: ON";startAutoRepsWorker()end
        if farms.unified then autoUnifiedFarmActive=true;btnUnifiedFarm.Text="FORCA + REBIRTH: ON";startUnifiedFarmWorker()end
        if farms.target and tonumber(farms.targetValue)and tonumber(farms.targetValue)>0 then
            targetRebirthValue=tonumber(farms.targetValue);targetRebirthActive=true
            targetRebirthButton.Text="AUTO REBIRTH TARGET: ON";startTargetRebirthWorker()
        end
        if farms.custom then customRebirthActive=true;btnCustomRebirthToggle.Text="CUSTOM REBIRTH AUTO: ON";startCustomRebirthWorker()end
        if farms.pack then overlordRebirthActive=true;PackTeam.SetActive(true);startOverlordWorker()end
        if farms.farmOp then farmOpActive=true;btnFarmOp.Text="CICLO CONTROLADOR: ON";startFarmOp()end
        if farms.mainStrength then mainStrengthOpActive=true;btnMainStrengthOp.Text="MAX FORCA: ON";startMainStrengthOp()end
        if farms.locked then
            local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart")
            if root then travarLocalActive=true;lockedCFrame=root.CFrame;btnTravarLocal.Text="TRAVAR LOCAL: ON";lockConnection=RunService.RenderStepped:Connect(function()
                local c=player.Character;local r=c and c:FindFirstChild("HumanoidRootPart")
                if not travarLocalActive or not Core:IsAlive()then if lockConnection then lockConnection:Disconnect();lockConnection=nil end;return end
                if r and lockedCFrame then r.CFrame=lockedCFrame;r.AssemblyLinearVelocity=Vector3.zero;r.AssemblyAngularVelocity=Vector3.zero end
            end)end
        end
        if farms.boss then bossEventMode=type(farms.bossMode)=="string"and farms.bossMode or"Normal";toggleBossMode(bossEventMode)end
    end
    local function launchRejoin(isAutomatic)
        if rejoinPending then return end
        local saved=saveRejoinState()
        if not saved then warn("[ARASAKA][REJOIN] writefile indisponivel; a farm pode nao ser restaurada")end
        rejoinPending=true;btnRejoin.Text=saved and"CONFIG SALVA // REENTRANDO..."or"REENTRANDO // SEM SAVE"
        btnRejoin.BackgroundColor3=Color3.fromRGB(125,25,25)
        task.delay(isAutomatic and 3 or .15,function()
            local ok,err=pcall(function()TeleportService:Teleport(game.PlaceId,player)end)
            if not ok then
                rejoinPending=false;warn("[ARASAKA][REJOIN] Falhou: ",err);btnRejoin.Text="FALHA NO REJOIN"
                if isAutomatic and rejoinRetryCount<3 then task.delay(1,function()if requestAutoRejoin then requestAutoRejoin()end end)end
            end
        end)
    end
    requestAutoRejoin=function()
        if not testPrefs.autoRejoin or rejoinPending then return end
        rejoinRetryCount+=1;launchRejoin(true)
    end
    if savedRejoinState and savedRejoinState.jobId~=tostring(game.JobId)then
        task.delay(.25,function()
            local ok,err=pcall(restoreSavedFarms,savedRejoinState)
            if ok then
                savedRejoinState.pending=false;savedRejoinState.restoredJobId=tostring(game.JobId)
                pcall(function()writefile(rejoinStateFile,HttpService:JSONEncode(savedRejoinState))end)
                btnRejoin.Text="REJOIN CONFIRMADO // FARM RETOMADA";btnRejoin.BackgroundColor3=Color3.fromRGB(40,160,40)
                rejoinPending=false;rejoinRetryCount=0
            else warn("[ARASAKA][REJOIN RESTORE] Falhou: ",err);btnRejoin.Text="REJOIN OK // FARM PENDENTE"end
        end)
    end
    pcall(function()
        local coreGui=game:GetService("CoreGui")
        local promptGui=coreGui:FindFirstChild("RobloxPromptGui")
        if promptGui then
            local overlay=promptGui:FindFirstChild("promptOverlay")
            if overlay then
                Core:TrackConnection("UI", overlay.ChildAdded:Connect(function(child)
                    if child.Name=="ErrorPrompt" then requestAutoRejoin() end
                end))
            end
        end
    end)
    pcall(function()Core:TrackConnection("UI",TeleportService.TeleportInitFailed:Connect(function(failedPlayer,result,message)
        if failedPlayer~=player or not rejoinPending then return end
        rejoinPending=false;btnRejoin.Text="FALHA NO REJOIN // "..tostring(result);btnRejoin.BackgroundColor3=Color3.fromRGB(180,30,30)
        warn("[ARASAKA][REJOIN] Teleporte recusado:",result,message)
        if testPrefs.autoRejoin and rejoinRetryCount<3 then task.delay(1,requestAutoRejoin)end
    end))end)
    local serverHopBusy = false
    local function IrServidorMenosCheio()
        if serverHopBusy then return end
        serverHopBusy = true
        local textoOriginal = btnServerHop.Text
        btnServerHop.Text = "PROCURANDO SERVIDOR..."
        btnServerHop.BackgroundColor3 = Color3.fromRGB(125, 25, 25)
        task.spawn(function()
            local melhorServidor = nil
            local menorQuantidade = math.huge
            local cursor = nil
            for _ = 1, 5 do
                local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId)
                    .. "/servers/Public?sortOrder=Asc&limit=100"
                if cursor and cursor ~= "" then
                    url = url .. "&cursor=" .. HttpService:UrlEncode(cursor)
                end
                local ok, resposta = pcall(function()
                    return HttpService:JSONDecode(game:HttpGet(url))
                end)
                if not ok or type(resposta) ~= "table" then
                    break
                end
                for _, servidor in ipairs(resposta.data or {}) do
                    local playing = tonumber(servidor.playing) or math.huge
                    local maxPlayers = tonumber(servidor.maxPlayers) or 0
                    if servidor.id
                        and servidor.id ~= game.JobId
                        and playing < maxPlayers
                        and playing < menorQuantidade then
                        melhorServidor = servidor.id
                        menorQuantidade = playing
                    end
                end
                cursor = resposta.nextPageCursor
                if not cursor or cursor == "" or menorQuantidade == 0 then
                    break
                end
            end
            if melhorServidor then
                btnServerHop.Text = "ENTRANDO // " .. tostring(menorQuantidade) .. " PLAYER(S)"
                task.wait(0.25)
                local ok = pcall(function()
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, melhorServidor, player)
                end)
                if not ok then
                    btnServerHop.Text = "FALHA AO TROCAR SERVIDOR"
                    task.wait(1.5)
                end
            else
                btnServerHop.Text = "NENHUM SERVIDOR ENCONTRADO"
                task.wait(1.5)
            end
            if btnServerHop and btnServerHop.Parent then
                btnServerHop.Text = textoOriginal
                btnServerHop.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
            end
            serverHopBusy = false
        end)
    end
    btnServerHop.Activated:Connect(function()
        playClickSound()
        IrServidorMenosCheio()
    end)
    local melhorPingBusy = false
    local function ProcurarServidorMelhorPing()
        if melhorPingBusy then
            return
        end
        melhorPingBusy = true
        btnMelhorPing.Text = "PROCURANDO MELHOR CONEXAO..."
        btnMelhorPing.BackgroundColor3 = Color3.fromRGB(125, 25, 25)
        task.wait(0.25)
        local sucesso, erroTeleport = pcall(function()
            TeleportService:Teleport(game.PlaceId, player)
        end)
        if not sucesso then
            warn("[ARASAKA] Falha no matchmaking:", erroTeleport)
            btnMelhorPing.Text = "FALHA // TENTE NOVAMENTE"
            btnMelhorPing.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
            melhorPingBusy = false
        end
    end
    btnMelhorPing.Activated:Connect(function()
        playClickSound()
        ProcurarServidorMelhorPing()
    end)
    btnRejoin.Activated:Connect(function()
    	playClickSound()
    	if rejoinPending then return end
    	launchRejoin(false)
    end)
    Core:StartWorker("UI.FortuneWheel", function(isAlive)
        while isAlive() do
            if autoSpinWheelActive then
                local rEvents = ReplicatedStorage:FindFirstChild("rEvents")
                local rspin = rEvents and rEvents:FindFirstChild("openFortuneWheelRemote")
                local chances = ReplicatedStorage:FindFirstChild("shared") and ReplicatedStorage.shared:FindFirstChild("catalogs") and ReplicatedStorage.shared.catalogs:FindFirstChild("fortuneWheelChances") and ReplicatedStorage.shared.catalogs.fortuneWheelChances:FindFirstChild("Fortune Wheel")
                if rspin and chances then
                    pcall(function() rspin:InvokeServer("openFortuneWheel", chances) end)
                end
                for i = 1, 10 do
                    if not autoSpinWheelActive or not Core:IsAlive() then break end
                    task.wait(0.1)
                end
            else
                task.wait(0.1)
            end
        end
    end)
    btnSpinWheel.Activated:Connect(function()
        playClickSound()
        autoSpinWheelActive = not autoSpinWheelActive
        btnSpinWheel.Text = "GIRAR ROLETA: " .. (autoSpinWheelActive and "ON 🟢" or "OFF 🔴")
        btnSpinWheel.BackgroundColor3 = autoSpinWheelActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
    end)
    ;(function()
local env=(getgenv and getgenv())or _G
if env.ArasakaAutoBoosts then env.ArasakaAutoBoosts.Close() end
local alive,enabled=true,false
local schedule=env.ArasakaBoostScheduleV1 or {};env.ArasakaBoostScheduleV1=schedule
local regular={"Protein Egg","Tropical Shake"}
local xp={"Spooky XP Elixir III","Spooky XP Elixir II","Spooky XP Elixir I"}
local allowed={};for _,n in ipairs(regular)do allowed[n]=1800 end;for _,n in ipairs(xp)do allowed[n]=900 end
allowed["Tropical Shake"]=300
local lastResult="Desativado // itens raros preservados"
local boostStatus=Instance.new("TextLabel",outrosScroll)
boostStatus.Name="AutoBoostStatus";boostStatus.LayoutOrder=221;btnEatAllBoosts.LayoutOrder=220
boostStatus.Size=UDim2.new(1,-6,0,58);boostStatus.BackgroundTransparency=1
boostStatus.TextColor3=Color3.fromRGB(185,185,195);boostStatus.Font=Enum.Font.Gotham
boostStatus.TextSize=13;boostStatus.TextWrapped=true;boostStatus.TextXAlignment=Enum.TextXAlignment.Left
local function timer(name)
 local f=player:FindFirstChild("boostTimersFolder");local v=f and f:FindFirstChild(name)
 if v and(v:IsA("NumberValue")or v:IsA("IntValue"))then return math.max(0,v.Value)end
 return 0
end
local function stock(name)
 local f=player:FindFirstChild("consumablesFolder");local entry,count=nil,0
 if f then for _,v in ipairs(f:GetChildren())do if v.Name==name and v:IsA("StringValue")then count+=1;entry=entry or v end end end
 return entry,count
end
local function xpActive()
 for _,n in ipairs(xp)do if timer(n)>0 or ((schedule[n] and schedule[n].due or 0)>os.time()) then return true end end
 return false
end
local function remaining(name)
 return math.max(timer(name),(schedule[name]and schedule[name].due or 0)-os.time(),0)
end
local function render()
 if not alive then return end
 btnEatAllBoosts.Text=enabled and "AUTO BOOSTS: ON 🟢" or "AUTO BOOSTS: OFF 🔴"
 btnEatAllBoosts.BackgroundColor3=enabled and Color3.fromRGB(40,140,60) or Color3.fromRGB(180,30,30)
 boostStatus.Text="Protein Egg • Tropical Shake • XP III → II → I\n"..lastResult
end
local busy=false
local function consume(name)
 if not allowed[name]or busy or not alive or not enabled or remaining(name)>0 then return false end
 local state=schedule[name]or {};schedule[name]=state
 if os.time()<(state.retry or 0)then return false end
 if name:find("Spooky XP",1,true)and xpActive()then return false end
 if player:GetAttribute("InFortuneAnimation")==true then return false end
 local char=player.Character;local hum=char and char:FindFirstChildOfClass("Humanoid")
 if not hum or hum.Health<=0 then return false end
 local entry=stock(name);if not entry then return false end
 local r=game:GetService("ReplicatedStorage"):FindFirstChild("rEvents")
 local remote=r and r:FindFirstChild("consumeBoostEvent")
 if not remote or not remote:IsA("RemoteEvent")then lastResult="Evento de consumo indisponível";return false end
 busy=true;state.retry=os.time()+60
 local before=timer(name)
 local ok,err=pcall(function()remote:FireServer(entry,1)end)
 if ok then
  local deadline=os.clock()+5
  repeat
   if entry.Parent==nil or timer(name)>before then
    -- Timers replicated by the server override the provisional interval.
    local duration=timer(name)
    state.due=os.time()+(duration>0 and duration or allowed[name]);state.retry=0
    lastResult = "Usado: " .. name
    busy=false;return true
   end
   task.wait(.1)
  until not alive or os.clock()>=deadline
 end
 lastResult=ok and("Sem confirmação: "..name)or("Falha: "..name)
 warn("[ARASAKA AUTO BOOST]",lastResult,err or"");busy=false;return false
end

Core:TrackConnection("UI",btnEatAllBoosts.Activated:Connect(function()
 playClickSound();enabled=not enabled;render()
end))
Core:AddCleanup("AutoBoosts",function()alive=false;enabled=false;Core:StopWorker("UI.Consumables")end)
render()
Core:StartWorker("UI.Consumables",function(isAlive)
 while alive and isAlive() do
  if enabled then
   for _,name in ipairs(regular)do if not alive or not enabled or not isAlive()then break end;consume(name)end
   if alive and enabled and isAlive() and not xpActive()then
    for _,name in ipairs(xp)do if stock(name)then consume(name);break end end
   end
  end
  if alive then render();task.wait(2)end
 end
end)
end)()
    ;(function()
        local enabled=false
        local actions={
            ["Energy Shake"]="energyShake",["Protein Shake"]="proteinShake",
            ["TOUGH Bar"]="toughBar",["ULTRA Shake"]="ultraShake",["Protein Bar"]="proteinBar",
        }
        local function render()
            btnAutoBesteira.Text="AUTO BESTEIRA: "..(enabled and "ON 🟢"or"OFF 🔴")
            btnAutoBesteira.BackgroundColor3=enabled and Color3.fromRGB(40,160,40)or Color3.fromRGB(180,30,30)
        end
        Core:TrackConnection("UI",btnAutoBesteira.Activated:Connect(function()
            playClickSound();enabled=not enabled
            if not enabled then Core:StopWorker("UI.AutoBesteira")end
            render()
            if enabled then Core:StartWorker("UI.AutoBesteira",function(isAlive)
                while enabled and isAlive()do
                    local character=player.Character
                    local backpack=player:FindFirstChild("Backpack")
                    local event=getMuscleEvent()
                    for name,action in pairs(actions)do
                        if not enabled or not isAlive()then break end
                        local tool=(character and character:FindFirstChild(name))or(backpack and backpack:FindFirstChild(name))
                        if tool and event then pcall(function()event:FireServer(action,tool)end)end
                    end
                    task.wait(.05)
                end
            end)end
        end))
        Core:AddCleanup("AutoBesteira",function()enabled=false;Core:StopWorker("UI.AutoBesteira")end)
        render()
    end)()

    local function limparNomeFuncao(texto)
        texto = tostring(texto or "")
        texto = texto:gsub("%s*:%s*ON%s*🟢", "")
        texto = texto:gsub("%s*:%s*OFF%s*🔴", "")
        texto = texto:gsub("%s*ON%s*🟢", "")
        texto = texto:gsub("%s*OFF%s*🔴", "")
        texto = texto:gsub("^%s+", ""):gsub("%s+$", "")
        return texto ~= "" and texto or "FUNÇÃO"
    end
    local function estadoDoTexto(texto)
        texto = string.upper(tostring(texto or ""))
        if texto:find("%f[%a]ON%f[%A]") then return true end
        if texto:find("%f[%a]OFF%f[%A]") then return false end
        return nil
    end
    local botoesNotificacaoConectados = setmetatable({}, {__mode = "k"})
    local function conectarNotificacaoBotao(botao)
        if not botao:IsA("TextButton") or botoesNotificacaoConectados[botao] then return end
        if not botao:IsDescendantOf(screenGui) then return end
        botoesNotificacaoConectados[botao] = true
        Core.MemAuditCounters.watchedButtons += 1
        local ultimoEstado = estadoDoTexto(botao.Text)
        local textoConn = botao:GetPropertyChangedSignal("Text"):Connect(function()
            if not botao.Parent or not Core:IsAlive() then return end
            local atual = estadoDoTexto(botao.Text)
            if atual == nil then return end
            local anterior = ultimoEstado
            ultimoEstado = atual
            if anterior ~= nil and anterior ~= atual then
                Core:NotificarToggle(limparNomeFuncao(botao.Text), atual)
            end
        end)
        local cliqueConn = botao.Activated:Connect(function()
            if not Core:IsAlive() or not botao.Parent then return end
            if botao:FindFirstChild("ActiveLine") then return end
            if estadoDoTexto(botao.Text) ~= nil then return end
            local texto = botao.Text
            local upper = string.upper(texto or "")
            local ehAcao = upper:find("TELEPORT", 1, true)
                or upper:find("REJOIN", 1, true)
                or upper:find("SERVIDOR", 1, true)
                or upper:find("MELHOR PING", 1, true)
            if ehAcao then Core:Notify(limparNomeFuncao(texto), "Ação iniciada.", 2) end
        end)
    end
    local function iniciarNotificacoesUniversais()
        for _, objeto in ipairs(screenGui:GetDescendants()) do
            conectarNotificacaoBotao(objeto)
        end
        local conexaoNovoBotao = screenGui.DescendantAdded:Connect(function(objeto)
            if objeto:IsA("TextButton") then
                task.defer(function()
                    conectarNotificacaoBotao(objeto)
                end)
            end
        end)
        if Core then
            Core:TrackConnection("NotificacoesUniversais", conexaoNovoBotao)
        end
         
    end
    iniciarNotificacoesUniversais()
    local DashboardModule = {
        Name = "Dashboard",
        Connections = {},
        Initialized = false
    }
    function DashboardModule:Init()
        if self.Initialized then return end
        self.Initialized = true
        local card = Instance.new("Frame")
        card.Name = "ArasakaDashboard"
        card.Parent = tabInicio
        card.BackgroundColor3 = Color3.fromRGB(7, 7, 7)
        card.BorderSizePixel = 0
        card.Position = UDim2.new(0, 14, 0, 310)
        card.Size = UDim2.new(1, -28, 0, 145)
        local stroke = Instance.new("UIStroke")
        stroke.Parent = card
        stroke.Color = Color3.fromRGB(70, 18, 18)
        stroke.Thickness = 1
        local title = Instance.new("TextLabel")
        title.Parent = card
        title.BackgroundTransparency = 1
        title.Position = UDim2.new(0, 14, 0, 5)
        title.Size = UDim2.new(1, -28, 0, 20)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 13
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextColor3 = Color3.fromRGB(244, 247, 252)
        title.Text = "ARASAKA // PAINEL DO SISTEMA"
        local info = Instance.new("TextLabel")
        info.Parent = card
        info.BackgroundTransparency = 1
        info.Position = UDim2.new(0, 16, 0, 34)
        info.Size = UDim2.new(1, -32, 0, 105)
        info.Font = Enum.Font.GothamMedium
        info.TextSize = 13
        info.TextXAlignment = Enum.TextXAlignment.Left
        info.TextYAlignment = Enum.TextYAlignment.Top
        info.TextColor3 = Color3.fromRGB(222, 222, 222)
        info.TextWrapped = true
        local fpsFrames, fpsElapsed, fpsValue = 0, 0, 0
        local function formatUptime(seconds)
            seconds = math.max(0, math.floor(seconds))
            local h = math.floor(seconds / 3600)
            local m = math.floor((seconds % 3600) / 60)
            local s = seconds % 60
            return string.format("%02d:%02d:%02d", h, m, s)
        end
        local function refresh()
            if not Core or Core:GetConfig("memPauseDashboard", false) then return end
            local workerCount = 0
            for _, worker in pairs(Core.Workers) do
                if worker.running then workerCount += 1 end
            end
            local playersNow = #Players:GetPlayers()
            local maxPlayers = Players.MaxPlayers
            info.Text = string.format(
                "VERSAO  // %s\nTEMPO ATIVO  // %s\nFPS  // %d    JOGADORES  // %d/%d\nPROCESSOS  // %d em execucao\nCONEXOES  // %d\nCHAT  // %s",
                tostring(Core.Version),
                formatUptime(os.clock() - Core.StartedAt),
                fpsValue,
                playersNow,
                maxPlayers,
                workerCount,
                Core:GetConnectionCount(),
                (Core.Modules.Chat and Core.States.Chat) and "CARREGADO" or "EM ESPERA"
            )
        end
        local conn = RunService.RenderStepped:Connect(function(dt)
            fpsFrames += 1
            fpsElapsed += dt
            if fpsElapsed >= 0.5 then
                fpsValue = math.floor((fpsFrames / fpsElapsed) + 0.5)
                fpsFrames = 0
                fpsElapsed = 0
                refresh()
            end
        end)
        if Core then
            Core:TrackConnection("Dashboard", conn)
        else
            table.insert(self.Connections, conn)
        end
        refresh()
         
    end
    function DashboardModule:Stop()
        if Core then
            Core:CleanupOwner("Dashboard")
        end
        for _, connection in ipairs(self.Connections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(self.Connections)
    end
    if Core then
        Core:RegisterModule("Dashboard", DashboardModule)
        local okDash, errDash = Core:StartModule("Dashboard")
        if not okDash then
            warn("[ARASAKA][MODULE:Dashboard] Falha:", errDash)
        end
    else
        DashboardModule:Init()
    end
    local ProcessPanelModule = {
        Name = "ProcessPanel",
        Connections = {}
    }
    function ProcessPanelModule:Init()
        if self.Initialized then return end
        self.Initialized = true
        local title = Instance.new("TextLabel")
        title.Name = "ProcessManagerTitle"
        title.Parent = outrosScroll
        title.LayoutOrder = 410
        title.BackgroundTransparency = 1
        title.Size = UDim2.new(1, -12, 0, 24)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 14
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextColor3 = Color3.fromRGB(228, 234, 243)
        title.Text = "SISTEMA // GERENCIADOR DE PROCESSOS"
        local status = Instance.new("TextLabel")
        status.Name = "ProcessManagerStatus"
        status.Parent = outrosScroll
        status.LayoutOrder = 420
        status.BackgroundTransparency = 1
        status.Size = UDim2.new(1, -12, 0, 48)
        status.Font = Enum.Font.Code
        status.TextSize = 11
        status.TextWrapped = true
        status.TextTruncate = Enum.TextTruncate.AtEnd
        status.TextXAlignment = Enum.TextXAlignment.Left
        status.TextYAlignment = Enum.TextYAlignment.Top
        status.TextColor3 = Color3.fromRGB(182, 194, 209)
        status.Text = "PROCESSOS // NENHUM ATIVO"
        local stopButton = Instance.new("TextButton")
        stopButton.Name = "MasterStopButton"
        stopButton.Parent = outrosScroll
        stopButton.LayoutOrder = 430
        stopButton.Size = UDim2.new(1, -12, 0, 34)
        stopButton.BackgroundColor3 = Color3.fromRGB(45, 8, 8)
        stopButton.BorderSizePixel = 0
        stopButton.Font = Enum.Font.GothamBold
        stopButton.TextSize = 13
        stopButton.TextColor3 = Color3.fromRGB(255, 90, 90)
        stopButton.Text = "PARAR TODOS OS PROCESSOS"
        local stroke = Instance.new("UIStroke")
        stroke.Parent = stopButton
        stroke.Color = Color3.fromRGB(120, 25, 25)
        stroke.Thickness = 1
        local notifyButton = Instance.new("TextButton")
        notifyButton.Name = "NotificationToggle"
        notifyButton.Parent = outrosScroll
        notifyButton.LayoutOrder = 130
        notifyButton.Size = UDim2.new(1, -12, 0, 32)
        notifyButton.BackgroundColor3 = Color3.fromRGB(20, 27, 39)
        notifyButton.BorderSizePixel = 0
        notifyButton.Font = Enum.Font.GothamBold
        notifyButton.TextSize = 13
        notifyButton.TextColor3 = Color3.fromRGB(185, 185, 185)
        local function refreshNotifyButton()
            local enabled = Core and Core:GetConfig("notifications", true)
            notifyButton.Text = "NOTIFICAÇÕES ARASAKA // " .. (enabled and "ON" or "OFF")
        end
        local notifyConnection = notifyButton.Activated:Connect(function()
            if not Core then return end
            local nextValue = not Core:GetConfig("notifications", true)
            Core:SetConfig("notifications", nextValue)
            refreshNotifyButton()
        end)
        if Core then
            Core:TrackConnection("ProcessPanel", notifyConnection)
        end
        refreshNotifyButton()
        local compactButton = Instance.new("TextButton")
        compactButton.Name = "CompactStatusToggle"
        compactButton.Parent = outrosScroll
        compactButton.LayoutOrder = 140
        compactButton.Size = UDim2.new(1, -12, 0, 32)
        compactButton.BackgroundColor3 = Color3.fromRGB(20, 27, 39)
        compactButton.BorderSizePixel = 0
        compactButton.Font = Enum.Font.GothamBold
        compactButton.TextSize = 12
        compactButton.TextColor3 = Color3.fromRGB(185, 185, 185)
        local function atualizarBotaoCompacto()
            local ativo = Core and Core:GetConfig("compactStatus", false)
            compactButton.Text = "STATUS COMPACTO // " .. (ativo and "ON" or "OFF")
        end
        local compactConnection = compactButton.Activated:Connect(function()
            if not Core then return end
            local novoValor = not Core:GetConfig("compactStatus", false)
            Core:SetConfig("compactStatus", novoValor)
            atualizarBotaoCompacto()
        end)
        if Core then
            Core:TrackConnection("ProcessPanel", compactConnection)
        end
        atualizarBotaoCompacto()
        local function refresh()
            if Core:GetConfig("memPauseProcessPanel", false) then return end
            if not ProcessControlModule then
                status.Text = "PROCESSOS // CONTROLE OFFLINE"
                return
            end
            local running = {}
            for name, worker in pairs(Core.Workers) do
                if worker.running then
                    table.insert(running, name)
                end
            end
            table.sort(running)
            local connectionCount = 0
            if Core then
                for _, connections in pairs(Core.Connections) do
                    connectionCount += #connections
                end
            end
            local compacto = Core and Core:GetConfig("compactStatus", false)
            if compacto then
                status.Text = "PROCESSOS // " .. tostring(#running)
                    .. "   |   CONEXÕES // " .. tostring(connectionCount)
            elseif #running == 0 then
                status.Text = "PROCESSOS // 0   |   CONEXÕES // " .. tostring(connectionCount)
            else
                status.Text = "ATIVOS // " .. table.concat(running, " | ")
                    .. "   // CONEXÕES " .. tostring(connectionCount)
            end
        end
        local masterStopConnection = stopButton.Activated:Connect(function()
            if playClickSound then
                pcall(playClickSound)
            end
            if ProcessControlModule then
                ProcessControlModule:StopAllManagedWorkers()
            end
            refresh()
        end)
        if Core then
            Core:TrackConnection("ProcessPanel", masterStopConnection)
        else
            table.insert(self.Connections, masterStopConnection)
        end
        local elapsed = 0
        local refreshConnection = RunService.Heartbeat:Connect(function(dt)
            elapsed += dt
            if elapsed >= 0.5 then
                elapsed = 0
                refresh()
            end
        end)
        if Core then
            Core:TrackConnection("ProcessPanel", refreshConnection)
        else
            table.insert(self.Connections, refreshConnection)
        end
        refresh()
         
    end
    function ProcessPanelModule:Stop()
        if Core then
            Core:CleanupOwner("ProcessPanel")
        end
        for _, connection in ipairs(self.Connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        table.clear(self.Connections)
    end
    if Core then
        Core:RegisterModule("ProcessPanel", ProcessPanelModule)
        local okPanel, errPanel = Core:StartModule("ProcessPanel")
        if not okPanel then
            warn("[ARASAKA][MODULE:ProcessPanel] Falha:", errPanel)
        end
    else
        ProcessPanelModule:Init()
    end
    ;(function()
        local function section(text,order)
            local label=Instance.new("TextLabel",outrosScroll)
            label.Name="SettingsSection_"..order;label.LayoutOrder=order;label.Size=UDim2.new(1,-8,0,36)
            label.BackgroundTransparency=1;label.Font=Enum.Font.GothamBold;label.TextSize=15
            label.TextXAlignment=Enum.TextXAlignment.Left;label.TextColor3=Color3.fromRGB(236,64,88);label.Text=text
        end
        section("PAINEL E INTERFACE",100)
        section("BOOSTS E ITENS DO JOGO",200)
        section("SERVIDOR E CONFIGURAÇÃO SALVA",300)
        section("GERENCIADOR DE PROCESSOS",400)
        local button=CriarBotaoOutros("TAMANHO DAS OPÇÕES",120)
        button.Name="ArasakaOptionSizeButton";button.Size=UDim2.new(1,-6,0,48)
        local names={"NORMAL","GRANDE","EXTRA GRANDE"}
		local function paint()button.Text="TAMANHO DAS OPÇÕES: "..names[ArasakaOptionSizing.Mode]end
        Core:TrackConnection("UI",button.Activated:Connect(function()
            playClickSound();ArasakaOptionSizing:SetMode(ArasakaOptionSizing.Mode%3+1);paint()
        end))
        ArasakaOptionSizing.Mode=1;ArasakaOptionSizing:Start();paint()
    end)()

        Utils.PerfEnd("OUTROS_UI")
    end
    Core:RegisterModule("System", System)
    systemOk, systemErr = Core:StartModule("System")
    if not systemOk then warn("[ARASAKA][MODULE:System] Falha:", systemErr) end
    SystemUIModule = { Name = "SystemUI" }
    function SystemUIModule:Init()
        local minimizado = false
        local TAMANHO_NORMAL = isMobileUI and UDim2.new(0, 720, 0, 520) or UDim2.new(0, 820, 0, 520)
        local miniLogo = Instance.new("ImageButton")
        miniLogo.Name = "ArasakaMinimizedLogo"
        miniLogo.Size = UDim2.fromOffset(52, 52)
        miniLogo.AnchorPoint = Vector2.new(0, 0)
        miniLogo.Position = UDim2.new(0, 22, 0.5, -26)
        miniLogo.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
        miniLogo.BorderSizePixel = 0
        miniLogo.Image = "rbxassetid://132397224962668"
        miniLogo.ScaleType = Enum.ScaleType.Fit
        miniLogo.AutoButtonColor = true
        miniLogo.Active = true
        miniLogo.Visible = false
        miniLogo.ZIndex = 100
        miniLogo.Parent = screenGui
        Instance.new("UICorner", miniLogo).CornerRadius = UDim.new(0, 12)
        local logoStroke = Instance.new("UIStroke", miniLogo)
        logoStroke.Color = Color3.fromRGB(220, 36, 60)
        logoStroke.Thickness = 1.5
        local function RestaurarPainel()
            minimizado = false
            miniLogo.Visible = false
            frame.Visible = true
            frame.Size = TAMANHO_NORMAL
            if Core.UpdatePanelSize then Core.UpdatePanelSize()end
            btnMinimizar.Text = "—"
            task.defer(clampMainWindow)
        end
        local function MinimizarPainel()
            minimizado = true
            frame.Visible = false
            miniLogo.Visible = true
        end
        btnMinimizar.Activated:Connect(function()
            playClickSound()
            if minimizado then RestaurarPainel() else MinimizarPainel() end
        end)
        local miniDragging = false
        local miniMoved = false
        local miniPressPosition = nil
        local miniStartPosition = nil
        local miniDragInput = nil
        local miniIgnoreClick = false
        miniLogo.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Touch then return end
            miniDragging = true
            miniMoved = false
            miniIgnoreClick = false
            miniPressPosition = input.Position
            miniStartPosition = miniLogo.AbsolutePosition
            miniDragInput = input
        end)
        Core:TrackConnection("UI",UserInputService.InputChanged:Connect(function(input)
            if not miniDragging or not miniPressPosition or not miniStartPosition then return end
            if miniDragInput and miniDragInput.UserInputType == Enum.UserInputType.Touch then
                if input ~= miniDragInput then return end
            elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
                return
            end
            local delta = input.Position - miniPressPosition
            if delta.Magnitude > 7 then miniMoved = true end
            if not miniMoved then return end
            local camera = workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
            local size = miniLogo.AbsoluteSize
            local x = math.clamp(miniStartPosition.X + delta.X, 0, math.max(0, viewport.X - size.X))
            local y = math.clamp(miniStartPosition.Y + delta.Y, 0, math.max(0, viewport.Y - size.Y))
            miniLogo.Position = UDim2.fromOffset(x, y)
        end))
        Core:TrackConnection("UI",UserInputService.InputEnded:Connect(function(input)
            if not miniDragging then return end
            if miniDragInput and miniDragInput.UserInputType == Enum.UserInputType.Touch then
                if input ~= miniDragInput then return end
            elseif input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                return
            end
            miniDragging = false
            if miniMoved then miniIgnoreClick = true end
            miniDragInput = nil
            miniPressPosition = nil
            miniStartPosition = nil
        end))
        miniLogo.Activated:Connect(function()
            if miniMoved or miniIgnoreClick then
                miniIgnoreClick = false
                return
            end
            playClickSound()
            screenGui.Enabled = true
            RestaurarPainel()
        end)
        local oldHud = targetGui:FindFirstChild("ArasakaPersistentHUD")
        if oldHud then oldHud:Destroy() end
        local licenseGui = Instance.new("ScreenGui")
        licenseGui.AutoLocalize = false
        licenseGui.Name = "ArasakaPersistentHUD"
        licenseGui.IgnoreGuiInset = true
        licenseGui.ResetOnSpawn = false
        licenseGui.DisplayOrder = 2147483000
        licenseGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        licenseGui.Parent = targetGui
        self.HudGui = licenseGui
        local damageBadge = Instance.new("Frame")
        damageBadge.Name = "BossDamageBadge"
        damageBadge.AnchorPoint = Vector2.new(0.5, 1)
        damageBadge.Position = UDim2.new(0.5, 0, 1, -82)
        damageBadge.Size = UDim2.new(0, 225, 0, 50)
        damageBadge.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
        damageBadge.BackgroundTransparency = 0.04
        damageBadge.BorderSizePixel = 0
        damageBadge.Parent = licenseGui
        damageBadge.Visible = false
        Instance.new("UICorner", damageBadge).CornerRadius = UDim.new(0, 7)
        local damageStroke = Instance.new("UIStroke")
        damageStroke.Color = Color3.fromRGB(125, 20, 25)
        damageStroke.Thickness = 1
        damageStroke.Parent = damageBadge
        local damageLogo = Instance.new("ImageLabel")
        damageLogo.BackgroundTransparency = 1
        damageLogo.Position = UDim2.new(0, 8, 0.5, -18)
        damageLogo.Size = UDim2.new(0, 36, 0, 36)
        damageLogo.Image = "rbxassetid://132397224962668"
        damageLogo.ScaleType = Enum.ScaleType.Fit
        damageLogo.Parent = damageBadge
        local damageTitle = Instance.new("TextLabel")
        damageTitle.BackgroundTransparency = 1
        damageTitle.Position = UDim2.new(0, 51, 0, 7)
        damageTitle.Size = UDim2.new(1, -58, 0, 15)
        damageTitle.Text = "ARASAKA // BOSS"
        damageTitle.TextColor3 = Color3.fromRGB(220, 220, 220)
        damageTitle.Font = Enum.Font.GothamBold
        damageTitle.TextSize = 10
        damageTitle.TextXAlignment = Enum.TextXAlignment.Left
        damageTitle.Parent = damageBadge
        local damageText = Instance.new("TextLabel")
        damageText.BackgroundTransparency = 1
        damageText.Position = UDim2.new(0, 51, 0, 24)
        damageText.Size = UDim2.new(1, -58, 0, 17)
        damageText.Text = "DANO BOSS: --"
        damageText.TextColor3 = Color3.fromRGB(236, 64, 88)
        damageText.Font = Enum.Font.Code
        damageText.TextSize = 10
        damageText.TextXAlignment = Enum.TextXAlignment.Left
        damageText.Parent = damageBadge
        local DAMAGE_BOSS_NAMES = {
            "Boss1", "Boss2", "Boss3", "Boss4",
            "Boss5", "Boss6", "BossAdmin", "BossRainbow"
        }
        local function formatBossDamage(value)
            local n = math.max(0, math.floor(tonumber(value) or 0))
            local s = tostring(n)
            local formatted = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
            if formatted:sub(1, 1) == "." then
                formatted = formatted:sub(2)
            end
            return formatted
        end
        local function getActiveBossDamageFolder()
            local events = workspace:FindFirstChild("Events")
            local arena = events and events:FindFirstChild("BossArena")
            if not arena then return nil, nil end
            for _, bossName in ipairs(DAMAGE_BOSS_NAMES) do
                local boss = arena:FindFirstChild(bossName)
                if boss then
                    local damageValues = boss:FindFirstChild("damageValues")
                    if damageValues then
                        return boss, damageValues
                    end
                end
            end
            return nil, nil
        end
        local function readBossDamage()
            local boss, damageValues = getActiveBossDamageFolder()
            if not boss then return nil end
            if not damageValues then return nil end
            for _, key in ipairs({
                player.Name,
                player.DisplayName,
                tostring(player.UserId)
            }) do
                local valueObj = damageValues:FindFirstChild(key)
                if valueObj and (valueObj:IsA("NumberValue") or valueObj:IsA("IntValue")) then
                    return tonumber(valueObj.Value) or 0
                end
            end
            local numericValues = {}
            for _, obj in ipairs(damageValues:GetChildren()) do
                if obj:IsA("NumberValue") or obj:IsA("IntValue") then
                    table.insert(numericValues, obj)
                end
            end
            if #numericValues == 1 then
                return tonumber(numericValues[1].Value) or 0
            end
            if #numericValues > 1 then
                local total = 0
                for _, obj in ipairs(numericValues) do
                    total += tonumber(obj.Value) or 0
                end
                return total
            end
            return 0
        end
        local function refreshBossDamageBadge()
            local bossAliveForAutoFarm =
                BossDamageHudState.AutoBossEnabled == true
                and BossDamageHudState.BossAlive == true
            damageBadge.Visible = bossAliveForAutoFarm
            if not bossAliveForAutoFarm then
                return
            end
            local damage, label = readBossDamage()
            label = label or "DANO BOSS"
            if damage == nil then
                damageText.Text = label .. ": --"
            else
                damageText.Text = label .. ": " .. formatBossDamage(damage)
            end
        end
        Core:StartWorker("UI.BossDamageHud", function(isAlive)
            while isAlive() and licenseGui.Parent do
                if not Core:GetConfig("memPauseHud", false) then
                    pcall(refreshBossDamageBadge)
                end
                task.wait(0.10)
            end
        end)
        refreshBossDamageBadge()
        task.defer(clampMainWindow)
    end
    function SystemUIModule:Stop()
        Core:StopWorker("UI.BossDamageHud")
        if self.HudGui then
            pcall(function() self.HudGui:Destroy() end)
            self.HudGui = nil
        end
        Core:CleanupOwner("SystemUI")
    end
    if Core then
        Core:RegisterModule("SystemUI", SystemUIModule)
        local okSystem, errSystem = Core:StartModule("SystemUI")
        if not okSystem then
            warn("[ARASAKA][MODULE:SystemUI] Falha:", errSystem)
        end
    else
        SystemUIModule:Init()
    end
