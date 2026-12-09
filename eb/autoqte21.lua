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
local panel=create("Frame",gui,{Size=UDim2.fromOffset(300,493),Position=UDim2.new(0,16,0.5,-246),BackgroundColor3=C.bg,BorderSizePixel=0})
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
label(header," /  v21.0",37,0,110,35,11,C.muted,Enum.Font.GothamMedium)
local close=create("TextButton",panel,{Text="×",Position=UDim2.fromOffset(262,9),Size=UDim2.fromOffset(26,26),BackgroundTransparency=1,TextColor3=C.muted,Font=Enum.Font.Gotham,TextSize=21,AutoButtonColor=false})
create("Frame",panel,{Position=UDim2.fromOffset(15,43),Size=UDim2.fromOffset(270,1),BackgroundColor3=C.line,BorderSizePixel=0})
local tabs={}
local pages={}
for i,name in ipairs({"Treino","PvP","Missões"}) do
    local tab=create("TextButton",panel,{Name="Tab"..i,Text=name,Position=UDim2.fromOffset(15+(i-1)*92,50),Size=UDim2.fromOffset(86,28),BackgroundColor3=C.surface,BorderSizePixel=0,TextColor3=C.muted,TextSize=12,Font=Enum.Font.GothamMedium,AutoButtonColor=false})
    corner(tab,7)
    local page
    if i==1 then
        page=create("ScrollingFrame",panel,{Name="Page"..i,Position=UDim2.fromOffset(0,86),Size=UDim2.fromOffset(300,403),CanvasSize=UDim2.fromOffset(0,430),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=C.accent,ScrollingDirection=Enum.ScrollingDirection.Y,Visible=true})
    else
        page=create("Frame",panel,{Name="Page"..i,Position=UDim2.fromOffset(0,86),Size=UDim2.fromOffset(300,403),BackgroundTransparency=1,Visible=false})
    end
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
label(training,"Smart Parkour 2.0",15,121,270,26,15,C.text,Enum.Font.GothamMedium)
local function smartButton(text,x,y,w,h)
    local b=create("TextButton",training,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.surface,TextColor3=C.text,BorderSizePixel=0,TextSize=12,Font=Enum.Font.GothamMedium,AutoButtonColor=true})
    corner(b,7)
    return b
end
local smartPoint=smartButton("+ Ponto",15,155,86,30)
local smartMark=smartButton("Final",107,155,86,30)
local smartCalc=smartButton("Calcular",199,155,86,30)
local smartRun=smartButton("Executar rota",15,193,178,34)
smartRun.BackgroundColor3=C.accent
smartRun.TextColor3=C.bg
local smartStop=smartButton("Parar",199,193,86,34)
local smartClear=smartButton("Limpar",15,235,132,28)
local smartExport=smartButton("Diagnóstico",153,235,132,28)
local smartProgress=create("Frame",training,{Position=UDim2.fromOffset(15,279),Size=UDim2.fromOffset(270,5),BackgroundColor3=C.off,BorderSizePixel=0})
corner(smartProgress,3)
local smartFill=create("Frame",smartProgress,{Size=UDim2.fromScale(0,1),BackgroundColor3=C.accent,BorderSizePixel=0})
corner(smartFill,3)
local smartStatus=label(training,"Marque a plataforma final",15,291,270,40,12,C.text)
smartStatus.TextWrapped=true
local smartCamera=smartButton("Câmera: livre",15,333,132,28)
local smartSprint=smartButton("Sprint: auto",153,333,132,28)
local smartHint=label(training,"F5 ponto • F6 final • F7 executar • F10 parar",15,369,270,32,10,C.muted)
smartHint.TextWrapped=true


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
local clearSmart
do
    local dest,goalFolder,drawFolder=nil,nil,nil
    local checkpoints={}
    local selecting=nil
    local serial=0
    local busy=false
    local planned=nil
    local running=nil
    local autoCamera=false
    local autoSprint=true
    local lastReport=nil
    local execName="EB_SmartMovement"
    local cameraName="EB_SmartCamera"
    local mouse=player:GetMouse()
    local function planar(v) return Vector3.new(v.X,0,v.Z) end
    local function xyz(v) return {math.round(v.X*1000)/1000,math.round(v.Y*1000)/1000,math.round(v.Z*1000)/1000} end
    local function supportInfo(part)
        if not part then return false end
        local info={name=part.Name,class=part.ClassName}
        if part:IsA("BasePart") then
            info.size=xyz(part.Size)
            info.position=xyz(part.Position)
            info.cframe={part.CFrame:GetComponents()}
            info.anchored=part.Anchored
            info.collide=part.CanCollide
        end
        return info
    end
    local function setProgress(value)
        if alive then smartFill.Size=UDim2.fromScale(math.clamp(value,0,1),1) end
    end
    local function releaseJump(p)
        if p and p.jumpMethod then
            local method=p.jumpMethod
            p.jumpMethod=nil
            pcall(method.send,false,"Space")
        end
    end
    local function stopRun(reason)
        local p=running
        running=nil
        RunService:UnbindFromRenderStep(execName)
        RunService:UnbindFromRenderStep(cameraName)
        if p then
            releaseJump(p)
            if p.sprintMethod then pcall(p.sprintMethod.send,false,"LeftControl"); p.sprintMethod=nil end
            for _,c in ipairs(p.connections) do c:Disconnect() end
            pcall(function() player:Move(Vector3.zero,false) end)
            p.report.reason=reason
            p.report.completedEdges=p.completed or 0
            p.report.finished=true
            lastReport=p.report
        end
        if alive then
            smartRun.Text="Executar rota"
            if reason then smartStatus.Text=reason end
        end
    end
    local function cancelWork(reason)
        serial+=1
        busy=false
        stopRun(reason)
    end
    local function exportReport()
        if not lastReport then smartStatus.Text="Nenhum diagnóstico disponível"; return end
        local ok,json=pcall(function() return HttpService:JSONEncode(lastReport) end)
        if not ok then smartStatus.Text="Falha ao exportar"; return end
        local file="EB_Smart_Log.json"
        if type(writefile)=="function" and pcall(writefile,file,json) then
            smartStatus.Text="Salvo: "..file
            return
        end
        if type(setclipboard)=="function" and pcall(setclipboard,json) then
            smartStatus.Text="Diagnóstico copiado"
            return
        end
        for i=1,#json,5000 do print("[EB SMART] "..json:sub(i,i+4999)) end
        smartStatus.Text="Diagnóstico no console F9"
    end
    local function statusSmart(value)
        if alive then smartStatus.Text=value end
    end
    local function removeDraw()
        if drawFolder then drawFolder:Destroy(); drawFolder=nil end
    end
    clearSmart=function()
        cancelWork()
        planned=nil
        setProgress(0)
        selecting=nil
        dest=nil
        table.clear(checkpoints)
        removeDraw()
        if goalFolder then goalFolder:Destroy(); goalFolder=nil end
        if alive then smartMark.Text="Final"; smartPoint.Text="+ Ponto"; statusSmart("Marque o destino") end
    end
    local function point(parent,pos,color,size)
        return create("Part",parent,{Name="EB_PathPoint",Shape=Enum.PartType.Ball,Size=Vector3.new(size,size,size),Position=pos,Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,CastShadow=false,Material=Enum.Material.Neon,Color=color})
    end
    local function line(parent,a,b,color)
        local d=(b-a).Magnitude
        if d<0.04 then return end
        create("Part",parent,{Name="EB_PathLine",Size=Vector3.new(0.12,0.12,d),CFrame=CFrame.lookAt((a+b)*0.5,b),Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,CastShadow=false,Material=Enum.Material.Neon,Color=color,Transparency=0.15})
    end
    local function filters(character)
        local exclude={}
        for _,p in ipairs(Players:GetPlayers()) do
            if p.Character then table.insert(exclude,p.Character) end
        end
        if character and not table.find(exclude,character) then table.insert(exclude,character) end
        if goalFolder then table.insert(exclude,goalFolder) end
        if drawFolder then table.insert(exclude,drawFolder) end
        local rp=RaycastParams.new()
        rp.FilterType=Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances=exclude
        rp.RespectCanCollide=true
        rp.IgnoreWater=true
        local op=OverlapParams.new()
        op.FilterType=Enum.RaycastFilterType.Exclude
        op.FilterDescendantsInstances=exclude
        op.RespectCanCollide=true
        op.MaxParts=400
        return rp,op
    end
    local function redrawGoals()
        if goalFolder then goalFolder:Destroy() end
        goalFolder=create("Folder",workspace,{Name="EB_SmartGoal"})
        for i,cp in ipairs(checkpoints) do
            local p=point(goalFolder,cp.pos+Vector3.new(0,0.55,0),Color3.fromRGB(233,185,91),0.55)
            local tag=create("BillboardGui",p,{Size=UDim2.fromOffset(34,20),StudsOffset=Vector3.new(0,0.65,0),AlwaysOnTop=true})
            create("TextLabel",tag,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text=tostring(i),TextColor3=C.accent,TextStrokeTransparency=0.3,Font=Enum.Font.GothamBold,TextSize=14})
        end
        if dest then point(goalFolder,dest.pos+Vector3.new(0,0.5,0),Color3.fromRGB(100,220,150),0.7) end
    end
    local function mark(mode)
        local rp=filters(player.Character)
        local ray=mouse.UnitRay
        local hit=workspace:Raycast(ray.Origin,ray.Direction*500,rp)
        if not hit or hit.Normal.Y<0.65 then statusSmart("Aponte diretamente para o topo da plataforma"); return end
        if mode=="point" and #checkpoints>=16 then statusSmart("Limite de 16 pontos"); return end
        cancelWork()
        planned=nil
        setProgress(0)
        removeDraw()
        local info={pos=hit.Position,support=hit.Instance}
        if mode=="point" then
            table.insert(checkpoints,info)
            statusSmart("Ponto "..#checkpoints.." marcado")
        else
            dest=info
            statusSmart(string.format("Final: %s • altura %.2f",hit.Instance.Name,hit.Position.Y))
        end
        redrawGoals()
    end
    local function graph(start,goal,hum,root,rp,op,valid,startSupport,goalSupport,groundY,forceObstacle,diagnostic)
        local delta=goal-start
        local distance=delta.Magnitude
        if distance>250 then return nil,"Trecho acima de 250 studs" end
        local gravity=workspace.Gravity
        local selectedSpeed=autoSprint and 30 or hum.WalkSpeed
        local speed=selectedSpeed*0.94
        if gravity<=0 or speed<=0 then return nil,"Física indisponível" end
        local vy=hum.UseJumpPower and hum.JumpPower or math.sqrt(2*gravity*hum.JumpHeight)
        if hum.UseJumpPower and math.abs(hum.JumpPower-50)<0.1 and math.abs(gravity-196.2)<0.2 then
            vy=math.sqrt(2*gravity*7.26)
        end
        if vy<=0 then return nil,"Física indisponível" end
        local radius=math.clamp(math.max(root.Size.X,root.Size.Z)*0.5,0.7,2)
        local maxUp=vy*vy/(2*gravity)*0.97
        local maxDown=math.min(12,maxUp*1.4)
        local maxRange=speed*(vy+math.sqrt(vy*vy+2*gravity*maxDown))/gravity
        local acceleration=115
        local function travelCapacity(t)
            local ramp=speed/acceleration
            if t<=ramp then return 0.5*acceleration*t*t end
            return speed*(t-ramp*0.5)
        end
        local nodes={start,goal}
        local supports={startSupport,goalSupport}
        local center=(start+goal)*0.5
        local size=Vector3.new(math.abs(delta.X)+36,math.abs(delta.Y)+26,math.abs(delta.Z)+36)
        local parts=workspace:GetPartBoundsInBox(CFrame.new(center),size,op)
        local options={}
        local climbParts={}
        for _,part in ipairs(parts) do
            if part:IsA("TrussPart") and part.Anchored and part.CanCollide then table.insert(climbParts,part) end
        end
        local function groundLike(part,posY)
            if not part or part:IsA("Terrain") then return true end
            if not part:IsA("BasePart") then return true end
            return posY<=groundY+0.85 and (part.Size.X>=24 and part.Size.Z>=24)
        end
        local startGround=groundLike(startSupport,start.Y)
        local endGround=groundLike(goalSupport,goal.Y)
        local walkGround=startSupport==goalSupport and math.abs(delta.Y)<=0.5
        local reasons={}
        local function reject(reason)
            reasons[reason]=(reasons[reason] or 0)+1
            return nil
        end
        if diagnostic then diagnostic.model={speed=speed,gravity=gravity,jumpVelocity=vy,maxUp=maxUp,maxRange=maxRange,sameSupport=startSupport==goalSupport}; diagnostic.rejected=reasons end
        for _,part in ipairs(parts) do
            if part:IsA("BasePart") and part.Anchored and part.CanCollide and part.CFrame.UpVector.Y>0.98 and part.Size.X>=radius*1.4 and part.Size.Z>=radius*1.4 then
                local localMid=part.CFrame:PointToObjectSpace(center)
                local sx=math.max(0,part.Size.X*0.5-radius*0.75)
                local sz=math.max(0,part.Size.Z*0.5-radius*0.75)
                local samples={Vector3.new(math.clamp(localMid.X,-sx,sx),part.Size.Y*0.5,math.clamp(localMid.Z,-sz,sz)),Vector3.new(0,part.Size.Y*0.5,0)}
                if sx>radius*1.5 then
                    table.insert(samples,Vector3.new(sx,part.Size.Y*0.5,0))
                    table.insert(samples,Vector3.new(-sx,part.Size.Y*0.5,0))
                end
                if sz>radius*1.5 then
                    table.insert(samples,Vector3.new(0,part.Size.Y*0.5,sz))
                    table.insert(samples,Vector3.new(0,part.Size.Y*0.5,-sz))
                end
                if sx>radius and sz>radius then
                    for _,dx in ipairs({-sx,sx}) do
                        for _,dz in ipairs({-sz,sz}) do
                            table.insert(samples,Vector3.new(dx,part.Size.Y*0.5,dz))
                        end
                    end
                end
                for _,p in ipairs(samples) do
                    local w=part.CFrame:PointToWorldSpace(p)
                    local hit=workspace:Raycast(w+Vector3.new(0,1.2,0),Vector3.new(0,-2.4,0),rp)
                    if hit and hit.Instance==part and hit.Normal.Y>0.65 then
                        local pos=hit.Position
                        if not groundLike(part,pos.Y) and pos.Y>=math.min(start.Y,goal.Y)-12 and pos.Y<=math.max(start.Y,goal.Y)+math.max(24,delta.Magnitude*0.45) then
                            table.insert(options,{pos=pos,part=part,score=(pos-start).Magnitude+(pos-goal).Magnitude})
                        end
                    end
                end
            end
        end
        if startGround then
            for _,part in ipairs(parts) do
                if part:IsA("BasePart") and part.Anchored and part.CanCollide and not groundLike(part,part.Position.Y+part.Size.Y*0.5) and part.CFrame.UpVector.Y>0.98 then
                    local half=part.Size*0.5
                    local offsets={}
                    for _,margin in ipairs({radius+0.35,radius+0.8,radius+2.0}) do
                        table.insert(offsets,Vector3.new(half.X+margin,0,0))
                        table.insert(offsets,Vector3.new(-half.X-margin,0,0))
                        table.insert(offsets,Vector3.new(0,0,half.Z+margin))
                        table.insert(offsets,Vector3.new(0,0,-half.Z-margin))
                        local projected=part.CFrame:PointToObjectSpace(start)
                        local spanX=math.max(0,half.X-radius)
                        local spanZ=math.max(0,half.Z-radius)
                        local x=math.clamp(projected.X,-spanX,spanX)
                        local z=math.clamp(projected.Z,-spanZ,spanZ)
                        table.insert(offsets,Vector3.new(half.X+margin,0,z))
                        table.insert(offsets,Vector3.new(-half.X-margin,0,z))
                        table.insert(offsets,Vector3.new(x,0,half.Z+margin))
                        table.insert(offsets,Vector3.new(x,0,-half.Z-margin))
                    end
                    for _,offset in ipairs(offsets) do
                        local w=part.CFrame:PointToWorldSpace(offset)
                        local h=workspace:Raycast(Vector3.new(w.X,start.Y+0.9,w.Z),Vector3.new(0,-1.8,0),rp)
                        if h and h.Instance==startSupport and h.Normal.Y>0.65 and (h.Position-start).Magnitude<=35 then
                            table.insert(options,{pos=h.Position,part=h.Instance,score=(h.Position-start).Magnitude+(h.Position-goal).Magnitude+2})
                        end
                    end
                end
            end
        end
        table.sort(options,function(a,b) return a.score<b.score end)
        local function addNode(o)
            for _,n in ipairs(nodes) do if (n-o.pos).Magnitude<0.45 then return end end
            table.insert(nodes,o.pos)
            table.insert(supports,o.part)
        end
        local seenParts={}
        for _,o in ipairs(options) do
            if not seenParts[o.part] then
                seenParts[o.part]=true
                addNode(o)
            end
            if #nodes>=75 then break end
        end
        for _,o in ipairs(options) do
            addNode(o)
            if #nodes>=170 then break end
        end
        local initialFloor=workspace:Raycast(root.Position,Vector3.new(0,-10,0),rp)
        local footOffset=initialFloor and root.Position.Y-initialFloor.Position.Y or math.max(3,hum.HipHeight+root.Size.Y*0.5)
        local head=root.Parent and root.Parent:FindFirstChild("Head")
        local height=math.clamp(footOffset+(head and head:IsA("BasePart") and (head.Position.Y-root.Position.Y+head.Size.Y*0.5) or 1.5),3,6)
        if diagnostic then diagnostic.model.bodyHeight=height; diagnostic.model.footOffset=footOffset end
        local function clearSegment(a,b)
            local horizontal=Vector3.new(b.X-a.X,0,b.Z-a.Z)
            local side=horizontal.Magnitude>0.01 and Vector3.new(-horizontal.Z,0,horizontal.X).Unit*radius*0.65 or Vector3.new(radius*0.65,0,0)
            for _,offset in ipairs({Vector3.new(0,0.65,0),Vector3.new(0,height-0.25,0),Vector3.new(0,height*0.5,0)+side,Vector3.new(0,height*0.5,0)-side}) do
                if workspace:Raycast(a+offset,b-a,rp) then return false end
            end
            return true
        end
        local function lowHop(a,b,from,to)
            local diff=b-a
            local horizontal=planar(diff).Magnitude
            if diff.Y<0.4 or diff.Y>2.5 or horizontal<0.25 or horizontal>5.5 or supports[from]==supports[to] then return nil end
            local ceiling=workspace:Raycast(b+Vector3.new(0,0.15,0),Vector3.new(0,9,0),rp)
            if not ceiling or ceiling.Normal.Y> -0.65 then return nil end
            local headroom=ceiling.Position.Y-b.Y
            if headroom<height+0.1 or headroom>height+2.6 then return nil end
            local direction=planar(diff).Unit
            local actualSpeed=math.max(selectedSpeed,1)
            local cap=math.min(actualSpeed*0.8,12)
            for _,delay in ipairs({0,0.04,0.08,0.12}) do
                for _,fraction in ipairs({1,0.8,0.6}) do
                    local pos=a
                    local vertical=vy
                    local velocity=0
                    local path={a}
                    local touchedCeiling=false
                    local blocked=false
                    local duration=0
                    local dt=1/90
                    for step=1,75 do
                        duration=step*dt
                        local remain=math.max(0,planar(b-pos):Dot(direction))
                        local wanted=duration>=delay and math.min(cap*fraction,remain*12) or 0
                        velocity=math.clamp(wanted,math.max(0,velocity-acceleration*dt),velocity+acceleration*dt)
                        local dx=direction*math.min(remain,velocity*dt)
                        local dy=vertical*dt-0.5*gravity*dt*dt
                        vertical-=gravity*dt
                        if dx.Magnitude>0.001 and not clearSegment(pos,pos+dx) then blocked=true; break end
                        local moved=pos+dx
                        if dy>0 then
                            local top=moved+Vector3.new(0,height-0.03,0)
                            local hit=workspace:Raycast(top,Vector3.new(0,dy+0.05,0),rp)
                            if hit then
                                if hit.Instance~=ceiling.Instance or hit.Normal.Y> -0.65 then blocked=true; break end
                                dy=math.max(0,hit.Position.Y-top.Y-0.05)
                                vertical=0
                                touchedCeiling=true
                            end
                        else
                            local hit=workspace:Raycast(moved+Vector3.new(0,0.04,0),Vector3.new(0,dy-0.08,0),rp)
                            if hit and hit.Normal.Y>0.65 then
                                if hit.Instance==supports[to] and math.abs(hit.Position.Y-b.Y)<=0.18 and planar(b-hit.Position).Magnitude<=0.6 and touchedCeiling then
                                    table.insert(path,hit.Position)
                                    table.insert(path,b)
                                    return {cost=duration+1.3,points=path,kind="lowhop",jump=true,duration=duration,delay=delay,commandSpeed=cap*fraction,ceiling=ceiling.Instance,fromSupport=supports[from],toSupport=supports[to]}
                                end
                                blocked=true
                                break
                            end
                        end
                        local nextPos=moved+Vector3.new(0,dy,0)
                        if not touchedCeiling and not clearSegment(moved,nextPos) then blocked=true; break end
                        pos=nextPos
                        if step%3==0 then table.insert(path,pos) end
                        if pos.Y<a.Y-0.3 then break end
                    end
                end
            end
            return nil
        end
        local function edge(from,to)
            local a,b=nodes[from],nodes[to]
            if forceObstacle and from==1 and to==2 and startGround and endGround and not walkGround then return reject("ground_shortcut") end
            local diff=b-a
            local horizontal=Vector3.new(diff.X,0,diff.Z).Magnitude
            if horizontal<0.1 or horizontal>math.max(22,maxRange) or diff.Y< -maxDown then return reject("distance") end
            if diff.Y>1 and diff.Y<=30 and horizontal<=12 then
                for _,ladder in ipairs(climbParts) do
                    local localA=ladder.CFrame:PointToObjectSpace(a)
                    local localB=ladder.CFrame:PointToObjectSpace(b)
                    local half=ladder.Size*0.5
                    local function near(v,margin)
                        return math.abs(v.X)<=half.X+margin and math.abs(v.Z)<=half.Z+margin
                    end
                    if near(localA,2.5) and near(localB,3.0) and localA.Y>=-half.Y-2 and localA.Y<=half.Y and math.abs(localB.Y-half.Y)<=2.0 then
                        return {cost=diff.Y/7+1.5,points={a,b},kind="climb",jump=false,ladder=ladder,fromSupport=supports[from],toSupport=supports[to]}
                    end
                end
            end
            if math.abs(diff.Y)<=0.8 and horizontal<=22 and clearSegment(a,b) then
                local safe=true
                local steps=math.max(2,math.ceil(horizontal/1.2))
                for k=1,steps-1 do
                    local p=a:Lerp(b,k/steps)
                    local h=workspace:Raycast(p+Vector3.new(0,0.9,0),Vector3.new(0,-1.8,0),rp)
                    if not h or h.Normal.Y<0.65 or (groundLike(h.Instance,h.Position.Y) and not (supports[from]==h.Instance or supports[to]==h.Instance)) then safe=false; break end
                end
                if safe then return {cost=horizontal/speed,points={a,b},kind="walk",jump=false,fromSupport=supports[from],toSupport=supports[to]} end
            end
            local function contactCandidate()
                if diff.Y<0.45 or diff.Y>8.0 or horizontal<0.3 or horizontal>math.min(10,selectedSpeed*0.43) or supports[from]==supports[to] then return nil end
                local surface=supports[to]
                if not surface or not surface:IsA("BasePart") or not surface.Anchored or surface.Size.Y>1.0 then return nil end
                local approach=planar(diff).Unit
                local localB=surface.CFrame:PointToObjectSpace(b)
                local half=surface.Size*0.5
                if math.abs(localB.X)>half.X-0.15 or math.abs(localB.Z)>half.Z-0.15 then return nil end
                local toward=surface.CFrame:VectorToObjectSpace(approach)
                local sideDistance
                if math.abs(toward.X)>math.abs(toward.Z) then sideDistance=half.X-math.abs(localB.X) else sideDistance=half.Z-math.abs(localB.Z) end
                if sideDistance>2.2 then return nil end
                local backing=workspace:Raycast(b+Vector3.new(0,0.8,0),approach*3.5,rp)
                local above=workspace:Raycast(b+Vector3.new(0,0.2,0),Vector3.new(0,7,0),rp)
                if not backing and not above then return nil end
                local points={a,a+Vector3.new(0,math.min(5.5,math.max(2,diff.Y)),0),b}
                return {cost=4+horizontal/selectedSpeed,points=points,kind="contact",jump=true,experimental=true,delay=diff.Y>3 and 0.09 or 0.045,commandSpeed=selectedSpeed,fromSupport=supports[from],toSupport=surface}
            end
            if diff.Y>maxUp or horizontal>maxRange then
                local candidate=contactCandidate()
                if candidate then return candidate end
                return reject("jump_range_or_height")
            end
            local disc=vy*vy-2*gravity*diff.Y
            if disc<0 then return reject("jump_height") end
            local t=(vy+math.sqrt(disc))/gravity
            local feasible=false
            if t>0 then
                for _,delay in ipairs({0,0.04,0.08,0.12,0.16}) do
                    local capacity=travelCapacity(math.max(0,t-delay))
                    if horizontal>capacity*0.98 then continue end
                    feasible=true
                    local ps={a}
                    local prev=a
                    local clear=true
                    local steps=math.max(12,math.ceil(t*30))
                    for k=1,steps do
                        local dt=t*k/steps
                        local fraction=math.clamp(travelCapacity(math.max(0,dt-delay))/math.max(capacity,0.001),0,1)
                        local p=a+Vector3.new(diff.X*fraction,vy*dt-0.5*gravity*dt*dt,diff.Z*fraction)
                        if not clearSegment(prev,p) then clear=false; break end
                        table.insert(ps,p)
                        prev=p
                    end
                    if clear then
                        ps[#ps]=b
                        return {cost=t+0.55,points=ps,kind="jump",jump=true,duration=t,delay=delay,fromSupport=supports[from],toSupport=supports[to]}
                    end
                end
            end
            local short=lowHop(a,b,from,to)
            if short then return short end
            local candidate=contactCandidate()
            if candidate then return candidate end
            return reject(feasible and "arc_collision" or "acceleration")
        end
        if diagnostic then diagnostic.nodeCount=#nodes; diagnostic.nodes={} for k,pos in ipairs(nodes) do table.insert(diagnostic.nodes,{position=xyz(pos),support=supportInfo(supports[k])}) end end
        local direct=edge(1,2)
        if direct and direct.kind=="walk" and walkGround then return {direct} end
        local open={[1]=true}
        local best={[1]=0}
        local came={}
        local closed={}
        local expansions=0
        while next(open) do
            if not valid() then return nil,"Cancelado" end
            local idx,score
            for k in pairs(open) do
                local f=best[k]+(nodes[k]-goal).Magnitude/math.max(speed,1)
                if not score or f<score then idx,score=k,f end
            end
            if idx==2 then
                local result={}
                local at=2
                while came[at] do
                    table.insert(result,1,came[at].edge)
                    at=came[at].from
                end
                return result
            end
            open[idx]=nil
            closed[idx]=true
            expansions+=1
            local nearest={}
            for k,p in ipairs(nodes) do
                if k~=idx and not closed[k] and (p-nodes[idx]).Magnitude<=math.max(24,maxRange+maxDown) then
                    table.insert(nearest,{id=k,d=(p-nodes[idx]).Magnitude})
                end
            end
            table.sort(nearest,function(a,b) return a.d<b.d end)
            for n,candidate in ipairs(nearest) do
                if n>24 and candidate.id~=2 then continue end
                local k=candidate.id
                local e=edge(idx,k)
                if e then
                    local cost=best[idx]+e.cost
                    if not best[k] or cost<best[k] then
                        best[k]=cost
                        came[k]={from=idx,edge=e}
                        open[k]=true
                    end
                end
                if n%4==0 then task.wait(); if not valid() then return nil,"Cancelado" end end
            end
            if expansions>=170 then break end
            task.wait()
        end
        if diagnostic then diagnostic.expansions=expansions; diagnostic.reachable={} for k in pairs(closed) do table.insert(diagnostic.reachable,k) end end
        return nil,"Sem rota entre plataformas ("..#nodes.." pontos)"
    end
    local function drawPlan(edges)
        removeDraw()
        drawFolder=create("Folder",workspace,{Name="EB_SmartPath"})
        local jumps,climbs,segments=0,0,0
        for _,e in ipairs(edges) do
            local color=e.kind=="contact" and Color3.fromRGB(240,130,100) or e.kind=="lowhop" and Color3.fromRGB(190,130,230) or e.kind=="climb" and Color3.fromRGB(115,173,235) or e.jump and Color3.fromRGB(233,185,91) or Color3.fromRGB(100,220,150)
            if e.jump then jumps+=1 end
            if e.kind=="climb" then climbs+=1 end
            for i=2,#e.points do
                if segments>=350 then break end
                line(drawFolder,e.points[i-1]+Vector3.new(0,0.3,0),e.points[i]+Vector3.new(0,0.3,0),color)
                segments+=1
            end
            if segments>=350 then break end
            point(drawFolder,e.points[#e.points]+Vector3.new(0,0.3,0),color,0.32)
        end
        return jumps,climbs
    end
    local function planData(edges)
        local output={}
        for _,e in ipairs(edges) do
            local points={}
            for _,v in ipairs(e.points) do table.insert(points,xyz(v)) end
            table.insert(output,{kind=e.kind,experimental=e.experimental or false,points=points,from=supportInfo(e.fromSupport),to=supportInfo(e.toSupport),duration=e.duration or false,delay=e.delay or false,commandSpeed=e.commandSpeed or false,ceiling=supportInfo(e.ceiling)})
        end
        return output
    end
    local calculate
    local function startRun(plan,attempt,report)
        if running or not plan or #plan.edges==0 then return end
        local char=player.Character
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        local root=char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health<=0 then statusSmart("Personagem indisponível"); return end
        if enabled then setEnabled(false) end
        local p={character=char,hum=hum,root=root,edges=plan.edges,index=1,completed=0,phase="speed",phaseTime=0,stable=0,command=Vector3.zero,connections={},attempt=attempt,report=report,time=0,nextLog=0,footOffset=plan.footOffset}
        running=p
        smartRun.Text="Executando..."
        report.attempt=attempt
        report.finished=false
        report.reason=nil
        lastReport=report
        local rp=filters(char)
        local function watch(signal,fn) table.insert(p.connections,signal:Connect(fn)) end
        local function event(kind,extra)
            local e=extra or {}
            e.kind=kind
            e.t=math.round(p.time*1000)
            e.edge=p.index
            if #report.events<2500 then table.insert(report.events,e) end
        end
        local function move(v)
            p.command=v
            player:Move(v,false)
        end
        local function setPhase(phase)
            p.phase=phase
            p.contactObserved=nil
            p.phaseTime=0
            p.stable=0
            event("phase",{phase=phase})
        end
        local function foot()
            return root.Position-Vector3.new(0,p.footOffset,0)
        end
        local function floor()
            return workspace:Raycast(root.Position,Vector3.new(0,-(p.footOffset+0.65),0),rp)
        end
        local function landedOn(e,pos)
            local hit=floor()
            local target=e.points[#e.points]
            if not hit or hum.FloorMaterial==Enum.Material.Air then return false end
            if e.toSupport and hit.Instance~=e.toSupport then return false end
            return math.abs(hit.Position.Y-target.Y)<=0.75 and planar(target-pos).Magnitude<=0.65
        end
        local function steer(target,maxSpeed,k)
            local delta=planar(target-foot())
            local vel=planar(root.AssemblyLinearVelocity)
            local goal=delta*(k or 5)-vel*0.28
            if goal.Magnitude>maxSpeed then goal=goal.Unit*maxSpeed end
            move(goal/math.max(hum.WalkSpeed,1))
            return delta.Magnitude
        end
        local function fail(reason)
            event("failed",{reason=reason,position=xyz(root.Position),state=hum:GetState().Name,velocity=xyz(root.AssemblyLinearVelocity)})
            stopRun(reason)
            if attempt<2 and alive and hum.Health>0 and hum.FloorMaterial~=Enum.Material.Air and (reason=="Aterrissagem fora da plataforma" or reason=="Caminhada bloqueada" or reason=="Início mudou; recalcule a rota") then
                local ticket=serial
                task.delay(0.35,function()
                    if alive and not busy and not running and serial==ticket and hum.FloorMaterial~=Enum.Material.Air then calculate(true,attempt+1,report) end
                end)
            end
        end
        local function sendJump()
            if p.jumpMethod then return false end
            for _,method in ipairs(methods) do
                p.jumpMethod=method
                local ok,err=pcall(method.send,true,"Space")
                if ok then
                    p.jumpStarted=os.clock()
                    p.jumpHeight=root.Position.Y
                    event("jump_requested",{backend=method.name})
                    task.delay(0.075,function()
                        if p.jumpMethod==method then releaseJump(p) end
                    end)
                    return true
                end
                releaseJump(p)
                event("input_error",{backend=method.name,error=tostring(err)})
            end
            return false
        end
        local function completeEdge()
            move(Vector3.zero)
            p.completed=p.index
            event("edge_completed",{position=xyz(root.Position)})
            setProgress(p.completed/#p.edges)
            p.index+=1
            if p.index>#p.edges then
                stopRun("Rota concluída")
                setProgress(1)
                return
            end
            setPhase("align")
        end
        local function step(dt)
            if running~=p then return end
            if not alive or player.Character~=char or not root.Parent or hum.Health<=0 then fail("Personagem indisponível"); return end
            if overlayOpen() or not focused then fail("Interrompido: menu ou foco"); return end
            p.time+=dt
            if p.phase=="speed" then
                move(Vector3.zero)
                if math.abs(hum.WalkSpeed-plan.speed)<=1 then
                    event("speed_confirmed",{actual=hum.WalkSpeed,expected=plan.speed})
                    setPhase("align")
                elseif not p.sprintRequested then
                    if hum.WalkSpeed<1 then fail("Movimento indisponível"); return end
                    for _,method in ipairs(methods) do
                        p.sprintMethod=method
                        local ok=pcall(method.send,true,"LeftControl")
                        if ok then
                            p.sprintRequested=os.clock()
                            event("sprint_requested",{backend=method.name,expected=plan.speed,actual=hum.WalkSpeed})
                            task.delay(0.06,function()
                                if p.sprintMethod==method then p.sprintMethod=nil; pcall(method.send,false,"LeftControl") end
                            end)
                            break
                        end
                        pcall(method.send,false,"LeftControl")
                        p.sprintMethod=nil
                    end
                    if not p.sprintRequested then fail("Entrada de sprint indisponível") end
                elseif os.clock()-p.sprintRequested>0.8 then fail("Sprint não confirmado") end
                return
            end
            if math.abs(hum.WalkSpeed-plan.speed)>1 then fail("Velocidade alterada; recalcule a rota"); return end
            p.phaseTime+=dt
            local e=p.edges[p.index]
            if not e then stopRun("Rota concluída"); return end
            if p.time>=p.nextLog then
                p.nextLog=p.time+0.10
                if #report.samples<12000 then
                    table.insert(report.samples,{math.round(p.time*1000),p.index,p.phase,xyz(root.Position),xyz(root.AssemblyLinearVelocity),hum:GetState().Name,hum.FloorMaterial.Name,hum.WalkSpeed})
                end
                statusSmart(string.format("%d/%d • %s",p.index,#p.edges,p.phase=="align" and "Alinhando" or p.phase=="air" and "Salto" or p.phase=="walk" and "Caminhando" or p.phase=="climb" and "Escalando" or p.phase=="takeoff" and "Confirmando salto" or "Aterrissagem"))
            end
            local start,target=e.points[1],e.points[#e.points]
            local pos=foot()
            local grounded=hum.FloorMaterial~=Enum.Material.Air
            local vel=root.AssemblyLinearVelocity
            if p.phase=="align" then
                if not grounded or math.abs(pos.Y-start.Y)>0.85 then
                    move(Vector3.zero)
                    if p.phaseTime>2 then fail("Sem apoio no início do trecho") end
                    return
                end
                local hit=floor()
                if e.fromSupport and (not hit or hit.Instance~=e.fromSupport) then fail("Plataforma inicial diferente"); return end
                local distance=planar(start-pos).Magnitude
                if distance>3 then fail("Início mudou; recalcule a rota"); return end
                if distance<=0.13 then
                    move(Vector3.zero)
                    if vel.Magnitude<=0.45 then p.stable+=dt else p.stable=0 end
                    if p.stable>=0.15 then
                        if e.kind=="walk" then setPhase("walk")
                        elseif e.kind=="climb" then setPhase("climb")
                        elseif sendJump() then setPhase("takeoff")
                        else fail("API de salto indisponível") end
                    end
                else
                    p.stable=0
                    steer(start,4,5)
                end
                if running==p and p.phase=="align" and p.phaseTime>5 then fail("Alinhamento não concluído") end
            elseif p.phase=="walk" then
                if not grounded then fail("Perdeu o chão durante caminhada"); return end
                if landedOn(e,pos) then completeEdge(); return end
                local distance=planar(target-pos).Magnitude
                local ahead=distance>0.01 and planar(target-pos).Unit*math.min(0.65,distance) or Vector3.zero
                local probe=workspace:Raycast(root.Position+ahead,Vector3.new(0,-(p.footOffset+0.9),0),rp)
                if distance>0.15 and not probe then fail("Caminho sem apoio"); return end
                steer(target,math.min(plan.speed*0.75,12),5)
                if p.phaseTime>math.max(4,planar(target-start).Magnitude/3+2) then fail("Caminhada bloqueada") end
            elseif p.phase=="takeoff" then
                local dir=planar(target-pos)
                if e.kind=="lowhop" or e.kind=="contact" or (e.delay or 0)>0 then
                    move(Vector3.zero)
                else
                    move(dir.Magnitude>0.01 and dir.Unit*math.min(1,dir.Magnitude/math.max(1,plan.speed*0.20)) or Vector3.zero)
                end
                if vel.Y>8 and root.Position.Y>p.jumpHeight+0.04 then
                    event("jump_confirmed",{delayMs=math.round((os.clock()-p.jumpStarted)*1000),verticalVelocity=vel.Y})
                    setPhase("air")
                elseif os.clock()-p.jumpStarted>0.22 then fail("Salto não confirmado") end
            elseif p.phase=="air" then
                local remaining=planar(target-pos)
                local gravity=workspace.Gravity
                local disc=vel.Y*vel.Y+2*gravity*(pos.Y-target.Y)
                local timeLeft=disc>=0 and math.max(0.07,(vel.Y+math.sqrt(disc))/gravity) or 0.12
                local wanted=remaining/timeLeft
                if wanted.Magnitude>plan.speed then wanted=wanted.Unit*plan.speed end
                if e.kind=="lowhop" or e.kind=="contact" then
                    local cap=e.commandSpeed or 8
                    local desired=p.phaseTime>=(e.delay or 0) and math.min(cap,remaining.Magnitude*10) or 0
                    move(remaining.Magnitude>0.01 and remaining.Unit*desired/math.max(hum.WalkSpeed,1) or Vector3.zero)
                elseif p.phaseTime<(e.delay or 0) then
                    move(Vector3.zero)
                else
                    move(wanted/math.max(hum.WalkSpeed,1))
                end
                if e.kind=="contact" and hum:GetState()==Enum.HumanoidStateType.Climbing then
                    if not p.contactObserved then event("climb_contact",{position=xyz(root.Position)}); p.contactObserved=true end
                end
                if grounded and p.phaseTime>0.10 and vel.Y<=3 then
                    if landedOn(e,pos) then setPhase("settle")
                    else
                        local hit=floor()
                        if hit and hit.Instance==e.toSupport and planar(target-pos).Magnitude<=2.0 then setPhase("settle")
                        else fail("Aterrissagem fora da plataforma") end
                    end
                elseif p.phaseTime>1.8 or pos.Y<math.min(start.Y,target.Y)-3 then fail("Salto fora da trajetória") end
            elseif p.phase=="settle" then
                local hit=floor()
                if not grounded or (e.toSupport and (not hit or hit.Instance~=e.toSupport)) then fail("Perdeu a plataforma na aterrissagem"); return end
                if landedOn(e,pos) and vel.Magnitude<=0.6 then completeEdge(); return end
                steer(target,3.5,5)
                if p.phaseTime>3 then fail("Não estabilizou na plataforma") end
            elseif p.phase=="climb" then
                if landedOn(e,pos) then setPhase("settle"); return end
                if not e.ladder or not e.ladder.Parent then fail("Escada indisponível"); return end
                local ladder=e.ladder
                local localPos=ladder.CFrame:PointToObjectSpace(root.Position)
                local goal=ladder.CFrame:PointToWorldSpace(Vector3.new(0,localPos.Y,0))
                local direction=planar(goal-root.Position)
                if pos.Y>=target.Y-0.45 then direction=planar(target-pos) end
                move(direction.Magnitude>0.02 and direction.Unit*0.8 or Vector3.zero)
                if p.phaseTime>math.max(6,math.abs(target.Y-start.Y)/3+3) then fail("Escalada não confirmada") end
            end
        end
        watch(RunService.PreSimulation,function(dt)
            local ok,err=pcall(step,math.max(0,dt))
            if not ok and running==p then warn("[EB SMART] "..tostring(err)); fail("Falha no motor: "..tostring(err)) end
        end)
        RunService:BindToRenderStep(execName,Enum.RenderPriority.Input.Value+1,function()
            if running~=p then return end
            local ok=pcall(function() player:Move(p.command,false) end)
            if not ok then stopRun("Falha ao movimentar") end
        end)
        RunService:BindToRenderStep(cameraName,Enum.RenderPriority.Camera.Value+1,function(dt)
            if running~=p or not autoCamera then return end
            local camera=workspace.CurrentCamera
            local e=p.edges[p.index]
            if not camera or not e then return end
            local direction=planar(e.points[#e.points]-root.Position)
            if direction.Magnitude<0.4 then return end
            local focus=root.Position+Vector3.new(0,1.5,0)
            local offset=camera.CFrame.Position-focus
            local distance=math.clamp(planar(offset).Magnitude,5,18)
            local desired=focus-direction.Unit*distance+Vector3.new(0,math.clamp(offset.Y,2.5,8),0)
            local hit=workspace:Raycast(focus,desired-focus,rp)
            if hit then desired=hit.Position+(focus-hit.Position).Unit*0.5 end
            if (desired-focus).Magnitude>0.3 then
                camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(desired,focus+direction.Unit*1.5),math.clamp(dt*5,0,1))
            end
        end)
        watch(hum.Died,function() if running==p then stopRun("Personagem morreu") end end)
        event("execution_start",{speed=plan.speed,position=xyz(root.Position)})
    end
    calculate=function(execute,attempt,existing)
        if busy or running then statusSmart("Pare a atividade atual"); return end
        if not dest then statusSmart("Marque o final primeiro"); return end
        local character=player.Character
        local hum=character and character:FindFirstChildOfClass("Humanoid")
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health<=0 then statusSmart("Personagem indisponível"); return end
        if hum.FloorMaterial==Enum.Material.Air or hum.WalkSpeed<1 then statusSmart("Comece parado no chão"); return end
        local rp,op=filters(character)
        local floor=workspace:Raycast(root.Position,Vector3.new(0,-10,0),rp)
        if not floor then statusSmart("Comece no chão"); return end
        local initial={pos=floor.Position,support=floor.Instance}
        local targets=table.clone(checkpoints)
        table.insert(targets,dest)
        local report=existing or {version="EB_SMART/4.0",placeId=game.PlaceId,gravity=workspace.Gravity,speed=hum.WalkSpeed,jumpPower=hum.JumpPower,jumpHeight=hum.JumpHeight,useJumpPower=hum.UseJumpPower,events={},samples={},sampleSchema={"tMs","edge","phase","position","velocity","state","floor","walkSpeed"},maps={}}
        lastReport=report
        local map={start=xyz(initial.pos),targets={},parts={},reason=false}
        for _,target in ipairs(targets) do table.insert(map.targets,{position=xyz(target.pos),support=supportInfo(target.support)}) end
        local seen={}
        local previous=initial
        for _,target in ipairs(targets) do
            local d=target.pos-previous.pos
            local size=Vector3.new(math.abs(d.X)+36,math.abs(d.Y)+26,math.abs(d.Z)+36)
            for _,part in ipairs(workspace:GetPartBoundsInBox(CFrame.new((target.pos+previous.pos)*0.5),size,op)) do
                if not seen[part] and #map.parts<400 then seen[part]=true; table.insert(map.parts,supportInfo(part)) end
            end
            previous=target
        end
        table.insert(report.maps,map)
        removeDraw()
        planned=nil
        setProgress(0)
        serial+=1
        local id=serial
        busy=true
        local function valid() return alive and serial==id and player.Character==character and hum.Health>0 end
        statusSmart("Analisando plataformas...")
        task.spawn(function()
            local ok,err=pcall(function()
                local edges={}
                local previous=initial
                local groundY=math.min(initial.pos.Y,targets[#targets].pos.Y)
                for i,target in ipairs(targets) do
                    if not valid() then return end
                    statusSmart("Calculando trecho "..i.."/"..#targets)
                    map.segments=map.segments or {}
                    local segment={index=i,start=xyz(previous.pos),goal=xyz(target.pos),startSupport=supportInfo(previous.support),goalSupport=supportInfo(target.support)}
                    table.insert(map.segments,segment)
                    local result,reason=graph(previous.pos,target.pos,hum,root,rp,op,valid,previous.support,target.support,groundY,#targets==1,segment)
                    if not valid() then return end
                    if not result then
                        segment.reason=reason
                        map.reason=reason
                        report.reason=reason
                        statusSmart("Trecho "..i..": sem rota • marque um ponto")
                        warn("[EB SMART] "..tostring(reason))
                        return
                    end
                    segment.edgeCount=#result
                    for _,edgeItem in ipairs(result) do table.insert(edges,edgeItem) end
                    previous=target
                end
                if not valid() then return end
                if #edges==0 then statusSmart("Já está no destino"); return end
                planned={edges=edges,speed=autoSprint and 30 or hum.WalkSpeed,footOffset=root.Position.Y-floor.Position.Y,start=initial.pos}
                map.route=planData(edges)
                local jumps,climbs=drawPlan(edges)
                statusSmart(string.format("%d etapas • %d pulos • %d escaladas",#edges,jumps,climbs))
                if execute then
                    busy=false
                    startRun(planned,attempt or 1,report)
                end
            end)
            if serial==id then
                busy=false
                if not ok then
                    report.reason=tostring(err)
                    statusSmart("Falha no cálculo • exporte diagnóstico")
                    warn("[EB SMART] "..tostring(err))
                end
            end
        end)
    end
    local function execute()
        if busy or running then return end
        if not dest then statusSmart("Marque a plataforma final"); return end
        calculate(true,1)
    end
    local function selectMode(mode)
        selecting=selecting==mode and nil or mode
        smartMark.Text=selecting=="goal" and "Cancelar" or "Final"
        smartPoint.Text=selecting=="point" and "Cancelar" or "+ Ponto"
        statusSmart(selecting=="point" and "Clique em um ponto intermediário" or selecting=="goal" and "Clique na plataforma final" or "Seleção cancelada")
    end
    connect(smartPoint.Activated,function() selectMode("point") end)
    connect(smartMark.Activated,function() selectMode("goal") end)
    connect(smartCalc.Activated,function() calculate(false,1) end)
    connect(smartRun.Activated,execute)
    connect(smartStop.Activated,function() cancelWork("Interrompido") end)
    connect(smartExport.Activated,exportReport)
    connect(smartCamera.Activated,function()
        autoCamera=not autoCamera
        smartCamera.Text=autoCamera and "Câmera: auto" or "Câmera: livre"
    end)
    connect(smartSprint.Activated,function()
        if running or busy then return end
        autoSprint=not autoSprint
        planned=nil
        removeDraw()
        smartSprint.Text=autoSprint and "Sprint: auto" or "Sprint: atual"
        statusSmart("Recalcule a rota")
    end)
    connect(smartClear.Activated,clearSmart)
    connect(UIS.InputBegan,function(input,processed)
        if UIS:GetFocusedTextBox() then return end
        local key=input.KeyCode.Name
        if running and (key=="W" or key=="A" or key=="S" or key=="D" or key=="Space" and not running.jumpMethod) then
            cancelWork("Controle manual retomado"); return
        end
        if input.KeyCode==Enum.KeyCode.F10 then cancelWork("Interrompido"); return end
        if processed then return end
        if input.KeyCode==Enum.KeyCode.F7 then execute(); return end
        local mode=nil
        if input.KeyCode==Enum.KeyCode.F5 then mode="point"
        elseif input.KeyCode==Enum.KeyCode.F6 then mode="goal"
        elseif selecting and input.UserInputType==Enum.UserInputType.MouseButton1 then mode=selecting end
        if mode then
            selecting=nil
            smartMark.Text="Final"
            smartPoint.Text="+ Ponto"
            mark(mode)
        end
    end)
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
    if clearSmart then pcall(clearSmart) end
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
