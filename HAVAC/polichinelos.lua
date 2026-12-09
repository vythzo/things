local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local ok, virtual = pcall(function()
    return UIS:CreateVirtualInput()
end)

if not ok or not virtual then
    warn("VirtualInput indisponível nesta sessão de teste.")
    return
end

local previous = playerGui:FindFirstChild("PolichinelosTest")
if previous then previous:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "PolichinelosTest"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(245, 108)
frame.Position = UDim2.new(0, 18, 0.5, -54)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local function button(name, x, y, w, h)
    local b = Instance.new("TextButton")
    b.Text = name
    b.Position = UDim2.fromOffset(x, y)
    b.Size = UDim2.fromOffset(w, h)
    b.BackgroundColor3 = Color3.fromRGB(48, 48, 56)
    b.TextColor3 = Color3.fromRGB(240, 240, 240)
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 14
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    return b
end

local toggle = button("Auto Polichinelos: OFF", 10, 10, 225, 40)
local minus = button("-", 10, 60, 42, 36)
local plus = button("+", 193, 60, 42, 36)
local label = Instance.new("TextLabel")
label.Position = UDim2.fromOffset(56, 60)
label.Size = UDim2.fromOffset(133, 36)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.fromRGB(240, 240, 240)
label.Font = Enum.Font.Gotham
label.TextSize = 14
label.Parent = frame

local enabled = false
local interval = 150
local nextKey = Enum.KeyCode.Q
local function refresh()
    toggle.Text = "Auto Polichinelos: " .. (enabled and "ON" or "OFF")
    toggle.BackgroundColor3 = enabled and Color3.fromRGB(35, 110, 65) or Color3.fromRGB(48, 48, 56)
    label.Text = interval .. " ms"
end

toggle.Activated:Connect(function()
    enabled = not enabled
    nextKey = Enum.KeyCode.Q
    refresh()
end)
minus.Activated:Connect(function()
    interval = math.max(30, interval - 10)
    refresh()
end)
plus.Activated:Connect(function()
    interval = math.min(2000, interval + 10)
    refresh()
end)

refresh()
while gui.Parent do
    if enabled and not UIS:GetFocusedTextBox() then
        local key = nextKey
        local sent, err = pcall(function()
            virtual:SendKey(true, key, false)
            task.wait(0.02)
            virtual:SendKey(false, key, false)
        end)
        if sent then
            nextKey = key == Enum.KeyCode.Q and Enum.KeyCode.E or Enum.KeyCode.Q
        else
            enabled = false
            refresh()
            warn("Falha no teste QTE:", err)
        end
        task.wait(math.max(0.01, interval / 1000 - 0.02))
    else
        task.wait(0.05)
    end
end
