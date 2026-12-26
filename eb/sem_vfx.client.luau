-- Execute diretamente no cliente. F8 encerra o filtro até a próxima execução.
local VIEW_DEPTH = 24 -- studs à frente da câmera
local PARTS_PER_FRAME = 128
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Actions = game:GetService("ContextActionService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Ao atualizar durante a partida, deixe o painel antigo restaurar os efeitos primeiro.
local oldPanel = playerGui:FindFirstChild("EB_SemVFX")
if oldPanel and oldPanel:IsA("ScreenGui") then
    oldPanel:Destroy()
    task.wait()
end

-- O marcador pertence ao jogador e sobrevive ao respawn sem criar interface.
if player:FindFirstChild("EB_SemVFX_Ativo") then
    warn("[SemVFX] Já existe um filtro nesta sessão. F8 encerra a instância ativa.")
    return
end
local marker = Instance.new("Folder")
marker.Name = "EB_SemVFX_Ativo"
marker.Parent = player

local running = true
local connections = {}
local roots = {workspace, Lighting, playerGui}

local backdrop = Instance.new("Part")
backdrop.Name = "EB_SemVFX_Fundo"
backdrop.Anchored = true
backdrop.CanCollide = false
backdrop.CanTouch = false
backdrop.CanQuery = false
backdrop.CastShadow = false
backdrop.Material = Enum.Material.SmoothPlastic
backdrop.Color = Color3.new(0, 0, 0)
backdrop.Size = Vector3.new(2048, 2048, 0.1)
local offset = CFrame.new(0, 0, -VIEW_DEPTH - 0.05)

local function positionBackdrop()
    local camera = workspace.CurrentCamera
    if camera then
        backdrop.CFrame = camera:GetRenderCFrame() * offset
        if not backdrop.Parent then backdrop.Parent = workspace end
    elseif backdrop.Parent then
        backdrop.Parent = nil
    end
end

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
    Sky = {CelestialBodiesShown = false, StarCount = 0},
    Lighting = {
        GlobalShadows = false, Brightness = 0, Ambient = Color3.fromRGB(145, 145, 145),
        OutdoorAmbient = Color3.fromRGB(145, 145, 145),
        EnvironmentDiffuseScale = 0, EnvironmentSpecularScale = 0,
    },
    Terrain = {WaterWaveSize = 0, WaterWaveSpeed = 0, WaterReflectance = 0},
    Atmosphere = {Density = 0, Haze = 0, Glare = 0},
}

local active = {}

local function propertiesFor(obj)
    local props = native[obj.ClassName]
    if props then return props end
    if obj:IsA("PostEffect") or obj:IsA("Light") then return disabled end
    if CollectionService:HasTag(obj, "VFX") then
        if obj:IsA("BasePart") then return {LocalTransparencyModifier = 1} end
        if obj:IsA("Decal") then return {Transparency = 1} end
        if obj:IsA("GuiObject") then return invisible end
        if obj:IsA("LayerCollector") then return disabled end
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

-- Peças fora do alcance ficam invisíveis localmente. O raio inclui a geometria
-- de peças grandes cujo centro fica longe, como o piso. Não alteramos a física.
local parts = {}
local index = {}
local cursor = 1

local function restorePart(entry)
    if entry.previous ~= nil then
        if entry.part.LocalTransparencyModifier == 1 then
            entry.part.LocalTransparencyModifier = entry.previous
        end
        entry.previous = nil
    end
end

local function updatePart(entry, eye)
    local part = entry.part
    local distance = (part.Position - eye).Magnitude
    if entry.tagged or distance > VIEW_DEPTH + part.Size.Magnitude * 0.5 then
        local current = part.LocalTransparencyModifier
        if current ~= 1 then
            entry.previous = current
            part.LocalTransparencyModifier = 1
        end
    else
        restorePart(entry)
    end
end

local function added(obj)
    if not running or obj == backdrop then return end
    if obj:IsA("BasePart") and not obj:IsA("Terrain") and obj:IsDescendantOf(workspace) then
        if index[obj] then return end
        local entry = {part = obj, tagged = CollectionService:HasTag(obj, "VFX")}
        table.insert(parts, entry)
        index[obj] = #parts
        return
    end
    apply(obj)
end

local function removed(obj)
    local slot = index[obj]
    if slot then
        restorePart(parts[slot])
        local last = parts[#parts]
        parts[slot] = last
        index[last.part] = slot
        parts[#parts] = nil
        index[obj] = nil
    end
    release(obj)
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
    Actions:UnbindAction("EB_SemVFX_F8")
    RunService:UnbindFromRenderStep("EB_SemVFX_Camera")
    for _, connection in ipairs(connections) do connection:Disconnect() end
    backdrop:Destroy()
    for _, entry in ipairs(parts) do restorePart(entry) end
    for obj in pairs(active) do release(obj) end
    marker:Destroy()
    print("[SemVFX] Encerrado pelo F8.")
end

Actions:BindActionAtPriority("EB_SemVFX_F8", function(_, state)
    if state == Enum.UserInputState.Begin then shutdown() end
    return Enum.ContextActionResult.Pass
end, false, Enum.ContextActionPriority.High.Value + 1, Enum.KeyCode.F8)

connect(UserInputService.InputBegan, function(input)
    if input.KeyCode == Enum.KeyCode.F8 then shutdown() end
end)

connect(CollectionService:GetInstanceAddedSignal("VFX"), function(obj)
    if index[obj] then parts[index[obj]].tagged = true
    elseif running and inScope(obj) then apply(obj) end
end)
connect(CollectionService:GetInstanceRemovedSignal("VFX"), function(obj)
    if index[obj] then parts[index[obj]].tagged = false
    elseif active[obj] and not propertiesFor(obj) then release(obj) end
end)
for _, root in ipairs(roots) do
    connect(root.DescendantAdded, added)
    connect(root.DescendantRemoving, removed)
end

for _, root in ipairs(roots) do
    for _, obj in ipairs(root:GetDescendants()) do added(obj) end
end

apply(Lighting)
positionBackdrop()
RunService:BindToRenderStep("EB_SemVFX_Camera", Enum.RenderPriority.Camera.Value + 1, positionBackdrop)
connect(RunService.Heartbeat, function()
    local camera = workspace.CurrentCamera
    if not running or not camera then return end
    local eye = camera:GetRenderCFrame().Position
    for _ = 1, math.min(PARTS_PER_FRAME, #parts) do
        if cursor > #parts then cursor = 1 end
        updatePart(parts[cursor], eye)
        cursor = cursor + 1
    end
end)
print("[SemVFX] Ativo sem menu. Alcance de " .. VIEW_DEPTH .. " studs. F8 encerra.")
