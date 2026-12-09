local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Http=game:GetService("HttpService")
local player=Players.LocalPlayer
local gui=player:WaitForChild("PlayerGui")
local old=gui:FindFirstChild("EB_PhysicsDiagnostic")
if old then old:Destroy() end

local function safe(fn)
    local ok,v=pcall(fn)
    if ok and v~=nil then return v end
    return false
end
local function round(n)
    return math.round(n*1000)/1000
end
local function vec(v)
    return {round(v.X),round(v.Y),round(v.Z)}
end
local function pose(c)
    local a={c:GetComponents()}
    for i,v in ipairs(a) do a[i]=round(v) end
    return a
end
local settings=safe(function() return UserSettings():GetService("UserGameSettings") end)
local phases={"Parado","Andar sem sprint","Correr com sprint","Soltar movimento","Shift Lock e virar","Pulo parado","Pulo correndo","Trecho de parkour"}
local phase=1
local allowed={W=true,A=true,S=true,D=true,Up=true,Down=true,Left=true,Right=true,Space=true,LeftShift=true,RightShift=true,LeftControl=true,RightControl=true}
local screen=Instance.new("ScreenGui")
screen.Name="EB_PhysicsDiagnostic"
screen.ResetOnSpawn=false
screen.DisplayOrder=110
screen.Parent=gui
local panel=Instance.new("TextLabel")
panel.Size=UDim2.fromOffset(345,65)
panel.Position=UDim2.fromOffset(18,95)
panel.BackgroundColor3=Color3.fromRGB(12,12,14)
panel.TextColor3=Color3.fromRGB(230,213,177)
panel.TextSize=14
panel.Font=Enum.Font.GothamMedium
panel.TextWrapped=true
panel.Text="EB Physics | F6 iniciar | F7 próxima etapa | F8 salvar"
panel.Parent=screen
local corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,10)
corner.Parent=panel

local report
local start
local active=false
local all={}
local capture={}
local lastSample=0
local lastPerf=0
local renderCount,renderTime,maxFrame,physicsCount,physicsTime=0,0,0,0,0
local mouseX,mouseY=0,0
local lastProps=""
local lastState=""
local pressed={}
local function timeMs()
    return math.round((os.clock()-start)*1000)
end
local function observe(signal,fn)
    local c=signal:Connect(fn)
    table.insert(capture,c)
end
local function event(kind,fields)
    if not active or #report.events>=10000 then return end
    local e=fields or {}
    e.t=timeMs()
    e.phase=phase
    e.kind=kind
    table.insert(report.events,e)
end
local function config(h)
    return {walkSpeed=h.WalkSpeed,jumpPower=h.JumpPower,jumpHeight=h.JumpHeight,useJumpPower=h.UseJumpPower,hipHeight=h.HipHeight,autoRotate=h.AutoRotate,maxSlopeAngle=h.MaxSlopeAngle,cameraOffset=vec(h.CameraOffset),gravity=workspace.Gravity,mouseBehavior=UIS.MouseBehavior.Name,mouseDeltaSensitivity=UIS.MouseDeltaSensitivity,gameSensitivity=safe(function() return settings.MouseSensitivity end)}
end
local function export()
    local ok,json=pcall(function() return Http:JSONEncode(report) end)
    if not ok then panel.Text="Falha ao gerar JSON"; return end
    local filename="EB_Physics_Log.json"
    if type(writefile)=="function" then
        local wrote=pcall(writefile,filename,json)
        if wrote then panel.Text="Salvo: "..filename; print("[EB Physics] "..filename); return end
    end
    if type(setclipboard)=="function" then
        local copied=pcall(setclipboard,json)
        if copied then panel.Text="JSON copiado. Salve como "..filename; return end
    end
    local chunk=5000
    for i=1,#json,chunk do
        print(string.format("[EB Physics %d/%d] ",math.floor((i-1)/chunk)+1,math.ceil(#json/chunk))..json:sub(i,i+chunk-1))
    end
    panel.Text="Relatório no console F9"
end
local function stop(reason)
    if not active then return end
    event("stop",{reason=reason})
    active=false
    for _,c in ipairs(capture) do c:Disconnect() end
    table.clear(capture)
    report.durationMs=timeMs()
    report.sampleCount=#report.samples
    report.eventCount=#report.events
    export()
end
local function begin()
    if active then return end
    local char=player.Character
    local h=char and char:FindFirstChildOfClass("Humanoid")
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not h or not root then panel.Text="Personagem indisponível"; return end
    phase=1
    start=os.clock()
    lastSample=-100
    lastPerf=0
    renderCount,renderTime,maxFrame,physicsCount,physicsTime=0,0,0,0,0
    mouseX,mouseY=0,0
    lastProps=""
    lastState=""
    table.clear(pressed)
    report={version="EB_Physics/1.0",placeId=game.PlaceId,phases=phases,initial=config(h),samples={},events={},performance={},schema={"tMs","phase","rootPose","linearVelocity","angularVelocity","moveDirection","state","floorMaterial","walkSpeed","cameraPose","mouseBehavior","mouseDeltaX","mouseDeltaY","physicsDtMs","cameraOffset"}}
    active=true
    event("phase_start",{label=phases[phase]})
    observe(UIS.InputBegan,function(input,processed)
        local key=input.KeyCode.Name
        if allowed[key] and not processed and not UIS:GetFocusedTextBox() and not pressed[key] then
            pressed[key]=true
            event("movement_down",{key=key})
        end
    end)
    observe(UIS.InputEnded,function(input)
        local key=input.KeyCode.Name
        if pressed[key] then pressed[key]=nil; event("movement_up",{key=key}) end
    end)
    observe(UIS.WindowFocusReleased,function()
        table.clear(pressed)
        event("focus_lost")
    end)
    observe(UIS.WindowFocused,function() event("focus_gained") end)
    observe(h.StateChanged,function(a,b) event("state",{from=a.Name,to=b.Name}) end)
    observe(UIS.JumpRequest,function()
        if not UIS:GetFocusedTextBox() then event("jump_request") end
    end)
    observe(Run.PreRender,function(dt)
        renderCount+=1
        renderTime+=dt
        maxFrame=math.max(maxFrame,dt)
        if not UIS:GetFocusedTextBox() and UIS.MouseBehavior~=Enum.MouseBehavior.Default then
            local d=UIS:GetMouseDelta()
            mouseX+=d.X
            mouseY+=d.Y
        end
    end)
    observe(Run.PostSimulation,function(dt)
        if not active then return end
        if player.Character~=char or not root.Parent or h.Health<=0 then stop("character_changed"); return end
        physicsCount+=1
        physicsTime+=dt
        local t=timeMs()
        if t>=180000 or #report.samples>=5500 then stop("limit"); return end
        if t-lastSample>=33 then
            lastSample=t
            local cam=workspace.CurrentCamera
            table.insert(report.samples,{t,phase,pose(root.CFrame),vec(root.AssemblyLinearVelocity),vec(root.AssemblyAngularVelocity),vec(h.MoveDirection),h:GetState().Name,h.FloorMaterial.Name,h.WalkSpeed,cam and pose(cam.CFrame) or false,UIS.MouseBehavior.Name,round(mouseX),round(mouseY),round(dt*1000),vec(h.CameraOffset)})
            mouseX,mouseY=0,0
            local p=config(h)
            local fingerprint=table.concat({tostring(p.walkSpeed),tostring(p.jumpPower),tostring(p.jumpHeight),tostring(p.useJumpPower),tostring(p.autoRotate),p.mouseBehavior,tostring(p.mouseDeltaSensitivity),tostring(p.gameSensitivity),table.concat(p.cameraOffset,",")},"|")
            if fingerprint~=lastProps then
                lastProps=fingerprint
                event("config_change",p)
            end
            local state=h:GetState().Name.."/"..h.FloorMaterial.Name
            if state~=lastState then lastState=state; event("contact",{state=h:GetState().Name,material=h.FloorMaterial.Name}) end
        end
        if t-lastPerf>=1000 then
            lastPerf=t
            local ping=safe(function() return round(player:GetNetworkPing()*1000) end)
            local fps=renderTime>0 and round(renderCount/renderTime) or 0
            table.insert(report.performance,{t=t,phase=phase,pingRttMs=ping,fps=fps,maxFrameMs=round(maxFrame*1000),physicsSteps=physicsCount,physicsDtTotal=round(physicsTime)})
            panel.Text=string.format("%d/8 • %s | %.0f FPS\nF7 próxima | F8 salvar",phase,phases[phase],fps)
            renderCount,renderTime,maxFrame,physicsCount,physicsTime=0,0,0,0,0
        end
    end)
    panel.Text="1/8 • Parado | F7 próxima | F8 salvar"
end
table.insert(all,UIS.InputBegan:Connect(function(input,processed)
    if processed or UIS:GetFocusedTextBox() then return end
    if input.KeyCode==Enum.KeyCode.F6 then begin()
    elseif input.KeyCode==Enum.KeyCode.F7 and active then
        if phase<#phases then phase+=1; event("phase_start",{label=phases[phase]}); panel.Text=phase.."/8 • "..phases[phase]
        else stop("all_phases") end
    elseif input.KeyCode==Enum.KeyCode.F8 then stop("manual") end
end))
table.insert(all,screen.Destroying:Connect(function()
    active=false
    for _,c in ipairs(capture) do c:Disconnect() end
    for _,c in ipairs(all) do c:Disconnect() end
end))
