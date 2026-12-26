-- Arasaka Hub loader (Premium) - carrega o hub.lua, que chama as abas em cadeia.
local BASE = "https://raw.githubusercontent.com/maxnascimentosz01-dot/Arasaka-P/main/"

local function httpGet(url)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" and res ~= "" then return res end
    local okHttp, http = pcall(function() return game:GetService("HttpService") end)
    if okHttp and http then
        local ok2, res2 = pcall(function() return http:GetAsync(url) end)
        if ok2 and type(res2) == "string" and res2 ~= "" then return res2 end
    end
    if type(syn) == "table" and type(syn.request) == "function" then
        local ok3, r = pcall(function() return syn.request({Url = url, Method = "GET"}) end)
        if ok3 and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then return r.Body end
    end
    if type(request) == "function" then
        local ok4, r = pcall(function() return request({Url = url, Method = "GET"}) end)
        if ok4 and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then return r.Body end
    end
    if type(http_request) == "function" then
        local ok5, r = pcall(function() return http_request({Url = url, Method = "GET"}) end)
        if ok5 and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then return r.Body end
    end
    return nil
end

local src = httpGet(BASE .. "hub.lua")
if type(src) ~= "string" or src == "" then
    warn("[ArasakaBoot] Falha ao baixar hub.lua")
    return
end

local fn, err = (loadstring or load)(src, "@hub.lua")
if not fn then
    warn("[ArasakaBoot] Erro de compilacao em hub.lua: " .. tostring(err))
    return
end

local ok, runErr = xpcall(fn, debug.traceback)
if not ok then
    warn("[ArasakaBoot] Erro ao executar hub.lua: " .. tostring(runErr))
end
