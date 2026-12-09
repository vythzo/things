local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Http=game:GetService("HttpService")
local player=Players.LocalPlayer
local gui=player:WaitForChild("PlayerGui")
local old=gui:FindFirstChild("EB_Lab")
if old then old:Destroy() end

local function make(class,parent,props)
    local o=Instance.new(class)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end
local function round(v) return math.round(v*1000)/1000 end
local function vec(v) return {round(v.X),round(v.Y),round(v.Z)} end
local function pose(v)
    local a={v:GetComponents()}
    for i,n in ipairs(a) do a[i]=round(n) end
    return a
end
local function safe(fn)
    local ok,v=pcall(fn)
    if ok and v~=nil then return v end
    return false
end
local stages={
    {id="walk_a",text="Ande reto sem sprint por 3 s; solte a tecla.",seconds=6},
    {id="walk_b",text="Repita a caminhada e a parada.",seconds=6},
    {id="sprint_a",text="Corra reto com sprint por 3 s; depois pare.",seconds=6},
    {id="sprint_b",text="Repita a corrida e a parada.",seconds=6},
    {id="shiftlock",text="Ative/desative Shift Lock e vire a câmera.",seconds=8},
    {id="jump",text="Faça um pulo parado e um pulo correndo.",seconds=8}
}
local allowed={W=true,A=true,S=true,D=true,Up=true,Down=true,Left=true,Right=true,Space=true,LeftShift=true,RightShift=true,LeftControl=true,RightControl=true}
local keys={}
local ui=make("ScreenGui",gui,{Name="EB_Lab",ResetOnSpawn=false,DisplayOrder=110})
local panel=make("Frame",ui,{Size=UDim2.fromOffset(330,200),Position=UDim2.fromOffset(20,110),BackgroundColor3=Color3.fromRGB(10,10,12),BorderSizePixel=0})
make("UICorner",panel,{CornerRadius=UDim.new(0,12)})
local function label(text,y,h,size)
    return make("TextLabel",panel,{Text=text,Position=UDim2.fromOffset(14,y),Size=UDim2.fromOffset(302,h),BackgroundTransparency=1,TextColor3=Color3.fromRGB(230,222,204),Font=Enum.Font.GothamMedium,TextSize=size,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left})
end
label("EB / LAB 2.0",8,26,16)
local instruction=label("",37,50,13)
local stats=label("",88,24,12)
local function button(text,x,y,w)
    local o=make("TextButton",panel,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,32),BackgroundColor3=Color3.fromRGB(35,35,38),TextColor3=Color3.fromRGB(238,232,219),Font=Enum.Font.GothamMedium,TextSize=12,BorderSizePixel=0})
    make("UICorner",o,{CornerRadius=UDim.new(0,7)})
    return o
end
local start=button("Iniciar teste",14,119,148)
local retry=button("Refazer último",168,119,148)
local save=button("Salvar relatório",14,157,148)
local close=button("Fechar",168,157,148)
local report={version="EB_Lab/2.0",placeId=game.PlaceId,stages={},schema={"tMs","simulationDtMs","rootPose","velocity","moveDirection","state","floor","walkSpeed","jumpPower","jumpHeight","useJumpPower","mouseBehavior","cameraPose","cameraOffset","autoRotate","mouseDeltaSensitivity","gameSensitivity","gravity","pingMs","keys","preVelocity","preMoveDirection"}}
local stage=1
local rec=nil
local counting=false
local alive=true
local generation=0
local con={}
local function connect(signal,fn)
    local c=signal:Connect(fn)
    table.insert(con,c)
    return c
end
local function refresh()
    if not alive then return end
    if rec then return end
    if stage>#stages then
        instruction.Text="Testes concluídos. Salve o relatório."
        stats.Text=#report.stages.."/"..#stages.." testes"
        start.Text="Concluído"
    else
        instruction.Text=stages[stage].text
        stats.Text=stage.."/"..#stages.." • "..stages[stage].id
        start.Text="Iniciar teste"
    end
end
local function elapsed(r) return math.max(0,math.round((os.clock()-r.started)*1000)) end
local function add(kind,fields)
    local r=rec
    if not r or #r.events>=3000 then return end
    local e=fields or {}
    e.t=elapsed(r)
    e.kind=kind
    table.insert(r.events,e)
end
local function finish(reason)
    local r=rec
    if not r then return end
    add("stop",{reason=reason})
    rec=nil
    local result={id=r.id,durationMs=elapsed(r),reason=reason,samples=r.samples,events=r.events,performance=r.performance}
    if reason=="complete" then
        report.stages[stage]=result
        stage+=1
    else
        stats.Text="Teste interrompido: "..reason
        instruction.Text="Repita a etapa: "..stages[stage].text
        start.Text="Iniciar teste"
        return
    end
    refresh()
end
local function begin()
    if rec or counting or stage>#stages then return end
    local char=player.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health<=0 then stats.Text="Personagem indisponível"; return end
    counting=true
    generation+=1
    local token=generation
    task.spawn(function()
        for i=3,1,-1 do
            if not alive or token~=generation then return end
            stats.Text="Comece em "..i
            task.wait(1)
        end
        if not alive or token~=generation then return end
        counting=false
        if player.Character~=char or not root.Parent or hum.Health<=0 then refresh(); return end
        table.clear(keys)
        if not UIS:GetFocusedTextBox() then
            for _,input in ipairs(UIS:GetKeysPressed()) do
                local key=input.KeyCode.Name
                if allowed[key] then keys[key]=true end
            end
        end
        rec={id=stages[stage].id,seconds=stages[stage].seconds,started=os.clock(),char=char,hum=hum,root=root,samples={},events={},performance={},renderCount=0,renderDt=0,largestFrame=0,nextPerf=0,nextUI=0,preV=false,preMove=false,ping=false,lastConfig=""}
        add("start")
        start.Text="Gravando..."
    end)
end
connect(UIS.InputBegan,function(input,processed)
    local key=input.KeyCode.Name
    if not rec or not allowed[key] or UIS:GetFocusedTextBox() then return end
    keys[key]=true
    add("key_down",{key=key,processed=processed})
end)
connect(UIS.InputEnded,function(input,processed)
    local key=input.KeyCode.Name
    if not rec or not keys[key] then return end
    keys[key]=nil
    add("key_up",{key=key,processed=processed})
end)
connect(UIS.WindowFocusReleased,function()
    if rec then table.clear(keys); finish("foco perdido") end
end)
connect(Run.PreRender,function(dt)
    if not rec then return end
    rec.renderCount+=1
    rec.renderDt+=dt
    rec.largestFrame=math.max(rec.largestFrame,dt)
end)
connect(Run.PreSimulation,function()
    local r=rec
    if not r or not r.root.Parent or not r.hum.Parent then return end
    r.preV=vec(r.root.AssemblyLinearVelocity)
    r.preMove=vec(r.hum.MoveDirection)
end)
connect(Run.PostSimulation,function(dt)
    local r=rec
    if not r then return end
    if player.Character~=r.char or not r.root.Parent or r.hum.Health<=0 then finish("personagem mudou"); return end
    local t=elapsed(r)
    local h,root=r.hum,r.root
    local camera=workspace.CurrentCamera
    if t>=r.nextPerf then
        r.ping=safe(function() return round(player:GetNetworkPing()*1000) end)
        table.insert(r.performance,{t=t,pingMs=r.ping,fps=r.renderDt>0 and round(r.renderCount/r.renderDt) or 0,maxFrameMs=round(r.largestFrame*1000)})
        r.renderCount,r.renderDt,r.largestFrame=0,0,0
        r.nextPerf=t+500
    end
    local pressed={}
    if not UIS:GetFocusedTextBox() then
        for k in pairs(keys) do table.insert(pressed,k) end
        table.sort(pressed)
    end
    local sensitivity=safe(function() return UserSettings():GetService("UserGameSettings").MouseSensitivity end)
    table.insert(r.samples,{t,round(dt*1000),pose(root.CFrame),vec(root.AssemblyLinearVelocity),vec(h.MoveDirection),h:GetState().Name,h.FloorMaterial.Name,h.WalkSpeed,h.JumpPower,h.JumpHeight,h.UseJumpPower,UIS.MouseBehavior.Name,camera and pose(camera.CFrame) or false,vec(h.CameraOffset),h.AutoRotate,UIS.MouseDeltaSensitivity,sensitivity,workspace.Gravity,r.ping,pressed,r.preV,r.preMove})
    local cfg=tostring(h.WalkSpeed).."/"..UIS.MouseBehavior.Name.."/"..tostring(h.AutoRotate)
    if cfg~=r.lastConfig then
        r.lastConfig=cfg
        add("config",{walkSpeed=h.WalkSpeed,mouseBehavior=UIS.MouseBehavior.Name,autoRotate=h.AutoRotate})
    end
    if t>=r.nextUI then
        stats.Text=string.format("%.1f / %d s • %d amostras",t/1000,r.seconds,#r.samples)
        r.nextUI=t+200
    end
    if t>=r.seconds*1000 then finish("complete")
    elseif #r.samples>=15000 then finish("limite de amostras") end
end)
connect(start.Activated,begin)
connect(retry.Activated,function()
    if rec or counting then return end
    if stage>1 then stage-=1; report.stages[stage]=nil; refresh() end
end)
connect(save.Activated,function()
    if rec or counting then return end
    if #report.stages==0 then stats.Text="Conclua um teste primeiro"; return end
    local ok,json=pcall(function() return Http:JSONEncode(report) end)
    if not ok then stats.Text="Erro no JSON"; return end
    local name="EB_Lab_Log.json"
    if type(writefile)=="function" and pcall(writefile,name,json) then
        stats.Text="Salvo: "..name
    elseif type(setclipboard)=="function" and pcall(setclipboard,json) then
        stats.Text="JSON copiado para a área de transferência"
    else
        local size=6000
        for i=1,#json,size do
            print("[EB LAB] "..math.floor((i-1)/size+1)..": "..json:sub(i,i+size-1))
        end
        stats.Text="JSON disponível no console F9"
    end
end)
connect(close.Activated,function() ui:Destroy() end)
connect(ui.Destroying,function()
    alive=false
    generation+=1
    rec=nil
    for _,c in ipairs(con) do c:Disconnect() end
end)
refresh()
