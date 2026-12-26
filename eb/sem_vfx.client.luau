-- LocalScript em StarterPlayer > StarterPlayerScripts.
-- Para efeitos personalizados, aplique a tag "VFX" à peça, decal, luz ou GUI visual.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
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
    if active[obj] then return end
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

CollectionService:GetInstanceAddedSignal("VFX"):Connect(function(obj)
    if inScope(obj) then apply(obj) end
end)
CollectionService:GetInstanceRemovedSignal("VFX"):Connect(function(obj)
    if not propertiesFor(obj) then release(obj) end
end)

for _, root in ipairs(roots) do
    root.DescendantAdded:Connect(apply)
    root.DescendantRemoving:Connect(release)
    for _, obj in ipairs(root:GetDescendants()) do apply(obj) end
end
