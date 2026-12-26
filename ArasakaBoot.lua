local function ArasakaBoot()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local player = Players.LocalPlayer

local CHRISTMAS_BOSSES = {
    {key="CookieCrusher",name="Cookie Crusher",tier=1,arena="BossArena_T1",chest="Chest_CookieCrate_T1",promptText="Cookie Crate"},
    {key="Frostfang",name="Frostfang Yeti",tier=2,arena="BossArena_T2",chest="Chest_FrostfangChest_T2",promptText="Frostfang Chest"},
    {key="Peppermint",name="Peppermint Commander",tier=3,arena="BossArena_T3",chest="Chest_PeppermintChest_T3",promptText="Peppermint Chest"},
    {key="Krampus",name="Krampus Warlord",tier=4,arena="BossArena_T4",chest="Chest_KrampusStrongbox_T4",promptText="Krampus Strongbox"},
    {key="NorthStar",name="North Star Titan",tier=5,arena="BossArena_T5",chest="Chest_NorthStarVault_T5",promptText="North Star Vault"},
}
local CHRISTMAS_BOSSES_BY_NAME, CHRISTMAS_BOSSES_BY_KEY = {}, {}
for _, def in ipairs(CHRISTMAS_BOSSES) do CHRISTMAS_BOSSES_BY_NAME[def.name]=def;CHRISTMAS_BOSSES_BY_KEY[def.key]=def end
local function isChristmasBossTarget(target)
    if typeof(target)~="Instance" then return false end
    local node=target
    while node and node~=workspace do
        if node:IsA("Model") and CHRISTMAS_BOSSES_BY_NAME[node.Name] then return true end
        node=node.Parent
    end
    return false
end
local function getChristmasBossChestPrompt(bossName)
    local def=CHRISTMAS_BOSSES_BY_NAME[bossName];if not def then return nil end
    local gym=workspace:FindFirstChild("ChristmasGym");if not gym then return nil end
    local map=gym:FindFirstChild("Map");local landmarks=map and map:FindFirstChild("Landmarks")
    local arena=landmarks and landmarks:FindFirstChild(def.arena);local chest=arena and arena:FindFirstChild(def.chest)
    if not chest and landmarks then for _,item in ipairs(landmarks:GetDescendants())do if item.Name==def.chest then chest=item;break end end end
    if chest then
        local fallback
        for _,item in ipairs(chest:GetDescendants())do if item:IsA("ProximityPrompt")then if item.ActionText=="Open"then return item end;fallback=fallback or item end end
        if fallback then return fallback end
    end
    local markers=gym:FindFirstChild("Markers");local spot=markers and markers:FindFirstChild(def.arena.."_ChestSpot")
    local attachment=spot and spot:FindFirstChild("christmasBossChestPromptAttachment")
    local prompt=attachment and attachment:FindFirstChild("christmasBossChestPrompt")
    if prompt and prompt:IsA("ProximityPrompt")and prompt.ActionText=="Open"and prompt.ObjectText==def.promptText then return prompt end
    return nil
end

local Utils = { Name = "Utils", PerfMarks = {} }
local Core = {
    Name = "Core",
    Modules = {},
    States = {},
    Connections = {},
    Cleanups = {},
    Workers = {},
    WorkerGeneration = {},
    Config = {
        notifications = true, compactStatus = false,
        memPauseNotices = false, memPauseShop = false,
        memPauseDashboard = false, memPauseProcessPanel = false,
        memPauseHud = false,
    },
    MemAuditCounters = { noticesPoll = 0, shopQueries = 0, shopRebuilds = 0, watchedButtons = 0 },
    Version = "Dezembro 2",
    StartedAt = os.clock(),
}
local UI = { Name = "UI" }
local ArasakaI18n = {
    Language = "pt", Active = false,
    Sources = setmetatable({}, {__mode = "k"}),
    Rendered = setmetatable({}, {__mode = "k"}),
    Connections = {},
}
local LANGUAGE_ORDER = {"pt", "en"}
local TRANSLATIONS = {
    en = {
        {"PULAR >", "SKIP >"},
        {"CHAT REMOTO TEMPORARIAMENTE DESATIVADO", "REMOTE CHAT TEMPORARILY DISABLED"},
        {"GRÁTIS  /  PAINEL DE CONTROLE", "FREE / CONTROL PANEL"},
        {"Nenhuma oferta disponível. Clique em ABRIR / ATUALIZAR LOJA MEDAL.", "No offers available. Click OPEN / REFRESH MEDAL SHOP."},
        {"AUTO COLETAR PASSE", "AUTO CLAIM PASS"},
        {"AUTO COMPRA", "AUTO BUY"},
        {"SEM IMAGEM", "NO IMAGE"},
        {"SELECIONADOS", "SELECTED"},
        {"SELECIONADO", "SELECTED"},
        {"LOJA", "SHOP"},
        {"PASSE", "PASS"},
        {"VENDA", "SELL"},
        {"EVOLUIR", "EVOLVE"},
        {"Pesquisar...", "Search..."},
        {"SALVAR & INICIAR FARM", "SAVE & START FARM"},
        {"MODO CONTROLADO", "CONTROLLED MODE"},
        {"CICLO CONTROLADOR", "CONTROL CYCLE"},
        {"TODOS", "ALL"},
        {"aguardando ativação", "waiting for activation"},
        {"aguardando spawn dos bosses selecionados", "waiting for selected bosses to spawn"},
        {"procurando bosses do evento", "searching for event bosses"},
        {"retornando ao farm sem cair", "returning to farm safely"},
        {"detectado: transição segura", "detected: safe transition"},
        {"desligado manualmente", "disabled manually"},
        {"desligue Auto Boss e Auto Quest antes de ativar Halloween", "disable Auto Boss and Auto Quest before enabling Halloween"},
        {"Imagens atualizadas a partir dos pets disponíveis no inventário.", "Images updated from pets in your inventory."},
        {"Evolução detectada; intervalo reiniciado.", "Evolution detected; interval reset."},
        {"Nenhuma evolução confirmada. Próxima verificação", "No evolution confirmed. Next check"},
        {"Venda solicitada", "Sale requested"},
        {"Falha ao solicitar venda", "Failed to request sale"},
        {"Abertura x10 solicitada", "Opening x10 requested"},
        {"Abertura falhou", "Opening failed"},
        {"Clique num item para selecionar", "Click an item to select it"},
        {"NÃO CONFIRMADO", "UNCONFIRMED"},
        {"ARASAKA // PAINEL DO SISTEMA", "ARASAKA // SYSTEM PANEL"},
        {"NOTIFICAÇÕES", "NOTIFICATIONS"},
        {"STATUS COMPACTO", "COMPACT STATUS"},
        {"TEMPO RESTANTE", "TIME REMAINING"},
        {"DANO BOSS", "BOSS DAMAGE"},
        {"VERSÃO TEMPORÁRIA // SEM KEY", "TEMPORARY VERSION // NO KEY"},
        {"PROCURAR MELHOR PING", "FIND BETTER PING"},
        {"USAR TODOS OS BOOSTS", "USE ALL BOOSTS"},
        {"GIRAR ROLETA", "SPIN WHEEL"},
        {"CONSTRUTO ATIVO", "CONSTRUCT ACTIVE"},
        {"CRISTAIS", "CRYSTALS"},
        {"ENCHANTAMENTOS", "ENCHANTMENTS"},
        {"INVENTÁRIO", "INVENTORY"},
        {"ALTURA", "HEIGHT"},
        {"Ilha Principal", "Main Island"},
        {"Muscle King Academia", "Muscle King Gym"},
        {"Legends Academia", "Legends Gym"},
        {"Jungle Academia", "Jungle Gym"},
        {"Infernal Academia", "Infernal Gym"},
        {"Mythical Academia", "Mythical Gym"},
        {"Frost Academia", "Frost Gym"},
        {"Industrial Academia", "Industrial Gym"},
        {"TAMANHO DAS OPÇÕES", "OPTION SIZE"},
        {"EXTRA GRANDE", "EXTRA LARGE"},
        {"GRANDE", "LARGE"},
        {"NORMAL", "NORMAL"},
        {"REMOVE TEXTURAS E SOMBRAS. REENTRE NO JOGO PARA RECUPERAR AS TEXTURAS.", "REMOVES TEXTURES AND SHADOWS. REJOIN TO RESTORE TEXTURES."},
        {"AURAS MARCADAS. A SELECAO CONTINUA VALENDO PARA OS PROXIMOS RESTOCKS.", "AURAS SELECTED. SELECTION PERSISTS FOR FUTURE RESTOCKS."},
        {"CLIQUE EM UM BOSS PARA ENVIAR UM ALERTA REAL AO DISCORD PELO BACKEND.", "CLICK A BOSS TO SEND A REAL ALERT TO DISCORD."},
        {"AO TERMINAR AS QUESTS, RETORNA AO LOCAL/PESO DA ÚLTIMA FARM ATIVADA.", "WHEN QUESTS FINISH, RETURNS TO THE LAST ACTIVE FARM LOCATION/WEIGHT."},
        {"SELECAO REMOVIDA. NENHUM ITEM SERA COMPRADO ATE MARCAR NOVAMENTE.", "SELECTION CLEARED. NO ITEMS WILL BE PURCHASED UNTIL SELECTED AGAIN."},
        {"LUZ DE TARDE, RAIOS DE SOL E FOCO SUAVE. MANTEM OS MATERIAIS.", "AFTERNOON LIGHT, SUN RAYS AND SOFT FOCUS. KEEPS MATERIALS."},
        {"AJUSTA LUZ, SOMBRAS E EFEITOS PARA UMA CENA MAIS DETALHADA.", "ADJUSTS LIGHTS, SHADOWS AND EFFECTS FOR MORE DETAIL."},
        {"ESCOLHA UM ESTILO. CLIQUE NO ATIVO PARA VOLTAR AO ORIGINAL.", "CHOOSE A STYLE. CLICK THE ACTIVE STYLE TO RESTORE DEFAULT."},
        {"COBRE O JOGO COM FUNDO PRETO E MANTEM O PAINEL ACESSIVEL.", "COVERS GAME WITH BLACK BACKGROUND; PANEL STAYS ACCESSIBLE."},
        {"REALCA A ILUMINACAO COM BRILHO, RAIOS DE SOL E DESFOQUE.", "ENHANCES LIGHTING WITH GLOW, SUN RAYS AND BLUR."},
        {"SEM CONTATO COM O SERVIDOR DE CONTROLE POR TEMPO DEMAIS.", "CONTROL SERVER UNREACHABLE FOR TOO LONG."},
        {"APENAS SEU UID PODE ENVIAR. MAXIMO DE 400 CARACTERES.", "ONLY YOUR UID CAN SEND. MAXIMUM 400 CHARACTERS."},
        {"ESCREVA O AVISO QUE APARECERA NA TELA DOS USUARIOS...", "WRITE THE NOTICE DISPLAYED ON PLAYERS' SCREENS..."},
        {"ITENS VISIVEIS MARCADOS. ATIVE AUTO BUY PARA COMPRAR.", "VISIBLE ITEMS SELECTED. ENABLE AUTO BUY TO PURCHASE."},
        {"NOITE EM TONS ROXOS COM METEOROS ANIMADOS NO CENARIO.", "PURPLE-TONED NIGHT WITH ANIMATED METEORS."},
        {"3D / PARTÍCULAS / GUIS / EFEITOS REDUZIDOS AO MÁXIMO", "3D / PARTICLES / GUIS / EFFECTS MINIMIZED"},
        {"ACABAMENTO DE BRINQUEDO, TONS ROSA E BRILHO INTENSO.", "TOY-LIKE FINISH, PINK TONES AND INTENSE GLOW."},
        {"CLIQUE NO CARTAO PARA LIGAR OU DESLIGAR O EFEITO.", "CLICK THE CARD TO TOGGLE THE EFFECT."},
        {"NAO FOI POSSIVEL VALIDAR A SESSAO COM O SERVIDOR.", "COULD NOT VALIDATE SESSION WITH SERVER."},
        {"METAL OXIDADO, CONTRASTE FORTE E NEBLINA VERDE.", "RUSTED METAL, HIGH CONTRAST AND GREEN FOG."},
        {"DIGITE UMA MENSAGEM ENTRE 1 E 400 CARACTERES.", "ENTER A MESSAGE BETWEEN 1 AND 400 CHARACTERS."},
        {"RETORNA AO LOCAL/PESO DA ÚLTIMA FARM ATIVADA.", "RETURNS TO THE LAST ACTIVE FARM LOCATION/WEIGHT."},
        {"NÃO FOI POSSIVEL APLICAR. VISUAL RESTAURADO.", "COULD NOT APPLY. VISUALS RESTORED."},
        {"MARQUE QUAIS BOSSES O AUTO BOSS PODE FARMAR", "SELECT WHICH BOSSES AUTO BOSS CAN FARM"},
        {"AGUARDANDO A PRIMEIRA CONSULTA AO ESTOQUE.", "WAITING FOR FIRST STOCK CHECK."},
        {"SÓ CONTA ENQUANTO O STATUS ESTIVER SUBINDO", "ONLY COUNTS WHILE THE STAT INCREASES"},
        {"REDE ARASAKA // STATUS DO CLIENTE: ONLINE", "ARASAKA NETWORK // CLIENT: ONLINE"},
        {"COMPRA AUTOMATICA DO ESTOQUE SELECIONADO", "AUTO BUY SELECTED STOCK"},
        {"MARQUE APENAS OS PETS QUE DESEJA EXCLUIR", "SELECT ONLY PETS TO EXCLUDE"},
        {"PEDRA ESCURA, NOITE E ATMOSFERA SOMBRIA.", "DARK STONE, NIGHT AND GLOOMY ATMOSPHERE."},
        {"PAINEL PRONTO // VOCE ESTA NO CONTROLE", "PANEL READY // YOU ARE IN CONTROL"},
        {"STATUS // SELECIONE UM PLAYER PRIMEIRO", "STATUS // SELECT A PLAYER FIRST"},
        {"DIGITE A QUANTIDADE DE REPS POR CICLO", "ENTER REPS PER CYCLE"},
        {"INSERT  /  MOSTRAR OU OCULTAR PAINEL", "INSERT / SHOW OR HIDE PANEL"},
        {"NENHUM PET ENCONTRADO NO INVENTÁRIO!", "NO PETS FOUND IN INVENTORY!"},
        {"SISTEMA CARREGADO E PRONTO PARA USO.", "SYSTEM LOADED AND READY."},
        {"ARASAKA HUB - MODO TELA PRETA ATIVO", "ARASAKA HUB - BLACK SCREEN MODE ACTIVE"},
        {"SISTEMA // GERENCIADOR DE PROCESSOS", "SYSTEM // PROCESS MANAGER"},
        {"AREIA, POR DO SOL E CORES QUENTES.", "SAND, SUNSET AND WARM COLORS."},
        {"STATUS // NENHUM PLAYER DISPONÍVEL", "STATUS // NO PLAYERS AVAILABLE"},
        {"CONTROLE KILL // SISTEMA DE ALVOS", "KILL CONTROL // TARGET SYSTEM"},
        {"AGUARDANDO 1 MINUTO DE TREINO...", "WAITING FOR 1 MINUTE OF TRAINING..."},
        {"GELO, TONS FRIOS E NEBLINA AZUL.", "ICE, COLD TONES AND BLUE FOG."},
        {"INICIALIZANDO PAINEL DE CONTROLE", "INITIALIZING CONTROL PANEL"},
        {"INVENTÁRIO/COMPRA INDISPONÍVEL", "INVENTORY/PURCHASE UNAVAILABLE"},
        {"MANTENDO PLAYER NO LOCAL ATUAL", "KEEPING PLAYER AT CURRENT POSITION"},
        {"PROCESSOS // CONTROLE OFFLINE", "PROCESSES // CONTROL OFFLINE"},
        {"PROCURANDO MELHOR CONEXAO...", "SEARCHING FOR BETTER CONNECTION..."},
        {"SELECIONE O PET PARA EVOLUIR", "SELECT THE PET TO EVOLVE"},
        {"STATUS // NENHUM ALVO VÁLIDO", "STATUS // NO VALID TARGET"},
        {"SEM ESPAÇO/COMPRA BLOQUEADA", "NO SPACE/PURCHASE BLOCKED"},
        {"STATUS // ALVOS EM COOLDOWN", "STATUS // TARGETS ON COOLDOWN"},
        {"VERIFICANDO PROGRESSO ATUAL", "CHECKING CURRENT PROGRESS"},
        {"AVISO ENVIADO COM SUCESSO.", "NOTICE SENT SUCCESSFULLY."},
        {"CONFIRMANDO POR 2 SEGUNDOS", "CONFIRMING FOR 2 SECONDS"},
        {"NENHUM SERVIDOR ENCONTRADO", "NO SERVER FOUND"},
        {"SELECIONE O PET PARA TROCA", "SELECT A PET TO TRADE"},
        {"SEM JOGADORES DISPONÍVEIS!", "NO PLAYERS AVAILABLE!"},
        {"SERVIDOR COM MENOS PESSOAS", "SERVER WITH FEWER PLAYERS"},
        {"VISUAL ORIGINAL RESTAURADO", "ORIGINAL VISUALS RESTORED"},
        {"ENVIAR AVISO AOS USUARIOS", "SEND NOTICE TO USERS"},
        {"PROCESSOS // NENHUM ATIVO", "PROCESSES // NONE ACTIVE"},
        {"RESTAURAR VISUAL ORIGINAL", "RESTORE ORIGINAL VISUALS"},
        {"SEM JOGADORES DISPONÍVEIS", "NO PLAYERS AVAILABLE"},
        {"COMPRAR PET (AUTO HATCH)", "BUY PET (AUTO HATCH)"},
        {"FALHA // TENTE NOVAMENTE", "FAILED // TRY AGAIN"},
        {"FALHA AO TROCAR SERVIDOR", "FAILED TO SWITCH SERVER"},
        {"FARM ANTERIOR RESTAURADA", "PREVIOUS FARM RESTORED"},
        {"MODO FOTORREALISTA ULTRA", "ULTRA PHOTOREALISTIC MODE"},
        {"PARAR TODOS OS PROCESSOS", "STOP ALL PROCESSES"},
        {"ESCOLHER PET P/ EVOLUIR", "CHOOSE PET TO EVOLVE"},
        {"EXCLUSÕES // NÃO ATACAR", "EXCLUSIONS // DO NOT ATTACK"},
        {"KILL JOGADOR ESPECÍFICO", "KILL SPECIFIC PLAYER"},
        {"TESTE DE ALERTA DE BOSS", "BOSS ALERT TEST"},
        {"ERRO AO EXECUTAR QUEST", "QUEST EXECUTION ERROR"},
        {"NENHUM PET ENCONTRADO!", "NO PET FOUND!"},
        {"PROCURANDO SERVIDOR...", "SEARCHING FOR SERVER..."},
        {"PROGRESSO JÁ DETECTADO", "PROGRESS ALREADY DETECTED"},
        {"AUTO BOSS PRIORITÁRIO", "PRIORITY AUTO BOSS"},
        {"ESCOLHER PET P/ TROCA", "CHOOSE PET TO TRADE"},
        {"FALHA AO LER GETSTATE", "FAILED TO READ GETSTATE"},
        {"PACK REBIRTH", "OVERLORD REBIRTH PACK"},
        {"SALVAR & INICIAR FARM", "SAVE & START FARM"},
        {"SESSÃO NÃO DISPONÍVEL", "SESSION UNAVAILABLE"},
        {"VERIFICANDO SESSAO...", "VERIFYING SESSION..."},
        {"DESATIVAR TELA PRETA", "DISABLE BLACK SCREEN"},
        {"NOTIFICAÇÕES ARASAKA", "ARASAKA NOTIFICATIONS"},
        {"PROCURAR MELHOR PING", "FIND BETTER PING"},
        {"SEM QUEST DISPONÍVEL", "NO QUEST AVAILABLE"},
        {"STATUS // AGUARDANDO", "STATUS // WAITING"},
        {"USAR TODOS OS BOOSTS", "USE ALL BOOSTS"},
        {"AGUARDANDO ATIVAÇÃO", "WAITING TO START"},
        {"CUSTOM REBIRTH AUTO", "CUSTOM AUTO REBIRTH"},
        {"ESCOLHER PET / AURA", "CHOOSE PET / AURA"},
        {"ESTOQUE SELECIONADO", "SELECTED STOCK"},
        {"EVOLUÇÃO AUTOMÁTICA", "AUTO EVOLUTION"},
        {"FALHA NA REQUISICAO", "REQUEST FAILED"},
        {"ORIGINAL RESTAURADO", "ORIGINAL RESTORED"},
        {"PRONTO PARA TESTAR.", "READY TO TEST."},
        {"BEM-VINDO DE VOLTA", "WELCOME BACK"},
        {"COMPRAS CONCLUÍDAS", "PURCHASES COMPLETED"},
        {"CONFIGURAR REBIRTH", "CONFIGURE REBIRTH"},
        {"PAINEL DE CONTROLE", "CONTROL PANEL"},
        {"SELECIONAR JOGADOR", "SELECT PLAYER"},
        {"TROCAS AUTOMÁTICAS", "AUTO TRADING"},
        {"AGUARDANDO TREINO", "WAITING FOR TRAINING"},
        {"APOCALIPSE TOXICO", "TOXIC APOCALYPSE"},
        {"CICLO CONTROLADOR", "CYCLE CONTROLLER"},
        {"COMPRA AUTOMATICA", "AUTO BUY"},
        {"CONFIGURAR BOSSES", "CONFIGURE BOSSES"},
        {"ENVIANDO TESTE DE", "SENDING TEST FOR"},
        {"FUNÇÃO DESATIVADA", "FEATURE DISABLED"},
        {"KILL COM EXCLUSÃO", "KILL WITH EXCLUSIONS"},
        {"PAINEL DO SISTEMA", "SYSTEM PANEL"},
        {"PLAYER ESPECÍFICO", "SPECIFIC PLAYER"},
        {"RETENTANDO RÁPIDO", "RETRYING QUICKLY"},
        {"SELECIONAR PLAYER", "SELECT PLAYER"},
        {"SELEÇÃO DE BOSSES", "BOSS SELECTION"},
        {"SISTEMA CARREGADO", "SYSTEM LOADED"},
        {"BOSS PRIORITÁRIO", "PRIORITY BOSS"},
        {"EDITAR EXCLUSÕES", "EDIT EXCLUSIONS"},
        {"ESCOLHER JOGADOR", "CHOOSE PLAYER"},
        {"INVERNO RIGOROSO", "HARSH WINTER"},
        {"PET PARA EVOLUIR", "PET TO EVOLVE"},
        {"PROCURANDO QUEST", "SEARCHING FOR QUEST"},
        {"RETOMANDO RÁPIDO", "RESUMING QUICKLY"},
        {"SELECIONAR TODOS", "SELECT ALL"},
        {"TREINO DETECTADO", "TRAINING DETECTED"},
        {"VENDA AUTOMÁTICA", "AUTO SELL"},
        {"AGUARDANDO 0.5S", "WAITING 0.5S"},
        {"AGUARDANDO BOSS", "WAITING FOR BOSS"},
        {"COMPRA LIBERADA", "PURCHASE AVAILABLE"},
        {"CONSTRUTO ATIVO", "ACTIVE CONSTRUCT"},
        {"EFEITOS VISUAIS", "VISUAL EFFECTS"},
        {"ENVIO CONCLUÍDO", "SENT SUCCESSFULLY"},
        {"ESTILOS VISUAIS", "VISUAL STYLES"},
        {"FALHA NO REJOIN", "REJOIN FAILED"},
        {"FARMS RETOMADAS", "FARMS RESUMED"},
        {"LIGA OU DESLIGA", "TURNS ON OR OFF"},
        {"MODO CONTROLADO", "CONTROLLED MODE"},
        {"MODO TELA PRETA", "BLACK SCREEN MODE"},
        {"PROGRESSO PAROU", "PROGRESS STOPPED"},
        {"PROXIMO RESTOCK", "NEXT RESTOCK"},
        {"PRÓXIMO RESTOCK", "NEXT RESTOCK"},
        {"SELECIONAR ALVO", "SELECT TARGET"},
        {"SEM CONFIRMACAO", "NOT CONFIRMED"},
        {"STATUS COMPACTO", "COMPACT STATUS"},
        {"TEMPO DE SESSAO", "SESSION TIME"},
        {"TREINO ANTERIOR", "PREVIOUS TRAINING"},
        {"ALERTA ENVIADO", "ALERT SENT"},
        {"ENCHANTAMENTOS", "ENCHANTMENTS"},
        {"EXCLUIR AMIGOS", "EXCLUDE FRIENDS"},
        {"FALHA EM BRAWL", "BRAWL FAILED"},
        {"FARMS PAUSADAS", "FARMS PAUSED"},
        {"FUNÇÃO ATIVADA", "FEATURE ENABLED"},
        {"ITENS VISIVEIS", "VISIBLE ITEMS"},
        {"LIMPAR SELEÇÃO", "CLEAR SELECTION"},
        {"LOJA SEM ITENS", "STORE HAS NO ITEMS"},
        {"ORIGINAL ATIVO", "ORIGINAL ACTIVE"},
        {"PET PARA TROCA", "PET TO TRADE"},
        {"POUCAS PESSOAS", "FEW PLAYERS"},
        {"QUEST COMPLETA", "QUEST COMPLETE"},
        {"QUEST LIBERADA", "QUEST AVAILABLE"},
        {"REALISTA / PBR", "REALISTIC / PBR"},
        {"REPOSICIONANDO", "REPOSITIONING"},
        {"TEMPO RESTANTE", "TIME LEFT"},
        {"AGUARDANDO 4S", "WAITING 4S"},
        {"AVISO ENVIADO", "NOTICE SENT"},
        {"AVISO OFICIAL", "OFFICIAL NOTICE"},
        {"CARREGANDO...", "LOADING..."},
        {"CONFIGURAÇÕES", "SETTINGS"},
        {"DIGITE A META", "ENTER YOUR GOAL"},
        {"ENCANTAMENTOS", "ENCHANTMENTS"},
        {"ERRO NA QUEST", "QUEST ERROR"},
        {"FALHA DE REDE", "NETWORK ERROR"},
        {"FARM ANTERIOR", "PREVIOUS FARM"},
        {"FARM DE FORÇA", "STRENGTH FARM"},
        {"MENOS PESSOAS", "FEWER PLAYERS"},
        {"MODO ANTI-LAG", "ANTI-LAG MODE"},
        {"PAINEL PRONTO", "PANEL READY"},
        {"PULANDO FORTE", "HIGH JUMP"},
        {"PULANDO LENTO", "SLOW JUMP"},
        {"QUEST DE BOSS", "BOSS QUEST"},
        {"REENTRANDO...", "REJOINING..."},
        {"SEM PROGRESSO", "NO PROGRESS"},
        {"VIBE AMBIENTE", "AMBIENT VIBE"},
        {"AUTO EVOLUIR", "AUTO EVOLVE"},
        {"DESCONHECIDO", "UNKNOWN"},
        {"DURABILIDADE", "DURABILITY"},
        {"ESCOLHER PET", "CHOOSE PET"},
        {"FARM REBIRTH", "REBIRTH FARM"},
        {"GIRAR ROLETA", "SPIN WHEEL"},
        {"INDISPONÍVEL", "UNAVAILABLE"},
        {"POSICIONANDO", "POSITIONING"},
        {"REBIRTH META", "REBIRTH GOAL"},
        {"SESSÃO ATIVA", "ACTIVE SESSION"},
        {"TRAVAR LOCAL", "LOCK POSITION"},
        {"ATUALIZANDO", "UPDATING"},
        {"CALCULADORA", "CALCULATOR"},
        {"COMPRAR PET", "BUY PET"},
        {"EM EXECUCAO", "RUNNING"},
        {"ENVIANDO...", "SENDING..."},
        {"MODO TERROR", "HORROR MODE"},
        {"NENHUM ITEM", "NO ITEMS"},
        {"PERFORMANCE", "PERFORMANCE"},
        {"PRIORITÁRIO", "PRIORITY"},
        {"RESTAURANDO", "RESTORING"},
        {"SEM HANDLER", "NO HANDLER"},
        {"TEMPO ATIVO", "ACTIVE TIME"},
        {"TREINAMENTO", "TRAINING"},
        {"VELHO OESTE", "WILD WEST"},
        {"VERIFICANDO", "CHECKING"},
        {"AGUARDANDO", "WAITING"},
        {"AUTO ABRIR", "AUTO OPEN"},
        {"AUTO TROCA", "AUTO TRADE"},
        {"AVISO BOSS", "BOSS ALERT"},
        {"CARREGANDO", "LOADING"},
        {"CONECTANDO", "CONNECTING"},
        {"CONFIGURAR", "CONFIGURE"},
        {"DESATIVADO", "DISABLED"},
        {"DISPONÍVEL", "AVAILABLE"},
        {"EXECUTANDO", "RUNNING"},
        {"FARM FORCA", "STRENGTH FARM"},
        {"IGNORAR  ×", "IGNORE  ×"},
        {"KILL TODOS", "KILL ALL"},
        {"MAX FORÇA", "MAX STRENGTH"},
        {"NENHUM PET", "NO PET"},
        {"P/ EVOLUIR", "TO EVOLVE"},
        {"PROCURANDO", "SEARCHING"},
        {"RECOMPENSA", "REWARD"},
        {"REPETIÇÕES", "REPETITIONS"},
        {"RETORNANDO", "RETURNING"},
        {"SELECIONAR", "SELECT"},
        {"SEM ESPAÇO", "NO SPACE"},
        {"TELEPORTES", "TELEPORTS"},
        {"AGILIDADE", "AGILITY"},
        {"COLETANDO", "COLLECTING"},
        {"COMPRANDO", "BUYING"},
        {"CONECTADO", "CONNECTED"},
        {"DESLIGADO", "OFF"},
        {"DESMARCAR", "UNSELECT"},
        {"ELIMINADO", "DEFEATED"},
        {"FARM BOSS", "BOSS FARM"},
        {"INDO PARA", "MOVING TO"},
        {"INICIANDO", "STARTING"},
        {"JOGADORES", "PLAYERS"},
        {"NAVEGACAO", "NAVIGATION"},
        {"PROCESSOS", "PROCESSES"},
        {"PROGRESSO", "PROGRESS"},
        {"RESTAURAR", "RESTORE"},
        {"RETOMANDO", "RESUMING"},
        {"SELECIONE", "SELECT"},
        {"SEM QUEST", "NO QUEST"},
        {"ATACANDO", "ATTACKING"},
        {"ATIVO  ✓", "ACTIVE  ✓"},
        {"COMPRADO", "PURCHASED"},
        {"CONEXÕES", "CONNECTIONS"},
        {"ENVIANDO", "SENDING"},
        {"ESCOLHER", "CHOOSE"},
        {"ESGOTADO", "SOLD OUT"},
        {"EXPIRADO", "EXPIRED"},
        {"MARCADOS", "SELECTED"},
        {"MODO RTX", "RTX MODE"},
        {"P/ TROCA", "TO TRADE"},
        {"RECEBIDO", "RECEIVED"},
        {"SEGUNDOS", "SECONDS"},
        {"SO FORCA", "STRENGTH ONLY"},
        {"APLICAR", "APPLY"},
        {"ATIVADO", "ENABLED"},
        {"CLIENTE", "CLIENT"},
        {"COMPRAR", "BUY"},
        {"COMPRAS", "PURCHASES"},
        {"ESTOQUE", "STOCK"},
        {"JOGADOR", "PLAYER"},
        {"MAQUINA", "MACHINE"},
        {"MARCADO", "SELECTED"},
        {"MINUTOS", "MINUTES"},
        {"MÁQUINA", "MACHINE"},
        {"NENHUMA", "NONE"},
        {"PESSOAS", "PEOPLE"},
        {"PULANDO", "JUMPING"},
        {"RESTOCK", "RESTOCK"},
        {"SISTEMA", "SYSTEM"},
        {"ACESSO", "ACCESS"},
        {"ATIVO:", "ACTIVE: "},
        {"ATIVOS", "ACTIVE"},
        {"AVISOS", "NOTICES"},
        {"DIGITE", "ENTER"},
        {"ENVIAR", "SEND"},
        {"FUNCAO", "FEATURE"},
        {"FUNÇÃO", "FEATURE"},
        {"GRATIS", "FREE"},
        {"INICIO", "HOME"},
        {"LIGADO", "ON"},
        {"MARCAR", "SELECT"},
        {"MINUTO", "MINUTE"},
        {"MISSAO", "QUEST"},
        {"MISSÃO", "QUEST"},
        {"NENHUM", "NONE"},
        {"OPÇÕES", "OPTIONS"},
        {"OUTROS", "OTHERS"},
        {"REJOIN", "REJOIN"},
        {"SESSÃO", "SESSION"},
        {"STATUS", "STATUS"},
        {"TESTAR", "TEST"},
        {"TREINO", "TRAINING"},
        {"ULTIMA", "LAST"},
        {"ÚLTIMA", "LAST"},
        {"ATIVO", "ACTIVE"},
        {"DADOS", "DATA"},
        {"FALHA", "ERROR"},
        {"FORCA", "STRENGTH"},
        {"FORÇA", "STRENGTH"},
        {"TESTE", "TEST"},
        {"ALVO", "TARGET"},
        {"ERRO", "ERROR"},
        {"PESO", "WEIGHT"},
    },
}

-- Shared navigation and new feature labels.
do
    local additions = {
        {"DOAR","DONATE"},
        {"VISUAL","VISUALS"},
        {"AUTO SELL PETS","AUTO SELL PETS"},
        {"selecione quais pets vender","select which pets to sell"},
        {"DOAR ITENS","DONATE ITEMS"},
        {"DESTINATÁRIO","RECIPIENT"},
        {"ITENS DISPONÍVEIS","AVAILABLE ITEMS"},
        {"DISPONÍVEL PARA DOAR","AVAILABLE TO DONATE"},
        {"Buscar jogador...","Search player..."},
        {"Buscar item...","Search item..."},
        {"AUTO SPIN // PASSIVAS DOS PETS","AUTO SPIN // PET PASSIVES"},
        {"ABRIR INVENTÁRIO DE ENCANTAMENTO","OPEN ENCHANTMENT INVENTORY"},
        {"INVENTÁRIO DE ENCANTAMENTO","ENCHANTMENT INVENTORY"},
        {"Escolha o pet e marque as passivas e níveis aceitos.","Choose a pet and mark acceptable passives and tiers."},
        {"MARQUE PASSIVAS E NÍVEIS","SELECT PASSIVES AND TIERS"},
        {"Escolha o pet e as passivas no inventário.","Choose a pet and passives in the inventory."},
        {"ALVOS SELECIONADOS","SELECTED TARGETS"},
        {"NENHUM PET SELECIONADO","NO PET SELECTED"},
        {"GIROS RESTANTES","SPINS REMAINING"},
        {"PASSIVAS DOS PETS","PET PASSIVES"},
    }
    for index = #additions, 1, -1 do table.insert(TRANSLATIONS.en, 1, additions[index]) end
end

local function normalizedLanguage(value)
    local base = tostring(value or "en"):lower():match("^[a-z]+") or "en"
    for _, lang in ipairs(LANGUAGE_ORDER) do
        if lang == base then return base end
    end
    return "en" 
end
 
 
local FOLD_ACCENTS = {
    ["Á"]="a", ["À"]="a", ["Â"]="a", ["Ã"]="a", ["Ä"]="a",
    ["á"]="a", ["à"]="a", ["â"]="a", ["ã"]="a", ["ä"]="a",
    ["É"]="e", ["È"]="e", ["Ê"]="e", ["Ë"]="e",
    ["é"]="e", ["è"]="e", ["ê"]="e", ["ë"]="e",
    ["Í"]="i", ["Ì"]="i", ["Î"]="i", ["Ï"]="i",
    ["í"]="i", ["ì"]="i", ["î"]="i", ["ï"]="i",
    ["Ó"]="o", ["Ò"]="o", ["Ô"]="o", ["Õ"]="o", ["Ö"]="o",
    ["ó"]="o", ["ò"]="o", ["ô"]="o", ["õ"]="o", ["ö"]="o",
    ["Ú"]="u", ["Ù"]="u", ["Û"]="u", ["Ü"]="u", ["Ç"]="c",
    ["ú"]="u", ["ù"]="u", ["û"]="u", ["ü"]="u", ["ç"]="c",
}

-- New UI vocabulary, shared with the existing language engine.
do
    table.insert(TRANSLATIONS["en"],{"RANKING // COMUNIDADE ARASAKA","RANKING // ARASAKA COMMUNITY"})
    table.insert(TRANSLATIONS["en"],{"Renascimentos","Rebirths"})
    table.insert(TRANSLATIONS["en"],{"Brawls","Brawls"})
    table.insert(TRANSLATIONS["en"],{"Kills","Kills"})
    table.insert(TRANSLATIONS["en"],{"Tempo de uso","Usage time"})
    table.insert(TRANSLATIONS["en"],{"Lendo valores da conta; tempo conta enquanto o Arasaka funciona.","Reading account stats; time counts while Arasaka is running."})
    table.insert(TRANSLATIONS["en"],{"Conectando ao ranking...","Connecting to rankings..."})
    table.insert(TRANSLATIONS["en"],{"Aguardando primeiro envio","Waiting for first report"})
    table.insert(TRANSLATIONS["en"],{"Aguardando próximo envio","Waiting for next report"})
    table.insert(TRANSLATIONS["en"],{"Dados enviados","Stats sent"})
    table.insert(TRANSLATIONS["en"],{"intervalo","interval"})
    table.insert(TRANSLATIONS["en"],{"Ranking atualizado às","Rankings updated at"})
    table.insert(TRANSLATIONS["en"],{"Primeira classificação em preparação","Preparing first rankings"})
    table.insert(TRANSLATIONS["en"],{"Nenhum registro nesta categoria ainda.","No entries in this category yet."})
    table.insert(TRANSLATIONS["en"],{"Aguardando a classificação...","Waiting for rankings..."})
    table.insert(TRANSLATIONS["en"],{"Carregando nome...","Loading name..."})
    table.insert(TRANSLATIONS["en"],{"Ranking temporariamente indisponível","Rankings temporarily unavailable"})
    table.insert(TRANSLATIONS["en"],{"Aguardando os status carregarem","Waiting for stats to load"})
    table.insert(TRANSLATIONS["en"],{"CRÉDITOS","CREDITS"})
    table.insert(TRANSLATIONS["en"],{"Obrigado por fazer parte da nossa comunidade.","Thank you for being part of our community."})
    table.insert(TRANSLATIONS["en"],{"COPIAR LINK DO DISCORD","COPY DISCORD LINK"})
    table.insert(TRANSLATIONS["en"],{"Entre no servidor para novidades e suporte.","Join the server for news and support."})
    table.insert(TRANSLATIONS["en"],{"Link copiado! Cole no Discord ou navegador.","Link copied! Paste it in Discord or your browser."})
    table.insert(TRANSLATIONS["en"],{"Cópia automática indisponível. Selecione o link acima para copiar.","Automatic copy unavailable. Select the link above to copy."})
    table.insert(TRANSLATIONS["en"],{"ARASAKA // CHAT GLOBAL","ARASAKA // GLOBAL CHAT"})
    table.insert(TRANSLATIONS["en"],{"CHAT","CHAT"})
    table.insert(TRANSLATIONS["en"],{"PETS","PETS"})
    table.insert(TRANSLATIONS["en"],{"KILL","KILL"})
    table.insert(TRANSLATIONS["en"],{"Escreva sua mensagem...","Write a message..."})
    table.insert(TRANSLATIONS["en"],{"Conectando ao chat; o servidor pode estar iniciando.","Connecting to chat; the server may be starting."})
    table.insert(TRANSLATIONS["en"],{"Conexão perdida; tentando reconectar.","Connection lost; reconnecting."})
    table.insert(TRANSLATIONS["en"],{"Aguarde a conexão antes de enviar.","Wait for the connection before sending."})
    table.insert(TRANSLATIONS["en"],{"conectado(s)","connected"})
    table.insert(TRANSLATIONS["en"],{"AUTO BOOSTS","AUTO BOOSTS"})
    table.insert(TRANSLATIONS["en"],{"Desativado","Disabled"})
    table.insert(TRANSLATIONS["en"],{"Aguardando personagem renascer.","Waiting for character to respawn."})
    table.insert(TRANSLATIONS["en"],{"Escolha pelo menos um boss nas configurações.","Select at least one boss in settings."})
    table.insert(TRANSLATIONS["en"],{"Aguardando um dos bosses selecionados aparecer.","Waiting for a selected boss to spawn."})
    table.insert(TRANSLATIONS["en"],{"Boss derrotado; aguardando o baú.","Boss defeated; waiting for the chest."})
    table.insert(TRANSLATIONS["en"],{"Coletando o baú antes de voltar à farm.","Collecting the chest before returning to farm."})
    table.insert(TRANSLATIONS["en"],{"Atacando o boss selecionado.","Attacking the selected boss."})
    table.insert(TRANSLATIONS["en"],{"Pausado para a prioridade do boss.","Paused for boss priority."})
    table.insert(TRANSLATIONS["en"],{"Farm desativada; ative uma função para começar.","Farm disabled; enable a function to start."})
    table.insert(TRANSLATIONS["en"],{"Treinando com o time Custom selecionado.","Training with the selected Custom team."})
    table.insert(TRANSLATIONS["en"],{"Escolha os pets do time Custom.","Select pets for the Custom team."})
    table.insert(TRANSLATIONS["en"],{"Pet do Custom não encontrado; selecione novamente.","Custom pet not found; select it again."})
    table.insert(TRANSLATIONS["en"],{"Rebirth automático ativo; acompanhando a meta.","Auto rebirth enabled; tracking the target."})
    table.insert(TRANSLATIONS["en"],{"Treino automático ativo.","Auto training enabled."})
    table.insert(TRANSLATIONS["en"],{"Escolha o jogador para a troca.","Select a player to trade with."})
    table.insert(TRANSLATIONS["en"],{"O jogador selecionado saiu do servidor.","The selected player left the server."})
    table.insert(TRANSLATIONS["en"],{"Escolha o tipo de pet para a troca.","Select a pet type to trade."})
    table.insert(TRANSLATIONS["en"],{"Sem cópias desse pet no inventário.","No copies of this pet in inventory."})
    table.insert(TRANSLATIONS["en"],{"Aguardando inventário...","Waiting for inventory..."})
    table.insert(TRANSLATIONS["en"],{"Solicitação enviada; aguardando o jogador aceitar.","Request sent; waiting for the player to accept."})
    table.insert(TRANSLATIONS["en"],{"Preparando solicitação de troca.","Preparing trade request."})
    table.insert(TRANSLATIONS["en"],{"Falha ao enviar solicitação de troca.","Failed to send trade request."})
    table.insert(TRANSLATIONS["en"],{"Evento de troca indisponível.","Trade event unavailable."})
    table.insert(TRANSLATIONS["en"],{"Retornando à farm anterior.","Returning to previous farm."})
    table.insert(TRANSLATIONS["en"],{"Status","Status"})
end
table.insert(TRANSLATIONS["en"],{"AUTO FARM BOSS + TIME DE DANO","AUTO FARM BOSS + DAMAGE TEAM"})
table.insert(TRANSLATIONS["en"],{"OCULTAR HUD DO TOPO","HIDE TOP HUD"})
table.insert(TRANSLATIONS["en"],{"OCULTAR CLASSIFICAÇÃO","HIDE PLAYER LIST"})
function ArasakaI18n:Normalize(text, positions)
    local parts, starts, finishes, words = {}, {}, {}, {}
    local byteIndex = 1
    for offset, codepoint in utf8.codes(text) do
        local char = utf8.char(codepoint)
        local folded = FOLD_ACCENTS[char] or char:lower()
        parts[#parts + 1] = folded
        if positions then
            local word = (codepoint < 128 and char:match("[%w_]") ~= nil)
                or (codepoint >= 192 and codepoint <= 687)
                or (codepoint >= 880 and codepoint <= 1327)
                or (codepoint >= 12352 and codepoint <= 40959)
            for _ = 1, #folded do
                starts[byteIndex], finishes[byteIndex], words[byteIndex] = offset, offset + #char - 1, word
                byteIndex = byteIndex + 1
            end
        end
    end
    return table.concat(parts), starts, finishes, words
end
function ArasakaI18n:BuildIndex()
    self.Index, self.Cache, self.CacheKeys, self.CacheNext = {}, {}, {}, 1
    for _, pair in ipairs(TRANSLATIONS[self.Language] or {}) do
        local source, _, _, words = self:Normalize(pair[1], true)
        local node = self.Index
        for i = 1, #source do
            local byte = source:sub(i, i)
            node[byte] = node[byte] or {}
            node = node[byte]
        end
         
        if not node.Translation then
            node.Translation = pair[2]
            node.StartsWord, node.EndsWord = words[1], words[#source]
        end
    end
end
function ArasakaI18n:TranslatePlain(text)
    if #text == 0 then return text end
    local folded, starts, finishes, words = self:Normalize(text, true)
    local result, cursor, i = {}, 1, 1
    while i <= #folded do
        local node, j, bestEnd, bestText = self.Index, i, nil, nil
         
        if i == 1 or starts[i] ~= starts[i-1] then
            while j <= #folded do
                node = node[folded:sub(j, j)]
                if not node then break end
                if node.Translation and (j == #folded or finishes[j] ~= finishes[j+1])
                    and (not node.StartsWord or not words[i-1])
                    and (not node.EndsWord or not words[j+1]) then
                    bestEnd, bestText = j, node.Translation
                end
                j = j + 1
            end
        end
        if bestEnd then
            result[#result+1] = text:sub(cursor, starts[i]-1)
            result[#result+1] = bestText
            cursor, i = finishes[bestEnd]+1, bestEnd+1
        else
            i = i + 1
        end
    end
    result[#result+1] = text:sub(cursor)
    return table.concat(result)
end
function ArasakaI18n:Translate(text, richText)
    if not self.Active or type(text) ~= "string" or text == "" or #text > 4096 then return text end
    local key = (richText and "R:" or "P:") .. text
    local cached = self.Cache[key]
    if cached ~= nil then return cached end
    local translated
    if richText then
        local pieces, cursor = {}, 1
         
        while cursor <= #text do
            local first, last = text:find("<[^>]+>", cursor)
            if not first then pieces[#pieces+1] = self:TranslatePlain(text:sub(cursor)); break end
            pieces[#pieces+1] = self:TranslatePlain(text:sub(cursor, first-1))
            pieces[#pieces+1] = text:sub(first, last)
            cursor = last+1
        end
        translated = table.concat(pieces)
    else
        translated = self:TranslatePlain(text)
    end
     
    if #text <= 512 and not text:find("%d") then
        local slot = self.CacheNext
        local old = self.CacheKeys[slot]
        if old then self.Cache[old] = nil end
        self.CacheKeys[slot], self.Cache[key] = key, translated
        self.CacheNext = slot % 256 + 1
    end
    return translated
end
function ArasakaI18n:UpdateObject(obj, property)
    if not self.Active or not obj or not obj.Parent or obj.Name == "ArasakaLanguageButton" then return end
    local source = self.Sources[obj]
    if type(source) ~= "string" then return end
    local rendered = self:Translate(source, obj.RichText)
    self.Rendered[obj] = rendered
    if obj[property] ~= rendered then obj[property] = rendered end
end
function ArasakaI18n:Owned(obj)
    local cur = obj
    while cur and cur ~= self.PlayerGui do
        if cur:IsA("ScreenGui") then return cur.Name:sub(1,7) == "Arasaka" end
        cur = cur.Parent
    end
    return false
end
function ArasakaI18n:Queue(obj)
    self.Pending[obj] = true
    if self.FlushScheduled then return end
    self.FlushScheduled = true
    local generation = self.Generation
    task.defer(function()
        if not self.Active or self.Generation ~= generation then return end
        self.FlushScheduled = false
        local pending = self.Pending
        self.Pending = setmetatable({}, {__mode = "k"})
        for target in pairs(pending) do
            if self.Connections[target] and target.Parent then
                self:UpdateObject(target, target:IsA("TextBox") and "PlaceholderText" or "Text")
            end
        end
    end)
end
function ArasakaI18n:Bind(obj)
    if not self.Active or not self:Owned(obj) or self.Connections[obj]
        or obj.Name == "ArasakaLanguageButton" or obj:GetAttribute("ArasakaNoTranslate") then return end
    local property
    if obj:IsA("TextLabel") or obj:IsA("TextButton") then property = "Text"
    elseif obj:IsA("TextBox") then property = "PlaceholderText"
    else return end
    self.Sources[obj] = obj[property]
    self.Connections[obj] = obj:GetPropertyChangedSignal(property):Connect(function()
        if not self.Active or obj[property] == self.Rendered[obj] then return end
        self.Sources[obj] = obj[property]
        self:Queue(obj)
    end)
    self:Queue(obj)
end
function ArasakaI18n:Unbind(obj, restore)
    local connection = self.Connections[obj]
    if connection then connection:Disconnect(); self.Connections[obj] = nil end
    if restore and obj.Parent and self.Sources[obj] ~= nil then
        local property = obj:IsA("TextBox") and "PlaceholderText" or "Text"
         
        if obj[property] == self.Rendered[obj] then obj[property] = self.Sources[obj] end
    end
    self.Pending[obj], self.Sources[obj], self.Rendered[obj] = nil, nil, nil
end
function ArasakaI18n:UnwatchRoot(root)
    local connections = self.RootConnections[root]
    if not connections then return end
    if connections then
        for _, connection in ipairs(connections) do connection:Disconnect() end
        self.RootConnections[root] = nil
    end
    if root then
        for _, obj in ipairs(root:GetDescendants()) do self:Unbind(obj, true) end
    end
end
function ArasakaI18n:WatchRoot(root)
    if not self.Active or not root:IsA("ScreenGui") or root.Name:sub(1,7) ~= "Arasaka"
        or self.RootConnections[root] then return end
    self.RootConnections[root] = {
        root.DescendantAdded:Connect(function(obj) self:Bind(obj) end),
        root.DescendantRemoving:Connect(function(obj) self:Unbind(obj, true) end),
    }
    for _, obj in ipairs(root:GetDescendants()) do self:Bind(obj) end
end
function ArasakaI18n:Deactivate()
    self.Active = false
    self.Generation = (self.Generation or 0)+1
    if self.RootAdded then self.RootAdded:Disconnect(); self.RootAdded = nil end
    if self.RootRemoving then self.RootRemoving:Disconnect(); self.RootRemoving = nil end
    for root in pairs(self.RootConnections or {}) do self:UnwatchRoot(root) end
    for obj in pairs(self.Connections) do self:Unbind(obj, true) end
    self.Index, self.Cache, self.CacheKeys = nil, nil, nil
    self.Pending = setmetatable({}, {__mode = "k"})
    self.FlushScheduled = false
end
function ArasakaI18n:Activate()
    if self.Active or self.Language == "pt" or not self.PlayerGui then return end
    self.Active = true
    self.Generation = (self.Generation or 0)+1
    self.Pending = setmetatable({}, {__mode = "k"})
    self.RootConnections = {}
    self:BuildIndex()
    self.RootAdded = self.PlayerGui.ChildAdded:Connect(function(root)
         
        local generation = self.Generation
        task.defer(function()
            if self.Active and self.Generation == generation and root.Parent == self.PlayerGui then self:WatchRoot(root) end
        end)
    end)
    self.RootRemoving = self.PlayerGui.ChildRemoved:Connect(function(root) self:UnwatchRoot(root) end)
    for _, root in ipairs(self.PlayerGui:GetChildren()) do self:WatchRoot(root) end
end
function ArasakaI18n:SetLanguage(lang)
    local chosen = normalizedLanguage(lang)
    if chosen == self.Language and (chosen == "pt" or self.Active) then return end
    self.Language = chosen
    if chosen == "pt" then self:Deactivate(); return end
    if not self.Active then self:Activate(); return end
    self:BuildIndex()
    for obj in pairs(self.Connections) do self:Queue(obj) end
end
function ArasakaI18n:NextLanguage()
    for index, lang in ipairs(LANGUAGE_ORDER) do
        if lang == self.Language then
            self:SetLanguage(LANGUAGE_ORDER[index % #LANGUAGE_ORDER+1])
            return self.Language
        end
    end
    self:SetLanguage("pt")
    return self.Language
end
function ArasakaI18n:Start(playerGui)
     
    if self.PlayerGui ~= playerGui then self:Deactivate() end
    self.PlayerGui = playerGui
    if self.Language ~= "pt" then self:Activate() end
end
function ArasakaI18n:Stop()
    self:Deactivate()
    self.PlayerGui = nil
end

local Farms = { Name = "Farms" }
local Enchantments = { Name = "Enchantments" }
local Pets = { Name = "Pets" }
local Visual = { Name = "Visual" }
local Chat = { Name = "Chat", Initialized = false, Loading = false }
local Teleports = { Name = "Teleports" }
local Calculator = { Name = "Calculator" }
local System = { Name = "System" }
local ProcessControlModule
local Bridge = rawget(_G, "ArasakaBridge")
if type(Bridge) ~= "table" then
    Bridge = { generation = 0 }
    rawset(_G, "ArasakaBridge", Bridge)
end
if type(Bridge.cleanup) == "function" then
    pcall(Bridge.cleanup)
end
Bridge.generation = (Bridge.generation or 0) + 1
local RUN_GENERATION = Bridge.generation
local Runtime = { Running = true }
if rawget(_G, "ArasakaScriptRunning") ~= nil then
    rawset(_G, "ArasakaScriptRunning", false)
end
if rawget(_G, "ArasakaKillWorkerToken") ~= nil then
    rawset(_G, "ArasakaKillWorkerToken", (rawget(_G, "ArasakaKillWorkerToken") or 0) + 1)
end
task.wait(0.01)
rawset(_G, "ArasakaScriptRunning", nil)
rawset(_G, "ArasakaKeyWatcherRunning", nil)
rawset(_G, "ArasakaKillState", nil)
rawset(_G, "ArasakaKillWorkerToken", nil)
rawset(_G, "ArasakaCore", nil)
rawset(_G, "ArasakaProcessControl", nil)
rawset(_G, "ArasakaPerf", nil)
rawset(_G, "ArasakaPerfBegin", nil)
rawset(_G, "ArasakaPerfEnd", nil)
function Core:IsAlive()
    return Runtime.Running == true and Bridge.generation == RUN_GENERATION
end
function Core:SetRunning(value)
    Runtime.Running = value == true
    if not Runtime.Running then
        self:StopAllWorkers()
    end
end
function Core:NextWorkerGeneration(name)
    local generation = (self.WorkerGeneration[name] or 0) + 1
    self.WorkerGeneration[name] = generation
    return generation
end
function Core:IsWorkerCurrent(name, generation)
    return self.WorkerGeneration[name] == generation
end
function Core:StartWorker(name, callback)
    local competing={['Farms.TargetRebirth']=true,['Farms.CustomRebirth']=true,['Farms.AutoReps']=true,
        ['Farms.AutoUnified']=true,['Farms.TrainingWatchdog']=true,['Farms.Overlord']=true,
        ['Farms.FarmOp']=true,['Farms.MainStrengthOp']=true}
    if (self.QuestAgilityTrainingPaused or self.QuestFarmPaused or self.BossFarmPaused)and competing[name]and name~="Farms.TargetRebirth"then
        return false,"Treino pausado temporariamente para quest/boss"
    end
    if not self:IsAlive() then
        return false, "Execucao invalidada"
    end
    if type(name) ~= "string" or type(callback) ~= "function" then
        return false, "Processo invalido"
    end
    local generation = self:NextWorkerGeneration(name)
    self.Workers[name] = { generation = generation, running = true, startedAt = os.clock() }
    task.spawn(function()
        if not self:IsAlive() or not self:IsWorkerCurrent(name,generation) then return end
        local queued=self.Workers[name]
        if not queued or not queued.running or queued.generation~=generation then return end
        local ok, err = pcall(function()
            callback(function()
                local worker = self.Workers[name]
                return self:IsAlive()
                    and worker ~= nil
                    and worker.running == true
                    and self:IsWorkerCurrent(name, generation)
            end, generation)
        end)
        local worker = self.Workers[name]
        if worker and worker.generation == generation then
            worker.running = false
            self.Workers[name] = nil
        end
        if not ok then
            if name == "Farms.BossPosition" and self:IsWorkerCurrent(name, generation) then self:SetBossInverted("Normal", false) end
            warn("[ARASAKA][WORKER:" .. name .. "] Erro:", err)
        end
    end)
    return true, generation
end
function Core:StopWorker(name)
    if name == "Farms.BossPosition" then self:ResetBossAltitude("Normal"); self:SetBossInverted("Normal", false) end
    local worker = self.Workers[name]
    self:NextWorkerGeneration(name)
    if worker then worker.running = false end
    self.Workers[name] = nil
    return true
end
function Core:IsWorkerRunning(name)
    local worker = self.Workers[name]
    return worker ~= nil and worker.running == true
end
function Core:StopAllWorkers()
    local names = {}
    for name in pairs(self.Workers) do
        table.insert(names, name)
    end
    for _, name in ipairs(names) do
        self:StopWorker(name)
    end
end
function Core:RegisterModule(name, module)
    if type(name) ~= "string" or name == "" or type(module) ~= "table" then
        return false
    end
    self.Modules[name] = module
    if self.States[name] == nil then self.States[name] = false end
    return true
end
function Core:IsRunning(name)
    return self.States[name] == true
end
function Core:TrackConnection(owner, connection)
    if not connection then return connection end
    self.Connections[owner] = self.Connections[owner] or {}
    table.insert(self.Connections[owner], connection)
    return connection
end
function Core:PruneDisconnectedConnections()
    local removed = 0
    for owner, connections in pairs(self.Connections) do
        for i = #connections, 1, -1 do
            local conn = connections[i]
            local ok, connected = pcall(function()
                return conn ~= nil and conn.Connected
            end)
            if not ok or connected ~= true then
                table.remove(connections, i)
                removed += 1
            end
        end
        if #connections == 0 then
            self.Connections[owner] = nil
        end
    end
    return removed
end
function Core:MemoryHousekeeping()
    if not self:IsAlive() then return end
    local pruned = self:PruneDisconnectedConnections()
    local pgui = player and player:FindFirstChildOfClass("PlayerGui")
    local nGui = pgui and pgui:FindFirstChild("ArasakaNotificationGui")
    local holder = nGui and nGui:FindFirstChild("Holder")
    local expired = 0
    if holder then
        local now = os.clock()
        for _, child in ipairs(holder:GetChildren()) do
            if child.Name == "Notificacao" and child:IsA("Frame") then
                local expireAt = child:GetAttribute("ArasakaExpireAt")
                if type(expireAt) == "number" and now > expireAt then
                    child:Destroy()
                    expired += 1
                end
            end
        end
    end
    local stats = self.MemoryHousekeepingStats
    if not stats then
        stats = {}
        self.MemoryHousekeepingStats = stats
    end
    stats.ranAt = os.clock()
    stats.disconnectedRefs = pruned
    stats.expiredNotifications = expired
    stats.connectionCount = self:GetConnectionCount()
    local statsService = game:GetService("Stats")
    local function readRobloxMB(callback)
        local ok, value = pcall(callback)
        return ok and type(value) == "number" and value or nil
    end
    local totalMB = readRobloxMB(function() return statsService:GetTotalMemoryUsageMb() end)
    local heapMB = readRobloxMB(function()
        return statsService:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.LuaHeap)
    end)
    local instancesMB = readRobloxMB(function()
        return statsService:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.Instances)
    end)
    local signalsMB = readRobloxMB(function()
        return statsService:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.Signals)
    end)
    local countWorkers = 0
    for _, worker in pairs(self.Workers) do
        if worker.running then countWorkers += 1 end
    end
    stats.totalMB, stats.luaHeapMB = totalMB, heapMB
    stats.instancesMB, stats.signalsMB = instancesMB, signalsMB
    stats.workerCount = countWorkers
    stats.shopRebuilds = self.MemAuditCounters.shopRebuilds
    if totalMB and not stats.baselineMB then stats.baselineMB = totalMB end
    stats.deltaMB = totalMB and stats.baselineMB and (totalMB - stats.baselineMB) or nil

end
 
Core.BossAltitudeConfig = {
    DamageRise = 2.5, NoDamageSeconds = 2, NoDamageDrop = 1, MinimumOffset = 5,
    DamageQuietSeconds = 6, RespawnRise = 5,
    EventMinimums = {Frankenbrute = 70, ["Pumpkin Titan"] = 60, ["Grim Reaper"] = 60, ["Scarecrow Colossus"] = 60},
}
function Core:ResetBossAltitude(owner, preserveHeight)
    self.BossAltitudeMemory = self.BossAltitudeMemory or {}
    local state = self.BossAltitudeStates and self.BossAltitudeStates[owner]
    if state then
        if state.healthConnection then state.healthConnection:Disconnect(); state.healthConnection = nil end
        if preserveHeight then
            self.BossAltitudeMemory[owner] = {target = state.target, height = state.height,
                safeMinimum = state.safeMinimum, lastHitAt = state.lastHitAt}
        end
        self.BossAltitudeStates[owner] = nil
    end
    if not preserveHeight then self.BossAltitudeMemory[owner] = nil end
end
function Core:ReadBossDamageMetric(target)
    if not target then return nil end
    local model = target
    if target:IsA("BasePart") and target.Parent and target.Parent:IsA("Model") then model = target.Parent end
    local damageValues = model:FindFirstChild("damageValues")
    if damageValues then
        self.BossDamageKeys = self.BossDamageKeys or {tostring(player.UserId), player.Name, player.DisplayName}
        for _, key in ipairs(self.BossDamageKeys) do
            local counter = damageValues:FindFirstChild(key)
            if counter and (counter:IsA("NumberValue") or counter:IsA("IntValue")) then
                return tonumber(counter.Value), damageValues
            end
        end
        return 0, damageValues
    end
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    if not humanoid and model:IsA("Model") then humanoid = model:FindFirstChildWhichIsA("Humanoid", true) end
    if humanoid then return -humanoid.Health, humanoid end
    local health = tonumber(model:GetAttribute("Health"))
    if health then return -health, model end
    return nil
end
function Core:ObserveBossHealth(owner, state, health)
    if not self.BossAltitudeStates or self.BossAltitudeStates[owner] ~= state then return end
    local previous = state.health
    state.health = health
    if health >= previous or state.dead then return end
    local now = os.clock()
    local rise = self.BossAltitudeConfig.DamageRise
    state.lastHitAt, state.lastDropAt = now, now
    state.height = state.height + rise
    if health <= 0 then
        state.dead = true
        state.height = state.height + self.BossAltitudeConfig.RespawnRise
    end
     
    state.safeMinimum = math.max(state.safeMinimum, state.height)
     
    if health > 0 and player.Character == state.humanoid.Parent then
        local root = state.humanoid.Parent:FindFirstChild("HumanoidRootPart")
        if root then
            root.CFrame = root.CFrame + Vector3.new(0, rise, 0)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end
end
function Core:UpdateBossAltitude(owner, humanoid, target, initialHeight, minimumOverride)
    local now = os.clock()
    local config = self.BossAltitudeConfig
    local minimumHeight = minimumOverride or config.MinimumOffset
    self.BossAltitudeStates = self.BossAltitudeStates or {}
    local state = self.BossAltitudeStates[owner]
    if not state or state.target ~= target or state.humanoid ~= humanoid then
        self:ResetBossAltitude(owner, true)
        local saved = self.BossAltitudeMemory[owner]
        local sameBoss = saved and saved.target == target
        local height = math.max(initialHeight, minimumHeight, sameBoss and saved.height or minimumHeight)
        state = {height = height, target = target, humanoid = humanoid, health = humanoid.Health,
            safeMinimum = math.max(minimumHeight, sameBoss and saved.safeMinimum or minimumHeight),
            lastHitAt = sameBoss and saved.lastHitAt or -math.huge,
            lastDamageAt = now, lastDropAt = now, dead = false}
        self.BossAltitudeStates[owner] = state
        state.healthConnection = humanoid.HealthChanged:Connect(function(value)
            self:ObserveBossHealth(owner, state, value)
        end)
    end
    if state.dead or humanoid.Health <= 0 then return state.height end
    if state.nextMetricAt and now < state.nextMetricAt then return state.height end
    state.nextMetricAt = now + 0.1
    local metric, source = self:ReadBossDamageMetric(target)
    if source ~= state.metricSource then
        state.metricSource, state.metric = source, metric
        state.lastDamageAt, state.lastDropAt = now, now
    elseif metric ~= nil then
        if state.metric ~= nil and metric > state.metric then
            state.lastDamageAt, state.lastDropAt = now, now
        elseif now - state.lastHitAt >= config.DamageQuietSeconds
            and now - state.lastDamageAt >= config.NoDamageSeconds
            and now - state.lastDropAt >= config.NoDamageSeconds then
            state.height = math.max(minimumHeight, state.safeMinimum, state.height - config.NoDamageDrop)
            state.lastDropAt = now
        end
        state.metric = metric
    end
    return state.height
end

 
function Core:SetBossInverted(owner, active)
    if not active then self:ResetBossAltitude(owner, true) end
    self.BossInversion = self.BossInversion or {}
    local saved = self.BossInversion[owner]
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if saved and (not active or saved.root ~= root or not humanoid or humanoid.Health <= 0) then
        self.BossInversion[owner] = nil
        if saved.root.Parent then
            saved.root.CFrame = CFrame.new(saved.root.Position) * saved.rotation
            saved.root.AssemblyAngularVelocity = Vector3.zero
        end
        if saved.humanoid.Parent then
            saved.humanoid.AutoRotate = saved.autoRotate
            saved.humanoid.PlatformStand = saved.platformStand
            if saved.humanoid.Health > 0 and not saved.platformStand then
                saved.humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
        end
        saved = nil
    end
    if not active or not root or not humanoid or humanoid.Health <= 0 then return end
    if not saved then
        saved = {root = root, humanoid = humanoid, rotation = root.CFrame.Rotation,
            autoRotate = humanoid.AutoRotate, platformStand = humanoid.PlatformStand}
        self.BossInversion[owner] = saved
    end
    humanoid.AutoRotate = false
    humanoid.PlatformStand = true
    root.CFrame = CFrame.new(root.Position) * saved.rotation * CFrame.Angles(0, 0, math.pi)
    root.AssemblyAngularVelocity = Vector3.zero
end

Core.RebirthTrainingConfig = {Rate = 300, MaxRate = 600, MaxBurst = 200, ToolInterval = 0.25, RebirthInterval = 6.25, RebirthPollInterval = 0.2, RecoveryDelay = 5}
Core.RebirthTrainingRateCaps = Core.RebirthTrainingRateCaps or {}
function Core:ObserveFarmProgress(targetPlayer)
    local character = targetPlayer.Character
    local stats = targetPlayer:FindFirstChild("leaderstats")
    local function read(names)
        for _, name in ipairs(names) do
            local obj = stats and stats:FindFirstChild(name)
            if not obj then obj = targetPlayer:FindFirstChild(name) end
            if obj then
                local value = tonumber(obj.Value)
                if value then return value end
            end
        end
    end
    local strength = read({"Strength", "Muscle"})
    local durability = read({"Durability"})
    local agility = read({"Agility", "Speed"})
    local rebirths = read({"Rebirths", "Rebirth"})
    local now = os.clock()
    local state = self.FarmRecoveryState
    if not state or state.character ~= character then
        state = {character=character, lastProgressAt=now, lastAttemptAt=now}
        self.FarmRecoveryState = state
    else
        if rebirths and state.rebirths and rebirths > state.rebirths then state.needEquip = true end
        local increased = (strength and state.strength and strength > state.strength)
            or (durability and state.durability and durability > state.durability)
            or (agility and state.agility and agility > state.agility)
        if increased then state.lastProgressAt = now end
    end
    state.strength, state.durability, state.agility, state.rebirths = strength, durability, agility, rebirths
    state.hasStats = strength ~= nil or durability ~= nil or agility ~= nil
    return state
end
function Core:BeginFarmTraining(targetPlayer)
    -- Each activation gets a full five-second observation window.
    local state = self:ObserveFarmProgress(targetPlayer)
    state.lastProgressAt, state.lastAttemptAt = os.clock(), os.clock()
end
function Core:EnsureFarmTrainingTool(targetPlayer, owner)
    local questOwns = owner == "PetSlotQuest" and self.HarvestActionBusy == true
    if (self.QuestAgilityTrainingPaused or self.QuestFarmPaused or self.BossFarmPaused) and not questOwns then return nil, false end
    local state = self:ObserveFarmProgress(targetPlayer)
    local character = targetPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return nil, false end
    local current = character:FindFirstChildWhichIsA("Tool")
    local now = os.clock()
    local delay = 5
    -- Sem ferramenta (ex.: logo após renascer) reequipa na hora; a espera de 5s fica só para "travado/montado".
    local belt = targetPlayer:FindFirstChild("treadmillInUse")
    local mountedNow = humanoid.SeatPart ~= nil or character:GetAttribute("MachineStandingMount")==true
    local currentIsPunch = current and current.Name:lower() == "punch"
    local immediate = (state.needEquip or (current == nil and not mountedNow) or currentIsPunch) and not (belt and belt.Value)
    if not state.hasStats then return current, false end
    if immediate then
        if now-state.lastAttemptAt < 0.25 then return current, false end
    elseif now-state.lastProgressAt < delay or now-state.lastAttemptAt < delay then
        return current, false
    end
    state.needEquip = false
    state.lastAttemptAt = now
    local backpack = targetPlayer:FindFirstChild("Backpack")
    local candidate = character:FindFirstChild("Weight") or (backpack and backpack:FindFirstChild("Weight"))
    if not candidate then
        for _, container in ipairs({character, backpack}) do
            if container then
                for _, tool in ipairs(container:GetChildren()) do
                    if tool:IsA("Tool") then
                        local name = tool.Name:lower()
                        if name:find("weight", 1, true) or name:find("peso", 1, true) then candidate=tool;break end
                    end
                end
            end
            if candidate then break end
        end
    end
    if not candidate or not candidate:IsA("Tool") then return current, false end
    if mountedNow then return current, false end
    local ok = pcall(function()
        if candidate.Parent ~= character then humanoid:EquipTool(candidate) end
    end)
    return candidate.Parent == character and candidate or current, ok and candidate.Parent == character
end
-- Observe each stat throughout the window, including during portal/server waits.
Core:StartWorker("Farms.ProgressObserve", function(alive)
    while alive() do
        Core:ObserveFarmProgress(player)
        task.wait(.25)
    end
end)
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
        iconLabel.TextXAlignment = Enum.TextXAlignment.Center
        iconLabel.ZIndex = tabBtn.ZIndex + 1
        local titleLabel = Instance.new("TextLabel", tabBtn)
        titleLabel.Name = "ArasakaTabTitle"
        titleLabel.BackgroundTransparency = 1
        titleLabel.Position = UDim2.fromOffset(34, 0)
        titleLabel.Size = UDim2.new(1, -37, 1, 0)
        titleLabel.Text = textoExibido or string.upper(nome)
        titleLabel.TextColor3 = Color3.fromRGB(212, 212, 212)
        titleLabel.Font = Enum.Font.GothamBold
        titleLabel.TextSize = #titleLabel.Text >= 12 and 11 or 12
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.TextTruncate = Enum.TextTruncate.None
        titleLabel.TextWrapped = true
        titleLabel.ZIndex = tabBtn.ZIndex + 1
        local tabLine = Instance.new("Frame", tabBtn)
        tabLine.Name = "ActiveLine"
        tabLine.Size = UDim2.new(0, 2, 0.65, 0)
        tabLine.Position = UDim2.new(0, 0, 0.175, 0)
        tabLine.BackgroundColor3 = Color3.fromRGB(236, 64, 88)
        tabLine.BorderSizePixel = 0
        tabLine.Visible = false
        local tabContent = Instance.new("Frame", contentArea)
        tabContent.Size = UDim2.new(1, 0, 1, 0)
        tabContent.BackgroundTransparency = 1
        tabContent.Visible = false
        abas[nome] = {btn = tabBtn, container = tabContent, line = tabLine, title = titleLabel}
        table.insert(orderedTabNames,nome)
        -- Keep settings immediately before credits, even when later tabs are registered.
        for _,lastName in ipairs({"Configurações","Créditos"})do
            local index=table.find(orderedTabNames,lastName)
            if index then table.remove(orderedTabNames,index);table.insert(orderedTabNames,lastName)end
        end
        for index,tabName in ipairs(orderedTabNames)do
            abas[tabName].btn.Position=UDim2.new(0,11,0,48+(index-1)*40)
        end
        tabBtn.MouseEnter:Connect(function()
            if not tabContent.Visible then
                TweenService:Create(tabBtn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(29, 19, 21)}):Play()
            end
        end)
        tabBtn.MouseLeave:Connect(function()
            if not tabContent.Visible then
                TweenService:Create(tabBtn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(17, 17, 17)}):Play()
            end
        end)
        tabBtn.Activated:Connect(function()
            playClickSound()
            for _, tab in pairs(abas) do
                tab.container.Visible = false
                tab.btn.BackgroundColor3 = Color3.fromRGB(17, 17, 17)
                tab.btn.TextColor3 = Color3.fromRGB(212, 212, 212)
                tab.title.TextColor3 = Color3.fromRGB(212, 212, 212)
                if tab.line then tab.line.Visible = false end
            end
            tabContent.Visible = true
            tabBtn.BackgroundColor3 = Color3.fromRGB(45, 15, 18)
            tabBtn.TextColor3 = Color3.fromRGB(245, 245, 245)
            titleLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
            tabLine.Visible = true
        end)
        return tabContent
    end
    local tabInicio = CriarAba("Início", "INICIO")
    local tabFarmForca = CriarAba("Farm Força", "FARM FORCA")
    local tabFarmRebirth = CriarAba("Farm Rebirth", "FARM REBIRTH")
    local tabFarmBoss = CriarAba("Farm Boss", "FARM BOSS")
    local tabEnchant = CriarAba("Encantamentos", "ENCANTAMENTOS")
    local tabTeleports = CriarAba("Teleportes", "TELEPORTES")
    local tabPets = CriarAba("Pets", "PETS")
    local tabNatal = CriarAba("Natal", "NATAL")
    local tabDoar = CriarAba("Doar", "DOAR")
    ;(function()
-- Integrated in the Premium window. No gifts are sent during initialization.
local DonationTransport = {}
function DonationTransport.canGift(item)
    if not item or not item:IsA("StringValue")then return false end
    -- Match the game's per-copy origin checks, not the BoolValue contents.
    -- Gifts and fortune-wheel copies remain blocked even with Value=false.
    return item:FindFirstChild("isFortune")==nil and item:FindFirstChild("isGift")==nil
end
function DonationTransport.countAll(folder,name)
    local total=0
    if folder then for _,item in ipairs(folder:GetChildren())do
        if item:IsA("StringValue")and item.Name==name then total+=1 end
    end end
    return total
end

function DonationTransport.count(folder, name)
    local count = 0
    if folder then
        for _, item in ipairs(folder:GetChildren()) do
            if item.Name == name and DonationTransport.canGift(item) then count += 1 end
        end
    end
    return count
end
function DonationTransport.find(folder, name)
    if folder then
        for _, item in ipairs(folder:GetChildren()) do
            if item.Name == name and DonationTransport.canGift(item) then return item end
        end
    end
end
function DonationTransport.validate(quantityText, intervalText, stock)
    local quantity, interval = tonumber(quantityText), tonumber(intervalText)
    local function finite(n) return n ~= nil and n == n and math.abs(n) < math.huge end
    if not finite(quantity) or quantity < 1 or quantity % 1 ~= 0 then
        return nil, "Informe uma quantidade inteira maior que zero."
    end
    if not finite(interval) or interval < 100 then
        return nil, "O intervalo mínimo é de 100 ms."
    end
    if quantity > stock then return nil, "Estoque insuficiente: " .. tostring(stock) .. " disponível(is)." end
    return {quantity = quantity, interval = interval / 1000}
end
function DonationTransport.transfer(context, target, name, isAlive)
    if context.pending then return false, "Aguarde a confirmação do envio anterior." end
    if not isAlive() or target.Parent ~= context.players then return false, "Destinatário indisponível." end
    local source = context.source()
    local destination = target:FindFirstChild("consumablesFolder")
    if not source or not destination then return false, "Inventário do destinatário indisponível." end
    local item = DonationTransport.find(source, name)
    if not item then return false, "O estoque deste item acabou." end
    local sourceBefore = DonationTransport.countAll(source, name)
    local targetBefore = DonationTransport.countAll(destination, name)
    local job = {finished = false, startedAt = context.clock()}
    context.pending = job
    context.spawn(function()
        job.ok, job.result = pcall(context.invoke, target, item)
        job.finishedAt = context.clock()
        job.finished = true
    end)
    local slowShown = false
    while isAlive() do
        local removed = item.Parent ~= source
            and DonationTransport.countAll(source, name) < sourceBefore
        local received = DonationTransport.countAll(destination, name) > targetBefore
        if job.finished then
            if removed and received then
                context.pending = nil
                return true, "Entrega confirmada nos dois inventários."
            end
            if not job.ok or job.result == false then
                context.pending = nil
                return false, "O jogo recusou o envio. Nenhum novo item foi enviado."
            end
            if context.clock() - job.finishedAt >= 8 then
                context.pending = nil
                return false, "Entrega sem confirmação completa. O lote foi interrompido."
            end
        elseif context.clock() - job.startedAt >= 8 and not slowShown then
            slowShown = true
            context.slow()
        end
        -- A pending invocation is never retried, even if slow or stopped.
        -- PARAR finishes this one operation and prevents the next gift.
        context.wait(0.05)
    end
    return false, "Envio interrompido. Verifique os inventários antes de iniciar outro lote."
end

local function MountDonationTab(parent, Core, Players, player, ReplicatedStorage, playClickSound)
    local C = {
        bg = Color3.fromRGB(9, 9, 11), panel = Color3.fromRGB(17, 17, 20),
        card = Color3.fromRGB(24, 23, 27), line = Color3.fromRGB(45, 36, 40),
        red = Color3.fromRGB(236, 64, 88), selected = Color3.fromRGB(49, 21, 28),
        white = Color3.fromRGB(244, 244, 248), gray = Color3.fromRGB(155, 150, 164),
        green = Color3.fromRGB(111, 219, 174), amber = Color3.fromRGB(237, 192, 112),
    }
    local ITEMS = {"Protein Egg", "Tropical Shake", "Spooky XP Elixir I", "Spooky XP Elixir II",
        "Spooky XP Elixir III", "Momentum Boost I", "Momentum Boost II", "Momentum Boost III"}
    local ICONS = {
        ["Protein Egg"] = "rbxassetid://16842794611",
        ["Tropical Shake"] = "rbxassetid://76488218649101",
        ["Spooky XP Elixir I"] = "rbxassetid://91212119461951",
        ["Spooky XP Elixir II"] = "rbxassetid://94214208347710",
        ["Spooky XP Elixir III"] = "rbxassetid://92653164742542",
        ["Momentum Boost I"] = "rbxassetid://95614756437428",
    }
    local mounted, busy, stopRequested = true, false, false
    local selectedPlayer, selectedItem = nil, nil
    local dirtyPlayers, dirtyItems = true, true
    local connections, playerRows, itemRows = {}, {}, {}
    local function new(class, props, owner)
        local object = Instance.new(class)
        object:SetAttribute("ArasakaDonationUI", true)
        for property, value in pairs(props or {}) do object[property] = value end
        -- Match the enchantment inventory heading in both panels.
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            object.Font = Enum.Font.GothamBold
            object.TextSize = 15
        end
        object.Parent = owner
        return object
    end
    local function connect(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(connections, connection)
        return connection
    end
    local function corner(object, radius) new("UICorner", {CornerRadius = UDim.new(0, radius or 5)}, object) end
    local function stroke(object, color) return new("UIStroke", {Color = color or C.line, Thickness = 1}, object) end
    local function label(owner, text, position, size, color, textSize)
        return new("TextLabel", {Position = position, Size = size, BackgroundTransparency = 1,
            Text = text, TextColor3 = color or C.white, TextSize = textSize or 11,
            Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd}, owner)
    end
    local function button(owner, text, position, size, color)
        local object = new("TextButton", {Position = position, Size = size, BackgroundColor3 = color or C.card,
            BorderSizePixel = 0, Text = text, TextColor3 = C.white, TextSize = 11,
            Font = Enum.Font.GothamBold, AutoButtonColor = true}, owner)
        corner(object)
        return object
    end
    local function inventory() return player:FindFirstChild("consumablesFolder") end
    local root = new("Frame", {Name = "ArasakaDonationRoot", Position = UDim2.fromOffset(12, 10),
        Size = UDim2.new(1, -24, 1, -38), BackgroundTransparency = 1}, parent)
    local columns = new("Frame", {Name = "GiftColumns", Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 1, -198), BackgroundTransparency = 1}, root)
    local recipients = new("Frame", {Name = "Recipients", Size = UDim2.new(0.34, -5, 1, 0),
        BackgroundColor3 = C.panel, BorderSizePixel = 0}, columns)
    local items = new("Frame", {Name = "Items", Position = UDim2.new(0.34, 5, 0, 0),
        Size = UDim2.new(0.66, -5, 1, 0), BackgroundColor3 = C.panel, BorderSizePixel = 0}, columns)
    corner(recipients); corner(items); stroke(recipients); stroke(items)
    local recipientCount = label(recipients, "01  DESTINATÁRIO", UDim2.fromOffset(10, 8), UDim2.new(1, -20, 0, 18), C.red, 10)
    label(items, "02  ITENS DISPONÍVEIS", UDim2.fromOffset(10, 8), UDim2.new(1, -20, 0, 18), C.red, 10)
    local function search(owner, placeholder)
        local box = new("TextBox", {Position = UDim2.fromOffset(10, 32), Size = UDim2.new(1, -20, 0, 28),
            BackgroundColor3 = C.bg, BorderSizePixel = 0, Text = "", PlaceholderText = placeholder,
            PlaceholderColor3 = C.gray, TextColor3 = C.white, Font = Enum.Font.Gotham,
            TextSize = 10, ClearTextOnFocus = false}, owner)
        corner(box)
        return box
    end
    local playerSearch, itemSearch = search(recipients, "Buscar jogador..."), search(items, "Buscar item...")
    local function list(owner)
        local scroll = new("ScrollingFrame", {Position = UDim2.fromOffset(8, 68), Size = UDim2.new(1, -16, 1, -76),
            BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
            ScrollBarImageColor3 = C.red, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y}, owner)
        new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, scroll)
        new("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 5)}, scroll)
        return scroll
    end
    local playerList, itemList = list(recipients), list(items)
    local emptyPlayers = label(playerList, "Nenhum jogador encontrado.", UDim2.new(), UDim2.new(1, -8, 0, 38), C.gray, 10)
    emptyPlayers.TextWrapped = true
    emptyPlayers.TextTruncate = Enum.TextTruncate.None
    local emptyItems = label(itemList, "Nenhum item encontrado.", UDim2.new(), UDim2.new(1, -8, 0, 32), C.gray, 10)
    local footer = new("Frame", {Name = "GiftControls", Position = UDim2.new(0, 0, 1, -188),
        Size = UDim2.new(1, 0, 0, 188), BackgroundColor3 = C.panel, BorderSizePixel = 0}, root)
    corner(footer); stroke(footer)
    local selection = label(footer, "03  CONFIGURAR ENVIO", UDim2.fromOffset(12, 7), UDim2.new(1, -24, 0, 34), C.red, 10)
    selection.TextWrapped, selection.TextTruncate = true, Enum.TextTruncate.None
    local function field(title, x, default)
        label(footer, title, UDim2.fromOffset(x, 43), UDim2.fromOffset(94, 20), C.gray, 9)
        local input = new("TextBox", {Position = UDim2.fromOffset(x, 66), Size = UDim2.fromOffset(88, 30),
            BackgroundColor3 = C.bg, BorderSizePixel = 0, Text = tostring(default), TextColor3 = C.white,
            Font = Enum.Font.GothamBold, TextSize = 12, ClearTextOnFocus = false}, footer)
        corner(input)
        return input
    end
    local quantityBox, intervalBox = field("QUANTIDADE", 12, 1), field("PAUSA (ms)", 110, 100)
    local allButton = button(footer, "MÁX.", UDim2.fromOffset(206, 66), UDim2.fromOffset(48, 30))
    local sendButton = button(footer, "DOAR ITENS  →", UDim2.new(0.5, 0, 0, 58), UDim2.new(0.5, -88, 0, 38), C.red)
    local stopButton = button(footer, "PARAR", UDim2.new(1, -78, 0, 58), UDim2.fromOffset(66, 38), C.selected)
    local progress = label(footer, "0 / 0", UDim2.fromOffset(12, 105), UDim2.new(1, -24, 0, 16), C.gray, 10)
    local rail = new("Frame", {Position = UDim2.fromOffset(12, 126), Size = UDim2.new(1, -24, 0, 4),
        BackgroundColor3 = C.card, BorderSizePixel = 0}, footer)
    corner(rail, 2)
    local fill = new("Frame", {Name = "GiftProgress", Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.red, BorderSizePixel = 0}, rail)
    corner(fill, 2)
    local status = label(footer, "Selecione um destinatário e um item para começar.", UDim2.fromOffset(12, 136), UDim2.new(1, -24, 0, 42), C.gray, 10)
    status.TextWrapped, status.TextTruncate = true, Enum.TextTruncate.None
    local function setStatus(text, color)
        if mounted then status.Text = text; status.TextColor3 = color or C.gray end
    end
    local function setProgress(done, total)
        if not mounted then return end
        local ratio = total > 0 and math.clamp(done / total, 0, 1) or 0
        fill.Size = UDim2.new(ratio, 0, 1, 0)
        progress.Text = string.format("%d / %d ITENS ENTREGUES  //  %d%%", done, total, math.floor(ratio * 100))
    end
    local function paintSelection()
        selection.Text = string.format("03  %s  //  %s", selectedPlayer and ("@" .. selectedPlayer.Name) or "SEM DESTINATÁRIO", selectedItem or "SEM ITEM")
        for target, row in pairs(playerRows) do
            row.button.BackgroundColor3 = selectedPlayer == target and C.selected or C.card
            row.outline.Color = selectedPlayer == target and C.red or C.line
        end
        for name, row in pairs(itemRows) do
            row.button.BackgroundColor3 = selectedItem == name and C.selected or C.card
            row.outline.Color = selectedItem == name and C.red or C.line
        end
    end
    local function renderPlayers()
        local online = Players:GetPlayers()
        table.sort(online, function(a, b) return a.Name:lower() < b.Name:lower() end)
        local seen, visible = {}, 0
        local filter = playerSearch.Text:lower()
        for i, target in ipairs(online) do
            if target ~= player then
                seen[target] = true
                local row = playerRows[target]
                if not row then
                    local control = button(playerList, "", UDim2.new(), UDim2.new(1, -2, 0, 60))
                    control.Name = "GiftRecipient_" .. target.UserId
                    local outline = stroke(control)
                    local avatar = new("ImageLabel", {Position = UDim2.fromOffset(5, 7), Size = UDim2.fromOffset(38, 38),
                        BackgroundColor3 = C.bg, Image = "rbxthumb://type=AvatarHeadShot&id=" .. target.UserId .. "&w=150&h=150"}, control)
                    corner(avatar, 6)
                    label(control, target.DisplayName, UDim2.fromOffset(49, 7), UDim2.new(1, -55, 0, 21), C.white, 10)
                    label(control, "@" .. target.Name, UDim2.fromOffset(49, 32), UDim2.new(1, -55, 0, 21), C.gray, 9)
                    local click = control.Activated:Connect(function()
                        if busy then return end
                        playClickSound(); selectedPlayer = target; paintSelection()
                    end)
                    row = {button = control, outline = outline, click = click}
                    playerRows[target] = row
                end
                row.button.LayoutOrder = i
                local matches = target.Name:lower():find(filter, 1, true) ~= nil or target.DisplayName:lower():find(filter, 1, true) ~= nil
                row.button.Visible = matches
                if matches then visible += 1 end
            end
        end
        for target, row in pairs(playerRows) do
            if not seen[target] then row.click:Disconnect(); row.button:Destroy(); playerRows[target] = nil end
        end
        emptyPlayers.Visible = visible == 0
        recipientCount.Text = "01  DESTINATÁRIO / " .. tostring(math.max(0, #online - 1))
        paintSelection()
    end
    local function itemImage(name)
        local item = DonationTransport.find(inventory(), name)
        if item and type(item.Value) == "string" and item.Value:find("%d") then return item.Value end
        local backpack = player:FindFirstChild("Backpack")
        local tool = backpack and backpack:FindFirstChild(name)
        if tool and tool:IsA("Tool") and tool.TextureId ~= "" then return tool.TextureId end
        return ICONS[name] or ""
    end
    local function renderItems()
        local filter, visible = itemSearch.Text:lower(), 0
        for i, name in ipairs(ITEMS) do
            local row = itemRows[name]
            if not row then
                local control = button(itemList, "", UDim2.new(), UDim2.new(1, -2, 0, 79))
                control.Name = "GiftItem_" .. tostring(i)
                control.LayoutOrder = i
                local outline = stroke(control)
                local image = new("ImageLabel", {Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(52, 52),
                    BackgroundColor3 = C.bg, ScaleType = Enum.ScaleType.Fit, Image = ""}, control)
                corner(image)
                local fallback = label(image, "✦", UDim2.new(), UDim2.fromScale(1, 1), C.red, 22)
                fallback.TextXAlignment = Enum.TextXAlignment.Center
                local title = label(control, name, UDim2.fromOffset(66, 7), UDim2.new(1, -124, 0, 38), C.white, 11)
                title.TextWrapped, title.TextTruncate = true, Enum.TextTruncate.None
                local count = label(control, "", UDim2.fromOffset(66, 52), UDim2.new(1, -76, 0, 20), C.gray, 9)
                local badge = label(control, "", UDim2.new(1, -60, 0, 11), UDim2.fromOffset(50, 22), C.gray, 10)
                badge.TextXAlignment = Enum.TextXAlignment.Right
                local click = control.Activated:Connect(function()
                    if busy then return end
                    playClickSound(); selectedItem = name; paintSelection()
                end)
                row = {button = control, outline = outline, image = image, fallback = fallback, count = count, badge = badge, click = click}
                itemRows[name] = row
            end
            local stock, image = DonationTransport.count(inventory(), name), itemImage(name)
            local blocked=DonationTransport.countAll(inventory(),name)-stock
            row.count.Text = stock > 0 and("DISPONÍVEL PARA DOAR"..(blocked>0 and(" // NÃO DOÁVEIS: "..blocked)or""))or(blocked>0 and "ITENS BLOQUEADOS // NÃO DOÁVEIS"or"SEM ESTOQUE")
            row.count.TextColor3 = stock > 0 and C.green or C.gray
            row.badge.Text = "×" .. tostring(stock)
            row.badge.TextColor3 = stock > 0 and C.white or C.gray
            if row.image.Image ~= image then row.image.Image = image end
            row.fallback.Visible = image == ""
            row.button.Visible = name:lower():find(filter, 1, true) ~= nil
            if row.button.Visible then visible += 1 end
        end
        emptyItems.Visible = visible == 0
        paintSelection()
    end
    local function setBusy(value)
        busy = value
        if not mounted then return end
        sendButton.Text = value and "ENVIANDO..." or "DOAR ITENS  →"
        sendButton.BackgroundColor3 = value and C.selected or C.red
        for _, input in ipairs({playerSearch, itemSearch, quantityBox, intervalBox}) do input.TextEditable = not value end
        allButton.Active = not value
        dirtyItems = true
    end
    local context = {
        players = Players, source = inventory, clock = os.clock, spawn = task.spawn, wait = task.wait,
        slow = function() setStatus("O jogo está demorando a responder. Aguardando o envio atual...", C.amber) end,
        invoke = function(target, item)
            local events = ReplicatedStorage:FindFirstChild("rEvents")
            local remote = events and events:FindFirstChild("giftRemote")
            if not remote or not remote:IsA("RemoteFunction") then error("giftRemote indisponível") end
            return remote:InvokeServer("giftRequest", target, item)
        end,
    }
    local function startDonation()
        if busy then return end
        if context.pending then
            if context.pending.finished then context.pending = nil
            else setStatus("Aguarde o jogo responder ao envio anterior.", C.amber); return end
        end
        local target, name = selectedPlayer, selectedItem
        if not target or target == player or target.Parent ~= Players then setStatus("Selecione um jogador online.", C.red); return end
        if not name then setStatus("Selecione o item que deseja doar.", C.red); return end
        local settings, reason = DonationTransport.validate(quantityBox.Text, intervalBox.Text, DonationTransport.count(inventory(), name))
        if not settings then setStatus(reason, C.red); return end
        stopRequested = false
        setBusy(true); setProgress(0, settings.quantity)
        local started = Core:StartWorker("UI.Donations.Send", function(isAlive)
            local done, failure = 0, nil
            local function alive() return mounted and Core:IsAlive() and isAlive() end
            local ok, err = pcall(function()
                for _ = 1, settings.quantity do
                    if not alive() or stopRequested then break end
                    if target.Parent ~= Players then failure = "O destinatário saiu da partida."; break end
                    setStatus(string.format("Enviando %d/%d: %s para @%s", done + 1, settings.quantity, name, target.Name), C.amber)
                    local delivered, message = DonationTransport.transfer(context, target, name, alive)
                    dirtyItems = true
                    if not delivered then failure = message; break end
                    done += 1
                    setProgress(done, settings.quantity)
                    if done < settings.quantity then
                        local deadline = os.clock() + settings.interval
                        while alive() and not stopRequested and os.clock() < deadline do task.wait(0.05) end
                    end
                end
            end)
            if not ok then failure = "Falha ao enviar o lote. Confira o inventário antes de continuar."; warn("[ARASAKA][DOAR]", err) end
            setBusy(false)
            if not mounted then return end
            if done == settings.quantity then setStatus(string.format("Concluído: %dx %s entregues para @%s.", done, name, target.Name), C.green)
            elseif stopRequested then setStatus(string.format("Lote parado: %d/%d entrega(s) confirmada(s).", done, settings.quantity), C.amber)
            else setStatus(failure or "Lote interrompido.", C.red) end
        end)
        if not started then setBusy(false); setStatus("O painel está encerrando. Reabra o script para doar.", C.red) end
    end
    connect(sendButton.Activated, function() playClickSound(); startDonation() end)
    connect(stopButton.Activated, function()
        playClickSound()
        if busy then stopRequested = true; setStatus("Parada solicitada. Finalizando apenas o envio atual...", C.amber)
        else setStatus("Nenhuma doação em andamento.") end
    end)
    connect(allButton.Activated, function()
        if not busy and selectedItem then quantityBox.Text = tostring(DonationTransport.count(inventory(), selectedItem)) end
    end)
    connect(playerSearch:GetPropertyChangedSignal("Text"), function() dirtyPlayers = true end)
    connect(itemSearch:GetPropertyChangedSignal("Text"), function() dirtyItems = true end)
    connect(Players.PlayerAdded, function() dirtyPlayers = true end)
    connect(Players.PlayerRemoving, function(target)
        if selectedPlayer == target then
            selectedPlayer = nil
            if busy then stopRequested = true end
            setStatus("O destinatário saiu da partida.", C.amber)
        end
        dirtyPlayers = true
    end)
    local boundInventory, inventoryConnections = nil, {}
    local itemConnections={}
    local function unwatchItem(item)
        local list=itemConnections[item]
        if list then for _,c in ipairs(list)do c:Disconnect()end;itemConnections[item]=nil end
    end
    local function clearItemWatches()
        for item in pairs(itemConnections)do unwatchItem(item)end
    end
    local function watchItem(item)
        if not item:IsA("StringValue")or itemConnections[item]then return end
        local function changed()dirtyItems=true end
        itemConnections[item]={
            item.ChildAdded:Connect(changed),item.ChildRemoved:Connect(changed),
            item:GetPropertyChangedSignal("Name"):Connect(changed),
        }
    end
    local function bindInventory()
        local folder = inventory()
        if folder == boundInventory then return end
        for _, connection in ipairs(inventoryConnections) do connection:Disconnect() end
        inventoryConnections = {};clearItemWatches()
        boundInventory = folder
        if folder then
            for _,item in ipairs(folder:GetChildren())do watchItem(item)end
            table.insert(inventoryConnections,folder.ChildAdded:Connect(function(item)watchItem(item);dirtyItems=true end))
            table.insert(inventoryConnections,folder.ChildRemoved:Connect(function(item)unwatchItem(item);dirtyItems=true end))
        end
        dirtyItems = true
    end
    local stopped = false
    local function cleanup()
        if stopped then return end
        stopped, mounted, stopRequested = true, false, true
        Core:StopWorker("UI.Donations.Refresh")
        Core:StopWorker("UI.Donations.Send")
        for _, connection in ipairs(connections) do connection:Disconnect() end
        for _, connection in ipairs(inventoryConnections) do connection:Disconnect() end
        clearItemWatches()
        for _, row in pairs(playerRows) do row.click:Disconnect() end
        for _, row in pairs(itemRows) do row.click:Disconnect() end
    end
    Core:AddCleanup("Donations", cleanup)
    connect(root.Destroying, cleanup)
    bindInventory(); renderPlayers(); renderItems(); setProgress(0, 0)
    dirtyPlayers, dirtyItems = false, false
    Core:StartWorker("UI.Donations.Refresh", function(isAlive)
        while mounted and isAlive() do
            bindInventory()
            if parent.Visible then
                if dirtyPlayers then dirtyPlayers = false; renderPlayers() end
                if dirtyItems then dirtyItems = false; renderItems() end
            end
            task.wait(0.15)
        end
    end)
    return {root = root, cleanup = cleanup}
end

        MountDonationTab(tabDoar, Core, Players, player, ReplicatedStorage, playClickSound)
    end)()
    local tabVisual = CriarAba("Visual", "VISUAL")
    UI:BuildArasakaStyles(tabVisual)
    local tabOutros = CriarAba("Configurações", "CONFIGURAÇÕES")
    local ArasakaOptionSizing = {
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
    local tabChat = CriarAba("Chat", "CHAT")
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

MountRanking(abas["Ranking"].container,Core,player,"Grátis")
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
    function Calculator:Init()
        local tab = abas["Calculadora"] and abas["Calculadora"].container
        if not tab then return end
        local scroll = Instance.new("ScrollingFrame", tab)
        scroll.Name="CalculatorScroll"
        scroll.Active=true;scroll.ScrollingEnabled=true
        scroll.ScrollingDirection=Enum.ScrollingDirection.Y
        scroll.ElasticBehavior=Enum.ElasticBehavior.Never
        scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
        scroll.ClipsDescendants=true
        scroll.Size = UDim2.new(1, -20, 1, -10)
        scroll.Position = UDim2.new(0, 10, 0, 5)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = UserInputService.TouchEnabled and 7 or 4
        scroll.ScrollBarImageColor3 = Color3.fromRGB(110, 20, 20)
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        local bottom=Instance.new("UIPadding",scroll)
        bottom.PaddingBottom=UDim.new(0,24)
        local layout = Instance.new("UIListLayout", scroll)
        layout.Padding = UDim.new(0, 7)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 24)
        end)
        local header = Instance.new("TextLabel", scroll)
        header.LayoutOrder = 1
        header.Size = UDim2.new(1, -6, 0, 42)
        header.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
        header.BorderSizePixel = 0
        header.Text = "  📊 CALCULADORA // STATUS E GANHOS DO TREINO"
        header.TextColor3 = Color3.fromRGB(244, 247, 252)
        header.Font = Enum.Font.GothamBlack
        header.TextSize = 12
        header.TextXAlignment = Enum.TextXAlignment.Left
        Instance.new("UICorner", header).CornerRadius = UDim.new(0, 4)
        local hs = Instance.new("UIStroke", header)
        hs.Color = Color3.fromRGB(55, 55, 55)
        local info = Instance.new("TextLabel", scroll)
        info.LayoutOrder = 2
        info.Size = UDim2.new(1, -6, 0, 46)
        info.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
        info.BorderSizePixel = 0
        info.Text = "AGUARDANDO PRIMEIRO GANHO"
        info.TextColor3 = Color3.fromRGB(232, 232, 232)
        info.Font = Enum.Font.GothamMedium
        info.TextSize = 13
        info.TextXAlignment = Enum.TextXAlignment.Left
        info.TextWrapped = true
        local infoPadding = Instance.new("UIPadding", info)
        infoPadding.PaddingLeft = UDim.new(0, 12)
        infoPadding.PaddingRight = UDim.new(0, 10)
        Instance.new("UICorner", info).CornerRadius = UDim.new(0, 4)
        local function rawStat(a, b)
            return Utils.ReadStat(player, a, b)
        end
        local function nice(n)
            return Utils.FormatNumber(n, 2)
        end
        local function makeCard(title, order)
            local card = Instance.new("Frame", scroll)
            card.LayoutOrder = order
            card.Size = UDim2.new(1, -6, 0, 110)
            card.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
            card.BorderSizePixel = 0
            Instance.new("UICorner", card).CornerRadius = UDim.new(0, 4)
            local stroke = Instance.new("UIStroke", card)
            stroke.Color = Color3.fromRGB(42, 42, 42)
            stroke.Thickness = 1
            local line = Instance.new("Frame", card)
            line.Size = UDim2.new(0, 3, 1, 0)
            line.BackgroundColor3 = Color3.fromRGB(190, 30, 30)
            line.BorderSizePixel = 0
            local name = Instance.new("TextLabel", card)
            name.Size = UDim2.new(1, -24, 0, 25)
            name.Position = UDim2.new(0, 14, 0, 7)
            name.BackgroundTransparency = 1
            name.Text = title
            name.TextColor3 = Color3.fromRGB(244, 247, 252)
            name.Font = Enum.Font.GothamBold
            name.TextSize = 14
            name.TextXAlignment = Enum.TextXAlignment.Left
            local values = Instance.new("TextLabel", card)
            values.Size = UDim2.new(1, -28, 0, 72)
            values.Position = UDim2.new(0, 14, 0, 31)
            values.BackgroundTransparency = 1
            values.Text = "AGUARDANDO AMOSTRA DE TREINO..."
            values.TextColor3 = Color3.fromRGB(195, 204, 218)
            values.Font = Enum.Font.GothamBold
            values.TextSize = 13
            values.TextXAlignment = Enum.TextXAlignment.Left
            values.TextWrapped = true
            values.TextYAlignment = Enum.TextYAlignment.Top
            return values
        end
        local labels = {
            Forca = makeCard("💪 FORÇA", 3),
            Dura = makeCard("🛡️ DURABILIDADE", 4),
            Agil = makeCard("⚡ AGILIDADE", 5),
            Rebirths = makeCard("🔄 RENASCIMENTOS", 6)
        }
        -- Calculadora de treino: média dos ganhos positivos pelo tempo medido.
        local samplers = {
            {read = function() return rawStat("Muscle", "Strength") end, label = labels.Forca},
            {read = function() return rawStat("Durability") end, label = labels.Dura},
            {read = function() return rawStat("Agility", "Speed") end, label = labels.Agil},
            {read = function() return rawStat("Rebirths", "Rebirth") end, label = labels.Rebirths}
        }
        local state = {enabled = true, elapsed = 0, started = false, last = os.clock(), nextAverage = 10}
        local function control(text, order)
            local button = Instance.new("TextButton", scroll)
            button.LayoutOrder = order
            button.Size = UDim2.new(1, -6, 0, 44)
            button.BackgroundColor3 = Color3.fromRGB(85, 18, 24)
            button.TextColor3 = Color3.fromRGB(245, 245, 245)
            button.Font = Enum.Font.GothamBold
            button.TextSize = 13
            button.Text = text
            Instance.new("UICorner", button).CornerRadius = UDim.new(0, 4)
            return button
        end
        local pauseButton = control("PAUSAR MEDIÇÃO", 7)
        local resetButton = control("ZERAR CÁLCULOS", 8)
        local function render()
            for _, sample in ipairs(samplers) do
                local rate = sample.rate or 0
                sample.label.Text = string.format(
                    "ATUAL %s  |  GANHO +%s\n%s/s  |  %s/min  |  %s/h\n%s/dia  |  %s/semana",
                    nice(sample.current), nice(sample.gain), nice(rate), nice(rate * 60),
                    nice(rate * 3600), nice(rate * 86400), nice(rate * 604800))
                if sample.rate == nil then
                    sample.label.Text = string.format("ATUAL %s  |  GANHO +%s\nMÉDIA: AGUARDANDO AMOSTRA DE TREINO", nice(sample.current), nice(sample.gain))
                end
            end
            info.Text = (not state.enabled and "PAUSADO" or (state.started and "MEDINDO" or "AGUARDANDO PRIMEIRO GANHO"))
                .. string.format(" // TEMPO %02dh %02dm %02ds // MÉDIA DA SESSÃO", math.floor(state.elapsed / 3600), math.floor(state.elapsed / 60) % 60, math.floor(state.elapsed) % 60)
        end
        local function reset()
            state.elapsed, state.started, state.last, state.nextAverage = 0, false, os.clock(), 10
            for _, sample in ipairs(samplers) do
                sample.current = sample.read()
                sample.previous, sample.gain, sample.rate = sample.current, 0, nil
            end
            render()
        end
        local function poll()
            local now = os.clock()
            local dt = math.max(0, now - state.last)
            state.last = now
            for _, sample in ipairs(samplers) do
                local current = sample.read()
                local delta = current - sample.previous
                sample.previous, sample.current = current, current
                if state.enabled and delta > 0 then
                    sample.gain += delta
                    state.started = true
                end
            end
            if state.enabled and state.started then
                -- Inclui o intervalo da primeira amostra para evitar divisão por zero.
                state.elapsed += dt
            end
            if state.enabled and state.elapsed >= state.nextAverage then
                for _, sample in ipairs(samplers) do
                    sample.rate = sample.gain / state.elapsed
                end
                state.nextAverage = state.elapsed + 10
            end
            if tab.Visible then render()end
        end
        reset()
        Core:TrackConnection("UI", pauseButton.Activated:Connect(function()
            poll()
            state.enabled = not state.enabled
            state.last = os.clock()
            pauseButton.Text = state.enabled and "PAUSAR MEDIÇÃO" or "CONTINUAR MEDIÇÃO"
            render()
        end))
        Core:TrackConnection("UI", resetButton.Activated:Connect(reset))
        Core:StartWorker("UI.Calculator", function(isAlive)
            while isAlive() and tab.Parent do
                local ok, err = pcall(poll)
                if not ok then info.Text = "DADOS INDISPONÍVEIS: " .. tostring(err) end
                task.wait(0.25)
            end
        end)
    end
    Core:RegisterModule("Calculator", Calculator)
    local calcOk, calcErr = Core:StartModule("Calculator")
    if not calcOk then warn("[ARASAKA][MODULE:Calculator] Falha:", calcErr) end
    Chat.Initialized = false
    Chat.Loading = false
    function Chat:Init()
        if self.Initialized or self.Loading then
            return
        end
        self.Loading = true
        Utils.PerfBegin("CHAT_LAZY_INIT")
        local ok, err = pcall(function()
            Chat:Build(tabChat, playClickSound)
        end)
        Utils.PerfEnd("CHAT_LAZY_INIT")
        self.Loading = false
        if ok then
            self.Initialized = true
             
        else
            warn("[ARASAKA][MODULE:Chat] Falha:", err)
        end
    end
    if Core then
        Core:RegisterModule("Chat", Chat)
    end
    local function EnsureChatLoaded()
        if Chat.Initialized or Chat.Loading then
            return
        end
        if Core then
            local okChat, errChat = Core:StartModule("Chat")
            if not okChat then
                warn("[ARASAKA][MODULE:Chat] Falha ao iniciar:", errChat)
            end
        else
            Chat:Init()
        end
    end
    local chatVisibilityConnection
    chatVisibilityConnection = tabChat:GetPropertyChangedSignal("Visible"):Connect(function()
        if tabChat.Visible then
            EnsureChatLoaded()
            if chatVisibilityConnection then
                chatVisibilityConnection:Disconnect()
                chatVisibilityConnection = nil
            end
        end
    end)
    if Core then
        Core:TrackConnection("ChatLoader", chatVisibilityConnection)
    end
    function Chat:Stop()
        Core:StopWorker("Chat.ConnectionGuard")
        Core:CleanupOwner("ChatLoader")
        Core:CleanupOwner("Chat")
        if self.Socket then
            pcall(function()
                if self.Socket.Close then self.Socket:Close() end
            end)
            self.Socket = nil
        end
        self.Loading = false
        self.Initialized = false
    end
    task.defer(EnsureChatLoaded)
    local introTop = Instance.new("Frame", tabInicio)
    introTop.Size = UDim2.new(1, -20, 0, 70)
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
    Ferocity = "Ferocidade", Juggernaut = "Colosso", Frenzy = "Frenesi", Endurance = "Resistência"}
PetAutoSpin.StatNames = {strength = "Força", durability = "Durabilidade", agility = "Agilidade", damage = "Dano"}
function PetAutoSpin.number(value)
    return (string.format("%.2f", value):gsub("0+$", ""):gsub("%.$", ""):gsub("%.", ","))
end
function PetAutoSpin.effects(config, result)
    local lines = {}
    if type(result) ~= "table" then return lines end
    for _, definition in ipairs(config.ENCHANTMENTS) do
        if definition.Key == result.Key then
            local value = definition.Values[result.Tier]
            if type(value) ~= "number" then return lines end
            for _, stat in ipairs(definition.Stats) do
                local effect = definition.Kind == "Multiplier"
                    and ("×" .. PetAutoSpin.number(value) .. " (+" .. PetAutoSpin.number((value - 1) * 100) .. "%)")
                    or ("+" .. PetAutoSpin.number(value) .. "%")
                table.insert(lines, {stat = stat, text = (PetAutoSpin.StatNames[stat] or stat) .. " " .. effect})
            end
            return lines
        end
    end
    return lines
end
function PetAutoSpin.matches(result, key, targetTier)
    return type(result) == "table" and result.Key == key
        and type(result.Tier) == "number" and result.Tier % 1 == 0 and result.Tier >= 1 and result.Tier <= 4
        and result.Tier == targetTier
end
function PetAutoSpin.matchesAny(result, targets)
    for _, target in ipairs(targets) do
        if PetAutoSpin.matches(result, target.Key, target.Tier) then return true end
    end
    return false
end
function PetAutoSpin.run(ctx, pet, key, alive, targetTier)
    local attempts, rejects = 0, 0
    local targets = type(key)=="table" and key or {{Key=key,Tier=targetTier}}
    if #targets==0 then return false,"Selecione pelo menos uma passiva e nível.",attempts end
    for _,target in ipairs(targets) do
        if type(target)~="table" or type(target.Key)~="string" or not PetAutoSpin.PassiveNames[target.Key]
            or type(target.Tier)~="number" or target.Tier%1~=0 or target.Tier<1 or target.Tier>4 then
            return false,"Selecione o nível desejado da passiva.",attempts
        end
    end
    if ctx.pending then return false, "Aguarde o giro anterior terminar.", attempts end
    while alive() do
        if not ctx.owned(pet) then return false, "O pet saiu do seu inventário.", attempts end
        if PetAutoSpin.matchesAny(ctx.read(pet), targets) then return true, "Passiva desejada encontrada!", attempts end
        for _,target in ipairs(targets) do
            if not ctx.eligible(pet,target.Key) then return false,"Esta passiva não é compatível com o pet.",attempts end
        end
        local job = {done = false, pet = pet, key = key, tier = targetTier}
        ctx.pending = job
        ctx.spawn(function()
            job.ok, job.response = pcall(ctx.invoke, pet)
            job.done = true
        end)
        local deadline = ctx.clock() + 12
        while not job.done and alive() and ctx.clock() < deadline do ctx.wait(0.05) end
        if not job.done then
            -- Keep the lock: a timeout cannot cancel a server request.
            return false, alive() and "O jogo não respondeu. Aguarde antes de iniciar novamente." or "Auto Spin parado. O giro já enviado ainda pode terminar.", attempts
        end
        ctx.pending = nil
        if not job.ok or type(job.response) ~= "table" or type(job.response.Ok) ~= "boolean" then
            return false, "Resposta do giro não reconhecida. Auto Spin interrompido.", attempts
        end
        local response = job.response
        ctx.state(response.State)
        if response.Ok then
            attempts += 1
            rejects = 0
            local result = response.Result
            ctx.update(attempts, result)
            -- A successful server result is authoritative even before attributes
            -- replicate. Stop before any subsequent request can overwrite it.
            if PetAutoSpin.matchesAny(result, targets) or PetAutoSpin.matchesAny(ctx.read(pet), targets) then
                return true, "Passiva desejada encontrada!", attempts
            end
            if not alive() then return false, "Auto Spin parado.", attempts end
            if type(result) ~= "table" or type(result.Key) ~= "string" or type(result.Tier) ~= "number" then
                return false, "Giro sem resultado confirmado. Auto Spin interrompido.", attempts
            end
        else
            local reason = response.Reason
            if reason ~= "cooldown" and reason ~= "rateLimited" and reason ~= "busy" then
                return false, ctx.reason(reason), attempts
            end
            rejects += 1
            if rejects >= 5 then return false, "O jogo continua ocupado. Tente novamente em instantes.", attempts end
        end
        local retry = tonumber(response.RetryAfter) or 0
        if retry ~= retry or retry == math.huge or retry < 0 then retry = 1 end
        local untilAt = ctx.clock() + math.max(ctx.cooldown, retry) + 0.1
        while alive() and ctx.clock() < untilAt do
            if PetAutoSpin.matchesAny(ctx.read(pet), targets) then return true, "Passiva desejada encontrada!", attempts end
            ctx.wait(0.05)
        end
    end
    return false, "Auto Spin parado.", attempts
end

local function MountPetAutoSpin(questScroll, Core, player, ReplicatedStorage, targetGui, playClickSound)
    local config, api
    local loaded, loadError = pcall(function()
        config = require(ReplicatedStorage.shared.config.PetEnchantConfig)
    end)
    -- Use the supplied module's read-only rules locally. Calling exported
    -- Instance helpers from an executor can inherit incompatible capabilities.
    api = {}
    function api.IsOwnedPet(owner, pet)
        if typeof(pet) ~= "Instance" or not pet:IsA("StringValue") then return false end
        local rarity = pet.Parent
        local folder = rarity and rarity.Parent
        return folder ~= nil and folder.Name == "petsFolder" and folder.Parent == owner
    end
    function api.GetDefinition(key)
        for _, definition in ipairs(config.ENCHANTMENTS) do if definition.Key == key then return definition end end
    end
    function api.Read(pet)
        local key, tier = pet:GetAttribute(config.ENCHANT_ATTRIBUTE), pet:GetAttribute(config.TIER_ATTRIBUTE)
        if type(key) == "string" and api.GetDefinition(key) and type(tier) == "number"
            and tier % 1 == 0 and tier >= 1 and tier <= #config.TIERS then return {Key = key, Tier = tier} end
    end
    function api.IsEligible(pet, definition)
        local perks = pet:FindFirstChild("perksFolder")
        if perks then
            for _, name in ipairs(definition.Stats) do
                local stat = perks:FindFirstChild(name)
                if stat and (stat:IsA("IntValue") or stat:IsA("NumberValue")) and stat.Value > 0 then return true end
            end
        end
        return false
    end
    function api.DescribeName(result)
        local tier = config.TIERS[result.Tier]
        return (PetAutoSpin.PassiveNames[result.Key] or tostring(result.Key)) .. " · Nível " .. (tier and tier.Numeral or tostring(result.Tier))
    end
    function api.DescribeStats(definition)
        local labels = {}
        for _, name in ipairs(definition.Stats) do table.insert(labels, PetAutoSpin.StatNames[name] or name) end
        return table.concat(labels, " e ")
    end
    function api.GetTierColor(tier) return config.TIERS[tier] and config.TIERS[tier].Color or Color3.new(1, 1, 1) end
    local statIcons = {strength = "rbxassetid://3552034095", durability = "rbxassetid://3851027485",
        agility = "rbxassetid://3206589902", damage = "rbxassetid://3649607608"}
    -- Resolve the same image catalog used by the game's enchantment UI.
    pcall(function()
        local priceTypes = ReplicatedStorage.shared.catalogs.priceTypes
        for stat in pairs(statIcons) do
            local entry = priceTypes:FindFirstChild(config.STAT_LABELS[stat])
            local image = entry and entry:FindFirstChild("image")
            if image and (image:IsA("ImageLabel") or image:IsA("ImageButton")) and image.Image ~= "" then statIcons[stat] = image.Image end
        end
    end)
    local C = {red = Color3.fromRGB(180,30,30), white = Color3.fromRGB(245,245,245),
        gray = Color3.fromRGB(180,180,180), bg = Color3.fromRGB(10,10,10),
        card = Color3.fromRGB(14,14,14), selected = Color3.fromRGB(45,15,18),
        green = Color3.fromRGB(40,160,40), line = Color3.fromRGB(42,42,42)}
    local mounted, busy, stopRequested = true, false, false
    local selectedPet, selectedKey, selectedTier, popup = nil, nil, nil, nil
    local selectedTargets = {}
    local function targetList()
        local list={}
        for key,tiers in pairs(selectedTargets) do
            for tier,enabled in pairs(tiers) do if enabled then table.insert(list,{Key=key,Tier=tier}) end end
        end
        table.sort(list,function(a,b)return a.Key==b.Key and a.Tier<b.Tier or a.Key<b.Key end)
        return list
    end
    local connections, popupConnections = {}, {}
    local ids, nextId = setmetatable({}, {__mode = "k"}), 0
    local lastResult, spinBalance, refreshPopup, clearGrid = nil, nil, nil, nil
    local function mk(class, props, parent)
        local object = Instance.new(class)
        object:SetAttribute("ArasakaPetSpinUI", true)
        for name, value in pairs(props or {}) do object[name] = value end
        -- Match the enchantment inventory heading in both panels.
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            object.Font = Enum.Font.GothamBold
            object.TextSize = 15
        end
        object.Parent = parent
        return object
    end
    local function corner(object, radius) mk("UICorner", {CornerRadius = UDim.new(0, radius or 6)}, object) end
    local function connect(signal, fn, temporary)
        local c = signal:Connect(fn)
        table.insert(temporary and popupConnections or connections, c)
        return c
    end
    local function text(parent, value, pos, size, color, fontSize)
        return mk("TextLabel", {Position = pos, Size = size, BackgroundTransparency = 1,
            Text = value, TextColor3 = color or C.white, Font = Enum.Font.GothamMedium,
            TextSize = fontSize or 11, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd}, parent)
    end
    local function button(parent, value, pos, size, color)
        local b = mk("TextButton", {Position = pos, Size = size, Text = value,
            BackgroundColor3 = color or C.card, TextColor3 = C.white, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 11}, parent)
        corner(b)
        return b
    end
    local function statIcon(parent, stat, x, y, size)
        return mk("ImageLabel", {Name = "PassivaIcon_" .. stat, Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(size or 14, size or 14), BackgroundTransparency = 1,
            Image = statIcons[stat] or "", ScaleType = Enum.ScaleType.Fit}, parent)
    end
    local function owned(pet) return loaded and pet ~= nil and api.IsOwnedPet(player, pet) end
    local function read(pet) return owned(pet) and api.Read(pet) or nil end
    local function describe(result)
        if not result then return "Sem passiva" end
        local ok, name = pcall(api.DescribeName, result)
        return ok and name or "Sem passiva"
    end
    local function eligible(pet, key)
        if not owned(pet) then return false end
        local definition = api.GetDefinition(key)
        return definition ~= nil and api.IsEligible(pet, definition)
    end
    local card = mk("Frame", {Name = "ArasakaPetAutoSpin", LayoutOrder = 0,
        Size = UDim2.new(1, -6, 0, 128), BackgroundTransparency = 1, BorderSizePixel = 0}, questScroll)
    corner(card)
    -- Neutral section header matches Auto Quest below.
    local sectionTitle=text(card,"📖 AUTO SPIN // PASSIVAS DOS PETS",UDim2.fromOffset(0,8),UDim2.new(1,-6,0,21),Color3.fromRGB(244,247,252),14)
    sectionTitle.TextSize=14
    local summary = text(card, "Escolha o pet e as passivas no inventário.", UDim2.fromOffset(12, 33), UDim2.new(1, -24, 0, 19), C.gray, 10)
    local open = button(card, "ABRIR INVENTÁRIO DE ENCANTAMENTO", UDim2.fromOffset(12, 65), UDim2.new(1, -24, 0, 34), C.selected)
    summary.Font,summary.TextSize=Enum.Font.Gotham,14
    summary.Position,summary.Size=UDim2.fromOffset(0,33),UDim2.new(1,-6,0,36)
    summary.TextWrapped=true
    open.Position,open.Size=UDim2.fromOffset(0,79),UDim2.new(1,-6,0,38)
    open.BackgroundColor3,open.TextSize=Color3.fromRGB(31,41,55),14
    local function status(message, success)
        if not mounted then return end
        summary.Text = message
        summary.TextColor3 = success and C.green or C.gray
        if refreshPopup then refreshPopup() end
    end
    if not loaded then
        status("Encantamento indisponível nesta versão do jogo.")
        warn("[ARASAKA][PET SPIN]", loadError)
        return function() mounted = false end
    end
    local messages = {
        noSpins = "Seus giros acabaram. Auto Spin parado.", tooFar = "Aproxime-se da máquina de encantamento.",
        notOwned = "O pet não está mais no seu inventário.", tradeLocked = "O pet está preso em uma troca.",
        noStats = "O pet não tem atributos compatíveis.", hidden = "Este pet ainda não pode ser encantado.",
        disabled = "O encantamento está desativado no jogo.", notReady = "Seus dados ainda estão carregando.",
        empty = "Selecione um pet.", invalidRequest = "O jogo recusou o pedido de giro.",
    }
    local ctx = {owned = owned, read = read, eligible = eligible, cooldown = math.max(1, tonumber(config.SPIN_COOLDOWN) or 1),
        spawn = task.spawn, clock = os.clock, wait = task.wait,
        reason = function(reason) return messages[reason] or ("Giro recusado pelo jogo: " .. tostring(reason)) end,
        invoke = function(pet)
            local events = ReplicatedStorage:FindFirstChild("rEvents")
            local remote = events and events:FindFirstChild(config.REMOTE_NAME)
            if not remote or not remote:IsA("RemoteFunction") then error("petEnchantRemote indisponível") end
            return remote:InvokeServer("spin", pet)
        end,
        state = function(state)
            if type(state) == "table" and type(state.Spins) == "number" then spinBalance = state.Spins end
        end,
        update = function(attempts, result)
            lastResult = result
            status(string.format("Giro %d // %s", attempts, describe(result)))
        end,
    }
    local function stop()
        stopRequested = true
        if busy then status("Parando após o giro que já foi enviado...") end
    end
    local function start()
        if busy then return end
        if ctx.pending then
            if not ctx.pending.done then status("Aguarde a resposta do giro anterior."); return end
            local job = ctx.pending
            ctx.pending = nil
            -- Check the late result before permitting another request.
            if job.pet == selectedPet and job.ok and type(job.response) == "table" and job.response.Ok then
                lastResult = job.response.Result
                if PetAutoSpin.matchesAny(lastResult, targetList()) then status("Passiva desejada encontrada!", true); return end
            end
        end
        local pet, targets = selectedPet, targetList()
        if not owned(pet) then status("Selecione uma cópia do pet no inventário."); return end
        if #targets==0 then status("Marque uma ou mais passivas e níveis."); return end
        for _,target in ipairs(targets) do
            if not eligible(pet,target.Key) then status("Selecione passivas compatíveis com este pet."); return end
        end
        if PetAutoSpin.matchesAny(read(pet),targets) then status("Este pet já tem uma das passivas escolhidas.",true); return end
        busy, stopRequested, lastResult = true, false, nil
        status("Auto Spin iniciado // " .. pet.Name .. " // ALVOS SELECIONADOS: " .. #targets)
        local started = Core:StartWorker("Enchantments.PetAutoSpin", function(isAlive)
            local ok, success, message = pcall(PetAutoSpin.run, ctx, pet, targets, function()
                return mounted and busy and not stopRequested and isAlive() and Core:IsAlive()
            end)
            busy = false
            if not ok then status("Erro ao girar. Auto Spin interrompido."); warn("[ARASAKA][PET SPIN]", success)
            else status(message, success) end
        end)
        if not started then busy = false; status("Não foi possível iniciar o Auto Spin.") end
    end
    local function closePopup()
        stop()
        refreshPopup = nil
        if clearGrid then clearGrid(); clearGrid = nil end
        for _, c in ipairs(popupConnections) do c:Disconnect() end
        popupConnections = {}
        if popup then popup:Destroy(); popup = nil end
    end
    local function openInventory()
        if popup then return end
        popup = mk("ScreenGui", {AutoLocalize=false,Name = "ArasakaEnchantInventory", ResetOnSpawn = false,
            IgnoreGuiInset = true, DisplayOrder = 8500, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, targetGui)
        local shade = button(popup, "", UDim2.new(), UDim2.fromScale(1, 1), Color3.new(0, 0, 0))
        shade.BackgroundTransparency = 0.3
        local panel = mk("Frame", {Name = "EnchantInventoryPanel", AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(800, 600), BackgroundColor3 = C.bg, BorderSizePixel = 0}, popup)
        corner(panel); mk("UIStroke", {Color = C.red}, panel)
        local scale = mk("UIScale", {}, panel)
        local function resize()
            local camera = workspace.CurrentCamera
            if camera then scale.Scale = math.max(0.25, math.min(1, (camera.ViewportSize.X - 24) / 800, (camera.ViewportSize.Y - 24) / 600)) end
        end
        resize()
        if workspace.CurrentCamera then connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), resize, true) end
        mk("ImageLabel", {Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(34, 34), BackgroundTransparency = 1,
            Image = "rbxassetid://132397224962668", ScaleType = Enum.ScaleType.Fit}, panel)
        text(panel, "ARASAKA // INVENTÁRIO DE ENCANTAMENTO", UDim2.fromOffset(58, 9), UDim2.fromOffset(660, 22), C.white, 15).Font = Enum.Font.GothamBold
        text(panel, "Escolha o pet e marque as passivas e níveis aceitos.", UDim2.fromOffset(58, 33), UDim2.fromOffset(690, 22), C.gray, 15)
        local close = button(panel, "×", UDim2.new(1, -44, 0, 12), UDim2.fromOffset(30, 30), C.selected)
        connect(close.Activated, closePopup, true)
        local search = mk("TextBox", {Name = "PetSearch", Position = UDim2.fromOffset(12, 65), Size = UDim2.fromOffset(494, 30),
            BackgroundColor3 = C.card, TextColor3 = C.white, PlaceholderColor3 = C.gray, PlaceholderText = "Buscar pet...",
            Text = "", ClearTextOnFocus = false, Font = Enum.Font.Gotham, TextSize = 11, BorderSizePixel = 0}, panel)
        corner(search)
        local grid = mk("ScrollingFrame", {Name = "EnchantPetsGrid", Position = UDim2.fromOffset(12, 105),
            Size = UDim2.fromOffset(494, 433), BackgroundTransparency = 1, BorderSizePixel = 0,
            Active = true, ScrollingEnabled = true, ScrollingDirection = Enum.ScrollingDirection.Y,
            ElasticBehavior = Enum.ElasticBehavior.Never,
            ScrollBarThickness = UserInputService.TouchEnabled and 7 or 4, ScrollBarImageColor3 = C.red,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, panel)
        mk("UIGridLayout", {CellSize = UDim2.fromOffset(238, 173), CellPadding = UDim2.fromOffset(7, 7), SortOrder = Enum.SortOrder.LayoutOrder}, grid)
        local pageText = text(panel, "", UDim2.fromOffset(14, 554), UDim2.fromOffset(340, 25), C.gray, 10)
        local back = button(panel, "<", UDim2.fromOffset(405, 550), UDim2.fromOffset(44, 29))
        local nextButton = button(panel, ">", UDim2.fromOffset(462, 550), UDim2.fromOffset(44, 29))
        local detail = mk("Frame", {Position = UDim2.fromOffset(518, 65), Size = UDim2.fromOffset(270, 523), BackgroundColor3 = C.card, BorderSizePixel = 0}, panel)
        corner(detail)
        local petLabel = text(detail, "NENHUM PET SELECIONADO", UDim2.fromOffset(12, 10), UDim2.new(1, -24, 0, 22), C.white, 12)
        petLabel.Font = Enum.Font.GothamBold
        local currentLabel = text(detail, "", UDim2.fromOffset(12, 36), UDim2.new(1, -24, 0, 36), C.gray, 15)
        currentLabel.TextWrapped, currentLabel.TextTruncate = true, Enum.TextTruncate.None
        local detailEffects = {}
        for i = 1, 2 do
            detailEffects[i] = {icon = statIcon(detail, "strength", 12, 75 + (i - 1) * 20, 14),
                label = text(detail, "", UDim2.fromOffset(32, 74 + (i - 1) * 20), UDim2.new(1, -44, 0, 21), C.green, 10)}
            detailEffects[i].icon.Visible = false
        end
        text(detail, "PASSIVA E NÍVEL", UDim2.fromOffset(12, 116), UDim2.new(1, -24, 0, 40), C.red, 9)
        local tree = mk("ScrollingFrame", {Name = "PastasDePassivas", Position = UDim2.fromOffset(10, 151),
            Size = UDim2.new(1, -20, 0, 243), BackgroundTransparency = 1, BorderSizePixel = 0,
            Active = true, ScrollingEnabled = true, ElasticBehavior = Enum.ElasticBehavior.Never,
            ScrollBarThickness = UserInputService.TouchEnabled and 7 or 3, ScrollBarImageColor3 = C.red, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y}, detail)
        mk("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, tree)
        mk("UIPadding", {PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 6)}, tree)
        local folders, expandedKey = {}, selectedKey
        local paintFolders
        for i, definition in ipairs(config.ENCHANTMENTS) do
            local key = definition.Key
            local folder = mk("Frame", {Name = "Pasta_" .. key, LayoutOrder = i,
                Size = UDim2.new(1, -2, 0, 32), BackgroundTransparency = 1}, tree)
            local header = button(folder, "", UDim2.new(), UDim2.new(1, 0, 0, 32))
            local arrow = text(header, "▸", UDim2.fromOffset(6, 5), UDim2.fromOffset(14, 20), C.red, 13)
            for j, stat in ipairs(definition.Stats) do statIcon(header, stat, 23 + (j - 1) * 18, 8, 16) end
            local title = text(header, key == "Ferocity" and "Dano / Ferocidade" or (PetAutoSpin.PassiveNames[key] or key),
                UDim2.fromOffset(64, 5), UDim2.new(1, -70, 0, 24), C.white, 15)
            local levels = mk("Frame", {Name = "Niveis", Position = UDim2.fromOffset(8, 38),
                Size = UDim2.new(1, -8, 0, 280), BackgroundTransparency = 1, Visible = false}, folder)
            local tierRows = {}
            for tier, tierConfig in ipairs(config.TIERS) do
                local desiredTier = tier
                local row = button(levels, "", UDim2.fromOffset(0, (tier - 1) * 70), UDim2.new(1, 0, 0, 66), C.bg)
                row.Name = "EscolherNivel_" .. tostring(tier)
                local levelName = text(row, (PetAutoSpin.PassiveNames[key] or key) .. " " .. tierConfig.Numeral,
                    UDim2.fromOffset(8, 3), UDim2.new(1, -16, 0, 23), tierConfig.Color, 10)
                levelName.Name="PassiveTierTitle"
                local effects = PetAutoSpin.effects(config, {Key = key, Tier = tier})
                for effectIndex, effect in ipairs(effects) do
                    local y = 27 + (effectIndex - 1) * 19
                    statIcon(row, effect.stat, 7, y, 16)
                    text(row, effect.text, UDim2.fromOffset(29, y - 2), UDim2.new(1, -36, 0, 21), C.green, 15)
                end
                tierRows[tier] = row
                connect(row.Activated, function()
                    if busy or not eligible(selectedPet, key) then return end
                    playClickSound()
                    selectedKey, selectedTier = key, desiredTier
                    selectedTargets[key]=selectedTargets[key] or {}
                    selectedTargets[key][desiredTier]=not selectedTargets[key][desiredTier]
                    status("ALVOS SELECIONADOS: " .. #targetList() .. " // para ao obter qualquer um")
                end, true)
            end
            folders[key] = {root = folder, header = header, arrow = arrow, title = title, levels = levels, rows = tierRows}
            connect(header.Activated, function()
                playClickSound()
                if expandedKey == key then expandedKey = nil else expandedKey = key end
                paintFolders()
                if expandedKey then
                    task.defer(function()
                        if folder.Parent and tree.Parent then
                            tree.CanvasPosition = Vector2.new(0, math.max(0, folder.AbsolutePosition.Y - tree.AbsolutePosition.Y + tree.CanvasPosition.Y - 2))
                        end
                    end)
                end
            end, true)
        end
        paintFolders = function()
            for key, folder in pairs(folders) do
                local expanded, allowed = expandedKey == key, eligible(selectedPet, key)
                folder.levels.Visible = expanded
                folder.root.Size = UDim2.new(1, -2, 0, expanded and 318 or 32)
                folder.arrow.Text = expanded and "▾" or "▸"
                local selectedCount=0
                for _,enabled in pairs(selectedTargets[key] or {}) do if enabled then selectedCount+=1 end end
                folder.header.BackgroundColor3 = selectedCount>0 and C.selected or C.bg
                folder.title.Text=(key=="Ferocity" and "Dano / Ferocidade" or PetAutoSpin.PassiveNames[key] or key)..(selectedCount>0 and (" ["..selectedCount.."]") or "")
                folder.title.TextColor3 = allowed and C.white or C.gray
                for tier, row in pairs(folder.rows) do
                    local checked=selectedTargets[key] and selectedTargets[key][tier]
                    row.BackgroundColor3 = checked and C.selected or C.bg
                    local title=row:FindFirstChild("PassiveTierTitle")
                    if title then title.Text=(checked and "☑ " or "☐ ")..(PetAutoSpin.PassiveNames[key] or key).." "..config.TIERS[tier].Numeral end
                    row.AutoButtonColor = allowed and not busy
                end
            end
        end
        paintFolders()
        local resultLabel = text(detail, summary.Text, UDim2.fromOffset(12, 401), UDim2.new(1, -24, 0, 44), C.gray, 10)
        resultLabel.TextWrapped, resultLabel.TextTruncate = true, Enum.TextTruncate.None
        local spinLabel = text(detail, "", UDim2.fromOffset(12, 450), UDim2.new(1, -24, 0, 19), C.gray, 10)
        local auto = button(detail, "AUTO SPIN: OFF", UDim2.fromOffset(12, 477), UDim2.new(1, -96, 0, 36), C.red)
        local halt = button(detail, "PARAR", UDim2.new(1, -79, 0, 477), UDim2.fromOffset(67, 36), C.selected)
        connect(auto.Activated, function() playClickSound(); if busy then stop() else start() end end, true)
        connect(halt.Activated, stop, true)
        local page, renderedCards, gridConnections = 1, {}, {}
        clearGrid = function()
            for _, c in ipairs(gridConnections) do c:Disconnect() end
            gridConnections = {}
        end
        local rankColors = {Basic = Color3.fromRGB(60, 65, 72), Advanced = Color3.fromRGB(52, 117, 89),
            Rare = Color3.fromRGB(55, 105, 170), Epic = Color3.fromRGB(118, 66, 174),
            Unique = Color3.fromRGB(178, 116, 47)}
        local function refreshDetails()
            petLabel.Text = owned(selectedPet) and selectedPet.Name or "NENHUM PET SELECIONADO"
            local selectedId = selectedPet and ids[selectedPet]
            currentLabel.Text = (selectedId and ("Cópia #" .. selectedId .. " // ") or "") .. describe(lastResult or read(selectedPet))
            local effects = PetAutoSpin.effects(config, lastResult or read(selectedPet))
            for i, pair in ipairs(detailEffects) do
                local effect = effects[i]
                pair.icon.Visible = effect ~= nil
                pair.label.Text = effect and effect.text or ""
                if effect then pair.icon.Image = statIcons[effect.stat] or "" end
            end
            resultLabel.Text, resultLabel.TextColor3 = summary.Text, summary.TextColor3
            spinLabel.Text = spinBalance ~= nil and ("GIROS RESTANTES: " .. spinBalance) or "Usa os giros do jogo."
            auto.Text = busy and "AUTO SPIN: ON" or "AUTO SPIN: OFF"
            auto.BackgroundColor3 = busy and C.green or C.red
            paintFolders()
            for pet, pair in pairs(renderedCards) do
                pair[1].Color = pet == selectedPet and C.red or pair[2]
            end
        end
        local function render()
            for _, c in ipairs(gridConnections) do c:Disconnect() end
            gridConnections, renderedCards = {}, {}
            for _, child in ipairs(grid:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
            local entries, folder = {}, player:FindFirstChild("petsFolder")
            if folder then
                for _, rarity in ipairs(folder:GetChildren()) do
                    for _, pet in ipairs(rarity:GetChildren()) do
                        if owned(pet) and pet.Name:lower():find(search.Text:lower(), 1, true) then
                            if not ids[pet] then nextId += 1; ids[pet] = nextId end
                            table.insert(entries, pet)
                        end
                    end
                end
            end
            table.sort(entries, function(a, b) if a.Name == b.Name then return ids[a] < ids[b] end return a.Name:lower() < b.Name:lower() end)
            local pages = math.max(1, math.ceil(#entries / 18))
            page = math.clamp(page, 1, pages)
            for i = (page - 1) * 18 + 1, math.min(page * 18, #entries) do
                local pet = entries[i]
                local b = button(grid, "", UDim2.new(), UDim2.new())
                b.LayoutOrder = i
                local color = rankColors[pet.Parent.Name] or C.line
                local outline = mk("UIStroke", {Color = color, Thickness = 1.5}, b)
                renderedCards[pet] = {outline, color}
                mk("ImageLabel", {Position = UDim2.new(0.5, -30, 0, 3), Size = UDim2.fromOffset(60, 58),
                    BackgroundTransparency = 1, Image = pet.Value, ScaleType = Enum.ScaleType.Fit}, b)
                text(b, "#" .. ids[pet], UDim2.fromOffset(5, 4), UDim2.fromOffset(55, 21), C.gray, 9)
                local level = pet:FindFirstChild("level")
                local lv = text(b, "Nv. " .. tostring(level and level.Value or 1), UDim2.new(1, -65, 0, 4), UDim2.fromOffset(60, 21), C.gray, 9)
                lv.TextXAlignment = Enum.TextXAlignment.Right
                local name = text(b, pet.Name, UDim2.fromOffset(5, 63), UDim2.new(1, -10, 0, 32), C.white, 10)
                name.TextWrapped, name.TextTruncate = true, Enum.TextTruncate.None
                local result = read(pet)
                text(b, describe(result), UDim2.fromOffset(5, 96), UDim2.new(1, -10, 0, 22), result and api.GetTierColor(result.Tier) or C.gray, 9)
                for index, effect in ipairs(PetAutoSpin.effects(config, result)) do
                    local y = 122 + (index - 1) * 23
                    statIcon(b, effect.stat, 5, y, 18)
                    text(b, effect.text, UDim2.fromOffset(29, y - 1), UDim2.new(1, -34, 0, 22), C.green, 9)
                end
                table.insert(gridConnections, b.Activated:Connect(function()
                    if busy or not owned(pet) then return end
                    playClickSound(); selectedPet = pet; lastResult = nil
                    for key in pairs(selectedTargets) do if not eligible(pet,key) then selectedTargets[key]=nil end end
                    if selectedKey and not eligible(pet, selectedKey) then selectedKey, selectedTier = nil, nil end
                    status("Pet selecionado: " .. pet.Name .. " // cópia #" .. ids[pet])
                end))
            end
            pageText.Text = string.format("%d PETS // PÁGINA %d/%d", #entries, page, pages)
            refreshDetails()
        end
        refreshPopup = refreshDetails
        connect(search:GetPropertyChangedSignal("Text"), function() page = 1; render() end, true)
        connect(back.Activated, function() page -= 1; grid.CanvasPosition = Vector2.zero; render() end, true)
        connect(nextButton.Activated, function() page += 1; grid.CanvasPosition = Vector2.zero; render() end, true)
        connect(popup.Destroying, function()
            for _, c in ipairs(gridConnections) do c:Disconnect() end
        end, true)
        local folder = player:FindFirstChild("petsFolder")
        if folder then
            connect(folder.DescendantAdded, function(obj) if obj:IsA("StringValue") and owned(obj) then render() end end, true)
            connect(folder.DescendantRemoving, function(obj)
                if obj == selectedPet then stop(); selectedPet = nil; lastResult = nil end
                if obj:IsA("StringValue") then task.defer(function() if popup then render() end end) end
            end, true)
        end
        render()
    end
    connect(open.Activated, function() playClickSound(); openInventory() end)
    local function cleanup()
        mounted, stopRequested = false, true
        Core:StopWorker("Enchantments.PetAutoSpin")
        closePopup()
        for _, c in ipairs(connections) do c:Disconnect() end
    end
    Core:AddCleanup("PetAutoSpin", cleanup)
    connect(card.Destroying, cleanup)
    return cleanup
end

            Enchantments.StopPetAutoSpin = MountPetAutoSpin(questScroll, Core, player, ReplicatedStorage, targetGui, playClickSound)
        end)()
        local title = Instance.new("TextLabel", questScroll)
        title.LayoutOrder = 1
        title.Size = UDim2.new(1, -6, 0, 34)
        title.BackgroundTransparency = 1
        title.Text = "📖 AUTO QUEST // ENCHANTAMENTOS"
        title.TextColor3 = Color3.fromRGB(244, 247, 252)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 14
        title.TextXAlignment = Enum.TextXAlignment.Left
        local status = Instance.new("TextLabel", questScroll)
        status.LayoutOrder = 2
        status.Size = UDim2.new(1, -6, 0, 76)
        status.BackgroundColor3 = Color3.fromRGB(20, 27, 39)
        status.BorderSizePixel = 0
        status.Text = "Status: aguardando ativação"
        status.TextWrapped = true
        status.TextColor3 = Color3.fromRGB(170, 170, 170)
        status.Font = Enum.Font.Gotham
        status.TextSize = 15
        status.TextXAlignment = Enum.TextXAlignment.Left
        Instance.new("UICorner", status).CornerRadius = UDim.new(0, 3)
        local statusPadding=Instance.new("UIPadding",status)
        statusPadding.PaddingLeft=UDim.new(0,10);statusPadding.PaddingRight=UDim.new(0,10)
        statusPadding.PaddingTop=UDim.new(0,8);statusPadding.PaddingBottom=UDim.new(0,8)
        local btnAutoQuest = Instance.new("TextButton", questScroll)
        btnAutoQuest.LayoutOrder = 3
        btnAutoQuest.Size = UDim2.new(1, -6, 0, 38)
        btnAutoQuest.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
        btnAutoQuest.BorderSizePixel = 0
        btnAutoQuest.Text = "AUTO QUEST: OFF 🔴"
        btnAutoQuest.TextColor3 = Color3.fromRGB(255, 255, 255)
        btnAutoQuest.Font = Enum.Font.GothamBold
        btnAutoQuest.TextSize = 12
        Instance.new("UICorner", btnAutoQuest).CornerRadius = UDim.new(0, 3)
        local questNames = {
            "Arcane Slayer", "Mystic Evolution", "Charmed Brawler",
            "Spellbound Reps", "Rune Agility", "Rune Durability",
        }
        local questSelection = Enchantments.QuestSelection or {}
        Enchantments.QuestSelection = questSelection
        for _, name in ipairs(questNames) do
            if questSelection[name] == nil then questSelection[name] = true end
        end
        local function isQuestSelected(quest)
            return quest ~= nil and questSelection[quest.Name] == true
        end
        local selectButton = Instance.new("TextButton", questScroll)
        selectButton.Name = "ConfigureEnchantQuests"
        selectButton.LayoutOrder = 4
        selectButton.Size = UDim2.new(1, -6, 0, 34)
        selectButton.BackgroundColor3 = Color3.fromRGB(33, 44, 59)
        selectButton.TextColor3 = Color3.fromRGB(240, 240, 240)
        selectButton.Font = Enum.Font.GothamBold
        selectButton.TextSize = 11
        Instance.new("UICorner", selectButton).CornerRadius = UDim.new(0, 3)
        local selectPanel = Instance.new("Frame", questScroll)
        selectPanel.Name = "EnchantQuestSelection"
        selectPanel.LayoutOrder = 5
        selectPanel.Size = UDim2.new(1, -6, 0, 260)
        selectPanel.BackgroundTransparency = 1
        selectPanel.Visible = false
        local selectLayout = Instance.new("UIListLayout", selectPanel)
        selectLayout.Padding = UDim.new(0, 4)
        selectLayout.SortOrder = Enum.SortOrder.LayoutOrder
        local rows = {}
        local function paintSelection()
            local count = 0
            for _, name in ipairs(questNames) do
                local enabled = questSelection[name] == true
                if enabled then count += 1 end
                local row = rows[name]
                if row then
                    row.Text = (enabled and "[✓] FAZER  //  " or "[×] IGNORAR  //  ") .. name
                    row.BackgroundColor3 = enabled and Color3.fromRGB(28, 85, 28) or Color3.fromRGB(35, 18, 18)
                end
            end
            selectButton.Text = string.format("CONFIGURAR QUESTS // %d/%d SELECIONADAS", count, #questNames)
        end
        local function selectionRow(text, order)
            local button = Instance.new("TextButton", selectPanel)
            button.LayoutOrder = order
            button.Size = UDim2.new(1, 0, 0, 29)
            button.BorderSizePixel = 0
            button.BackgroundColor3 = Color3.fromRGB(33, 44, 59)
            button.TextColor3 = Color3.fromRGB(240, 240, 240)
            button.Font = Enum.Font.GothamBold
            button.TextSize = 10
            button.Text = text
            Instance.new("UICorner", button).CornerRadius = UDim.new(0, 3)
            return button
        end
        for i, name in ipairs(questNames) do
            local questName = name
            local row = selectionRow(name, i)
            rows[questName] = row
            row.Activated:Connect(function()
                playClickSound()
                questSelection[questName] = not questSelection[questName]
                paintSelection()
            end)
        end
        selectionRow("MARCAR TODAS", 7).Activated:Connect(function()
            for _, name in ipairs(questNames) do questSelection[name] = true end
            paintSelection()
        end)
        selectionRow("DESMARCAR TODAS", 8).Activated:Connect(function()
            for _, name in ipairs(questNames) do questSelection[name] = false end
            paintSelection()
        end)
        selectButton.Activated:Connect(function()
            playClickSound()
            selectPanel.Visible = not selectPanel.Visible
        end)
        paintSelection()
        local AUTO = false
        local runToken = 0
        local blockedQuest = nil
        local sessionOwnsFarm = false
        local questBossTeamInUse=false
        local questReleaseBusy = false
        local questReturnPending=false
        local MACHINE_POWER = Vector3.new(-52, 38, 14)
        local MACHINE_AGILITY = Vector3.new(45, 5, 1935)
        local BLUE_BIRDIE = "Blue Birdie"
        local questMachineTeleported = false
        local function jumpForQuest()
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not hum or not root or hum.Health <= 0 then return false end
            pcall(function()
                hum.Sit = false
                hum.Jump = true
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end)
            pcall(function()
                local v = root.AssemblyLinearVelocity
                root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, 28), v.Z)
            end)
            task.wait(0.18)
            return true
        end
        local rEvents = ReplicatedStorage:WaitForChild("rEvents")
        local questsEvent = rEvents:WaitForChild("questsEvent")
        local brawlEvent = rEvents:FindFirstChild("brawlEvent")
        local evolveEvent = rEvents:FindFirstChild("petEvolveEvent")
        local sellPetEvent = rEvents:FindFirstChild("sellPetEvent")
        local petShopRemote = rEvents:FindFirstChild("cPetShopRemote")
            or ReplicatedStorage:FindFirstChild("cPetShopRemote")
        local questWorkDeadline = math.huge
        local QUEST_MAX_SECONDS = 35
        local QUEST_RETRY_COOLDOWN = 8
        local questRetryAfter = 0
        local function setStatus(text)
            status.Text = "Status: " .. tostring(text)
             
        end
        local function getQuestFolder()
            local quests = player:FindFirstChild("Quests")
            return quests and quests:FindFirstChild("Enchant Quests")
        end
        local function getActiveQuest()
            local folder = getQuestFolder()
            if not folder then return nil end
            for _, quest in ipairs(folder:GetChildren()) do
                if quest:IsA("Folder") and quest:FindFirstChild("originalQuest") and isQuestSelected(quest) then
                    return quest
                end
            end
            return nil
        end
        local function getRequirements(quest)
            local out = {}
            local folder = quest and quest:FindFirstChild("requirements")
            if not folder then return out end
            for _, req in ipairs(folder:GetChildren()) do
                if req:IsA("IntValue") or req:IsA("NumberValue") then
                    table.insert(out, {
                        object = req,
                        name = req.Name,
                        goal = tonumber(req.Value) or 0,
                        progress = req:FindFirstChild("progress"),
                    })
                end
            end
            return out
        end
        local function isComplete(quest)
            local reqs = getRequirements(quest)
            if #reqs == 0 then return false end
            for _, req in ipairs(reqs) do
                if not req.progress
                    or not (req.progress:IsA("IntValue") or req.progress:IsA("NumberValue"))
                    or req.progress.Value < req.goal then
                    return false
                end
            end
            return true
        end
        local function getCharacter()
            local char = player.Character or player.CharacterAdded:Wait()
            return char,
                char:FindFirstChildOfClass("Humanoid"),
                char:FindFirstChild("HumanoidRootPart")
        end
        local function equipTool(name)
            local char, hum = getCharacter()
            if not hum then return nil end
            local backpack = player:FindFirstChild("Backpack")
            local tool = char:FindFirstChild(name) or (backpack and backpack:FindFirstChild(name))
            if not tool then
                for _, parent in ipairs({char, backpack}) do
                    if parent then
                        for _, obj in ipairs(parent:GetChildren()) do
                            if obj:IsA("Tool") and string.find(string.lower(obj.Name), string.lower(name), 1, true) then
                                tool = obj
                                break
                            end
                        end
                    end
                    if tool then break end
                end
            end
            if tool and tool:IsA("Tool") and tool.Parent ~= char then
                pcall(function() hum:EquipTool(tool) end)
                task.wait()
            end
            return tool
        end
        local function questMuscleEvent()
            return player:FindFirstChild("muscleEvent")
                or (player.Character and player.Character:FindFirstChild("muscleEvent"))
                or rEvents:FindFirstChild("muscleEvent")
        end
        local function promptPosition(prompt)
            if not prompt or not prompt.Parent then return nil end
            local parent = prompt.Parent
            if parent:IsA("Attachment") then
                local bp = parent.Parent
                return bp and bp:IsA("BasePart") and bp.Position or nil
            end
            return parent:IsA("BasePart") and parent.Position or nil
        end
        local function nearestPrompt(position, radius)
            local bestPrompt, bestDist = nil, math.huge
            radius = radius or 28
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") then
                    local pos = promptPosition(obj)
                    if pos then
                        local dist = (pos - position).Magnitude
                        if dist <= radius and dist < bestDist then
                            bestPrompt, bestDist = obj, dist
                        end
                    end
                end
            end
            return bestPrompt
        end
        local function pressE(inputKey)
            inputKey=inputKey or Enum.KeyCode.E
            local ok, vim = pcall(function()
                return game:GetService("VirtualInputManager")
            end)
            if not ok or not vim then return false end
            local pressed=pcall(function()
                vim:SendKeyEvent(true, inputKey, false, game)
                task.wait(0.08)
            end)
            local released=pcall(function()vim:SendKeyEvent(false,inputKey,false,game)end)
            return pressed and released
        end
        local function ensureQuestSizeOne(quest,token,label)
            local function active()
                return Core:IsAlive()and AUTO and token==runToken and quest and quest.Parent
                    and isQuestSelected(quest)and not isComplete(quest)and not BossPriorityNow()
            end
            if not active()then return false end
            local _,hum=getCharacter()
            local scale=hum and hum:FindFirstChild("BodyHeightScale")
            if not scale then setStatus("Tamanho do personagem indisponível");return false end
            if scale.Value<=1.001 then return true end
            setStatus((label or "Quest").." // reduzindo tamanho para 1")
            local remote=rEvents:FindFirstChild("changeSpeedSizeRemote")
            if not remote then return false end
            local ok=pcall(function()remote:InvokeServer("changeSize",1)end)
            if not ok then return false end
            local deadline=os.clock()+3
            while active()and scale.Parent and scale.Value>1.001 and os.clock()<deadline do task.wait(.1)end
            return active()and scale.Parent~=nil and scale.Value<=1.001
        end

        local function activateMachine(position, moveForwardOnce, token, quest)
            local function questStillActive()
                return AUTO and token == runToken and isQuestSelected(quest) and not BossPriorityNow()
            end
            if not questStillActive() then return false end
            local _, hum, root = getCharacter()
            if not root or not hum or hum.Health <= 0 or not questStillActive() then return false end
            if not ensureQuestSizeOne(quest,token,"Agilidade / esteira")then return false end
            local originalRotation = root.CFrame.Rotation
            root.CFrame = CFrame.new(position + Vector3.new(0, 2.5, 0)) * originalRotation
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            if moveForwardOnce then
                task.wait(0.15)
                if not questStillActive() then return false end
                local startCFrame = root.CFrame
                for step = 1, 5 do
                    if not questStillActive() then return false end
                    root.CFrame = startCFrame + startCFrame.LookVector * (step / 5)
                    task.wait(0.035)
                end
            end
            task.wait(0.65)
            if not questStillActive() then return false end
            if not questStillActive() then return false end
            -- The treadmill now requires the A interaction; success is confirmed below.
            if not pressE(Enum.KeyCode.A) then return false end
            local untilAt=os.clock()+3
            while questStillActive() and os.clock()<untilAt do
                local char,humanoid=getCharacter()
                local belt=player:FindFirstChild("treadmillInUse")
                if char and humanoid and ((belt and belt.Value~=nil) or humanoid.SeatPart~=nil or char:GetAttribute("MachineStandingMount")==true) then return true end
                task.wait(.1)
            end
            return false
        end
        local POWER_STATION_ROOT=CFrame.new(-80.86891174316406,3.865781307220459,1890.7939453125,0.4020770490169525,7.988172967543506e-8,0.9156058430671692,-1.2011638794717783e-8,1,-8.196990819442363e-8,-0.9156058430671692,2.196029136314337e-8,0.4020770490169525)
        local POWER_STATION_CAMERA=CFrame.new(-75.5653076171875,10.869890213012696,1895.244140625,0.6427869200706482,-0.47671616077423098,0.5996388792991638,0,0.7827723622322083,0.6223082542419434,-0.7660450339317322,-0.4000115990638733,0.5031558275222778)
        local POWER_STATION_FOCUS=CFrame.new(-80.86891174316406,5.365781307220459,1890.7939453125)
        local function activatePowerStation(quest,token)
            local function active()
                return Core:IsAlive()and AUTO and token==runToken and quest.Parent
                    and isQuestSelected(quest)and not isComplete(quest)and not BossPriorityNow()
            end
            if not active()then return false end
            local char,hum,root=getCharacter()
            if not char or not hum or not root or hum.Health<=0 then return false end
            local function mounted()
                return hum.SeatPart~=nil or char:GetAttribute("MachineStandingMount")==true
                    or char:GetAttribute("MachineScaleFrozen")==true
            end
            if mounted()then
                jumpForQuest()
                local finish=os.clock()+2.5
                while active()and mounted()and os.clock()<finish do task.wait(.1)end
                if not active()or mounted()then return false end
            end
            if not ensureQuestSizeOne(quest,token,"Durabilidade / reps")then return false end
            if not active()then return false end
            root.CFrame=POWER_STATION_ROOT
            root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
            local camera=workspace.CurrentCamera
            if not camera then return false end
            local previous={Type=camera.CameraType,CFrame=camera.CFrame,Focus=camera.Focus,FOV=camera.FieldOfView}
            local pinConnection
            local function releaseCamera()
                if pinConnection then pinConnection:Disconnect();pinConnection=nil end
                if camera.Parent then
                    camera.CameraType=previous.Type;camera.FieldOfView=previous.FOV
                    camera.CFrame=previous.CFrame;camera.Focus=previous.Focus
                end
            end
            local ok,result=pcall(function()
                local function pin()
                    if not active()or not camera.Parent then return end
                    camera.CameraType=Enum.CameraType.Scriptable
                    camera.CFrame=POWER_STATION_CAMERA;camera.Focus=POWER_STATION_FOCUS;camera.FieldOfView=70
                end
                pin();pinConnection=RunService.RenderStepped:Connect(pin)
                -- Let the normal machine input cooldown settle before pressing E.
                local readyAt=os.clock()+4
                while active()and os.clock()<readyAt do task.wait(.1)end
                for _=1,2 do
                    if not active()then return false end
                    if mounted()then return true end
                    if(root.Position-POWER_STATION_ROOT.Position).Magnitude>8 then return false end
                    setStatus("Durabilidade / reps // câmera posicionada // pegando máquina")
                    if not pressE()then return false end
                    local finish=os.clock()+2.5
                    while active()and not mounted()and os.clock()<finish do task.wait(.1)end
                    if mounted()then return true end
                end
                return false
            end)
            releaseCamera()
            if not ok then warn("[ARASAKA][QUEST MACHINE]",result);return false end
            return result==true
        end

        local function sendReps(amount)
            local event = questMuscleEvent()
            if not event then return false end
            for _ = 1, (amount or 4) do
                pcall(function()
                    event:FireServer("rep")
                end)
            end
            return true
        end
        local function trainingSupportsQuest(quest)
            local keys=quest.Name=="Rune Agility"and{"Agility"}
                or(quest.Name=="Rune Durability"and{"Durability"}or{"Strength","Durability"})
            if quest.Name=="Spellbound Reps"then
                local char,hum=getCharacter()
                if not char or not hum or not(hum.SeatPart or char:GetAttribute("MachineStandingMount")==true
                    or char:GetAttribute("MachineScaleFrozen")==true)then return false end
            end
            return Core:TrainingGainsRecent(keys,8)
        end
        local agilityEmptyHandsConnection
        local function stopAgilityEmptyHands()
            if agilityEmptyHandsConnection then agilityEmptyHandsConnection:Disconnect();agilityEmptyHandsConnection=nil end
        end
        local function unequipAgilityTools()
            local char=player.Character
            local hum=char and char:FindFirstChildOfClass("Humanoid")
            if not char or not hum or hum.Health<=0 then return false end
            if char:FindFirstChildOfClass("Tool")then hum:UnequipTools()end
            return char:FindFirstChildOfClass("Tool")==nil
        end
        local function startAgilityEmptyHands(quest,token)
            stopAgilityEmptyHands()
            if not unequipAgilityTools()then return false end
            agilityEmptyHandsConnection=RunService.Heartbeat:Connect(function()
                if not Core:IsAlive()or not AUTO or token~=runToken or not quest.Parent
                    or not isQuestSelected(quest)or isComplete(quest)or BossPriorityNow()then
                    stopAgilityEmptyHands();return
                end
                unequipAgilityTools()
            end)
            Core:TrackConnection("Enchantments.AgilityEmptyHands",agilityEmptyHandsConnection)
            return true
        end
        local function farmMachine(quest, token, position, label)
            setStatus("sem progresso // pulando e indo para " .. label)
            jumpForQuest()
            task.wait(2)
            if not AUTO or token ~= runToken or not quest.Parent
                or not isQuestSelected(quest) or isComplete(quest) or BossPriorityNow() then return end
            if label=="AGILIDADE"and not startAgilityEmptyHands(quest,token)then
                setStatus("Agilidade // não foi possível desequipar as ferramentas");return false
            end
            questMachineTeleported = true
            (function()
                if label=="AGILIDADE"then return activateMachine(position,true,token,quest)end
                return activatePowerStation(quest,token)
            end)()
            local reqs = getRequirements(quest)
            local last = {}
            for _, req in ipairs(reqs) do
                last[req.object] = req.progress and req.progress.Value or 0
            end
            local lastGain = os.clock()
            while AUTO and token == runToken and quest.Parent and isQuestSelected(quest) and not isComplete(quest)
                and not BossPriorityNow() do
                if label=="AGILIDADE"then unequipAgilityTools()else sendReps(4)end
                local gained = false
                for _, req in ipairs(reqs) do
                    if req.progress then
                        local now = req.progress.Value
                        if now ~= last[req.object] then
                            last[req.object] = now
                            gained = true
                            setStatus(string.format(
                                "%s // %s: %s/%s",
                                label,
                                req.name,
                                tostring(now),
                                tostring(req.goal)
                            ))
                        end
                    end
                end
                if gained then
                    lastGain = os.clock()
                elseif os.clock() - lastGain >= (label=="AGILIDADE"and 15 or 5) then
                    setStatus("progresso parou // pulando e reposicionando")
                    jumpForQuest()
                    task.wait(2)
                    if not AUTO or token ~= runToken or not quest.Parent
                        or not isQuestSelected(quest) or isComplete(quest) or BossPriorityNow() then break end
                    (function()
                if label=="AGILIDADE"then return activateMachine(position,true,token,quest)end
                return activatePowerStation(quest,token)
            end)()
                    lastGain = os.clock()
                end
                RunService.Heartbeat:Wait()
            end
        end
        local function questProgressingNow(quest, token, seconds)
            seconds = seconds or 5
            local reqs = getRequirements(quest)
            local before = {}
            for _, req in ipairs(reqs) do
                if req.progress then
                    before[req.object] = req.progress.Value
                end
            end
            setStatus("verificando progresso atual por " .. tostring(seconds) .. "s")
            local deadline = os.clock() + seconds
            while AUTO and token == runToken and quest.Parent and isQuestSelected(quest)
                and not BossPriorityNow() and not isComplete(quest) and os.clock() < deadline do
                for _, req in ipairs(reqs) do
                    if req.progress then
                        local initial = before[req.object]
                        if initial ~= nil and req.progress.Value > initial then
                            setStatus("progresso já detectado // mantendo player no local atual")
                            return true
                        end
                    end
                end
                task.wait(0.20)
            end
            return quest.Name=="Rune Agility"and trainingSupportsQuest(quest)or false
        end
        local function monitorMachineQuestInPlace(quest, token, label)
            local reqs = getRequirements(quest)
            local last = {}
            for _, req in ipairs(reqs) do
                last[req.object] = req.progress and req.progress.Value or 0
            end
            local lastGain=os.clock()
            while AUTO and token == runToken and quest.Parent and isQuestSelected(quest) and not isComplete(quest)
                and not BossPriorityNow() do
                for _, req in ipairs(reqs) do
                    if req.progress then
                        local now = req.progress.Value
                        if now ~= last[req.object] then
                            lastGain=os.clock()
                            last[req.object] = now
                            setStatus(string.format(
                                "%s // mantendo local // %s: %s/%s",
                                label,
                                req.name,
                                tostring(now),
                                tostring(req.goal)
                            ))
                        end
                    end
                end
                if os.clock()-lastGain>=(quest.Name=="Rune Agility"and 15 or 5)then return false end
                task.wait(0.25)
            end
        end
        local function getBossPart()
            local read = Farms.ReadNormalBossTarget
            if not read then error("Detector de boss ainda indisponível") end
            local _, boss = read()
            if not boss then return nil end
            if boss:IsA("BasePart") then return boss, boss end
            return boss.PrimaryPart or boss:FindFirstChild("HumanoidRootPart")
                or boss:FindFirstChild("Head") or boss:FindFirstChildWhichIsA("BasePart"), boss
        end
        -- Never interrupt the strength farm for a boss that has not been
        -- continuously available. This check does not move, jump or equip.
        local function bossConfirmedBeforeLeavingWeight(quest, token)
            local firstPart, firstBoss = getBossPart()
            if not firstPart or not firstBoss then return false end
            local deadline = os.clock() + 2
            while os.clock() < deadline do
                if not AUTO or token ~= runToken or not quest.Parent
                    or not isQuestSelected(quest) or isComplete(quest) or BossPriorityNow() then
                    return false
                end
                local part, boss = getBossPart()
                if not part or boss ~= firstBoss then return false end
                task.wait(0.2)
            end
            local part, boss = getBossPart()
            return part ~= nil and boss == firstBoss
        end
        local questNoclipConn = nil
        local function setQuestNoclip(on)
            if on then
                if questNoclipConn then return end
                questNoclipConn = RunService.Stepped:Connect(function()
                    if not AUTO then return end
                    local char = player.Character
                    if char then
                        for _, obj in ipairs(char:GetDescendants()) do
                            if obj:IsA("BasePart") then
                                obj.CanCollide = false
                            end
                        end
                    end
                end)
            elseif questNoclipConn then
                questNoclipConn:Disconnect()
                questNoclipConn = nil
            end
        end
        local function prepareQuestBossTeam(quest,token)
            if not QuestBossDamageTeam or not getBossPart() then return false end
            if questBossTeamInUse and QuestBossDamageTeam.Ready then return true end
            -- Retentar a preparação com o mesmo snapshot. A versão antiga
            -- devolvia false indefinidamente após uma primeira tentativa parcial.
            if not questBossTeamInUse and QuestBossDamageTeam.Snapshot then return false end
            questBossTeamInUse=true
            local ok,result=pcall(QuestBossDamageTeam.Prepare,function()
                return not Core:IsAlive()or not AUTO or token~=runToken or not quest.Parent
                    or not isQuestSelected(quest)or isComplete(quest)or BossPriorityNow()or not getBossPart()
            end,{Force=true,UnequipBeforeJump=true})
            if not ok then warn("[ARASAKA][QUEST BOSS TEAM]",result)end
            return ok and result==true
        end
        local function restoreQuestBossTeam()
            if not questBossTeamInUse then return true end
            if not QuestBossDamageTeam then return false end
            local restored=QuestBossDamageTeam.Restore(function()return not Core:IsAlive()end)
            if restored then questBossTeamInUse=false end
            return restored
        end
        local function farmBoss(quest, token)
            setStatus("Arcane Slayer // aguardando boss")
            local event = questMuscleEvent()
            local bossWeightReleased = false
            local questBossUseLeftHand = true
            local prepareFailedSince = nil
            while AUTO and token == runToken and quest.Parent and isQuestSelected(quest) and not isComplete(quest)
                and not BossPriorityNow() and os.clock() < questWorkDeadline do
                local boss, bossObject = getBossPart()
                local _, hum, root = getCharacter()
                if boss and root and hum and hum.Health > 0 then
                    if not prepareQuestBossTeam(quest,token) then
                        prepareFailedSince = prepareFailedSince or os.clock()
                        setStatus("Arcane Slayer // aguardando confirmação dos pets de dano")
                        if os.clock() - prepareFailedSince >= 12 then
                            warn("[ARASAKA][QUEST BOSS] Preparação não confirmada em 12s; liberando farm.",
                                "Ready=", QuestBossDamageTeam and QuestBossDamageTeam.Ready,
                                "Snapshot=", QuestBossDamageTeam and QuestBossDamageTeam.Snapshot ~= nil)
                            break
                        end
                        -- Não restaurar time nem peso por falha transitória.
                        task.wait(0.5)
                        continue
                    end
                    prepareFailedSince = nil
                    boss,bossObject=getBossPart()
                    if not boss then break end

                    if not bossWeightReleased then
                        setStatus("Arcane Slayer // pulando para soltar o peso // aguardando 2s")
                        jumpForQuest()
                        task.wait(2)
                        if not AUTO or token ~= runToken or not quest.Parent
                            or not isQuestSelected(quest) or isComplete(quest) or BossPriorityNow()
                            or os.clock() >= questWorkDeadline then
                            break
                        end
                        bossWeightReleased = true
                        boss, bossObject = getBossPart()
                        _, hum, root = getCharacter()
                        if not boss or not root or not hum or hum.Health <= 0 then
                            setQuestNoclip(false)
                            task.wait(0.25)
                            continue
                        end
                    end
                    setQuestNoclip(true)
                    local altitude = Core:UpdateBossAltitude("EnchantQuest", hum, bossObject, 45)
                    root.CFrame = CFrame.new(boss.Position + Vector3.new(0, altitude, 0))
                    Core:SetBossInverted("EnchantQuest", true)
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                    local punch = equipPunch()
                    if punch then pcall(function() punch:Activate() end) end
                    event = event or questMuscleEvent()
                    if event then
                        local hand = questBossUseLeftHand and "leftHand" or "rightHand"
                        pcall(function()
                            event:FireServer("punch", hand)
                        end)
                        questBossUseLeftHand = not questBossUseLeftHand
                    end
                    queueBossWeight(function()
                        return AUTO and token == runToken and isQuestSelected(quest)
                            and quest.Parent ~= nil and not isComplete(quest)
                            and not BossPriorityNow() and getBossPart() ~= nil
                            and os.clock() < questWorkDeadline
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
            setSellStatus("escolha pelo menos um pet ou uma aura antes de ativar.")
            return
        end
        sellActive = not sellActive
        paintAutoSell()
        if not sellActive then
            Core:StopWorker("UI.AutoSellPets")
            setSellStatus("parado. Pedidos enviados nesta sessão: " .. sentPetsTotal .. " pets e " .. sentAurasTotal .. " auras.")
            return
        end
        local started, workerErr = Core:StartWorker("UI.AutoSellPets", function(isAlive)
            while isAlive() and sellActive do
                if selectedCount(sellPetNames) + selectedCount(sellAuraNames) == 0 then
                    setSellStatus("selecione pets e/ou auras para vender.")
                else
                    local sentPets, sentAuras, petsTotal, aurasTotal, ready, message = sellBatch()
                    if not ready then
                        setSellStatus(message)
                    elseif petsTotal + aurasTotal == 0 then
                        setSellStatus(string.format(
                            "aguardando pets/auras selecionados reaparecerem. Pedidos enviados: %d pets e %d auras.",
                            sentPetsTotal, sentAurasTotal
                        ))
                    else
                        setSellStatus(string.format(
                            "vendendo // pets: %d pedidos, %d restantes // auras: %d pedidos, %d restantes // enviados: %d pets, %d auras.",
                            sentPets, petsTotal - sentPets, sentAuras, aurasTotal - sentAuras, sentPetsTotal, sentAurasTotal
                        ))
                    end
                end
                task.wait(1)
            end
        end)
        if not started then
            sellActive = false
            paintAutoSell()
            setSellStatus("falha ao iniciar auto-venda: " .. tostring(workerErr))
            warn("[ARASAKA][PETS][AUTOSELL] Falha ao iniciar:", workerErr)
        end
    end)
    paintAutoSell()

        Utils.PerfEnd("PETS_UI")
    end
    Core:RegisterModule("Pets", Pets)
    local petsOk, petsErr = Core:StartModule("Pets")
    if not petsOk then warn("[ARASAKA][MODULE:Pets] Falha:", petsErr) end
    function Visual:Init()
        Utils.PerfBegin("VISUAL_UI")
    local rtxActive, vibeActive, antiLagActive, terrorActive, fotorealistaActive, blackScreenActive = false, false, false, false, false, false
    local defaultLighting = {
        Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness,
        FogEnd = Lighting.FogEnd, FogColor = Lighting.FogColor, ClockTime = Lighting.ClockTime, GlobalShadows = Lighting.GlobalShadows,
        GeographicLatitude = Lighting.GeographicLatitude, ShadowSoftness = Lighting.ShadowSoftness
    }
    local function CriarBotaoVisual(parent, texto, posY)
        local index=math.floor((posY-10)/35)+1
        local descriptions={
            {"Modo RTX", "Realca a iluminacao com brilho, raios de sol e desfoque.", Color3.fromRGB(243,211,132)},
            {"Vibe ambiente + meteoros", "Noite em tons roxos com meteoros animados no cenario.", Color3.fromRGB(191,159,255)},
            {"Modo anti-lag", "Remove texturas e sombras. Reentre no jogo para recuperar as texturas.", Color3.fromRGB(127,219,187)},
            {"Modo terror", "Atmosfera escura, tons vermelhos e audio de terror.", Color3.fromRGB(244,117,133)},
            {"Fotorrealista ultra", "Ajusta luz, sombras e efeitos para uma cena mais detalhada.", Color3.fromRGB(155,199,244)},
            {"Modo tela preta", "Cobre o jogo com fundo preto e mantem o painel acessivel.", Color3.fromRGB(187,197,215)},
        }
        local info=descriptions[index]
        local btn=Instance.new("TextButton",parent)
        btn.Size=UDim2.new(1,0,0,74)
        btn.Position=UDim2.fromOffset(0,54+(index-1)*78)
        btn.BackgroundTransparency=1
        btn.BorderSizePixel=0
        btn.AutoButtonColor=false
        btn.Text=texto..": OFF 🔴"
        btn.TextTransparency=1
        local surface=Instance.new("Frame",btn)
        surface.Name="VisualCardSurface"
        surface.Size=UDim2.fromScale(1,1)
        surface.BorderSizePixel=0
        surface.BackgroundColor3=Color3.fromRGB(16,16,16)
        Instance.new("UICorner",surface).CornerRadius=UDim.new(0,8)
        local stroke=Instance.new("UIStroke",surface)
        stroke.Color=Color3.fromRGB(55,45,46)
        local accent=Instance.new("Frame",surface)
        accent.Size=UDim2.new(0,3,1,-20);accent.Position=UDim2.fromOffset(0,10)
        accent.BorderSizePixel=0;accent.BackgroundColor3=info[3]
        local name=Instance.new("TextLabel",surface)
        name.BackgroundTransparency=1;name.Position=UDim2.fromOffset(14,9);name.Size=UDim2.new(1,-125,0,24)
        name.Text=info[1];name.TextColor3=info[3];name.Font=Enum.Font.GothamBold;name.TextSize=15;name.TextXAlignment=Enum.TextXAlignment.Left
        local description=Instance.new("TextLabel",surface)
        description.BackgroundTransparency=1;description.Position=UDim2.fromOffset(14,31);description.Size=UDim2.new(1,-125,0,38)
        description.Text=info[2];description.TextColor3=Color3.fromRGB(220,220,220);description.Font=Enum.Font.GothamMedium;description.TextSize=13
        description.TextXAlignment=Enum.TextXAlignment.Left;description.TextWrapped=true
        local state=Instance.new("TextLabel",surface)
        state.Name="VisualCardState"
        state.BackgroundTransparency=1;state.Size=UDim2.fromOffset(86,24);state.Position=UDim2.new(1,-100,.5,-12)
        state.Font=Enum.Font.GothamBold;state.TextSize=13;state.TextXAlignment=Enum.TextXAlignment.Right
        local function updateCard()
            local enabled=btn.Text:find("%f[%a]ON%f[%A]")~=nil
            surface.BackgroundColor3=enabled and Color3.fromRGB(39,21,24) or Color3.fromRGB(16,16,16)
            stroke.Color=enabled and info[3] or Color3.fromRGB(55,45,46)
            state.Text=enabled and "LIGADO" or "DESLIGADO"
            state.TextColor3=enabled and Color3.fromRGB(99,216,178) or Color3.fromRGB(230,230,230)
        end
        Core:TrackConnection("UI",btn:GetPropertyChangedSignal("Text"):Connect(updateCard))
        updateCard()
        return btn
    end
    local btnRTX = CriarBotaoVisual(UI.VisualControlsContainer or tabVisual, "MODO RTX 🌟", 10)
    local btnVibe = CriarBotaoVisual(UI.VisualControlsContainer or tabVisual, "VIBE AMBIENTE + METEORES 🌌", 45)
    local btnAntiLag = CriarBotaoVisual(UI.VisualControlsContainer or tabVisual, "MODO ANTI-LAG ⚡", 80)
    local btnTerror = CriarBotaoVisual(UI.VisualControlsContainer or tabVisual, "MODO TERROR 🩸", 115)
    local btnFotorealista = CriarBotaoVisual(UI.VisualControlsContainer or tabVisual, "MODO FOTORREALISTA ULTRA 📸", 150)
    local btnBlackScreen = CriarBotaoVisual(UI.VisualControlsContainer or tabVisual, "MODO TELA PRETA 🖤", 185)
    btnRTX.Activated:Connect(function()
        playClickSound()
        rtxActive = not rtxActive
        btnRTX.Text = "MODO RTX: " .. (rtxActive and "ON 🟢" or "OFF 🔴")
        btnRTX.BackgroundColor3 = rtxActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if rtxActive then
            Lighting.GlobalShadows = true; Lighting.ShadowSoftness = 0.2
            Lighting.Brightness = 3; Lighting.ClockTime = 14; Lighting.GeographicLatitude = 41.5
            Lighting.Ambient = Color3.fromRGB(150, 150, 150); Lighting.OutdoorAmbient = Color3.fromRGB(120, 120, 120)
            local sunRays = Lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect", Lighting)
            sunRays.Intensity = 0.25; sunRays.Spread = 1
            local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect", Lighting)
            bloom.Intensity = 1.2; bloom.Size = 24; bloom.Threshold = 0.8
            local blur = Lighting:FindFirstChildOfClass("BlurEffect") or Instance.new("BlurEffect", Lighting)
            blur.Size = 4
        else
            Lighting.GlobalShadows = defaultLighting.GlobalShadows; Lighting.ShadowSoftness = defaultLighting.ShadowSoftness
            Lighting.Brightness = defaultLighting.Brightness; Lighting.ClockTime = defaultLighting.ClockTime
            Lighting.GeographicLatitude = defaultLighting.GeographicLatitude; Lighting.Ambient = defaultLighting.Ambient; Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("SunRaysEffect") or v:IsA("BloomEffect") or v:IsA("BlurEffect") then v:Destroy() end
            end
        end
    end)
    local vibeLoopGeneration = 0
    btnVibe.Activated:Connect(function()
        playClickSound()
        vibeActive = not vibeActive
        vibeLoopGeneration += 1
        local ownVibeGeneration = vibeLoopGeneration
        btnVibe.Text = "VIBE AMBIENTE: " .. (vibeActive and "ON 🟢" or "OFF 🔴")
        btnVibe.BackgroundColor3 = vibeActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if vibeActive then
            Lighting.Ambient = Color3.fromRGB(80, 0, 120); Lighting.OutdoorAmbient = Color3.fromRGB(40, 0, 80); Lighting.ClockTime = 0
            task.spawn(function()
                while vibeActive and Core:IsAlive() and ownVibeGeneration == vibeLoopGeneration do
                    local m = Instance.new("Part", workspace)
                    m.Size = Vector3.new(2, 2, 2); m.Position = player.Character and player.Character.HumanoidRootPart.Position + Vector3.new(math.random(-100, 100), 100, math.random(-100, 100)) or Vector3.new(0, 100, 0)
                    m.Color = Color3.fromRGB(255, 0, 150); m.Material = Enum.Material.Neon; m.Velocity = Vector3.new(math.random(-20, 20), -50, math.random(-20, 20))
                    Debris:AddItem(m, 3)
                    task.wait(1)
                end
            end)
        else
            Lighting.Ambient = defaultLighting.Ambient; Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient; Lighting.ClockTime = defaultLighting.ClockTime
        end
    end)
    btnAntiLag.Activated:Connect(function()
        playClickSound()
        antiLagActive = not antiLagActive
        btnAntiLag.Text = "MODO ANTI-LAG: " .. (antiLagActive and "ON 🟢" or "OFF 🔴")
        btnAntiLag.BackgroundColor3 = antiLagActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if antiLagActive then
            for _, v in pairs(workspace:GetDescendants()) do
                if v:IsA("BasePart") then v.Material = Enum.Material.SmoothPlastic
                elseif v:IsA("Decal") or v:IsA("Texture") then v:Destroy() end
            end
            Lighting.GlobalShadows = false
        else
            Lighting.GlobalShadows = defaultLighting.GlobalShadows
        end
    end)
    local terrorConn = nil
    local terrorChildConn = nil
    local originalGuiStates = setmetatable({}, {__mode = "k"})
    local originalBillboardStates = setmetatable({}, {__mode = "k"})
    local originalSoundVolumes = setmetatable({}, {__mode = "k"})
    local terrorAudio = nil
    local terrorAudioList = {"rbxassetid://130233633203928", "rbxassetid://134959834418523"}
    local function EsconderBillboardObjeto(obj)
        if obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
            local isNextBoss = obj.Name:lower():find("boss") or (obj:FindFirstChildOfClass("TextLabel") and obj:FindFirstChildOfClass("TextLabel").Text:lower():find("boss"))
            if not isNextBoss then
                if originalBillboardStates[obj] == nil then
                    originalBillboardStates[obj] = obj.Enabled
                end
                obj.Enabled = false
            end
        end
    end
    local function OcultarGuisTerror()
        originalGuiStates = setmetatable({}, {__mode = "k"})
        originalBillboardStates = setmetatable({}, {__mode = "k"})
        originalSoundVolumes = setmetatable({}, {__mode = "k"})
        for _, gui in ipairs(player.PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Name ~= uiName and gui.Name ~= "ArasakaDropdown_Gui" and gui.Name ~= "ArasakaConfigRebirth_Gui" and gui.Name ~= "ArasakaBlackScreen_Gui" and gui.Name ~= "ArasakaKeyTimer_Gui" then
                originalGuiStates[gui] = gui.Enabled
                gui.Enabled = false
            end
        end
        for _, obj in ipairs(workspace:GetDescendants()) do
            EsconderBillboardObjeto(obj)
        end
        for _, snd in ipairs(game:GetDescendants()) do
            if snd:IsA("Sound") and snd ~= terrorAudio and snd ~= clickSound then
                originalSoundVolumes[snd] = snd.Volume
                snd.Volume = 0
            end
        end
    end
    local function RestaurarGuisTerror()
        for gui, wasEnabled in pairs(originalGuiStates) do
            if gui and gui.Parent then
                gui.Enabled = wasEnabled
            end
        end
        originalGuiStates = setmetatable({}, {__mode = "k"})
        for obj, wasEnabled in pairs(originalBillboardStates) do
            if obj and obj.Parent then
                obj.Enabled = wasEnabled
            end
        end
        originalBillboardStates = setmetatable({}, {__mode = "k"})
        for snd, vol in pairs(originalSoundVolumes) do
            if snd and snd.Parent then
                snd.Volume = vol
            end
        end
        originalSoundVolumes = setmetatable({}, {__mode = "k"})
    end
    btnTerror.Activated:Connect(function()
        playClickSound()
        terrorActive = not terrorActive
        btnTerror.Text = "MODO TERROR: " .. (terrorActive and "ON 🟢" or "OFF 🔴")
        btnTerror.BackgroundColor3 = terrorActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if terrorActive then
            OcultarGuisTerror()
            if terrorConn then terrorConn:Disconnect() end
            if terrorChildConn then terrorChildConn:Disconnect() end
            terrorConn = RunService.RenderStepped:Connect(function()
                if not terrorActive then return end
                Lighting.Ambient = Color3.fromRGB(100, 0, 0)
                Lighting.OutdoorAmbient = Color3.fromRGB(80, 0, 0)
                Lighting.FogColor = Color3.fromRGB(15, 0, 0)
                Lighting.FogEnd = 120
                Lighting.ClockTime = 0
            end)
            terrorChildConn = workspace.DescendantAdded:Connect(function(descendant)
                if terrorActive then
                    EsconderBillboardObjeto(descendant)
                end
            end)
            task.spawn(function()
                task.wait(5)
                if terrorActive and Core:IsAlive() then
                    if terrorAudio then terrorAudio:Destroy() end
                    terrorAudio = Instance.new("Sound", SoundService)
                    terrorAudio.SoundId = terrorAudioList[math.random(1, #terrorAudioList)]
                    terrorAudio.Volume = 1
                    terrorAudio.Looped = true
                    terrorAudio:Play()
                end
            end)
        else
            RestaurarGuisTerror()
            if terrorConn then terrorConn:Disconnect(); terrorConn = nil end
            if terrorChildConn then terrorChildConn:Disconnect(); terrorChildConn = nil end
            if terrorAudio then
                terrorAudio:Stop()
                terrorAudio:Destroy()
                terrorAudio = nil
            end
            Lighting.Ambient = defaultLighting.Ambient
            Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient
            Lighting.FogColor = defaultLighting.FogColor
            Lighting.FogEnd = defaultLighting.FogEnd
            Lighting.ClockTime = defaultLighting.ClockTime
        end
    end)
    local fotoEffects = {}
    local blurConn = nil
    local originalMaterials = setmetatable({}, {__mode = "k"})
    local fotoLoopGeneration = 0
    local function VarreduraLeveMateriais(ownFotoGeneration)
        local allDescendants = workspace:GetDescendants()
        local batchSize = 100
        local count = 0
        for i = 1, #allDescendants do
            if not fotorealistaActive or not Core:IsAlive() or ownFotoGeneration ~= fotoLoopGeneration then break end
            local part = allDescendants[i]
            if part:IsA("BasePart") and part.Size.Magnitude > 4 then
                if not part:IsDescendantOf(player.Character) and not part.Parent:FindFirstChildOfClass("Humanoid") then
                    if not originalMaterials[part] then
                        originalMaterials[part] = {Mat = part.Material, Ref = part.Reflectance}
                        if part.Material == Enum.Material.Concrete or part.Material == Enum.Material.Pavement then
                            part.Material = Enum.Material.Slate
                        elseif part.Material == Enum.Material.Grass then
                            part.Material = Enum.Material.Grass
                        elseif part.Material == Enum.Material.SmoothPlastic or part.Material == Enum.Material.Plastic then
                            part.Material = Enum.Material.SmoothPlastic
                        end
                        part.Reflectance = math.clamp(part.Reflectance + 0.05, 0, 0.3)
                    end
                end
            end
            count += 1
            if count >= batchSize then
                count = 0
                task.wait(0.01)
            end
        end
    end
    btnFotorealista.Activated:Connect(function()
        playClickSound()
        fotorealistaActive = not fotorealistaActive
        fotoLoopGeneration += 1
        local ownFotoGeneration = fotoLoopGeneration
        btnFotorealista.Text = "MODO FOTORREALISTA ULTRA: " .. (fotorealistaActive and "ON 🟢" or "OFF 🔴")
        btnFotorealista.BackgroundColor3 = fotorealistaActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if fotorealistaActive then
            Lighting.Technology = Enum.Technology.Future
            Lighting.GlobalShadows = true
            Lighting.ShadowSoftness = 0.1
            Lighting.Brightness = 2.2
            Lighting.ColorShift_Top = Color3.fromRGB(255, 245, 225)
            Lighting.ColorShift_Bottom = Color3.fromRGB(180, 200, 220)
            Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 130)
            Lighting.Ambient = Color3.fromRGB(90, 95, 100)
            Lighting.ClockTime = 14.5
            Lighting.GeographicLatitude = 35
            local cc = Instance.new("ColorCorrectionEffect", Lighting)
            cc.Name = "Arasaka_CC"
            cc.Brightness = 0.03
            cc.Contrast = 0.18
            cc.Saturation = 0.15
            cc.TintColor = Color3.fromRGB(255, 252, 245)
            table.insert(fotoEffects, cc)
            local bloom = Instance.new("BloomEffect", Lighting)
            bloom.Name = "Arasaka_Bloom"
            bloom.Intensity = 0.35
            bloom.Size = 18
            bloom.Threshold = 0.85
            table.insert(fotoEffects, bloom)
            local sunRays = Instance.new("SunRaysEffect", Lighting)
            sunRays.Name = "Arasaka_SunRays"
            sunRays.Intensity = 0.12
            sunRays.Spread = 0.8
            table.insert(fotoEffects, sunRays)
            local dof = Instance.new("DepthOfFieldEffect", Lighting)
            dof.Name = "Arasaka_DoF"
            dof.FarIntensity = 0.15
            dof.FocusDistance = 25
            dof.InFocusRadius = 30
            dof.NearIntensity = 0
            table.insert(fotoEffects, dof)
            local blur = Instance.new("BlurEffect", Lighting)
            blur.Name = "Arasaka_MotionBlur"
            blur.Size = 0
            table.insert(fotoEffects, blur)
            blurConn = RunService.RenderStepped:Connect(function()
                if not fotorealistaActive then return end
                local char = player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local speed = hrp.AssemblyLinearVelocity.Magnitude
                    blur.Size = math.clamp((speed - 15) * 0.15, 0, 6)
                end
            end)
            task.spawn(function()
                while fotorealistaActive and Core:IsAlive() and ownFotoGeneration == fotoLoopGeneration do
                    VarreduraLeveMateriais(ownFotoGeneration)
                    if ownFotoGeneration ~= fotoLoopGeneration then break end
                    task.wait(60)
                end
            end)
        else
            if blurConn then blurConn:Disconnect(); blurConn = nil end
            for _, eff in ipairs(fotoEffects) do
                if eff and eff.Parent then eff:Destroy() end
            end
            fotoEffects = {}
            for part, original in pairs(originalMaterials) do
                if part and part.Parent then
                    part.Material = original.Mat
                    part.Reflectance = original.Ref
                end
            end
            originalMaterials = setmetatable({}, {__mode = "k"})
            Lighting.GlobalShadows = defaultLighting.GlobalShadows
            Lighting.ShadowSoftness = defaultLighting.ShadowSoftness
            Lighting.Brightness = defaultLighting.Brightness
            Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient
            Lighting.Ambient = defaultLighting.Ambient
            Lighting.ClockTime = defaultLighting.ClockTime
            Lighting.GeographicLatitude = defaultLighting.GeographicLatitude
        end
    end)
    local blackScreenGui = nil
    local blackScreenConns = {}
    local blackScreenStates = {
        Gui = setmetatable({}, {__mode = "k"}),
        Billboard = setmetatable({}, {__mode = "k"}),
        Effects = setmetatable({}, {__mode = "k"}),
        Lights = setmetatable({}, {__mode = "k"}),
        Sounds = setmetatable({}, {__mode = "k"}),
        Render3DDisabled = false
    }
    local function disconnectBlackScreenConns()
        for _, c in ipairs(blackScreenConns) do
            pcall(function() c:Disconnect() end)
        end
        table.clear(blackScreenConns)
    end
    local function rememberEnabled(bucket, obj)
        if bucket[obj] == nil then
            local ok, value = pcall(function() return obj.Enabled end)
            if ok then bucket[obj] = value end
        end
    end
    local function disableForBlackScreen(obj)
        if not blackScreenActive or not obj then return end
        if obj:IsA("ScreenGui") then
            if obj.Name ~= "ArasakaBlackScreen_Gui"
                and obj.Name ~= "ArasakaPersistentHUD" then
                rememberEnabled(blackScreenStates.Gui, obj)
                pcall(function() obj.Enabled = false end)
            end
            return
        end
        if obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
            rememberEnabled(blackScreenStates.Billboard, obj)
            pcall(function() obj.Enabled = false end)
            return
        end
        if obj:IsA("ParticleEmitter")
            or obj:IsA("Trail")
            or obj:IsA("Beam")
            or obj:IsA("Smoke")
            or obj:IsA("Fire")
            or obj:IsA("Sparkles") then
            rememberEnabled(blackScreenStates.Effects, obj)
            pcall(function() obj.Enabled = false end)
            return
        end
        if obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
            rememberEnabled(blackScreenStates.Lights, obj)
            pcall(function() obj.Enabled = false end)
            return
        end
        if obj:IsA("BloomEffect")
            or obj:IsA("BlurEffect")
            or obj:IsA("ColorCorrectionEffect")
            or obj:IsA("DepthOfFieldEffect")
            or obj:IsA("SunRaysEffect") then
            rememberEnabled(blackScreenStates.Effects, obj)
            pcall(function() obj.Enabled = false end)
            return
        end
        if obj:IsA("Sound") then
            if blackScreenStates.Sounds[obj] == nil then
                blackScreenStates.Sounds[obj] = obj.Volume
            end
            pcall(function() obj.Volume = 0 end)
        end
    end
    local function restoreBucket(bucket)
        for obj, oldValue in pairs(bucket) do
            if obj and obj.Parent then
                pcall(function() obj.Enabled = oldValue end)
            end
        end
        table.clear(bucket)
    end
    local function enableBlackScreenPerformance()
        disconnectBlackScreenConns()
        for _, gui in ipairs(player.PlayerGui:GetDescendants()) do
            disableForBlackScreen(gui)
        end
        for _, obj in ipairs(workspace:GetDescendants()) do
            disableForBlackScreen(obj)
        end
        for _, obj in ipairs(Lighting:GetDescendants()) do
            disableForBlackScreen(obj)
        end
        table.insert(blackScreenConns, player.PlayerGui.DescendantAdded:Connect(function(obj)
            task.defer(disableForBlackScreen, obj)
        end))
        table.insert(blackScreenConns, workspace.DescendantAdded:Connect(function(obj)
            task.defer(disableForBlackScreen, obj)
        end))
        table.insert(blackScreenConns, Lighting.DescendantAdded:Connect(function(obj)
            task.defer(disableForBlackScreen, obj)
        end))
        pcall(function() Lighting.GlobalShadows = false end)
        pcall(function() Lighting.EnvironmentDiffuseScale = 0 end)
        pcall(function() Lighting.EnvironmentSpecularScale = 0 end)
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
        pcall(function()
            RunService:Set3dRenderingEnabled(false)
            blackScreenStates.Render3DDisabled = true
        end)
    end
    local function disableBlackScreenPerformance()
        disconnectBlackScreenConns()
        if blackScreenStates.Render3DDisabled then
            pcall(function() RunService:Set3dRenderingEnabled(true) end)
            blackScreenStates.Render3DDisabled = false
        end
        restoreBucket(blackScreenStates.Gui)
        restoreBucket(blackScreenStates.Billboard)
        restoreBucket(blackScreenStates.Effects)
        restoreBucket(blackScreenStates.Lights)
        for obj, oldVolume in pairs(blackScreenStates.Sounds) do
            if obj and obj.Parent then
                pcall(function() obj.Volume = oldVolume end)
            end
        end
        table.clear(blackScreenStates.Sounds)
        pcall(function() Lighting.GlobalShadows = defaultLighting.GlobalShadows end)
    end
    local function setBlackScreenState(enabled)
        blackScreenActive = enabled == true
        btnBlackScreen.Text = "MODO TELA PRETA: " .. (blackScreenActive and "ON 🟢" or "OFF 🔴")
        btnBlackScreen.BackgroundColor3 = blackScreenActive and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(180, 30, 30)
        if blackScreenActive then
            if not blackScreenGui then
                blackScreenGui = Instance.new("ScreenGui")
                blackScreenGui.AutoLocalize = false
                blackScreenGui.Name = "ArasakaBlackScreen_Gui"
                blackScreenGui.IgnoreGuiInset = true
                blackScreenGui.ResetOnSpawn = false
                blackScreenGui.DisplayOrder = 2147483647
                blackScreenGui.Parent = targetGui
                local bg = Instance.new("Frame")
                bg.Size = UDim2.new(1, 0, 1, 0)
                bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                bg.BorderSizePixel = 0
                bg.Parent = blackScreenGui
                local label = Instance.new("TextLabel")
                label.Size = UDim2.new(1, 0, 0, 44)
                label.Position = UDim2.new(0, 0, 0.02, 0)
                label.BackgroundTransparency = 1
                label.Text = "ARASAKA // PERFORMANCE MODE"
                label.TextColor3 = Color3.fromRGB(236, 64, 88)
                label.Font = Enum.Font.GothamBold
                label.TextSize = 14
                label.Parent = bg
                local sub = Instance.new("TextLabel")
                sub.Size = UDim2.new(1, 0, 0, 34)
                sub.Position = UDim2.new(0, 0, 0.02, 42)
                sub.BackgroundTransparency = 1
                sub.Text = "3D / partículas / GUIs / efeitos reduzidos ao máximo"
                sub.TextColor3 = Color3.fromRGB(130, 130, 130)
                sub.Font = Enum.Font.Code
                sub.TextSize = 10
                sub.Parent = bg
                local exit = Instance.new("TextButton")
                exit.Size = UDim2.new(0, 180, 0, 34)
                exit.Position = UDim2.new(0.5, -90, 1, -60)
                exit.BackgroundColor3 = Color3.fromRGB(48, 40, 40)
                exit.BorderSizePixel = 0
                exit.Text = "DESATIVAR TELA PRETA"
                exit.TextColor3 = Color3.fromRGB(230, 230, 230)
                exit.Font = Enum.Font.GothamBold
                exit.TextSize = 11
                exit.Parent = bg
                Instance.new("UICorner", exit).CornerRadius = UDim.new(0, 5)
                exit.Activated:Connect(function()
                    setBlackScreenState(false)
                end)
            end
            blackScreenGui.Enabled = true
            enableBlackScreenPerformance()
        else
            disableBlackScreenPerformance()
            if blackScreenGui then
                blackScreenGui.Enabled = false
            end
        end
    end
    btnBlackScreen.Activated:Connect(function()
        playClickSound()
        setBlackScreenState(not blackScreenActive)
    end)
    Core:AddCleanup("UI", function()
        if terrorConn then terrorConn:Disconnect(); terrorConn = nil end
        if terrorChildConn then terrorChildConn:Disconnect(); terrorChildConn = nil end
        if terrorAudio then
            terrorAudio:Stop()
            terrorAudio:Destroy()
            terrorAudio = nil
        end
        if terrorActive then RestaurarGuisTerror() end
        terrorActive = false
        vibeLoopGeneration += 1
        fotoLoopGeneration += 1
        if blurConn then blurConn:Disconnect(); blurConn = nil end
        for _, effect in ipairs(fotoEffects) do
            if effect and effect.Parent then effect:Destroy() end
        end
        table.clear(fotoEffects)
        for part, original in pairs(originalMaterials) do
            if part and part.Parent then
                pcall(function()
                    part.Material = original.Mat
                    part.Reflectance = original.Ref
                end)
            end
        end
        table.clear(originalMaterials)
        if fotorealistaActive then
            pcall(function()
                Lighting.GlobalShadows = defaultLighting.GlobalShadows
                Lighting.ShadowSoftness = defaultLighting.ShadowSoftness
                Lighting.Brightness = defaultLighting.Brightness
                Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient
                Lighting.Ambient = defaultLighting.Ambient
                Lighting.ClockTime = defaultLighting.ClockTime
                Lighting.GeographicLatitude = defaultLighting.GeographicLatitude
            end)
        end
        fotorealistaActive = false
        if blackScreenActive then
            pcall(disableBlackScreenPerformance)
        else
            disconnectBlackScreenConns()
        end
        blackScreenActive = false
        if blackScreenGui then
            blackScreenGui:Destroy()
            blackScreenGui = nil
        end
    end)
        Utils.PerfEnd("VISUAL_UI")
    end
    Core:RegisterModule("Visual", Visual)
    local visualOk, visualErr = Core:StartModule("Visual")
    if not visualOk then warn("[ARASAKA][MODULE:Visual] Falha:", visualErr) end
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
    local systemOk, systemErr = Core:StartModule("System")
    if not systemOk then warn("[ARASAKA][MODULE:System] Falha:", systemErr) end
    local SystemUIModule = { Name = "SystemUI" }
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
end
function UI:Stop()
    for _, workerName in ipairs({
        "UI.DashboardStats", "UI.Calculator",
        "UI.FortuneWheel", "UI.Consumables", "UI.BossDamageHud",
        "UI.Donations.Refresh", "UI.Donations.Send", "Enchantments.PetAutoSpin",
    }) do
        Core:StopWorker(workerName)
    end
    for _, moduleName in ipairs({"ProcessPanel", "Dashboard", "SystemUI"}) do
        if Core:IsRunning(moduleName) then
            Core:StopModule(moduleName)
        end
    end
    for _, owner in ipairs({"ChatLoader", "NotificacoesUniversais", "Farms.ContextCapture", "Donations", "PetAutoSpin", "UI"}) do
        Core:CleanupOwner(owner)
    end
    if self.ScreenGui then
        pcall(function() self.ScreenGui:Destroy() end)
        self.ScreenGui = nil
    end
    for _, guiName in ipairs({"ArasakaNotificationGui", "ArasakaPersistentHUD"}) do
        local gui = targetGui:FindFirstChild(guiName)
        if gui then pcall(function() gui:Destroy() end) end
    end
end
ProcessControlModule = {
    Name = "ProcessControl"
}
function ProcessControlModule:StopAllManagedWorkers()
    Core:StopAllWorkers()
     
end
function ProcessControlModule:GetSnapshot()
    return Core:GetWorkerSnapshot()
end
Core:RegisterModule("ProcessControl", ProcessControlModule)
local CoreMemoryModule = {
    Name = "CoreMemory"
}
function CoreMemoryModule:Start()
    if Core:IsWorkerRunning("CoreMemory") then
        return true
    end
    return Core:StartWorker("CoreMemory", function(isAlive)
        while isAlive() do
            local elapsed = 0
            while elapsed < 30 and isAlive() do
                task.wait(0.25)
                elapsed += 0.25
            end
            if not isAlive() then
                break
            end
            local ok, kb = pcall(function() return collectgarbage("count") end)
            if ok then
                Core.MemoryStats = Core.MemoryStats or {}
                Core.MemoryStats.luaMB = kb / 1024
                Core.MemoryStats.at = os.clock()
            end
        end
    end)
end
function CoreMemoryModule:Stop()
    return Core:StopWorker("CoreMemory")
end
Core:RegisterModule("CoreMemory", CoreMemoryModule)
local coreMemoryOk, coreMemoryErr = Core:StartModule("CoreMemory")
if not coreMemoryOk then
    warn("[ARASAKA][MODULE:CoreMemory] Falha:", coreMemoryErr)
else
     
end
local MemoryJanitorModule = { Name = "MemoryJanitor" }
function MemoryJanitorModule:Start()
    if Core:IsWorkerRunning("MemoryJanitor") then return true end
    return Core:StartWorker("MemoryJanitor", function(isAlive)
        while isAlive() do
            task.wait(60)
            if not isAlive() then break end
            local ok, err = pcall(function()
                Core:MemoryHousekeeping()
            end)
            if not ok then warn("[ARASAKA][MEMORY] Erro na limpeza:", err) end
        end
    end)
end
function MemoryJanitorModule:Stop()
    return Core:StopWorker("MemoryJanitor")
end
Core:RegisterModule("MemoryJanitor", MemoryJanitorModule)
local janitorOk, janitorErr = Core:StartModule("MemoryJanitor")
if not janitorOk then warn("[ARASAKA][MEMORY] Janitor indisponivel:", janitorErr) end
local HubLifecycleModule = {
    Name = "HubLifecycle"
}
function HubLifecycleModule:Start()
    if Core:IsWorkerRunning("HubLifecycle") then
        return true
    end
    return Core:StartWorker("HubLifecycle", function(isAlive)
        while isAlive() do
            task.wait(0.25)
            if not Core:IsAlive() then
                local names = {}
                for workerName in pairs(Core.Workers) do
                    if workerName ~= "HubLifecycle" then
                        table.insert(names, workerName)
                    end
                end
                for _, workerName in ipairs(names) do
                    Core:StopWorker(workerName)
                end
                break
            end
        end
    end)
end
function HubLifecycleModule:Stop()
    return Core:StopWorker("HubLifecycle")
end
Core:RegisterModule("HubLifecycle", HubLifecycleModule)
local lifecycleOk, lifecycleErr = Core:StartModule("HubLifecycle")
if not lifecycleOk then
    warn("[ARASAKA][MODULE:HubLifecycle] Falha:", lifecycleErr)
else
     
end
local WorkerDiagnosticModule = {
    Name = "WorkerDiagnostic"
}
function WorkerDiagnosticModule:Start()
    return Core:StartWorker("DiagnosticHeartbeat", function(isAlive)
        while isAlive() do
            task.wait(0.25)
        end
    end)
end
function WorkerDiagnosticModule:Stop()
    return Core:StopWorker("DiagnosticHeartbeat")
end
Core:RegisterModule("WorkerDiagnostic", WorkerDiagnosticModule)
Core:RegisterModule("Utils", Utils)
Core:RegisterModule("UI", UI)
Core:RegisterModule("Farms", Farms)
Core:RegisterModule("Teleports", Teleports)
Core:RegisterModule("Pets", Pets)
Core:RegisterModule("Visual", Visual)
Core:RegisterModule("Calculator", Calculator)
Core:RegisterModule("System", System)

Core:SetRunning(true)

local uiOk, uiErr = Core:StartModule("UI")
if not uiOk then
	warn("[ARASAKA][MODULE:UI] Falha:", uiErr)
	return
end
Core:Notify("ARASAKA", "Sistema carregado e pronto para uso.")
print("Velocidade é poder. Poder é Arasaka.")
end
local bootOk, bootError = xpcall(ArasakaBoot, debug.traceback)
if not bootOk then warn("[ARASAKA][INICIALIZAÇÃO]", bootError) end