-- Captura local de 60 segundos. Execute depois de equipar a arma.
local players = game:GetService("Players")
local input = game:GetService("UserInputService")
local me = players.LocalPlayer
local gui = me and me:FindFirstChildOfClass("PlayerGui")
local character = me and me.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if not (gui and humanoid) then
    print("[Golpes] PlayerGui ou Humanoid indisponível. Execute com o personagem carregado.")
    return
end

local name = "FC_RegistroLocalDeGolpes"
local previous = gui:FindFirstChild(name)
if previous then previous:Destroy() end
local session = Instance.new("Folder")
session.Name = name
session.Parent = gui

local started = os.clock()
local connections = {}
local active = true
local function log(event, detail)
    if active then
        print(string.format("[Golpes] +%.3f s | %s | %s", os.clock() - started, event, detail))
    end
end

session.Destroying:Connect(function()
    log("FIM", "captura encerrada")
    active = false
    for _, connection in ipairs(connections) do connection:Disconnect() end
end)

local function observe(channel, connect)
    local ok, result = pcall(connect)
    if ok then
        table.insert(connections, result)
    else
        log("INDISPONÍVEL", channel .. " | " .. tostring(result))
    end
end

log("INÍCIO", "personagem local | 60 s | F8 encerra")
observe("animação", function()
    local animator = assert(humanoid:FindFirstChildOfClass("Animator"), "Animator ausente")
    return animator.AnimationPlayed:Connect(function(track)
        local animation = track.Animation
        local id = animation and animation.AnimationId or "ID indisponível"
        log("ANIMAÇÃO LOCAL", track.Name .. " | " .. id)
    end)
end)
observe("vida", function()
    local last = humanoid.Health
    log("VIDA INICIAL", tostring(last))
    return humanoid.HealthChanged:Connect(function(current)
        log("VIDA LOCAL", string.format("%.1f -> %.1f", last, current))
        last = current
    end)
end)
observe("entrada", function()
    return input.InputBegan:Connect(function(key, processed)
        if key.KeyCode == Enum.KeyCode.F8 then
            session:Destroy()
        elseif key.KeyCode == Enum.KeyCode.F then
            log("F MANUAL", "entrada processada pela interface: " .. tostring(processed))
        elseif key.UserInputType == Enum.UserInputType.MouseButton1 then
            log("CLIQUE", "entrada processada pela interface: " .. tostring(processed))
        end
    end)
end)
observe("troca de personagem", function()
    return me.CharacterRemoving:Connect(function(removed)
        if removed == character then session:Destroy() end
    end)
end)
task.delay(60, function()
    if active then session:Destroy() end
end)
