local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

if not player then
    warn("[Pocket Analyzer] Cliente indisponivel.")
    return
end

local DURATION = 120
local FILE = "Pocket_Analyzer.json"
local start = os.clock()
local active = true
local conns = {}
local seen = {}
local tracked = 0

local report = {
    version = "PocketAnalyzer/2.0",
    placeId = game.PlaceId,
    durationSeconds = DURATION,
    objects = {},
    changes = {},
    notes = {
        "Somente metadados e propriedades disponiveis ao cliente.",
        "Nao le codigo-fonte protegido nem intercepta ou chama remotes."
    }
}

local terms = {
    "polichinel", "jumpingjack", "qte", "quicktime",
    "exercise", "exercicio", "calisthen", "training",
    "treinamento", "repetition", "repeticao"
}

local timingTerms = {
    "time", "tempo", "duration", "duracao", "delay",
    "interval", "cooldown", "count", "counter", "contador",
    "repetition", "repeticao", "keycode", "expectedkey"
}

local function normalize(s)
    return string.lower(s):gsub("[^%w]", "")
end

local function matches(s, list)
    s = normalize(s)
    for _, term in ipairs(list) do
        if string.find(s, term, 1, true) then return true end
    end
    return false
end

local function relevant(obj, root)
    local p = obj
    while p and p ~= root do
        if matches(p.Name, terms) then return true end
        p = p.Parent
    end
    return false
end

local function scalar(v)
    if typeof(v) == "number" and v == v and math.abs(v) < math.huge then
        return v
    end
    if typeof(v) == "boolean" then return v end
    if typeof(v) == "EnumItem" then return tostring(v) end
    if typeof(v) == "string" and (v == "Q" or v == "E") then return v end
    return nil
end

local function timingName(name)
    return matches(name, timingTerms)
end

local function elapsed()
    return math.floor((os.clock() - start) * 1000 + 0.5) / 1000
end

local function recordChange(obj, property, value)
    if not active or #report.changes >= 1500 then return end
    local v = scalar(value)
    if v == nil then return end
    table.insert(report.changes, {
        t = elapsed(),
        path = obj:GetFullName(),
        property = property,
        value = v
    })
end

local function inspect(obj, root)
    if seen[obj] or #report.objects >= 1000 then return end
    if not relevant(obj, root) then return end
    seen[obj] = true

    local record = {
        path = obj:GetFullName(),
        class = obj.ClassName,
        attributes = {},
        observedAt = elapsed()
    }

    if obj:IsA("LuaSourceContainer") then
        record.kind = "script_metadata"
    elseif obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
        record.kind = "remote_metadata"
    elseif obj:IsA("BindableEvent") or obj:IsA("BindableFunction") then
        record.kind = "local_event_metadata"
    end

    for name, value in pairs(obj:GetAttributes()) do
        if timingName(name) then
            local v = scalar(value)
            if v ~= nil then record.attributes[name] = v end
        end
    end

    if obj:IsA("ValueBase") and timingName(obj.Name) then
        record.value = scalar(obj.Value)
    end

    table.insert(report.objects, record)

    if tracked >= 250 then return end
    tracked += 1

    table.insert(conns, obj.AttributeChanged:Connect(function(name)
        if timingName(name) then
            recordChange(obj, name, obj:GetAttribute(name))
        end
    end))

    if obj:IsA("ValueBase") and timingName(obj.Name) then
        table.insert(conns, obj:GetPropertyChangedSignal("Value"):Connect(function()
            recordChange(obj, "Value", obj.Value)
        end))
    end
end

local roots = {
    game:GetService("ReplicatedStorage"),
    game:GetService("ReplicatedFirst")
}

local playerGui = player:WaitForChild("PlayerGui", 10)
local playerScripts = player:WaitForChild("PlayerScripts", 10)
if playerGui then table.insert(roots, playerGui) end
if playerScripts then table.insert(roots, playerScripts) end

local function save()
    report.elapsedSeconds = elapsed()
    report.objectCount = #report.objects
    report.changeCount = #report.changes

    local ok, data = pcall(function()
        return HttpService:JSONEncode(report)
    end)
    if not ok then
        warn("[Pocket Analyzer] Falha ao gerar JSON.")
        return
    end

    if type(writefile) == "function" then
        local saved, err = pcall(writefile, FILE, data)
        if saved then
            print("[Pocket Analyzer] Salvo: " .. FILE)
            return
        end
        warn("[Pocket Analyzer] Falha ao salvar: " .. tostring(err))
    end

    print("[Pocket Analyzer] JSON:")
    print(data)
end

local function stop()
    if not active then return end
    active = false
    for _, c in ipairs(conns) do c:Disconnect() end
    save()
    print("[Pocket Analyzer] Finalizado.")
end

for _, root in ipairs(roots) do
    table.insert(conns, root.DescendantAdded:Connect(function(obj)
        if active then inspect(obj, root) end
    end))
    for _, obj in ipairs(root:GetDescendants()) do
        inspect(obj, root)
    end
end

table.insert(conns, UIS.InputBegan:Connect(function(input, processed)
    if processed or not active then return end
    if input.KeyCode == Enum.KeyCode.F7 then
        save()
    elseif input.KeyCode == Enum.KeyCode.F6 then
        stop()
    end
end))

print("[Pocket Analyzer] Objetos encontrados: " .. #report.objects)
print("[Pocket Analyzer] F7 salva; F6 salva e encerra.")
save()

task.delay(DURATION, stop)
