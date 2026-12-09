local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
if not player then return end

local owner = game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId
local tester = script and script:GetAttribute("TesterUserId") == player.UserId
if not (RunService:IsStudio() or owner or tester) then
    warn("[Pocket] Diagnostico reservado ao proprietario ou testador autorizado.")
    return
end

local gui = player:WaitForChild("PlayerGui", 10)
local ps = player:WaitForChild("PlayerScripts", 10)
local DURATION = 180
local start = os.clock()
local active = true
local conns = {}
local roots = {game:GetService("ReplicatedStorage"), game:GetService("ReplicatedFirst"), workspace, game:GetService("Lighting"), game:GetService("SoundService")}
if gui then table.insert(roots, gui) end
if ps then table.insert(roots, ps) end

local report = {
    version = "PocketAnalyzer/3.0",
    placeId = game.PlaceId,
    durationSeconds = DURATION,
    inventory = {},
    classCounts = {},
    objects = {},
    uiTimeline = {},
    animations = {},
    performance = {},
    limits = {objects = 5000, uiEvents = 4000, animations = 1000, scanObjectsPerRoot = 30000},
    dropped = {},
    notes = {"Diagnostico do cliente autorizado; sem extracao de codigo protegido, interceptacao de remotes ou alteracao do jogo.", "Dados de chat, texto livre, nomes de jogadores e credenciais nao sao coletados intencionalmente."}
}
local function elapsed()
    return math.floor((os.clock()-start)*1000+0.5)/1000
end
local function count(t,k)
    t[k] = (t[k] or 0)+1
end
local function add(t, v, limit, name)
    if #t < limit then table.insert(t,v) else count(report.dropped,name) end
end
local function pathOf(obj,root)
    local parts = {}
    local p = obj
    while p and p ~= root do
        table.insert(parts,1,p.Name)
        p = p.Parent
    end
    if root == gui then return "PlayerGui."..table.concat(parts,".") end
    if root == ps then return "PlayerScripts."..table.concat(parts,".") end
    return root.Name.."."..table.concat(parts,".")
end
local function recordable(obj)
    return obj:IsA("LuaSourceContainer") or obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction")
        or obj:IsA("BindableEvent") or obj:IsA("BindableFunction") or obj:IsA("ScreenGui")
        or obj:IsA("Animation") or obj:IsA("Sound") or obj:IsA("ValueBase")
end
local function exclude(obj,root)
    if root ~= workspace then return false end
    local p = obj
    while p and p ~= workspace do
        if p:IsA("Model") and Players:GetPlayerFromCharacter(p) then return true end
        p = p.Parent
    end
    return false
end
local function snapshot()
    report.inventory = {}
    report.classCounts = {}
    report.objects = {}
    report.dropped.objects = 0
    for _,root in ipairs(roots) do
        local list = root:GetDescendants()
        local name = root == gui and "PlayerGui" or root == ps and "PlayerScripts" or root.Name
        local summary = {total = #list, scanned = 0, classes = {}, truncated = #list > report.limits.scanObjectsPerRoot}
        for i,obj in ipairs(list) do
            if i > report.limits.scanObjectsPerRoot then break end
            if not exclude(obj,root) then
                summary.scanned += 1
                count(summary.classes,obj.ClassName)
                count(report.classCounts,obj.ClassName)
                if recordable(obj) then
                    add(report.objects,{path=pathOf(obj,root),class=obj.ClassName},report.limits.objects,"objects")
                end
            end
        end
        report.inventory[name] = summary
    end
end
local lastUI = {}
local function visible(obj)
    if obj.AbsoluteSize.X <= 0 or obj.AbsoluteSize.Y <= 0 then return false end
    local p = obj
    while p and p ~= gui do
        if p:IsA("GuiObject") and not p.Visible then return false end
        if p:IsA("ScreenGui") and not p.Enabled then return false end
        p = p.Parent
    end
    return p == gui
end
local function sampleUI()
    if not gui then return end
    local current = {}
    for _,obj in ipairs(gui:GetDescendants()) do
        if obj:IsA("GuiObject") and visible(obj) then
            local key
            if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.TextTransparency < 1 then
                key = obj.Text:match("^%s*([QE])%s*$")
            end
            if obj:IsA("Frame") or obj:IsA("TextButton") or key then
                current[obj] = {path=pathOf(obj,gui), key=key}
                local prev = lastUI[obj]
                if not prev or prev.key ~= key then
                    add(report.uiTimeline,{t=elapsed(),event="shown_or_changed",path=current[obj].path,class=obj.ClassName,key=key},report.limits.uiEvents,"uiEvents")
                end
            end
        end
    end
    for obj,prev in pairs(lastUI) do
        if not current[obj] then
            add(report.uiTimeline,{t=elapsed(),event="hidden",path=prev.path,key=prev.key},report.limits.uiEvents,"uiEvents")
        end
    end
    lastUI = current
end
local function watchCharacter(character)
    local humanoid = character:WaitForChild("Humanoid",5)
    local animator = humanoid and humanoid:WaitForChild("Animator",5)
    if not animator or not active then return end
    table.insert(conns,animator.AnimationPlayed:Connect(function(track)
        if not active then return end
        local animation = track.Animation
        add(report.animations,{t=elapsed(),asset=animation and animation.AnimationId or nil,priority=track.Priority.Name},report.limits.animations,"animations")
    end))
end
local function save()
    report.elapsedSeconds = elapsed()
    snapshot()
    report.objectCount = #report.objects
    report.uiEventCount = #report.uiTimeline
    local ok,json = pcall(function() return HttpService:JSONEncode(report) end)
    if not ok then warn("[Pocket] Falha ao gerar JSON.");return end
    local chunkSize = 10000
    local total = math.ceil(#json/chunkSize)
    for i=1,total do
        print(string.format("[Pocket JSON %d/%d] ",i,total)..json:sub((i-1)*chunkSize+1,i*chunkSize))
    end
end
local function stop()
    if not active then return end
    active = false
    for _,c in ipairs(conns) do c:Disconnect() end
    save()
    print("[Pocket] Finalizado.")
end
table.insert(conns,player.CharacterAdded:Connect(watchCharacter))
if player.Character then task.spawn(watchCharacter,player.Character) end
table.insert(conns,UIS.InputBegan:Connect(function(input,processed)
    if processed or not active then return end
    if input.KeyCode == Enum.KeyCode.F7 then save()
    elseif input.KeyCode == Enum.KeyCode.F6 then stop() end
end))
local frames,dtSum = 0,0
table.insert(conns,RunService.Heartbeat:Connect(function(dt)
    frames += 1
    dtSum += dt
end))
task.spawn(function()
    while active do
        if dtSum > 0 then
            add(report.performance,{t=elapsed(),fps=math.floor(frames/dtSum+0.5)},200,"performance")
        end
        frames,dtSum = 0,0
        task.wait(2)
    end
end)
task.spawn(function()
    while active do
        sampleUI()
        task.wait(0.15)
    end
end)
print("[Pocket] Diagnostico geral iniciado. F7: exportar JSON. F6: exportar e encerrar.")
task.delay(DURATION,stop)
