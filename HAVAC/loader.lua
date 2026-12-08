--[[
--  ______    ______    _____     _   _      _____    ______     _____    _____     _   _     _    _     ____  
-- |  _  \   |  _  \   |_   _|   | \ | |    / ____|  |  ____|   / ____|  |_   _|   | \ | |   | |  | |   / __ \
-- | |_) |   | |_) |     | |     |  \| |   | |       | |__     | (___      | |     |  \| |   | |__| |  | |  | |
-- |  ___/   |    /      | |     | . ` |   | |       |  __|     \___ \     | |     | . ` |   |  __  |  | |  | |
-- | |       | |\ \     _| |_    | |\  |   | |____   | |____    ____) |   _| |_    | |\  |   | |  | |  | |__| |
-- |_|       |_| \_\   |_____|   |_| \_|    \_____|  |______|  |_____/   |_____|   |_| \_|   |_|  |_|   \____/
--
--               HAVAC LOADER          
--]] 

local CONFIG = {
    [135336886725448] = {
        route = "soucre",
        url = "https://api.jnkie.com/api/v1/luascripts/public/11efde1222289881fd91dee0530e4e05d9da5cc55e04e66a22141f6e5c3b4f04/download",
        keyless = true,
    },
    [73283852203739] = {
        route = "delta",
        url = "https://api.jnkie.com/api/v1/luascripts/public/10f049b2ee8c16ea10382f7a1a48fa8ac89d32cef4cae6069332961c9e40eab4/download",
    },
}

local StarterGui = game:GetService("StarterGui")
local env = (type(getgenv) == "function" and getgenv()) or _G

local function notify(message)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "HAVAC",
            Text = message,
            Duration = 4,
        })
    end)
end

local entry = CONFIG[game.PlaceId]
if not entry then
    notify("Este mapa ainda não é compatível com o HAVAC Loader.")
    return
end

if env.HAVAC_EXTERNAL_LOAD_IN_PROGRESS then
    notify("Já existe um carregamento HAVAC em andamento.")
    return
end

if type(env.HAVAC_ACCESS_CLEANUP) == "function" then
    pcall(env.HAVAC_ACCESS_CLEANUP)
end

env.HAVAC_MAP_ROUTE = entry.route
env.HAVAC_ACCESS_TIER = entry.keyless and "free" or nil
env.HAVAC_TARGET_KEY = entry.keyless and "KEYLESS" or nil
env.SCRIPT_KEY = entry.keyless and "KEYLESS" or nil
env.UI_CLOSED = false

if type(loadstring) ~= "function" then
    notify("Carregamento indisponível.")
    return
end

env.HAVAC_EXTERNAL_LOAD_IN_PROGRESS = true

local function fail(message, detail)
    env.HAVAC_EXTERNAL_LOAD_IN_PROGRESS = nil
    warn("[HAVAC] " .. message .. ": " .. tostring(detail))
    notify(message)
end

local httpOk, source = pcall(function()
    return game:HttpGet(entry.url)
end)

if not httpOk or type(source) ~= "string" or source == "" then
    fail("Não foi possível baixar o script.", source)
    return
end

local compileOk, chunk, compileError = pcall(loadstring, source)
if not compileOk or type(chunk) ~= "function" then
    fail("Não foi possível compilar o script.", compileError or chunk)
    return
end

local runOk, runError = pcall(chunk)
env.HAVAC_EXTERNAL_LOAD_IN_PROGRESS = nil

if not runOk then
    fail("Não foi possível iniciar o script.", runError)
    return
end

print("[HAVAC] Carregamento concluído.")
