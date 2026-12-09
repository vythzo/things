local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Selection = game:GetService("Selection")

assert(RunService:IsStudio(), "Execute na Command Bar do Roblox Studio.")

local report = {
    version = "PocketStudioAudit/1.0",
    placeId = game.PlaceId,
    classCounts = {},
    services = {},
    scripts = {},
    assets = {},
    events = {},
    limits = {},
    inaccessibleScripts = 0
}
local terms = {
    input = {"InputBegan", "InputEnded", "KeyCode", "ContextActionService"},
    exercises = {"polichinelo", "jumpingjack", "exercise", "treinamento", "QTE", "quicktime"},
    timing = {"task.wait", "task.delay", "os.clock", "cooldown", "duration"},
    networking = {"RemoteEvent", "RemoteFunction", "OnServerEvent", "OnClientEvent", "FireServer", "InvokeServer"},
    interface = {"PlayerGui", "ScreenGui", "TextButton", "Activated", "TweenService"},
    persistence = {"DataStoreService", "UpdateAsync", "GetAsync"},
    animation = {"Animation", "LoadAnimation", "Animator"},
    modules = {"require("},
    securityReview = {"loadstring", "HttpGet", "GetSecret", "HttpService"}
}
local roots = {"Workspace", "ReplicatedStorage", "ReplicatedFirst", "ServerStorage", "ServerScriptService", "StarterGui", "StarterPlayer", "StarterPack", "Lighting", "SoundService"}
local function safeProperty(obj, name)
    local ok, value = pcall(function() return obj[name] end)
    if ok and (typeof(value) == "string" or typeof(value) == "number" or typeof(value) == "boolean") then return value end
end
local function count(tbl, key) tbl[key] = (tbl[key] or 0) + 1 end
local function inspectSource(obj)
    local record = {path = obj:GetFullName(), class = obj.ClassName, matches = {}}
    local ok, source = pcall(function() return obj.Source end)
    if not ok or type(source) ~= "string" then
        report.inaccessibleScripts += 1
        record.sourceReadable = false
        return record
    end
    record.sourceReadable = true
    record.bytes = #source
    record.lines = 1
    for _ in source:gmatch("\n") do record.lines += 1 end
    local lineNumber = 0
    for line in (source .. "\n"):gmatch("(.-)\n") do
        lineNumber += 1
        local lower = line:lower()
        for category, words in pairs(terms) do
            for _, word in ipairs(words) do
                if lower:find(word:lower(), 1, true) then
                    local group = record.matches[category]
                    if not group then group = {count = 0, lines = {}}; record.matches[category] = group end
                    group.count += 1
                    if #group.lines < 50 then table.insert(group.lines, lineNumber) end
                    break
                end
            end
        end
    end
    return record
end

for _, name in ipairs(roots) do
    local service = game:GetService(name)
    local objects = service:GetDescendants()
    report.services[name] = {total = #objects, classes = {}}
    for _, obj in ipairs(objects) do
        count(report.classCounts, obj.ClassName)
        count(report.services[name].classes, obj.ClassName)
        if obj:IsA("LuaSourceContainer") then
            table.insert(report.scripts, inspectSource(obj))
        elseif obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj:IsA("BindableEvent") or obj:IsA("BindableFunction") then
            table.insert(report.events, {path = obj:GetFullName(), class = obj.ClassName})
        elseif obj:IsA("Animation") or obj:IsA("Sound") or obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
            if #report.assets < 2000 then
                table.insert(report.assets, {path = obj:GetFullName(), class = obj.ClassName,
                    asset = safeProperty(obj, "AnimationId") or safeProperty(obj, "SoundId") or safeProperty(obj, "Image")})
            else
                report.limits.assetsTruncated = true
            end
        end
    end
end
report.scriptCount = #report.scripts
report.eventCount = #report.events
report.note = "Analise estatica do projeto original. Linhas indicam termos encontrados, nao provam comportamento. O relatorio nao inclui texto-fonte, segredos ou dados de jogadores."

local folder = Instance.new("Folder")
folder.Name = "PocketAuditExport"
local chunks = HttpService:JSONEncode(report)
local size = 12000
for i = 1, #chunks, size do
    local value = Instance.new("StringValue")
    value.Name = string.format("Part_%05d", math.floor((i-1)/size)+1)
    value.Value = chunks:sub(i, i+size-1)
    value.Parent = folder
end
folder.Parent = game:GetService("ServerStorage")
Selection:Set({folder})
print("[Pocket Audit] Scripts:", report.scriptCount, "| Eventos:", report.eventCount, "| Inacessiveis:", report.inaccessibleScripts)
print("[Pocket Audit] JSON dividido em StringValues no folder PocketAuditExport. Exporte ou copie as partes em ordem. Remova o folder antes de publicar.")
