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
