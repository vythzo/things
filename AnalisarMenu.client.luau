-- LocalScript: StarterPlayer > StarterPlayerScripts
local Players = game:GetService("Players")
local input = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local groups = {
    {"Edição de movimento", {"editor de animação", "animation editor", "timeline", "linha do tempo", "keyframe", "keyframes", "gravar pose", "record pose"}},
    {"Partes e poses", {"pose", "poses", "joint", "joints", "articulação", "articulações", "bones"}},
    {"Animações e gestos", {"animation", "animations", "animação", "animações", "emote", "emotes", "gestos"}},
    {"Comandos", {"admin", "comandos", "commands", "console"}},
}

local gui = Instance.new("ScreenGui")
gui.Name = "AnalisadorDeMenus"
gui.ResetOnSpawn = false
gui.DisplayOrder = 25
gui.Parent = playerGui

local report = Instance.new("ScrollingFrame")
report.AnchorPoint = Vector2.new(1, 1)
report.Position = UDim2.new(1, -12, 1, -54)
report.Size = UDim2.new(0.85, 0, 0.36, 0)
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(480, 320)
limit.Parent = report
report.BackgroundColor3 = Color3.fromRGB(28, 32, 44)
report.BorderSizePixel = 0
report.ScrollBarThickness = 5
report.CanvasSize = UDim2.fromOffset(0, 0)
report.AutomaticCanvasSize = Enum.AutomaticSize.Y
report.Visible = false
report.Parent = gui

local result = Instance.new("TextLabel")
result.Position = UDim2.fromOffset(10, 6)
result.Size = UDim2.new(1, -24, 0, 0)
result.AutomaticSize = Enum.AutomaticSize.Y
result.TextWrapped = true
result.TextXAlignment = Enum.TextXAlignment.Left
result.TextYAlignment = Enum.TextYAlignment.Top
result.Font = Enum.Font.Gotham
result.TextSize = 15
result.TextColor3 = Color3.fromRGB(239, 243, 251)
result.BackgroundTransparency = 1
result.Parent = report

local function visible(item)
    local screen = item:FindFirstAncestorWhichIsA("ScreenGui")
    if not screen or not screen.Enabled or screen == gui then return false end
    local camera = workspace.CurrentCamera
    if not camera then return false end
    local pos, size = item.AbsolutePosition, item.AbsoluteSize
    local left, top = math.max(0, pos.X), math.max(0, pos.Y)
    local right = math.min(camera.ViewportSize.X, pos.X + size.X)
    local bottom = math.min(camera.ViewportSize.Y, pos.Y + size.Y)
    local node = item
    while node and node ~= screen do
        if node:IsA("GuiObject") then
            if not node.Visible then return false end
            if node:IsA("CanvasGroup") and node.GroupTransparency == 1 then return false end
            if node.ClipsDescendants then
                local p, s = node.AbsolutePosition, node.AbsoluteSize
                left, top = math.max(left, p.X), math.max(top, p.Y)
                right, bottom = math.min(right, p.X+s.X), math.min(bottom, p.Y+s.Y)
            end
        end
        node = node.Parent
    end
    return right > left and bottom > top
end

local function scan()
    local hits = {}
    for _, item in ipairs(playerGui:GetDescendants()) do
        if (item:IsA("TextButton") or item:IsA("TextLabel")) and item.TextTransparency < 1 and visible(item) then
            local title = item.ContentText:match("^%s*(.-)%s*$")
            if title ~= "" and #title <= 120 then
                local lower = title:lower():gsub("Ç","ç"):gsub("Ã","ã"):gsub("Õ","õ")
                for _, group in ipairs(groups) do
                    for _, word in ipairs(group[2]) do
                        if lower:find("%f[%w]" .. word .. "%f[%W]") then
                            hits[group[1] .. "  ·  " .. title] = true
                            break
                        end
                    end
                end
            end
        end
    end
    local lines = {}
    for line in pairs(hits) do table.insert(lines, line) end
    table.sort(lines)
    result.Text = #lines > 0 and table.concat(lines, "\n\n")
        or "Nenhum texto reconhecido. Abra o menu que deseja analisar e tente de novo."
    report.CanvasPosition = Vector2.zero
end

local toggle = Instance.new("TextButton")
toggle.AnchorPoint = Vector2.new(1, 1)
toggle.Position = UDim2.new(1, -12, 1, -12)
toggle.Size = UDim2.fromOffset(148, 36)
toggle.BackgroundColor3 = Color3.fromRGB(48, 85, 88)
toggle.TextColor3 = Color3.new(1,1,1)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 14
toggle.Text = "Analisar menu"
toggle.Parent = gui
toggle.Activated:Connect(function()
    if not report.Visible then scan() end
    report.Visible = not report.Visible
    toggle.Text = report.Visible and "Fechar relatório" or "Analisar menu"
end)

-- F8 libera o cursor para interagir com o menu.
local cursorLivre = false
local modoAnterior, iconeAnterior
local vinculo = "AnalisadorCursor_" .. game:GetService("HttpService"):GenerateGUID(false)

local function liberarCursor()
    input.MouseBehavior = Enum.MouseBehavior.Default
    input.MouseIconEnabled = true
end

local function restaurarCursor()
    if not cursorLivre then return end
    cursorLivre = false
    runService:UnbindFromRenderStep(vinculo)
    toggle.Modal = false
    input.MouseBehavior = modoAnterior
    input.MouseIconEnabled = iconeAnterior
end

local atalho = input.InputBegan:Connect(function(tecla, processada)
    if processada or tecla.KeyCode ~= Enum.KeyCode.F8 then return end
    if cursorLivre then
        restaurarCursor()
    elseif not input:GetFocusedTextBox() then
        modoAnterior = input.MouseBehavior
        iconeAnterior = input.MouseIconEnabled
        cursorLivre = true
        toggle.Modal = true
        liberarCursor()
        runService:BindToRenderStep(vinculo, Enum.RenderPriority.Last.Value, liberarCursor)
    end
end)

local function limparAtalho()
    atalho:Disconnect()
    restaurarCursor()
end

gui.Destroying:Connect(limparAtalho)
script.Destroying:Connect(limparAtalho)
