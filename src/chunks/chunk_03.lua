            if existing then existing.LayoutOrder=order;table.insert(messages,existing) end
        end
        task.defer(function()
            if alive and list.Parent and wasAtBottom then list.CanvasPosition=Vector2.new(0,math.max(0,list.AbsoluteCanvasSize.Y-list.AbsoluteWindowSize.Y)) end
        end)
    end
    for _, entry in ipairs(history) do addMessage(entry) end
    local function closeSocket()
        for _,c in ipairs(socketConnections)do c:Disconnect()end
        socketConnections={}
        local old=socket;socket=nil;self.Socket=nil;connected=false
        if old then pcall(function()old:Close()end)end
    end
    local function reconnect(message)
        if not alive then return end
        diagnostic.retries+=1;diagnostic.last=message or "Conexão encerrada";diagnostic.phase="Aguardando nova tentativa"
        epoch+=1;closeSocket();connecting=false
        retryAt=os.clock()+backoff+math.random()
        backoff=math.min(30,backoff*2)
        setStatus(message or "Conexão perdida; tentando reconectar.")
    end
    local function attemptConnect()
        if not alive or connected or connecting then return end
        local open
        local function selectApi(api)
            if open or not api then return end
            pcall(function()if type(api.connect)=="function"then open=api.connect elseif type(api.Connect)=="function"then open=api.Connect end end)
        end
        pcall(function()selectApi(WebSocket)end)
        pcall(function()selectApi(websocket)end)
        pcall(function()selectApi(syn and syn.websocket)end)
        pcall(function()local env=getgenv();selectApi(env.WebSocket);selectApi(env.websocket)end)
        if not open then
            diagnostic.last="API WebSocket indisponível";diagnostic.phase="Executor sem WebSocket"
            retryAt=os.clock()+30;setStatus("Este executor não oferece WebSocket ao chat.");return
        end
        diagnostic.attempts+=1;diagnostic.phase="Abrindo conexão no executor"
        connecting=true;epoch+=1;local token=epoch;local opened=false
        setStatus("Abrindo conexão do chat…")
        -- Separate executor handshake from the server's JOIN acknowledgement.
        task.delay(45,function()
            if alive and token==epoch and not opened and not connected then
                local pending=openTask;openTask=nil
                reconnect("O executor não abriu a conexão em 45 s // tentando novamente…")
                if pending then pcall(task.cancel,pending)end
            end
        end)
        openTask=task.spawn(function()
            local ok,result=pcall(open,endpoint)
            if not alive or token~=epoch then if ok and result then pcall(function()result:Close()end)end;return end
            if not ok or not result then
                local detail=tostring(result or "sem resposta"):gsub("[\r\n]"," "):sub(1,160)
                warn("[ARASAKA CHAT] Falha ao abrir:",detail)
                reconnect("Falha ao abrir conexão: "..detail)
                return
            end
            opened=true;openTask=nil;diagnostic.phase="Aguardando confirmação do servidor"
            socket=result;self.Socket=result;lastWireAt=os.clock();lastPingAt=0
            local wired,err=pcall(function()
                connect(result.OnMessage,function(raw)
                    if not alive or token~=epoch then return end
                    if type(raw)~="string"then diagnostic.last="Executor entregou resposta em formato inesperado";return end
                    local decoded,data=pcall(Http.JSONDecode,Http,raw)
                    if not decoded or type(data)~="table"then diagnostic.last="Resposta do servidor não reconhecida";return end
                    lastWireAt=os.clock()
                    if data.type=="READY"then
                        connected,connecting,backoff=true,false,2;diagnostic.phase="Conectado";diagnostic.last="Entrada confirmada pelo servidor"
                        setStatus("ONLINE // "..tostring(data.clients or 1).." conectado(s) // Grátis + Premium")
                        if type(data.history)=="table"then for _,m in ipairs(data.history)do addMessage(m)end end
                    elseif data.type=="MESSAGE"then addMessage(data,true)
                    elseif data.type=="PRESENCE"and connected then setStatus("ONLINE // "..tostring(data.clients or 1).." conectado(s) // Grátis + Premium")
                    elseif data.type=="ERROR"then
                        diagnostic.last=tostring(data.code or "ERROR")..": "..tostring(data.message or "Entrada recusada")
                        setStatus(diagnostic.last)
                        if not connected then reconnect(diagnostic.last)end
                    end
                end,socketConnections)
                connect(result.OnClose,function(code,reason)
                    if alive and token==epoch then
                        local detail=reason or code
                        reconnect(detail and("Conexão encerrada: "..tostring(detail):sub(1,100))or"Conexão encerrada pelo servidor/executor")
                    end
                end,socketConnections)
                result:Send(Http:JSONEncode({type="JOIN",userId=tostring(player.UserId),name=player.Name,displayName=player.DisplayName,edition=edition}))
            end)
            if not wired then
                reconnect("Falha na API do chat: "..tostring(err):sub(1,160));return
            end
            task.delay(15,function()
                if alive and token==epoch and not connected then reconnect("Conexão aberta, mas o servidor não confirmou a entrada em 15 s // tentando novamente…")end
            end)
        end)
    end

    local retryButton=make("TextButton",{Name="ChatReconnect",Text="↻",Position=UDim2.new(1,-38,0,0),Size=UDim2.fromOffset(34,28),BackgroundColor3=Color3.fromRGB(76,27,40),TextColor3=Color3.new(1,1,1),BorderSizePixel=0},holder)
    make("UICorner",{CornerRadius=UDim.new(0,6)},retryButton)
    connect(retryButton.Activated,function()
        local pending=openTask;openTask=nil
        reconnect("Reconectando ao chat…");retryAt=0;backoff=2
        if pending then pcall(task.cancel,pending)end
        attemptConnect()
    end)
    do
        local button=make("TextButton",{Name="ChatDiagnostic",Text="?",Position=UDim2.new(1,-76,0,0),Size=UDim2.fromOffset(30,28),BackgroundColor3=Color3.fromRGB(40,30,35),TextColor3=Color3.new(1,1,1),BorderSizePixel=0},holder)
        make("UICorner",{CornerRadius=UDim.new(0,6)},button)
        local panel=make("TextButton",{Name="ChatDiagnosticPanel",Visible=false,Position=UDim2.fromOffset(0,30),Size=UDim2.new(1,0,0,154),Text="",BackgroundColor3=Color3.fromRGB(26,21,25),TextColor3=Color3.fromRGB(240,235,238),TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,BorderSizePixel=0,ZIndex=40},holder)
        panel.TextSize=13;panel:SetAttribute("ArasakaNoTranslate",true)
        make("UICorner",{CornerRadius=UDim.new(0,8)},panel)
        make("UIPadding",{PaddingTop=UDim.new(0,10),PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)},panel)
        local function refresh()
            if not panel.Visible then return end
            local phase=diagnostic.phase or "Aguardando conexão"
            local age=lastWireAt>0 and(tostring(math.floor(os.clock()-lastWireAt)).." s")or "Nenhuma resposta ainda"
            panel.Text="DIAGNÓSTICO DO CHAT\nEstado: "..phase.."\nTentativas: "..diagnostic.attempts.." · Reconexões: "..diagnostic.retries.."\nÚltima resposta: "..age.."\nÚltimo aviso: "..diagnostic.last.."\nToque aqui para fechar. Use ↻ para reconectar."
        end
        connect(button.Activated,function()panel.Visible=not panel.Visible;refresh()end)
        connect(panel.Activated,function()panel.Visible=false end)
        Core:StartWorker("Chat.Diagnostic",function(isAlive)
            while alive and isAlive()do if panel.Visible then refresh()end;task.wait(1)end
        end)
    end

    local function sendMessage()
        if not alive then return end
        if not connected or not socket then setStatus("Conectando // sua mensagem continua no campo; toque em ↻ para tentar novamente.");if not connecting then retryAt=0;attemptConnect()end;return end
        local text=input.Text:gsub("^%s+",""):gsub("%s+$","")
        if text==""then return end
        local length=utf8.len(text)
        if not length or length==0 then return end
        if length>800 then setStatus("Limite de 800 caracteres por mensagem.");return end
        if os.clock()-lastSend<0.5 then setStatus("Aguarde um instante para enviar novamente.");return end
        lastSend=os.clock()
        local ok=pcall(function()socket:Send(Http:JSONEncode({type="MESSAGE",text=text}))end)
        if ok then input.Text="";input.PlaceholderText="Escreva sua mensagem...";playClickSound() else reconnect("Envio falhou // reconectando...") end
    end
    connect(send.Activated,sendMessage)
    connect(input.FocusLost,function(enter)if enter then sendMessage()end end)
    Core:AddCleanup("Chat",function()
        if not alive then return end
        closeInviteModal()
        flushHistory()
        alive=false;epoch+=1;closeSocket()
        local pending=openTask;openTask=nil;if pending then pcall(task.cancel,pending)end
        Core:StopWorker("Chat.ConnectionGuard");Core:StopWorker("Chat.Diagnostic")
        for _,c in ipairs(allConnections)do c:Disconnect()end
        if holder.Parent then holder:Destroy()end
    end)
    Core:StartWorker("Chat.ConnectionGuard",function(isAlive)
        while alive and isAlive() do
            if connected and socket then
                if os.clock()-lastWireAt>45 then reconnect("Conexão sem resposta // reconectando…")
                elseif os.clock()-lastPingAt>=15 then
                    lastPingAt=os.clock()
                    local pingOk=pcall(function()socket:Send(Http:JSONEncode({type="PING"}))end)
                    if not pingOk then reconnect("Conexão interrompida // reconectando…")end
                end
            end
            if not connected and not connecting and os.clock()>=retryAt then attemptConnect()end
            task.wait(1)
        end
    end)
end

;(function()
 local Players=game:GetService("Players")
 local rs=game:GetService("ReplicatedStorage")
 local plr=Players.LocalPlayer
 local env=(getgenv and getgenv())or _G
 local session=env.ArasakaNativeLightPreferences
 if not session or session.UserId~=plr.UserId or session.JobId~=game.JobId then
  session={UserId=plr.UserId,JobId=game.JobId,Mine=false,Others=false,Popups=false}
  env.ArasakaNativeLightPreferences=session
 end
 local state={Alive=true,TrainingSound=true,PreferencesApplied=false}
 Core.LightMode=state
 local connections={}
 local sounds=setmetatable({},{__mode="k"})
 local function connect(signal,fn)
  local c=signal:Connect(fn);connections[#connections+1]=c;return c
 end
 local function isTrainingSound(obj)
  if not obj:IsA("Sound")then return false end
  local id=tostring(obj.SoundId):match("[?&]id=(%d+)")or tostring(obj.SoundId):match("(%d+)$")
  return obj.Name=="strengthGainSound"or id=="3925280738"
 end
 local function silence(obj)
  if not state.Alive or not state.TrainingSound or not obj.Parent or not isTrainingSound(obj)then return end
  local entry=sounds[obj]
  if not entry then entry={Volume=obj.Volume};sounds[obj]=entry end
  if obj.Volume>0 then entry.Volume=obj.Volume;obj.Volume=0 end
 end
 local function watch(obj)
  if not obj:IsA("Sound")or sounds[obj]then return end
  -- A cloned sound can be parented before its SoundId, name and volume are assigned.
  local entry={Volume=obj.Volume,Connections={}};sounds[obj]=entry
  local function listen(signal,fn)entry.Connections[#entry.Connections+1]=signal:Connect(fn)end
  listen(obj.Played,function()silence(obj)end)
  listen(obj:GetPropertyChangedSignal("SoundId"),function()silence(obj)end)
  listen(obj:GetPropertyChangedSignal("Name"),function()silence(obj)end)
  listen(obj.Destroying,function()
   for _,c in ipairs(entry.Connections)do c:Disconnect()end
   entry.Connections={};sounds[obj]=nil
  end)
  task.defer(function()silence(obj)end)
 end
 connect(game.DescendantAdded,watch)
 for _,obj in ipairs(game:GetDescendants())do if obj:IsA("Sound")then watch(obj)end end
 Core:AddCleanup("LightDefaults",function()
  state.Alive=false;Core:StopWorker("UI.LightDefaults")
  for _,c in ipairs(connections)do c:Disconnect()end
  for obj,entry in pairs(sounds)do
   for _,c in ipairs(entry.Connections or{})do c:Disconnect()end
   if obj.Parent and obj.Volume==0 and isTrainingSound(obj)then obj.Volume=entry.Volume end
  end
  if Core.LightMode==state then Core.LightMode=nil end
 end)
 Core:StartWorker("UI.LightDefaults",function(alive)
  local deadline=os.clock()+20
  while state.Alive and alive()and os.clock()<deadline do
   if session.Mine and session.Others and session.Popups then state.PreferencesApplied=true;return end
   local ok,ready=pcall(function()
    local client=rs:FindFirstChild("client")
    local controllers=client and client:FindFirstChild("controllers")
    local utils=client and client:FindFirstChild("utils")
    local packages=rs:FindFirstChild("packages")
    local prefModule=controllers and controllers:FindFirstChild("PlayerPreferenceController")
    local variantModule=utils and utils:FindFirstChild("UiVariant")
    local popupModule=utils and utils:FindFirstChild("PopupPreference")
    local dataModule=packages and packages:FindFirstChild("ReplicatorClient")
    local pg=plr:FindFirstChildOfClass("PlayerGui")
    local gui=pg and pg:FindFirstChild("gameGui")
    if not(prefModule and variantModule and popupModule and dataModule and gui)then return false end
    local prefs=require(prefModule)
    local variant=require(variantModule)
    local data=require(dataModule).get("Data")
    if not data then return false end
    local menu=gui:FindFirstChild(variant.UseNewMenus()and"settingsNewMenu"or"settingsMenu")
    local base
    if variant.UseNewMenus()then
     local content=menu and menu:FindFirstChild("Content")
     local layout=content and content:FindFirstChild("ListLayout")
     base=layout and layout:FindFirstChild("ScrollingFrame")
    else base=menu and menu:FindFirstChild("settingsFrame")end
    if not base then return false end
    local other=base:FindFirstChild(variant.UseNewMenus()and"OtherPets"or"showOtherPetsSetting")
    local popupBase=base:FindFirstChild(variant.UseNewMenus()and"PopUps"or"showPopupsSetting")
    local events=rs:FindFirstChild("rEvents")
    local show=events and events:FindFirstChild("showPetsEvent")
    if not(other and popupBase and show)then return false end
    -- The native remote synchronizes the server's pet state; do not spoof PetsVisible.
    if not session.Mine then show:FireServer("hidePets");session.Mine=true end
    if not session.Others then
     if prefs:AreOtherPetsShown()then prefs:TogglePetSetting(other)end
     session.Others=true
    end
    if not session.Popups then
     -- The persistent Data value is authoritative, even after an older local-only override.
     if data:TryIndex({"showPopups"})~=false then prefs:TogglePopupSetting()end
     session.Popups=true
    end
    prefs:UpdatePetSettings();prefs:UpdatePopupSettings();prefs:UpdatePetVisibility()
    state.PreferencesApplied=true
    return true
   end)
   if ok and ready then return end
   task.wait(.3)
  end
  if state.Alive and alive()then warn("[ARASAKA] Preferências iniciais: controles do jogo ainda indisponíveis; suas opções não serão forçadas.")end
 end)
end)()

local CustomPetIdentity={}
do
    local env=(getgenv and getgenv())or _G
    local state=env.ArasakaCustomPetIdentity
    if not state then
        state={session=tostring(os.time())..":"..tostring(math.random(1,1000000000)),serial=0,refs={},ids=setmetatable({},{__mode="k"})}
        env.ArasakaCustomPetIdentity=state
    end
    local function owned(pet,folder)
        return pet and pet:IsA("StringValue") and folder and pet:IsDescendantOf(folder)
    end
    local function stableId(pet)
        for _,key in ipairs({"PetId","PetID","UUID","UniqueId","UID"})do
            local value=pet:GetAttribute(key)
            if value~=nil then return key,tostring(value) end
        end
    end
    function CustomPetIdentity.record(pet)
        if not state.ids[pet]then state.serial+=1;state.ids[pet]=state.serial end
        local ref=state.session..":"..state.ids[pet];state.refs[ref]=pet
        local key,id=stableId(pet)
        return {name=pet.Name,rarity=pet.Parent.Name,ref=ref,number=state.ids[pet],key=key,id=id}
    end
    function CustomPetIdentity.resolve(value,folder,used)
        if type(value)~="table"then return nil end
        local pet=state.refs[value.ref]
        if owned(pet,folder)and not(used and used[pet])then return pet end
        if value.key and value.id and folder then
            local found
            for _,tier in ipairs(folder:GetChildren())do for _,candidate in ipairs(tier:GetChildren())do
                local id=candidate:GetAttribute(value.key)
                if owned(candidate,folder)and id~=nil and tostring(id)==value.id then
                    if found then return nil end
                    found=candidate
                end
            end end
            if found and not(used and used[found])then return found end
        end
        -- Never silently substitute a same-name copy if the exact instance disappeared.
        return nil
    end
    function CustomPetIdentity.label(value)
        if type(value)=="table"then return tostring(value.name).." #"..tostring(value.number or "?")end
        return value or "Nenhum"
    end
    function CustomPetIdentity.prepare(slots,folder,maxSlots)
        local used={}
        -- Reserve all exact selections before migrating old name-only configurations.
        for i=1,maxSlots do local pet=CustomPetIdentity.resolve(slots[i],folder);if pet then used[pet]=true end end
        for i=1,maxSlots do
            local value=slots[i]
            if type(value)=="string"and value~="Nenhum"and folder then
                local found
                for _,tier in ipairs(folder:GetChildren())do for _,pet in ipairs(tier:GetChildren())do
                    if not found and owned(pet,folder)and pet.Name==value and not used[pet]then found=pet end
                end end
                if found then slots[i]=CustomPetIdentity.record(found);used[found]=true end
            end
        end
    end
    function CustomPetIdentity.options(slots,index,folder,maxSlots)
        CustomPetIdentity.prepare(slots,folder,maxSlots)
        local used={}
        for i=1,maxSlots do if i~=index then local pet=CustomPetIdentity.resolve(slots[i],folder);if pet then used[pet]=true end end end
        local options={{Text="Nenhum",Value="Nenhum"}}
        if folder then for _,tier in ipairs(folder:GetChildren())do for _,pet in ipairs(tier:GetChildren())do
            if owned(pet,folder)and not used[pet]then
                local value=CustomPetIdentity.record(pet)
                table.insert(options,{Text=pet.Name,Value=value,Pet=pet})
            end
        end end end
        table.sort(options,function(a,b)
            if a.Value=="Nenhum"then return b.Value~="Nenhum"end
            if b.Value=="Nenhum"then return false end
            if a.Text==b.Text then return a.Value.number<b.Value.number end
            return a.Text:lower()<b.Text:lower()
        end)
        return options
    end
end

local function ArasakaPetPicture(name)
    local owner=game:GetService("Players").LocalPlayer
    local folder=owner:FindFirstChild("petsFolder")
    if type(name)=="table"then
        local pet=CustomPetIdentity.resolve(name,folder)
        return pet and pet.Value or ""
    end
    if folder then
        for _,tier in ipairs(folder:GetChildren())do
            for _,pet in ipairs(tier:GetChildren())do
                if pet.Name==name and pet:IsA("StringValue")then return pet.Value end
            end
        end
    end
    return ""
end
local function ArasakaAuraPicture(auraOrName)
    local auraName = typeof(auraOrName) == "Instance" and auraOrName.Name or tostring(auraOrName or "")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local shared = ReplicatedStorage:FindFirstChild("shared")
    local runtime = shared and shared:FindFirstChild("runtime")
    local previews = runtime and runtime:FindFirstChild("auraIndexPreviews")
    local preview = previews and previews:FindFirstChild(auraName)
    if preview then
        if preview:IsA("ParticleEmitter") then return preview.Texture end
        if preview:IsA("ImageLabel") or preview:IsA("ImageButton") then return preview.Image end
        for _, child in ipairs(preview:GetDescendants()) do
            if child:IsA("ParticleEmitter") then return child.Texture end
            if child:IsA("ImageLabel") or child:IsA("ImageButton") then return child.Image end
        end
    end
    if typeof(auraOrName) ~= "Instance" then return "" end
    local image = auraOrName:FindFirstChild("image")
    if image then
        if image:IsA("StringValue") then return image.Value end
        if image:IsA("ParticleEmitter") then return image.Texture end
        if image:IsA("ImageLabel") or image:IsA("ImageButton") then return image.Image end
    end
    for _, child in ipairs(auraOrName:GetDescendants()) do
        if child:IsA("ParticleEmitter") then return child.Texture end
    end
    return ""
end
local function AbrirMenuSelecao(titulo, listaOpcoes, callback, selectedValues, backCallback)
    local multiSelect = type(selectedValues) == "table"
    local defaultCardColor = Color3.fromRGB(13, 13, 13)
    local selectedCardColor = Color3.fromRGB(55, 10, 10)
    local petMode=titulo:lower():find("pet",1,true) or titulo:find("Time Treino",1,true) or titulo:find("Time Rebirth",1,true)
    local auraMode=titulo:lower():find("aura",1,true) ~= nil
    local visualMode=petMode or auraMode
    local oldDrop = targetGui:FindFirstChild("ArasakaDropdown_Gui")
    if oldDrop then oldDrop:Destroy() end
    local dropGui = Instance.new("ScreenGui")
    dropGui.AutoLocalize = false
    -- The hub owns this language; experience localization must not rewrite it.
    if visualMode then dropGui.AutoLocalize=false end
    dropGui.Name = "ArasakaDropdown_Gui"
    dropGui.Parent = targetGui
    dropGui.IgnoreGuiInset = true
    dropGui.ResetOnSpawn = false
    dropGui.DisplayOrder = 5000
    dropGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local bgOverlay = Instance.new("TextButton", dropGui)
    bgOverlay.Size = UDim2.new(1, 0, 1, 0)
    bgOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    bgOverlay.BackgroundTransparency = 0.30
    bgOverlay.BorderSizePixel = 0
    bgOverlay.Text = ""
    bgOverlay.AutoButtonColor = false
    local mainFrame = Instance.new("Frame", dropGui)
    mainFrame.Size = UDim2.new(0, 500, 0, 450)
    mainFrame.Position = UDim2.new(0.5, -250, 0.5, -225)
    mainFrame.BackgroundColor3 = Color3.fromRGB(6, 6, 6)
    mainFrame.BorderSizePixel = 0
    local camera=workspace.CurrentCamera
    local view=camera and camera.ViewportSize or Vector2.new(800,600)
    local scale=Instance.new("UIScale",mainFrame);scale.Scale=1
    mainFrame.Size=UDim2.fromOffset(math.max(220,math.min(500,view.X-24)),math.max(220,math.min(450,view.Y-24)))
    local petColumns=mainFrame.Size.X.Offset<400 and 2 or 3
    mainFrame.AnchorPoint=Vector2.new(.5,.5);mainFrame.Position=UDim2.fromScale(.5,.5)
    mainFrame.Active = true
    mainFrame.Draggable = not UserInputService.TouchEnabled
    Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 4)
    local stroke = Instance.new("UIStroke", mainFrame)
    stroke.Color = Color3.fromRGB(150, 25, 25)
    stroke.Thickness = 1
    local topLine = Instance.new("Frame", mainFrame)
    topLine.Visible = false
    topLine.Size = UDim2.new(1, 0, 0, 3)
    topLine.BackgroundColor3 = Color3.fromRGB(215, 50, 50)
    topLine.BorderSizePixel = 0
    local header = Instance.new("Frame", mainFrame)
    header.Size = UDim2.new(1, 0, 0, 58)
    header.Position = UDim2.new(0, 0, 0, 3)
    header.BackgroundColor3 = Color3.fromRGB(9, 9, 9)
    header.BorderSizePixel = 0
    header.BackgroundTransparency = 1
    local logo = Instance.new("ImageLabel", header)
    logo.Size = UDim2.new(0, 30, 0, 30)
    logo.Position = UDim2.new(0, 14, 0.5, -15)
    logo.BackgroundTransparency = 1
    logo.Image = "rbxassetid://132397224962668"
    logo.ScaleType = Enum.ScaleType.Fit
    local titleLbl = Instance.new("TextLabel", header)
    titleLbl.Size = UDim2.new(1, -90, 0, 22)
    titleLbl.Position = UDim2.new(0, 52, 0, 9)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = "ARASAKA // " .. string.upper(titulo)
    titleLbl.TextColor3 = Color3.fromRGB(235, 235, 235)
    titleLbl.Font = Enum.Font.GothamBlack
    titleLbl.TextSize = 13
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    local subLbl = Instance.new("TextLabel", header)
    subLbl.Size = UDim2.new(1, -90, 0, 14)
    subLbl.Position = UDim2.new(0, 52, 0, 31)
    subLbl.BackgroundTransparency = 1
    subLbl.Text = "CORPORATION // SELECT MODULE"
    subLbl.TextColor3 = Color3.fromRGB(155, 35, 35)
    subLbl.Font = Enum.Font.Code
    subLbl.TextSize = 8
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    local closeBtn = Instance.new("TextButton", header)
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -39, 0.5, -14)
    closeBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    closeBtn.BorderSizePixel = 0
    closeBtn.Text = "×"
    closeBtn.TextColor3 = Color3.fromRGB(215, 50, 50)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 16
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 3)
    local closeStroke = Instance.new("UIStroke", closeBtn)
    closeStroke.Color = Color3.fromRGB(45, 45, 45)
    local backBtn
    if backCallback then
        backBtn = Instance.new("TextButton", header)
        backBtn.Size = UDim2.new(0, 28, 0, 28)
        backBtn.Position = UDim2.new(1, -75, 0.5, -14)
        backBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
        backBtn.BorderSizePixel = 0
        backBtn.Text = "←"
        backBtn.TextColor3 = Color3.fromRGB(215, 50, 50)
        backBtn.Font = Enum.Font.GothamBold
        backBtn.TextSize = 16
        Instance.new("UICorner", backBtn).CornerRadius = UDim.new(0, 3)
        local backStroke = Instance.new("UIStroke", backBtn)
        backStroke.Color = Color3.fromRGB(45, 45, 45)
    end
    local separator = Instance.new("Frame", mainFrame)
    separator.Size = UDim2.new(1, -24, 0, 1)
    separator.Position = UDim2.new(0, 12, 0, 65)
    separator.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
    separator.BorderSizePixel = 0
    local petSearch=nil
    if visualMode then
        petSearch=Instance.new("TextBox",mainFrame)
        petSearch.Name="PetNameSearch";petSearch.Position=UDim2.fromOffset(12,74)
        petSearch.Size=UDim2.new(1,-24,0,32);petSearch.BackgroundColor3=Color3.fromRGB(23,23,28)
        petSearch.BorderSizePixel=0;petSearch.Font=Enum.Font.Gotham;petSearch.TextSize=14
        petSearch.PlaceholderText=auraMode and "Buscar aura pelo nome..." or "Buscar pet pelo nome..."
        petSearch.Text="";petSearch.ClearTextOnFocus=false
        petSearch.TextColor3=Color3.fromRGB(235,235,240)
        Instance.new("UICorner",petSearch).CornerRadius=UDim.new(0,7)
    end
    local scroll = Instance.new("ScrollingFrame", mainFrame)
    scroll.Size = UDim2.new(1, -24, 1, visualMode and -127 or -91)
    scroll.Position = UDim2.new(0, 12, 0, visualMode and 112 or 76)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = UserInputService.TouchEnabled and 7 or 3
    scroll.ScrollBarImageColor3 = Color3.fromRGB(110, 20, 20)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.ScrollingEnabled = true
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.ElasticBehavior = Enum.ElasticBehavior.Never
    scroll.Active = true
    local layout = Instance.new(visualMode and "UIGridLayout" or "UIListLayout", scroll)
    if visualMode then
        layout.CellSize=UDim2.new(1/petColumns,-8,0,132)
        layout.CellPadding=UDim2.fromOffset(8,8)
        layout.FillDirectionMaxCells=petColumns
    else layout.Padding=UDim.new(0,7) end
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    local padding = Instance.new("UIPadding", scroll)
    padding.PaddingBottom = UDim.new(0, 8)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
    end)
    local dropConnections = {}
    if petSearch then table.insert(dropConnections,petSearch:GetPropertyChangedSignal("Text"):Connect(function()
        local query=petSearch.Text:lower()
        for _,card in ipairs(scroll:GetChildren())do
            local name=card:GetAttribute("PetSearchName")
            if name then card.Visible=query==""or name:find(query,1,true)~=nil end
        end
        scroll.CanvasPosition=Vector2.zero
    end))end

    local function fecharDropdown()
        for _, conn in ipairs(dropConnections) do conn:Disconnect() end
        dropConnections = {}
        if dropGui then dropGui:Destroy() end
    end
    table.insert(dropConnections, closeBtn.Activated:Connect(fecharDropdown))
    if backBtn then
        table.insert(dropConnections, backBtn.Activated:Connect(function()
            fecharDropdown()
            backCallback()
        end))
    end
    table.insert(dropConnections, bgOverlay.Activated:Connect(fecharDropdown))
    for index, itemData in ipairs(listaOpcoes) do
        local nameText = typeof(itemData) == "table" and itemData.Text or tostring(itemData)
        local valueData = typeof(itemData) == "table" and itemData.Value or itemData
        local itemBtn = Instance.new("TextButton", scroll)
        itemBtn:SetAttribute("PetSearchName",nameText:lower())
        itemBtn.LayoutOrder = index
        itemBtn.Size = UDim2.new(1, -6, 0, 64)
        itemBtn.BackgroundColor3 = multiSelect and selectedValues[valueData] and selectedCardColor or defaultCardColor
        itemBtn.BorderSizePixel = 0
        itemBtn.Text = ""
        itemBtn.AutoButtonColor = false
        Instance.new("UICorner", itemBtn).CornerRadius = UDim.new(0, 8)
        local itemLine = Instance.new("Frame", itemBtn)
        itemLine.Visible = false
        itemLine.Size = UDim2.new(0, 2, 1, 0)
        itemLine.BackgroundColor3 = Color3.fromRGB(120, 22, 22)
        itemLine.BorderSizePixel = 0
        local indexLbl = Instance.new("TextLabel", itemBtn)
        indexLbl.Size = UDim2.new(0, 28, 1, 0)
        indexLbl.Position = UDim2.new(0, 7, 0, 0)
        indexLbl.BackgroundTransparency = 1
        indexLbl.Text = string.format("%02d", index)
        indexLbl.TextColor3 = Color3.fromRGB(75, 75, 75)
        indexLbl.Font = Enum.Font.Code
        indexLbl.TextSize = 12
        local itemLbl = Instance.new("TextLabel")
        if visualMode then
            itemLbl.AutoLocalize=false
            itemLbl:SetAttribute("ArasakaNoTranslate",true)
        end
        itemLbl.Parent=itemBtn
        itemLbl.Size = UDim2.new(1, -45, 1, 0)
        itemLbl.Position = UDim2.new(0, 36, 0, 0)
        itemLbl.BackgroundTransparency = 1
        if visualMode then
            itemLbl.AutoLocalize=false
            itemLbl:SetAttribute("ArasakaNoTranslate",true)
        end
        itemLbl.Text = nameText
        itemLbl.TextColor3 = Color3.fromRGB(210, 210, 210)
        itemLbl.Font = Enum.Font.GothamMedium
        itemLbl.TextSize = 12
        itemLbl.TextXAlignment = Enum.TextXAlignment.Left
        itemLbl.TextTruncate = Enum.TextTruncate.AtEnd
        local isPlayer=typeof(valueData)=="Instance" and valueData:IsA("Player")
        if visualMode or isPlayer then
            indexLbl.Visible=false
            local photo=Instance.new("ImageLabel",itemBtn)
            photo.Name=petMode and "PetPicture" or (auraMode and "AuraPicture" or "PlayerAvatar")
            photo.BackgroundTransparency=1;photo.BorderSizePixel=0
            photo.ScaleType=Enum.ScaleType.Fit
            if visualMode then
                local exact=type(itemData)=="table"and itemData.Pet
                local exactAura=type(itemData)=="table"and itemData.Aura
                local auraName=type(itemData)=="table"and itemData.AuraName
                photo.Image=auraMode and ArasakaAuraPicture(exactAura or auraName)
                    or (exact and exact.Value or ArasakaPetPicture(tostring(valueData)))
                photo.Size=UDim2.fromOffset(68,68);photo.Position=UDim2.new(.5,-34,0,8)
                itemLbl.Position=UDim2.fromOffset(7,82);itemLbl.Size=UDim2.new(1,-14,0,42)
                itemLbl.TextWrapped=true;itemLbl.TextSize=14
                itemLbl.TextXAlignment=Enum.TextXAlignment.Center
                if exact then
                    layout.CellSize=UDim2.new(1/petColumns,-8,0,184)
                    photo.Size=UDim2.fromOffset(60,58);photo.Position=UDim2.new(.5,-30,0,7)
                    itemLbl.Position=UDim2.fromOffset(6,70);itemLbl.Size=UDim2.new(1,-12,0,36);itemLbl.TextSize=13
                    itemLbl.TextXAlignment=Enum.TextXAlignment.Left
                    local function detail(text,x,y,w,color)
                        local label=Instance.new("TextLabel",itemBtn);label.BackgroundTransparency=1
                        label.Position=UDim2.new(x,6,0,y);label.Size=UDim2.new(w,-12,0,22)
                        label.Font=Enum.Font.Gotham;label.TextSize=12;label.Text=text
                        label.TextColor3=color or Color3.fromRGB(170,170,180)
                        label.TextXAlignment=Enum.TextXAlignment.Left;label.TextWrapped=true
                        return label
                    end
                    detail("#"..valueData.number,0,2,.5)
                    local level=exact:FindFirstChild("level")
                    local lv=detail("Nv. "..tostring(level and level.Value or 1),.5,2,.5)
                    lv.TextXAlignment=Enum.TextXAlignment.Right
                    local enchant=exact:GetAttribute("Enchant")
                    local tier=tonumber(exact:GetAttribute("EnchantTier"))or 1
                    local definitions={Might={"Força","Força",{10,25,50,100}},Fortitude={"Durabilidade","Durabilidade",{10,25,50,100}},Swiftness={"Agilidade","Agilidade",{10,25,50,100}},Ferocity={"Ferocidade","Dano",{10,25,50,100}},Juggernaut={"Colosso","Força + durabilidade",{6,15,30,60}},Frenzy={"Frenesi","Força + agilidade",{6,15,30,60}},Endurance={"Resistência","Durabilidade + agilidade",{6,15,30,60}}}
                    local def=definitions[enchant]
                    detail(def and(def[1].." · Nível "..tier)or"Sem passiva",0,110,1)
                    if def then
                        local effects=detail(def[2]..": +"..tostring(def[3][tier]or 0).."%",0,137,1,Color3.fromRGB(103,218,173))
                        effects.Size=UDim2.new(1,-12,0,40);effects.TextYAlignment=Enum.TextYAlignment.Top
                    end
                end

            else
                photo.Image="rbxthumb://type=AvatarHeadShot&id="..valueData.UserId.."&w=150&h=150"
                photo.Size=UDim2.fromOffset(44,44);photo.Position=UDim2.fromOffset(10,10)
                photo.ScaleType=Enum.ScaleType.Crop
                Instance.new("UICorner",photo).CornerRadius=UDim.new(1,0)
                itemLbl.Text=valueData.DisplayName
                itemLbl.Position=UDim2.fromOffset(66,8);itemLbl.Size=UDim2.new(1,-76,0,24);itemLbl.TextSize=15
                local username=Instance.new("TextLabel",itemBtn)
                username.BackgroundTransparency=1;username.Position=UDim2.fromOffset(66,34);username.Size=UDim2.new(1,-76,0,20)
                username.Text="@"..valueData.Name;username.TextColor3=Color3.fromRGB(145,145,155)
                username.Font=Enum.Font.Gotham;username.TextSize=12;username.TextXAlignment=Enum.TextXAlignment.Left
            end
        end
        if auraMode and type(itemData) == "table" and tonumber(itemData.Count) then
            local countBadge = Instance.new("TextLabel", itemBtn)
            countBadge.Name = "AuraCount"
            countBadge.AnchorPoint = Vector2.new(1, 0)
            countBadge.Position = UDim2.new(1, -6, 0, 6)
            countBadge.Size = UDim2.fromOffset(38, 22)
            countBadge.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
            countBadge.BorderSizePixel = 0
            countBadge.ZIndex = itemBtn.ZIndex + 1
            countBadge.Text = tostring(itemData.Count)
            countBadge.TextColor3 = Color3.new(1, 1, 1)
            countBadge.Font = Enum.Font.GothamBold
            countBadge.TextSize = 12
            Instance.new("UICorner", countBadge).CornerRadius = UDim.new(0, 6)
        end

        table.insert(dropConnections, itemBtn.MouseEnter:Connect(function()
            itemBtn.BackgroundColor3 = multiSelect and selectedValues[valueData]
                and Color3.fromRGB(75, 12, 12)
                or Color3.fromRGB(34, 9, 9)
            itemLine.BackgroundColor3 = Color3.fromRGB(215, 50, 50)
            itemLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        end))
        table.insert(dropConnections, itemBtn.MouseLeave:Connect(function()
            itemBtn.BackgroundColor3 = multiSelect and selectedValues[valueData] and selectedCardColor or defaultCardColor
            itemLine.BackgroundColor3 = Color3.fromRGB(120, 22, 22)
            itemLbl.TextColor3 = Color3.fromRGB(210, 210, 210)
        end))
        table.insert(dropConnections, itemBtn.Activated:Connect(function()
            callback(valueData, nameText)
            if multiSelect then
                local selected = selectedValues[valueData] == true
                itemBtn.BackgroundColor3 = selected and selectedCardColor or defaultCardColor
                itemLbl.TextColor3 = Color3.fromRGB(210, 210, 210)
            else
                fecharDropdown()
            end
        end))
    end
end
function UI:BuildArasakaStyles(tab)
    local world=game:GetService("Workspace")
    local owner="UI.ArasakaStyles"
    local savedMaterials=setmetatable({}, {__mode="k"})
    local savedLighting=nil
    local mutedEffects={}
    local ownedEffects={}
    local generation=0
    local activeMaterial=nil
    local activeIndex=nil
    local destroyed=false
    local buttons={}
    local properties={"Ambient","OutdoorAmbient","Brightness","GlobalShadows","ClockTime"}
    local function eligible(part)
        if not part:IsA("BasePart") or part.Transparency>=1 then return false end
        local ancestor=part.Parent
        while ancestor and ancestor~=world do
            if ancestor:IsA("Tool") or (ancestor:IsA("Model") and ancestor:FindFirstChildOfClass("Humanoid")) then return false end
            ancestor=ancestor.Parent
        end
        return ancestor==world
    end
    local function restoreMaterials()
        for part,data in pairs(savedMaterials) do
            if part.Parent then pcall(function()
                part.Material=data.material
                part.MaterialVariant=data.variant
                part.CustomPhysicalProperties=data.physics
            end) end
        end
        table.clear(savedMaterials)
    end
    local function clearOwned()
        for _,effect in ipairs(ownedEffects) do effect:Destroy() end
        table.clear(ownedEffects)
    end
    local function restore()
        generation=generation+1
        activeIndex=nil; activeMaterial=nil
        clearOwned()
        restoreMaterials()
        if savedLighting then
            for property,value in pairs(savedLighting) do pcall(function() Lighting[property]=value end) end
            savedLighting=nil
        end
        for effect,enabled in pairs(mutedEffects) do
            if effect.Parent then pcall(function() effect.Enabled=enabled end) end
        end
        table.clear(mutedEffects)
    end
    local function effect(class,values)
        local obj=Instance.new(class)
        obj.Name="ArasakaStyle_"..class
        for property,value in pairs(values) do obj[property]=value end
        obj.Parent=Lighting
        table.insert(ownedEffects,obj)
    end
    local function paint(part)
        if not activeMaterial or not eligible(part) then return end
        pcall(function()
            if not savedMaterials[part] then
                savedMaterials[part]={material=part.Material,variant=part.MaterialVariant,physics=part.CustomPhysicalProperties}
            end
            local physics=part.CurrentPhysicalProperties
            part.CustomPhysicalProperties=physics
            part.Material=activeMaterial
            part.MaterialVariant=""
        end)
    end
    local styles={
        {name="Realista / PBR",description="Luz de tarde, raios de sol e foco suave. Mantem os materiais.",color=Color3.fromRGB(218,223,235),time=15,brightness=3,
         effects={{"SunRaysEffect",{Intensity=.15,Spread=.6}},{"DepthOfFieldEffect",{FocusDistance=50,InFocusRadius=30,NearIntensity=.1,FarIntensity=.15}},{"Atmosphere",{Density=.25,Color=Color3.fromRGB(200,200,210)}}}},
        {name="Inverno Rigoroso",description="Gelo, tons frios e neblina azul.",color=Color3.fromRGB(150,200,255),material=Enum.Material.Ice,time=8,ambient=Color3.fromRGB(150,200,255),
         effects={{"ColorCorrectionEffect",{TintColor=Color3.fromRGB(200,230,255),Saturation=-.4}},{"Atmosphere",{Density=.6,Color=Color3.fromRGB(200,230,255),Haze=3}}}},
        {name="Dark Fantasy",description="Pedra escura, noite e atmosfera sombria.",color=Color3.fromRGB(159,188,158),material=Enum.Material.Slate,time=0,ambient=Color3.fromRGB(20,30,25),outdoor=Color3.fromRGB(10,15,12),
         effects={{"ColorCorrectionEffect",{Saturation=-.6,Contrast=.3,TintColor=Color3.fromRGB(150,170,150)}},{"Atmosphere",{Density=.8,Color=Color3.fromRGB(20,30,25)}}}},
        {name="Velho Oeste (Sepia)",description="Areia, por do sol e cores quentes.",color=Color3.fromRGB(230,175,117),material=Enum.Material.Sand,time=17,ambient=Color3.fromRGB(150,100,50),
         effects={{"ColorCorrectionEffect",{TintColor=Color3.fromRGB(255,200,150),Saturation=-.2,Contrast=.2}},{"SunRaysEffect",{Intensity=.3,Spread=.8}}}},
        {name="Apocalipse Toxico",description="Metal oxidado, contraste forte e neblina verde.",color=Color3.fromRGB(153,235,104),material=Enum.Material.CorrodedMetal,time=12,ambient=Color3.fromRGB(30,80,30),
         effects={{"ColorCorrectionEffect",{TintColor=Color3.fromRGB(180,255,180),Contrast=.4,Saturation=.5}},{"Atmosphere",{Density=.65,Color=Color3.fromRGB(50,150,50),Haze=5}}}},
        {name="Dreamcore (Surreal)",description="Acabamento de brinquedo, tons rosa e brilho intenso.",color=Color3.fromRGB(255,161,221),material=Enum.Material.SmoothPlastic,time=14,
         effects={{"ColorCorrectionEffect",{TintColor=Color3.fromRGB(255,210,255),Saturation=1,Contrast=-.1}},{"BloomEffect",{Intensity=1.5,Size=40}}}},
    }
    local scroll=Instance.new("ScrollingFrame")
    scroll.Name="ArasakaVisualStyles"; scroll.Size=UDim2.new(1,-24,1,-12); scroll.Position=UDim2.fromOffset(12,6)
    scroll.BackgroundTransparency=1; scroll.BorderSizePixel=0; scroll.ScrollBarThickness=4
    scroll.ScrollBarImageColor3=Color3.fromRGB(236,64,88); scroll.CanvasSize=UDim2.new(); scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
    scroll.Parent=tab
    local list=Instance.new("UIListLayout",scroll);list.Padding=UDim.new(0,8);list.SortOrder=Enum.SortOrder.LayoutOrder
    local function label(parent,text,size,pos,font,color)
        local obj=Instance.new("TextLabel");obj.BackgroundTransparency=1;obj.Text=text;obj.Size=size;obj.Position=pos
        obj.Font=font;obj.TextColor3=color;obj.TextSize=13;obj.TextXAlignment=Enum.TextXAlignment.Left;obj.Parent=parent
        return obj
    end
    local legacy=Instance.new("Frame",scroll)
    legacy.Name="ExistingVisualControls"
    legacy.LayoutOrder=0
    legacy.Size=UDim2.new(1,-8,0,522)
    legacy.BackgroundTransparency=1
    self.VisualControlsContainer=legacy
    local effectsTitle=Instance.new("TextLabel",legacy)
    effectsTitle.BackgroundTransparency=1;effectsTitle.Size=UDim2.new(1,0,0,24)
    effectsTitle.Text="EFEITOS VISUAIS";effectsTitle.TextColor3=Color3.fromRGB(242,245,251)
    effectsTitle.Font=Enum.Font.GothamBold;effectsTitle.TextSize=17;effectsTitle.TextXAlignment=Enum.TextXAlignment.Left
    local effectsHint=Instance.new("TextLabel",legacy)
    effectsHint.BackgroundTransparency=1;effectsHint.Position=UDim2.fromOffset(0,25);effectsHint.Size=UDim2.new(1,0,0,22)
    effectsHint.Text="Clique no cartao para ligar ou desligar o efeito."
    effectsHint.TextColor3=Color3.fromRGB(205,205,205);effectsHint.Font=Enum.Font.Gotham;effectsHint.TextSize=13
    effectsHint.TextXAlignment=Enum.TextXAlignment.Left
    local header=Instance.new("Frame",tab);header.Visible=false;header.LayoutOrder=1;header.Size=UDim2.new(1,-8,0,74);header.BackgroundTransparency=1
    local heading=label(header,"ESTILOS VISUAIS",UDim2.new(1,0,0,24),UDim2.fromOffset(0,0),Enum.Font.GothamBold,Color3.fromRGB(242,245,251));heading.TextSize=17
    local hint=label(header,"Escolha um estilo. Clique no ativo para voltar ao original.",UDim2.new(1,0,0,32),UDim2.fromOffset(0,25),Enum.Font.Gotham,Color3.fromRGB(205,205,205));hint.TextWrapped=true
    local status=label(header,"Original ativo",UDim2.new(1,0,0,16),UDim2.fromOffset(0,58),Enum.Font.GothamMedium,Color3.fromRGB(99,216,178));status.TextSize=11
    local function refresh()
        for index,data in ipairs(buttons) do
            local selected=activeIndex==index
            data.card.BackgroundColor3=selected and Color3.fromRGB(42,20,23) or Color3.fromRGB(16,16,16)
            data.indicator.Text=selected and "ATIVO" or "APLICAR"
            data.indicator.TextColor3=selected and Color3.fromRGB(99,216,178) or Color3.fromRGB(230,230,230)
            data.stroke.Color=selected and styles[index].color or Color3.fromRGB(55,45,46)
        end
    end
    local function apply(index)
        if destroyed then return end
        if activeIndex==index then restore();status.Text="Original restaurado";refresh();Core:Notify("VISUAL", "Visual original restaurado.", 2);return end
        restore()
        local preset=styles[index]
        savedLighting={}
        for _,property in ipairs(properties) do savedLighting[property]=Lighting[property] end
        for _,existing in ipairs(Lighting:GetChildren()) do
            if existing:IsA("PostEffect") then mutedEffects[existing]=existing.Enabled;existing.Enabled=false end
        end
        local ok,err=pcall(function()
            Lighting.Ambient=preset.ambient or Color3.fromRGB(128,128,128)
            Lighting.OutdoorAmbient=preset.outdoor or Color3.fromRGB(128,128,128)
            Lighting.Brightness=preset.brightness or 2;Lighting.GlobalShadows=true;Lighting.ClockTime=preset.time
            for _,entry in ipairs(preset.effects) do
                if entry[1]=="Atmosphere" then
                    local existing=Lighting:FindFirstChildOfClass("Atmosphere")
                    if existing then
                        local backup={}
                        for property,value in pairs(entry[2]) do backup[property]=existing[property];existing[property]=value end
                        Core:AddCleanup(owner.."Atmosphere",function()
                            if existing.Parent then for property,value in pairs(backup) do existing[property]=value end end
                        end)
                    else effect(entry[1],entry[2]) end
                else effect(entry[1],entry[2]) end
            end
        end)
        if not ok then restore();Core:CleanupOwner(owner.."Atmosphere");status.Text="Nao foi possivel aplicar. Visual restaurado.";warn(err);refresh();return end
        activeIndex=index;activeMaterial=preset.material
        Core:Notify("VISUAL", preset.name.." ativado.", 2)
        status.Text="Ativo: "..preset.name
        refresh()
        if not activeMaterial then return end
        local token=generation
        task.spawn(function()
            for i,part in ipairs(world:GetDescendants()) do
                if destroyed or token~=generation then return end
                paint(part)
                if i%180==0 then task.wait() end
            end
        end)
    end
    local restoreBase=restore
    restore=function() restoreBase();Core:CleanupOwner(owner.."Atmosphere") end
    for index,preset in ipairs(styles) do
        local card=Instance.new("TextButton",scroll);card.Name="Style_"..index;card.LayoutOrder=index+1;card.Size=UDim2.new(1,-8,0,84)
        card.Text="";card.AutoButtonColor=false;card.BorderSizePixel=0;card.BackgroundColor3=Color3.fromRGB(16,16,16)
        Instance.new("UICorner",card).CornerRadius=UDim.new(0,8)
        local stroke=Instance.new("UIStroke",card);stroke.Color=Color3.fromRGB(55,45,46)
        local accent=Instance.new("Frame",card);accent.Size=UDim2.new(0,3,1,-20);accent.Position=UDim2.fromOffset(0,10);accent.BorderSizePixel=0;accent.BackgroundColor3=preset.color
        local name=label(card,preset.name,UDim2.new(1,-125,0,24),UDim2.fromOffset(14,9),Enum.Font.GothamBold,preset.color);name.TextSize=15
        local desc=label(card,preset.description,UDim2.new(1,-125,0,43),UDim2.fromOffset(14,33),Enum.Font.GothamMedium,Color3.fromRGB(220,220,220));desc.TextSize=13;desc.TextWrapped=true
        local indicator=label(card,"APLICAR",UDim2.fromOffset(78,24),UDim2.new(1,-92,.5,-12),Enum.Font.GothamBold,Color3.fromRGB(230,230,230));indicator.TextSize=13;indicator.TextXAlignment=Enum.TextXAlignment.Right
        buttons[index]={card=card,stroke=stroke,indicator=indicator}
        Core:TrackConnection(owner,card.Activated:Connect(function() apply(index) end))
    end
    local reset=Instance.new("TextButton",scroll);reset.LayoutOrder=9;reset.Size=UDim2.new(1,-8,0,38);reset.Text="RESTAURAR VISUAL ORIGINAL";reset.Font=Enum.Font.GothamBold;reset.TextSize=13;reset.TextColor3=Color3.fromRGB(240,243,248);reset.BackgroundColor3=Color3.fromRGB(24,24,24);reset.BorderSizePixel=0
    Instance.new("UICorner",reset).CornerRadius=UDim.new(0,7)
    Core:TrackConnection(owner,reset.Activated:Connect(function() restore();status.Text="Original restaurado";refresh();Core:Notify("VISUAL", "Visual original restaurado.", 2) end))
    Core:TrackConnection(owner,world.DescendantAdded:Connect(function(obj)
        if activeMaterial then task.defer(function() if not destroyed and activeMaterial and obj.Parent then paint(obj) end end) end
    end))
    Core:AddCleanup(owner,function() destroyed=true;restore() end)
    Core:TrackConnection("UI",tab.Destroying:Connect(function() Core:CleanupOwner(owner) end))
end

function UI:Start()
    Core:AddCleanup("UI", function()
        Core:SetBossInverted("Normal", false)
    end)
    Core:AddCleanup("UI", function() ArasakaI18n:Stop() end)
    local startTime = os.time()
    local FormatNumber = Utils.FormatNumber
    local function getMuscleEvent() return Utils.GetMuscleEvent(player) end
    local function getRebirthRemote() return Utils.GetRebirthRemote(ReplicatedStorage) end
    for _, staleName in ipairs({uiName, "ArasakaGlobalNotices", "ArasakaNotificationGui", "ArasakaChatNotifications"}) do
        local old = targetGui:FindFirstChild(staleName)
        if old and old:IsA("ScreenGui") then old:Destroy() end
    end
    for _, oldSound in ipairs(SoundService:GetChildren()) do
        if oldSound:IsA("Sound") and oldSound.Name == "ArasakaUIClick" then
            oldSound:Destroy()
        end
    end
    local clickSound = Instance.new("Sound", SoundService)
    clickSound.Name = "ArasakaUIClick"
    clickSound.SoundId = "rbxassetid://4499400560"
    clickSound.Volume = 1
    Core:AddCleanup("UI", function()
        if clickSound then
            pcall(function() clickSound:Destroy() end)
            clickSound = nil
        end
    end)
    local function playClickSound()
        if clickSound then pcall(function() clickSound:Play() end) end
    end
    local screenGui = Instance.new("ScreenGui", targetGui)
    screenGui.AutoLocalize = false
    screenGui.Name = uiName
    screenGui.DisplayOrder = 1000
    screenGui.ResetOnSpawn = false
    self.ScreenGui = screenGui
    local frame = Instance.new("Frame", screenGui)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.new(0.5, 0, 0.5, 0)
    frame.BackgroundColor3 = Color3.fromRGB(6, 6, 6)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = false
    frame.ClipsDescendants = true
    local uiScale = Instance.new("UIScale")
    local camera = workspace.CurrentCamera
    local viewportX = camera and camera.ViewportSize.X or 1920
    local viewportY = camera and camera.ViewportSize.Y or 1080
    local isMobileUI = UserInputService.TouchEnabled
    local mobileFit = math.min(viewportX / 1100, viewportY / 700)
    local mobileMinimizedScale = math.clamp(mobileFit * 0.70, 0.36, 0.55)
    local mobileOpenScale = math.clamp(mobileFit * 0.92, 0.52, 0.78)
    if isMobileUI then
        frame.Size = UDim2.new(0, 720, 0, 520)
        uiScale.Scale = mobileOpenScale
    else
        frame.Size = UDim2.new(0, 820, 0, 520)
        uiScale.Scale = 1
    end
    uiScale.Parent = frame
    ;(function()
        Core.PanelSizeMode=2
        Core.UpdatePanelSize=function()
            local view=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920,1080)
            local base=isMobileUI and mobileOpenScale or 1
            local multiplier=({.85,1,1.15})[Core.PanelSizeMode or 2]
            local fit=math.min((view.X-20)/frame.Size.X.Offset,(view.Y-24)/frame.Size.Y.Offset)
            uiScale.Scale=math.max(.1,math.min(base*multiplier,fit))
        end
        if workspace.CurrentCamera then Core:TrackConnection("UI",workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(Core.UpdatePanelSize))end
        Core.UpdatePanelSize()
        Core:AddCleanup("UI",function()Core.UpdatePanelSize=nil end)
    end)()

    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
    local uiStrokeMain = Instance.new("UIStroke", frame)
    uiStrokeMain.Color = Color3.fromRGB(66, 36, 39)
    uiStrokeMain.Thickness = 1
    uiStrokeMain.LineJoinMode = Enum.LineJoinMode.Round
    local topRed = Instance.new("Frame", frame)
    topRed.Visible = false
    topRed.Size = UDim2.new(1, -24, 0, 3)
    topRed.Position = UDim2.fromOffset(12, 0)
    Instance.new("UICorner", topRed).CornerRadius = UDim.new(1, 0)
    topRed.BackgroundColor3 = Color3.fromRGB(236, 64, 88)
    topRed.BorderSizePixel = 0
    topRed.ZIndex = 10
    local techLeft = Instance.new("Frame", frame)
    techLeft.Visible = false
    techLeft.Size = UDim2.new(0, 55, 0, 1)
    techLeft.Position = UDim2.new(0, 18, 0, 15)
    techLeft.BackgroundColor3 = Color3.fromRGB(100, 15, 15)
    techLeft.BorderSizePixel = 0
    local techRight = Instance.new("Frame", frame)
    techRight.Visible = false
    techRight.Size = UDim2.new(0, 55, 0, 1)
    techRight.Position = UDim2.new(1, -73, 0, 15)
    techRight.BackgroundColor3 = Color3.fromRGB(100, 15, 15)
    techRight.BorderSizePixel = 0
    local titleBar = Instance.new("Frame", frame)
    titleBar.Size = UDim2.new(1, 0, 0, 52)
    titleBar.Position = UDim2.new(0, 0, 0, 3)
    titleBar.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    titleBar.BackgroundTransparency = 1
    titleBar.BorderSizePixel = 0
     
     
    titleBar.Active = true
    local dragActive = false
    local dragStart = nil
    local frameStart = nil
    local activeTouch = nil
    local function clampMainWindow()
        local cam = workspace.CurrentCamera
        if not cam then return end
        local viewport = cam.ViewportSize
        local absSize = frame.AbsoluteSize
        local halfX = math.max(24, absSize.X * 0.5)
        local halfY = math.max(24, absSize.Y * 0.5)
        local currentCenterX = frame.AbsolutePosition.X + absSize.X * 0.5
        local currentCenterY = frame.AbsolutePosition.Y + absSize.Y * 0.5
        local x = math.clamp(currentCenterX, halfX, math.max(halfX, viewport.X - halfX))
        local y = math.clamp(currentCenterY, halfY, math.max(halfY, viewport.Y - halfY))
        frame.Position = UDim2.fromOffset(x, y)
    end
    local function beginDrag(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        dragActive = true
        activeTouch = input.UserInputType == Enum.UserInputType.Touch and input or nil
        dragStart = input.Position
        frameStart = frame.Position
    end
    local function updateDrag(input)
        if not dragActive or not Core:IsAlive() or not screenGui.Parent or not dragStart or not frameStart then return end
        if activeTouch and input ~= activeTouch then return end
        if not activeTouch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            frameStart.X.Scale, frameStart.X.Offset + delta.X,
            frameStart.Y.Scale, frameStart.Y.Offset + delta.Y
        )
        clampMainWindow()
    end
    local function endDrag(input)
        if not dragActive then return end
        if activeTouch and input ~= activeTouch then return end
        dragActive, activeTouch, dragStart, frameStart = false, nil, nil, nil
    end
    Core:AddCleanup("UI", function()
        dragActive, activeTouch, dragStart, frameStart = false, nil, nil, nil
    end)
    titleBar.InputBegan:Connect(beginDrag)
    Core:TrackConnection("UI", UserInputService.InputChanged:Connect(updateDrag))
    Core:TrackConnection("UI", UserInputService.TouchMoved:Connect(updateDrag))
    Core:TrackConnection("UI", UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            endDrag(input)
        end
    end))
    local decalImage = Instance.new("ImageLabel", titleBar)
    decalImage.Size = UDim2.new(0, 30, 0, 30)
    decalImage.Position = UDim2.new(0, 17, 0.5, -15)
    decalImage.BackgroundTransparency = 1
    decalImage.Image = "rbxassetid://132397224962668"
    decalImage.ScaleType = Enum.ScaleType.Fit
    local titleText = Instance.new("TextLabel", titleBar)
    titleText.Size = UDim2.new(0, 300, 0, 23)
    titleText.Position = UDim2.new(0, 57, 0, 8)
    titleText.BackgroundTransparency = 1
    titleText.Text = "ARASAKA"
    titleText.TextColor3 = Color3.fromRGB(244, 247, 252)
    titleText.Font = Enum.Font.GothamBlack
    titleText.TextSize = 18
    titleText.TextXAlignment = Enum.TextXAlignment.Left
    local subtitleText = Instance.new("TextLabel", titleBar)
    subtitleText.Size = UDim2.new(0, 360, 0, 16)
    subtitleText.Position = UDim2.new(0, 58, 0, 30)
    subtitleText.BackgroundTransparency = 1
    subtitleText.Text = "GRÁTIS  /  PAINEL DE CONTROLE"
    subtitleText.TextColor3 = Color3.fromRGB(236, 64, 88)
    subtitleText.Font = Enum.Font.GothamMedium
    subtitleText.TextSize = 13
    subtitleText.TextXAlignment = Enum.TextXAlignment.Left
    local onlineText = Instance.new("TextLabel", titleBar)
    onlineText.Size = UDim2.new(0, 190, 0, 20)
    onlineText.Position = UDim2.new(1, -250, 0, 7)
    onlineText.BackgroundTransparency = 1
    onlineText.Text = "● ONLINE"
    onlineText.TextColor3 = Color3.fromRGB(236, 64, 88)
    onlineText.Font = Enum.Font.GothamBold
    onlineText.TextSize = 12
    onlineText.TextXAlignment = Enum.TextXAlignment.Right
    local btnMinimizar = Instance.new("TextButton", titleBar)
    btnMinimizar.Size = UDim2.new(0, 30, 0, 30)
    btnMinimizar.Position = UDim2.new(1, -38, 0.5, -15)
    btnMinimizar.BackgroundColor3 = Color3.fromRGB(21, 21, 21)
    btnMinimizar.BorderSizePixel = 0
    btnMinimizar.Text = "—"
    btnMinimizar.TextColor3 = Color3.fromRGB(236, 64, 88)
    btnMinimizar.Font = Enum.Font.GothamBold
    btnMinimizar.TextSize = 16
    Instance.new("UICorner", btnMinimizar).CornerRadius = UDim.new(0, 3)
    local minStroke = Instance.new("UIStroke", btnMinimizar)
    minStroke.Color = Color3.fromRGB(55, 55, 55)
    minStroke.Thickness = 1
    local separator = Instance.new("Frame", frame)
    separator.Size = UDim2.new(1, -32, 0, 1)
    separator.Position = UDim2.new(0, 16, 0, 55)
    separator.BackgroundColor3 = Color3.fromRGB(48, 40, 40)
    separator.BorderSizePixel = 0
    local sidebar = Instance.new("ScrollingFrame", frame)
    sidebar.Size = UDim2.new(0, 155, 1, -57)
    sidebar.Position = UDim2.new(0, 0, 0, 57)
    sidebar.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
    sidebar.BorderSizePixel = 0
    Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 10)
    sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
    sidebar.ScrollingDirection = Enum.ScrollingDirection.Y
    sidebar.ScrollBarThickness = 4
    sidebar.ScrollBarImageColor3 = Color3.fromRGB(115, 25, 25)
    sidebar.ScrollBarImageTransparency = 0.15
    sidebar.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
    sidebar.ScrollingEnabled = true
    sidebar.Active = true
    local sideAccent = Instance.new("Frame", sidebar)
    sideAccent.Visible = false
    sideAccent.Size = UDim2.new(0, 2, 1, 0)
    sideAccent.Position = UDim2.new(1, -2, 0, 0)
    sideAccent.BackgroundColor3 = Color3.fromRGB(70, 10, 10)
    sideAccent.BorderSizePixel = 0
    local sideHeader = Instance.new("TextLabel", sidebar)
    sideHeader.Size = UDim2.new(1, -24, 0, 28)
    sideHeader.Position = UDim2.new(0, 12, 0, 12)
    sideHeader.BackgroundTransparency = 1
    sideHeader.Text = "NAVEGACAO"
    sideHeader.Size = UDim2.new(1, -78, 0, 28)
    sideHeader.TextScaled = true
    local langButton = Instance.new("TextButton", sidebar)
    langButton.Name = "ArasakaLanguageButton"
    langButton.Size = UDim2.new(0, 56, 0, 25)
    langButton.Position = UDim2.new(1, -60, 0, 12)
    langButton.BackgroundColor3 = Color3.fromRGB(30, 10, 16)
    langButton.BorderSizePixel = 0
    langButton.TextColor3 = Color3.fromRGB(240, 96, 109)
    langButton.TextSize = 11
    langButton.Font = Enum.Font.GothamBold
    langButton.Text = "🌐 " .. string.upper(ArasakaI18n.Language)
    langButton.AutoButtonColor = true
    Instance.new("UICorner", langButton).CornerRadius = UDim.new(0, 6)
    langButton.Activated:Connect(function()
        local chosen = ArasakaI18n:NextLanguage()
        langButton.Text = "🌐 " .. string.upper(chosen)
        Core:Notify("ARASAKA", chosen == "pt" and "Português original; tradução desligada." or ("Idioma: " .. string.upper(chosen)), 2)
    end)
    sideHeader.TextColor3 = Color3.fromRGB(190, 190, 190)
    sideHeader.Font = Enum.Font.Code
    sideHeader.TextSize = 12
    sideHeader.TextXAlignment = Enum.TextXAlignment.Left
    local sideLine = Instance.new("Frame", sidebar)
    sideLine.Size = UDim2.new(1, -24, 0, 1)
    sideLine.Position = UDim2.new(0, 12, 0, 38)
    sideLine.BackgroundColor3 = Color3.fromRGB(48, 40, 40)
    sideLine.BorderSizePixel = 0
    local nextTabY = 48
    do
        local draggingSidebar = false
        local dragStartY = 0
        local canvasStartY = 0
        local dragInput = nil
        Core:TrackConnection("UI", sidebar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                draggingSidebar = true
                dragStartY = input.Position.Y
                canvasStartY = sidebar.CanvasPosition.Y
                dragInput = input
            end
        end))
        Core:TrackConnection("UI", UserInputService.InputChanged:Connect(function(input)
            if not draggingSidebar then return end
            local validMouse = input.UserInputType == Enum.UserInputType.MouseMovement
            local validTouch = dragInput
                and dragInput.UserInputType == Enum.UserInputType.Touch
                and input == dragInput
            if not validMouse and not validTouch then return end
            local deltaY = input.Position.Y - dragStartY
            local maxCanvasY = math.max(0, sidebar.AbsoluteCanvasSize.Y - sidebar.AbsoluteWindowSize.Y)
            sidebar.CanvasPosition = Vector2.new(
                0,
                math.clamp(canvasStartY - deltaY, 0, maxCanvasY)
            )
        end))
        Core:TrackConnection("UI", UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                draggingSidebar = false
                dragInput = nil
            end
        end))
    end
    local contentArea = Instance.new("Frame", frame)
    contentArea.Size = UDim2.new(1, -155, 1, -57)
    contentArea.Position = UDim2.new(0, 155, 0, 57)
    contentArea.BackgroundColor3 = Color3.fromRGB(6, 6, 6)
    contentArea.BorderSizePixel = 0
    Instance.new("UICorner", contentArea).CornerRadius = UDim.new(0, 10)
    local contentGlow = Instance.new("Frame", contentArea)
    contentGlow.Visible = false
    contentGlow.Size = UDim2.new(1, 0, 0, 1)
    contentGlow.Position = UDim2.new(0, 0, 0, 0)
    contentGlow.BackgroundColor3 = Color3.fromRGB(236, 64, 88)
    contentGlow.BackgroundTransparency = 0.35
    contentGlow.BorderSizePixel = 0

    local tabIcons = {
        ["Início"] = "🏠", ["Farm Força"] = "💪", ["Farm Rebirth"] = "🔄",
        ["Farm Boss"] = "👑", ["Halloween"] = "🎃", ["Encantamentos"] = "📖", ["Teleportes"] = "📍",
        ["Pets"] = "🐾", ["Doar"] = "🎁", ["Visual"] = "🎨", ["Configurações"] = "⚙️",
        ["Chat"] = "💬", ["Calculadora"] = "🧮",
        ["Avisos"] = "📢", ["Teste Boss"] = "🧪",
        ["Medal"] = "🏅",
    }
    tabIcons["Natal"] = "🎄"
    local abas = {}
    local orderedTabNames={}
    local function CriarAba(nome, textoExibido)
        local tabBtn = Instance.new("TextButton", sidebar)
        tabBtn.Size = UDim2.new(0, 133, 0, 34)
        tabBtn.AutoButtonColor = false
        tabBtn.Position = UDim2.new(0, 11, 0, nextTabY)
        nextTabY = nextTabY + 40
        sidebar.CanvasSize = UDim2.new(0, 0, 0, nextTabY + 12)
        tabBtn.BackgroundColor3 = Color3.fromRGB(17, 17, 17)
        tabBtn.BorderSizePixel = 0
        tabBtn.Text = ""
        tabBtn.TextColor3 = Color3.fromRGB(212, 212, 212)
        tabBtn.Font = Enum.Font.GothamBold
        tabBtn.TextSize = 12
        tabBtn.TextXAlignment = Enum.TextXAlignment.Left
        Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 7)
        local iconLabel = Instance.new("TextLabel", tabBtn)
        iconLabel.Name = "ArasakaTabIcon"
        iconLabel.BackgroundTransparency = 1
        iconLabel.Position = UDim2.fromOffset(7, 0)
        iconLabel.Size = UDim2.new(0, 24, 1, 0)
        iconLabel.Font = Enum.Font.SourceSans
        iconLabel.Text = tabIcons[nome] or "✦"
        iconLabel.TextSize = 20
        iconLabel.TextColor3 = Color3.fromRGB(236, 64, 88)
