local Players = game:GetService("Players")
local player = Players.LocalPlayer

if not player then
    warn("[Pocket Analyzer] Execute em um contexto de cliente do seu jogo.")
    return
end

local gui = player:WaitForChild("PlayerGui")
local duration = 60
local interval = 0.1
local started = os.clock()
local previous = {}

local function visible(obj)
    if obj.AbsoluteSize.X <= 0 or obj.AbsoluteSize.Y <= 0 then
        return false
    end

    local current = obj
    while current and current ~= gui do
        if current:IsA("GuiObject") and not current.Visible then
            return false
        end
        if current:IsA("ScreenGui") and not current.Enabled then
            return false
        end
        current = current.Parent
    end

    return current == gui
end

print("[Pocket Analyzer] Iniciando observação visual por 60 segundos.")

while os.clock() - started < duration do
    local now = os.clock()
    local current = {}

    for _, obj in ipairs(gui:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            local key = obj.Text:match("^%s*([QqEe])%s*$")
            if key and visible(obj) and obj.TextTransparency < 1 then
                key = string.upper(key)
                local old = previous[obj]
                if old and old.key == key then
                    current[obj] = old
                else
                    current[obj] = {key = key, time = now}
                    print(string.format("[Pocket Analyzer] %s visível | %.2fs", key, now - started))
                end
            end
        end
    end

    for obj, old in pairs(previous) do
        if not current[obj] or current[obj].key ~= old.key then
            print(string.format("[Pocket Analyzer] %s deixou de aparecer | duração observada: %.2fs", old.key, now - old.time))
        end
    end

    previous = current
    task.wait(interval)
end

print("[Pocket Analyzer] Observação finalizada.")
