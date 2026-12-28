-- Execute no cliente com o painel Clone Works à vista.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local name = "CloneWorksControls"
if playerGui:FindFirstChild(name) then return end

local ok, input = pcall(function()
    local device = UIS:CreateVirtualInput()
    device.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
    return device
end)
if not ok or not input then
    warn("[Clone Works] Entrada virtual indisponível neste cliente: " .. tostring(input))
    return
end

local gui = Instance.new("ScreenGui")
gui.Name = name
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = playerGui
local toggle = Instance.new("TextButton")
toggle.Size = UDim2.fromOffset(178, 30)
toggle.Position = UDim2.fromOffset(8, 8)
toggle.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
toggle.TextColor3 = Color3.fromRGB(245, 245, 245)
toggle.Font = Enum.Font.GothamMedium
toggle.TextSize = 12
toggle.Text = "Clone Works • ligado"
toggle.Parent = gui
Instance.new("UICorner", toggle)

local connections, textWatches, targets = {}, {}, {}
local running, enabled, focused = true, true, true
local nextG = os.clock() + 20
local heldG, heldMouse = false, nil
local lastClick = {tap = -math.huge, drop = -math.huge, claim = -math.huge}

local function connect(signal, fn)
    table.insert(connections, signal:Connect(fn))
end

local function classify(text)
    local s = text:gsub("<[^>]+>", ""):match("^%s*(.-)%s*$"):upper()
    if s:match("^TAP!*$") then return "tap" end
    if s:match("^DROP!*$") then return "drop" end
    if s == "CLAIM" or s:match("^CLAIM%s+%$?[%d][%d%.,%sKMBDT]*$") then return "claim" end
end

local function watch(obj)
    if textWatches[obj] or not (obj:IsA("TextButton") or obj:IsA("TextLabel")) then return end
    if obj:IsDescendantOf(gui) then return end
    local function refresh()
        targets[obj] = classify(obj.Text)
    end
    textWatches[obj] = obj:GetPropertyChangedSignal("Text"):Connect(refresh)
    refresh()
end

local function unwatch(obj)
    if textWatches[obj] then textWatches[obj]:Disconnect() end
    textWatches[obj], targets[obj] = nil, nil
end

local function green(color)
    return color.G > 0.40 and color.G > color.R * 1.3 and color.G > color.B * 1.15
end

local function readySurface(label, button)
    local obj = label
    while obj and obj:IsA("GuiObject") do
        if (obj:IsA("ImageButton") or obj:IsA("ImageLabel")) and obj.ImageTransparency < 0.5 and green(obj.ImageColor3) then return true end
        if obj.BackgroundTransparency < 0.5 then return green(obj.BackgroundColor3) end
        if obj == button then break end
        obj = obj.Parent
    end
    return false
end

-- Direita e baixo no plano da face, nas coordenadas locais da peça.
local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
local faces = {
    Front = {-X, -Y}, Back = {X, -Y}, Right = {-Z, -Y},
    Left = {Z, -Y}, Top = {X, Z}, Bottom = {X, -Z},
}
local function worldPoint(layer, center, camera)
    local part = layer.Adornee or layer.Parent
    local anchor
    if part and part:IsA("Attachment") then anchor, part = part.WorldPosition, part.Parent end
    if not part or not part:IsA("BasePart") then return end
    local size = layer.AbsoluteSize
    if size.X <= 0 or size.Y <= 0 then return end
    local localPoint = center - layer.AbsolutePosition
    local pos
    if layer:IsA("SurfaceGui") then
        local normal = Vector3.FromNormalId(layer.Face)
        local axes = faces[layer.Face.Name]
        local faceCenter = normal * part.Size * 0.5
        local cf = part.CFrame
        if (cf:PointToObjectSpace(camera.CFrame.Position) - faceCenter):Dot(normal) <= 0 then return end
        pos = cf:PointToWorldSpace(faceCenter
            + axes[1] * math.abs(axes[1]:Dot(part.Size)) * (localPoint.X / size.X - 0.5)
            + axes[2] * math.abs(axes[2]:Dot(part.Size)) * (localPoint.Y / size.Y - 0.5))
    elseif layer:IsA("BillboardGui") then
        pos = (anchor or part.Position) + layer.StudsOffsetWorldSpace + camera.CFrame:VectorToWorldSpace(layer.StudsOffset)
    else
        return
    end
    local delta = pos - camera.CFrame.Position
    local distance = delta.Magnitude
    if layer.MaxDistance > 0 and distance > layer.MaxDistance then return end
    if not layer.AlwaysOnTop then
        local ray = workspace:Raycast(camera.CFrame.Position, delta)
        if ray and ray.Instance ~= part then return end
    end
    local p, visible = camera:WorldToScreenPoint(pos)
    if not visible or p.Z <= 0 then return end
    local screen = Vector2.new(p.X, p.Y)
    if layer:IsA("BillboardGui") then
        screen = screen + localPoint - size / 2 + Vector2.new(layer.SizeOffset.X * size.X, -layer.SizeOffset.Y * size.Y)
    end
    return screen, distance
end

local function targetPoint(label, kind, camera)
    local center = label.AbsolutePosition + label.AbsoluteSize / 2
    local node, button = label, nil
    if label.AbsoluteSize.X <= 0 or label.AbsoluteSize.Y <= 0 or label.TextTransparency >= 1 then return end
    while node and not node:IsA("LayerCollector") do
        if node:IsA("GuiObject") then
            if not node.Visible then return end
            if node.ClipsDescendants then
                local offset = center - node.AbsolutePosition
                if offset.X < 0 or offset.Y < 0 or offset.X > node.AbsoluteSize.X or offset.Y > node.AbsoluteSize.Y then return end
            end
            if node:IsA("GuiButton") then
                if not node.Active or not node.Interactable then return end
                button = node
            end
        end
        node = node.Parent
    end
    if not node or not node.Enabled then return end
    if kind == "claim" and not readySurface(label, button) then return end
    local pt, distance
    if node:IsA("ScreenGui") then
        pt, distance = center, 0
    else
        pt, distance = worldPoint(node, center, camera)
    end
    if not pt then return end
    -- Evite clicar através de outro botão ou de uma janela sobre o painel.
    local hits = playerGui:GetGuiObjectsAtPosition(pt.X, pt.Y)
    for _, obj in ipairs(hits) do
        if obj == label or obj == button or (button and obj:IsDescendantOf(button)) then break end
        if obj:IsA("GuiButton") or (obj.Active and obj:IsA("GuiObject") and not label:IsDescendantOf(obj)) then return end
    end
    return pt, distance
end

local function release()
    if heldMouse then
        input:SendMouseButton(heldMouse, Enum.UserInputType.MouseButton1, false, 0)
        heldMouse = nil
    end
    if heldG then
        input:SendKey(false, Enum.KeyCode.G, false)
        heldG = false
    end
end

local function stop()
    if not running then return end
    running = false
    for _, c in ipairs(connections) do c:Disconnect() end
    for obj in pairs(textWatches) do unwatch(obj) end
    pcall(release)
    gui:Destroy()
end

local function step()
    release()
    if not enabled or not focused or UIS:GetFocusedTextBox() or GuiService.MenuIsOpen then return end
    local now = os.clock()
    if now >= nextG then
        heldG = true
        input:SendKey(true, Enum.KeyCode.G, false)
        nextG = now + 20
    end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local points, distances = {}, {}
    for label, kind in pairs(targets) do
        if kind ~= "claim" or now - lastClick.claim >= 0.25 then
            local point, distance = targetPoint(label, kind, camera)
            if point and (not distances[kind] or distance < distances[kind]) then
                points[kind], distances[kind] = point, distance
            end
        end
    end
    local kind
    if points.claim then kind = "claim"
    elseif points.tap and (not points.drop or lastClick.tap <= lastClick.drop) then kind = "tap"
    elseif points.drop then kind = "drop" end
    if kind then
        input:SendMousePosition(points[kind])
        heldMouse = points[kind]
        input:SendMouseButton(heldMouse, Enum.UserInputType.MouseButton1, true, 0)
        lastClick[kind] = now
    end
end

for _, root in ipairs({playerGui, workspace}) do
    connect(root.DescendantAdded, watch)
    connect(root.DescendantRemoving, unwatch)
    for _, obj in ipairs(root:GetDescendants()) do watch(obj) end
end
connect(toggle.Activated, function()
    enabled = not enabled
    toggle.Text = enabled and "Clone Works • ligado" or "Clone Works • pausado"
    nextG = os.clock() + 20
    pcall(release)
end)
connect(UIS.WindowFocusReleased, function() focused = false; pcall(release) end)
connect(UIS.WindowFocused, function() focused = true end)
connect(UIS.InputBegan, function(key)
    if key.KeyCode == Enum.KeyCode.End and not UIS:GetFocusedTextBox() then stop() end
end)
connect(gui.Destroying, stop)
connect(RunService.Heartbeat, function()
    local success, reason = pcall(step)
    if not success then
        warn("[Clone Works] Automação interrompida: " .. tostring(reason))
        stop()
    end
end)
