local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Analyzer = {}

local player = Players.LocalPlayer
local allowed = RunService:IsClient() and player ~= nil and (
    (game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId)
    or (script:GetAttribute("TesterUserId") == player.UserId)
)

local pending
local previous
local hits, misses = 0, 0

local function log(formatString, ...)
    print("[Pocket Analyzer] " .. string.format(formatString, ...))
end

function Analyzer.Show(key, duration)
    if not allowed then return end
    if typeof(key) == "EnumItem" then key = key.Name end
    if key ~= "Q" and key ~= "E" then return end
    if typeof(duration) ~= "number" or duration <= 0 then return end
    if pending then Analyzer.Result(false) end
    local now = os.clock()
    local gap = previous and string.format("%.3fs", now - previous) or "primeiro"
    previous = now
    pending = {key = key, start = now, duration = duration}
    log("QTE=%s | limite=%.3fs | intervalo=%s", key, duration, gap)
end

function Analyzer.Result(success)
    if not allowed or not pending then return end
    local entry = pending
    pending = nil
    if success == true then hits += 1 else misses += 1 end
    log("QTE=%s | %s | tempo=%.3fs | acertos=%d | erros=%d",
        entry.key, success == true and "ACERTO" or "ERRO",
        os.clock() - entry.start, hits, misses)
end

function Analyzer.Reset()
    if not allowed then return end
    pending, previous = nil, nil
    hits, misses = 0, 0
    log("Contadores reiniciados.")
end

if allowed then log("Pronto para registrar eventos do QTE.") end
return Analyzer
