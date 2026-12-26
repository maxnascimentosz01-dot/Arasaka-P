-- ArasakaBoot modular loader (Premium)
local function httpGet(url)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" and res ~= "" then return res end
    if type(syn) == "table" and type(syn.request) == "function" then
        local ok2, r = pcall(function() return syn.request({Url = url, Method = "GET"}) end)
        if ok2 and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then return r.Body end
    end
    if type(request) == "function" then
        local ok3, r = pcall(function() return request({Url = url, Method = "GET"}) end)
        if ok3 and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then return r.Body end
    end
    if type(http_request) == "function" then
        local ok4, r = pcall(function() return http_request({Url = url, Method = "GET"}) end)
        if ok4 and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then return r.Body end
    end
    return nil
end
local function loadCode(src)
    if type(loadstring) == "function" then
        local fn, err = loadstring(src, "@ArasakaBoot")
        if fn then return fn, nil end
        return nil, err
    end
    if type(load) == "function" then
        local fn, err = load(src, "@ArasakaBoot")
        if fn then return fn, nil end
        return nil, err
    end
    return nil, "no load function"
end
-- Try single file first (avoids multiple requests)
local BASE = "https://raw.githubusercontent.com/maxnascimentosz01-dot/Arasaka-P/main/"
local src = httpGet(BASE .. "ArasakaBoot.lua")
if type(src) ~= "string" or src == "" then
    -- Fall back to modular loading
    local MODULES = {
        "src/modules/00_bootstrap.lua","src/modules/01_calculator.lua","src/modules/02_chat.lua",
        "src/modules/03_farms.lua","src/modules/04_enchantments.lua","src/modules/05_teleports.lua",
        "src/modules/06_pets.lua","src/modules/07_visual.lua","src/modules/08_system.lua",
        "src/modules/09_dashboard.lua","src/modules/10_processpanel.lua","src/modules/11_systemui.lua",
        "src/modules/12_tail.lua",
    }
    src = ""
    for _, name in ipairs(MODULES) do
        local body = httpGet(BASE .. name)
        if type(body) ~= "string" or body == "" then
            warn("[ArasakaBoot] Failed to fetch " .. name)
            return
        end
        src = src .. body .. "\n"
    end
end
local fn, err = loadCode(src)
if not fn then
    warn("[ArasakaBoot] Compile error: " .. tostring(err))
    return
end
local ok, runErr = xpcall(fn, debug.traceback)
if not ok then
    warn("[ArasakaBoot] Runtime error: " .. tostring(runErr))
end
