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