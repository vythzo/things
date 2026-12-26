-- Execute este arquivo diretamente no cliente, com a partida aberta.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Ao atualizar durante a partida, deixe o painel antigo restaurar os efeitos primeiro.
local oldPanel = playerGui:FindFirstChild("EB_SemVFX")
if oldPanel and oldPanel:IsA("ScreenGui") then
    oldPanel:Destroy()
    task.wait()
end

-- O marcador pertence ao jogador e sobrevive ao respawn sem criar interface.
if player:FindFirstChild("EB_SemVFX_Ativo") then return end
local marker = Instance.new("Folder")
marker.Name = "EB_SemVFX_Ativo"
marker.Parent = player

local running = true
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
    if not running or active[obj] then return end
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

local function shutdown()
    if not running then return end
    running = false
    for _, connection in ipairs(connections) do connection:Disconnect() end
    for obj in pairs(active) do release(obj) end
    marker:Destroy()
end

connect(UserInputService.InputBegan, function(input)
    if input.KeyCode == Enum.KeyCode.F8 then shutdown() end
end)

connect(CollectionService:GetInstanceAddedSignal("VFX"), function(obj)
    if running and inScope(obj) then apply(obj) end
end)
connect(CollectionService:GetInstanceRemovedSignal("VFX"), function(obj)
    if active[obj] and not propertiesFor(obj) then release(obj) end
end)
for _, root in ipairs(roots) do
    connect(root.DescendantAdded, apply)
    connect(root.DescendantRemoving, release)
end

for _, root in ipairs(roots) do
    for _, obj in ipairs(root:GetDescendants()) do apply(obj) end
end
