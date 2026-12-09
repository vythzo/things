local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Run = game:GetService("RunService")
local Http = game:GetService("HttpService")
local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui", 10)
if not gui then return end

local env = _G
if type(getgenv) == "function" then
    local ok, value = pcall(getgenv)
    if ok and type(value) == "table" then env = value end
end
if type(env.PocketQTEAnalyzer) == "table" and type(env.PocketQTEAnalyzer.Stop) == "function" then
    pcall(env.PocketQTEAnalyzer.Stop)
end

local DURATION = 120
local INTERVAL = 0.05
local LIMIT = 10000
local filename = "Pocket_QTE_Log.json"
local start = os.clock()
local active = true
local connections = {}
local previous = {}
local lastPrompt = nil
local frameCount, frameTime = 0, 0
local report = {version="1.0", placeId=game.PlaceId, durationLimit=DURATION, sampleInterval=INTERVAL, events={}, dropped=0, notes={"Only game UI, Q/E input, animations and client FPS. No OS files or chat contents collected."}}

local function ms()
    return math.floor((os.clock()-start)*1000+0.5)
end

local function add(kind, data)
    if #report.events >= LIMIT then report.dropped += 1 return end
    data = data or {}
    data.t = ms()
    data.kind = kind
    table.insert(report.events, data)
end

local function path(obj)
    local parts = {}
    while obj and obj ~= gui do
        table.insert(parts, 1, obj.Name)
        obj = obj.Parent
    end
    return table.concat(parts, "/")
end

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

local function rounded(n)
    return math.floor(n+0.5)
end

local function related(name)
    name = name:lower()
    for _, word in ipairs({"qte", "quicktime", "quick_time", "picktime", "pick_time", "polichinel", "jumpingjack", "jumping_jack", "exercise", "treinamento", "keypress", "keyprompt", "timing"}) do
        if name:find(word,1,true) then return true end
    end
    return false
end

local function excluded(obj)
    local p = obj
    while p and p ~= gui do
        local n = p.Name:lower()
        if n:find("chat",1,true) or n:find("playerlist",1,true) or n:find("leaderboard",1,true) or n:find("whisper",1,true) then return true end
        p = p.Parent
    end
    return false
end

local function sample()
    local current = {}
    local roots = {}
    local objects = gui:GetDescendants()
    for _, obj in ipairs(objects) do
        if obj:IsA("GuiObject") and visible(obj) and not excluded(obj) then
            local isText = obj:IsA("TextLabel") or obj:IsA("TextButton")
            local key = isText and obj.TextTransparency < 1 and obj.Text:match("^%s*([QE])%s*$") or nil
            if key or related(obj.Name) then
                roots[obj] = true
                if obj.Parent and obj.Parent:IsA("GuiObject") then roots[obj.Parent] = true end
            end
        end
    end
    local prompt = nil
    for _, obj in ipairs(objects) do
        if obj:IsA("GuiObject") and visible(obj) and not excluded(obj) then
            local isText = obj:IsA("TextLabel") or obj:IsA("TextButton")
            local isImage = obj:IsA("ImageLabel") or obj:IsA("ImageButton")
            local key = isText and obj.TextTransparency < 1 and obj.Text:match("^%s*([QE])%s*$") or nil
            local nearby = false
            local p = obj
            while p and p ~= gui do
                if roots[p] then nearby = true break end
                p = p.Parent
            end
            local size = obj.AbsoluteSize
            local smallImage = isImage and size.X >= 20 and size.X <= 180 and size.Y >= 20 and size.Y <= 180
            if key or nearby or smallImage then
                local info = {path=path(obj), class=obj.ClassName, x=rounded(obj.AbsolutePosition.X), y=rounded(obj.AbsolutePosition.Y), w=rounded(size.X), h=rounded(size.Y)}
                if key then
                    info.key = key
                    prompt = prompt or {key=key,path=info.path}
                elseif isText and nearby then
                    info.number = obj.Text:match("^%s*(%d+)%s*$")
                end
                if isImage then
                    info.asset = obj.Image:match("^rbxassetid://%d+$") or obj.Image:match("[?&]id=(%d+)")
                    info.imageTransparency = obj.ImageTransparency
                    info.rectOffset = tostring(obj.ImageRectOffset)
                    info.rectSize = tostring(obj.ImageRectSize)
                end
                local old = previous[obj]
                local fingerprint = table.concat({info.path,info.key or "",info.number or "",info.asset or "",tostring(info.imageTransparency or ""),info.rectOffset or "",info.rectSize or ""}, "|")
                current[obj] = {fingerprint=fingerprint, info=info}
                if not old or old.fingerprint ~= fingerprint then
                    add(old and "ui_changed" or "ui_shown",info)
                elseif nearby and (math.abs(old.info.w-info.w)>=4 or math.abs(old.info.h-info.h)>=4) then
                    add("ui_resized",info)
                end
            end
        end
    end
    for obj, old in pairs(previous) do
        if not current[obj] then add("ui_hidden",{path=old.info.path,key=old.info.key,asset=old.info.asset}) end
    end
    if prompt and (not lastPrompt or prompt.key ~= lastPrompt.key or prompt.path ~= lastPrompt.path) then
        lastPrompt = {key=prompt.key,path=prompt.path,t=ms()}
        add("prompt",{key=prompt.key,path=prompt.path})
    elseif not prompt and lastPrompt then
        add("prompt_hidden",{key=lastPrompt.key,visibleMs=ms()-lastPrompt.t})
        lastPrompt = nil
    end
    previous = current
end

local function save()
    report.elapsedMs = ms()
    report.eventCount = #report.events
    local camera = workspace.CurrentCamera
    if camera then report.viewport = {width=camera.ViewportSize.X,height=camera.ViewportSize.Y} end
    local ok, data = pcall(function() return Http:JSONEncode(report) end)
    if not ok then warn("[Pocket] JSON error: "..tostring(data)) return end
    if type(writefile) == "function" then
        local wrote, err = pcall(writefile, filename, data)
        if wrote then print("[Pocket] Saved: "..filename.." | Events: "..#report.events) return end
        warn("[Pocket] writefile failed: "..tostring(err))
    end
    if type(setclipboard) == "function" then
        local copied = pcall(setclipboard, data)
        if copied then print("[Pocket] JSON copied to clipboard. Paste into a .json file.") return end
    end
    local chunk = 6000
    for i=1,#data,chunk do
        print(string.format("[Pocket JSON %d/%d] ",math.floor((i-1)/chunk)+1,math.ceil(#data/chunk))..data:sub(i,i+chunk-1))
    end
end

local function stop()
    if not active then return end
    active = false
    for _, con in ipairs(connections) do con:Disconnect() end
    add("stop")
    save()
    if env.PocketQTEAnalyzer and env.PocketQTEAnalyzer.Stop == stop then env.PocketQTEAnalyzer = nil end
end

local animConnection
local function watchCharacter(character)
    if animConnection then animConnection:Disconnect() end
    local humanoid = character:WaitForChild("Humanoid",5)
    local animator = humanoid and humanoid:WaitForChild("Animator",5)
    if not animator or not active then return end
    animConnection = animator.AnimationPlayed:Connect(function(track)
        local anim = track.Animation
        add("animation",{asset=anim and anim.AnimationId or nil,priority=track.Priority.Name,length=track.Length,speed=track.Speed})
    end)
    table.insert(connections,animConnection)
end

env.PocketQTEAnalyzer = {Stop=stop,Save=save}
table.insert(connections,player.CharacterAdded:Connect(watchCharacter))
if player.Character then task.spawn(watchCharacter,player.Character) end

table.insert(connections,UIS.InputBegan:Connect(function(input,processed)
    if input.KeyCode == Enum.KeyCode.F6 then stop() return end
    if input.KeyCode == Enum.KeyCode.F7 then save() return end
    if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.E then
        local key = input.KeyCode.Name
        add("key_down",{key=key,processed=processed,prompt=lastPrompt and lastPrompt.key or nil,reactionMs=lastPrompt and ms()-lastPrompt.t or nil})
    end
end))
table.insert(connections,UIS.InputEnded:Connect(function(input,processed)
    if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.E then add("key_up",{key=input.KeyCode.Name,processed=processed}) end
end))
table.insert(connections,Run.Heartbeat:Connect(function(dt)
    frameCount += 1
    frameTime += dt
end))
task.spawn(function()
    while active do
        local ok, err = pcall(sample)
        if not ok then warn("[Pocket] Sample error: "..tostring(err)) end
        if frameTime >= 2 then
            add("performance",{fps=rounded(frameCount/frameTime),meanFrameMs=frameTime/frameCount*1000})
            frameCount,frameTime=0,0
        end
        task.wait(INTERVAL)
    end
end)
task.delay(DURATION,stop)
print("[Pocket] Started. F7 saves; F6 stops and saves. Automatic stop after 120s.")
