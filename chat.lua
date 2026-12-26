-- chat.lua - Arasaka Premium tab file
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
    function EnsureChatLoaded()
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
    chatVisibilityConnection = nil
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

__ARASAKA_CHAIN("farm_forca.lua")
