local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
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
local panel=create("Frame",gui,{Size=UDim2.fromOffset(300,366),Position=UDim2.new(0,16,0.5,-183),BackgroundColor3=C.bg,BorderSizePixel=0})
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
label(header," /  v6.0",37,0,110,35,11,C.muted,Enum.Font.GothamMedium)
local close=create("TextButton",panel,{Text="×",Position=UDim2.fromOffset(262,9),Size=UDim2.fromOffset(26,26),BackgroundTransparency=1,TextColor3=C.muted,Font=Enum.Font.Gotham,TextSize=21,AutoButtonColor=false})
create("Frame",panel,{Position=UDim2.fromOffset(15,43),Size=UDim2.fromOffset(270,1),BackgroundColor3=C.line,BorderSizePixel=0})
local tabs={}
local pages={}
for i,name in ipairs({"Treino","PvP","Missões"}) do
    local tab=create("TextButton",panel,{Name="Tab"..i,Text=name,Position=UDim2.fromOffset(15+(i-1)*92,50),Size=UDim2.fromOffset(86,28),BackgroundColor3=C.surface,BorderSizePixel=0,TextColor3=C.muted,TextSize=12,Font=Enum.Font.GothamMedium,AutoButtonColor=false})
    corner(tab,7)
    local page=create("Frame",panel,{Name="Page"..i,Position=UDim2.fromOffset(0,86),Size=UDim2.fromOffset(300,276),BackgroundTransparency=1,Visible=i==1})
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

create("Frame",training,{Position=UDim2.fromOffset(15,116),Size=UDim2.fromOffset(270,1),BackgroundColor3=C.line,BorderSizePixel=0})
label(training,"Gravador TAS",15,121,178,26,14,C.text,Enum.Font.GothamMedium)
local tasBadge=label(training,"PRONTO",196,121,89,26,10,C.muted,Enum.Font.GothamMedium)
tasBadge.TextXAlignment=Enum.TextXAlignment.Right
local function tasButton(text,x,y,w,h)
    local b=create("TextButton",training,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.surface,TextColor3=C.text,BorderSizePixel=0,TextSize=12,Font=Enum.Font.GothamMedium,AutoButtonColor=true})
    corner(b,7)
    return b
end
local tasPrev=tasButton("‹",15,153,32,30)
local tasNext=tasButton("›",253,153,32,30)
local tasRoute=label(training,"Parkour 1",51,153,198,30,12,C.accent,Enum.Font.GothamMedium)
tasRoute.TextXAlignment=Enum.TextXAlignment.Center
local tasRecord=tasButton("●  Gravar",15,190,168,32)
local tasExport=tasButton("Exportar",190,190,95,32)
local tasStats=label(training,"0,0 s  •  0 amostras",15,228,270,16,11,C.muted)
local tasStatus=label(training,"F7: iniciar / parar",15,248,270,17,10,C.muted)
tasStatus.TextTruncate=Enum.TextTruncate.AtEnd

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
local stopTAS
do
    local routes={"Parkour 1","Parkour 2","Parkour 3","Parkour 4","Torre 1","Torre 2"}
    local routeIndex=1
    local recording=nil
    local latest=nil
    local allowed={W=true,A=true,S=true,D=true,Up=true,Down=true,Left=true,Right=true,Space=true,LeftShift=true,RightShift=true,LeftControl=true,RightControl=true}
    local maxDuration=600
    local maxFrames=18000
    local maxEvents=12000
    local sampleInterval=1/30
    local function rounded(n)
        return math.round(n*10000)/10000
    end
    local function v3(v)
        return {rounded(v.X),rounded(v.Y),rounded(v.Z)}
    end
    local function cf(c)
        local a={c:GetComponents()}
        for i,n in ipairs(a) do a[i]=rounded(n) end
        return a
    end
    local function elapsed(rec)
        return math.max(0,math.round((os.clock()-rec.started)*1000))
    end
    local function event(rec,kind,fields)
        if #rec.data.events>=maxEvents then
            rec.data.droppedEvents+=1
            return
        end
        local e=fields or {}
        e.t=elapsed(rec)
        e.type=kind
        table.insert(rec.data.events,e)
    end
    local function sample(rec)
        if player.Character~=rec.character or not rec.root.Parent or not rec.hum.Parent then return false end
        if #rec.data.samples>=maxFrames then return false end
        local root,hum=rec.root,rec.hum
        local cam=workspace.CurrentCamera
        local frame={elapsed(rec),cf(root.CFrame),v3(root.AssemblyLinearVelocity),v3(root.AssemblyAngularVelocity),v3(hum.MoveDirection),hum:GetState().Name,hum.FloorMaterial.Name,hum.WalkSpeed,hum.JumpPower,hum.JumpHeight,hum.Jump,cam and cf(cam.CFrame) or false,hum.AutoRotate,hum.UseJumpPower}
        table.insert(rec.data.samples,frame)
        return true
    end
    local function updateTAS()
        tasRoute.Text=routes[routeIndex]
        tasBadge.Text=recording and "REC" or (latest and "SALVO*" or "PRONTO")
        tasBadge.TextColor3=recording and Color3.fromRGB(235,100,100) or C.muted
        tasRecord.Text=recording and "■  Parar e salvar" or "●  Gravar"
        tasRecord.BackgroundColor3=recording and Color3.fromRGB(82,31,35) or C.surface
        tasRecord.TextColor3=recording and Color3.fromRGB(255,220,220) or C.text
        if recording then
            tasStats.Text=string.format("%.1f s  •  %d amostras",elapsed(recording)/1000,#recording.data.samples)
        elseif latest then
            tasStats.Text=string.format("%.1f s  •  %d amostras",latest.durationMs/1000,#latest.samples)
            tasBadge.Text=latest.saved and "SALVO" or "CAPTURADO"
        end
    end
    local function exportLatest()
        if not latest then tasStatus.Text="Nenhuma gravação para exportar" return false end
        local ok,json=pcall(function()
            local out=table.clone(latest)
            out.saved=nil
            return HttpService:JSONEncode(out)
        end)
        if not ok then tasStatus.Text="Falha ao gerar JSON"; warn("[EB TAS] "..tostring(json)); return false end
        local filename=latest.filename
        if type(writefile)=="function" then
            local dest=filename
            if type(makefolder)=="function" and type(isfolder)=="function" then
                local folderOk=pcall(function()
                    if not isfolder("EB_TAS") then makefolder("EB_TAS") end
                end)
                if folderOk then dest="EB_TAS/"..filename end
            end
            local wrote,err=pcall(writefile,dest,json)
            if not wrote and dest~=filename then
                dest=filename
                wrote,err=pcall(writefile,dest,json)
            end
            if wrote then
                latest.saved=true
                tasStatus.Text="Salvo: "..filename
                print("[EB TAS] Arquivo salvo: "..dest)
                updateTAS()
                return true
            end
            warn("[EB TAS] "..tostring(err))
        end
        if type(setclipboard)=="function" then
            local copied=pcall(setclipboard,json)
            if copied then
                tasStatus.Text="JSON copiado; salve em um arquivo"
                print("[EB TAS] JSON copiado: "..filename)
                return true
            end
        end
        tasStatus.Text="Sem API de exportação; use F9"
        local chunkSize=8000
        local total=math.ceil(#json/chunkSize)
        for i=1,total do
            print(string.format("[EB TAS %d/%d] ",i,total)..json:sub((i-1)*chunkSize+1,i*chunkSize))
        end
        return false
    end
    stopTAS=function(reason)
        local rec=recording
        if not rec then return end
        recording=nil
        for _,c in ipairs(rec.connections) do c:Disconnect() end
        if #rec.data.samples<maxFrames then sample(rec) end
        rec.data.durationMs=elapsed(rec)
        rec.data.stopReason=reason
        rec.data.sampleCount=#rec.data.samples
        rec.data.eventCount=#rec.data.events
        rec.data.effectiveHz=rec.data.durationMs>0 and rounded(math.max(0,#rec.data.samples-1)/(rec.data.durationMs/1000)) or 0
        latest=rec.data
        updateTAS()
        exportLatest()
    end
    local function startTAS()
        if recording then return end
        local character=player.Character
        local hum=character and character:FindFirstChildOfClass("Humanoid")
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health<=0 then tasStatus.Text="Personagem indisponível"; return end
        local route=routes[routeIndex]
        local timestamp=DateTime.now().UnixTimestampMillis
        local data={
            version="EB_TAS/1.0",route=route,placeId=game.PlaceId,createdAtMs=timestamp,
            filename=route:gsub(" ","_").."_"..tostring(timestamp)..".json",
            gravity=workspace.Gravity,targetHz=30,samples={},events={},droppedEvents=0,
            sampleSchema={"tMs","rootCFrame","linearVelocity","angularVelocity","moveDirection","humanoidState","floorMaterial","walkSpeed","jumpPower","jumpHeight","jump","cameraCFrame","autoRotate","useJumpPower"},
            cframeSchema={"x","y","z","r00","r01","r02","r10","r11","r12","r20","r21","r22"}
        }
        local rec={started=os.clock(),data=data,character=character,root=root,hum=hum,connections={},pressed={},nextSample=0,nextUI=0}
        recording=rec
        local function watch(signal,callback)
            table.insert(rec.connections,signal:Connect(callback))
        end
        if not UIS:GetFocusedTextBox() then
            for _,input in ipairs(UIS:GetKeysPressed()) do
                local key=input.KeyCode.Name
                if allowed[key] then rec.pressed[key]=true; event(rec,"key_down",{key=key,initial=true}) end
            end
        end
        watch(UIS.InputBegan,function(input,processed)
            local key=input.KeyCode.Name
            if recording~=rec or processed or UIS:GetFocusedTextBox() or not allowed[key] or rec.pressed[key] then return end
            rec.pressed[key]=true
            event(rec,"key_down",{key=key})
        end)
        watch(UIS.InputEnded,function(input)
            local key=input.KeyCode.Name
            if recording~=rec or not rec.pressed[key] then return end
            rec.pressed[key]=nil
            event(rec,"key_up",{key=key})
        end)
        watch(UIS.WindowFocusReleased,function()
            if recording~=rec then return end
            for key in pairs(rec.pressed) do event(rec,"key_up",{key=key,focusLost=true}) end
            table.clear(rec.pressed)
            event(rec,"focus_lost")
        end)
        watch(UIS.WindowFocused,function()
            if recording~=rec then return end
            event(rec,"focus_gained")
            if not UIS:GetFocusedTextBox() then
                for _,input in ipairs(UIS:GetKeysPressed()) do
                    local key=input.KeyCode.Name
                    if allowed[key] and not rec.pressed[key] then rec.pressed[key]=true; event(rec,"key_down",{key=key,resumed=true}) end
                end
            end
        end)
        watch(hum.StateChanged,function(old,new)
            if recording==rec then event(rec,"state",{from=old.Name,to=new.Name}) end
        end)
        watch(UIS.JumpRequest,function()
            if recording==rec then event(rec,"jump_request") end
        end)
        watch(hum.Died,function()
            if recording==rec then stopTAS("death") end
        end)
        watch(player.CharacterRemoving,function(c)
            if recording==rec and c==character then stopTAS("character_removed") end
        end)
        event(rec,"start",{state=hum:GetState().Name})
        sample(rec)
        rec.nextSample=sampleInterval
        watch(RunService.Heartbeat,function()
            if recording~=rec then return end
            local t=os.clock()-rec.started
            if t>=maxDuration or #data.samples>=maxFrames then stopTAS("limit"); return end
            if t>=rec.nextSample then
                rec.nextSample=t+sampleInterval
                if not sample(rec) then stopTAS("character_changed"); return end
            end
            if t>=rec.nextUI then
                rec.nextUI=t+0.2
                updateTAS()
            end
        end)
        tasStatus.Text="Gravando • F7 para finalizar"
        updateTAS()
    end
    local function changeRoute(delta)
        if recording then return end
        routeIndex=(routeIndex-1+delta)%#routes+1
        updateTAS()
    end
    local function toggleTAS()
        if recording then stopTAS("manual") else startTAS() end
    end
    connect(tasPrev.Activated,function() changeRoute(-1) end)
    connect(tasNext.Activated,function() changeRoute(1) end)
    connect(tasRecord.Activated,toggleTAS)
    connect(tasExport.Activated,function()
        if recording then tasStatus.Text="Pare a gravação primeiro" else exportLatest() end
    end)
    connect(UIS.InputBegan,function(input,processed)
        if not processed and not UIS:GetFocusedTextBox() and input.KeyCode==Enum.KeyCode.F7 then toggleTAS() end
    end)
    updateTAS()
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
    if stopTAS then pcall(stopTAS,"menu_closed") end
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
