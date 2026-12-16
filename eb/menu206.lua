-- JAMERSON MENU 206 | Otimização visual
-- LocalScript para StarterPlayerScripts em um projeto do Roblox Studio.
-- Preferências da sessão. Todas as alterações visuais começam desligadas.
-- Minimizar mantém os filtros. Fechar restaura os valores anteriores.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
local guiName="JamersonOptimization206"
if playerGui:FindFirstChild(guiName) then return end

local ui={}
local gui=Instance.new("ScreenGui")
gui.Name=guiName
gui.ResetOnSpawn=false
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local closed=false
local connections={}
local function connect(signal,callback)
    local connection=signal:Connect(callback)
    connections[#connections+1]=connection
    return connection
end

-- Os perfis prontos são independentes dos últimos ajustes personalizados.
ui.distanceChoices={75,100,125,150,200,250,300,400,500,600,750,1000,1500,0}
ui.optimizationDefaults={
    sceneLevel=14,playerLevel=14,hidePlayers=false,removeClones=false,
    particles=false,snow=false,wind=false,transparency=false,postFX=false,liteMode=false
}
do
    local function preset(sceneLevel,playerLevel,extra)
        local result=table.clone(ui.optimizationDefaults)
        result.sceneLevel,result.playerLevel=sceneLevel,playerLevel
        for _,name in ipairs(extra) do result[name]=true end
        return result
    end
    ui.optimizationProfiles={
        preset(7,14,{"snow","wind","liteMode"}),
        preset(4,7,{"particles","snow","wind","postFX","liteMode"}),
        preset(1,4,{"particles","snow","wind","postFX","transparency","liteMode"})
    }
    function ui.currentOptimization()
        return ui.optimizationProfiles[ui.preferences.profile] or ui.preferences
    end
end

ui.preferences=table.clone(ui.optimizationDefaults)
ui.preferences.profile=4
function ui.savePreference(key,value)
    ui.preferences[key]=value
end

-- A janela cabe na área útil e não precisa acompanhar a câmera a cada quadro.
local muted=Color3.fromRGB(169,171,181)
local white=Color3.fromRGB(239,240,244)
local accent=Color3.fromRGB(147,235,199)
local panel=Color3.fromRGB(28,29,33)
function ui.surface(parent,x,y,w,h,color,radius)
    local item=Instance.new("Frame")
    item.Position=UDim2.fromOffset(x,y)
    item.Size=UDim2.fromOffset(w,h)
    item.BackgroundColor3=color or panel
    item.BorderSizePixel=0
    if radius then Instance.new("UICorner",item).CornerRadius=UDim.new(0,radius) end
    item.Parent=parent
    return item
end
local function label(text,x,y,w,h,size,color,parent)
    local item=Instance.new("TextLabel")
    item.Position=UDim2.fromOffset(x,y)
    item.Size=UDim2.fromOffset(w,h)
    item.BackgroundTransparency=1
    item.TextColor3=color or white
    item.TextXAlignment=Enum.TextXAlignment.Left
    item.Font=Enum.Font.GothamMedium
    item.TextSize=size
    item.Text=text
    item.Parent=parent
    return item
end

local area=ui.surface(gui,0,0,0,0)
area.BackgroundTransparency=1
area.Size=UDim2.fromScale(1,1)
local window=ui.surface(area,0,0,496,360,Color3.fromRGB(17,18,21),15)
window.Name="Jamerson206"
window.Active=true
local scale=Instance.new("UIScale",window)
local bar=ui.surface(window,0,0,402,54)
bar.BackgroundTransparency=1
bar.Active=true
label("JAMERSON  /  206",18,6,178,18,11,accent,bar).Font=Enum.Font.GothamBold
label("Otimização",18,21,185,28,21,white,bar).Font=Enum.Font.GothamBold
local fps=label("— FPS",307,12,84,30,14,accent,bar)
fps.TextXAlignment=Enum.TextXAlignment.Right
local function action(name,text,x)
    local button=Instance.new("TextButton")
    button.Name=name
    button.Text=text
    button.TextSize=20
    button.TextColor3=white
    button.Font=Enum.Font.GothamBold
    button.Position=UDim2.fromOffset(x,12)
    button.Size=UDim2.fromOffset(34,32)
    button.BorderSizePixel=0
    button.BackgroundColor3=panel
    Instance.new("UICorner",button).CornerRadius=UDim.new(0,9)
    button.Parent=window
    return button
end
local minimize=action("Minimizar","–",406)
local closeButton=action("Fechar","×",446)
local page=ui.surface(window,16,58,464,286)
page.Name="Optimization"
page.Visible=true
page.BackgroundTransparency=1
ui.optimizationPage=page

do
    local input=game:GetService("UserInputService")
    local drag,offsetX,offsetY
    local function place(x,y)
        local bounds=area.AbsoluteSize
        if bounds.X<=0 or bounds.Y<=0 then return end
        local s=math.max(0.05,math.min(1,(bounds.X-12)/496,(bounds.Y-12)/360))
        scale.Scale=s
        local dx=math.max(0,bounds.X-496*s)
        local dy=math.max(0,bounds.Y-(page.Visible and 360 or 56)*s)
        offsetX=math.clamp(x or dx/2,0,dx)
        offsetY=math.clamp(y or dy/2,0,dy)
        window.Position=UDim2.fromOffset(math.floor(offsetX),math.floor(offsetY))
    end
    connect(area:GetPropertyChangedSignal("AbsoluteSize"),function()
        drag=nil
        place()
    end)
    connect(bar.InputBegan,function(io)
        local touch=io.UserInputType==Enum.UserInputType.Touch
        if drag or not offsetX or not (touch or io.UserInputType==Enum.UserInputType.MouseButton1) then return end
        drag={io=io,touch=touch,x=io.Position.X-offsetX,y=io.Position.Y-offsetY}
    end)
    connect(input.InputChanged,function(io)
        if not drag then return end
        if (drag.touch and drag.io==io) or (not drag.touch and io.UserInputType==Enum.UserInputType.MouseMovement) then
            place(io.Position.X-drag.x,io.Position.Y-drag.y)
        end
    end)
    connect(input.InputEnded,function(io)
        if drag and (drag.io==io or (not drag.touch and io.UserInputType==Enum.UserInputType.MouseButton1)) then drag=nil end
    end)
    connect(input.WindowFocusReleased,function() drag=nil end)
    function ui.reposition() place(offsetX,offsetY) end
    place()
end

-- O contador não registra quadros quando está invisível.
local fpsConnection
function ui.setLiteMode(enabled)
    ui.liteMode=enabled
    local show=not enabled and page.Visible and not closed
    fps.Visible=show
    if show and not fpsConnection then
        local elapsed,frames=0,0
        fps.Text="— FPS"
        fpsConnection=RunService.RenderStepped:Connect(function(dt)
            elapsed+=dt
            frames+=1
            if elapsed>=1 then
                fps.Text=math.floor(frames/elapsed+0.5).." FPS"
                elapsed,frames=0,0
            end
        end)
    elseif not show and fpsConnection then
        fpsConnection:Disconnect()
        fpsConnection=nil
    end
end
connect(minimize.Activated,function()
    if closed then return end
    page.Visible=not page.Visible
    window.Size=UDim2.fromOffset(496,page.Visible and 360 or 56)
    minimize.Text=page.Visible and "–" or "+"
    ui.reposition()
    ui.setLiteMode(ui.liteMode)
end)

do
    local C={surface=Color3.fromRGB(36,36,40),line=Color3.fromRGB(48,48,51),text=Color3.fromRGB(235,235,239)}
    local cfg={buttons={},toggles={},sliders={}}
    ui.optimization=cfg
    local function buttonAt(parent,name,title,x,y,w,h)
        local b=Instance.new("TextButton")
        b.Name=name
        b.Position=UDim2.fromOffset(x,y)
        b.Size=UDim2.fromOffset(w,h)
        b.BackgroundColor3=C.surface
        b.BorderSizePixel=0
        b.Font=Enum.Font.GothamBold
        b.TextSize=12
        b.TextColor3=C.text
        b.Text=title
        b.AutoButtonColor=false
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,7)
        b.Parent=parent
        return b
    end
    ui.surface(page,0,0,464,48,nil,10)
    local x=9
    for i,entry in ipairs({{"Equilibrado",104},{"Desempenho",114},{"Ultra leve",91},{"Personalizado",122}}) do
        cfg.buttons[i]=buttonAt(page,"Profile"..i,entry[1],x,9,entry[2],30)
        x+=entry[2]+5
    end
    ui.surface(page,0,58,464,228,nil,10)
    local list=Instance.new("ScrollingFrame")
    list.Name="OptimizationList"
    list.BackgroundTransparency=1
    list.BorderSizePixel=0
    list.Position=UDim2.fromOffset(8,64)
    list.Size=UDim2.fromOffset(450,216)
    list.ScrollingDirection=Enum.ScrollingDirection.Y
    list.ScrollBarThickness=3
    list.ScrollBarImageColor3=muted
    list.CanvasSize=UDim2.fromOffset(0,590)
    list.Parent=page
    cfg.list=list
    local function section(title,y,width)
        label(title,8,y,width,18,11,muted,list).Font=Enum.Font.GothamBold
        ui.surface(list,16+width,y+9,423-width,1,C.line)
    end
    local function slider(key,title,y)
        local name=label(title,8,y,308,22,13,nil,list)
        local badge=ui.surface(list,347,y,92,22,C.surface,6)
        local value=label("Normal",0,0,92,22,12,nil,badge)
        value.TextXAlignment=Enum.TextXAlignment.Center
        local hit=Instance.new("Frame",list)
        hit.Name=key
        hit.Position=UDim2.fromOffset(8,y+22)
        hit.Size=UDim2.fromOffset(431,26)
        hit.BackgroundTransparency=1
        hit.Active=true
        local track=ui.surface(hit,6,11,419,4,C.surface,2)
        local fill=ui.surface(track,0,0,419,4,C.text,2)
        local knob=ui.surface(track,419,2,12,12,C.text,6)
        knob.AnchorPoint=Vector2.new(0.5,0.5)
        knob.ZIndex=3
        cfg.sliders[key]={name=name,value=value,track=track,fill=fill,knob=knob,hit=hit}
    end
    local function option(key,title,y)
        local toggle=buttonAt(list,key,title,8,y,431,30)
        toggle.TextXAlignment=Enum.TextXAlignment.Left
        toggle.BackgroundTransparency=1
        toggle.Font=Enum.Font.GothamMedium
        toggle.TextSize=13
        local track=ui.surface(toggle,389,4,42,22,C.surface,11)
        local knob=ui.surface(track,3,3,16,16,C.text,8)
        cfg.toggles[key]={button=toggle,track=track,knob=knob}
    end
    section("DISTÂNCIA",2,68)
    slider("sceneLevel","Cenário",26)
    slider("playerLevel","Jogadores",78)
    section("PERSONAGENS",136,99)
    option("hidePlayers","Ocultar jogadores",159)
    option("removeClones","Ocultar clones",190)
    section("AMBIENTE",233,65)
    option("particles","Ocultar partículas",255)
    option("snow","Remover neve",286)
    option("wind","Remover vento",317)
    section("GRÁFICOS",359,65)
    option("transparency","Reduzir transparências decorativas",381)
    option("postFX","Remover pós-processamento",412)
    section("SISTEMA",455,56)
    option("liteMode","Modo leve do menu",477)
    label("Pausa a medição de FPS. Minimizar também pausa o contador.",8,507,430,20,11,muted,list)
    cfg.reset=buttonAt(list,"ResetOptimization","Restaurar padrão",8,542,431,34)
end

-- Distância, ambiente e clones compartilham a mesma lista, sem reter o mapa em repouso.
do
    local snapshot
    function ui.mapSnapshot()
        if not snapshot then
            snapshot=workspace:GetDescendants()
            task.delay(0,function() snapshot=nil end)
        end
        return snapshot
    end
end

do
    local distances=ui.distanceChoices
    local NORMAL=#distances
    local CELL_SIZE=80
    local CELL_BOUND=math.sqrt(3)*CELL_SIZE*0.5
    local level=NORMAL
    local alive=true
    local generation=0
    local session=0
    local running=false
    local original={}
    local hiddenParts={}
    local records={}
    local recordList={}
    local cells={}
    local cellList={}
    local dirtyCells={}
    local watchers={}
    local pending={}

    local function restoreObject(obj)
        local previous=original[obj]
        if previous==nil then return end
        original[obj]=nil
        pcall(function()
            if obj.LocalTransparencyModifier==1 then obj.LocalTransparencyModifier=previous end
        end)
    end
    local function restorePart(part)
        local list=hiddenParts[part]
        if not list then return end
        hiddenParts[part]=nil
        for _,obj in ipairs(list) do restoreObject(obj) end
    end
    local function restoreAll()
        for obj in pairs(original) do restoreObject(obj) end
        table.clear(hiddenParts)
    end
    local function hideObject(obj,list)
        if original[obj]~=nil then return end
        local ok,previous=pcall(function() return obj.LocalTransparencyModifier end)
        if not ok or previous==1 then return end
        local changed=pcall(function() obj.LocalTransparencyModifier=1 end)
        if changed then original[obj]=previous; list[#list+1]=obj end
    end
    local function eligible(part)
        if not part.Parent or not part.Anchored or not part:IsDescendantOf(workspace) then return false end
        local ancestor=part
        while ancestor and ancestor~=workspace do
            if ancestor:IsA("Camera") or ancestor:IsA("Tool") then return false end
            if ancestor:IsA("Model") and (ancestor:FindFirstChildOfClass("Humanoid") or ancestor:FindFirstChildOfClass("AnimationController")) then return false end
            ancestor=ancestor.Parent
        end
        return true
    end
    local function markCell(cell)
        cell.revision+=1
        cell.state=nil
        dirtyCells[cell]=true
    end
    local function detachRecord(rec)
        local cell=rec.cell
        if not cell then return end
        local i=rec.cellIndex
        local last=cell.members[#cell.members]
        cell.members[i]=last
        cell.members[#cell.members]=nil
        if last~=rec then last.cellIndex=i end
        rec.cell=nil
        rec.cellIndex=nil
        if #cell.members==0 then
            local index=cell.index
            local lastCell=cellList[#cellList]
            cellList[index]=lastCell
            cellList[#cellList]=nil
            if lastCell~=cell then lastCell.index=index; dirtyCells[lastCell]=true end
            cells[cell.key]=nil
            dirtyCells[cell]=nil
            cell.index=nil
            cell.revision+=1
        else
            markCell(cell)
        end
    end
    local function attachRecord(rec,key,x,y,z)
        local cell=cells[key]
        if not cell then
            cell={key=key,center=Vector3.new((x+0.5)*CELL_SIZE,(y+0.5)*CELL_SIZE,(z+0.5)*CELL_SIZE),members={},maxExtent=0,revision=0,index=#cellList+1}
            cells[key]=cell
            cellList[#cellList+1]=cell
        end
        cell.members[#cell.members+1]=rec
        rec.cell=cell
        rec.cellIndex=#cell.members
        cell.maxExtent=math.max(cell.maxExtent,rec.extent)
        markCell(cell)
    end
    local function syncRecord(rec,checked)
        local part=rec.part
        if not checked and not eligible(part) then
            rec.position=nil
            detachRecord(rec)
            restorePart(part)
            return
        end
        rec.parent=part.Parent
        local position=part.Position
        local extent=part.Size.Magnitude*0.5
        local x,y,z=math.floor(position.X/CELL_SIZE),math.floor(position.Y/CELL_SIZE),math.floor(position.Z/CELL_SIZE)
        local key=x..":"..y..":"..z
        local changed=rec.position~=position or rec.extent~=extent
        rec.position,rec.extent=position,extent
        if not rec.cell or rec.cell.key~=key then
            detachRecord(rec)
            attachRecord(rec,key,x,y,z)
        elseif changed then
            rec.cell.maxExtent=math.max(rec.cell.maxExtent,extent)
            markCell(rec.cell)
        end
    end
    local function register(obj)
        if not obj:IsA("BasePart") or records[obj] or not obj.Anchored or obj:IsA("Terrain") or not eligible(obj) then return end
        local rec={part=obj,index=#recordList+1,parent=obj.Parent}
        recordList[#recordList+1]=rec
        records[obj]=rec
        syncRecord(rec,true)
        return rec
    end
    local function unregister(obj)
        local rec=records[obj]
        if not rec then return end
        detachRecord(rec)
        local last=recordList[#recordList]
        recordList[rec.index]=last
        recordList[#recordList]=nil
        if last~=rec then last.index=rec.index end
        records[obj]=nil
        restorePart(obj)
    end
    local function ensureWatchers()
        if #watchers>0 then return end
        watchers[#watchers+1]=workspace.DescendantAdded:Connect(function(obj)
            if not running or not alive then return end
            if obj:IsA("BasePart") then
                pending[obj]=true
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                local hidden=hiddenParts[obj.Parent]
                if hidden then hideObject(obj,hidden) end
            end
        end)
        watchers[#watchers+1]=workspace.DescendantRemoving:Connect(function(obj)
            if not running or not alive then return end
            pending[obj]=nil
            unregister(obj)
            if original[obj]~=nil then
                local list=hiddenParts[obj.Parent]
                if list then
                    local i=table.find(list,obj)
                    if i then table.remove(list,i) end
                end
                restoreObject(obj)
            end
        end)
    end
    local function stopWorker()
        session+=1
        running=false
        for _,c in ipairs(watchers) do c:Disconnect() end
        table.clear(watchers)
        restoreAll()
        table.clear(records)
        table.clear(recordList)
        table.clear(cells)
        table.clear(cellList)
        table.clear(dirtyCells)
        table.clear(pending)
    end
    local function moved(a,b)
        if not a or not b then return a~=b end
        local delta=a-b
        return delta:Dot(delta)>=64
    end
    local function origins()
        local camera=workspace.CurrentCamera
        local character=player.Character
        local rootPart=character and character:FindFirstChild("HumanoidRootPart")
        return camera and camera.CFrame.Position,rootPart and rootPart.Position
    end
    local function within(position,origin,limit)
        local delta=position-origin
        return delta:Dot(delta)<=limit*limit
    end
    local function outside(rec,origin,characterOrigin,radius)
        local limit=radius+rec.extent+(hiddenParts[rec.part] and -12 or 12)
        return not within(rec.position,origin,limit) and (not characterOrigin or not within(rec.position,characterOrigin,limit))
    end
    local function classify(cell,origin,characterOrigin,radius)
        local outer=radius+CELL_BOUND+cell.maxExtent+12
        if not within(cell.center,origin,outer) and (not characterOrigin or not within(cell.center,characterOrigin,outer)) then return "far" end
        local inner=radius-CELL_BOUND-12
        if inner>0 and (within(cell.center,origin,inner) or (characterOrigin and within(cell.center,characterOrigin,inner))) then return "near" end
        return "edge"
    end
    local function apply(rec,far,checked)
        local part=rec.part
        if not far then
            if hiddenParts[part] then restorePart(part) end
            return
        end
        if hiddenParts[part] then
            if not part.Parent or not part.Anchored then restorePart(part) end
            return
        end
        if not checked and not eligible(part) then return end
        local affected={}
        hideObject(part,affected)
        for _,child in ipairs(part:GetChildren()) do
            if child:IsA("Decal") or child:IsA("Texture") then hideObject(child,affected) end
        end
        if #affected>0 then hiddenParts[part]=affected end
    end

    local function startWorker()
        if running or not alive or level==NORMAL then return end
        session+=1
        local token=session
        running=true
        ensureWatchers()
        local function valid()
            return alive and session==token and level~=NORMAL
        end
        local initial=ui.mapSnapshot()
        task.defer(function()
            -- Um orçamento por quadro para a indexação, movimentação e revisão.
            local batch,budget=640,0.00075
            local count,since=0,os.clock()
            local function pause(delay)
                local dt
                if delay then task.wait(delay) else dt=RunService.Heartbeat:Wait() end
                if dt then
                    local headroom=math.clamp((0.035-dt)/0.018,0,1)
                    budget=0.0004+0.0005*headroom
                    batch=math.floor(480+480*headroom)
                end
                count,since=0,os.clock()
                return valid()
            end
            local function checkpoint()
                count+=1
                if count>=batch or (count%16==0 and os.clock()-since>=budget) then return pause() end
                return valid()
            end
            if not valid() then return end
            local eye,avatar=origins()
            for _,obj in ipairs(initial) do
                if count==0 then eye,avatar=origins() end
                local rec=register(obj)
                if rec and eye and outside(rec,eye,avatar,distances[level]) then apply(rec,true,true) end
                if not checkpoint() then return end
            end
            initial=nil
            local lastCamera,lastCharacter,lastGeneration=nil,nil,-1
            local work={}
            local auditCursor=1
            while valid() do
                -- Streaming pode adicionar centenas de peças de uma vez.
                -- Processá-las em lotes evita percorrer as hierarquias dentro do evento.
                for _=1,128 do
                    local part=next(pending)
                    if not part then break end
                    pending[part]=nil
                    register(part)
                    if not checkpoint() then return end
                end
                local cameraOrigin,characterOrigin=origins()
                local current=generation
                local radius=distances[level]
                local full=current~=lastGeneration or moved(cameraOrigin,lastCamera) or moved(characterOrigin,lastCharacter)
                if cameraOrigin and (full or next(dirtyCells)) then
                    -- Não clonar a grade toda em cada passo. Uma célula trocada de posição
                    -- durante uma pausa também fica marcada para a próxima passagem.
                    local source=cellList
                    if full then
                        lastCamera,lastCharacter,lastGeneration=cameraOrigin,characterOrigin,current
                    else
                        table.clear(work)
                        for cell in pairs(dirtyCells) do work[#work+1]=cell end
                        source=work
                    end
                    for _,cell in ipairs(source) do
                        if generation~=current then break end
                        if cell.index then
                            local state=classify(cell,cameraOrigin,characterOrigin,radius)
                            if dirtyCells[cell] or state=="edge" or cell.state~=state then
                                local revision=cell.revision
                                dirtyCells[cell]=true
                                local cursor=1
                                while cursor<=#cell.members and generation==current and revision==cell.revision do
                                    local rec=cell.members[cursor]
                                    if state=="edge" then apply(rec,outside(rec,cameraOrigin,characterOrigin,radius))
                                    else apply(rec,state=="far") end
                                    cursor+=1
                                    if not checkpoint() then return end
                                end
                                if generation==current and cell.index and revision==cell.revision and cursor>#cell.members then
                                    cell.state=state
                                    dirtyCells[cell]=nil
                                end
                            end
                        end
                        if not checkpoint() then return end
                    end
                    table.clear(work)
                end
                -- Verificar só um pequeno lote de peças ancoradas. Recalcular os ancestrais
                -- e a chave da célula somente quando alguma propriedade mudou.
                for _=1,math.min(64,#recordList) do
                    if auditCursor>#recordList then auditCursor=1 end
                    local rec=recordList[auditCursor]
                    if not rec then break end
                    local part=rec.part
                    if part.Parent~=rec.parent or rec.position~=part.Position or not part.Anchored
                        or rec.extent~=part.Size.Magnitude*0.5 then
                        syncRecord(rec)
                    end
                    auditCursor+=1
                    if not checkpoint() then return end
                end
                if generation==current then
                    if next(pending) or (cameraOrigin and next(dirtyCells)) then
                        if not pause() then return end
                    elseif not pause(0.1) then return end
                end
            end
        end)
    end
    function ui.setSceneLevel(value)
        if not alive or value==level then return end
        level=value
        generation+=1
        if level==NORMAL then stopWorker() else startWorker() end
    end
    function ui.restoreRenderDistance()
        if not alive then return end
        alive=false
        level=NORMAL
        generation+=1
        stopWorker()
    end
end

do
    local effects={}
    local options={}
    local stopped=false
    local effectClasses={ParticleEmitter=true,Trail=true,Beam=true,Fire=true,Smoke=true,Sparkles=true}
    local function isEffect(obj)
        return effectClasses[obj.ClassName]==true
    end
    local function clearParticles(obj)
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") then obj:Clear() end
    end

    -- Uma única guarda por efeito, inclusive quando o personagem também está oculto.
    local function claim(obj,owner)
        local record=effects[obj]
        if record then
            record.owners[owner]=true
            return true
        end
        record={original=obj.Enabled,owners={[owner]=true}}
        effects[obj]=record
        local function disable()
            if effects[obj]~=record or not obj.Enabled then return end
            obj.Enabled=false
            clearParticles(obj)
        end
        record.guard=obj:GetPropertyChangedSignal("Enabled"):Connect(disable)
        if obj.Enabled then disable() else clearParticles(obj) end
        return true
    end
    local function release(obj,owner)
        local record=effects[obj]
        if not record then return end
        record.owners[owner]=nil
        if next(record.owners) then return end
        effects[obj]=nil
        record.guard:Disconnect()
        pcall(function()
            if not obj.Enabled then obj.Enabled=record.original end
        end)
    end
    ui.isOptimizationParticle=isEffect
    ui.claimOptimizationParticle=claim
    ui.releaseOptimizationParticle=release

    local collection=game:GetService("CollectionService")
    local attributes={"Weather","WeatherType","EffectType","ParticleType","SeasonalEffect"}
    local winds={"windline","windtrail","windstreak","windgust","windparticle","windeffect","windfx","windattachment","windbeam","windemitter","windvisual","windvfx","windcontainer","breezeline","gustline","linhadevento","efeitovento","rajadadevento"}
    local function snowName(value,broad)
        if type(value)~="string" then return false end
        local name=value:lower():gsub("[^%w]","")
        if name=="snow" or name=="neve" or name=="nevasca" or name=="blizzard" or name=="snowing" or name=="snowfx" or name=="snoweffect" or name=="snowemitter" or name=="snowsystem" or name=="wintersnow" then return true end
        if name:find("snowfall",1,true) or name:find("snowflake",1,true) or name:find("snowparticle",1,true) or name:find("snowstorm",1,true) or name:find("fallingsnow",1,true) or name:find("flocodeneve",1,true) or name:find("particulasdeneve",1,true) then return true end
        if broad and not name:find("snowball",1,true) then
            return name:find("snow",1,true)~=nil or name:find("neve",1,true)~=nil
        end
        return false
    end
    local function isSnow(obj)
        if not obj:IsA("ParticleEmitter") then return false end
        local node=obj
        local depth=0
        while node and node~=workspace and depth<7 do
            if snowName(node.Name,depth==0) then return true end
            for _,tag in ipairs(collection:GetTags(node)) do
                if snowName(tag,false) then return true end
            end
            for _,key in ipairs(attributes) do
                if snowName(node:GetAttribute(key),false) then return true end
            end
            if node:GetAttribute("IsSnow")==true or node:GetAttribute("Snowfall")==true then return true end
            node=node.Parent
            depth+=1
        end
        return false
    end
    local function windName(value)
        if type(value)~="string" then return false end
        local name=value:lower():gsub("[^%w]","")
        if name=="wind" or name=="vento" or name=="ventos" or name=="gust" or name=="gusts" or name=="breeze" or name=="rajada" or name=="rajadas" then return true end
        for _,word in ipairs(winds) do
            if name:find(word,1,true) then return true end
        end
        return false
    end
    local function windNode(node)
        local depth=0
        while node and node~=workspace and depth<7 do
            if windName(node.Name) then return true end
            for _,tag in ipairs(collection:GetTags(node)) do
                if windName(tag) then return true end
            end
            for _,key in ipairs(attributes) do
                if windName(node:GetAttribute(key)) then return true end
            end
            if node:GetAttribute("IsWind")==true or node:GetAttribute("WindEffect")==true then return true end
            node=node.Parent
            depth+=1
        end
        return false
    end
    local function isWind(obj)
        if not (obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")) then return false end
        if windNode(obj) then return true end
        if obj:IsA("Trail") or obj:IsA("Beam") then
            return windNode(obj.Attachment0) or windNode(obj.Attachment1)
        end
        return false
    end
    local snowInvisible=NumberSequence.new(1)
    local function snowMasked(obj)
        for _,point in ipairs(obj.Transparency.Keypoints) do
            if point.Value~=1 or point.Envelope~=0 then return false end
        end
        return true
    end
    local snowMasks={}
    local function maskSnow(obj)
        if snowMasks[obj] then return end
        local record={original=obj.Transparency,writing=false}
        snowMasks[obj]=record
        local function enforceMask()
            if not options.snow or snowMasks[obj]~=record or record.writing then return end
            record.writing=true
            pcall(function()
                if not snowMasked(obj) then
                    record.original=obj.Transparency
                    obj.Transparency=snowInvisible
                    obj:Clear()
                end
            end)
            record.writing=false
        end
        record.connection=obj:GetPropertyChangedSignal("Transparency"):Connect(enforceMask)
        enforceMask()
    end
    local function unmaskSnow(obj)
        local mask=snowMasks[obj]
        if not mask then return end
        snowMasks[obj]=nil
        mask.connection:Disconnect()
        pcall(function()
            if snowMasked(obj) then obj.Transparency=mask.original end
            obj:Clear()
        end)
    end

    -- Apenas elementos explicitamente decorativos, sem colisão, toque ou consultas.
    -- Transparency fica independente do LocalTransparencyModifier usado pela distância.
    local decorativeNames={
        glow=true,flare=true,sunray=true,sunrays=true,godray=true,godrays=true,
        lightshaft=true,lightshafts=true,poeira=true,dust=true,pollen=true
    }
    local function candidate(obj)
        if isEffect(obj) then return true end
        if not obj:IsA("BasePart") or obj:IsA("Terrain") then return false end
        local alpha=obj.Transparency
        return alpha>=0.4 and alpha<1 and obj.Anchored
    end
    local function decorative(obj)
        if not candidate(obj) then return false end
        if obj.CanCollide or obj.CanTouch or obj.CanQuery or obj.Material==Enum.Material.Glass then return false end
        if not decorativeNames[obj.Name:lower()] and obj:GetAttribute("DecorativeTransparency")~=true then return false end
        local node=obj
        while node and node~=workspace do
            if node:IsA("Camera") or node:IsA("Tool") or node:IsA("Accessory") then return false end
            if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then return false end
            node=node.Parent
        end
        return node==workspace
    end

    local visualOwner={}
    local tracked,original={},{}
    local function restoreDecoration(obj)
        local value=original[obj]
        if value==nil then return end
        original[obj]=nil
        pcall(function()
            if obj.Transparency==1 then obj.Transparency=value end
        end)
    end
    local function forget(obj)
        local kind=tracked[obj]
        if not kind then return end
        tracked[obj]=nil
        if kind=="decor" then
            restoreDecoration(obj)
        else
            unmaskSnow(obj)
            release(obj,visualOwner)
        end
    end
    local function refresh(obj)
        if not isEffect(obj) then
            if original[obj]~=nil then
                if not options.transparency then restoreDecoration(obj) end
            elseif decorative(obj) then
                tracked[obj]="decor"
                if options.transparency then
                    original[obj]=obj.Transparency
                    obj.Transparency=1
                end
            end
            return
        end
        -- Classificação sob demanda. Sem vento/neve, basta verificar a classe.
        local kind=tracked[obj] or "effect"
        if kind=="effect" and (options.snow or (options.wind and not options.particles)) then
            kind=isSnow(obj) and "snow" or "dry"
        end
        if kind=="dry" and options.wind and not options.particles then
            kind=isWind(obj) and "wind" or "other"
        end
        tracked[obj]=kind
        local snow=options.snow and kind=="snow"
        if options.particles or snow or (options.wind and kind=="wind") then
            claim(obj,visualOwner)
            if snow then maskSnow(obj) else unmaskSnow(obj) end
        else
            unmaskSnow(obj)
            release(obj,visualOwner)
        end
    end

    -- A fila só acorda com objetos novos ou mudança de preferência.
    local added,removing
    local snapshot,cursor,busy,epoch=nil,1,false,0
    local queue,pending={},{}
    local function schedule()
        if busy then return end
        busy=true
        local token=epoch
        task.defer(function()
            local count,start=0,os.clock()
            while token==epoch do
                local obj=queue[#queue]
                if obj then
                    queue[#queue]=nil
                    pending[obj]=nil
                    if obj:IsDescendantOf(workspace) then refresh(obj) end
                elseif snapshot and cursor<=#snapshot then
                    obj=snapshot[cursor]
                    cursor+=1
                    if not tracked[obj] and candidate(obj) and obj:IsDescendantOf(workspace) then
                        refresh(obj)
                    end
                else
                    snapshot=nil
                    busy=false
                    return
                end
                count+=1
                if count>=480 or (count%12==0 and os.clock()-start>=0.0006) then
                    RunService.Heartbeat:Wait()
                    count,start=0,os.clock()
                end
            end
        end)
    end
    local function enqueue(obj)
        if pending[obj] then return end
        pending[obj]=true
        queue[#queue+1]=obj
    end
    local function stopTracking()
        epoch+=1
        if added then added:Disconnect(); added=nil end
        if removing then removing:Disconnect(); removing=nil end
        snapshot,cursor,busy=nil,1,false
        table.clear(queue)
        table.clear(pending)
        for obj in pairs(tracked) do forget(obj) end
    end
    local function updateTracking(previous)
        if not (options.particles or options.snow or options.wind or options.transparency) then
            if added then stopTracking() end
            return
        end
        if not added then
            local token=epoch
            added=workspace.DescendantAdded:Connect(function(obj)
                if token~=epoch or not candidate(obj) then return end
                enqueue(obj)
                schedule()
            end)
            removing=workspace.DescendantRemoving:Connect(function(obj)
                if token==epoch then forget(obj) end
            end)
            snapshot=ui.mapSnapshot()
            cursor=1
        else
            local changed=previous.particles~=options.particles or previous.snow~=options.snow or previous.wind~=options.wind
            local decorChanged=previous.transparency~=options.transparency
            if not changed and not decorChanged then return end
            for obj,kind in pairs(tracked) do
                if (kind=="decor" and decorChanged) or (kind~="decor" and changed) then enqueue(obj) end
            end
        end
        schedule()
    end

    -- Só efeitos diretamente em Lighting ou na câmera atual podem renderizar.
    local function watchPost(parent)
        if not parent then return end
        local owned,active={},true
        local function attach(obj)
            if active and obj.Parent==parent and obj:IsA("PostEffect") then
                owned[obj]=true
                claim(obj,owned)
            end
        end
        local function detach(obj)
            if not owned[obj] then return end
            owned[obj]=nil
            release(obj,owned)
        end
        local onAdd=parent.ChildAdded:Connect(attach)
        local onRemove=parent.ChildRemoved:Connect(detach)
        for _,obj in ipairs(parent:GetChildren()) do attach(obj) end
        return function()
            active=false
            onAdd:Disconnect()
            onRemove:Disconnect()
            for obj in pairs(owned) do detach(obj) end
        end
    end
    local dropLighting,dropCamera,cameraChanged
    local function switchCamera()
        if dropCamera then dropCamera(); dropCamera=nil end
        if options.postFX then dropCamera=watchPost(workspace.CurrentCamera) end
    end
    local function updatePost()
        if options.postFX then
            dropLighting=watchPost(game:GetService("Lighting"))
            cameraChanged=workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(switchCamera)
        else
            if cameraChanged then cameraChanged:Disconnect(); cameraChanged=nil end
            if dropLighting then dropLighting(); dropLighting=nil end
        end
        switchCamera()
    end

    ui.setVisualOptions=function(values)
        if stopped then return end
        local previous=options
        options={
            particles=values.particles==true,snow=values.snow==true,wind=values.wind==true,
            transparency=values.transparency==true,postFX=values.postFX==true
        }
        updateTracking(previous)
        if options.postFX~=previous.postFX then updatePost() end
    end
    ui.restoreVisualOptions=function()
        if stopped then return end
        stopped=true
        options={}
        stopTracking()
        updatePost()
    end
end

do
    -- Uma máscara por personagem. Acessórios usam a mesma regra das demais peças.
    local collection=game:GetService("CollectionService")
    local masks,bindings={},{}
    local hideAll,radius,clones=false,0,false
    local joined,leaving,pulse
    local function restore(state,obj)
        local rec=state.original[obj]
        if not rec then return end
        state.original[obj]=nil
        if rec==true then
            ui.releaseOptimizationParticle(obj,state)
        else
            pcall(function()
                if obj[rec.key]==rec.applied then obj[rec.key]=rec.original end
            end)
        end
    end
    local function reveal(model,kind)
        local state=masks[model]
        if not state or (kind and state.kind~=kind) then return end
        masks[model]=nil
        for _,c in ipairs(state.connections) do c:Disconnect() end
        for obj in pairs(state.original) do restore(state,obj) end
    end
    local function conceal(model,kind)
        if model==player.Character then return end
        if masks[model] then
            if masks[model].kind==kind then return end
            reveal(model)
        end
        local state={kind=kind,original={},connections={}}
        masks[model]=state
        local function apply(obj)
            if masks[model]~=state or state.original[obj] or not obj:IsDescendantOf(model) then return end
            if ui.isOptimizationParticle(obj) then
                if ui.claimOptimizationParticle(obj,state) then state.original[obj]=true end
                return
            end
            local key,value
            if obj:IsA("BasePart") or obj:IsA("Decal") or obj:IsA("Texture") then
                key,value="LocalTransparencyModifier",1
            elseif obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") or obj:IsA("Highlight") or obj:IsA("Light") then
                key,value="Enabled",false
            elseif obj:IsA("Humanoid") then
                key,value="DisplayDistanceType",Enum.HumanoidDisplayDistanceType.None
            else return end
            pcall(function()
                local before=obj[key]
                if before~=value then
                    obj[key]=value
                    state.original[obj]={key=key,original=before,applied=value}
                end
            end)
        end
        state.connections[1]=model.DescendantAdded:Connect(apply)
        state.connections[2]=model.DescendantRemoving:Connect(function(obj) restore(state,obj) end)
        state.connections[3]=model.Destroying:Connect(function() reveal(model,kind) end)
        for _,obj in ipairs(model:GetDescendants()) do apply(obj) end
        return state
    end

    local function origin()
        local camera=workspace.CurrentCamera
        if camera then return camera.CFrame.Position end
        local rootPart=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        return rootPart and rootPart.Position
    end
    local function updatePlayer(other,model,eye,force)
        if not model or other==player or model==player.Character then return end
        local hidden=hideAll
        if not hidden and radius>0 and eye then
            local rootPart=model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
            if rootPart and rootPart:IsA("BasePart") then
                -- Uma pequena margem evita piscar no limite escolhido.
                local margin=force and 0 or (masks[model] and -4 or 4)
                local limit=math.max(0,radius+margin)
                local d=rootPart.Position-eye
                hidden=d:Dot(d)>limit*limit
            end
        end
        if hidden then conceal(model,"player") else reveal(model,"player") end
    end
    local function updateDistances(force)
        local eye=origin()
        for other,b in pairs(bindings) do updatePlayer(other,b.character,eye,force) end
    end
    local function bind(other)
        if bindings[other] then return end
        local b={}
        bindings[other]=b
        local function spawned(character)
            if bindings[other]~=b then return end
            if b.character~=character then reveal(b.character,"player") end
            b.character=character
            if clones then
                for model,state in pairs(masks) do
                    if state.kind=="clone" and (model==character or character:IsDescendantOf(model) or model:IsDescendantOf(character)) then
                        reveal(model,"clone")
                    end
                end
            end
            updatePlayer(other,character,origin(),true)
        end
        b.spawn=other.CharacterAdded:Connect(spawned)
        b.despawn=other.CharacterRemoving:Connect(function(character)
            if b.character==character then reveal(character,"player"); b.character=nil end
        end)
        if other.Character then spawned(other.Character) end
    end
    local function unbind(other)
        local b=bindings[other]
        if not b then return end
        bindings[other]=nil
        b.spawn:Disconnect()
        b.despawn:Disconnect()
        reveal(b.character,"player")
    end
    local function watchPlayers()
        if hideAll or radius>0 or clones then
            if joined then return end
            joined=Players.PlayerAdded:Connect(bind)
            leaving=Players.PlayerRemoving:Connect(unbind)
            for _,other in ipairs(Players:GetPlayers()) do bind(other) end
        elseif joined then
            joined:Disconnect(); joined=nil
            leaving:Disconnect(); leaving=nil
            for other in pairs(bindings) do unbind(other) end
        end
    end
    function ui.setPlayerVisibility(hidePlayers,playerDistance)
        local nextRadius=math.max(0,tonumber(playerDistance) or 0)
        if hideAll==hidePlayers and radius==nextRadius then return end
        hideAll,radius=hidePlayers,nextRadius
        watchPlayers()
        updateDistances(true)
        if not hideAll and radius>0 then
            if pulse then return end
            local elapsed=0
            pulse=RunService.Heartbeat:Connect(function(dt)
                elapsed+=dt
                if elapsed<0.2 then return end
                elapsed=0
                updateDistances(false)
            end)
        elseif pulse then pulse:Disconnect(); pulse=nil end
    end
    function ui.restoreHiddenPlayers() ui.setPlayerVisibility(false,0) end

    -- O nome de uma peça do corpo, sozinho, não distingue um clone de um NPC.
    local cloneNames={PlayerClone=true,AvatarClone=true,CharacterClone=true}
    local function hasPart(model,key)
        local part=model:FindFirstChild(key)
        return part and part:IsA("BasePart")
    end
    local function isClone(model)
        if not model:IsDescendantOf(workspace) or not hasPart(model,"Head") then return false end
        if not (hasPart(model,"HumanoidRootPart") or hasPart(model,"Torso") or hasPart(model,"UpperTorso")) then return false end
        if not (model:FindFirstChildOfClass("Humanoid") or model:FindFirstChildOfClass("AnimationController")) then return false end
        if not (cloneNames[model.Name] or model:GetAttribute("IsClone")==true or collection:HasTag(model,"PlayerClone")) then return false end
        local node=model
        while node and node~=workspace do
            if node:IsA("Camera") or node:IsA("Tool") then return false end
            if node.Name=="NPC" or node.Name=="NPCs" or node:GetAttribute("IsNPC")==true or collection:HasTag(node,"NPC") then return false end
            if node:IsA("Model") and Players:GetPlayerFromCharacter(node) then return false end
            node=node.Parent
        end
        for other in pairs(bindings) do
            local char=other.Character
            if char and (char==model or char:IsDescendantOf(model) or model:IsDescendantOf(char)) then return false end
        end
        return true
    end
    local pending,watchers={},{}
    local generation,scheduled=0,false
    local queue
    local function refresh(model)
        if not isClone(model) then reveal(model,"clone"); return end
        if masks[model] then return end
        local state=conceal(model,"clone")
        if not state then return end
        local function recheck() queue(model) end
        local list=state.connections
        list[#list+1]=model:GetPropertyChangedSignal("Name"):Connect(recheck)
        list[#list+1]=model.AttributeChanged:Connect(function(key)
            if key=="IsClone" or key=="IsNPC" then recheck() end
        end)
        list[#list+1]=model.AncestryChanged:Connect(recheck)
        list[#list+1]=model.ChildRemoved:Connect(recheck)
    end
    queue=function(model)
        if not clones or not model or not model:IsA("Model") then return end
        pending[model]=true
        if scheduled then return end
        scheduled=true
        local token=generation
        task.delay(0.1,function()
            local since=os.clock()
            while clones and token==generation do
                local item=next(pending)
                if not item then scheduled=false; return end
                pending[item]=nil
                refresh(item)
                if os.clock()-since>=0.0007 then
                    RunService.Heartbeat:Wait()
                    since=os.clock()
                end
            end
        end)
    end
    function ui.setRemoveClones(value)
        if value==clones then return end
        clones=value
        generation+=1
        watchPlayers()
        if not clones then
            for _,c in ipairs(watchers) do c:Disconnect() end
            table.clear(watchers)
            table.clear(pending)
            scheduled=false
            for model,state in pairs(masks) do if state.kind=="clone" then reveal(model,"clone") end end
            return
        end
        local token=generation
        watchers[1]=workspace.DescendantAdded:Connect(function(obj)
            if obj:IsA("Model") then queue(obj)
            elseif obj:IsA("Humanoid") or obj:IsA("AnimationController") or obj.Name=="Head" or obj.Name=="HumanoidRootPart" or obj.Name=="Torso" or obj.Name=="UpperTorso" then
                queue(obj.Parent)
            end
        end)
        watchers[2]=workspace.DescendantRemoving:Connect(function(obj)
            pending[obj]=nil
            if masks[obj] then reveal(obj,"clone") end
        end)
        for _,tag in ipairs({"PlayerClone","NPC"}) do
            watchers[#watchers+1]=collection:GetInstanceAddedSignal(tag):Connect(queue)
            watchers[#watchers+1]=collection:GetInstanceRemovedSignal(tag):Connect(queue)
        end
        local initial=ui.mapSnapshot()
        task.defer(function()
            if not clones or generation~=token then return end
            local since=os.clock()
            for i,obj in ipairs(initial) do
                if obj:IsA("Model") and obj:FindFirstChild("Head") then queue(obj) end
                if i%128==0 and os.clock()-since>=0.0006 then
                    RunService.Heartbeat:Wait()
                    if not clones or generation~=token then return end
                    since=os.clock()
                end
            end
        end)
    end
    function ui.restoreRemovedClones() ui.setRemoveClones(false) end
end

do
    local cfg=ui.optimization
    local input=game:GetService("UserInputService")
    local choices=ui.distanceChoices
    local light=Color3.fromRGB(235,235,239)
    local dark=Color3.fromRGB(17,17,19)
    local idle=Color3.fromRGB(40,40,44)
    local dragging
    local function drawSlider(key,index,disabled)
        local c=cfg.sliders[key]
        local fraction=(index-1)/(#choices-1)
        c.fill.Size=UDim2.new(fraction,0,1,0)
        c.knob.Position=UDim2.new(fraction,0,0.5,0)
        c.value.Text=disabled and "Ocultos" or choices[index]==0 and "Normal" or choices[index].." studs"
        c.fill.BackgroundColor3=disabled and muted or light
        c.knob.BackgroundColor3=c.fill.BackgroundColor3
        c.name.TextColor3=c.fill.BackgroundColor3
        c.hit.Active=not disabled
    end
    local function draw(v)
        for i,b in ipairs(cfg.buttons) do
            local selected=ui.preferences.profile==i
            b.BackgroundColor3=selected and light or idle
            b.TextColor3=selected and dark or light
        end
        for key,t in pairs(cfg.toggles) do
            local enabled=v[key]
            t.track.BackgroundColor3=enabled and light or idle
            t.knob.BackgroundColor3=enabled and dark or light
            t.knob.Position=UDim2.fromOffset(enabled and 23 or 3,3)
        end
        drawSlider("sceneLevel",v.sceneLevel,false)
        drawSlider("playerLevel",v.playerLevel,v.hidePlayers)
    end
    local function apply()
        if closed or not gui.Parent then return end
        local v=ui.currentOptimization()
        draw(v)
        ui.setLiteMode(v.liteMode)
        ui.setSceneLevel(v.sceneLevel)
        ui.setPlayerVisibility(v.hidePlayers,choices[v.playerLevel])
        ui.setVisualOptions(v)
        ui.setRemoveClones(v.removeClones)
    end
    local function edit(key,value)
        local previous=ui.currentOptimization()
        if previous[key]==value then return end
        if previous~=ui.preferences then
            for k in pairs(ui.optimizationDefaults) do ui.savePreference(k,previous[k]) end
            ui.savePreference("profile",4)
        end
        ui.savePreference(key,value)
        apply()
    end
    local function stopDrag(commit)
        local d=dragging
        if not d then return end
        dragging=nil
        cfg.list.ScrollingEnabled=true
        if commit and d.index then edit(d.key,d.index) else draw(ui.currentOptimization()) end
    end
    local function preview(x)
        local c=cfg.sliders[dragging.key]
        local fraction=math.clamp((x-c.track.AbsolutePosition.X)/math.max(1,c.track.AbsoluteSize.X),0,1)
        dragging.index=1+math.floor(fraction*(#choices-1)+0.5)
        drawSlider(dragging.key,dragging.index,false)
    end
    for k,c in pairs(cfg.sliders) do
        connect(c.hit.InputBegan,function(io)
            local touch=io.UserInputType==Enum.UserInputType.Touch
            if closed or dragging or not c.hit.Active or not (touch or io.UserInputType==Enum.UserInputType.MouseButton1) then return end
            dragging={key=k,io=io,touch=touch}
            cfg.list.ScrollingEnabled=false
            preview(io.Position.X)
        end)
    end
    connect(input.InputChanged,function(io)
        if dragging and ((dragging.touch and io==dragging.io) or (not dragging.touch and io.UserInputType==Enum.UserInputType.MouseMovement)) then
            preview(io.Position.X)
        end
    end)
    -- A prévia acompanha o dedo. O trabalho no mapa só começa ao soltar o controle.
    connect(input.InputEnded,function(io)
        if dragging and (io==dragging.io or (not dragging.touch and io.UserInputType==Enum.UserInputType.MouseButton1)) then
            stopDrag(io.UserInputState~=Enum.UserInputState.Cancel)
        end
    end)
    connect(input.WindowFocusReleased,function() stopDrag(false) end)
    connect(ui.optimizationPage:GetPropertyChangedSignal("Visible"),function()
        if not ui.optimizationPage.Visible then stopDrag(false) end
    end)
    for i,b in ipairs(cfg.buttons) do
        connect(b.Activated,function()
            if closed then return end
            stopDrag(false)
            ui.savePreference("profile",i)
            apply()
        end)
    end
    for key,t in pairs(cfg.toggles) do
        connect(t.button.Activated,function()
            if closed then return end
            stopDrag(false)
            edit(key,not ui.currentOptimization()[key])
        end)
    end
    connect(cfg.reset.Activated,function()
        if closed then return end
        stopDrag(false)
        for k,v in pairs(ui.optimizationDefaults) do ui.savePreference(k,v) end
        ui.savePreference("profile",4)
        cfg.list.CanvasPosition=Vector2.zero
        apply()
    end)
    ui.applyOptimizationPreferences=apply
    draw(ui.currentOptimization())
end

-- A restauração explícita também cobre eventos Destroying adiados pelo motor.
local function shutdown()
    if closed then return end
    closed=true
    ui.restoreRenderDistance()
    ui.restoreHiddenPlayers()
    ui.restoreRemovedClones()
    ui.restoreVisualOptions()
    if fpsConnection then fpsConnection:Disconnect(); fpsConnection=nil end
    for _,connection in ipairs(connections) do connection:Disconnect() end
    table.clear(connections)
end
connect(gui.Destroying,shutdown)
connect(closeButton.Activated,function()
    if closed then return end
    shutdown()
    gui:Destroy()
end)
connect(script.Destroying,function()
    shutdown()
    if gui.Parent then gui:Destroy() end
end)
gui.Parent=playerGui
ui.reposition()
ui.applyOptimizationPreferences()
