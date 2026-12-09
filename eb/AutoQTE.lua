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

local C = {
    bg=Color3.fromRGB(17,20,26),
    surface=Color3.fromRGB(27,32,41),
    line=Color3.fromRGB(47,56,70),
    text=Color3.fromRGB(239,244,251),
    muted=Color3.fromRGB(150,163,182),
    accent=Color3.fromRGB(93,225,177),
    off=Color3.fromRGB(65,74,90)
}
local gui = create("ScreenGui",playerGui,{Name="EB_AutoQTE",ResetOnSpawn=false,DisplayOrder=100})
local panel = create("Frame",gui,{Size=UDim2.fromOffset(320,278),Position=UDim2.new(0,16,0.5,-139),BackgroundColor3=C.bg,BorderSizePixel=0})
local function corner(obj,n)
    create("UICorner",obj,{CornerRadius=UDim.new(0,n)})
end
local function stroke(obj,color)
    create("UIStroke",obj,{Color=color,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
corner(panel,16)
stroke(panel,C.line)
local function label(parent,text,x,y,w,h,size,color,font)
    return create("TextLabel",parent,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,TextColor3=color or C.text,Font=font or Enum.Font.Gotham,TextSize=size or 13,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(parent,text,x,y,w,h)
    local b=create("TextButton",parent,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.surface,TextColor3=C.text,Font=Enum.Font.GothamMedium,TextSize=15,BorderSizePixel=0,AutoButtonColor=true})
    corner(b,9)
    return b
end
local header=create("Frame",panel,{Position=UDim2.fromOffset(12,8),Size=UDim2.fromOffset(252,46),BackgroundTransparency=1,Active=true})
local logo=create("Frame",header,{Position=UDim2.fromOffset(0,5),Size=UDim2.fromOffset(36,36),BackgroundColor3=C.accent,BorderSizePixel=0})
corner(logo,10)
local mark=label(logo,"EB",0,0,36,36,14,C.bg,Enum.Font.GothamBold)
mark.TextXAlignment=Enum.TextXAlignment.Center
label(header,"Auto QTE",46,3,192,23,18,C.text,Enum.Font.GothamBold)
label(header,"POLICHINELOS  /  V2.0",46,25,192,16,10,C.muted,Enum.Font.GothamMedium)
local close=button(panel,"×",278,15,29,29)
local rule=create("Frame",panel,{Position=UDim2.fromOffset(14,60),Size=UDim2.new(1,-28,0,1),BackgroundColor3=C.line,BorderSizePixel=0})
local control=create("Frame",panel,{Position=UDim2.fromOffset(12,72),Size=UDim2.fromOffset(296,50),BackgroundColor3=C.surface,BorderSizePixel=0})
corner(control,11)
label(control,"Auto polichinelos",12,4,211,22,14,C.text,Enum.Font.GothamMedium)
local modeLabel=label(control,"Desativado",12,26,210,18,11,C.muted)
local toggle=button(control,"",238,13,46,24)
toggle.AutoButtonColor=false
corner(toggle,12)
local knob=create("Frame",toggle,{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(18,18),BackgroundColor3=C.text,BorderSizePixel=0})
corner(knob,9)
label(panel,"TEMPO DE REAÇÃO",14,128,185,18,11,C.muted,Enum.Font.GothamMedium)
local minus=button(panel,"−",12,151,42,35)
local plus=button(panel,"+",266,151,42,35)
local delayBox=create("TextBox",panel,{Text="500",PlaceholderText="ms",Position=UDim2.fromOffset(60,151),Size=UDim2.fromOffset(200,35),BackgroundColor3=C.surface,TextColor3=C.text,Font=Enum.Font.GothamMedium,TextSize=16,ClearTextOnFocus=false,BorderSizePixel=0})
corner(delayBox,9)
stroke(delayBox,C.line)
local suffix=label(panel,"ms",218,151,34,35,11,C.muted)
suffix.TextXAlignment=Enum.TextXAlignment.Center
local statusCard=create("Frame",panel,{Position=UDim2.fromOffset(12,196),Size=UDim2.fromOffset(296,50),BackgroundColor3=C.surface,BorderSizePixel=0})
corner(statusCard,11)
local dot=create("Frame",statusCard,{Position=UDim2.fromOffset(12,12),Size=UDim2.fromOffset(8,8),BackgroundColor3=C.off,BorderSizePixel=0})
corner(dot,4)
local status=label(statusCard,"Desativado",28,4,256,22,12,C.text,Enum.Font.GothamMedium)
local countLabel=label(statusCard,"Comandos enviados: 0",12,27,272,18,11,C.muted)
local footer=label(panel,"F8 • ligar/desligar  |  Arraste o cabeçalho",12,251,296,19,10,C.muted)
footer.TextXAlignment=Enum.TextXAlignment.Center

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
    toggle.BackgroundColor3=enabled and C.accent or C.off
    knob.Position=UDim2.fromOffset(enabled and 25 or 3,3)
    knob.BackgroundColor3=enabled and C.bg or C.text
    modeLabel.Text=enabled and (focused and "Ativado • janela ativa" or "Ativado • segundo plano") or "Desativado"
    modeLabel.TextColor3=enabled and C.accent or C.muted
    dot.BackgroundColor3=enabled and C.accent or C.off
    if not delayBox:IsFocused() then delayBox.Text=tostring(delayMs) end
    countLabel.Text="Comandos enviados: "..count
end
local function setDelay(value)
    if value and value==value then delayMs=math.clamp(math.floor(value+0.5),0,2000) end
    refresh()
end

local methods={}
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
    local candidates={}
    if backend then table.insert(candidates,backend) end
    for _,method in ipairs(methods) do
        if method~=backend then table.insert(candidates,method) end
    end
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
    return false,"API interna de teclado indisponível"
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
    if value and not enabled then setStatus("Entrada interna indisponível")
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
connect(UIS.WindowFocusReleased,function() focused=false; refresh() end)
connect(UIS.WindowFocused,function() focused=true; refresh() end)
local dragStart,dragOrigin
connect(header.InputBegan,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then
        dragStart=input.Position
        dragOrigin=panel.Position
    end
end)
connect(UIS.InputChanged,function(input)
    if dragStart and input.UserInputType==Enum.UserInputType.MouseMovement then
        local d=input.Position-dragStart
        panel.Position=UDim2.new(dragOrigin.X.Scale,dragOrigin.X.Offset+d.X,dragOrigin.Y.Scale,dragOrigin.Y.Offset+d.Y)
    end
end)
connect(UIS.InputEnded,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then dragStart=nil end
end)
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
        elseif focused and UIS:GetFocusedTextBox() then
            setStatus("Pausado: campo de texto")
        else
            local elapsed=(now-record.first)*1000
            setStatus(selectedKey.."  |  "..math.floor(elapsed).." / "..delayMs.." ms")
            if elapsed>=delayMs and visible(selected) then
                local currentGeneration=generation
                record.done=true
                local sent,err=sendKey(selectedKey)
                if alive and currentGeneration==generation then
                    if sent then count+=1; refresh(); setStatus("Tecla enviada: "..selectedKey)
                    else setEnabled(false); setStatus("Entrada interna falhou"); warn("[EB] "..tostring(err)) end
                end
            end
        end
        task.wait(record and 0.03 or 0.15)
    else
        task.wait(0.15)
    end
end
