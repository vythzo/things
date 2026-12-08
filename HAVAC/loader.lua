--[[
--  ______    ______    _____     _   _      _____    ______     _____    _____     _   _     _    _     ____  
-- |  _  \   |  _  \   |_   _|   | \ | |    / ____|  |  ____|   / ____|  |_   _|   | \ | |   | |  | |   / __ \
-- | |_) |   | |_) |     | |     |  \| |   | |       | |__     | (___      | |     |  \| |   | |__| |  | |  | |
-- |  ___/   |    /      | |     | . ` |   | |       |  __|     \___ \     | |     | . ` |   |  __  |  | |  | |
-- | |       | |\ \     _| |_    | |\  |   | |____   | |____    ____) |   _| |_    | |\  |   | |  | |  | |__| |
-- |_|       |_| \_\   |_____|   |_| \_|    \_____|  |______|  |_____/   |_____|   |_| \_|   |_|  |_|   \____/
--
--               HAVAC LOADER          
--]] 

local CONFIG = {
    ownerId = "1155747",
    freeService = "58527",
    premiumService = "68596",
    provider = "lootlabs",
    soucrePlaceId = 135336886725448,
    deltaPlaceId = 73283852203739,
    soucreUrl = "https://api.jnkie.com/api/v1/luascripts/public/11efde1222289881fd91dee0530e4e05d9da5cc55e04e66a22141f6e5c3b4f04/download",
    sdkUrl = "https://jnkie.com/sdk/library.lua",
    logo = "rbxassetid://108617992140495",
    guiName = "HAVACKey",
    cleanupName = "HAVAC_ACCESS_CLEANUP",
    callbackName = "HAVAC_LOADER_AUTHORIZED",
    keyFolder = "HAVAC",
    keyFile = "HAVAC/loader_key.txt",
    discord = "https://discord.gg/havac",
    premium = "Acesso completo · recursos exclusivos do HAVAC Premium.",
    premiumEn = "",
}
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer
local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env[CONFIG.cleanupName]) == "function" then pcall(env[CONFIG.cleanupName]) end
env.SCRIPT_KEY = "KEYLESS"
env.HAVAC_TARGET_KEY = nil
env.UI_CLOSED = false
env.HAVAC_ACCESS_TIER = nil
local function readSavedKey()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return nil end
    local existsOk, exists = pcall(isfile, CONFIG.keyFile)
    if not existsOk or not exists then return nil end
    local readOk, value = pcall(readfile, CONFIG.keyFile)
    if not readOk or type(value) ~= "string" then return nil end
    value = value:match("^%s*(.-)%s*$")
    return value ~= "" and value or nil
end
local function saveKeyLocally(key)
    if type(writefile) ~= "function" or type(readfile) ~= "function" or type(isfile) ~= "function" then return false end
    if type(isfolder) == "function" then
        local ok, exists = pcall(isfolder, CONFIG.keyFolder)
        if not ok or not exists then
            if type(makefolder) ~= "function" or not pcall(makefolder, CONFIG.keyFolder) then return false end
        end
    elseif type(makefolder) == "function" then
        pcall(makefolder, CONFIG.keyFolder)
    end
    return pcall(writefile, CONFIG.keyFile, key)
end
local function deleteSavedKey()
    if type(delfile) == "function" and type(isfile) == "function" then
        local ok, exists = pcall(isfile, CONFIG.keyFile)
        if ok and exists then pcall(delfile, CONFIG.keyFile) end
    elseif type(writefile) == "function" then
        pcall(writefile, CONFIG.keyFile, "")
    end
end
local savedKey = readSavedKey()
local COUNTRY = nil
local IS_PT = true
local PT = {
    ["Key system"] = "ACESSO HAVAC",
    ["Paste your key"] = "Cole sua key",
    ["Get a key, paste it above and press Verify."] = "Cole sua key e valide para descobrir sua versão.",
    ["Verify"] = "Validar",
    ["Get key"] = "Key grátis",
    ["Checking"] = "Verificando",
    ["Verified"] = "Verificada",
    ["Paste a key first."] = "Digite sua key primeiro.",
    ["Checking the key..."] = "Consultando HAVAC PREMIUM e HVC...",
    ["The key is saved on this device. Next time you go straight in."] = "HAVAC PREMIUM  ·  HVC  ·  acesso automático",
    ["Key accepted. Loading "] = "Key aceita. Carregando ",
    ["Getting..."] = "Gerando...",
    ["Could not get a key link. Try again."] = "Não foi possível gerar o link. Tente novamente.",
    ["Key link copied. Open it in your browser."] = "Link HVC copiado. Abra no navegador.",
    ["Copied"] = "Copiado",
    ["Your executor can't copy: the link is in the box above."] = "Link gerado. Copie o conteúdo do campo.",
    ["Discord"] = "Discord",
}
local function T(s) return PT[s] or s end
local function notify(message)
    pcall(function() StarterGui:SetCore("SendNotification", {Title = "HAVAC", Text = message, Duration = 4}) end)
end
if game.PlaceId ~= CONFIG.soucrePlaceId and game.PlaceId ~= CONFIG.deltaPlaceId then
    notify("Este mapa ainda não é compatível com o HAVAC Loader.")
    return
end

if game.PlaceId == CONFIG.soucrePlaceId then
    -- EB do Soucre
    env.HAVAC_MAP_ROUTE = "soucre"
    env.HAVAC_ACCESS_TIER = "free"
    env.HAVAC_TARGET_KEY = "KEYLESS"
    env.SCRIPT_KEY = "KEYLESS"

    task.defer(function()
        local httpOk, source = pcall(function() return game:HttpGet(CONFIG.soucreUrl) end)
        if not httpOk or type(source) ~= "string" or source == "" then
            warn("[HAVAC] Não foi possível baixar o script do EB do Soucre: " .. tostring(source))
            return
        end
        if type(loadstring) ~= "function" then
            warn("[HAVAC] Este executor não oferece loadstring.")
            return
        end
        local compileOk, chunk, compileError = pcall(loadstring, source)
        if not compileOk or type(chunk) ~= "function" then
            warn("[HAVAC] Erro ao compilar o script do EB do Soucre: " .. tostring(compileError or chunk))
            return
        end
        local runOk, runError = pcall(chunk)
        if not runOk then warn("[HAVAC] Erro ao executar o EB do Soucre: " .. tostring(runError)) end
    end)
    return
end
env.HAVAC_MAP_ROUTE = "delta"
local entry = {name = "Exército Brasileiro RP"}
local PREVIEW = false
local savedErr = nil
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local C = {
    deep = Color3.fromRGB(16, 16, 17), card = Color3.fromRGB(25, 25, 26), alt = Color3.fromRGB(41, 41, 42),
    hover = Color3.fromRGB(52, 52, 53), border = Color3.fromRGB(63, 63, 65), low = Color3.fromRGB(47, 47, 49),
    text = Color3.fromRGB(236, 236, 240), dim = Color3.fromRGB(140, 140, 150), mute = Color3.fromRGB(84, 84, 90),
    ok = Color3.fromRGB(110, 220, 130), warn = Color3.fromRGB(240, 190, 110), err = Color3.fromRGB(240, 110, 130),
    gold = Color3.fromRGB(245, 200, 90), purple = Color3.fromRGB(178, 105, 255), orange = Color3.fromRGB(255, 166, 77),
}
local F = {
    bold = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
    medium = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
    regular = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular),
}
local ICON = {
    logo = 108617992140495, shield = 13780781482, play = 8517323802, copy = 85360060654230, globe = 121176334529781,
    target = 107058246184363, check = 13289068631,
}
local function New(class, props)
    local o = Instance.new(class)
    for k, v in pairs(props) do if k ~= "Parent" then o[k] = v end end
    if props.Parent then o.Parent = props.Parent end
    return o
end
local function round(p, r) return New("UICorner", { CornerRadius = UDim.new(0, r), Parent = p }) end
local function stroke(p, c) return New("UIStroke", { Color = c, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p }) end
local function tween(o, props, t, style)
    local tw = TweenService:Create(o, TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end
local function icon(parent, name, size, color)
    local img = New("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.new(0, size, 0, size), ScaleType = Enum.ScaleType.Fit,
        Image = "rbxthumb://type=Asset&id=" .. ICON[name] .. "&w=150&h=150", Parent = parent })
    if color then img.ImageColor3 = color end
    return img
end
local function ripple(btn, color)
    local abs, size = btn.AbsolutePosition, btn.AbsoluteSize
    if size.X <= 0 or size.Y <= 0 then return end
    local m = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
    local host = New("CanvasGroup", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5, Parent = btn })
    round(host, 10)
    local dot = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = color, BackgroundTransparency = 0.75,
        Position = UDim2.fromScale(math.clamp((m.X - abs.X) / size.X, 0, 1), math.clamp((m.Y - abs.Y) / size.Y, 0, 1)),
        Size = UDim2.fromScale(0, 0), BorderSizePixel = 0, Parent = host })
    New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
    New("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Width, Parent = dot })
    tween(dot, { Size = UDim2.fromScale(2.4, 2.4), BackgroundTransparency = 1 }, 0.55, Enum.EasingStyle.Quad)
    task.delay(0.6, function() host:Destroy() end)
end
local gui = New("ScreenGui", { Name = CONFIG.guiName, ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 1000,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
if not pcall(function() gui.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") end) then
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end
local conns = {}
local function track(c) conns[#conns + 1] = c; return c end
local touchOnly = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local dim = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1,
    BorderSizePixel = 0, Parent = gui })
local W, H = 380, 278
local shadows = {}
for i, a in ipairs({ 0.72, 0.84, 0.92 }) do
    local sh = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1,
        BorderSizePixel = 0, Parent = gui })
    round(sh, 18 + i * 6)
    shadows[i] = { frame = sh, alpha = a, grow = i * 14 }
end
local win = New(touchOnly and "Frame" or "CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(0, W, 0, H), BackgroundColor3 = C.deep, BorderSizePixel = 0, Parent = gui })
if not touchOnly then win.GroupTransparency = 1 end
round(win, 16)
local scale = New("UIScale", { Scale = 0.9, Parent = win })
track(RunService.RenderStepped:Connect(function()
    local abs = win.AbsoluteSize
    local seen = win.Visible and (touchOnly and 0 or win.GroupTransparency) or 1
    for _, sh in ipairs(shadows) do
        sh.frame.Position = win.Position + UDim2.fromOffset(0, 10)
        sh.frame.Size = UDim2.fromOffset(abs.X + sh.grow, abs.Y + sh.grow)
        sh.frame.BackgroundTransparency = sh.alpha + (1 - sh.alpha) * seen
    end
end))
local sheenTop = New("Frame", { Size = UDim2.new(1, 0, 0, 110), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.955,
    BorderSizePixel = 0, ZIndex = 0, Parent = win })
New("UIGradient", { Rotation = 90, Parent = sheenTop, Transparency = NumberSequence.new(0, 1) })
for i = 1, 9 do
    local d = New("Frame", { Size = UDim2.fromOffset(2, 2), BackgroundColor3 = C.text, BackgroundTransparency = 0.82, BorderSizePixel = 0,
        ZIndex = 0, Parent = win })
    round(d, 1)
    task.spawn(function()
        task.wait(i * 0.45)
        while d.Parent do
            local x, t = math.random(10, 90) / 100, math.random(55, 95) / 10
            d.Position = UDim2.new(x, 0, 1, 4)
            d.BackgroundTransparency = 0.75 + math.random() * 0.15
            tween(d, { Position = UDim2.new(x + (math.random() - 0.5) * 0.12, 0, 0, -6), BackgroundTransparency = 1 }, t, Enum.EasingStyle.Sine)
            task.wait(t)
        end
    end)
end
local cam = workspace.CurrentCamera
local fit = (cam and cam.ViewportSize.X < W + 32) and (cam.ViewportSize.X - 32) / W or 1
local border = stroke(win, Color3.new(1, 1, 1))
local glint = New("UIGradient", { Parent = border, Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, C.border), ColorSequenceKeypoint.new(0.38, C.border), ColorSequenceKeypoint.new(0.5, C.text),
    ColorSequenceKeypoint.new(0.62, C.border), ColorSequenceKeypoint.new(1, C.border) }) })
track(RunService.RenderStepped:Connect(function() glint.Rotation = (os.clock() * 40) % 360 end))
local tile = New("Frame", { Position = UDim2.new(0, 20, 0, 20), Size = UDim2.new(0, 36, 0, 36), BackgroundTransparency = 1, Parent = win })
local logo = icon(tile, "logo", 36)
logo.Image = CONFIG.logo
logo.AnchorPoint, logo.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0)
round(logo, 10)
local logoScale = New("UIScale", { Scale = 1, Parent = logo })
track(RunService.RenderStepped:Connect(function() logoScale.Scale = 1 + math.sin(os.clock() * 2.2) * 0.035 end))
track(tile.MouseEnter:Connect(function()
    tween(logo, { Rotation = -12, Size = UDim2.new(0, 39, 0, 39) }, 0.12, Enum.EasingStyle.Quad)
    task.delay(0.12, function() tween(logo, { Rotation = 0, Size = UDim2.new(0, 36, 0, 36) }, 0.6, Enum.EasingStyle.Elastic) end)
end))
local titleLbl = New("TextLabel", { Position = UDim2.new(0, 66, 0, 20), Size = UDim2.new(1, -120, 0, 18), BackgroundTransparency = 1, Text = "HAVAC",
    TextColor3 = C.text, FontFace = F.bold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, Parent = win })
local subLbl = New("TextLabel", { Position = UDim2.new(0, 66, 0, 40), Size = UDim2.new(1, -120, 0, 14), BackgroundTransparency = 1,
    Text = T("Key system") .. (PREVIEW and "  ·  preview" or "  ·  v3") .. (COUNTRY and ("  ·  " .. COUNTRY) or ""),
    TextColor3 = C.dim, FontFace = F.regular, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = win })
local closeBtn = New("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14), Size = UDim2.new(0, 28, 0, 28),
    BackgroundColor3 = C.card, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Parent = win })
round(closeBtn, 8)
local closeX = New("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "×", TextColor3 = C.dim,
    FontFace = F.medium, TextSize = 20, Parent = closeBtn })
local chip = New("Frame", { Position = UDim2.new(0, 20, 0, 70), Size = UDim2.new(0, 0, 0, 24), AutomaticSize = Enum.AutomaticSize.X,
    BackgroundColor3 = C.card, BorderSizePixel = 0, Parent = win })
round(chip, 12)
stroke(chip, C.low)
New("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 11), Parent = chip })
New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = chip })
local live = New("Frame", { Size = UDim2.fromOffset(6, 6), BackgroundColor3 = C.ok, BorderSizePixel = 0, LayoutOrder = 0, Parent = chip })
round(live, 3)
track(RunService.RenderStepped:Connect(function() live.BackgroundTransparency = 0.15 + (math.sin(os.clock() * 3) + 1) * 0.25 end))
icon(chip, "target", 12, C.dim).LayoutOrder = 1
New("TextLabel", { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = entry.name,
    TextColor3 = C.text, FontFace = F.medium, TextSize = 11, LayoutOrder = 2, Parent = chip })
local box = New("Frame", { Position = UDim2.new(0, 20, 0, 106), Size = UDim2.new(1, -40, 0, 42), BackgroundColor3 = C.card,
    BorderSizePixel = 0, Parent = win })
round(box, 10)
local boxStroke = stroke(box, C.low)
local boxIcon = icon(box, "shield", 16, C.dim)
boxIcon.AnchorPoint, boxIcon.Position = Vector2.new(0, 0.5), UDim2.new(0, 13, 0.5, 0)
local input = New("TextBox", { Position = UDim2.new(0, 38, 0, 0), Size = UDim2.new(1, -76, 1, 0), BackgroundTransparency = 1,
    Text = savedKey or "", PlaceholderText = T("Paste your key"), PlaceholderColor3 = C.mute, TextColor3 = C.text, FontFace = F.medium,
    TextSize = 13, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = box })
local spinner = New("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -13, 0.5, 0), Size = UDim2.new(0, 16, 0, 16),
    BackgroundTransparency = 1, Visible = false, Parent = box })
New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = spinner })
local spinStroke = New("UIStroke", { Color = C.text, Thickness = 2, Parent = spinner })
local spinGrad = New("UIGradient", { Parent = spinStroke, Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.55, 0.15), NumberSequenceKeypoint.new(0.56, 1), NumberSequenceKeypoint.new(1, 1) }) })
track(RunService.RenderStepped:Connect(function() if spinner.Visible then spinGrad.Rotation = (os.clock() * 420) % 360 end end))
local boxScale = New("UIScale", { Scale = 1, Parent = box })
local boxGlint = New("UIGradient", { Enabled = false, Parent = boxStroke, Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(140, 140, 140)), ColorSequenceKeypoint.new(0.4, Color3.fromRGB(140, 140, 140)),
    ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.6, Color3.fromRGB(140, 140, 140)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 140, 140)) }) })
track(RunService.RenderStepped:Connect(function() if boxGlint.Enabled then boxGlint.Rotation = (os.clock() * 120) % 360 end end))
track(input.Focused:Connect(function()
    tween(boxStroke, { Color = C.text }); tween(boxIcon, { ImageColor3 = C.text })
    boxGlint.Enabled = true
    tween(boxScale, { Scale = 1.015 }, 0.3, Enum.EasingStyle.Back)
end))
track(input.FocusLost:Connect(function()
    tween(boxStroke, { Color = C.low }); tween(boxIcon, { ImageColor3 = C.dim })
    boxGlint.Enabled = false
    tween(boxScale, { Scale = 1 }, 0.25)
end))
track(input:GetPropertyChangedSignal("Text"):Connect(function()
    boxIcon.Size = UDim2.new(0, 19, 0, 19)
    tween(boxIcon, { Size = UDim2.new(0, 16, 0, 16) }, 0.3, Enum.EasingStyle.Back)
end))
local statusRow = New("Frame", { Position = UDim2.new(0, 22, 0, 158), Size = UDim2.new(1, -44, 0, 30), BackgroundTransparency = 1, Parent = win })
local statusDot = New("Frame", { Position = UDim2.new(0, 0, 0, 4), Size = UDim2.new(0, 6, 0, 6), BackgroundColor3 = C.mute,
    BorderSizePixel = 0, Parent = statusRow })
New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = statusDot })
local status = New("TextLabel", { Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(1, -14, 1, 0), BackgroundTransparency = 1,
    Text = T("Get a key, paste it above and press Verify."), TextColor3 = C.dim, FontFace = F.regular, TextSize = 11, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = statusRow })
local function setStatus(text, color)
    status.Text = text
    status.TextTransparency, status.Position = 1, UDim2.new(0, 14, 0, 5)
    tween(status, { TextTransparency = 0, Position = UDim2.new(0, 14, 0, 0) }, 0.3, Enum.EasingStyle.Quint)
    tween(status, { TextColor3 = color or C.dim })
    tween(statusDot, { BackgroundColor3 = color or C.mute })
    statusDot.Size = UDim2.new(0, 2, 0, 2)
    statusDot.Position = UDim2.new(0, 2, 0, 6)
    tween(statusDot, { Size = UDim2.new(0, 6, 0, 6), Position = UDim2.new(0, 0, 0, 4) }, 0.4, Enum.EasingStyle.Back)
    if color then
        local ring = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 3, 0, 7), Size = UDim2.fromOffset(6, 6),
            BackgroundTransparency = 1, Parent = statusRow })
        round(ring, 10)
        local rs = New("UIStroke", { Color = color, Thickness = 1.5, Parent = ring })
        tween(ring, { Size = UDim2.fromOffset(20, 20) }, 0.6, Enum.EasingStyle.Quint)
        tween(rs, { Transparency = 1 }, 0.6)
        task.delay(0.65, function() ring:Destroy() end)
    end
end
if savedErr then setStatus(T("Saved key: ") .. savedErr, C.warn) end
local row = New("Frame", { Position = UDim2.new(0, 20, 1, -80), Size = UDim2.new(1, -40, 0, 38), BackgroundTransparency = 1, Parent = win })
New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = row })
local function button(text, iconName, primary, order, width)
    local b = New("TextButton", { Size = UDim2.new(width, primary and 0 or -6, 1, 0), LayoutOrder = order, AutoButtonColor = false,
        BackgroundColor3 = primary and C.text or C.card, Text = "", ClipsDescendants = true, Parent = row })
    round(b, 10)
    if not primary then stroke(b, C.low) end
    local inner = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 0, 0, 16),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = b })
    New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder, Parent = inner })
    local ic = icon(inner, iconName, 14, primary and C.deep or C.text)
    local lbl = New("TextLabel", { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
        Text = text, TextColor3 = primary and C.deep or C.text, FontFace = F.medium, TextSize = 13, LayoutOrder = 2, Parent = inner })
    local base = b.BackgroundColor3
    local bs = New("UIScale", { Scale = 1, Parent = b })
    track(b.MouseEnter:Connect(function()
        tween(b, { BackgroundColor3 = primary and C.dim:Lerp(C.text, 0.78) or C.alt })
        tween(bs, { Scale = 1.03 }, 0.25, Enum.EasingStyle.Back)
    end))
    track(b.MouseLeave:Connect(function()
        tween(b, { BackgroundColor3 = base }); tween(bs, { Scale = 1 }, 0.2)
        tween(inner, { Position = UDim2.new(0.5, 0, 0.5, 0) }, 0.25)
    end))
    track(b.MouseEnter:Connect(function() tween(inner, { Position = UDim2.new(0.5, 2, 0.5, 0) }, 0.25, Enum.EasingStyle.Back) end))
    track(b.MouseButton1Down:Connect(function() tween(bs, { Scale = 0.95 }, 0.08) end))
    track(b.MouseButton1Up:Connect(function() tween(bs, { Scale = 1.03 }, 0.3, Enum.EasingStyle.Back) end))
    track(b.Activated:Connect(function()
        ripple(b, primary and C.deep or C.text)
        ic.Size = UDim2.new(0, 11, 0, 11)
        tween(ic, { Size = UDim2.new(0, 14, 0, 14) }, 0.4, Enum.EasingStyle.Back)
    end))
    return b, lbl, ic
end
local hasDiscord = false
local verifyBtn, verifyLbl, verifyIcon = button(T("Verify"), "play", true, 1, hasDiscord and 0.38 or 0.5)
local getBtn, getLbl = button(T("Get key"), "copy", false, 2, hasDiscord and 0.34 or 0.5)
local discordBtn = hasDiscord and button("Discord", "globe", false, 3, 0.28) or nil
local vHalo = New("UIStroke", { Color = C.text, Thickness = 2, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = verifyBtn })
local footer = New("TextLabel", { Position = UDim2.new(0, 20, 1, -30), Size = UDim2.new(1, -40, 0, 14), BackgroundTransparency = 1,
    Text = savedKey and "Key salva neste executor · validando automaticamente" or "A key será salva neste executor após a validação.", TextColor3 = C.mute, FontFace = F.regular, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, Parent = win })
local PREMIUM_H = 58
local premium, showPremium
if CONFIG.premium ~= "" then
    premium = New(touchOnly and "Frame" or "CanvasGroup", { Position = UDim2.new(0, 20, 0, 196), Size = UDim2.new(1, -40, 0, PREMIUM_H - 8),
        BackgroundColor3 = C.card, BorderSizePixel = 0, Visible = false, Parent = win })
    round(premium, 12)
    local pStroke = stroke(premium, Color3.new(1, 1, 1))
    local pGlint = New("UIGradient", { Parent = pStroke, Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.gold:Lerp(C.deep, 0.55)), ColorSequenceKeypoint.new(0.42, C.gold:Lerp(C.deep, 0.55)),
        ColorSequenceKeypoint.new(0.5, C.gold), ColorSequenceKeypoint.new(0.58, C.gold:Lerp(C.deep, 0.55)),
        ColorSequenceKeypoint.new(1, C.gold:Lerp(C.deep, 0.55)) }) })
    track(RunService.RenderStepped:Connect(function() if premium.Visible then pGlint.Rotation = (os.clock() * 70) % 360 end end))
    local star = New("TextLabel", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.new(0, 26, 0, 26),
        BackgroundColor3 = C.gold:Lerp(C.deep, 0.75), Text = "★", TextColor3 = C.gold, FontFace = F.bold, TextSize = 15, Parent = premium })
    round(star, 8)
    New("TextLabel", { Position = UDim2.new(0, 48, 0, 8), Size = UDim2.new(1, -140, 0, 14), BackgroundTransparency = 1, Text = "PREMIUM",
        TextColor3 = C.gold, FontFace = F.bold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = premium })
    New("TextLabel", { Position = UDim2.new(0, 48, 0, 23), Size = UDim2.new(1, -140, 0, 20), BackgroundTransparency = 1, Text = (IS_PT or CONFIG.premiumEn == "") and CONFIG.premium or CONFIG.premiumEn,
        TextColor3 = C.text, FontFace = F.regular, TextSize = 10, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, Parent = premium })
    local buy = New("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 78, 0, 28),
        BackgroundColor3 = C.gold, AutoButtonColor = false, Text = "Discord", TextColor3 = C.deep, FontFace = F.bold, TextSize = 12, Parent = premium })
    round(buy, 8)
    track(buy.MouseEnter:Connect(function() tween(buy, { BackgroundColor3 = C.gold:Lerp(C.text, 0.35) }) end))
    track(buy.MouseLeave:Connect(function() tween(buy, { BackgroundColor3 = C.gold }) end))
    track(buy.Activated:Connect(function()
        ripple(buy, C.deep)
        if CONFIG.discord == "" then return end
        if setclipboard then
            pcall(setclipboard, CONFIG.discord)
            buy.Text = T("Copied")
            notify("Convite do HAVAC copiado. Cole no navegador.")
            task.delay(1.4, function() if buy.Parent then buy.Text = "Discord" end end)
        else
            input.Text = CONFIG.discord
        end
    end))
    premium.ClipsDescendants = true
    local sheen = New("Frame", { Size = UDim2.new(0.35, 0, 1, 0), Position = UDim2.new(-0.4, 0, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.88, BorderSizePixel = 0, ZIndex = 3, Parent = premium })
    New("UIGradient", { Rotation = 20, Parent = sheen, Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) })
    task.spawn(function()
        while premium.Parent do
            if premium.Visible then
                sheen.Position = UDim2.new(-0.4, 0, 0, 0)
                tween(sheen, { Position = UDim2.new(1.1, 0, 0, 0) }, 0.9, Enum.EasingStyle.Sine)
            end
            task.wait(3)
        end
    end)
    local shown = false
    function showPremium()
        if shown then
            pStroke.Thickness = 2.5
            tween(pStroke, { Thickness = 1 }, 0.5, Enum.EasingStyle.Quad)
            return
        end
        shown = true
        tween(win, { Size = UDim2.new(0, W, 0, H + PREMIUM_H) }, 0.4, Enum.EasingStyle.Quint)
        premium.Visible = true
        premium.Position = UDim2.new(0, 20, 0, 208)
        if not touchOnly then premium.GroupTransparency = 1; tween(premium, { GroupTransparency = 0 }, 0.35) end
        tween(premium, { Position = UDim2.new(0, 20, 0, 196) }, 0.5, Enum.EasingStyle.Back)
        star.Rotation = -40
        tween(star, { Rotation = 0 }, 0.7, Enum.EasingStyle.Elastic)
    end
end
do
    local dragging, start, origin
    track(win.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, start, origin = true, i.Position, win.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end))
    track(UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - start
            win.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
        end
    end))
end
local blur = nil
pcall(function()
    blur = Instance.new("BlurEffect")
    blur.Name, blur.Size, blur.Parent = "HAVACKeyBlur", 0, game:GetService("Lighting")
    tween(blur, { Size = 12 }, 0.4)
end)
tween(dim, { BackgroundTransparency = 0.45 }, 0.3)
tween(scale, { Scale = fit }, 0.45, Enum.EasingStyle.Back)
if not touchOnly then tween(win, { GroupTransparency = 0 }, 0.25) end
for i, o in ipairs({ tile, titleLbl, subLbl, closeBtn, chip, box, statusRow, row, footer }) do
    local p = o.Position
    o.Position = p + UDim2.fromOffset(0, 14)
    task.delay(0.04 * i, function() tween(o, { Position = p }, 0.55, Enum.EasingStyle.Quint) end)
end
local finished = false
local function close(success)
    if finished then return end
    finished = true
    if not success then env.UI_CLOSED = true; env.SCRIPT_KEY = nil; env.HAVAC_TARGET_KEY = nil; env.HAVAC_ACCESS_TIER = nil end
    tween(dim, { BackgroundTransparency = 1 }, 0.25)
    if blur then tween(blur, { Size = 0 }, 0.25); task.delay(0.3, function() pcall(function() blur:Destroy() end) end) end
    tween(scale, { Scale = fit * (success and 1.06 or 0.92) }, 0.22, Enum.EasingStyle.Quad)
    if touchOnly then win.Visible = false else tween(win, { GroupTransparency = 1 }, 0.22) end
    task.delay(0.3, function()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        gui:Destroy()
    end)
end
local GLINT = glint.Color
local function glintIn(color)
    glint.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C.border), ColorSequenceKeypoint.new(0.38, C.border),
        ColorSequenceKeypoint.new(0.5, color), ColorSequenceKeypoint.new(0.62, C.border), ColorSequenceKeypoint.new(1, C.border) })
end
local function shake()
    local p = win.Position
    tween(boxStroke, { Color = C.err }, 0.1)
    glintIn(C.err)
    input.TextColor3 = C.err
    tween(input, { TextColor3 = C.text }, 0.8)
    task.delay(0.9, function() if not finished then glint.Color = GLINT end end)
    for _, dx in ipairs({ -10, 9, -7, 5, -3, 0 }) do
        tween(win, { Position = UDim2.new(p.X.Scale, p.X.Offset + dx, p.Y.Scale, p.Y.Offset) }, 0.05, Enum.EasingStyle.Sine)
        task.wait(0.05)
    end
    task.delay(0.6, function() tween(boxStroke, { Color = input:IsFocused() and C.dim or C.low }, 0.4) end)
end
local busy = false
track(RunService.RenderStepped:Connect(function()
    local want = not busy and not finished and #input.Text:gsub("%s", "") >= 6
    vHalo.Transparency = want and (0.45 + (math.sin(os.clock() * 4) + 1) * 0.25) or 1
end))
local function setBusy(on)
    busy = on
    spinner.Visible = on
    verifyLbl.Text = on and T("Checking") or T("Verify")
    if on then
        task.spawn(function()
            local n = 0
            while busy and not finished do
                n = n % 3 + 1
                verifyLbl.Text = T("Checking") .. string.rep(".", n)
                task.wait(0.3)
            end
        end)
    end
    tween(verifyBtn, { BackgroundTransparency = on and 0.35 or 0 })
end
local Junkie
local function configureService(serviceId)
    Junkie.service = serviceId
    Junkie.identifier = CONFIG.ownerId
    Junkie.provider = CONFIG.provider
end
local function validateWith(serviceId, key, allowKeyless)
    configureService(serviceId)
    local callOk, result = pcall(Junkie.check_key, key)
    if not callOk then return false, "HTTP_ERROR" end
    if type(result) ~= "table" then return false, "KEY_INVALID" end
    if result.valid == true then
        local keyless = result.is_keyless == true or result.message == "KEYLESS"
        if keyless then
            if allowKeyless then return true, "free", true end
            return false, "KEYLESS"
        end
        return true
    end
    return false, tostring(result.error or "KEY_INVALID")
end
local function validateBoth(key)
    local premiumOk, premiumError = validateWith(CONFIG.premiumService, key, false)
    if premiumOk then return true, "premium" end
    local freeOk, freeError = validateWith(CONFIG.freeService, key, false)
    if freeOk then return true, "free" end
    local preferred = {"KEY_EXPIRED", "KEY_INVALIDATED", "ALREADY_USED", "HWID_MISMATCH", "HWID_BANNED", "SERVICE_NOT_FOUND", "http 429", "HTTP_ERROR"}
    for _, wanted in ipairs(preferred) do
        if freeError == wanted or premiumError == wanted then return false, wanted end
    end
    return false, freeError or premiumError or "KEY_INVALID"
end
local function showError(err)
    if err == "KEY_EXPIRED" then
        setStatus("Key expirada", C.err)
    elseif err == "KEY_INVALIDATED" then
        setStatus("Key desativada", C.err)
    elseif err == "ALREADY_USED" then
        setStatus("Key já utilizada", C.err)
    elseif err == "HWID_MISMATCH" then
        setStatus("Key vinculada a outro dispositivo", C.err)
    elseif err == "HWID_BANNED" then
        setStatus("Este dispositivo está bloqueado", C.err)
    elseif err == "HTTP_ERROR" or err == "SERVICE_NOT_FOUND" or err:match("^http %d+") then
        setStatus("Serviço indisponível. Tente novamente.", C.err)
    else
        setStatus("Key incorreta ou inválida", C.err)
    end
end
local sdkOk, sdkResult = pcall(function()
    local source = game:HttpGet(CONFIG.sdkUrl)
    local factory = loadstring(source)
    assert(type(factory) == "function", "SDK Jnkie indisponível")
    local sdk = factory()
    sdk.service = CONFIG.freeService
    sdk.identifier = CONFIG.ownerId
    sdk.provider = CONFIG.provider
    return sdk
end)
if sdkOk and type(sdkResult) == "table" then
    Junkie = sdkResult
    setStatus("Compatibilidade confirmada · pronto", C.ok)
else
    setStatus("Falha ao conectar ao serviço de keys", C.err)
end
local function verifyAccess()
    if busy or finished then return end
    local key = input.Text:match("^%s*(.-)%s*$")
    if key == "" then setStatus(T("Paste a key first."), C.warn); task.spawn(shake); return end
    if not Junkie then setStatus("Autenticação indisponível", C.err); return end
    setBusy(true)
    setStatus(T("Checking the key..."), C.dim)
    task.spawn(function()
        local callOk, accepted, tierOrError = pcall(validateBoth, key)
        if finished then return end
        setBusy(false)
        if not callOk then showError("HTTP_ERROR"); task.spawn(shake); return end
        if not accepted then
            local permanentFailure = tierOrError == "KEY_INVALID" or tierOrError == "KEY_EXPIRED"
                or tierOrError == "KEY_INVALIDATED" or tierOrError == "ALREADY_USED"
                or tierOrError == "HWID_MISMATCH" or tierOrError == "HWID_BANNED"
            if savedKey and key == savedKey and permanentFailure then
                deleteSavedKey()
                savedKey = nil
                input.Text = ""
                footer.Text = "Key salva removida · digite uma key válida para continuar."
            end
            showError(tierOrError or "KEY_INVALID")
            if showPremium then showPremium() end
            task.spawn(shake)
            return
        end
        local stored = saveKeyLocally(key)
        if stored then
            savedKey = key
            footer.Text = "Key salva neste executor · próxima execução automática"
        else
            footer.Text = "Executor sem suporte a salvar keys localmente"
        end
        env.HAVAC_TARGET_KEY = key
        env.HAVAC_ACCESS_TIER = tierOrError
        env.UI_CLOSED = false

        local color = tierOrError == "premium" and C.purple or C.orange
        local tierName = tierOrError == "premium" and "HAVAC PREMIUM" or "HAVAC NORMAL"
        setStatus(tierName .. " reconhecido. Preparando carregamento...", color)
        tween(boxStroke, {Color = color}, 0.2)
        tween(boxIcon, {ImageColor3 = color}, 0.2)
        glintIn(color)
        verifyLbl.Text = tierName
            
        local scriptToken = tierOrError == "premium"
            and "82180cb023b9dad6324555ec3898cccf061875e817fd714decb36fb70caf17cf"
            or "10f049b2ee8c16ea10382f7a1a48fa8ac89d32cef4cae6069332961c9e40eab4"

        if env.HAVAC_EXTERNAL_LOAD_IN_PROGRESS then
            setStatus("Já existe um carregamento HAVAC em andamento.", C.warn)
            notify("Já existe um carregamento HAVAC em andamento. Aguarde ou reexecute o loader.")
            return
        end
        env.HAVAC_EXTERNAL_LOAD_IN_PROGRESS = true
        env.SCRIPT_KEY = key
        if type(getgenv) == "function" then pcall(function() getgenv().SCRIPT_KEY = key end) end

        task.spawn(function()
            setBusy(true)
            setStatus("Key aprovada · baixando versão " .. tierName .. "...", color)
            local downloadUrl = "https://api.jnkie.com/api/v1/luascripts/public/"
                .. scriptToken .. "/download"

            local httpOk, protectedSource = pcall(function()
                return game:HttpGet(downloadUrl)
            end)

            if not httpOk or type(protectedSource) ~= "string" or protectedSource == "" then
                env.HAVAC_EXTERNAL_LOAD_IN_PROGRESS = nil
                setBusy(false)
                setStatus("Key aprovada, mas o download falhou. Tente novamente.", C.err)
                warn("[HAVAC] Download " .. tierOrError .. " falhou em " .. downloadUrl .. ": " .. tostring(protectedSource))
                notify("Key aprovada, mas não consegui baixar a versão " .. tierName .. ". Veja o console.")
                return
            end

            if type(loadstring) ~= "function" then
                env.HAVAC_EXTERNAL_LOAD_IN_PROGRESS = nil
                setBusy(false)
                setStatus("Key aprovada, mas este executor não tem loadstring.", C.err)
                warn("[HAVAC] loadstring indisponível após validar a key.")
                notify("O executor não consegue compilar o script. Veja o console.")
                return
            end

            local compileOk, protectedChunk, compileError = pcall(loadstring, protectedSource)

            if not compileOk or type(protectedChunk) ~= "function" then
                env.HAVAC_EXTERNAL_LOAD_IN_PROGRESS = nil
                setBusy(false)
                setStatus("Key aprovada, mas o script baixado não compilou.", C.err)
                warn("[HAVAC] Compilação " .. tierOrError .. " falhou: " .. tostring(compileError or protectedChunk))
                notify("O script foi baixado, mas falhou ao compilar. Veja o console.")
                return
            end

            close(true)
            local runOk, runErr = pcall(protectedChunk)
            env.HAVAC_EXTERNAL_LOAD_IN_PROGRESS = nil

            if not runOk then
                warn("[HAVAC] Erro ao iniciar o script " .. tierOrError .. ": " .. tostring(runErr))
                notify("Key aprovada, mas a versão " .. tierName .. " falhou ao iniciar. Veja o console.")
                return
            end

            print("[HAVAC] Script " .. tierOrError .. " iniciado.")
        end)
    end)
end
track(verifyBtn.Activated:Connect(verifyAccess))
track(input.FocusLost:Connect(function(enter) if enter then verifyAccess() end end))
track(getBtn.Activated:Connect(function()
    if not Junkie then setStatus("Autenticação indisponível", C.err); return end
    configureService(CONFIG.freeService)
    getLbl.Text = T("Getting...")
    task.spawn(function()
        local ok, link, err = pcall(Junkie.get_key_link)
        getLbl.Text = T("Get key")
        if not ok or not link then
            setStatus(err == "RATE_LIMITED" and "Muitas tentativas. Aguarde." or T("Could not get a key link. Try again."), C.err)
            return
        end
        if type(setclipboard) == "function" then
            local copied = pcall(setclipboard, link)
            if copied then
                setStatus("Link HVC copiado. Cole no navegador.", C.ok)
                notify("Link da key grátis copiado. Cole no navegador.")
            else
                input.Text = link
                setStatus("Link HVC no campo. Copie e cole no navegador.", C.warn)
                notify("Link grátis gerado. Copie e cole no navegador.")
            end
        else
            input.Text = link
            setStatus("Link HVC no campo. Copie e cole no navegador.", C.warn)
            notify("Link grátis gerado. Copie e cole no navegador.")
        end
        if showPremium then showPremium() end
    end)
end))
if discordBtn then
    track(discordBtn.Activated:Connect(function()
        if type(setclipboard) == "function" then
            local copied = pcall(setclipboard, CONFIG.discord)
            setStatus(copied and "Convite HAVAC copiado" or "Falha ao copiar o convite", copied and C.ok or C.warn)
            if copied then notify("Convite do HAVAC copiado. Cole no navegador.") end
        else
            input.Text = CONFIG.discord
            setStatus("Convite HAVAC colocado no campo", C.warn)
        end
    end))
end
track(closeBtn.MouseEnter:Connect(function() tween(closeBtn, { BackgroundTransparency = 0 }); tween(closeX, { TextColor3 = C.text, Rotation = 90 }, 0.3) end))
track(closeBtn.MouseLeave:Connect(function() tween(closeBtn, { BackgroundTransparency = 1 }); tween(closeX, { TextColor3 = C.dim, Rotation = 0 }, 0.3) end))
track(closeBtn.Activated:Connect(function() close(false) end))
local function cleanupUi()
    if blur then pcall(function() blur:Destroy() end) end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    if gui and gui.Parent then gui:Destroy() end
    if env[CONFIG.callbackName] then env[CONFIG.callbackName] = nil end
    if env[CONFIG.cleanupName] == cleanupUi then env[CONFIG.cleanupName] = nil end
end
env[CONFIG.cleanupName] = cleanupUi

if savedKey and Junkie then
    task.defer(verifyAccess)
elseif Junkie then
    task.defer(function() if not finished then input:CaptureFocus() end end)
end
