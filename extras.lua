-- extras.lua - Arasaka Premium tab file
    tabVisual = CriarAba("Visual", "VISUAL")
    UI:BuildArasakaStyles(tabVisual)
    tabOutros = CriarAba("Configurações", "CONFIGURAÇÕES")
    ArasakaOptionSizing = {
        Root = contentArea,
        Mode = UserInputService.TouchEnabled and 2 or 1,
        Originals = setmetatable({}, {__mode = "k"}),
        Connected = false,
    }
    function ArasakaOptionSizing:Apply(obj)
        if not obj or not obj.Parent or not obj:IsDescendantOf(self.Root) then return end
        if obj:FindFirstAncestor("ArasakaSharedChat")then return end
        if obj:GetAttribute("ArasakaChatTranslationUI") == true or obj:GetAttribute("ArasakaDonationUI") == true or obj:GetAttribute("ArasakaPetSpinUI") == true then return end
        if not (obj:IsA("TextButton") or obj:IsA("TextLabel") or obj:IsA("TextBox")) then return end
        local original = self.Originals[obj]
        if not original then
            original = { textSize = obj.TextSize, size = obj.Size, wrapped = obj.TextWrapped }
            self.Originals[obj] = original
        end
        local mode = self.Mode
        if mode == 1 then
            if obj.TextSize ~= original.textSize then obj.TextSize = original.textSize end
            if obj.Size ~= original.size then obj.Size = original.size end
            if obj.TextWrapped ~= original.wrapped then obj.TextWrapped = original.wrapped end
            return
        end
        local factor = mode == 2 and 1.48 or 1.75
        local minFont = mode == 2 and 16 or 19
        local targetFont = math.max(original.textSize, math.clamp(math.floor(original.textSize * factor + 0.5), minFont, 28))
        local baseHeight = original.size.Y.Offset
        local parent = obj.Parent
        local inVerticalList = parent:IsA("ScrollingFrame")
            and parent:FindFirstChildOfClass("UIListLayout") ~= nil
            and original.size.Y.Scale == 0
            and baseHeight >= 24 and baseHeight <= 66
        if inVerticalList and (obj:IsA("TextButton") or obj:IsA("TextBox")) then
            local minHeight = mode == 2 and 52 or 62
            local height = math.min(98, math.max(minHeight, math.floor(baseHeight * factor + 0.5)))
            obj.Size = UDim2.new(original.size.X.Scale, original.size.X.Offset, 0, height)
            obj.TextWrapped = true
        else
            obj.Size = original.size
            obj.TextWrapped = original.wrapped
            if original.size.Y.Scale == 0 and baseHeight > 0 then
                targetFont = math.min(targetFont, math.max(original.textSize, baseHeight - 4))
            end
        end
        if obj.TextScaled then
            return
        end
        if obj.TextSize ~= targetFont then obj.TextSize = targetFont end
    end
    function ArasakaOptionSizing:SetMode(mode)
        self.Mode = math.clamp(tonumber(mode) or 1, 1, 3)
        for _, obj in ipairs(self.Root:GetDescendants()) do
            self:Apply(obj)
        end
    end
    function ArasakaOptionSizing:Start()
        if self.Connected then return end
        self.Connected = true
        Core:TrackConnection("UI", self.Root.DescendantAdded:Connect(function(obj)
            if obj:IsA("TextButton") or obj:IsA("TextLabel") or obj:IsA("TextBox") then
                task.defer(function()
                    if obj.Parent and ArasakaOptionSizing.Connected then
                        ArasakaOptionSizing:Apply(obj)
                    end
                end)
            end
        end))
        self:SetMode(self.Mode)
    end
    tabChat = CriarAba("Chat", "CHAT")
    CriarAba("Calculadora", "CALCULADORA")
    tabIcons["Ranking"] = "🏆"
    CriarAba("Ranking", "RANKING")
    ;(function()
local function MountRanking(tab,Core,player,edition)
 local ENDPOINT="https://arasaka-ranking.maxnascimentosz01.workers.dev"
 local Http=game:GetService("HttpService")
 local Players=game:GetService("Players")
 local UserService=game:GetService("UserService")
 local touch=game:GetService("UserInputService").TouchEnabled
 local env=(getgenv and getgenv())or _G
 if env.ArasakaRanking then pcall(env.ArasakaRanking.Stop)end
 local alive=true;local controller={};env.ArasakaRanking=controller
 local session=env.ArasakaRankingSession
 if not session or session.userId~=player.UserId then session={userId=player.UserId,id=Http:GenerateGUID(false),seq=0};env.ArasakaRankingSession=session end
 local connections={};local function connect(signal,fn)local c=signal:Connect(fn);table.insert(connections,c);return c end
 local function make(kind,props,parent)local o=Instance.new(kind);for k,v in pairs(props)do o[k]=v end;o.Parent=parent;return o end
 local red=Color3.fromRGB(236,62,85)
 local function label(text,pos,size,font,parent)
  return make("TextLabel",{Text=text,Position=pos,Size=size,TextSize=font or 14,Font=Enum.Font.GothamBold,TextColor3=Color3.fromRGB(235,235,240),BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,RichText=false},parent or tab)
 end
 label("RANKING // COMUNIDADE ARASAKA",UDim2.fromOffset(12,7),UDim2.new(1,-24,0,28),16).TextColor3=red
 local status=label("Conectando ao ranking...",UDim2.fromOffset(12,66),UDim2.new(1,-24,0,35),12)
 local nav=make("ScrollingFrame",{Name="RankingCategories",Position=UDim2.fromOffset(12,108),Size=UDim2.new(1,-24,0,45),BackgroundTransparency=1,BorderSizePixel=0,ScrollingDirection=Enum.ScrollingDirection.X,ScrollingEnabled=true,ElasticBehavior=Enum.ElasticBehavior.Never,ScrollBarThickness=touch and 5 or 3,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new(),Active=true},tab)
 make("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},nav)
 local list=make("ScrollingFrame",{Name="RankingPlayers",Position=UDim2.fromOffset(12,161),Size=UDim2.new(1,-24,1,-199),BackgroundTransparency=1,BorderSizePixel=0,ScrollingDirection=Enum.ScrollingDirection.Y,ScrollingEnabled=true,ElasticBehavior=Enum.ElasticBehavior.Never,ScrollBarThickness=touch and 7 or 4,ScrollBarImageColor3=red,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Active=true},tab)
 make("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},list)
 make("UIPadding",{PaddingBottom=UDim.new(0,12)},list)
 local footer=label("Lendo valores da conta; tempo conta enquanto o Arasaka funciona.",UDim2.new(0,12,1,-33),UDim2.new(1,-24,0,28),11)
 local selected="rebirths";local data;local buttons={};local reportText="Aguardando primeiro envio"
 local profiles,profileLabels,profileUserLabels={},{},{}
 local function displayName(entry)
  local id=tonumber(entry.userId)
  local online=id and Players:GetPlayerByUserId(id)
  if online then return online.DisplayName end
  local cached=profiles[id]
  return cached and cached.name or "Carregando nome..."
 end
 local function loadProfiles(entries)
  local ids,seenIds={},{}
  for _,entry in ipairs(entries)do
   local id=tonumber(entry.userId)
   if id and not seenIds[id] and not Players:GetPlayerByUserId(id)
    and(not profiles[id]or profiles[id].expires<=os.clock())then
    seenIds[id]=true;table.insert(ids,id);profiles[id]={name="Jogador",expires=os.clock()+60}
   end
  end
  if #ids==0 then return end
  task.spawn(function()
   local ok,infos=pcall(function()return UserService:GetUserInfosByUserIdsAsync(ids)end)
   if not alive then return end
   if ok and type(infos)=="table"then for _,info in ipairs(infos)do
    if type(info.DisplayName)=="string"and info.DisplayName~=""then
     profiles[info.Id]={name=info.DisplayName,username=info.Username or info.Name,expires=os.clock()+900}
     local nameLabel=profileLabels[info.Id]
     if nameLabel and nameLabel.Parent then nameLabel.Text=info.DisplayName;ArasakaDev.Decorate(nameLabel,info.Id,info.DisplayName,info.Username or info.Name)end
     local userLabel=profileUserLabels[info.Id]
     if ArasakaDev.IsOwner and userLabel and userLabel.Parent and profiles[info.Id].username then userLabel.Text="@"..profiles[info.Id].username end
    end
   end end
   -- The cache covers at most the current five top-25 lists plus short-lived leftovers.
   local count=0;for id,cached in pairs(profiles)do
    if cached.expires<=os.clock()then profiles[id]=nil else count+=1 end
   end
   if count>256 then for id in pairs(profiles)do if not profileLabels[id]then profiles[id]=nil;count-=1;if count<=256 then break end end end end
  end)
 end
 local categories={{"rebirths","Renascimentos"},{"strength","Força"},{"brawls","Brawls"},{"kills","Kills"},{"usage","Tempo de uso"}}
 local function short(value)
  local s=tostring(value or"0"):gsub("^0+(%d)","%1")
  if #s<=3 then return s end
  local group=math.floor((#s-1)/3);local head=#s-group*3
  local suffix=({"K","M","B","T","Qa","Qi","Sx","Sp","Oc","No","Dc"})[group]or("e"..group*3)
  return s:sub(1,head).."."..s:sub(head+1,head+2)..suffix
 end
 local function render()
  if not alive then return end
  local previousPosition=list.CanvasPosition
  profileLabels={};profileUserLabels={}
  for key,b in pairs(buttons)do b.BackgroundColor3=key==selected and Color3.fromRGB(110,23,39)or Color3.fromRGB(26,26,32)end
  for _,o in ipairs(list:GetChildren())do if o:IsA("GuiObject")then o:Destroy()end end
  local entries={}
  for _,entry in ipairs(data and data.rankings and data.rankings[selected]or{})do
   if tostring(entry.userId)~="5781163322"then entries[#entries+1]=entry end
  end
  if #entries==0 then
   local empty=label(data and"Nenhum registro nesta categoria ainda."or"Aguardando a classificação...",UDim2.new(),UDim2.new(1,-8,0,80),14,list);empty.LayoutOrder=1
  end
  for i,entry in ipairs(entries)do
   local row=make("Frame",{Name="RankingPlayerRow",LayoutOrder=i,Size=UDim2.new(1,-8,0,ArasakaDev.IsOwner and 76 or 60),BackgroundColor3=Color3.fromRGB(23,23,29),BorderSizePixel=0},list)
   make("UICorner",{CornerRadius=UDim.new(0,6)},row)
   local rank=label("#"..i,UDim2.fromOffset(9,12),UDim2.fromOffset(46,36),15,row)
   rank.Name="RankingPosition";rank.AutoLocalize=false;rank:SetAttribute("ArasakaNoTranslate",true)
   rank.TextWrapped=false;rank.TextScaled=true
   local rankLimit=make("UITextSizeConstraint",{MinTextSize=10,MaxTextSize=15},rank)
   row:SetAttribute("RankingPosition",i)
   rank.TextColor3=i<=3 and Color3.fromRGB(245,195,85)or Color3.fromRGB(165,165,180)
   local id=tonumber(entry.userId)
   local avatar=make("ImageLabel",{Name="PlayerAvatar",Image=id and("rbxthumb://type=AvatarHeadShot&id="..tostring(id).."&w=150&h=150")or"",Position=UDim2.fromOffset(60,9),Size=UDim2.fromOffset(42,42),BackgroundColor3=Color3.fromRGB(37,37,44),BorderSizePixel=0,ScaleType=Enum.ScaleType.Crop,Active=false},row)
   make("UICorner",{CornerRadius=UDim.new(1,0)},avatar)
   local name=label(displayName(entry),UDim2.fromOffset(113,8),UDim2.new(.70,-113,0,44),14,row)
   name.Name="PlayerDisplayName";name:SetAttribute("ArasakaNoTranslate",true);name.TextWrapped=false;name.TextTruncate=Enum.TextTruncate.AtEnd
   ArasakaDev.Decorate(name,id,displayName(entry),entry.username)
   if id then profileLabels[id]=name end
   if ArasakaDev.IsOwner then
    local online=id and Players:GetPlayerByUserId(id)
    local username=online and online.Name or(profiles[id]and profiles[id].username)or entry.username or "carregando..."
    if id==ArasakaDev.OwnerId then
     ArasakaDev.Decorate(name,id,online and online.DisplayName or displayName(entry),username)
    else
     name.Position=UDim2.fromOffset(113,3);name.Size=UDim2.new(.70,-113,0,28)
     local account=label("@"..username,UDim2.fromOffset(113,34),UDim2.new(.70,-113,0,22),12,row)
     account.Name="DevRankingUsername";account:SetAttribute("ArasakaNoTranslate",true)
     account.TextWrapped=false;account.TextTruncate=Enum.TextTruncate.AtEnd
     account.TextColor3=Color3.fromRGB(150,154,170)
     if id then profileUserLabels[id]=account end
    end
   end

   if tostring(entry.userId)==tostring(player.UserId)then name.TextColor3=red end
   local value=selected=="usage"and string.format("%dh %02dm",math.floor((tonumber(entry.value)or 0)/3600),math.floor((tonumber(entry.value)or 0)%3600/60))or short(entry.value)
   local score=label(value,UDim2.new(.70,0,0,12),UDim2.new(.30,-12,0,36),14,row);score.TextXAlignment=Enum.TextXAlignment.Right
  end
  loadProfiles(entries)
  task.defer(function()if alive and list.Parent then list.CanvasPosition=previousPosition end end)
 end
 for i,cat in ipairs(categories)do
  local key=cat[1];local b=make("TextButton",{LayoutOrder=i,Size=UDim2.fromOffset(116,37),Text=cat[2],TextSize=13,Font=Enum.Font.GothamBold,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(26,26,32),BorderSizePixel=0},nav)
  make("UICorner",{CornerRadius=UDim.new(0,5)},b);buttons[key]=b
  connect(b.Activated,function()selected=key;list.CanvasPosition=Vector2.zero;render()end)
 end
 local paths={rebirths="Rebirths",strength="Strength",brawls="Brawls",kills="Kills"}
 local peaks={}
 local rankingData
 local function sample()
  if player.UserId==5781163322 then return false end
  if not rankingData then
   local ok,data=pcall(function()
    local rs=game:GetService("ReplicatedStorage")
    local packages=rs:FindFirstChild("packages")
    local module=packages and packages:FindFirstChild("ReplicatorClient")
    return module and require(module).get("Data")
   end)
   if ok then rankingData=data end
  end
  if not rankingData then return false end
  local found=false
  for key,path in pairs(paths)do
   -- Read the native replicated profile, never leaderstats, labels or GUI text.
   local ok,value=pcall(function()return rankingData:TryIndex({path})end)
   if ok and type(value)=="number"and value==value and value>=0 and value<math.huge then
    local digits=string.format("%.0f",math.floor(value))
    local previous=peaks[key]
    if not previous or #digits>#previous or(#digits==#previous and digits>previous)then peaks[key]=digits end
    found=true
   end
  end
  return found
 end
 local function sendRequest(path,body)
  local fn=request or http_request or(syn and syn.request)
  if type(fn)~="function"then return nil,"Executor sem suporte HTTP"end
  local ok,response=pcall(fn,{Url=ENDPOINT..path,Method=body and"POST"or"GET",Headers={['Content-Type']='application/json'},Body=body and Http:JSONEncode(body)or nil})
  if ok and response and response.StatusCode==403 then
   local valid,body=pcall(Http.JSONDecode,Http,response.Body or "")
   if valid and type(body)=="table"and body.blocked==true then controller.Blocked=true;return nil,"Conta impedida de participar do ranking."end
  end
  if not ok or not response or response.StatusCode~=200 or type(response.Body)~="string"or #response.Body>250000 then return nil,"Ranking temporariamente indisponível"end
  local decoded,result=pcall(Http.JSONDecode,Http,response.Body)
  if not decoded or type(result)~="table"or result.ok~=true then return nil,"Resposta indisponível"end
  return result
 end
 function controller.Stop()
  if not alive then return end;alive=false
  Core:StopWorker("Ranking.Report");Core:StopWorker("Ranking.View")
  for _,c in ipairs(connections)do c:Disconnect()end
  if env.ArasakaRanking==controller then env.ArasakaRanking=nil end
 end
 Core:AddCleanup("Ranking",controller.Stop)
 connect(tab.Destroying,controller.Stop)
 render()
 Core:StartWorker("Ranking.Report",function(isAlive)
  if player.UserId==5781163322 then reportText="Conta impedida de participar do ranking.";return end
  local nextSample,nextSend,failures=0,0,0;local pending
  while isAlive()and alive do
   local now=os.clock()
   if now>=nextSample then sample();nextSample=now+60 end
   if now>=nextSend then
    if not pending and next(peaks)then
     session.seq+=1;local metrics={};for k,v in pairs(peaks)do metrics[k]=v end
     pending={userId=tostring(player.UserId),username=player.Name,edition=edition,sessionId=session.id,sequence=session.seq,metrics=metrics}
    end
    if pending then
     local result,err=sendRequest("/v1/report",pending)
     if not alive then break end
     if controller.Blocked then reportText=err;break end
     if result then
      failures=0;pending=nil
      local seconds=math.clamp(tonumber(result.nextReportIn)or 300,1,3600)
      nextSend=os.clock()+seconds
      reportText=result.deferred and"Aguardando próximo envio"or("Dados enviados // intervalo "..math.ceil(seconds/60).." min")
     else
      failures=math.min(failures+1,4);nextSend=os.clock()+math.min(300,30*2^(failures-1));reportText=err
     end
    else nextSend=os.clock()+10;reportText="Aguardando os status carregarem"end
   end
   task.wait(2)
  end
 end)
 Core:StartWorker("Ranking.View",function(isAlive)
  local nextRead=0
  while isAlive()and alive do
   if tab.Visible and os.clock()>=nextRead then
    nextRead=os.clock()+60
    local result,err=sendRequest("/v1/rankings")
    if not alive then break end
    if result then
     local changed=not data or data.generatedAt~=result.generatedAt
     data=result;if changed then render()end
    else status.Text=err end
   end
   if tab.Visible then
    local updated=data and tonumber(data.generatedAt)or 0
    status.Text=reportText.."\n"..(updated>0 and("Ranking atualizado às "..os.date("%H:%M",updated))or"Primeira classificação em preparação")
   end
   task.wait(2)
  end
 end)
 return controller
end

MountRanking(abas["Ranking"].container,Core,player,"Premium")
end)()

    
    tabIcons["Créditos"]="❤️"
    ;(function()
        local creditsTab=CriarAba("Créditos","CRÉDITOS")
        local tab=Instance.new("ScrollingFrame",creditsTab)
        tab.Name="CreditsScroll";tab.Position=UDim2.fromOffset(0,8);tab.Size=UDim2.new(1,0,1,-16)
        tab.BackgroundTransparency=1;tab.BorderSizePixel=0;tab.CanvasSize=UDim2.fromOffset(0,400)
        tab.ScrollBarThickness=4;tab.ScrollingDirection=Enum.ScrollingDirection.Y
        tab.Active=true;tab.ScrollingEnabled=true
        local function text(value,y,height,size)
            local label=Instance.new("TextLabel",tab)
            label.Position=UDim2.fromOffset(20,y);label.Size=UDim2.new(1,-40,0,height)
            label.BackgroundTransparency=1;label.Text=value;label.TextColor3=Color3.fromRGB(238,238,242)
            label.Font=Enum.Font.GothamBold;label.TextSize=size;label.TextWrapped=true
            return label
        end
        local logo=Instance.new("ImageLabel",tab);logo.Size=UDim2.fromOffset(70,70)
        logo.Position=UDim2.new(.5,-35,0,24);logo.BackgroundTransparency=1
        logo.Image="rbxassetid://132397224962668";logo.ScaleType=Enum.ScaleType.Fit
        text("ARASAKA",106,32,22)
        text("Obrigado por fazer parte da nossa comunidade.",148,44,16)
        local invite="https://discord.gg/ZQtQBT7HVc"
        local link=Instance.new("TextBox",tab);link.Position=UDim2.new(0,20,0,208)
        link.Size=UDim2.new(1,-40,0,44);link.Text=invite;link.ClearTextOnFocus=false
        link.TextEditable=false;link.Font=Enum.Font.Gotham;link.TextSize=15
        link.TextColor3=Color3.fromRGB(215,215,225);link.BackgroundColor3=Color3.fromRGB(23,23,28);link.BorderSizePixel=0
        Instance.new("UICorner",link).CornerRadius=UDim.new(0,10)
        local copy=Instance.new("TextButton",tab);copy.Position=UDim2.new(0,20,0,268)
        copy.Size=UDim2.new(1,-40,0,46);copy.Text="COPIAR LINK DO DISCORD"
        copy.Font=Enum.Font.GothamBold;copy.TextSize=15;copy.TextColor3=Color3.new(1,1,1)
        copy.BackgroundColor3=Color3.fromRGB(185,32,53);copy.BorderSizePixel=0
        Instance.new("UICorner",copy).CornerRadius=UDim.new(0,10)
        local status=text("Entre no servidor para novidades e suporte.",326,54,14)
        Core:TrackConnection("UI",copy.Activated:Connect(function()
            playClickSound()
            local clipboard=setclipboard or toclipboard
            local ok=type(clipboard)=="function" and pcall(clipboard,invite)
            status.Text=ok and "Link copiado! Cole no Discord ou navegador." or "Cópia automática indisponível. Selecione o link acima para copiar."
        end))
    end)()


    abas["Início"].container.Visible = true
    abas["Início"].btn.BackgroundColor3 = Color3.fromRGB(45, 15, 18)
    abas["Início"].btn.TextColor3 = Color3.fromRGB(245, 245, 245)
    abas["Início"].title.TextColor3 = Color3.fromRGB(245, 245, 245)
    abas["Início"].line.Visible = true
    -- Resolve touch from the global input event, even when it begins on a card/label.
    ;(function()
        local scrollers=setmetatable({},{__mode="k"})
        local active,start,origin,drag,nativeEnabled
        local function owned(object)
            local gui=object:FindFirstAncestorOfClass("ScreenGui")
            return gui and gui.Name:sub(1,7)=="Arasaka"
        end
        local function shown(object)
            local p=object
            while p and p~=targetGui do
                if p:IsA("GuiObject")and not p.Visible then return false end
                if p:IsA("ScreenGui")and not p.Enabled then return false end
                p=p.Parent
            end
            return p==targetGui
        end
        local function overflow(object)
            local size,window=object.AbsoluteCanvasSize,object.AbsoluteWindowSize
            local direction=object.ScrollingDirection
            return ((direction==Enum.ScrollingDirection.Y or direction==Enum.ScrollingDirection.XY)and size.Y>window.Y+1)
                or((direction==Enum.ScrollingDirection.X or direction==Enum.ScrollingDirection.XY)and size.X>window.X+1)
        end
        local function nearest(object)
            while object and object~=targetGui do
                if scrollers[object]and object.ScrollingEnabled and shown(object)and overflow(object)then return object end
                object=object.Parent
            end
        end
        local function resolve(position)
            local ok,hits=pcall(function()return targetGui:GetGuiObjectsAtPosition(position.X,position.Y)end)
            if ok and type(hits)=="table"and #hits>0 then
                -- The front-most GUI also prevents dragging a list behind a modal.
                if not owned(hits[1])then return nil end
                return nearest(hits[1])
            end
            -- Geometry fallback for executors that cannot query GUI hit testing.
            local best,bestDepth,bestOrder=nil,-1,-math.huge
            for object in pairs(scrollers)do
                if object.Parent and object.ScrollingEnabled and shown(object)and overflow(object)then
                    local p,size=object.AbsolutePosition,object.AbsoluteWindowSize
                    if position.X>=p.X and position.X<=p.X+size.X and position.Y>=p.Y and position.Y<=p.Y+size.Y then
                        local ancestor,depth,inside=object.Parent,0,true
                        while ancestor and ancestor~=targetGui do
                            depth+=1
                            if ancestor:IsA("GuiObject")and ancestor.ClipsDescendants then
                                local q,z=ancestor.AbsolutePosition,ancestor.AbsoluteSize
                                if position.X<q.X or position.X>q.X+z.X or position.Y<q.Y or position.Y>q.Y+z.Y then inside=false;break end
                            end
                            ancestor=ancestor.Parent
                        end
                        local gui=object:FindFirstAncestorOfClass("ScreenGui");local order=gui and gui.DisplayOrder or 0
                        if inside and(order>bestOrder or(order==bestOrder and depth>bestDepth))then best,bestDepth,bestOrder=object,depth,order end
                    end
                end
            end
            return best
        end
        local function finish(input)
            if input and input~=drag then return end
            if active and active.Parent and nativeEnabled~=nil then active.ScrollingEnabled=nativeEnabled end
            active,start,origin,drag,nativeEnabled=nil,nil,nil,nil,nil
        end
        local function begin(input)
            if input.UserInputType~=Enum.UserInputType.Touch or drag then return end
            local object=resolve(input.Position)
            if not object then return end
            active,start,origin,drag=object,input.Position,object.CanvasPosition,input
        end
        local function move(input)
            if input~=drag or not active or not active.Parent then return end
            if not shown(active)then finish();return end
            local delta=input.Position-start
            if nativeEnabled==nil then
                if delta.Magnitude<6 then return end
                nativeEnabled=active.ScrollingEnabled;active.ScrollingEnabled=false
            end
            local direction=active.ScrollingDirection
            local horizontal=direction==Enum.ScrollingDirection.X or direction==Enum.ScrollingDirection.XY
            local vertical=direction==Enum.ScrollingDirection.Y or direction==Enum.ScrollingDirection.XY
            active.CanvasPosition=Vector2.new(
                horizontal and math.clamp(origin.X-delta.X,0,math.max(0,active.AbsoluteCanvasSize.X-active.AbsoluteWindowSize.X))or origin.X,
                vertical and math.clamp(origin.Y-delta.Y,0,math.max(0,active.AbsoluteCanvasSize.Y-active.AbsoluteWindowSize.Y))or origin.Y)
        end
        local function bind(object)
            if not object:IsA("ScrollingFrame")or scrollers[object]or not owned(object)then return end
            if object:GetAttribute("ArasakaNativeScroll") then return end
            scrollers[object]=true
            object.Active=true;object.ScrollingEnabled=true
            object.ElasticBehavior=Enum.ElasticBehavior.Never
            if UserInputService.TouchEnabled then object.ScrollBarThickness=math.max(6,object.ScrollBarThickness)end
        end
        for _,object in ipairs(targetGui:GetDescendants())do bind(object)end
        Core:TrackConnection("UI.Scroll",targetGui.DescendantAdded:Connect(function(object)
            if object:IsA("ScrollingFrame")then task.defer(function()if object.Parent then bind(object)end end)end
        end))
        Core:TrackConnection("UI.Scroll",UserInputService.InputBegan:Connect(begin))
        Core:TrackConnection("UI.Scroll",UserInputService.InputChanged:Connect(move))
        Core:TrackConnection("UI.Scroll",UserInputService.TouchMoved:Connect(move))
        Core:TrackConnection("UI.Scroll",UserInputService.InputEnded:Connect(finish))
        Core:TrackConnection("UI.Scroll",UserInputService.WindowFocusReleased:Connect(function()finish()end))
        Core.TouchScrollController={Begin=begin,Move=move,Finish=finish,Resolve=resolve}
        Core:AddCleanup("UI.Scroll",function()finish();Core.TouchScrollController=nil end)
    end)()


    Core:TrackConnection("UI", UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not gameProcessed and input.KeyCode == Enum.KeyCode.F1 and screenGui.Parent then
            screenGui.Enabled = not screenGui.Enabled
        end
    end))

__ARASAKA_CHAIN("calculadora.lua")
