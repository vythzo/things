local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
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
    bg=Color3.fromRGB(9,9,10),
    surface=Color3.fromRGB(20,20,22),
    line=Color3.fromRGB(39,39,42),
    text=Color3.fromRGB(244,243,240),
    muted=Color3.fromRGB(136,136,139),
    accent=Color3.fromRGB(215,196,155),
    off=Color3.fromRGB(43,43,46)
}
local gui=create("ScreenGui",playerGui,{Name="EB_AutoQTE",ResetOnSpawn=false,DisplayOrder=100})
local panel=create("Frame",gui,{Size=UDim2.fromOffset(300,206),Position=UDim2.new(0,16,0.5,-103),BackgroundColor3=C.bg,BorderSizePixel=0})
local function corner(obj,n)
    create("UICorner",obj,{CornerRadius=UDim.new(0,n)})
end
local function stroke(obj,color)
    create("UIStroke",obj,{Color=color,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function label(parent,text,x,y,w,h,size,color,font)
    return create("TextLabel",parent,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,TextColor3=color or C.text,Font=font or Enum.Font.Gotham,TextSize=size or 13,TextXAlignment=Enum.TextXAlignment.Left})
end
corner(panel,12)
stroke(panel,C.line)
local header=create("Frame",panel,{Position=UDim2.fromOffset(15,5),Size=UDim2.fromOffset(232,35),BackgroundTransparency=1,Active=true})
label(header,"EB",0,0,42,35,21,C.text,Enum.Font.GothamBold)
label(header," /  v5.0",37,0,110,35,11,C.muted,Enum.Font.GothamMedium)
local close=create("TextButton",panel,{Text="×",Position=UDim2.fromOffset(262,9),Size=UDim2.fromOffset(26,26),BackgroundTransparency=1,TextColor3=C.muted,Font=Enum.Font.Gotham,TextSize=21,AutoButtonColor=false})
create("Frame",panel,{Position=UDim2.fromOffset(15,43),Size=UDim2.fromOffset(270,1),BackgroundColor3=C.line,BorderSizePixel=0})
local tabs={}
local pages={}
for i,name in ipairs({"Treino","PvP","Missões"}) do
    local tab=create("TextButton",panel,{Name="Tab"..i,Text=name,Position=UDim2.fromOffset(15+(i-1)*92,50),Size=UDim2.fromOffset(86,28),BackgroundColor3=C.surface,BorderSizePixel=0,TextColor3=C.muted,TextSize=12,Font=Enum.Font.GothamMedium,AutoButtonColor=false})
    corner(tab,7)
    local page=create("Frame",panel,{Name="Page"..i,Position=UDim2.fromOffset(0,86),Size=UDim2.fromOffset(300,116),BackgroundTransparency=1,Visible=i==1})
    tabs[i]=tab
    pages[i]=page
end
local function selectTab(index)
    for i,tab in ipairs(tabs) do
        local selected=i==index
        pages[i].Visible=selected
        tab.BackgroundColor3=selected and C.accent or C.surface
        tab.TextColor3=selected and C.bg or C.muted
    end
end
for i=2,3 do
    local empty=label(pages[i],"Em breve",15,25,270,44,12,C.muted,Enum.Font.GothamMedium)
    empty.TextXAlignment=Enum.TextXAlignment.Center
end
local training=pages[1]
label(training,"Auto QTE",15,0,220,28,14,C.text,Enum.Font.GothamMedium)
local toggle=create("TextButton",training,{Text="",Position=UDim2.fromOffset(245,3),Size=UDim2.fromOffset(40,22),BackgroundColor3=C.off,BorderSizePixel=0,AutoButtonColor=false})
corner(toggle,11)
local knob=create("Frame",toggle,{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(16,16),BackgroundColor3=C.text,BorderSizePixel=0})
corner(knob,8)
label(training,"Tempo de reação",15,34,170,18,11,C.muted)
local delayLabel=label(training,"500 ms",190,34,95,18,12,C.accent,Enum.Font.GothamMedium)
delayLabel.TextXAlignment=Enum.TextXAlignment.Right
local sliderArea=create("Frame",training,{Position=UDim2.fromOffset(15,53),Size=UDim2.fromOffset(270,24),BackgroundTransparency=1,Active=true})
local sliderTrack=create("Frame",sliderArea,{Position=UDim2.new(0,6,0.5,-2),Size=UDim2.new(1,-12,0,4),BackgroundColor3=C.off,BorderSizePixel=0})
corner(sliderTrack,2)
local sliderFill=create("Frame",sliderTrack,{Size=UDim2.new(0.25,0,1,0),BackgroundColor3=C.accent,BorderSizePixel=0})
corner(sliderFill,2)
local sliderKnob=create("Frame",sliderTrack,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.25,0,0.5,0),Size=UDim2.fromOffset(12,12),BackgroundColor3=C.accent,BorderSizePixel=0,ZIndex=3})
corner(sliderKnob,6)
local status=label(training,"Desativado",15,88,207,16,10,C.muted)
status.TextTruncate=Enum.TextTruncate.AtEnd
local countLabel=label(training,"0 enviados",220,88,65,16,10,C.muted)
countLabel.TextXAlignment=Enum.TextXAlignment.Right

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
    knob.Position=UDim2.fromOffset(enabled and 21 or 3,3)
    knob.BackgroundColor3=enabled and C.bg or C.text
    delayLabel.Text=tostring(delayMs).." ms"
    sliderFill.Size=UDim2.new(delayMs/2000,0,1,0)
    sliderKnob.Position=UDim2.new(delayMs/2000,0,0.5,0)
    countLabel.Text=tostring(count).." enviados"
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

local function overlayOpen()
    if UIS:GetFocusedTextBox() then return true end
    local ok,open=pcall(function() return GuiService.MenuIsOpen end)
    return ok and open==true
end

local function activatePrompt(obj)
    if type(firesignal)~="function" then return false,"Ativacao direta indisponivel" end
    if not obj or not obj:IsA("GuiButton") then return false,"Botao indisponivel" end
    local signal=obj.MouseButton1Click
    if type(getconnections)=="function" then
        local ok,items=pcall(getconnections,signal)
        if ok and type(items)=="table" and #items==0 then
            return false,"Botao sem callback de clique"
        end
    end
    local ok,err=pcall(firesignal,signal)
    return ok,err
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
    enabled=value
    releaseHeld()
    for _,p in pairs(prompts) do p.first=nil end
    setStatus(enabled and "Aguardando QTE..." or "Desativado")
    refresh()
end

local function connect(signal,callback)
    local c=signal:Connect(callback)
    table.insert(connections,c)
    return c
end
for i,tab in ipairs(tabs) do
    local index=i
    connect(tab.Activated,function() selectTab(index) end)
end
selectTab(1)
connect(toggle.Activated,function() setEnabled(not enabled) end)
local sliderDragging=false
local function updateSlider(x)
    local width=sliderTrack.AbsoluteSize.X
    if width<=0 then return end
    local ratio=math.clamp((x-sliderTrack.AbsolutePosition.X)/width,0,1)
    setDelay(math.floor(ratio*200+0.5)*10)
end
connect(sliderArea.InputBegan,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then
        sliderDragging=true
        updateSlider(input.Position.X)
    end
end)
connect(UIS.InputChanged,function(input)
    if sliderDragging and input.UserInputType==Enum.UserInputType.MouseMovement then
        updateSlider(input.Position.X)
    end
end)
connect(UIS.InputEnded,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then sliderDragging=false end
end)
connect(UIS.InputBegan,function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.F8 then setEnabled(not enabled) end
end)
connect(UIS.WindowFocusReleased,function() focused=false; sliderDragging=false; refresh() end)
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
                if p.key~=key then p.key=key; p.first=nil; p.done=false; p.retryAt=nil; p.warned=nil end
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
        else
            local elapsed=(now-record.first)*1000
            local overlay=overlayOpen()
            setStatus(selectedKey.."  |  "..math.floor(elapsed).." / "..delayMs.." ms")
            if elapsed>=delayMs and visible(selected) then
                local currentGeneration=generation
                if not record.retryAt or now>=record.retryAt then
                    local sent,err
                    if overlay then
                        sent,err=activatePrompt(selected)
                    else
                        sent,err=sendKey(selectedKey)
                    end
                    if alive and currentGeneration==generation then
                        if sent then
                            record.done=true
                            count+=1
                            refresh()
                            setStatus(overlay and "Clique solicitado: "..selectedKey or "Tecla enviada: "..selectedKey)
                        else
                            record.retryAt=now+0.5
                            setStatus(overlay and "Ativo: entrada bloqueada" or "Ativo: entrada indisponivel")
                            if not record.warned then
                                record.warned=true
                                warn("[EB] "..tostring(err))
                            end
                        end
                    end
                else
                    setStatus(overlay and "Ativo: entrada bloqueada" or "Ativo: aguardando entrada")
                end
            end
        end
        task.wait(record and 0.03 or 0.15)
    else
        task.wait(0.15)
    end
end
