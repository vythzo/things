-- Registrador local. F6 marca o vídeo, F8 termina e exibe a transcrição.
local players = game:GetService("Players")
local me = players.LocalPlayer
local host = me and me:FindFirstChildOfClass("PlayerGui")
local character = me and me.Character
local human = character and character:FindFirstChildOfClass("Humanoid")
if not (host and human) then
    print("[Golpes] Execute depois de o personagem carregar.")
    return
end

local key = "FC_RegistroLocalDeGolpes"
local old = host:FindFirstChild(key)
if old then old:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = key
gui.ResetOnSpawn = false
gui.DisplayOrder = 90
gui.Parent = host

local function widget(class, parent, props)
    local obj = Instance.new(class)
    for prop, value in pairs(props) do obj[prop] = value end
    obj.Parent = parent
    return obj
end

local panel = widget("Frame", gui, {Size = UDim2.fromOffset(272, 70),
    Position = UDim2.new(0.5, -136, 0, 4), BackgroundColor3 = Color3.fromRGB(26, 37, 41),
    BorderSizePixel = 0})
local function caption(class, txt, x, y, w, h)
    return widget(class, panel, {Text = txt, Position = UDim2.fromOffset(x,y),
        Size = UDim2.fromOffset(w,h), BackgroundColor3 = Color3.fromRGB(46, 69, 72),
        TextColor3 = Color3.new(1,1,1), BorderSizePixel = 0, Font = Enum.Font.Code, TextSize = 14})
end
local display = caption("TextLabel", "REC", 4, 4, 264, 28)
local markButton = caption("TextButton", "F6  Marcar", 4, 38, 130, 28)
local stopButton = caption("TextButton", "F8  Encerrar", 138, 38, 130, 28)

local started = os.clock()
local session = tostring(DateTime.now().UnixTimestampMillis) .. "-" .. tostring(math.random(1000,9999))
local lines, connections = {}, {}
local active, frame, markCount = true, -1, 0
local lastMark, lastUI = -2, -1
local priorF
local finish
local function field(value)
    return tostring(value):gsub("[%c|]", " "):sub(1,180)
end
local function record(event, detail)
    if not active then return end
    if #lines >= 4000 and event ~= "END" then
        finish("limite de eventos", true)
        return
    end
    local line = string.format("[FCLOG2] %s|%d|%d|%d|%s|%s", session, #lines+1,
        math.floor((os.clock()-started)*1000+0.5), frame, event, field(detail))
    table.insert(lines,line)
    print(line)
end
local function watch(name, subscribe)
    local ok, conn = pcall(subscribe)
    if ok then table.insert(connections,conn) else record("UNAVAILABLE",name) end
end
finish = function(reason, export)
    if not active then return end
    record("END", reason)
    active = false
    for _,conn in ipairs(connections) do conn:Disconnect() end
    if not export then return end
    display.Text = "Fim | " .. #lines .. " eventos"
    markButton.Visible = false
    stopButton.Text = "Fechar"
    panel.Size = UDim2.fromOffset(272, 152)
    local copy = caption("TextBox", table.concat(lines,"\n"), 4,75,264,72)
    copy.MultiLine = true
    copy.ClearTextOnFocus = false
    copy.TextEditable = true
    copy.ClipsDescendants = true
    copy.TextXAlignment = Enum.TextXAlignment.Left
    copy.TextYAlignment = Enum.TextYAlignment.Top
    copy.TextSize = 11
    stopButton.Activated:Connect(function() gui:Destroy() end)
end
gui.Destroying:Connect(function() finish("painel substituído ou fechado", false) end)
record("START", "v2; relógio=os.clock; tempo=ms; frame=-1 quando indisponível")
record("HEALTH_BASE", string.format("%.2f/%.2f",human.Health,human.MaxHealth))
local function marker()
    if not active then return end
    markCount = markCount + 1
    lastMark = os.clock()-started
    record("MARK", string.format("M%02d",markCount))
    display.Text = string.format("M%02d  |  %.3f s",markCount,lastMark)
    display.BackgroundColor3 = Color3.fromRGB(112,60,14)
end
watch("botão de marca",function() return markButton.Activated:Connect(marker) end)
watch("botão de fim",function() return stopButton.Activated:Connect(function() finish("manual",true) end) end)
watch("frames",function()
    local signal = game:GetService("RunService").PreRender
    local count, elapsed, peak = 0, 0, 0
    local conn = signal:Connect(function(dt)
        frame = frame+1
        local t = os.clock()-started
        count, elapsed, peak = count+1, elapsed+dt, math.max(peak,dt)
        if elapsed >= 1 then
            record("FRAMES",string.format("n=%d; janela_ms=%.1f; maior_dt_ms=%.1f",count,elapsed*1000,peak*1000))
            count, elapsed, peak = 0, 0, 0
        end
        if active and t-lastMark >= 0.85 and t-lastUI >= 0.1 then
            display.Text = string.format("REC  %.1f s  |  M%02d",t,markCount)
            display.BackgroundColor3 = Color3.fromRGB(46,69,72)
            lastUI = t
        end
    end)
    frame = 0
    return conn
end)
local hp = human.Health
watch("vida",function() return human.HealthChanged:Connect(function(now)
    record("HEALTH",string.format("%.2f -> %.2f; delta=%+.2f",hp,now,now-hp))
    hp = now
end) end)
watch("estado",function() return human.StateChanged:Connect(function(a,b)
    record("STATE",a.Name .. " -> " .. b.Name)
end) end)
local function trackData(track)
    local a = track.Animation
    return string.format("id=%s; nome=%s; velocidade=%.2f; pos_s=%.3f; dur_s=%.3f; prioridade=%s",
        a and a.AnimationId or "?",track.Name,track.Speed,track.TimePosition,track.Length,track.Priority.Name)
end
watch("animações",function()
    local animator = assert(human:FindFirstChildOfClass("Animator"))
    return animator.AnimationPlayed:Connect(function(track)
        local ok, detail = pcall(trackData,track)
        record("ANIM",ok and detail or "detalhes indisponíveis")
    end)
end)
for _, child in ipairs(character:GetChildren()) do
    if child:IsA("Tool") then record("EQUIPPED",child.Name) end
end
watch("equipar",function() return character.ChildAdded:Connect(function(child)
    if child:IsA("Tool") then record("EQUIP",child.Name) end
end) end)
watch("desequipar",function() return character.ChildRemoved:Connect(function(child)
    if child:IsA("Tool") then record("UNEQUIP",child.Name) end
end) end)
local input = game:GetService("UserInputService")
watch("teclas pressionadas",function() return input.InputBegan:Connect(function(k, processed)
    if input:GetFocusedTextBox() then return end
    if k.KeyCode == Enum.KeyCode.F6 then marker()
    elseif k.KeyCode == Enum.KeyCode.F8 then finish("manual",true)
    elseif k.KeyCode == Enum.KeyCode.F then
        priorF = os.clock()
        record("F_DOWN","processed=" .. tostring(processed))
    elseif k.UserInputType == Enum.UserInputType.MouseButton1 then
        record("CLICK","processed=" .. tostring(processed))
    end
end) end)
watch("soltar F",function() return input.InputEnded:Connect(function(k, processed)
    if k.KeyCode == Enum.KeyCode.F and priorF then
        record("F_UP",string.format("segurou_ms=%.1f; processed=%s",(os.clock()-priorF)*1000,tostring(processed)))
        priorF = nil
    end
end) end)
watch("perda de foco",function() return input.WindowFocusReleased:Connect(function()
    priorF = nil
    record("FOCUS","perdido")
end) end)
watch("respawn",function() return me.CharacterRemoving:Connect(function(model)
    if model == character then finish("troca de personagem",true) end
end) end)
task.delay(180,function() finish("180 s",true) end)
