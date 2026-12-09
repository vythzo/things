local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local PathfindingService = game:GetService("PathfindingService")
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
label(header," /  v17.0",37,0,110,35,11,C.muted,Enum.Font.GothamMedium)
local close=create("TextButton",panel,{Text="×",Position=UDim2.fromOffset(262,9),Size=UDim2.fromOffset(26,26),BackgroundTransparency=1,TextColor3=C.muted,Font=Enum.Font.Gotham,TextSize=21,AutoButtonColor=false})
create("Frame",panel,{Position=UDim2.fromOffset(15,43),Size=UDim2.fromOffset(270,1),BackgroundColor3=C.line,BorderSizePixel=0})
local tabs={}
local pages={}
for i,name in ipairs({"Treino","PvP","Missões"}) do
    local tab=create("TextButton",panel,{Name="Tab"..i,Text=name,Position=UDim2.fromOffset(15+(i-1)*92,50),Size=UDim2.fromOffset(86,28),BackgroundColor3=C.surface,BorderSizePixel=0,TextColor3=C.muted,TextSize=12,Font=Enum.Font.GothamMedium,AutoButtonColor=false})
    corner(tab,7)
    local page
    if i==1 then
        page=create("ScrollingFrame",panel,{Name="Page"..i,Position=UDim2.fromOffset(0,86),Size=UDim2.fromOffset(300,403),CanvasSize=UDim2.fromOffset(0,615),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=C.accent,ScrollingDirection=Enum.ScrollingDirection.Y,Visible=true})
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
label(training,"TAS • Parkour",15,121,178,26,14,C.text,Enum.Font.GothamMedium)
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
local tasPartPrev=tasButton("‹",15,188,32,28)
local tasPartNext=tasButton("›",253,188,32,28)
local tasPart=label(training,"Parte 1",51,188,198,28,12,C.text,Enum.Font.GothamMedium)
tasPart.TextXAlignment=Enum.TextXAlignment.Center
local tasRecord=tasButton("● Gravar",15,223,132,32)
local tasPlay=tasButton("▶ Reproduzir",153,223,132,32)
local tasPause=tasButton("Pausar",15,261,86,28)
local tasStop=tasButton("Parar",107,261,86,28)
local tasExport=tasButton("Exportar",199,261,86,28)
local tasGhost=tasButton("Prévia exata • fantasma",15,295,270,28)
local tasCompare=tasButton("Exportar teste",15,329,132,28)
local tasClearTrace=tasButton("Limpar linhas",153,329,132,28)
local tasProgress=create("Frame",training,{Position=UDim2.fromOffset(15,366),Size=UDim2.fromOffset(270,5),BackgroundColor3=C.off,BorderSizePixel=0})
corner(tasProgress,3)
local tasFill=create("Frame",tasProgress,{Size=UDim2.fromScale(0,1),BackgroundColor3=C.accent,BorderSizePixel=0})
corner(tasFill,3)
local tasStats=label(training,"0,0 s • 0 amostras",15,378,270,17,11,C.muted)
local tasStatus=label(training,"F7 grava • F9 reproduz • F10 para",15,400,270,17,10,C.muted)
tasStatus.TextTruncate=Enum.TextTruncate.AtEnd
create("Frame",training,{Position=UDim2.fromOffset(15,431),Size=UDim2.fromOffset(270,1),BackgroundColor3=C.line,BorderSizePixel=0})
label(training,"Smart Parkour",15,436,200,26,14,C.text,Enum.Font.GothamMedium)
local smartPoint=tasButton("+ Ponto",15,469,86,30)
local smartMark=tasButton("Final",107,469,86,30)
local smartCalc=tasButton("Calcular",199,469,86,30)
local smartClear=tasButton("Limpar",15,505,67,28)
local smartStatus=label(training,"Marque o destino",91,505,194,28,10,C.muted)
smartStatus.TextTruncate=Enum.TextTruncate.AtEnd
local smartHint=label(training,"F5: ponto • F6: final • prévia",15,537,270,15,10,C.muted)
smartHint.TextTruncate=Enum.TextTruncate.AtEnd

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
    local mouse=player:GetMouse()
    local function statusSmart(value)
        if alive then smartStatus.Text=value end
    end
    local function removeDraw()
        if drawFolder then drawFolder:Destroy(); drawFolder=nil end
    end
    clearSmart=function()
        serial+=1
        busy=false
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
        if not mouse.Target then statusSmart("Aponte para uma plataforma"); return end
        local rp=filters(player.Character)
        local hit=workspace:Raycast(mouse.Hit.Position+Vector3.new(0,2,0),Vector3.new(0,-4,0),rp)
        if not hit or hit.Normal.Y<0.65 then statusSmart("Selecione o topo da plataforma"); return end
        if mode=="point" and #checkpoints>=16 then statusSmart("Limite de 16 pontos"); return end
        serial+=1
        busy=false
        removeDraw()
        local info={pos=hit.Position,support=hit.Instance}
        if mode=="point" then
            table.insert(checkpoints,info)
            statusSmart("Ponto "..#checkpoints.." marcado")
        else
            dest=info
            statusSmart("Final marcado • "..#checkpoints.." pontos")
        end
        redrawGoals()
    end
    local function graph(start,goal,hum,root,rp,op,valid,startSupport,goalSupport,groundY,forceObstacle)
        local delta=goal-start
        local distance=delta.Magnitude
        if distance>250 then return nil,"Trecho acima de 250 studs" end
        local gravity=workspace.Gravity
        local speed=hum.WalkSpeed*0.85
        local vy=hum.UseJumpPower and hum.JumpPower or math.sqrt(2*gravity*hum.JumpHeight)
        if gravity<=0 or speed<=0 or vy<=0 then return nil,"Física indisponível" end
        local radius=math.clamp(math.max(root.Size.X,root.Size.Z)*0.5,0.7,2)
        local maxUp=vy*vy/(2*gravity)*0.9
        local maxDown=math.min(12,maxUp*1.4)
        local maxRange=speed*(vy+math.sqrt(vy*vy+2*gravity*maxDown))/gravity
        local nodes={start,goal}
        local supports={startSupport,goalSupport}
        local center=(start+goal)*0.5
        local size=Vector3.new(math.abs(delta.X)+36,math.abs(delta.Y)+26,math.abs(delta.Z)+36)
        local parts=workspace:GetPartBoundsInBox(CFrame.new(center),size,op)
        local options={}
        local function groundLike(part,posY)
            if not part or part:IsA("Terrain") then return true end
            if not part:IsA("BasePart") then return true end
            return posY<=groundY+0.85 and (part.Size.X>=24 and part.Size.Z>=24)
        end
        local startGround=groundLike(startSupport,start.Y)
        local endGround=groundLike(goalSupport,goal.Y)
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
        table.sort(options,function(a,b) return a.score<b.score end)
        local function addNode(o)
            for _,n in ipairs(nodes) do if (n-o.pos).Magnitude<0.85 then return end end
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
        local height=math.clamp(hum.HipHeight+root.Size.Y,3,6)
        local function clearSegment(a,b)
            local horizontal=Vector3.new(b.X-a.X,0,b.Z-a.Z)
            local side=horizontal.Magnitude>0.01 and Vector3.new(-horizontal.Z,0,horizontal.X).Unit*radius*0.65 or Vector3.new(radius*0.65,0,0)
            for _,offset in ipairs({Vector3.new(0,0.65,0),Vector3.new(0,height-0.25,0),Vector3.new(0,height*0.5,0)+side,Vector3.new(0,height*0.5,0)-side}) do
                if workspace:Raycast(a+offset,b-a,rp) then return false end
            end
            return true
        end
        local function edge(from,to)
            local a,b=nodes[from],nodes[to]
            if forceObstacle and from==1 and to==2 and startGround and endGround then return nil end
            local diff=b-a
            local horizontal=Vector3.new(diff.X,0,diff.Z).Magnitude
            if horizontal<0.1 or horizontal>math.max(14,maxRange) or diff.Y>math.max(maxUp,1) or diff.Y< -maxDown then return nil end
            if math.abs(diff.Y)<=0.8 and horizontal<=14 and clearSegment(a,b) then
                local safe=true
                local steps=math.max(2,math.ceil(horizontal/1.2))
                for k=1,steps-1 do
                    local p=a:Lerp(b,k/steps)
                    local h=workspace:Raycast(p+Vector3.new(0,0.9,0),Vector3.new(0,-1.8,0),rp)
                    if not h or h.Normal.Y<0.65 or (groundLike(h.Instance,h.Position.Y) and not (from==1 and startGround or to==2 and endGround)) then safe=false; break end
                end
                if safe then return {cost=horizontal/speed,points={a,b},jump=false} end
            end
            if diff.Y>maxUp or horizontal>maxRange then return nil end
            local disc=vy*vy-2*gravity*diff.Y
            if disc<0 then return nil end
            local t=(vy+math.sqrt(disc))/gravity
            if t<=0 or horizontal>speed*t then return nil end
            local ps={a}
            local prev=a
            local steps=math.max(8,math.ceil(t*16))
            for k=1,steps do
                local f=k/steps
                local dt=t*f
                local p=a+Vector3.new(diff.X*f,vy*dt-0.5*gravity*dt*dt,diff.Z*f)
                if not clearSegment(prev,p) then return nil end
                table.insert(ps,p)
                prev=p
            end
            return {cost=t+0.25,points=ps,jump=true}
        end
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
                if k~=idx and not closed[k] and (p-nodes[idx]).Magnitude<=math.max(15,maxRange+maxDown) then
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
        return nil,"Sem rota entre plataformas ("..#nodes.." pontos)"
    end
    local function calculate()
        if busy then statusSmart("Calculando..."); return end
        if not dest then statusSmart("Marque o final primeiro"); return end
        local character=player.Character
        local hum=character and character:FindFirstChildOfClass("Humanoid")
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health<=0 then statusSmart("Personagem indisponível"); return end
        local rp,op=filters(character)
        local floor=workspace:Raycast(root.Position,Vector3.new(0,-10,0),rp)
        if not floor then statusSmart("Comece no chão"); return end
        local initial={pos=floor.Position,support=floor.Instance}
        local targets=table.clone(checkpoints)
        table.insert(targets,dest)
        removeDraw()
        serial+=1
        local id=serial
        busy=true
        local function valid() return alive and serial==id and player.Character==character end
        statusSmart("Analisando plataformas...")
        task.spawn(function()
            local ok,err=pcall(function()
                local edges={}
                local previous=initial
                local groundY=math.min(initial.pos.Y,targets[#targets].pos.Y)
                for i,target in ipairs(targets) do
                    if not valid() then return end
                    statusSmart("Calculando trecho "..i.."/"..#targets)
                    local result,reason=graph(previous.pos,target.pos,hum,root,rp,op,valid,previous.support,target.support,groundY,#targets==1)
                    if not valid() then return end
                    if not result then
                        statusSmart("Trecho "..i..": sem rota")
                        warn("[EB Smart Parkour] Trecho "..i..": "..tostring(reason))
                        return
                    end
                    for _,edgeItem in ipairs(result) do table.insert(edges,edgeItem) end
                    previous=target
                end
                local kind="Plataformas"
                if not valid() then return end
                drawFolder=create("Folder",workspace,{Name="EB_SmartPath"})
                local jumps,segments=0,0
                for _,e in ipairs(edges) do
                    local color=e.jump and Color3.fromRGB(233,185,91) or Color3.fromRGB(100,220,150)
                    if e.jump then jumps+=1 end
                    for i=2,#e.points do
                        if segments>=350 then break end
                        line(drawFolder,e.points[i-1]+Vector3.new(0,0.3,0),e.points[i]+Vector3.new(0,0.3,0),color)
                        segments+=1
                    end
                    if segments>=350 then break end
                    point(drawFolder,e.points[#e.points]+Vector3.new(0,0.3,0),color,0.32)
                end
                statusSmart(kind..": "..#edges.." trechos, "..jumps.." pulos")
                print("[EB Smart Parkour] "..kind.." | "..#edges.." trechos | "..jumps.." pulos | prévia apenas")
            end)
            if serial==id then busy=false; if not ok then statusSmart("Falha no cálculo"); warn("[EB Smart Parkour] "..tostring(err)) end end
        end)
    end
    local function selectMode(mode)
        selecting=selecting==mode and nil or mode
        smartMark.Text=selecting=="goal" and "Cancelar" or "Final"
        smartPoint.Text=selecting=="point" and "Cancelar" or "+ Ponto"
        statusSmart(selecting=="point" and "Clique em um ponto intermediário" or selecting=="goal" and "Clique na plataforma final" or "Seleção cancelada")
    end
    connect(smartPoint.Activated,function() selectMode("point") end)
    connect(smartMark.Activated,function() selectMode("goal") end)
    connect(smartCalc.Activated,calculate)
    connect(smartClear.Activated,clearSmart)
    connect(UIS.InputBegan,function(input,processed)
        if processed or UIS:GetFocusedTextBox() then return end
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

local stopTAS,stopPlayback,clearTASTrace
do
    local routes={"Parkour 1","Parkour 2","Parkour 3","Parkour 4","Torre 1","Torre 2"}
    local routeIndex=1
    local recording=nil
    local latest=nil
    local partIndex=1
    local savedRoutes={}
    local playing=nil
    local comparison=nil
    local trialNumber=0
    local traceFolder=nil
    local allowed={W=true,A=true,S=true,D=true,Up=true,Down=true,Left=true,Right=true,Space=true,LeftShift=true,RightShift=true,LeftControl=true,RightControl=true}
    local maxDuration=600
    local maxFrames=36000
    local maxEvents=12000
    local sampleInterval=1/60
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
        e.simT=math.round(rec.simMs or 0)
        e.type=kind
        table.insert(rec.data.events,e)
    end
    local function sample(rec,dt)
        if player.Character~=rec.character or not rec.root.Parent or not rec.hum.Parent then return false end
        if #rec.data.samples>=maxFrames then return false end
        local root,hum=rec.root,rec.hum
        local cam=workspace.CurrentCamera
        local frame={math.round(rec.simMs or 0),cf(root.CFrame),v3(root.AssemblyLinearVelocity),v3(root.AssemblyAngularVelocity),v3(hum.MoveDirection),hum:GetState().Name,hum.FloorMaterial.Name,hum.WalkSpeed,hum.JumpPower,hum.JumpHeight,hum.Jump,cam and cf(cam.CFrame) or false,hum.AutoRotate,hum.UseJumpPower,UIS.MouseBehavior.Name,v3(hum.CameraOffset),cam and cam.FieldOfView or 70,cam and cf(cam.Focus) or false,rounded((dt or 0)*1000),rec.ping or false}
        table.insert(rec.data.samples,frame)
        return true
    end
    local function slotKey()
        return routes[routeIndex]:gsub(" ","_").."_part_"..string.format("%02d",partIndex)
    end
    local function slotFile()
        return slotKey()..".json"
    end
    local function loadSlot()
        latest=savedRoutes[slotKey()]
        if latest or type(readfile)~="function" then return end
        for _,file in ipairs({"EB_TAS/"..slotFile(),slotFile()}) do
            local ok,value=pcall(function()
                if type(isfile)=="function" and not isfile(file) then return nil end
                return HttpService:JSONDecode(readfile(file))
            end)
            if ok and type(value)=="table" and value.placeId==game.PlaceId and value.route==routes[routeIndex] and value.part==partIndex and type(value.samples)=="table" and #value.samples>=2 then
                value.saved=true
                latest=value
                savedRoutes[slotKey()]=value
                break
            end
        end
    end
    local function updateTAS()
        tasPart.Text="Parte "..partIndex
        tasPlay.Text=playing and not playing.ghost and (playing.phase=="approach" and "Indo ao início" or "Reproduzindo") or "▶ Reproduzir"
        tasGhost.Text=playing and playing.ghost and "Prévia em execução" or "Prévia exata • fantasma"
        tasPause.Text=playing and playing.paused and "Continuar" or "Pausar"
        tasFill.Size=UDim2.fromScale(playing and math.clamp(playing.time/math.max(1,playing.duration),0,1) or 0,1)
        tasRoute.Text=routes[routeIndex]
        tasBadge.Text=recording and "REC" or (latest and "SALVO*" or "PRONTO")
        tasBadge.TextColor3=recording and Color3.fromRGB(235,100,100) or C.muted
        tasRecord.Text=recording and "■  Parar e salvar" or "●  Gravar"
        tasRecord.BackgroundColor3=recording and Color3.fromRGB(82,31,35) or C.surface
        tasRecord.TextColor3=recording and Color3.fromRGB(255,220,220) or C.text
        if recording then
            tasStats.Text=string.format("%.1f s  •  %d amostras",elapsed(recording)/1000,#recording.data.samples)
        elseif playing then
            tasStats.Text=playing.phase=="approach" and "Retornando ao início da gravação" or string.format("%.1f / %.1f s • %d%%",playing.time/1000,playing.duration/1000,math.floor(math.clamp(playing.time/math.max(1,playing.duration),0,1)*100))
            tasBadge.Text=playing.paused and "PAUSA" or (playing.ghost and "GHOST" or (playing.phase=="approach" and "INÍCIO" or "PLAY"))
            tasBadge.TextColor3=C.accent
        elseif latest then
            tasStats.Text=string.format("%.1f s  •  %d amostras",latest.durationMs/1000,#latest.samples)
            tasBadge.Text=latest.saved and "SALVO" or "CAPTURADO"
        else
            tasStats.Text="Sem gravação nesta parte"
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
        rec.data.wallDurationMs=elapsed(rec)
        rec.data.durationMs=rec.data.samples[#rec.data.samples] and rec.data.samples[#rec.data.samples][1] or 0
        rec.data.stopReason=reason
        rec.data.sampleCount=#rec.data.samples
        rec.data.eventCount=#rec.data.events
        rec.data.effectiveHz=rec.data.durationMs>0 and rounded(math.max(0,#rec.data.samples-1)/(rec.data.durationMs/1000)) or 0
        latest=rec.data
        savedRoutes[rec.slot]=latest
        updateTAS()
        exportLatest()
    end
    local function startTAS()
        if recording or playing then return end
        local character=player.Character
        local hum=character and character:FindFirstChildOfClass("Humanoid")
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health<=0 then tasStatus.Text="Personagem indisponível"; return end
        local route=routes[routeIndex]
        local timestamp=DateTime.now().UnixTimestampMillis
        local data={
            version="EB_TAS/5.0",route=route,part=partIndex,placeId=game.PlaceId,createdAtMs=timestamp,
            filename=slotFile(),
            gravity=workspace.Gravity,targetHz=60,samples={},events={},droppedEvents=0,
            sampleSchema={"tMs","rootCFrame","linearVelocity","angularVelocity","moveDirection","humanoidState","floorMaterial","walkSpeed","jumpPower","jumpHeight","jump","cameraCFrame","autoRotate","useJumpPower","mouseBehavior","cameraOffset","fieldOfView","cameraFocus","simulationDtMs","pingMs"},
            cframeSchema={"x","y","z","r00","r01","r02","r10","r11","r12","r20","r21","r22"}
        }
        local rec={started=os.clock(),simMs=0,nextPing=0,ping=false,data=data,slot=slotKey(),character=character,root=root,hum=hum,connections={},pressed={},nextSample=0,nextUI=0}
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
            if recording~=rec or UIS:GetFocusedTextBox() or not allowed[key] or rec.pressed[key] then return end
            rec.pressed[key]=true
            event(rec,"key_down",{key=key,processed=processed})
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
        watch(RunService.PostSimulation,function(dt)
            if recording~=rec then return end
            local t=os.clock()-rec.started
            if t>=maxDuration or #data.samples>=maxFrames then stopTAS("limit"); return end
            rec.simMs+=math.max(0,dt)*1000
            if t>=rec.nextPing then
                rec.nextPing=t+0.5
                local ok,ping=pcall(function() return player:GetNetworkPing()*1000 end)
                rec.ping=ok and rounded(ping) or false
            end
            if not sample(rec,dt) then stopTAS("character_changed"); return end
            if t>=rec.nextUI then
                rec.nextUI=t+0.2
                updateTAS()
            end
        end)
        tasStatus.Text="Gravando • F7 para finalizar"
        updateTAS()
    end
    local renderName="EB_TASPlayback_"..tostring(DateTime.now().UnixTimestampMillis)
    local function number(n)
        return type(n)=="number" and n==n and math.abs(n)<1e8
    end
    local function vectorOf(v)
        if type(v)~="table" then return nil end
        for i=1,3 do if not number(v[i]) then return nil end end
        return Vector3.new(v[1],v[2],v[3])
    end
    local function cframeOf(v)
        if type(v)~="table" then return nil end
        for i=1,12 do if not number(v[i]) then return nil end end
        return CFrame.new(table.unpack(v,1,12))
    end
    local function positionOf(frame)
        return frame and vectorOf(frame[2])
    end
    local function motionOf(frame)
        return vectorOf(frame[5]) or Vector3.zero
    end
    local function planar(v)
        return Vector3.new(v.X,0,v.Z)
    end
    local function validRecording(data)
        if type(data)~="table" or data.placeId~=game.PlaceId or type(data.samples)~="table" or #data.samples<2 or #data.samples>maxFrames then return false end
        local prev=-1
        for _,f in ipairs(data.samples) do
            if type(f)~="table" or not number(f[1]) or f[1]<prev or not cframeOf(f[2]) or not vectorOf(f[5]) then return false end
            prev=f[1]
        end
        return prev>0 and prev<=maxDuration*1000+5000
    end
    clearTASTrace=function()
        if traceFolder then traceFolder:Destroy(); traceFolder=nil end
    end
    local function exportComparison()
        if not comparison then tasStatus.Text="Nenhum teste disponível"; return end
        local ok,json=pcall(function() return HttpService:JSONEncode(comparison) end)
        if not ok then warn("[EB TEST] JSON: "..tostring(json)); return end
        local filename="EB_TAS_Test.json"
        if type(writefile)=="function" and pcall(writefile,filename,json) then
            local unique=comparison.filename
            if unique then pcall(writefile,unique,json) end
            print("[EB TEST] Salvo: "..filename..(unique and (" | "..unique) or ""))
            return
        end
        if type(setclipboard)=="function" and pcall(setclipboard,json) then
            print("[EB TEST] JSON copiado")
            return
        end
        for i=1,#json,6000 do print("[EB TEST] "..math.floor((i-1)/6000+1)..": "..json:sub(i,i+5999)) end
    end
    local function finishComparison(p,reason)
        local d=p.diag
        if not d then return end
        d.reason=reason or "encerrado"
        d.replayMs=rounded(p.time)
        d.actualCount=#d.samples
        d.meanError=d.actualCount>0 and rounded((p.errorSum or 0)/d.actualCount) or false
        d.maxError=rounded(p.maxError or 0)
        d.speedMismatchFrames=p.speedMismatchFrames or 0
        comparison=d
        exportComparison()
        clearTASTrace()
        if not gui.Parent or #d.samples<2 then return end
        traceFolder=create("Folder",workspace,{Name="EB_TAS_Comparison"})
        local function line(a,b,color)
            local length=(b-a).Magnitude
            if length<0.025 then return end
            create("Part",traceFolder,{Name="Trace",Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,CastShadow=false,Size=Vector3.new(0.09,0.09,length),CFrame=CFrame.lookAt((a+b)*0.5,b),Color=color,Material=Enum.Material.Neon})
        end
        local stride=math.max(1,math.ceil((#d.samples-1)/130))
        for i=1,#d.samples-1,stride do
            local a,b=d.samples[i],d.samples[math.min(i+stride,#d.samples)]
            line(vectorOf(a[2]),vectorOf(b[2]),Color3.fromRGB(102,224,155))
            line(vectorOf(a[3])+Vector3.new(0,0.12,0),vectorOf(b[3])+Vector3.new(0,0.12,0),Color3.fromRGB(241,155,84))
        end
    end
    local function restoreView(p)
        if not p.viewModified then return end
        if p.hum.Parent then
            p.hum.AutoRotate=p.oldAutoRotate
            p.hum.CameraOffset=p.oldOffset
        end
        local camera=p.camera
        if camera and workspace.CurrentCamera==camera then
            camera.CameraType=p.oldCameraType
            camera.CameraSubject=p.oldSubject
            camera.FieldOfView=p.oldFOV
        end
        UIS.MouseBehavior=p.oldMouse
    end
    stopPlayback=function(reason)
        local p=playing
        if not p then return end
        playing=nil
        RunService:UnbindFromRenderStep(renderName)
        for _,c in ipairs(p.connections) do c:Disconnect() end
        if p.ghost then
            if p.model then p.model:Destroy() end
        else
            if p.sprintHeld then pcall(p.sprintHeld.send,false,"LeftControl"); p.sprintHeld=nil end
            if p.jumpHeld then pcall(p.jumpHeld.send,false,"Space"); p.jumpHeld=nil end
            if p.hum and p.hum.Parent then
                pcall(function() player:Move(Vector3.zero,false) end)
                p.hum.Jump=false
            end
            
            pcall(restoreView,p)
            local ok,err=pcall(finishComparison,p,reason)
            if not ok then warn("[EB TEST] "..tostring(err)) end
        end
        if alive then
            tasStatus.Text=reason or "Reprodução encerrada"
            updateTAS()
        end
    end
    local function startPlayback()
        if recording or playing then return end
        if not validRecording(latest) then tasStatus.Text="Grave uma parte válida primeiro"; return end
        if latest.version~="EB_TAS/5.0" then tasStatus.Text="Regrave um trecho curto na v13"; return end
        local char=player.Character
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local camera=workspace.CurrentCamera
        if not hum or not root or not camera or hum.Health<=0 then tasStatus.Text="Personagem indisponível"; return end
        local samples=latest.samples
        local startPos=positionOf(samples[1])
        if samples[1][7]=="Air" then tasStatus.Text="Gravação começa no ar; grave a partir do chão"; return end
        local jumps={}
        local lastJump=-math.huge
        local keyTimes={}
        for _,e in ipairs(latest.events or {}) do
            if e.type=="key_down" and e.key=="Space" and number(e.simT) then
                table.insert(keyTimes,e.simT)
            end
        end
        table.sort(keyTimes)
        for i=2,#samples do
            local f,prev=samples[i],samples[i-1]
            local vy=type(f[3])=="table" and f[3][2] or 0
            local prevVy=type(prev[3])=="table" and prev[3][2] or 0
            local entered=f[6]=="Jumping" and prev[6]~="Jumping"
            local impulse=number(vy) and number(prevVy) and vy>20 and vy-prevVy>18
            local keyNear=false
            for _,kt in ipairs(keyTimes) do
                if kt>=f[1]-200 and kt<=f[1]+35 then keyNear=true; break end
            end
            if (entered or (impulse and (prev[7]~="Air" or keyNear))) and f[1]-lastJump>220 then
                local launch=i
                if entered then
                    for k=i,math.max(2,i-12),-1 do
                        if f[1]-samples[k][1]>130 then break end
                        local v0,v1=samples[k-1][3],samples[k][3]
                        if type(v0)=="table" and type(v1)=="table" and number(v0[2]) and number(v1[2]) and v1[2]>12 and v1[2]-v0[2]>12 then launch=k end
                    end
                end
                local onset=samples[launch][1]
                local request=math.max(0,samples[launch-1][1]-20)
                for _,kt in ipairs(keyTimes) do
                    if kt>=onset-160 and kt<=onset then request=math.min(request,kt) end
                end
                local supported=nil
                for k=launch-1,1,-1 do
                    local g=samples[k]
                    if onset-g[1]>200 then break end
                    if g[7]~="Air" and g[6]~="Jumping" and g[6]~="Freefall" then
                        supported=k
                        break
                    end
                end
                local groundFrame=samples[supported or math.max(1,launch-1)]
                local gv=vectorOf(groundFrame[3]) or Vector3.zero
                local moving=planar(gv).Magnitude>6
                local edge=groundFrame[1]
                local lead=moving and 45 or 0
                local trigger=math.max(0,math.min(request,edge-lead))
                if not moving then trigger=request end
                local anchor=groundFrame
                if moving then
                    for k=(supported or launch-1),1,-1 do
                        local g=samples[k]
                        if g[1]<=trigger and g[7]~="Air" then anchor=g; break end
                        if edge-g[1]>220 then break end
                    end
                end
                local direction=planar(gv)
                table.insert(jumps,{t=trigger,originalRequest=request,onset=onset,edge=edge,position=positionOf(anchor),edgePosition=positionOf(groundFrame),moving=moving,direction=direction.Magnitude>0.01 and direction.Unit or Vector3.zero,source=entered and "state" or "velocity",supported=supported~=nil})
                lastJump=f[1]
            end
        end
        local function speedMode(speed,fallback)
            if type(speed)~="number" or speed<1 then return fallback end
            return speed>=24 and 30 or 16
        end
        local firstMode=16
        for _,f in ipairs(samples) do
            if number(f[8]) and f[8]>0 then firstMode=speedMode(f[8],16); break end
        end
        local p={stableTime=0,character=char,hum=hum,root=root,camera=camera,samples=samples,time=0,duration=samples[#samples][1],index=1,jumps=jumps,jumpIndex=1,paused=false,connections={},nextUI=0,phase="approach",startPos=startPos,approachTime=0,navPending=false,navPoints=nil,navIndex=1,navAttempts=0,lastProgress=0,lastDistance=math.huge,oldAutoRotate=hum.AutoRotate,oldOffset=hum.CameraOffset,oldCameraType=camera.CameraType,oldSubject=camera.CameraSubject,oldFOV=camera.FieldOfView,oldMouse=UIS.MouseBehavior}
        clearTASTrace()
        if enabled then setEnabled(false) end
        p.expectedMode=firstMode
        p.diag={version="EB_TAS_TEST/5.0",placeId=game.PlaceId,route=latest.route,part=latest.part,recording=latest.createdAtMs,expectedDurationMs=p.duration,startPosition=v3(startPos),initialPosition=v3(root.Position),approach={},approachSchema={"elapsedMs","position","distanceToStart","heightDifference","command","moveDirection","velocity","walkSpeed","state","floor","waypoint","waypointIndex"},events={},samples={},schema={"tMs","expectedPosition","actualPosition","error","expectedWalkSpeed","actualWalkSpeed","expectedState","actualState","velocity","simulationDtMs","mouseBehavior","pingMs"}}
        trialNumber+=1
        p.diag.trial=trialNumber
        p.diag.filename="EB_TAS_Test_"..tostring(DateTime.now().UnixTimestampMillis).."_"..tostring(trialNumber)..".json"
        p.diag.jumpPlan={}
        for _,jump in ipairs(jumps) do
            table.insert(p.diag.jumpPlan,{requestMs=jump.t,originalRequestMs=jump.originalRequest,onsetMs=jump.onset,lastGroundMs=jump.edge,position=v3(jump.position),lastGroundPosition=v3(jump.edgePosition),moving=jump.moving,source=jump.source,supported=jump.supported})
        end
        playing=p
        local function diagEvent(kind,extra)
            local e=extra or {}
            e.kind=kind
            e.t=rounded(p.time)
            e.approachMs=rounded(p.approachTime*1000)
            if #p.diag.events<3000 then table.insert(p.diag.events,e) end
        end
        local function releaseJump()
            local method=p.jumpHeld
            p.jumpHeld=nil
            if method then pcall(method.send,false,"Space") end
        end
        local function sendJump(kind,scheduled,dist)
            if p.jumpHeld or p.jumpPending then return false end
            local candidates={}
            if p.sprintBackend then table.insert(candidates,p.sprintBackend) end
            for _,method in ipairs(methods) do
                if method~=p.sprintBackend then table.insert(candidates,method) end
            end
            for _,method in ipairs(candidates) do
                p.jumpHeld=method
                p.jumpPending={kind=kind,scheduled=scheduled,started=os.clock(),height=root.Position.Y,simStart=p.time}
                local ok,err=pcall(method.send,true,"Space")
                if ok then
                    diagEvent("jump_requested",{source=kind,scheduledMs=scheduled,launchError=dist,backend=method.name})
                    local pending=p.jumpPending
                    task.delay(0.075,function()
                        if p.jumpHeld==method and (p.jumpPending==pending or not p.jumpPending) then releaseJump() end
                    end)
                    return true
                end
                releaseJump()
                p.jumpPending=nil
                diagEvent("jump_backend_error",{backend=method.name,error=tostring(err)})
            end
            stopPlayback("Entrada de pulo indisponível")
            return false
        end
        local function observeJump()
            local pending=p.jumpPending
            if not pending then return true end
            local state=hum:GetState()
            local vy=root.AssemblyLinearVelocity.Y
            if vy>8 and (state==Enum.HumanoidStateType.Jumping or root.Position.Y>pending.height+0.05) then
                p.lastJumpDelay=rounded((os.clock()-pending.started)*1000)
                diagEvent("jump_confirmed",{source=pending.kind,scheduledMs=pending.scheduled,delayMs=p.lastJumpDelay,verticalVelocity=rounded(vy)})
                p.jumpPending=nil
                return true
            end
            if os.clock()-pending.started>0.18 then
                diagEvent("jump_not_confirmed",{source=pending.kind,scheduledMs=pending.scheduled,state=state.Name,floor=hum.FloorMaterial.Name,verticalVelocity=rounded(vy)})
                stopPlayback("Pulo não confirmado • veja relatório")
                return false
            end
            return true
        end
        local function syncSprint(mode)
            local current=speedMode(hum.WalkSpeed,nil)
            if current==mode then
                if p.sprintWait then diagEvent("sprint_confirmed",{mode=mode}); p.sprintWait=nil end
                return true
            end
            if p.sprintWait then
                if os.clock()-p.sprintWait.started>0.6 then
                    diagEvent("sprint_timeout",{expected=mode,actual=hum.WalkSpeed})
                    stopPlayback("Sprint não confirmou; veja relatório")
                end
                return false
            end
            if current==nil then return false end
            for _,method in ipairs(methods) do
                local ok=pcall(method.send,true,"LeftControl")
                if ok then
                    p.sprintBackend=method
                    p.sprintHeld=method
                    p.sprintWait={started=os.clock(),mode=mode}
                    diagEvent("sprint_requested",{expected=mode,actual=hum.WalkSpeed,backend=method.name})
                    task.delay(0.05,function()
                        if p.sprintHeld==method then p.sprintHeld=nil; pcall(method.send,false,"LeftControl") end
                    end)
                    return false
                end
                pcall(method.send,false,"LeftControl")
            end
            diagEvent("sprint_unavailable",{expected=mode})
            stopPlayback("Entrada do sprint indisponível")
            return false
        end
        p.command=Vector3.zero
        local function moveCharacter(direction)
            p.command=direction
            player:Move(direction,false)
        end
        diagEvent("approach_start",{walkSpeed=hum.WalkSpeed,state=hum:GetState().Name,initialDistance=rounded((startPos-root.Position).Magnitude)})
        local function watch(signal,fn) table.insert(p.connections,signal:Connect(fn)) end
        watch(hum.Died,function() if playing==p then stopPlayback("Personagem caiu ou morreu") end end)
        watch(player.CharacterRemoving,function(c) if playing==p and c==char then stopPlayback("Personagem removido") end end)
        local function beginReplay()
            p.phase="replay"
            p.time=0
            p.index=1
            p.jumpIndex=1
            p.nextUI=0
            moveCharacter(Vector3.zero)
            diagEvent("replay_start",{position=v3(root.Position),walkSpeed=hum.WalkSpeed,error=rounded((root.Position-p.startPos).Magnitude),velocity=v3(root.AssemblyLinearVelocity),plannedJumps=#jumps})
            tasStatus.Text="Reproduzindo • câmera livre"
            updateTAS()
        end
        local function requestPath()
            if p.navPending or playing~=p then return end
            p.navPending=true
            p.navStarted=p.approachTime
            p.navAttempts+=1
            local attempt=p.navAttempts
            p.navPoints=nil
            p.lastProgress=p.approachTime
            p.lastDistance=math.huge
            local origin=root.Position
            diagEvent("path_request",{origin=v3(origin),goal=v3(p.startPos),attempt=attempt})
            task.spawn(function()
                local ok,waypoints=pcall(function()
                    local path=PathfindingService:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=true,AgentCanClimb=true,WaypointSpacing=3})
                    path:ComputeAsync(origin,p.startPos)
                    if path.Status~=Enum.PathStatus.Success then return nil end
                    return path:GetWaypoints()
                end)
                if playing~=p or p.navAttempts~=attempt or not p.navPending then return end
                p.navPending=false
                if ok and waypoints and #waypoints>0 then
                    p.navPoints=waypoints
                    diagEvent("path_found",{count=#waypoints,attempt=attempt})
                    p.navIndex=1
                    p.jumpedWaypoint=nil
                    p.lastProgress=p.approachTime
                    p.lastDistance=math.huge
                else
                    diagEvent("path_failed",{attempt=attempt})
                    stopPlayback("Não encontrei caminho até o início")
                end
            end)
        end
        local function approach(dt)
            p.approachTime+=math.max(0,dt)
            if p.approachTime>30 then stopPlayback("Retorno ao início excedeu 30 s"); return end
            local remaining=p.startPos-root.Position
            local horizontal=planar(remaining)
            local distance=horizontal.Magnitude
            local grounded=hum.FloorMaterial~=Enum.Material.Air
            if not p.lastStatus or p.approachTime-p.lastStatus>=0.1 then
                p.lastStatus=p.approachTime
                local wp=p.navPoints and p.navPoints[p.navIndex]
                table.insert(p.diag.approach,{rounded(p.approachTime*1000),v3(root.Position),rounded(distance),rounded(remaining.Y),v3(p.command),v3(hum.MoveDirection),v3(root.AssemblyLinearVelocity),hum.WalkSpeed,hum:GetState().Name,hum.FloorMaterial.Name,wp and v3(wp.Position) or false,p.navIndex})
                tasStatus.Text=string.format("Início: %.1f studs | altura %.1f",distance,remaining.Y)
            end
            local velocity=root.AssemblyLinearVelocity
            if distance<=0.10 and math.abs(remaining.Y)<=0.30 and grounded then
                moveCharacter(Vector3.zero)
                if velocity.Magnitude<=0.35 and not p.jumpPending and not p.jumpHeld then
                    p.stableTime+=math.max(0,dt)
                else
                    p.stableTime=0
                end
                if p.stableTime>=0.22 and syncSprint(firstMode) and playing==p then
                    if (root.Position-p.startPos).Magnitude<=0.32 and velocity.Magnitude<=0.35 then beginReplay() end
                end
                return
            end
            p.stableTime=0
            if p.navPending then
                moveCharacter(Vector3.zero)
                if p.approachTime-(p.navStarted or 0)>8 then
                    p.navPending=false
                    if p.navAttempts<3 then requestPath() else stopPlayback("Planejador não respondeu") end
                end
                return
            end
            if distance<4 and math.abs(remaining.Y)<0.75 and grounded then
                p.navPoints=nil
                local speed=math.max(hum.WalkSpeed,1)
                local desired=horizontal*4-planar(velocity)*0.35
                if desired.Magnitude>5 then desired=desired.Unit*5 end
                if distance<0.10 then desired=Vector3.zero end
                moveCharacter(desired/speed)
                if not p.closeStarted then p.closeStarted=p.approachTime end
                if p.approachTime-p.closeStarted>10 then
                    diagEvent("alignment_timeout",{distance=rounded(distance),verticalError=rounded(remaining.Y),velocity=v3(velocity)})
                    stopPlayback("Não atingiu a precisão inicial"); return
                end
                return
            end
            p.closeStarted=nil
            if not p.navPoints then
                if p.navAttempts>=3 then stopPlayback("Não encontrei caminho até o início"); return end
                requestPath()
                return
            end
            local wp=p.navPoints[p.navIndex]
            if not wp then
                p.navPoints=nil
                return
            end
            local diff=wp.Position-root.Position
            local move=planar(diff)
            local dist=move.Magnitude
            if wp.Action==Enum.PathWaypointAction.Jump and p.jumpedWaypoint~=p.navIndex and grounded then
                if sendJump("approach",nil,rounded(dist)) then p.jumpedWaypoint=p.navIndex end
                if playing~=p then return end
            end
            if dist<=1.25 and math.abs(diff.Y)<=5 then
                moveCharacter(Vector3.zero)
                p.navIndex+=1
                p.lastDistance=math.huge
                p.lastProgress=p.approachTime
                return
            end
            if dist<p.lastDistance-0.15 then
                p.lastDistance=dist
                p.lastProgress=p.approachTime
            elseif p.approachTime-p.lastProgress>4 then
                diagEvent("path_stuck",{waypoint=p.navIndex,position=v3(root.Position),command=v3(p.command),moveDirection=v3(hum.MoveDirection),walkSpeed=hum.WalkSpeed,velocity=v3(root.AssemblyLinearVelocity)})
                if p.navAttempts<2 then requestPath() else stopPlayback("Caminho até o início bloqueado") end
                return
            end
            moveCharacter(dist>0.01 and move.Unit*math.clamp(dist,0.35,1) or Vector3.zero)
        end
        local function replay(dt)
            local nextTime=math.min(p.duration,p.time+math.max(0,dt)*1000)
            while p.index<#samples and samples[p.index+1][1]<=nextTime do p.index+=1 end
            local f=samples[p.index]
            local n=samples[math.min(p.index+1,#samples)]
            local alpha=n[1]>f[1] and math.clamp((nextTime-f[1])/(n[1]-f[1]),0,1) or 0
            local target=positionOf(f):Lerp(positionOf(n),alpha)
            local delta=target-root.Position
            if delta.Magnitude>7 then
                local pendingJump=p.jumps[p.jumpIndex]
                diagEvent("large_deviation",{expected=v3(target),actual=v3(root.Position),error=rounded(delta.Magnitude),nextJumpMs=pendingJump and pendingJump.t or false,nextJumpOnsetMs=pendingJump and pendingJump.onset or false,floor=hum.FloorMaterial.Name})
                stopPlayback("Desvio alto • veja relatório")
                return
            end
            p.expectedMode=speedMode(f[8],p.expectedMode)
            syncSprint(p.expectedMode)
            if playing~=p then return end
            if speedMode(hum.WalkSpeed,nil)~=p.expectedMode then p.speedMismatchFrames=(p.speedMismatchFrames or 0)+1 end
            p.compareTarget={time=nextTime,position=target,speed=f[8],state=f[6]}
            local base=planar(motionOf(f):Lerp(motionOf(n),alpha))
            local velA,velB=vectorOf(f[3]),vectorOf(n[3])
            local recordedVel=velA and planar(velA:Lerp(velB or velA,alpha)) or base*hum.WalkSpeed
            local speed=math.max(hum.WalkSpeed,1)
            local ground=f[7]~="Air" and hum.FloorMaterial~=Enum.Material.Air
            local error=planar(delta)
            local correction=error*(ground and 5 or 2.5)/speed
            local feed=ground and recordedVel/speed or base
            local move=feed+correction
            if move.Magnitude>1 then move=move.Unit end
            if base.Magnitude<0.04 and recordedVel.Magnitude<0.25 and error.Magnitude<0.12 then move=Vector3.zero end
            moveCharacter(move)
            local jump=p.jumps[p.jumpIndex]
            if jump then
                local offset=jump.position-root.Position
                local dist=planar(offset).Magnitude
                local grounded=hum.FloorMaterial~=Enum.Material.Air
                local verticalOK=math.abs(offset.Y)<=0.9
                local travel=planar(root.AssemblyLinearVelocity)
                local delay=math.clamp((p.lastJumpDelay or 35)/1000,0.025,0.065)
                local edgeOffset=planar(jump.edgePosition-root.Position)
                local projected=edgeOffset-travel*delay
                local edgeAlong=edgeOffset:Dot(jump.direction)
                local lateral=(edgeOffset-jump.direction*edgeAlong).Magnitude
                local soon=jump.moving and nextTime>=jump.t-70 and nextTime<=jump.onset and lateral<=1.0 and edgeAlong>=-0.2 and edgeAlong<=math.max(0.6,travel.Magnitude*delay+0.35)
                local due=nextTime>=jump.t
                local near=dist<=1.65
                if jump.moving and lateral<=1.0 and edgeAlong>=-0.2 and edgeAlong<=3.0 then near=true end
                if grounded and verticalOK and near and (due or soon) and not p.jumpPending and not p.jumpHeld then
                    diagEvent("jump_window",{planned=jump.t,now=nextTime,lastGroundMs=jump.edge,distance=rounded(dist),edgeAlong=rounded(edgeAlong),lateral=rounded(lateral),projectedEdgeError=rounded(projected.Magnitude),moving=jump.moving,early=soon and not due})
                    if sendJump("replay",jump.t,rounded(dist)) then p.jumpIndex+=1 end
                    if playing~=p then return end
                elseif due then
                    if not p.lastJumpWindow or p.time-p.lastJumpWindow>=30 then
                        p.lastJumpWindow=p.time
                        diagEvent("jump_wait",{scheduledMs=jump.t,onsetMs=jump.onset,floor=hum.FloorMaterial.Name,launchError=rounded(dist),heightError=rounded(offset.Y),edgeAlong=rounded(edgeAlong)})
                    end
                    if nextTime>jump.onset+50 then
                        diagEvent("jump_missed",{scheduledMs=jump.t,onsetMs=jump.onset,launchError=rounded(dist),heightError=rounded(offset.Y),floor=hum.FloorMaterial.Name})
                        stopPlayback("Pulo divergente • veja relatório")
                        return
                    end
                end
            end
            p.time=nextTime
            if p.time>=p.duration then p.finishPending=true; return end
            if p.time>=p.nextUI then p.nextUI=p.time+100; updateTAS() end
        end
        local function step(dt)
            if playing~=p or p.finishPending then return end
            if not alive or player.Character~=char or not root.Parent or hum.Health<=0 or workspace.CurrentCamera~=camera then stopPlayback("Personagem ou câmera indisponível"); return end
            if p.paused then return end
            if overlayOpen() or not focused then
                p.paused=true
                releaseJump()
                p.jumpPending=nil
                moveCharacter(Vector3.zero)
                p.command=Vector3.zero
                tasStatus.Text="Pausado: controles livres"
                updateTAS()
                return
            end
            if not observeJump() then return end
            if p.phase=="approach" then approach(dt) else replay(dt) end
        end
        local ok,err=pcall(function()
            watch(RunService.PreSimulation,function(dt)
                local success,failure=pcall(step,dt)
                if not success then
                    warn("[EB TAS] "..tostring(failure))
                    stopPlayback("Falha durante a reprodução")
                end
            end)
            watch(RunService.PostSimulation,function(dt)
                if playing~=p or not p.compareTarget then return end
                local target=p.compareTarget
                p.compareTarget=nil
                local actual=root.Position
                local error=(target.position-actual).Magnitude
                p.maxError=math.max(p.maxError or 0,error)
                p.errorSum=(p.errorSum or 0)+error
                if not p.lastPingAt or p.time-p.lastPingAt>=500 then
                    p.lastPingAt=p.time
                    local ok,v=pcall(function() return player:GetNetworkPing()*1000 end)
                    p.ping=ok and rounded(v) or false
                end
                table.insert(p.diag.samples,{rounded(target.time),v3(target.position),v3(actual),rounded(error),target.speed,hum.WalkSpeed,target.state,hum:GetState().Name,v3(root.AssemblyLinearVelocity),rounded(dt*1000),UIS.MouseBehavior.Name,p.ping or false})
                if p.finishPending then stopPlayback("Reprodução concluída") end
            end)
            RunService:BindToRenderStep(renderName,Enum.RenderPriority.Input.Value+1,function()
                if playing~=p or p.paused or p.finishPending then return end
                local ok,err=pcall(function() player:Move(p.command,false) end)
                if not ok then
                    warn("[EB TAS] "..tostring(err))
                    stopPlayback("Falha ao enviar movimento")
                end
            end)
        end)
        if not ok then warn("[EB TAS] "..tostring(err)); stopPlayback("Falha ao iniciar"); return end
        tasStatus.Text="Calculando retorno ao início..."
        updateTAS()
    end
    local function startGhost()
        if recording or playing then return end
        if not validRecording(latest) then tasStatus.Text="Grave uma parte válida primeiro"; return end
        local samples=latest.samples
        local model=create("Model",workspace,{Name="EB_TAS_Ghost"})
        local body=create("Part",model,{Name="Body",Size=Vector3.new(2,2,1),Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,CastShadow=false,Material=Enum.Material.Neon,Color=C.accent,Transparency=0.45})
        local head=create("Part",model,{Name="Head",Size=Vector3.new(1,1,1),Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,CastShadow=false,Shape=Enum.PartType.Ball,Material=Enum.Material.Neon,Color=C.accent,Transparency=0.45})
        local p={ghost=true,model=model,phase="ghost",samples=samples,time=0,duration=samples[#samples][1],index=1,paused=false,connections={},nextUI=0}
        playing=p
        local function display()
            while p.index<#samples and samples[p.index+1][1]<=p.time do p.index+=1 end
            local a,b=samples[p.index],samples[math.min(p.index+1,#samples)]
            local alpha=b[1]>a[1] and math.clamp((p.time-a[1])/(b[1]-a[1]),0,1) or 0
            local pose=cframeOf(a[2]):Lerp(cframeOf(b[2]),alpha)
            body.CFrame=pose
            head.CFrame=pose*CFrame.new(0,1.5,0)
        end
        display()
        RunService:BindToRenderStep(renderName,Enum.RenderPriority.Last.Value,function(dt)
            if playing~=p or p.paused then return end
            p.time=math.min(p.duration,p.time+math.max(0,dt)*1000)
            display()
            if p.time>=p.duration then stopPlayback("Prévia concluída"); return end
            if p.time>=p.nextUI then p.nextUI=p.time+100; updateTAS() end
        end)
        tasStatus.Text="Prévia exata da trajetória registrada"
        updateTAS()
    end
    local function togglePause()
        if not playing then return end
        playing.paused=not playing.paused
        if playing.paused then
            if not playing.ghost then
                playing.command=Vector3.zero
                if playing.jumpHeld then pcall(playing.jumpHeld.send,false,"Space"); playing.jumpHeld=nil end
                playing.jumpPending=nil
                player:Move(Vector3.zero,false)
            end
            tasStatus.Text="Pausado"
        else
            tasStatus.Text="Reprodução retomada"
        end
        updateTAS()
    end
    local function changeRoute(delta)
        if recording or playing then return end
        routeIndex=(routeIndex-1+delta)%#routes+1
        partIndex=1
        loadSlot()
        tasStatus.Text=latest and "Parte carregada" or "Grave a parte selecionada"
        updateTAS()
    end
    local function changePart(delta)
        if recording or playing then return end
        partIndex=math.clamp(partIndex+delta,1,99)
        loadSlot()
        tasStatus.Text=latest and "Parte carregada" or "Grave a parte selecionada"
        updateTAS()
    end
    local function toggleTAS()
        if playing then return end
        if recording then stopTAS("manual") else startTAS() end
    end
    connect(tasPrev.Activated,function() changeRoute(-1) end)
    connect(tasNext.Activated,function() changeRoute(1) end)
    connect(tasPartPrev.Activated,function() changePart(-1) end)
    connect(tasPartNext.Activated,function() changePart(1) end)
    connect(tasRecord.Activated,toggleTAS)
    connect(tasPlay.Activated,startPlayback)
    connect(tasGhost.Activated,startGhost)
    connect(tasCompare.Activated,function() if not playing and not recording then exportComparison() end end)
    connect(tasClearTrace.Activated,clearTASTrace)
    connect(tasPause.Activated,togglePause)
    connect(tasStop.Activated,function()
        if playing then stopPlayback("Reprodução interrompida")
        elseif recording then stopTAS("manual") end
    end)
    connect(tasExport.Activated,function()
        if recording or playing then tasStatus.Text="Pare a atividade primeiro" else exportLatest() end
    end)
    connect(UIS.InputBegan,function(input,processed)
        if UIS:GetFocusedTextBox() then return end
        if playing and not playing.ghost and not playing.paused then
            local k=input.KeyCode.Name
            if k=="Space" and (playing.jumpHeld or playing.jumpPending) then return end
            if k=="W" or k=="A" or k=="S" or k=="D" or k=="Up" or k=="Down" or k=="Left" or k=="Right" or k=="Space" then
                stopPlayback("Controle manual retomado")
                return
            end
        end
        if processed then return end
        if input.KeyCode==Enum.KeyCode.F7 then toggleTAS()
        elseif input.KeyCode==Enum.KeyCode.F9 then startPlayback()
        elseif input.KeyCode==Enum.KeyCode.F10 then
            if playing then stopPlayback("Reprodução interrompida") elseif recording then stopTAS("manual") end
        end
    end)
    loadSlot()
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
    if clearSmart then pcall(clearSmart) end
    if stopPlayback then pcall(stopPlayback,"Menu fechado") end
    if clearTASTrace then pcall(clearTASTrace) end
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
