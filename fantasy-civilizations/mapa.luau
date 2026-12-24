-- Menu do cliente. Cole o arquivo inteiro em uma única execução.
local RADIUS = 250 -- studs do centro até a borda
local INTERVAL = 0.25
-- Convenções reconhecidas. Acrescente tags confirmadas pelo diagnóstico.
local categories = {
    animal = "creature", creature = "creature", criatura = "creature",
    wildlife = "creature", boss = "boss", chefe = "boss",
}

local players = game:GetService("Players")
local input = game:GetService("UserInputService")
local me = players.LocalPlayer
local host = me and me:FindFirstChildOfClass("PlayerGui")
if not host then print("[Mapa] PlayerGui indisponível.") return end

local function service(name)
    local ok, result = pcall(function() return game:GetService(name) end)
    if ok then return result end
end

local previous = host:FindFirstChild("MenuAnaliseFC")
if previous then previous:Destroy() end

local rgb = Color3.fromRGB
local panel, bar, ink = rgb(29, 36, 40), rgb(43, 53, 57), rgb(236, 240, 231)
local colors = {self = rgb(255, 247, 189), player = rgb(124, 208, 255),
    creature = rgb(254, 187, 103), boss = rgb(255, 117, 130)}

local function create(class, parent, properties)
    local obj = Instance.new(class)
    for key, value in pairs(properties) do obj[key] = value end
    obj.Parent = parent
    return obj
end

local function box(parent, position, size, color)
    return create("Frame", parent, {
        Position = position, Size = size, BackgroundColor3 = color, BorderSizePixel = 0,
    })
end

local function label(parent, value, position, size, fontSize, isButton)
    return create(isButton and "TextButton" or "TextLabel", parent, {
        Text = value, Position = position, Size = size, TextSize = fontSize,
        Font = Enum.Font.GothamBold, TextColor3 = ink, BorderSizePixel = 0,
        BackgroundTransparency = 1,
    })
end

local function round(obj, pixels)
    create("UICorner", obj, {CornerRadius = UDim.new(0, pixels)})
end

local at = UDim2.fromOffset
local gui = create("ScreenGui", host, {Name = "MenuAnaliseFC", ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
local menuHeight = 138
local menu = box(gui, at(24, 64), at(250, menuHeight), panel)
menu.ClipsDescendants = true
round(menu, 7)
local header = box(menu, at(0, 0), at(250, 36), bar)
local title = label(header, "Fantasy Civilizations", at(0, 0), at(178, 36), 14)
title.Active = true
local minimize = label(header, "−", at(178, 0), at(36, 36), 20, true)
local close = label(header, "×", at(214, 0), at(36, 36), 20, true)
label(menu, "Mapa", at(12, 44), at(48, 36), 15)
local toggle = label(menu, "", at(186, 50), at(48, 24), 14, true)
toggle.BackgroundTransparency = 0
round(toggle, 12)
local knob = box(toggle, at(4, 3), at(18, 18), ink)
round(knob, 9)

-- Sem uma fonte pré-impacto e uma ação de defesa da build, o controle fica indisponível.
local blockerRow = box(menu, at(0, 85), at(250, 50), panel)
local blockerLabel = label(blockerRow, "Bloqueador", at(16, 0), at(142, 22), 15)
blockerLabel.TextXAlignment = Enum.TextXAlignment.Left
local blockerStatus = label(blockerRow, "Aguardando API de combate", at(16, 22), at(218, 18), 12)
blockerStatus.TextXAlignment = Enum.TextXAlignment.Left
blockerStatus.TextColor3 = rgb(187, 193, 194)
local blockerTrack = box(blockerRow, at(186, 5), at(48, 24), rgb(65, 71, 73))
round(blockerTrack, 12)
local blockerKnob = box(blockerTrack, at(4, 3), at(18, 18), rgb(158, 165, 165))
round(blockerKnob, 9)

local map = box(gui, UDim2.new(1, -12, 1, -12), at(214, 250), panel)
map.AnchorPoint = Vector2.new(1, 1)
map.Visible = false
round(map, 8)
label(map, "N ↑   ·   " .. RADIUS .. " studs até a borda", at(5, 0), at(204, 24), 12)
local field = box(map, at(12, 24), at(190, 190), rgb(32, 52, 46))
field.ClipsDescendants = true
for i = 1, 3 do
    box(field, UDim2.fromScale(i / 4, 0), UDim2.new(0, 1, 1, 0), rgb(54, 79, 66))
    box(field, UDim2.fromScale(0, i / 4), UDim2.new(1, 0, 0, 1), rgb(54, 79, 66))
end
local status = label(map, "", at(4, 214), at(206, 36), 11)
status.TextWrapped = true

local active, closed, generation = false, false, 0
local markers = {}
local function clear()
    for _, marker in pairs(markers) do marker:Destroy() end
    markers = {}
end

local function position(obj)
    if not obj or not obj.Parent then return nil end
    if obj:IsA("BasePart") then return obj.Position end
    if obj:IsA("Model") and obj:FindFirstChildWhichIsA("BasePart", true) then
        return obj:GetPivot().Position
    end
end

local function avatar(player)
    local model = player.Character
    local root = model and model:FindFirstChild("HumanoidRootPart")
    return root and root:IsA("BasePart") and root.Position or nil
end

local glyphs = {self = "●", player = "●", creature = "■", boss = "▲"}
local function mark(seen, id, kind, pos, origin)
    local nx, ny = (pos.X-origin.X)/RADIUS, (pos.Z-origin.Z)/RADIUS
    if not (math.abs(nx) <= 1 and math.abs(ny) <= 1) then return end
    seen[id] = true
    local marker = markers[id]
    if not marker then
        marker = label(field, "", at(0, 0), at(16, 16), 16)
        marker.AnchorPoint = Vector2.new(0.5, 0.5)
        markers[id] = marker
    end
    marker.Text = glyphs[kind]
    marker.TextColor3 = colors[kind]
    marker.ZIndex = kind == "self" and 4 or (kind == "boss" and 3 or 2)
    marker.Position = UDim2.fromScale((nx+1)/2, (ny+1)/2)
end

-- Os NPCs precisam de uma tag publicada e de uma posição na cena acessível.
-- Não enumera peças do mapa nem procura remotes.
local world, tags, matched, npcs
local function refreshNPCs()
    local fresh, recognized = {}, {}
    for _, tag in ipairs(tags:GetAllTags()) do
        local kind = categories[string.lower(tag)]
        if kind then
            table.insert(recognized, tag)
            for _, obj in ipairs(tags:GetTagged(tag)) do
                if obj:IsDescendantOf(world) and (obj:IsA("Model") or obj:IsA("BasePart")) then
                    if kind == "boss" or not fresh[obj] then fresh[obj] = kind end
                end
            end
        end
    end
    table.sort(recognized)
    npcs, matched = fresh, recognized
end

local function diagnostic()
    print("[Mapa] Referência: centro = seu avatar; norte = -Z; leste = +X.")
    print("[Mapa] Workspace:", world and "disponível" or "indisponível")
    if tags then
        local ok, names = pcall(function() return tags:GetAllTags() end)
        if ok then
            table.sort(names)
            print("[Mapa] Tags publicadas:", #names, table.concat(names, ", ", 1, math.min(80, #names)))
        else
            print("[Mapa] Listagem de tags indisponível:", names)
        end
    else
        print("[Mapa] CollectionService indisponível.")
    end
    local ok, pos = pcall(avatar, me)
    print("[Mapa] Posição do seu personagem:", ok and pos and "disponível" or "indisponível")
    -- Nomes de interfaces acessíveis ajudam a localizar um mapa nativo, se existir.
    local listed, result = pcall(function()
        local found = {}
        for _, obj in ipairs(host:GetDescendants()) do
            local name = string.lower(obj.Name)
            if not obj:IsDescendantOf(gui) and (name:find("map", 1, true) or name:find("radar", 1, true)) then
                table.insert(found, obj:GetFullName())
                if #found == 12 then break end
            end
        end
        return table.concat(found, " | ")
    end)
    if listed and result ~= "" then print("[Mapa] Interfaces candidatas:", result) end
end

local function update()
    local origin = avatar(me)
    if not origin then
        clear()
        status.Text = "Aguardando posição do seu personagem"
        return
    end
    local seen = {}
    mark(seen, me, "self", origin, origin)
    for _, player in ipairs(players:GetPlayers()) do
        if player ~= me then
            local ok, pos = pcall(avatar, player)
            if ok and pos then mark(seen, player, "player", pos, origin) end
        end
    end
    for obj, kind in pairs(npcs) do
        local ok, pos = pcall(position, obj)
        if ok and pos then mark(seen, obj, kind, pos, origin) end
    end
    for id, marker in pairs(markers) do
        if not seen[id] then marker:Destroy() markers[id] = nil end
    end
    status.Text = #matched > 0 and "● Jogador    ■ Criatura    ▲ Boss"
        or "● Jogadores  ·  Sem fonte de criaturas"
end

local function setActive(on)
    generation = generation + 1
    local token = generation
    active, map.Visible = on, on
    toggle.BackgroundColor3 = on and rgb(55, 150, 108) or rgb(82, 89, 92)
    knob.Position = at(on and 26 or 4, 3)
    clear()
    if not on then return end
    world, tags = service("Workspace"), service("CollectionService")
    npcs, matched = {}, {}
    diagnostic()
    local canReadTags = world ~= nil and tags ~= nil
    local function tickMap()
        local cycle = 0
        while not closed and active and generation == token do
            if canReadTags and cycle % 8 == 0 then
                local ok, err = pcall(refreshNPCs)
                if not ok then
                    print("[Mapa] Fonte de criaturas indisponível:", err)
                    canReadTags, npcs, matched = false, {}, {}
                end
            end
            local ok, err = pcall(update)
            if not ok then
                clear()
                status.Text = "Leitura indisponível. Veja [Mapa] no console."
                print("[Mapa] Falha ao ler posições:", err)
                return
            end
            cycle = cycle + 1
            task.wait(INTERVAL)
        end
    end
    task.spawn(tickMap)
end

setActive(false)
toggle.Activated:Connect(function() setActive(not active) end)
local collapsed = false
minimize.Activated:Connect(function()
    collapsed = not collapsed
    menu.Size = at(250, collapsed and 36 or menuHeight)
    toggle.Visible = not collapsed
    blockerRow.Visible = not collapsed
    minimize.Text = collapsed and "+" or "−"
end)

local dragging, start, origin
title.InputBegan:Connect(function(event)
    local kind = event.UserInputType
    if not dragging and (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch) then
        dragging, start, origin = event, event.Position, menu.Position
    end
end)
local moving = input.InputChanged:Connect(function(event)
    if not dragging then return end
    if dragging.UserInputType == Enum.UserInputType.Touch then
        if event ~= dragging then return end
    elseif event.UserInputType ~= Enum.UserInputType.MouseMovement then return end
    local delta, bounds = event.Position - start, gui.AbsoluteSize
    menu.Position = at(
        math.clamp(origin.X.Offset + delta.X, 0, math.max(0, bounds.X - 250)),
        math.clamp(origin.Y.Offset + delta.Y, 0, math.max(0, bounds.Y - 36))
    )
end)
local release = input.InputEnded:Connect(function(event)
    if event == dragging or (dragging and dragging.UserInputType == Enum.UserInputType.MouseButton1
        and event.UserInputType == Enum.UserInputType.MouseButton1) then dragging = nil end
end)
gui.Destroying:Connect(function()
    closed = true
    moving:Disconnect()
    release:Disconnect()
end)
close.Activated:Connect(function() gui:Destroy() end)
