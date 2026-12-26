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
