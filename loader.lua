-- ArasakaBoot modular loader
-- Loads each feature module from GitHub raw and executes as one chunk.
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
local BASE = "https://raw.githubusercontent.com/maxnascimentosz01-dot/Arasaka-P/main/src/modules/"
local MODULES = {
    "00_bootstrap.lua","01_calculator.lua","02_chat.lua","03_farms.lua",
    "04_enchantments.lua","05_teleports.lua","06_pets.lua","07_visual.lua",
    "08_system.lua","09_dashboard.lua","10_processpanel.lua","11_systemui.lua",
    "12_tail.lua",
}
local src = ""
for _, name in ipairs(MODULES) do
    local body = httpGet(BASE .. name)
    if type(body) ~= "string" or body == "" then
        warn("[ArasakaBoot] Failed to fetch " .. name)
        return
    end
    src = src .. body .. "\n"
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
