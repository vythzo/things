local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local TweenService=game:GetService("TweenService")
local UserInputService=game:GetService("UserInputService")
local TextChatService=game:GetService("TextChatService")
local Lighting=game:GetService("Lighting")
local HttpService=game:GetService("HttpService")
local player=Players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
local old=playerGui:FindFirstChild("JamersonStudioUI")
if old then old:Destroy() end
local gui=Instance.new("ScreenGui")
gui.Name="JamersonStudioUI"
gui.ResetOnSpawn=false
gui.DisplayOrder=100
gui.Parent=playerGui
local alive=true
local connections={}
local function connect(signal,fn)
    local c=signal:Connect(fn)
    connections[#connections+1]=c
    return c
end
local palette={black=Color3.fromRGB(15,15,17),surface=Color3.fromRGB(28,28,31),button=Color3.fromRGB(43,43,47),white=Color3.fromRGB(236,236,240),muted=Color3.fromRGB(151,151,158),green=Color3.fromRGB(106,226,143)}
local function corner(obj,r)
    Instance.new("UICorner",obj).CornerRadius=UDim.new(0,r or 8)
end
local function frame(parent,x,y,w,h,color)
    local o=Instance.new("Frame")
    o.Position=UDim2.fromOffset(x,y)
    o.Size=UDim2.fromOffset(w,h)
    o.BackgroundColor3=color or palette.surface
    o.BorderSizePixel=0
    o.Parent=parent
    corner(o)
    return o
end
local function label(parent,t,x,y,w,h,size,color)
    local o=Instance.new("TextLabel")
    o.Position=UDim2.fromOffset(x,y)
    o.Size=UDim2.fromOffset(w,h)
    o.BackgroundTransparency=1
    o.Text=t
    o.TextSize=size or 14
    o.TextColor3=color or palette.white
    o.Font=Enum.Font.GothamMedium
    o.TextXAlignment=Enum.TextXAlignment.Left
    o.TextWrapped=true
    o.Parent=parent
    return o
end
local function button(parent,t,x,y,w,h,fn)
    local o=Instance.new("TextButton")
    o.Position=UDim2.fromOffset(x,y)
    o.Size=UDim2.fromOffset(w,h)
    o.BackgroundColor3=palette.button
    o.BorderSizePixel=0
    o.Text=t
    o.TextSize=13
    o.TextColor3=palette.white
    o.Font=Enum.Font.GothamMedium
    o.Parent=parent
    corner(o,7)
    connect(o.Activated,fn)
    return o
end
local function toggle(parent,t,y,fn)
    label(parent,t,14,y,360,30,15)
    local o=button(parent,"",408,y+3,42,24,function() end)
    corner(o,12)
    local knob=frame(o,3,3,18,18,palette.white)
    corner(knob,9)
    local value=false
    connect(o.Activated,function()
        value=not value
        o.BackgroundColor3=value and palette.white or palette.button
        knob.BackgroundColor3=value and palette.black or palette.white
        TweenService:Create(knob,TweenInfo.new(0.15),{Position=UDim2.fromOffset(value and 21 or 3,3)}):Play()
        fn(value)
    end)
    return function() return value end
end
local panel=frame(gui,0,0,648,440,palette.black)
panel.AnchorPoint=Vector2.new(0.5,0.5)
panel.Position=UDim2.fromScale(0.5,0.5)
panel.BackgroundTransparency=0.08
panel.ClipsDescendants=true
local scale=Instance.new("UIScale",panel)
local function resize()
    local camera=workspace.CurrentCamera
    if camera then
        local v=camera.ViewportSize
        scale.Scale=math.min(1,math.max(0.3,(v.X-16)/648),math.max(0.3,(v.Y-16)/440))
    end
end
resize()
local lastViewport
connect(RunService.RenderStepped,function()
    local c=workspace.CurrentCamera
    if c and c.ViewportSize~=lastViewport then lastViewport=c.ViewportSize; resize() end
end)
local stroke=Instance.new("UIStroke",panel)
stroke.Color=palette.muted
stroke.Transparency=0.55
local title=label(panel,"Jamerson's Menu",16,8,350,28,21)
label(panel,"Studio Edition 1.1",16,37,350,18,11,palette.muted)
local sidebar=frame(panel,12,72,144,350,palette.surface)
local content=frame(panel,164,72,472,350,palette.surface)
local pageTitle=label(content,"Início",12,8,430,32,20)
local pageHint=label(content,"",12,42,444,18,11,palette.muted)
local pageArea=frame(content,4,60,464,286,palette.black)
local pages={}
local tabs={}
local active
local function page(name,hint,y)
    local p=frame(pageArea,0,0,464,286,palette.black)
    p.Visible=false
    pages[name]={frame=p,hint=hint}
    tabs[name]=button(sidebar,name,5,y,134,34,function()
        if active then pages[active].frame.Visible=false; tabs[active].BackgroundColor3=palette.button end
        active=name
        p.Visible=true
        tabs[name].BackgroundColor3=Color3.fromRGB(66,66,71)
        pageTitle.Text=name
        pageHint.Text=hint
    end)
    return p
end
local home=page("Início","Estatísticas da sessão",5)
local tas=page("TAS","Gravação e reprodução visual",47)
local parkour=page("Parkour","Percursos gravados na sessão",89)
local exercise=page("Exercícios","Minigame local de reação",131)
local combat=page("Combate","Treinamento visual nativo",173)
local volvers=page("Volver's","Verificação dos comandos",215)
local opt=page("Otimização","Recursos gráficos locais",257)
local settings=page("Configurações","Preferências da sessão",299)
local reopen
reopen=button(gui,"Jamerson",12,12,100,30,function() panel.Visible=true; reopen.Visible=false end)
reopen.Visible=false
button(panel,"—",564,13,32,30,function() panel.Visible=false; reopen.Visible=true end)
button(panel,"X",602,13,32,30,function() gui:Destroy() end)
connect(UserInputService.InputBegan,function(key,processed)
    if not processed and key.KeyCode==Enum.KeyCode.RightShift then
        panel.Visible=not panel.Visible
        reopen.Visible=not panel.Visible
    end
end)
active="Início"
home.Visible=true
tabs[active].BackgroundColor3=Color3.fromRGB(66,66,71)
pageHint.Text=pages[active].hint
label(home,"Bem-vindo ao Jamerson's Menu!",14,10,436,34,19)
label(home,"Edição nativa: sem executor, arquivos externos ou interceptação de eventos.",14,52,436,45,13,palette.muted)
local sessionText=label(home,"",14,108,436,30,15)
local sessionStart=os.clock()
task.spawn(function()
    while alive do
        sessionText.Text=string.format("Tempo de sessão: %d s",math.floor(os.clock()-sessionStart))
        task.wait(1)
    end
end)
local world=Instance.new("Folder",workspace)
world.Name="JamersonStudioLocal_"..HttpService:GenerateGUID(false)
local routes={}
local selected
local recording=false
local sampleTime=0
local frames={}
local ghost
local playbackToken=0
local tasStatus=label(tas,"Pronto para gravar.",14,12,436,36,14)
local routeStatus=label(parkour,"Nenhum percurso gravado.",14,12,436,36,14)
local routeList=Instance.new("ScrollingFrame",parkour)
routeList.Position=UDim2.fromOffset(14,55)
routeList.Size=UDim2.fromOffset(436,212)
routeList.BackgroundTransparency=1
routeList.BorderSizePixel=0
routeList.ScrollBarThickness=4
routeList.AutomaticCanvasSize=Enum.AutomaticSize.Y
routeList.CanvasSize=UDim2.fromOffset(0,0)
local function refreshRoutes()
    routeList:ClearAllChildren()
    local layout=Instance.new("UIListLayout",routeList)
    layout.Padding=UDim.new(0,5)
    for index,route in ipairs(routes) do
        local row=button(routeList,string.format("Percurso %d | %.1f s",index,route[#route].t),0,0,420,34,function()
            selected=index
            routeStatus.Text="Selecionado: Percurso "..index
            tasStatus.Text=routeStatus.Text
        end)
        row.LayoutOrder=index
    end
end
button(tas,"Gravar",14,58,212,36,function()
    if recording then return end
    frames={}
    sampleTime=0
    recording=true
    tasStatus.Text="Gravando percurso..."
end)
button(tas,"Parar e salvar",238,58,212,36,function()
    if not recording then return end
    recording=false
    if #frames<2 then tasStatus.Text="Gravação curta demais."; return end
    routes[#routes+1]=frames
    selected=#routes
    tasStatus.Text="Percurso "..selected.." salvo nesta sessão."
    routeStatus.Text=tasStatus.Text
    refreshRoutes()
end)
local function stopGhost()
    playbackToken+=1
    if ghost then ghost:Destroy(); ghost=nil end
end
button(tas,"Reproduzir fantasma",14,106,212,36,function()
    local route=routes[selected]
    if not route then tasStatus.Text="Grave ou selecione um percurso."; return end
    stopGhost()
    local token=playbackToken
    local p=Instance.new("Part")
    p.Name="RouteGhost"
    p.Size=Vector3.new(2,3,1)
    p.Anchored=true
    p.CanCollide=false
    p.CanQuery=false
    p.CanTouch=false
    p.Transparency=0.45
    p.Color=palette.green
    p.Material=Enum.Material.Neon
    p.CFrame=route[1].cf
    p.Parent=world
    ghost=p
    tasStatus.Text="Reproduzindo fantasma."
    task.spawn(function()
        local start=os.clock()
        local i=1
        while alive and token==playbackToken and i<#route do
            local elapsed=os.clock()-start
            while i<#route and route[i+1].t<=elapsed do i+=1 end
            if i<#route then
                local a,b=route[i],route[i+1]
                p.CFrame=a.cf:Lerp(b.cf,math.clamp((elapsed-a.t)/math.max(0.001,b.t-a.t),0,1))
            end
            RunService.RenderStepped:Wait()
        end
        if token==playbackToken and alive then stopGhost(); tasStatus.Text="Reprodução concluída." end
    end)
end)
button(tas,"Parar reprodução",238,106,212,36,stopGhost)
label(tas,"Grava posições a cada 50 ms. O fantasma não movimenta seu personagem. As gravações ficam na sessão.",14,161,436,74,13,palette.muted)
connect(RunService.Heartbeat,function(dt)
    if not recording then return end
    sampleTime+=dt
    local last=frames[#frames]
    if last and sampleTime-last.t<0.05 then return end
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root then frames[#frames+1]={t=sampleTime,cf=root.CFrame} end
    if #frames>=12000 then recording=false; tasStatus.Text="Limite de gravação atingido." end
end)
local exerciseActive=false
local exerciseKey
local exerciseStart=0
local exerciseHits=0
local exerciseSum=0
local exerciseLabel=label(exercise,"Pressione a tecla solicitada.",14,12,436,35,15)
local promptLabel=label(exercise,"—",14,66,436,82,48)
promptLabel.TextXAlignment=Enum.TextXAlignment.Center
local stats=label(exercise,"Acertos: 0",14,153,436,30,13,palette.muted)
local function nextExercise()
    exerciseKey=math.random(1,2)==1 and Enum.KeyCode.Q or Enum.KeyCode.E
    exerciseStart=os.clock()
    promptLabel.Text=exerciseKey.Name
end
button(exercise,"Começar treino",14,207,212,35,function()
    exerciseActive=true; exerciseHits=0; exerciseSum=0; nextExercise()
end)
button(exercise,"Encerrar",238,207,212,35,function() exerciseActive=false; promptLabel.Text="—" end)
connect(UserInputService.InputBegan,function(key,processed)
    if processed or not exerciseActive or active~="Exercícios" or not panel.Visible then return end
    if key.KeyCode==exerciseKey then
        exerciseHits+=1
        exerciseSum+=(os.clock()-exerciseStart)*1000
        stats.Text=string.format("Acertos: %d | Média: %.0f ms",exerciseHits,exerciseSum/exerciseHits)
        nextExercise()
    end
end)
local dummy
local marker
local head
local aimEnabled=false
local cameraTarget
local renderId="JamersonStudioTraining_"..HttpService:GenerateGUID(false)
local combatStatus=label(combat,"Ative o Head Assist, minimize o menu e pressione M2.",14,70,436,44,13,palette.muted)
local function removeDummy()
    if dummy then dummy:Destroy(); dummy=nil end
    head=nil
    marker=nil
end
local function createDummy()
    removeDummy()
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then combatStatus.Text="Personagem indisponível."; return end
    dummy=Instance.new("Model")
    dummy.Name="JamersonTrainingDummy"
    dummy.Parent=world
    local origin=root.CFrame*CFrame.new(0,0,-10)
    local function piece(name,size,offset,color)
        local p=Instance.new("Part")
        p.Name=name
        p.Size=size
        p.CFrame=origin*CFrame.new(offset)
        p.Anchored=true
        p.CanCollide=false
        p.CanTouch=false
        p.Color=color
        p.Parent=dummy
        return p
    end
    local gray=Color3.fromRGB(112,112,120)
    head=piece("Head",Vector3.new(2,1,1),Vector3.new(0,1.5,0),gray)
    piece("Torso",Vector3.new(2,2,1),Vector3.new(0,0,0),gray)
    piece("LeftArm",Vector3.new(1,2,1),Vector3.new(-1.5,0,0),gray)
    piece("RightArm",Vector3.new(1,2,1),Vector3.new(1.5,0,0),gray)
    piece("LeftLeg",Vector3.new(1,2,1),Vector3.new(-0.5,-2,0),gray)
    piece("RightLeg",Vector3.new(1,2,1),Vector3.new(0.5,-2,0),gray)
    marker=Instance.new("Highlight")
    marker.Adornee=head
    marker.FillColor=palette.green
    marker.OutlineColor=palette.green
    marker.FillTransparency=0.4
    marker.DepthMode=Enum.HighlightDepthMode.Occluded
    marker.Enabled=false
    marker.Parent=dummy
    combatStatus.Text="Boneco criado. Minimize o menu e segure o botão direito."
end
toggle(combat,"Head Assist",7,function(v) aimEnabled=v; if not v then cameraTarget=nil end end)
button(combat,"Criar boneco",14,118,212,35,createDummy)
button(combat,"Remover boneco",238,118,212,35,removeDummy)
local feedbackGeneration=0
button(combat,"Testar alinhamento",14,164,436,35,function()
    local camera=workspace.CurrentCamera
    if not camera or not head or not marker then combatStatus.Text="Crie um boneco primeiro."; return end
    local p,visible=camera:WorldToViewportPoint(head.Position)
    local distance=(Vector2.new(p.X,p.Y)-camera.ViewportSize/2).Magnitude
    if visible and distance<=20 then
        feedbackGeneration+=1
        local token=feedbackGeneration
        local current=marker
        current.Enabled=true
        combatStatus.Text="Alinhamento confirmado. Destaque por 2 segundos."
        task.delay(2,function() if alive and token==feedbackGeneration and current==marker then current.Enabled=false end end)
    else
        combatStatus.Text="A cabeça não está alinhada ao centro da câmera."
    end
end)
label(combat,"M2 seleciona o personagem visível mais próximo do centro da tela. Solte para liberar a câmera. Não altera disparos.",14,211,436,55,12,palette.muted)
local visibilityParams=RaycastParams.new()
visibilityParams.FilterType=Enum.RaycastFilterType.Exclude
visibilityParams.IgnoreWater=true
local function validCameraTarget(part)
    if not part or not part:IsA("BasePart") or not part:IsDescendantOf(workspace) then return false end
    if part==head and dummy and part.Parent==dummy then return true end
    local model=part.Parent
    if not model or not model:IsA("Model") or model==player.Character or part.Name~="Head" then return false end
    local humanoid=model:FindFirstChildOfClass("Humanoid")
    return humanoid~=nil and humanoid.Health>0
end
local function visibleCameraTarget(camera,part)
    if not validCameraTarget(part) then return false end
    local own=player.Character
    visibilityParams.FilterDescendantsInstances=own and {own} or {}
    local origin=camera.CFrame.Position
    local delta=part.Position-origin
    if delta.Magnitude<0.01 then return false end
    local hit=workspace:Raycast(origin,delta,visibilityParams)
    return hit==nil or hit.Instance:IsDescendantOf(part.Parent)
end
local function chooseCameraTarget(camera)
    local center=camera.ViewportSize*0.5
    local candidates={}
    local seen={}
    local function consider(part)
        if not validCameraTarget(part) or seen[part] then return end
        seen[part]=true
        local point,onScreen=camera:WorldToViewportPoint(part.Position)
        if onScreen and point.Z>0 then
            local distance=(Vector2.new(point.X,point.Y)-center).Magnitude
            candidates[#candidates+1]={part=part,distance=distance}
        end
    end
    consider(head)
    for _,obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Humanoid") and obj.Parent and obj.Parent:IsA("Model") then
            consider(obj.Parent:FindFirstChild("Head"))
        end
    end
    table.sort(candidates,function(a,b) return a.distance<b.distance end)
    for _,candidate in ipairs(candidates) do
        if visibleCameraTarget(camera,candidate.part) then return candidate.part end
    end
end
connect(UserInputService.InputBegan,function(key,processed)
    if processed or key.UserInputType~=Enum.UserInputType.MouseButton2 or not aimEnabled or panel.Visible or UserInputService:GetFocusedTextBox() then return end
    local camera=workspace.CurrentCamera
    cameraTarget=camera and camera.CameraType~=Enum.CameraType.Scriptable and chooseCameraTarget(camera) or nil
    combatStatus.Text=cameraTarget and ("Acompanhando: "..cameraTarget.Parent.Name) or "Nenhum personagem visível encontrado."
end)
connect(UserInputService.InputEnded,function(key)
    if key.UserInputType==Enum.UserInputType.MouseButton2 then cameraTarget=nil end
end)
connect(UserInputService.WindowFocusReleased,function() cameraTarget=nil end)
connect(player.CharacterRemoving,function() cameraTarget=nil end)
RunService:BindToRenderStep(renderId,Enum.RenderPriority.Camera.Value+1,function()
    if not alive or not aimEnabled or panel.Visible or UserInputService:GetFocusedTextBox() or not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        cameraTarget=nil
        return
    end
    if not cameraTarget then return end
    local camera=workspace.CurrentCamera
    if not camera or camera.CameraType==Enum.CameraType.Scriptable or not visibleCameraTarget(camera,cameraTarget) then
        cameraTarget=nil
        return
    end
    local origin=camera.CFrame.Position
    if (cameraTarget.Position-origin).Magnitude>0.01 then camera.CFrame=CFrame.lookAt(origin,cameraTarget.Position) end
end)
local valid={["ESQUERDA VOLVER!"]=true,["DIREITA VOLVER!"]=true,["RETAGUARDA VOLVER!"]=true,["VANGUARDA VOLVER!"]=true,["CENTRAL FACE!"]=true}
local monitor=false
local separate=false
local count=0
local history={}
local log=label(volvers,"Nenhum comando registrado.",14,84,436,188,13,palette.muted)
log.TextYAlignment=Enum.TextYAlignment.Top
toggle(volvers,"Verificar comandos",7,function(v) monitor=v end)
toggle(volvers,"Exclamação separada",39,function(v) separate=v end)
connect(TextChatService.MessageReceived,function(message)
    if not monitor then return end
    local t=message.Text:match("^;[hH][%a]* (.*)$") or message.Text
    local upper=t:upper()
    if not upper:find("VOLVER",1,true) and not upper:find("CENTRAL FACE",1,true) then return end
    if message.TextChannel and message.TextChannel.Name:find("RBXWhisper",1,true) then return end
    local normalized=separate and t:gsub(" !$","!") or t
    local sender=message.TextSource and Players:GetPlayerByUserId(message.TextSource.UserId)
    count+=1
    table.insert(history,1,string.format("%s | %s: %s",valid[normalized] and "CORRETO" or "INCORRETO",sender and sender.Name or "Sistema",t))
    while #history>9 do table.remove(history) end
    log.Text=table.concat(history,"\n")
end)
local disabled={}
local originalShadows=Lighting.GlobalShadows
local function restoreEffects()
    for obj,value in pairs(disabled) do if obj.Parent then pcall(function() obj.Enabled=value end) end end
    table.clear(disabled)
end
local reduce=false
local function applyEffect(obj)
    if reduce and (obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")) and obj:IsDescendantOf(workspace) then
        if disabled[obj]==nil then disabled[obj]=obj.Enabled end
        obj.Enabled=false
    end
end
toggle(opt,"Reduzir partículas e efeitos",7,function(v)
    reduce=v
    if v then
        task.spawn(function()
            for i,obj in ipairs(workspace:GetDescendants()) do
                if not alive or not reduce then return end
                applyEffect(obj)
                if i%250==0 then task.wait() end
            end
        end)
    else restoreEffects() end
end)
connect(workspace.DescendantAdded,applyEffect)
toggle(opt,"Desativar sombras",39,function(v) if v then Lighting.GlobalShadows=false else Lighting.GlobalShadows=originalShadows end end)
label(opt,"Alterações locais e reversíveis. Nenhum modelo do jogo é removido.",14,91,436,48,13,palette.muted)
label(settings,"Atalho: Right Shift",14,10,436,30,15)
label(settings,"Percursos e preferências são mantidos somente durante a sessão. A edição não utiliza APIs de executor.",14,55,436,70,13,palette.muted)
button(settings,"Centralizar menu",14,145,436,35,function() panel.Position=UDim2.fromScale(0.5,0.5) end)
local dragging=false
local startPos
local startInput
connect(title.InputBegan,function(key)
    if key.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true; startPos=panel.Position; startInput=key.Position end
end)
connect(UserInputService.InputChanged,function(key)
    if dragging and key.UserInputType==Enum.UserInputType.MouseMovement then
        local d=key.Position-startInput
        panel.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
    end
end)
connect(UserInputService.InputEnded,function(key) if key.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end)
gui.Destroying:Connect(function()
    alive=false
    recording=false
    exerciseActive=false
    aimEnabled=false
    reduce=false
    RunService:UnbindFromRenderStep(renderId)
    restoreEffects()
    Lighting.GlobalShadows=originalShadows
    stopGhost()
    world:Destroy()
    for _,c in ipairs(connections) do c:Disconnect() end
end)
