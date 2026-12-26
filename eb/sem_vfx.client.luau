-- Execute este arquivo diretamente no cliente, com a partida aberta.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local existing = playerGui:FindFirstChild("EB_SemVFX")
if existing then return end

local gui = Instance.new("ScreenGui")
gui.Name = "EB_SemVFX"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(1, 0)
panel.Position = UDim2.new(1, -16, 0, 12)
panel.Size = UDim2.fromOffset(180, 36)
panel.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel)

local function button(text, x, width)
    local item = Instance.new("TextButton")
    item.Text = text
    item.Position = UDim2.fromOffset(x, 0)
    item.Size = UDim2.fromOffset(width, 36)
    item.Font = Enum.Font.GothamMedium
    item.TextSize = 13
    item.TextColor3 = Color3.fromRGB(244, 243, 240)
    item.BackgroundTransparency = 1
    item.Parent = panel
    return item
end

local toggle = button("Filtro VFX ligado", 0, 144)
local close = button("×", 144, 36)
local enabled = false
local connections = {}
local roots = {workspace, Lighting, playerGui}

local disabled = {Enabled = false}
local invisible = {Visible = false}
local hiddenParticles = {Enabled = false, Transparency = NumberSequence.new(1)}
local native = {
    ParticleEmitter = hiddenParticles,
    ParticleEmitter2D = hiddenParticles,
    Trail = disabled,
    Beam = disabled,
    Smoke = disabled,
    Fire = disabled,
    Sparkles = disabled,
    Highlight = disabled,
    Clouds = disabled,
    Explosion = invisible,
    ForceField = invisible,
    Atmosphere = {Density = 0, Haze = 0, Glare = 0},
}

local active = {}

local function propertiesFor(obj)
    local props = native[obj.ClassName]
    if props then return props end
    if obj:IsA("PostEffect") then return disabled end
    if CollectionService:HasTag(obj, "VFX") then
        if obj:IsA("BasePart") then return {LocalTransparencyModifier = 1} end
        if obj:IsA("Decal") then return {Transparency = 1} end
        if obj:IsA("GuiObject") then return invisible end
        if obj:IsA("Light") or obj:IsA("LayerCollector") then return disabled end
    end
end

local function apply(obj)
    if not enabled or active[obj] then return end
    local props = propertiesFor(obj)
    if not props then return end

    local state = {connections = {}, previous = {}}
    active[obj] = state
    for property, target in pairs(props) do
        state.previous[property] = obj[property]
        local function enforce()
            if active[obj] == state and obj[property] ~= target then
                state.previous[property] = obj[property]
                obj[property] = target
            end
        end
        table.insert(state.connections, obj:GetPropertyChangedSignal(property):Connect(enforce))
        enforce()
    end
    if props == hiddenParticles or obj:IsA("Trail") then obj:Clear() end
end

local function release(obj)
    local state = active[obj]
    if not state then return end
    active[obj] = nil
    for _, connection in ipairs(state.connections) do connection:Disconnect() end
    for property, value in pairs(state.previous) do
        if obj[property] ~= value then obj[property] = value end
    end
end

local function inScope(obj)
    for _, root in ipairs(roots) do
        if obj:IsDescendantOf(root) then return true end
    end
    return false
end

local function connect(signal, callback)
    table.insert(connections, signal:Connect(callback))
end

local function setEnabled(value)
    enabled = value
    toggle.Text = enabled and "Filtro VFX ligado" or "Filtro VFX desligado"
    if enabled then
        for _, root in ipairs(roots) do
            for _, obj in ipairs(root:GetDescendants()) do apply(obj) end
        end
    else
        for obj in pairs(active) do release(obj) end
    end
end

connect(CollectionService:GetInstanceAddedSignal("VFX"), function(obj)
    if enabled and inScope(obj) then apply(obj) end
end)
connect(CollectionService:GetInstanceRemovedSignal("VFX"), function(obj)
    if active[obj] and not propertiesFor(obj) then release(obj) end
end)
for _, root in ipairs(roots) do
    connect(root.DescendantAdded, apply)
    connect(root.DescendantRemoving, release)
end

connect(toggle.Activated, function() setEnabled(not enabled) end)
connect(close.Activated, function() gui:Destroy() end)
connect(gui.Destroying, function()
    enabled = false
    for _, connection in ipairs(connections) do connection:Disconnect() end
    for obj in pairs(active) do release(obj) end
end)

setEnabled(true)
