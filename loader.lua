-- ArasakaBoot loader (robust HTTP)
-- Tries several HTTP methods supported by common executors.
local function httpGet(url)
    -- 1) standard Roblox
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" and res ~= "" then return res end
    -- 2) synapse
    if type(syn) == "table" and type(syn.request) == "function" then
        local ok2, r = pcall(function() return syn.request({Url = url, Method = "GET"}) end)
        if ok2 and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then return r.Body end
    end
    -- 3) generic request
    if type(request) == "function" then
        local ok3, r = pcall(function() return request({Url = url, Method = "GET"}) end)
        if ok3 and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then return r.Body end
    end
    -- 4) http_request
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

local BASE = "https://raw.githubusercontent.com/maxnascimentosz01-dot/Arasaka-P/main/src/chunks/"
local CHUNKS = {
    "chunk_01.lua","chunk_02.lua","chunk_03.lua","chunk_04.lua",
    "chunk_05.lua","chunk_06.lua","chunk_07.lua","chunk_08.lua",
    "chunk_09.lua","chunk_10.lua","chunk_11.lua","chunk_12.lua",
}
local src = ""
for _, name in ipairs(CHUNKS) do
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
PY