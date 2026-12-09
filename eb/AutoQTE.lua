local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if game.PlaceId ~= 73283852203739 then
    warn("[EB] Este prototipo foi preparado para outro PlaceId.")
    return
end

local old = playerGui:FindFirstChild("EB_AutoQTE")
if old then old:Destroy() end

local function create(class, parent, props)
    local obj = Instance.new(class)
    for key, value in pairs(props) do obj[key] = value end
    obj.Parent = parent
    return obj
end

local gui = create("ScreenGui", playerGui, {Name="EB_AutoQTE", ResetOnSpawn=false, DisplayOrder=100})
local panel = create("Frame", gui, {Size=UDim2.fromOffset(270,190), Position=UDim2.new(0,16,0.5,-95), BackgroundColor3=Color3.fromRGB(22,24,30), BorderSizePixel=0})
create("UICorner",panel,{CornerRadius=UDim.new(0,12)})
create("UIStroke",panel,{Color=Color3.fromRGB(65,70,82),Thickness=1})

local function label(text,x,y,w,h)
    return create("TextLabel",panel,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,TextColor3=Color3.fromRGB(235,237,242),Font=Enum.Font.Gotham,TextSize=13})
end
local function button(text,x,y,w,h)
    local b=create("TextButton",panel,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=Color3.fromRGB(42,46,56),TextColor3=Color3.fromRGB(245,245,250),Font=Enum.Font.GothamMedium,TextSize=14,BorderSizePixel=0})
    create("UICorner",b,{CornerRadius=UDim.new(0,7)})
    return b
end
local title=label("EB  /  AUTO QTE",12,6,210,30)
title.Font=Enum.Font.GothamBold
title.TextXAlignment=Enum.TextXAlignment.Left
local close=button("X",232,8,28,26)
local toggle=button("OFF",12,42,246,36)
local minus=button("-",12,87,40,32)
local plus=button("+",218,87,40,32)
local delayBox=create("TextBox",panel,{Text="500",PlaceholderText="ms",Position=UDim2.fromOffset(59,87),Size=UDim2.fromOffset(152,32),BackgroundColor3=Color3.fromRGB(32,35,42),TextColor3=Color3.fromRGB(240,240,245),Font=Enum.Font.GothamMedium,TextSize=14,ClearTextOnFocus=false,BorderSizePixel=0})
create("UICorner",delayBox,{CornerRadius=UDim.new(0,7)})
local status=label("Desativado",12,122,246,24)
local countLabel=label("Comandos enviados: 0",12,148,246,22)
label("F8: ligar / desligar  |  atraso em ms",12,170,246,16).TextSize=11

local enabled=false
local focused=true
local alive=true
local delayMs=500
local count=0
local backend=nil
local held=nil
local connections={}
local screen=nil
local screenConnections={}
local prompts={}
local sequence=0
local generation=0

local function setStatus(text)
    if alive and status.Text~=text then status.Text=text end
end
local function refresh()
    toggle.Text=enabled and "ON  |  Auto QTE" or "OFF  |  Auto QTE"
    toggle.BackgroundColor3=enabled and Color3.fromRGB(35,125,80) or Color3.fromRGB(76,47,53)
    delayBox.Text=tostring(delayMs)
    countLabel.Text="Comandos enviados: "..count
end
local function setDelay(value)
    if value and value==value then delayMs=math.clamp(math.floor(value+0.5),0,2000) end
    refresh()
end

local methods={}
if type(keypress)=="function" and type(keyrelease)=="function" then
    table.insert(methods,{name="keypress",send=function(down,key)
        local vk=key=="Q" and 0x51 or 0x45
        if down then keypress(vk) else keyrelease(vk) end
    end})
end
local okVirtual,virtual=pcall(function() return UIS:CreateVirtualInput() end)
if okVirtual and virtual then
    table.insert(methods,{name="VirtualInput",send=function(down,key)
        virtual:SendKey(down,Enum.KeyCode[key],false)
    end})
end
local okVim,vim=pcall(function() return game:GetService("VirtualInputManager") end)
if okVim and vim then
    table.insert(methods,{name="VirtualInputManager",send=function(down,key)
        vim:SendKeyEvent(down,Enum.KeyCode[key],false,game)
    end})
end

local function releaseHeld()
    local item=held
    held=nil
    if item then pcall(item.method.send,false,item.key) end
end

local function sendKey(key)
    local candidates=backend and {backend} or methods
    for _,method in ipairs(candidates) do
        local ok,err=pcall(method.send,true,key)
        if ok then
            backend=method
            held={method=method,key=key}
            task.wait(0.025)
            if held and held.method==method and held.key==key then
                held=nil
                local released,releaseError=pcall(method.send,false,key)
                if not released then return false,tostring(releaseError) end
            end
            return true
        end
        pcall(method.send,false,key)
        warn("[EB] "..method.name..": "..tostring(err))
    end
    backend=nil
    return false,"API de teclado indisponivel"
end

local function visible(obj)
    if not obj or not obj:IsDescendantOf(playerGui) or not obj:IsA("GuiObject") then return false end
    if obj.AbsoluteSize.X<=0 or obj.AbsoluteSize.Y<=0 then return false end
    local p=obj
    while p and p~=playerGui do
        if p:IsA("GuiObject") and not p.Visible then return false end
        if p:IsA("ScreenGui") and not p.Enabled then return false end
        p=p.Parent
    end
    return p==playerGui
end

local function register(obj)
    if obj.Name~="InputTemplate" or not obj:IsA("ImageButton") or prompts[obj] then return end
    sequence+=1
    prompts[obj]={seq=sequence,first=nil,key=nil,done=false}
end
local function disconnectScreen()
    for _,c in ipairs(screenConnections) do c:Disconnect() end
    table.clear(screenConnections)
    table.clear(prompts)
    screen=nil
end
local function bindScreen(target)
    if screen==target then return end
    disconnectScreen()
    screen=target
    if not screen then return end
    table.insert(screenConnections,screen.ChildAdded:Connect(register))
    table.insert(screenConnections,screen.ChildRemoved:Connect(function(obj) prompts[obj]=nil end))
    for _,obj in ipairs(screen:GetChildren()) do register(obj) end
end
local function findScreen()
    local root=playerGui:FindFirstChild("AtividadesFisicasMinigame")
    return root and root:FindFirstChild("Screen")
end
local function setEnabled(value)
    generation+=1
    enabled=value and #methods>0
    releaseHeld()
    for _,p in pairs(prompts) do p.first=nil end
    if value and not enabled then setStatus("API de teclado indisponivel")
    else setStatus(enabled and "Aguardando QTE..." or "Desativado") end
    refresh()
end

local function connect(signal,callback)
    local c=signal:Connect(callback)
    table.insert(connections,c)
    return c
end
connect(toggle.Activated,function() setEnabled(not enabled) end)
connect(minus.Activated,function() setDelay(delayMs-25) end)
connect(plus.Activated,function() setDelay(delayMs+25) end)
connect(delayBox.FocusLost,function() setDelay(tonumber(delayBox.Text)) end)
connect(UIS.InputBegan,function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.F8 then setEnabled(not enabled) end
end)
connect(UIS.WindowFocusReleased,function() focused=false; releaseHeld() end)
connect(UIS.WindowFocused,function() focused=true end)
connect(close.Activated,function() gui:Destroy() end)
connect(gui.Destroying,function()
    alive=false
    enabled=false
    generation+=1
    releaseHeld()
    disconnectScreen()
    for _,c in ipairs(connections) do c:Disconnect() end
end)

refresh()
while alive and gui.Parent do
    if enabled then
        bindScreen(findScreen())
        local selected,record,selectedKey=nil,nil,nil
        local now=os.clock()
        for obj,p in pairs(prompts) do
            local text=obj:FindFirstChild("TextLabel")
            local key=text and text:IsA("TextLabel") and text.Text:match("^%s*([QE])%s*$") or nil
            if key and visible(obj) and visible(text) and text.TextTransparency<1 then
                if p.key~=key then p.key=key; p.first=nil; p.done=false end
                p.first=p.first or now
                if not record or p.seq>record.seq then selected,record,selectedKey=obj,p,key end
            else
                p.first=nil
            end
        end
        if record then
            for _,p in pairs(prompts) do
                if p.seq<record.seq then p.done=true end
            end
        end
        if not record then
            setStatus("Aguardando QTE...")
        elseif record.done then
            setStatus("Aguardando proxima rodada...")
        elseif not focused or UIS:GetFocusedTextBox() then
            setStatus("Pausado: janela ou texto")
        else
            local elapsed=(now-record.first)*1000
            setStatus(selectedKey.."  |  "..math.floor(elapsed).." / "..delayMs.." ms")
            if elapsed>=delayMs and visible(selected) then
                local currentGeneration=generation
                record.done=true
                local sent,err=sendKey(selectedKey)
                if alive and currentGeneration==generation then
                    if sent then count+=1; refresh(); setStatus("Tecla enviada: "..selectedKey)
                    else setEnabled(false); setStatus("Falha na entrada"); warn("[EB] "..tostring(err)) end
                end
            end
        end
        task.wait(record and 0.03 or 0.15)
    else
        task.wait(0.15)
    end
end
