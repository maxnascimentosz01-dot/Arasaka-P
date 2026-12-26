-- ArasakaBoot loader
-- Downloads all chunks from a GitHub raw URL and executes them as one chunk
-- so shared locals stay in scope. Edit BASE to point at your repo/branch.
local BASE = "https://raw.githubusercontent.com/maxnascimentosz01-dot/Arasaka-P/main/src/chunks/"
local CHUNKS = {
    "chunk_01.lua","chunk_02.lua","chunk_03.lua","chunk_04.lua",
    "chunk_05.lua","chunk_06.lua","chunk_07.lua","chunk_08.lua",
    "chunk_09.lua","chunk_10.lua","chunk_11.lua","chunk_12.lua",
}
local src = ""
for _, name in ipairs(CHUNKS) do
    local ok, body = pcall(function() return game:HttpGet(BASE .. name) end)
    if not ok or type(body) ~= "string" or body == "" then
        warn("[ArasakaBoot] Failed to fetch " .. name .. ": " .. tostring(body))
        return
    end
    src = src .. body .. "\n"
end
local fn, err = loadstring(src, "@ArasakaBoot")
if not fn then
    warn("[ArasakaBoot] Compile error: " .. tostring(err))
    return
end
local ok, runErr = xpcall(fn, debug.traceback)
if not ok then
    warn("[ArasakaBoot] Runtime error: " .. tostring(runErr))
end
PY