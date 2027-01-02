-- [JM-DOC] JAMERSON MENU 245 | GUIA DE MANUTENÇÃO (PT-BR)
-- [JM-DOC] Este arquivo reúne UI, serviços, estado, gravações e módulos do menu.
-- [JM-DOC] ÍNDICE: use Ctrl+F e pesquise [JM-01] até [JM-36].
-- [JM-DOC] [JM-01] INICIALIZAÇÃO
-- [JM-DOC] [JM-02] PREFERÊNCIAS
-- [JM-DOC] [JM-03] INTERFACE BASE
-- [JM-DOC] [JM-04] TELA DE CARREGAMENTO
-- [JM-DOC] [JM-05] RODAPÉ E CRIAÇÃO DE PÁGINAS
-- [JM-DOC] [JM-06] OTIMIZAÇÃO: CONTROLES
-- [JM-DOC] [JM-07] TAS: VALIDAÇÕES BÁSICAS
-- [JM-DOC] [JM-08] OTIMIZAÇÃO: RENDERIZAÇÃO
-- [JM-DOC] [JM-09] OTIMIZAÇÃO: EFEITOS
-- [JM-DOC] [JM-10] OTIMIZAÇÃO: JOGADORES E CLONES
-- [JM-DOC] [JM-11] INTERFACE: HOVER E ESTATÍSTICAS
-- [JM-DOC] [JM-12] TAS: ESTADO E CAPTURA
-- [JM-DOC] [JM-13] TAS: ANIMAÇÕES
-- [JM-DOC] [JM-14] TAS: MARCADORES E CICLO DE VIDA
-- [JM-DOC] [JM-15] TAS: GRAVAÇÃO E LINHA DO TEMPO
-- [JM-DOC] [JM-16] TAS: PERCURSOS
-- [JM-DOC] [JM-17] TAS: FANTASMA
-- [JM-DOC] [JM-18] TAS: ARMAZENAMENTO
-- [JM-DOC] [JM-19] ENCERRAMENTO E COMPONENTES
-- [JM-DOC] [JM-20] INTERFACE: TRANSIÇÕES
-- [JM-DOC] [JM-21] INTERFACE: MODO MINIMIZADO
-- [JM-DOC] [JM-21B] CONFIGURAÇÕES DA INTERFACE
-- [JM-DOC] [JM-22] MENU LATERAL
-- [JM-DOC] [JM-27] SWITCH PADRÃO
-- [JM-DOC] [JM-23] OUTROS: CHAT LOGS
-- [JM-DOC] [JM-23B] OUTROS: BLOCO DE NOTAS
-- [JM-DOC] [JM-24] OUTROS: FREECAM
-- [JM-DOC] [JM-24A] OUTROS: ANTI AFK
-- [JM-DOC] [JM-24B] OUTROS: FAST TYPE
-- [JM-DOC] [JM-25] TAS: CONTROLES RÁPIDOS
-- [JM-DOC] [JM-26] TAS: BIBLIOTECA
-- [JM-DOC] [JM-28] CombatE: ASSISTÊNCIA PVP
-- [JM-DOC] [JM-29] PARKOUR: AUTO TIMER
-- [JM-DOC] [JM-30] PARKOUR: AUTO SELEÇÃO
-- [JM-DOC] [JM-31] PARKOUR E CONFIGURAÇÕES
-- [JM-DOC] [JM-32] TAS: ORIENTAÇÃO
-- [JM-DOC] [JM-33] VOLVER'S
-- [JM-DOC] [JM-34] EXERCÍCIOS
-- [JM-DOC] [JM-35] ARRASTE DA JANELA PRINCIPAL
-- [JM-DOC] [JM-36] CICLO DE ATUALIZAÇÃO
-- [JM-DOC] CONVENÇÕES: ui guarda referências e funções compartilhadas; local limita o escopo.
-- [JM-DOC] Posições e dimensões de GUI são coordenadas lógicas em pixels, antes da UIScale.
-- [JM-DOC] Studs são unidades do mundo 3D; tempos geralmente usam segundos, salvo rótulo explícito.
-- [JM-DOC] connect registra conexões para limpeza; ui.tween organiza animações por canal.
-- [JM-DOC] Os blocos do/end separam responsabilidades e ajudam a limitar variáveis locais.
-- [JM-DOC] Comentários explicam a estrutura atual; não substituem teste no Roblox Studio.
-- [JM-DOC] =============================================================
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-01] INICIALIZAÇÃO
-- [JM-DOC] Serviços do Roblox, jogador local e PlayerGui. Remove instâncias antigas antes de criar o menu atual.
-- [JM-DOC] =============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- [JM-DOC] Nomes de interfaces antigas reconhecidas durante a inicialização.
local oldNames = {
    TASPhysicalV5LocalUI = true, TASPhysicalV6UI = true, TASPhysicalV7UI = true,
    TASPhysicalV8UI = true, TASPhysicalV9UI = true, TASPhysicalV91UI = true,
    TASRecorderGUI = true, TASFrameV10UI = true, TASFrameV101UI = true, TASFrameV102UI = true, TASFrameV103UI = true, TASFrameV104UI = true, TASFrameV105UI = true, TASFrameV106UI = true, TASFrameV107UI = true, TASFrameV108UI = true, TASFrameV109UI = true, TASFrameV1010UI = true, TASFrameV1011UI = true, TASFrameV1012UI = true, TASFrameV1013UI = true, EB_AutoQTE = true, EBUnifiedUI = true, TASReplayStudio = true,
    TASReplayPublished = true, TASReplay = true
}
for _, old in ipairs(playerGui:GetChildren()) do
    if old:IsA("ScreenGui") and oldNames[old.Name] then
        local cleanup = old:FindFirstChild("TASCleanup")
        if cleanup and cleanup:IsA("BindableFunction") then
            -- Mantém o identificador do protocolo da 227 para proteger rascunhos ao atualizar.
            local ok,result=pcall(function() return cleanup:Invoke("Jamerson227") end)
            if ok and result=="TAS_BUSY" then return end
        end
        old:Destroy()
    end
end
local stale = workspace:FindFirstChild("TASV8_StartPoint")
if stale and stale:IsA("Folder") then stale:Destroy() end

-- [JM-DOC] Interface raiz desta execução; não reinicia automaticamente ao respawn.
local gui = Instance.new("ScreenGui")
gui.Name = "EBUnifiedUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = playerGui
local panel = Instance.new("Frame")
local ui = {tweenService=game:GetService("TweenService"), full=Vector2.new(756,520), page=nil, tweens={}}
ui.version="241"
ui.sessionStarted=os.clock()
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-02] PREFERÊNCIAS
-- [JM-DOC] Valores padrão, validação e persistência das configurações locais. Alterações de interface não devem mudar os tipos desses valores.
-- [JM-DOC] =============================================================
do
    local path="Jamerson_Menu_Preferences.json"
    local defaults={profile=4,sceneLevel=4,playerLevel=7,hidePlayers=false,removeClones=false,simplifyClones=false,particles=true,snow=true,wind=true,transparency=true,postFX=true,liteMode=true,autoTimer=false,autoTimerMessage=false,autoTimerDelayMs=0,autoTimerMessageDelayMs=0,autoSelection=false,autoSelectionVariant=1,autoExercise=false,autoActivateExercise=false,exerciseType="Polichinelos",exerciseDelay=140,exerciseLimit=0,CombatAimbot=false,CombatNearest=false,CombatIgnoreTeam=false,CombatNearestKey="",CombatIgnoreTeamKey="",CombatClearSight=true,CombatOverlay=false,CombatMode="Hold",CombatKey="MouseButton2",CombatPart="Head",CombatMaxRange=500,CombatTrackingTenths=6,CombatSwitchDelayTenths=5,CombatSelectedUserId="",CombatAimToggleKey="",CombatOverlayToggleKey="",CombatPickKey="",CombatHitboxSize=10,CombatHitboxPart="HumanoidRootPart",CombatHitboxVisuals=true,CombatHitboxToggleKey="",CombatHitboxPanelKey="KeypadMultiply",
        antiAFK=false,fastTypePhrases="",
        scaleCommandEnabled=false,scaleCommands="",
        titleSection="Xerife",titleMode="Escala",titleColorFrom="1",titleColorTo="",
        titleNumberColors="",titleStart="1",titleStep="1",titleDigits="2",titleScaleEnd="1000",
        tafPrefix=";",tafColor="Padrão",tafTarget="me",tafRole="XERIFE",tafEnding="!",tafUser="",
        CombatHitboxHeadSize=4,CombatHitboxColor="6EE1FF",CombatHitboxColorKey="",CombatHitboxEnabled=false,CombatHitboxUserId="",CombatHitboxPage=false,
        CombatHitboxIndividual=false,CombatHitboxIndividualKey="",CombatHitboxPlayersKey="",CombatHitboxNextKey="",CombatHitboxAllKey="",CombatHitboxVisualsKey="",CombatHitboxPartKey=""}
    ui.exerciseTypes={"Polichinelos","Flexões","BarraFixa"}
    ui.HitboxParts={"Head","HumanoidRootPart"}
    ui.hitboxSizeLimits={Head=6.3,HumanoidRootPart=10}
    -- Estas preferências podem ser restauradas sem alterar os recursos de jogo.
    ui.interfaceDefaults={
        miniStyle=1,miniHover=true,miniSize=100,miniAlpha=12,hoverDelay=0,
        lockMini=false,saveMini=false,miniX=5000,miniY=-1,
        menuScale=100,menuAlpha=17,motionSpeed=100,menuKey="G",hideKey="",
        startMini=true,rememberTab=false,lastTab="Home",settingsSection=1,
        alertsOnly=false,toastCorner=4,toastSeconds=4,toastAlpha=4
    }
    for key,value in pairs(ui.interfaceDefaults) do defaults[key]=value end
    local values=table.clone(defaults)
    local ranges={
        miniStyle={1,5},miniSize={50,150},miniAlpha={0,80},hoverDelay={0,1500},
        miniX={0,10000},miniY={-1,10000},menuScale={70,130},menuAlpha={0,80},
        motionSpeed={50,200},settingsSection={1,4},toastCorner={1,4},toastSeconds={2,10},toastAlpha={0,80},
        profile={1,4},sceneLevel={1,14},playerLevel={1,14},autoSelectionVariant={1,4},autoTimerDelayMs={0,5000},autoTimerMessageDelayMs={0,5000},exerciseDelay={0,2000},exerciseLimit={0,999999},CombatMaxRange={50,2000},CombatTrackingTenths={1,10},CombatSwitchDelayTenths={0,50}}
    local available=type(readfile)=="function" and type(writefile)=="function"
    local dirty=false
    local queued=false
    -- [JM-DOC] Valida o tipo e a faixa de uma preferência antes de aceitá-la.
    local function normalize(key,value)
        local default=defaults[key]
        if type(value)~=type(default) then return default end
        if key=="lastTab" and value=="TAF" then return "Others" end
        if key=="exerciseType" and not table.find(ui.exerciseTypes,value) then return default end
        if key=="CombatHitboxColor" and not value:match("^%x%x%x%x%x%x$") then return default end
        if key=="CombatHitboxPart" and not table.find(ui.HitboxParts,value) then return default end
        if type(default)=="number" then
            if value~=value or value==math.huge or value==-math.huge then return default end
            if key=="CombatHitboxSize" or key=="CombatHitboxHeadSize" then
                local limit=key=="CombatHitboxHeadSize" and ui.hitboxSizeLimits.Head or ui.hitboxSizeLimits.HumanoidRootPart
                return value>0 and math.min(value,limit) or default
            end
            local range=ranges[key]
            return math.clamp(math.floor(value+0.5),range[1],range[2])
        end
        return value
    end
    -- Quando não há armazenamento em arquivo, preserva a sessão no PlayerGui.
    local sessionKey="JamersonMenuPreferences"
    do
        local ok,data=pcall(function()
            local raw=available and readfile(path) or playerGui:GetAttribute(sessionKey)
            return HttpService:JSONDecode(raw)
        end)
        if ok and type(data)=="table" then
            for key in pairs(defaults) do
                local value=data[key]
                if key=="sceneLevel" and value==nil and type(data.renderLevel)=="number" then
                    value=math.clamp(data.renderLevel,1,11)+3
                elseif key=="CombatHitboxHeadSize" and value==nil and data.CombatHitboxPart=="Head" then
                    -- Preferências antigas guardavam um único tamanho para as duas partes.
                    value=data.CombatHitboxSize
                end
                values[key]=normalize(key,value)
            end
            -- Importa apenas uma regra antiga que o jogador já tinha ativado.
            if data.scaleCommands==nil and values.scaleCommandEnabled then
                local n=tonumber(data.scaleCommandNumber)
                local raw=type(data.scaleCommandName)=="string" and data.scaleCommandName or ""
                local prefix=values.tafPrefix
                local cmd=raw:match("^%s*(.-)%s*$"):gsub("%s+pessoa$","")
                if prefix:find("[^%w_%-]") and cmd:sub(1,#prefix)==prefix then cmd=cmd:sub(#prefix+1) end
                if n and n>=1 and n<=1000 and n%1==0 and cmd:match("^[%w_%-]+$") and not prefix:find("%c") then
                    values.scaleCommands=string.format("%d %s%s pessoa",n,prefix,cmd)
                end
            end
        end
    end
    ui.preferences=values
    ui.flushPreferences=function()
        if not dirty then return end
        local ok,err=pcall(function()
            local raw=HttpService:JSONEncode(values)
            if available then writefile(path,raw) else playerGui:SetAttribute(sessionKey,raw) end
        end)
        if ok then dirty=false else warn("[Jamerson] Não foi possível salvar preferências: "..tostring(err)) end
    end
    ui.savePreference=function(key,value)
        if defaults[key]==nil then return end
        local nextValue=normalize(key,value)
        if values[key]==nextValue then return end
        values[key]=nextValue
        dirty=true
        if not queued then
            queued=true
            task.delay(0.35,function()
                queued=false
                ui.flushPreferences()
            end)
        end
    end
    gui.Destroying:Connect(ui.flushPreferences)
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-03] INTERFACE BASE
-- [JM-DOC] Contagem de execuções da sessão, animações, painel, dimensões e componentes reutilizáveis.
-- [JM-DOC] =============================================================
do
    local job=tostring(game.JobId)
    local previous=playerGui:GetAttribute("JamersonExecServer")
    local count=playerGui:GetAttribute("JamersonExecCount")
    ui.serverExecutions=previous==job and type(count)=="number" and count+1 or 1
    playerGui:SetAttribute("JamersonExecServer",job)
    playerGui:SetAttribute("JamersonExecCount",ui.serverExecutions)
end
do
    local allowed={Insert=true,Home=true,End=true,PageUp=true,PageDown=true,RightShift=true,RightAlt=true}
    local bindings={"CombatKey","CombatAimToggleKey","CombatNearestKey","CombatIgnoreTeamKey","CombatOverlayToggleKey","CombatPickKey","CombatHitboxToggleKey","CombatHitboxPanelKey",
        "CombatHitboxColorKey","CombatHitboxIndividualKey","CombatHitboxPlayersKey","CombatHitboxNextKey","CombatHitboxAllKey","CombatHitboxVisualsKey","CombatHitboxPartKey"}
    function ui.validMenuKey(name)
        if name=="G" then return true end
        if not (allowed[name] or name:match("^[A-Z]$") or name:match("^F[2-8]$")) then return false end
        for _,key in ipairs(bindings) do
            if ui.preferences[key]==name then return false end
        end
        return true
    end
    if not ui.validMenuKey(ui.preferences.menuKey) then ui.savePreference("menuKey","G") end
    local hide=ui.preferences.hideKey
    if hide~="" and (hide==ui.preferences.menuKey or not ui.validMenuKey(hide)) then
        ui.savePreference("hideKey","")
    end
end
function ui.motion(seconds)
    return seconds*100/ui.preferences.motionSpeed
end
-- [JM-DOC] Cria uma animação de propriedades; o canal permite cancelar a animação anterior do mesmo elemento.
function ui.tween(obj, duration, props, channel)
    if ui.optimizationLiteMode then duration=math.min(duration,0.03) end
    if channel and ui.tweens[channel] then ui.tweens[channel]:Cancel() end
    local t = ui.tweenService:Create(obj,TweenInfo.new(ui.motion(duration),Enum.EasingStyle.Quint,Enum.EasingDirection.Out),props)
    if channel then ui.tweens[channel]=t end
    t:Play()
    return t
end
panel.Size = UDim2.fromOffset(ui.full.X,ui.full.Y)
panel.AnchorPoint=Vector2.new(0.5,0.5)
panel.Position = UDim2.fromScale(0.5,0.5)
panel.BackgroundColor3 = Color3.fromRGB(255,255,255)
panel.BackgroundTransparency = ui.preferences.menuAlpha/100
panel.BorderSizePixel = 0
panel.ClipsDescendants = true
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
local panelGradient=Instance.new("UIGradient",panel)
panelGradient.Rotation=125
panelGradient.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(8,8,8)),ColorSequenceKeypoint.new(0.55,Color3.fromRGB(19,19,19)),ColorSequenceKeypoint.new(1,Color3.fromRGB(39,39,39))})
local outline = Instance.new("UIStroke", panel)
outline.Color = Color3.fromRGB(255,255,255)
outline.Thickness = 1.5
outline.Transparency = 0.12
do
    local edgeGradient=Instance.new("UIGradient")
    edgeGradient.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(64,64,64)),
        ColorSequenceKeypoint.new(0.65,Color3.fromRGB(64,64,64)),
        ColorSequenceKeypoint.new(0.82,Color3.fromRGB(130,130,130)),
        ColorSequenceKeypoint.new(0.95,Color3.fromRGB(255,255,255)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))
    })
    edgeGradient.Rotation=0
    edgeGradient.Parent=outline
    local edgeTween=ui.tweenService:Create(edgeGradient,TweenInfo.new(9,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1,false),{Rotation=360})
    gui.Destroying:Connect(function() edgeTween:Cancel() end)
    edgeTween:Play()
end
ui.scale=Instance.new("UIScale",panel)
-- [JM-DOC] Ajusta o tamanho/posição do painel à área disponível na tela.
function ui.fit()
    local camera=workspace.CurrentCamera
    if camera then
        local v=camera.ViewportSize
        local size=gui.AbsoluteSize
        if size.X>0 and size.Y>0 then v=Vector2.new(math.min(v.X,size.X),math.min(v.Y,size.Y)) end
        local fit=math.max(0.1,math.min((v.X-24)/ui.full.X,(v.Y-32)/ui.full.Y))
        ui.screenScale=math.min(1,fit)
        ui.scale.Scale=math.min(ui.preferences.menuScale/100,fit)
        if ui.fitMini then ui.fitMini() end
        if ui.keepPanelInside then ui.keepPanelInside() end
    end
end
ui.fit()
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(ui.fit)
if workspace.CurrentCamera then
    local fitConnection=workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(ui.fit)
    gui.Destroying:Connect(function() fitConnection:Disconnect() end)
end
ui.contentHover={}
-- [JM-DOC] Fábrica de Frame: x/y indicam posição, w/h dimensões, radius arredondamento e border a borda opcional.
function ui.surface(parent,x,y,w,h,color,radius,border)
    local f=Instance.new("Frame",parent)
    f.Position=UDim2.fromOffset(x,y)
    f.Size=UDim2.fromOffset(w,h)
    f.BackgroundColor3=color or Color3.fromRGB(26,26,26)
    if border then f.BackgroundTransparency=0.24 end
    f.BorderSizePixel=0
    if radius then Instance.new("UICorner",f).CornerRadius=UDim.new(0,radius) end
    if border then
        local st=Instance.new("UIStroke",f)
        st.Color=Color3.fromRGB(47,47,51)
        st.Transparency=0.25
        local ancestor=parent
        while ancestor and ancestor~=panel do
            if ancestor:GetAttribute("JamersonContentPage") then
                table.insert(ui.contentHover,{frame=f,stroke=st,hovered=false})
                break
            end
            ancestor=ancestor.Parent
        end
    end
    return f
end
-- [JM-DOC] Fábrica de TextLabel. Retorna o objeto para permitir ajustes específicos após sua criação.
local function label(text, x, y, w, h, size, color, parent)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Position = UDim2.fromOffset(x, y)
    l.Size = UDim2.fromOffset(w, h)
    l.Font = Enum.Font.GothamMedium
    l.TextSize = size
    l.TextColor3 = color or Color3.fromRGB(238, 238, 240)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = text
    l.TextTruncate = Enum.TextTruncate.AtEnd
    l.Parent = parent or panel
    return l
end
local function addDropdownIcon(button,list,padText)
    local inset=16
    if padText then
        local pad=Instance.new("UIPadding",button)
        pad.PaddingLeft=UDim.new(0,26)
        pad.PaddingRight=UDim.new(0,26)
        button.TextTruncate=Enum.TextTruncate.AtEnd
        inset=inset-26
    end
    local icon=Instance.new("Frame",button)
    icon.Name="ExpandIcon"
    icon.AnchorPoint=Vector2.new(0.5,0.5)
    icon.Position=UDim2.new(1,-inset,0.5,0)
    icon.Size=UDim2.fromOffset(12,12)
    icon.BackgroundTransparency=1
    icon.ZIndex=button.ZIndex+1
    for i=1,2 do
        local line=Instance.new("Frame",icon)
        line.AnchorPoint=Vector2.new(0.5,0.5)
        line.Position=UDim2.fromOffset(i==1 and 4 or 8,6)
        line.Size=UDim2.fromOffset(7,2)
        line.BackgroundColor3=Color3.fromRGB(156,156,163)
        line.BorderSizePixel=0
        line.Rotation=i==1 and 45 or -45
        line.ZIndex=icon.ZIndex
        Instance.new("UICorner",line).CornerRadius=UDim.new(0.5,0)
    end
    local function update()
        icon.Rotation=list.Visible and 180 or 0
    end
    list:GetPropertyChangedSignal("Visible"):Connect(update)
    update()
end
local muted = Color3.fromRGB(157, 157, 165)
ui.sidebar=ui.surface(panel,0,56,180,464,Color3.fromRGB(12,12,12),nil,false)
ui.sidebar.BackgroundTransparency=0.48
ui.divider=ui.surface(panel,179,56,1,464,Color3.fromRGB(43,43,47))
ui.art={}
ui.art.palette="f3e9f6d3c3dfc9a1daa799afab84c8b770dc8d70ad6a6b7ebe4bf18352afb737f68d33da6f49986d34a9474b4a45325f9529e67424c96428b16320b65424a34b26834e1ca1481c8b3e227b3e1c7c3c197d34196a3223462f1955242328221a394b139e3714772f16632f116b2a155a2814522615442710542114411f11401d103f1c12321b10331a0f341d0d42190d361a0840151028101110120c27130b2d100b260e0b1e120a2b0f0a200d0a1e0b0a130e09200b09170f062809081107060b"
ui.art.logo=[[
++++888888854133333300311444445558888888
+++8888885541333000vv0003331444555888888
+++88888541z0030vvqwqvvv0000144555458888
88888828521000w00wwuwuwww009914471155888
58888828854uVMVMVYMaMMMMVMiYd93144z15555
444588853vwYBGMBEJAGAEECJGECY90017sx2455
44411z0vunnVBGGBEGBBCEEDJXBEwvv033474554
45543omvuuuMEVEJGGJMGGGGEMGMwvq033z11z11
44421vvuunnNMNMTNMGJJGNNGMMMjknwv03vuv15
444440vvVGVCNEEFBECJCDECDJEDGGGMMwvuu088
31881109MCGBGEBCCECJCCDGCJBNECBDEwq02288
114+63pVJGGDGGGGGGDJGGGJGGGFGGGDGv286882
14116/uEDMJNJMNNMMGJMJJMGJNGGMJMEp814224
11zx488cUVXTSRIFFCCGPACGJEUXhZVVUnvvvv0v
00rf3vv1wjgQIIFFBGHOcHHBABBCITanuvvvvvvv
uuuwunuunhTKIIFCEecOOe/HAAAAFQWjuvvqq0vt
nknkjXgXhaTQKIFCMeHcexyOAAABCQghnqtvvtvv
bjjkjXWgaXgTQIICOeOxyy+OAAAABIghnxxvpqqv
ihnkijhhjagRQKIFeex/++/yBAAABLghnyxmbnuq
aannjXWgXaWQKICCyey////OAAAACLgirxijjkbn
bXakaWRRTWgRKIFC6ey//yyDAAAAFRgmxaWaaZak
iWWWWRRQQRdXKIFCOOceeyyyOAAFLghfohWWWXib
kbXTWLQLQZiWRIIBHeOeeeeeOBFRXXbmRQRWXZha
llkXWZRKIFLUXSMVPeOeOOOOOFIYVTUQQLRTTTXb
kkmbXbfQIIKRVPfNMeeeey//xLRUSLKRYTUURTib
lkkfiXlNLNIKcfVSNeyyey//xRRLLIKPVSXXXbik
mlidfYUYfUKPMRYVPeeyey//xRQKLLLUVcdVbklm
llpbXdbUNKRNIKLUceyyey+/fQQIRTSXYllcommo
llbhXTLKIKKKQKIIVeeyey//dKKKXTTXkmcudooo
pqlbaSRTRQRKKQQNUceOOOeeSKKRWWbdoooomoqt
sovpliiniahQKQRLReeDDDDDGULRTXiklooqtvtt
omqsqclbXhaRKQLQNyeDDHDDERSRSXblmoomqfrp
qssstcmiUUbbbVUSVyeeyyPJNSUVYbdfrrrrsfrt
qslmmnbYYddddiiYP/ey//6YYbddlmmofrrrsvss
ZZUXUSTTTTTTTRRRV/ye///bSXXYXWWXXXZZZZbk
baaXXWUTTTTTTTUXdy/e///lXXXWXWUWWWUUWXbk
mllbbhXXaXXXXXabdopf2+8xlkiiiZZbbibibikm
vvqmlliZbbiiblibbliorsssqplkkbbbbZbkupqv
0300tvukllllkkkbikkkltppssoomkiibbimv003
11z1zzvvvvvqqpmolklkmvqqqtttvtqvvqq00300
]]
ui.art.icons={
    Parkours="0000000000000000000000000000000000000000000bf666666666665000000ffffffffffffff700000ffffffffffffff800000ffffffffffffff800000ffffffffffffff800000ffffffffffffff800000ffffffffffffff800000ffffffffffffff800000ffffffffffffff700000ffb99999999998100000ff800000000000000000ff800000000000000000ff800000000000000000ff800000000000000000ff800000000000000000bf4000000000000000000000000000000000000000000000000000000",
    Home="00000000000000000000000000000000000000000000000006e500000000000000006efe639c600000000006efffecefb0000000005effffffffc000000005efffffffffc00000006effffffffffd0000006efffffffffffe300006efffffffffffffe3000efffffffffffffffe00046dfffffffffffd6400000cfffc645bfffc0000000cfff90006fffc0000000cfff90005fffc0000000cfff90005fffc0000000cfff90005fffc0000000cfff90005fffc00000008fff90005fff800000000000000000000000",
    Parkour="0000000000000000000000000000000000000000000000000000000000000000174000000000000000008fea30000000000000009fffd7000000000000009fffffc60000000000009ffffffea400000000009ffffffffe82000000009ffffffffffc400000009fffffffffffd00000009ffffffffffc500000009ffffffffe73000000009ffffffe9300000000009fffffc60000000000009fffd7100000000000008fe9200000000000000007300000000000000000000000000000000000000000000000000000",
    Exercicios="0000000000000000000000000000006f600000000000000003ef30000000000000001cfe00000000000000009ffb0000000000000006fff8000000000000003efff500000000000001cffff200000000000009ffffffffff900000006ffffffffffa00000003efffffffffc10000000000001ffffd100000000000004fffe2000000000000007fff4000000000000000aff60000000000000000cf800000000000000001fa000000000000000003b000000000000000000410000000000000000000000000000000"
}
ui.art.icons.Settings="00000000000000000000000000002ff200000000000000000ff0000000000004d23aeffea32d4000000dfdffffffffdfd0000002dffffffffffd20000003ffffeaaeffff3000000afffa1001afffa000020effe100001effe0200fffffa000000afffff00fffffa000000afffff0020effe100001effe020000afffa1001afffa0000003ffffeaaeffff30000002dffffffffffd2000000dfdffffffffdfd0000004d23aeffea32d4000000000000ff000000000000000002ff20000000000000000000000000000"
ui.art.icons.Optimization="00000000000000000000000000000000000000000000000000000000000000000bffb0000000000001dffffffffffffffd1001dffffffffffffffd1000000bffb000000000000000000000000000000000000000000bffb0000001dffffffffffffffd1001dffffffffffffffd1000000000000bffb0000000000000000000000000000000bffb000000000001dffffffffffffffd1001dffffffffffffffd10000000bffb0000000000000000000000000000000000000000000000000000000000000000000000"
ui.art.icons.Combat="0000000000000000000000000000000000000000000000006cb6000000000000028effffd810000000049fffe99efff93000000fffc610016cfff000000ef6000000006fe000000bf4000000004fb000000bf4000000004fb000000bf7000000007fb0000008f8000000008f80000008fb00000000bf80000003ef80000008fe300000004ff600006ff40000000006ff8008ff6000000000006efccfe600000000000003cffc30000000000000001991000000000000000000000000000000000000000000000000"
ui.art.icons.Volvers="00000000000000000000000000000038300000000000000000afe300000000000000006fff600000000000000006fff70000000004bfffffffff800000008fffffffffffa0000003ffe88888fffc10000008ff30003dffb10000000bfc0000aff9000000000bfb00006f80000000000bfb00000000000000000bfb00000000000000000bfb00000000000000000bfb000000000000000009f90000000000000000004000000000000000000000000000000000000000000000000000000000000000000000000000"
ui.art.alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
ui.art.live={}
ui.art.nav={}
ui.art.icons.Others="0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000003bb3003bb3003bb30000bffb00bffb00bffb0000bffb00bffb00bffb00003bb3003bb3003bb3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"
ui.art.navText={}
-- [JM-DOC] Converte os dados de arte em pixels utilizados pela interface.
function ui.art.pixels(data,side,logo)
    data=data:gsub("%s","")
    assert(#data==side*side,"Imagem invalida")
    local colors={}
    if logo then
        for i=1,#ui.art.palette,6 do
            local r=tonumber(ui.art.palette:sub(i,i+1),16)
            local g=tonumber(ui.art.palette:sub(i+2,i+3),16)
            local b=tonumber(ui.art.palette:sub(i+4,i+5),16)
            colors[ui.art.alphabet:sub((i-1)/6+1,(i-1)/6+1)]={r,g,b,255}
        end
    else
        for i=0,15 do colors[string.format("%x",i)]={150,150,158,i*17} end
    end
    colors["."]={0,0,0,0}
    return data,colors
end
-- [JM-DOC] Desenha a arte do menu no contêiner indicado.
function ui.art.draw(parent,data,side,isLogo,z,circular)
    local pixels,colors=ui.art.pixels(data,side,isLogo)
    if circular then
        local masked={}
        local radius=side/2
        for i=1,#pixels do
            local x=(i-1)%side+0.5-radius
            local y=math.floor((i-1)/side)+0.5-radius
            masked[i]=(x*x+y*y<=radius*radius) and pixels:sub(i,i) or "."
        end
        pixels=table.concat(masked)
    end
    local editable,image
    local ok=pcall(function()
        local size=Vector2.new(side,side)
        editable=game:GetService("AssetService"):CreateEditableImage({Size=size})
        assert(editable)
        local bytes=buffer.create(side*side*4)
        for i=1,#pixels do
            local rgba=colors[pixels:sub(i,i)]
            for k=1,4 do buffer.writeu8(bytes,(i-1)*4+k-1,rgba[k]) end
        end
        editable:WritePixelsBuffer(Vector2.zero,size,bytes)
        image=Instance.new("ImageLabel")
        image.BackgroundTransparency=1
        image.Size=UDim2.fromScale(1,1)
        image.ZIndex=z
        image.ImageContent=Content.fromObject(editable)
        image.Parent=parent
    end)
    if ok then
        table.insert(ui.art.live,editable)
        return
    end
    if image then image:Destroy() end
    if editable then pcall(function() editable:Destroy() end) end
    for y=0,side-1 do
        local x=0
        while x<side do
            local key=pixels:sub(y*side+x+1,y*side+x+1)
            local finish=x+1
            while finish<side and pixels:sub(y*side+finish+1,y*side+finish+1)==key do finish=finish+1 end
            local rgba=colors[key]
            if rgba[4]>0 then
                local f=Instance.new("Frame")
                f.BorderSizePixel=0
                f.BackgroundColor3=Color3.fromRGB(rgba[1],rgba[2],rgba[3])
                f.BackgroundTransparency=1-rgba[4]/255
                f.Position=UDim2.fromScale(x/side,y/side)
                f.Size=UDim2.fromScale((finish-x)/side,1/side)
                f.ZIndex=z
                f.Parent=parent
            end
            x=finish
        end
    end
end
-- Reduz o logo da abertura pela área coberta por cada pixel da tela.
function ui.art.sampleLogo(side,emit)
    local data,colors=ui.art.logoSource,ui.art.logoColors
    local step=112/side
    local radius=side/2
    for y=0,side-1 do
        local top,bottom=y*step,(y+1)*step
        for x=0,side-1 do
            local dx,dy=x+0.5-radius,y+0.5-radius
            local alpha=math.clamp(radius+0.5-math.sqrt(dx*dx+dy*dy),0,1)
            if alpha>0 then
                local left,right=x*step,(x+1)*step
                local r,g,b=0,0,0
                for j=math.floor(top),math.min(111,math.ceil(bottom)-1) do
                    local h=math.min(j+1,bottom)-math.max(j,top)
                    for i=math.floor(left),math.min(111,math.ceil(right)-1) do
                        local weight=h*(math.min(i+1,right)-math.max(i,left))
                        local c=colors[string.byte(data,j*112+i+1)]
                        r=r+weight*c[1]
                        g=g+weight*c[2]
                        b=b+weight*c[3]
                    end
                end
                local area=step*step
                emit(x,y,math.floor(r/area+0.5),math.floor(g/area+0.5),math.floor(b/area+0.5),alpha)
            end
        end
    end
end

function ui.art.fitLogo(parent)
    if not ui.art.logoSource then
        ui.art.draw(parent,ui.art.logo,40,true,2,true)
        return
    end
    local image,asset,layer
    local tiles={}
    local side,revision=0,0
    local function paint(n)
        if not layer then
            local nextAsset
            local ok=pcall(function()
                local size=Vector2.new(n,n)
                nextAsset=assert(game:GetService("AssetService"):CreateEditableImage({Size=size}))
                local bytes=buffer.create(n*n*4)
                ui.art.sampleLogo(n,function(x,y,r,g,b,a)
                    local k=(y*n+x)*4
                    buffer.writeu8(bytes,k,r)
                    buffer.writeu8(bytes,k+1,g)
                    buffer.writeu8(bytes,k+2,b)
                    buffer.writeu8(bytes,k+3,math.floor(a*255+0.5))
                end)
                nextAsset:WritePixelsBuffer(Vector2.zero,size,bytes)
                image=image or Instance.new("ImageLabel")
                image.BackgroundTransparency=1
                image.Size=UDim2.fromScale(1,1)
                image.ZIndex=2
                image.ImageContent=Content.fromObject(nextAsset)
                image.Parent=parent
            end)
            if ok then
                if asset then asset:Destroy() end
                asset=nextAsset
                return
            end
            if nextAsset then nextAsset:Destroy() end
            if asset then return end
            if image then image:Destroy() end
            layer=Instance.new("CanvasGroup")
            layer.BackgroundTransparency=1
            layer.Size=UDim2.fromScale(1,1)
            layer.ZIndex=2
            layer.Parent=parent
        end
        -- Sem EditableImage, reutiliza os blocos e limita o custo da prévia.
        n=math.min(n,57)
        local used=0
        ui.art.sampleLogo(n,function(x,y,r,g,b,a)
            used=used+1
            local tile=tiles[used] or Instance.new("Frame",layer)
            tiles[used]=tile
            tile.BorderSizePixel=0
            tile.ZIndex=2
            tile.BackgroundColor3=Color3.fromRGB(r,g,b)
            tile.BackgroundTransparency=1-a
            tile.Position=UDim2.fromScale(x/n,y/n)
            tile.Size=UDim2.fromScale(1/n,1/n)
            tile.Visible=true
        end)
        for i=used+1,#tiles do tiles[i].Visible=false end
    end
    local function target()
        local width=parent.AbsoluteSize.X
        return math.clamp(math.floor((width>0 and width or parent.Size.X.Offset)+0.5),1,112)
    end
    side=target()
    paint(side)
    parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        revision=revision+1
        local ticket=revision
        if target()==side then return end
        task.delay(0.09,function()
            if ticket~=revision or not parent.Parent then return end
            local n=target()
            if n~=side then
                paint(n)
                side=n
            end
        end)
    end)
    parent.Destroying:Connect(function()
        revision=revision+1
        if asset then asset:Destroy(); asset=nil end
    end)
end
gui.Destroying:Connect(function()
    for _,asset in ipairs(ui.art.live) do pcall(function() asset:Destroy() end) end
    table.clear(ui.art.live)
end)
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-04] TELA DE CARREGAMENTO
-- [JM-DOC] Elementos visuais e acompanhamento das etapas da inicialização.
-- [JM-DOC] =============================================================
do
    local loading={}
    ui.loading=loading
    local box=Instance.new("CanvasGroup")
    box.GroupTransparency=1
    box.Name="JamersonLoading"
    box.AnchorPoint=Vector2.new(0.5,0.5)
    box.Position=UDim2.fromScale(0.5,0.5)
    box.Size=UDim2.fromOffset(144,144)
    box.BackgroundColor3=Color3.fromRGB(255,255,255)
    box.BackgroundTransparency=1
    box.BorderSizePixel=0
    box.Active=false
    box.ZIndex=80
    box.Parent=gui
    local scale=Instance.new("UIScale",box)
    scale.Scale=ui.scale.Scale
    local scaleConnection=ui.scale:GetPropertyChangedSignal("Scale"):Connect(function() scale.Scale=ui.scale.Scale end)
    local artwork=Instance.new("Frame",box)
    artwork.AnchorPoint=Vector2.new(0.5,0.5)
    artwork.Position=UDim2.fromScale(0.5,0.5)
    artwork.Size=UDim2.fromScale(1,1)
    artwork.BackgroundTransparency=1
    artwork.BorderSizePixel=0
    artwork.ZIndex=81
    local artworkScale=Instance.new("UIScale",artwork)
    artworkScale.Scale=0.92
    local ring=Instance.new("Frame",artwork)
    ring.Name="LoadingLogoRing"
    ring.AnchorPoint=Vector2.new(0.5,0.5)
    ring.Position=UDim2.fromScale(0.5,0.5)
    ring.Size=UDim2.fromOffset(120,120)
    ring.BackgroundTransparency=1
    ring.BorderSizePixel=0
    ring.ZIndex=81
    Instance.new("UICorner",ring).CornerRadius=UDim.new(0.5,0)
    local ringStroke=Instance.new("UIStroke",ring)
    ringStroke.Color=Color3.new(1,1,1)
    ringStroke.Thickness=2.5
    ringStroke.Transparency=0.05
    local ringGradient=Instance.new("UIGradient",ringStroke)
    ringGradient.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(60,22,95)),
        ColorSequenceKeypoint.new(0.25,Color3.fromRGB(105,43,170)),
        ColorSequenceKeypoint.new(0.5,Color3.fromRGB(174,89,250)),
        ColorSequenceKeypoint.new(0.75,Color3.fromRGB(105,43,170)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(60,22,95))
    })
    local logo=Instance.new("Frame",artwork)
    logo.AnchorPoint=Vector2.new(0.5,0.5)
    logo.Position=UDim2.fromScale(0.5,0.5)
    logo.Size=UDim2.fromOffset(112,112)
    logo.BackgroundTransparency=1
    logo.BorderSizePixel=0
    logo.ZIndex=81
    Instance.new("UICorner",logo).CornerRadius=UDim.new(0.5,0)
    local logoImage
    local function drawLogoTiles()
        local pixels,colors=ui.art.logoSource,ui.art.logoColors
        local side=56
        for y=0,side-1 do
            local dy=y+0.5-side/2
            local span=math.sqrt((side/2)^2-dy*dy)
            local x=math.max(0,math.ceil(side/2-span-0.5))
            local limit=math.min(side,math.floor(side/2+span-0.5)+1)
            while x<limit do
                local key=string.byte(pixels,y*2*112+x*2+1)
                local stop=x+1
                while stop<limit and string.byte(pixels,y*2*112+stop*2+1)==key do stop=stop+1 end
                local c=colors[key]
                local tile=Instance.new("Frame")
                tile.BorderSizePixel=0
                tile.BackgroundColor3=Color3.fromRGB(c[1],c[2],c[3])
                tile.Position=UDim2.fromScale(x/side,y/side)
                tile.Size=UDim2.fromScale((stop-x)/side,1/side)
                tile.ZIndex=82
                tile.Parent=logo
                x=stop
            end
        end
    end
    do
        local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local packed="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"
        local palette="f2e2f8c6bad2c282e1807792ba3ef58f36d96937a43c344c7723cd5a21a94c1f9b461e81391c7334176e2d1c4e211c2f4011852c125f25134a240f4f1e113e1a10321a0c3a190a38130e23120b2b0e0c19110a280c0a1a0d091d0c081c08070d"
        local dict={}
        for i=0,31 do dict[i]=string.char(i) end
        local previous
        local chunks={}
        local nextCode=32
        for i=1,#packed,2 do
            local a=string.find(alphabet,packed:sub(i,i),1,true)-1
            local b=string.find(alphabet,packed:sub(i+1,i+1),1,true)-1
            local code=a*64+b
            local entry=dict[code] or (code==nextCode and previous and previous..previous:sub(1,1))
            assert(entry,"Imagem de loading inválida")
            chunks[#chunks+1]=entry
            if previous then
                dict[nextCode]=previous..entry:sub(1,1)
                nextCode=nextCode+1
            end
            previous=entry
        end
        local pixels=table.concat(chunks)
        assert(#pixels==112*112,"Resolução inválida")
        local colors={}
        for i=0,31 do
            local j=i*6+1
            colors[i]={tonumber(palette:sub(j,j+1),16),tonumber(palette:sub(j+2,j+3),16),tonumber(palette:sub(j+4,j+5),16)}
        end
        ui.art.logoSource,ui.art.logoColors=pixels,colors
        local asset,image
        local ok=pcall(function()
            local size=Vector2.new(112,112)
            asset=game:GetService("AssetService"):CreateEditableImage({Size=size})
            assert(asset)
            local bytes=buffer.create(112*112*4)
            for i=1,#pixels do
                local c=colors[string.byte(pixels,i)]
                local j=(i-1)*4
                buffer.writeu8(bytes,j,c[1])
                buffer.writeu8(bytes,j+1,c[2])
                buffer.writeu8(bytes,j+2,c[3])
                local x=(i-1)%112+0.5-56
                local y=math.floor((i-1)/112)+0.5-56
                local alpha=math.clamp(56-math.sqrt(x*x+y*y)+0.5,0,1)
                buffer.writeu8(bytes,j+3,math.floor(alpha*255+0.5))
            end
            asset:WritePixelsBuffer(Vector2.zero,size,bytes)
            image=Instance.new("ImageLabel")
            image.BackgroundTransparency=1
            image.Size=UDim2.fromScale(1,1)
            image.ZIndex=82
            image.ImageContent=Content.fromObject(asset)
            image.Parent=logo
        end)
        if ok then
            logoImage=image
            image.Destroying:Once(function() asset:Destroy() end)
        else
            if image then image:Destroy() end
            if asset then pcall(function() asset:Destroy() end) end
            drawLogoTiles()
        end
    end
    local started=os.clock()
    local readyFrames=0
    local renderConnection
    renderConnection=RunService.RenderStepped:Connect(function()
        if not box.Parent then renderConnection:Disconnect(); return end
        local elapsed=os.clock()-started
        ringGradient.Rotation=(elapsed*144)%360
        if readyFrames>=2 then return end
        if logoImage and not logoImage.IsLoaded then
            readyFrames=0
            if elapsed<0.75 then return end
            logoImage:Destroy()
            logoImage=nil
            drawLogoTiles()
        end
        -- Prepara um quadro completo antes de revelar o ícone e o anel no mesmo grupo.
        readyFrames=readyFrames+1
        if readyFrames==2 then
            ui.tween(box,0.22,{GroupTransparency=0},"loadingLogo")
            ui.tween(artworkScale,0.26,{Scale=1},"loadingLogoScale")
        end
    end)
    gui.Destroying:Connect(function()
        renderConnection:Disconnect()
        scaleConnection:Disconnect()
    end)
    -- Nunca deixar a tela inicial bloqueando o menu se outro módulo falhar.
    local loadingClosed=false
    local function closeLoading()
        if loadingClosed then return end
        loadingClosed=true
        if renderConnection then renderConnection:Disconnect() end
        if scaleConnection then scaleConnection:Disconnect() end
        if box.Parent then box:Destroy() end
        -- Mantém as funções stage/finish disponíveis se a inicialização demorar.
    end

    function loading.stage()
        -- Mantém a animação de carregamento sem exibir etapas em texto.
        if gui.Parent and box.Parent then task.wait() end
    end

    function loading.finish()
        if not gui.Parent or not box.Parent then return end
        -- Não bloquear a inicialização num loop de RenderStepped.
        local fadeStart=math.max(started+3.65,os.clock())
        local remaining=math.clamp(fadeStart-os.clock(),0,3.65)
        if remaining>0 then task.wait(remaining) end
        if loadingClosed or not gui.Parent or not box.Parent then return end
        closeLoading()
    end

    -- Se outro módulo falhar, oculta o loading e só registra no console.
    task.delay(12,function()
        if loadingClosed or not gui.Parent or not box.Parent then return end
        warn("[Jamerson v"..ui.version.."] Inicialização não concluída; consulte os erros anteriores no console.")
        closeLoading()
    end)
    loading.stage()
end
ui.brand=Instance.new("CanvasGroup",panel)
ui.brand.Position=UDim2.fromOffset(13,12)
ui.brand.Size=UDim2.fromOffset(31,31)
ui.brand.BackgroundColor3=Color3.fromRGB(24,14,34)
ui.brand.BorderSizePixel=0
ui.brand.ClipsDescendants=true
Instance.new("UICorner",ui.brand).CornerRadius=UDim.new(0,7)
ui.art.draw(ui.brand,ui.art.logo,40,true,2,true)
ui.title=label("JAMERSON'S MENU",52,12,230,16,12,Color3.fromRGB(245,245,248))
ui.title.Font=Enum.Font.GothamBold
ui.subtitle=label("245",52,28,230,13,9,Color3.fromRGB(144,144,151))
ui.subtitle.Font=Enum.Font.Gotham
ui.headerLine=ui.surface(panel,12,55,732,1,Color3.fromRGB(43,43,47))
ui.navTitle=label("NAVEGAÇÃO",14,8,150,20,11,muted,ui.sidebar)
ui.profile=ui.surface(ui.sidebar,10,405,160,48,Color3.fromRGB(28,28,28),9,true)
ui.avatar=Instance.new("ImageLabel",ui.profile)
ui.avatar.Position=UDim2.fromOffset(6,8)
ui.avatar.Size=UDim2.fromOffset(32,32)
ui.avatar.BackgroundColor3=Color3.fromRGB(42,42,46)
ui.avatar.BorderSizePixel=0
Instance.new("UICorner",ui.avatar).CornerRadius=UDim.new(0,8)
label(player.DisplayName,45,5,109,20,12,nil,ui.profile)
label("@"..player.Name,45,25,109,16,10,muted,ui.profile)
task.spawn(function()
    local ok,thumbnail=pcall(function() return Players:GetUserThumbnailAsync(player.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100) end)
    if ok and ui.avatar.Parent then ui.avatar.Image=thumbnail end
end)
ui.pageTitle=label("Parkour",232,76,504,31,21)
ui.pageTitle.Font=Enum.Font.GothamBold
ui.footer=Instance.new("Frame",panel)
ui.footer.Position=UDim2.fromOffset(198,486)
ui.footer.Size=UDim2.fromOffset(538,18)
ui.footer.BackgroundTransparency=1
ui.footer.BorderSizePixel=0
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-05] RODAPÉ E CRIAÇÃO DE PÁGINAS
-- [JM-DOC] Informações de compatibilidade do ambiente, fábrica de páginas e dashboard inicial.
-- [JM-DOC] =============================================================
do
    local name
    local detect=type(identifyexecutor)=="function" and identifyexecutor or type(getexecutorname)=="function" and getexecutorname or nil
    if detect then
        local ok,value=pcall(detect)
        if ok and type(value)=="string" and value:match("%S") then
            name=value:gsub("[%c]",""):sub(1,60)
        end
    end
    local supported=type(isfolder)=="function" and type(makefolder)=="function" and type(listfiles)=="function" and type(writefile)=="function" and type(readfile)=="function" and type(delfile)=="function"
    local compatible=name~=nil and supported
    local dot=Instance.new("Frame",ui.footer)
    dot.Size=UDim2.fromOffset(7,7)
    dot.Position=UDim2.fromOffset(0,4.5)
    dot.BackgroundColor3=compatible and Color3.fromRGB(105,211,132) or Color3.fromRGB(238,91,101)
    dot.BorderSizePixel=0
    Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
    local nameLabel=label(name or "Executor desconhecido",13,0,518,18,11,Color3.fromRGB(223,223,228),ui.footer)
    nameLabel.Font=Enum.Font.GothamBold
end
ui.loading.stage()
-- [JM-DOC] Cria uma página na área de conteúdo; a navegação controla sua visibilidade.
local function makePage(name)
    local f=Instance.new("Frame",panel)
    f.Name=name
    f:SetAttribute("JamersonContentPage",true)
    f.BackgroundTransparency=1
    f.Position=UDim2.fromOffset(198,128)
    f.Size=UDim2.fromOffset(464,286)
    local contentScale=Instance.new("UIScale",f)
    contentScale.Scale=1.16
    f.Visible=false
    return f
end
ui.homePage=makePage("Home")
do
    local page=ui.homePage
    local d={}
    ui.homeDashboard=d
    ui.surface(page,0,0,464,116,Color3.fromRGB(24,24,25),10,true)
    label("BEM-VINDO",15,12,320,15,9,muted,page)
    local greeting=label(player.DisplayName,15,31,328,30,22,nil,page)
    greeting.Font=Enum.Font.GothamBold
    label("@"..player.Name,15,63,328,18,11,muted,page)
    local avatar=Instance.new("ImageLabel",page)
    avatar.Position=UDim2.fromOffset(365,16)
    avatar.Size=UDim2.fromOffset(83,83)
    avatar.BackgroundColor3=Color3.fromRGB(40,40,42)
    avatar.BorderSizePixel=0
    avatar.ScaleType=Enum.ScaleType.Fit
    Instance.new("UICorner",avatar).CornerRadius=UDim.new(0,10)
    task.spawn(function()
        local ok,img=pcall(function()
            return Players:GetUserThumbnailAsync(player.UserId,Enum.ThumbnailType.AvatarThumbnail,Enum.ThumbnailSize.Size150x150)
        end)
        if ok and avatar.Parent then avatar.Image=img end
    end)
    ui.surface(page,0,126,464,150,Color3.fromRGB(24,24,25),10,true)
    -- [JM-DOC] Constrói um cartão de métrica com seu título e unidade.
    local function metric(x,title,unit)
        local m={unit=unit,values={},bars={}}
        label(title,x,136,45,14,9,muted,page)
        m.range=label("",x+45,136,163,14,8,Color3.fromRGB(125,125,134),page)
        m.range.TextXAlignment=Enum.TextXAlignment.Right
        m.value=label("—",x,152,208,25,19,nil,page)
        m.value.Font=Enum.Font.GothamBold
        m.value.RichText=true
        local track=Instance.new("Frame",page)
        track.Position=UDim2.fromOffset(x,182)
        track.Size=UDim2.fromOffset(208,36)
        track.BackgroundTransparency=1
        for i=1,40 do
            local bar=Instance.new("Frame",track)
            bar.AnchorPoint=Vector2.new(0,1)
            bar.Position=UDim2.fromOffset((i-1)*5.2,36)
            bar.Size=UDim2.fromOffset(3.3,0)
            bar.BackgroundColor3=Color3.fromRGB(98,209,125)
            bar.BorderSizePixel=0
            bar.Visible=false
            m.bars[i]=bar
        end
        return m
    end
    d.fps=metric(15,"FPS","fps")
    d.ping=metric(241,"PING","ms")
    -- [JM-DOC] Constrói um cartão de estatística do início.
    local function stat(x,w,title)
        local v=label("—",x,232,w,21,16,nil,page)
        v.Font=Enum.Font.GothamBold
        label(title,x,253,w,14,10,muted,page)
        return v
    end
    d.players=stat(15,125,"Jogadores")
    d.execs=stat(158,125,"Execuções locais")
    d.session=stat(302,146,"Sessão")
end
local parkourPage=makePage("TAS")
ui.parkourPage=makePage("Parkours")
ui.parkourPage.Size=UDim2.fromOffset(464,312)
ui.preferencesPage=makePage("Settings")
ui.preferencesPage.Size=UDim2.fromOffset(464,302)
ui.settingsPage=ui.surface(ui.preferencesPage,0,38,464,264)
ui.settingsPage.Name="TASLinks"
ui.settingsPage.BackgroundTransparency=1
ui.settingsPage.Visible=false
ui.optimizationPage=makePage("Optimization")
ui.CombatPage=makePage("Combat")
ui.volversPage=makePage("Volvers")
ui.othersPage=makePage("Others")
ui.surface(ui.CombatPage,0,0,464,286,nil,10,true)
ui.surface(ui.volversPage,0,0,464,286,nil,10,true)
ui.othersList=ui.surface(ui.othersPage,0,0,464,286)
ui.othersList.Name="OthersList"
ui.othersList.BackgroundTransparency=1
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-06] OTIMIZAÇÃO: CONTROLES
-- [JM-DOC] A aba é montada pelo módulo integrado na seção JM-08.
-- [JM-DOC] =============================================================
local exercisePage=makePage("Exercicios")
ui.surface(parkourPage,0,0,464,58,nil,10,true)
ui.surface(parkourPage,0,68,464,218,nil,10,true)
ui.tasHiddenMetrics=Instance.new("Frame",parkourPage)
ui.tasHiddenMetrics.Name="InternalMetrics"
ui.tasHiddenMetrics.Visible=false
ui.tasHiddenMetrics.BackgroundTransparency=1
local status=label("Pronto para gravar",0,0,256,25,10,muted,ui.tasHiddenMetrics)
local stats=label("00:00.000",0,0,208,23,19,nil,ui.tasHiddenMetrics)
ui.tasFrameCount=label("0 frames",0,0,216,23,19,nil,ui.tasHiddenMetrics)
local progressTrack=ui.surface(ui.tasHiddenMetrics,0,0,436,3,Color3.fromRGB(48,48,48),2)
local progress=Instance.new("Frame",progressTrack)
progress.Size=UDim2.fromScale(0,1)
progress.BackgroundColor3=Color3.fromRGB(234,234,237)
progress.BorderSizePixel=0
Instance.new("UICorner",progress).CornerRadius=UDim.new(0,2)
local primary, exportButton
ui.tasAdvanced=false
local libraryButton, nameBox
local refreshLibrary = function() end
local activeSaveId
local markerPartPose = {}
local collapsed = false
local disableQTE = function() end
local shutdownQTE = function() end
local connections = {}
local frames, savestates, trials = {}, {}, {}
local mode = "idle"
local root, hum, freezeRoot, freezeOriginal, freezeVelocity, freezeAngular
local clock, recordStart, replayStart, replayIndex = 0, 0, 0, 1
local currentTrial, pendingStep, closed, exporting = nil, false, false, false
local savedElapsed = 0
local returnData, marker, markerTemplate
local renderName = "TASReturn_" .. HttpService:GenerateGUID(false)
local maxFrames = 36000
-- Um rascunho também pode ser uma edição ou uma gravação cujo arquivo foi excluído.
function ui.hasDraft()
    return #frames>0 and activeSaveId==nil
end
function ui.draftBusy()
    return ui.tasStartPending~=nil or exporting or ui.tasPrompt~=nil or mode=="paused" or mode=="record" or mode=="step" or ui.tasResume~=nil
end
-- O painel continua aberto quando minimizado, inclusive antes do clique em Novo.
function ui.tasPanelOpen()
    return ui.tasDock and ui.tasDock.isOpen()
end
function ui.canSelectCourse(automatic)
    return mode=="idle" and not closed and not ui.draftBusy() and not ui.hasDraft() and not ui.ghostActive
        and not (automatic and ui.tasPanelOpen())
end
local PLAY_RADIUS = 1.5
local PLAY_HEIGHT = 0.35
ui.courseApproachRadius=100
ui.courseApproachHeight=1.0
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-07] TAS: VALIDAÇÕES BÁSICAS
-- [JM-DOC] Contato com o chão, condições iniciais de um percurso e registro centralizado das conexões.
-- [JM-DOC] =============================================================
-- [JM-DOC] Verifica a velocidade inicial para validação da gravação.
function ui.tasStartVelocity(v)
    return Vector3.new(v.X,0,v.Z).Magnitude<=1 and v.Y>=-4 and v.Y<=1
end
-- [JM-DOC] Verifica contato do personagem com o chão.
function ui.tasGroundContact(r,h,approach,recording)
    if not r or not h or not r.Parent or h.Health<=0 then return false end
    local state=h:GetState()
    if state==Enum.HumanoidStateType.Jumping or state==Enum.HumanoidStateType.Swimming or state==Enum.HumanoidStateType.Climbing or state==Enum.HumanoidStateType.Seated or state==Enum.HumanoidStateType.Dead then return false,"state" end
    -- Na gravação, um raio perto dos pés não confirma sozinho o fim de uma queda.
    if recording and state==Enum.HumanoidStateType.Freefall then return false end
    if h.FloorMaterial~=Enum.Material.Air and state~=Enum.HumanoidStateType.Freefall then return true end
    if approach then
        local vertical=r.AssemblyLinearVelocity.Y
        if vertical>1 or vertical< -8 then return false end
    elseif not ui.tasStartVelocity(r.AssemblyLinearVelocity) then
        return false
    end
    local offset=math.max(0,h.HipHeight)+r.Size.Y*0.5
    if h.RigType==Enum.HumanoidRigType.R6 then
        local leg=r.Parent:FindFirstChild("Left Leg") or r.Parent:FindFirstChild("Right Leg")
        if leg and leg:IsA("BasePart") then offset+=leg.Size.Y end
    end
    local params
    if recording then
        -- Usa o grupo real do avatar e ignora o marcador, sem ampliar a distância.
        params=ui.courseRayParams(r)
    else
        params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={r.Parent}
        params.RespectCanCollide=true
    end
    local dx=math.min(r.Size.X*0.3,0.6)
    local dz=math.min(r.Size.Z*0.3,0.6)
    for _,delta in ipairs({Vector3.zero,Vector3.new(dx,0,0),Vector3.new(-dx,0,0),Vector3.new(0,0,dz),Vector3.new(0,0,-dz)}) do
        local hit=workspace:Raycast(r.Position+delta,Vector3.new(0,-(offset+0.35),0),params)
        if hit and hit.Normal.Y>=0.5 and hit.Distance>=math.max(0,offset-0.65) then return true end
    end
    return false
end
-- Usa o grupo de colisão real e exclui apenas o avatar e o marcador visual.
-- [JM-DOC] Configuração de consulta física utilizada pelas verificações de percurso.
function ui.courseRayParams(r)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances=marker and {r.Parent,marker} or {r.Parent}
    params.RespectCanCollide=true
    params.CollisionGroup=r.CollisionGroup
    return params
end
-- [JM-DOC] Consulta a superfície de apoio.
function ui.courseSupport(r,h,params)
    if not r or not h or not r.Parent then return end
    local offset=math.max(0,h.HipHeight)+r.Size.Y*0.5
    if h.RigType==Enum.HumanoidRigType.R6 then
        local leg=r.Parent:FindFirstChild("Left Leg") or r.Parent:FindFirstChild("Right Leg")
        if leg and leg:IsA("BasePart") then offset+=leg.Size.Y end
    end
    local dx=math.min(r.Size.X*0.3,0.6)
    local dz=math.min(r.Size.Z*0.3,0.6)
    local best,bestError
    for _,shift in ipairs({Vector3.zero,Vector3.new(dx,0,0),Vector3.new(-dx,0,0),Vector3.new(0,0,dz),Vector3.new(0,0,-dz)}) do
        local hit=workspace:Raycast(r.Position+shift+Vector3.new(0,0.2,0),Vector3.new(0,-offset-1,0),params)
        if hit and hit.Normal.Y>=0.65 then
            local measured=r.Position.Y-hit.Position.Y
            local err=math.abs(measured-offset)
            if measured>=0.25 and err<=0.8 and (not bestError or err<bestError) then
                best,bestError=hit,err
            end
        end
    end
    return best
end
-- [JM-DOC] Verifica se as condições de contato do personagem são válidas.
function ui.courseGroundContact(r,h)
    if not r or not h or not r.Parent or h.Health<=0 then return false end
    local state=h:GetState()
    if state==Enum.HumanoidStateType.Jumping or state==Enum.HumanoidStateType.Swimming or state==Enum.HumanoidStateType.Climbing or state==Enum.HumanoidStateType.Seated or state==Enum.HumanoidStateType.Dead then return false end
    if h.FloorMaterial~=Enum.Material.Air and state~=Enum.HumanoidStateType.Freefall then return true end
    local vertical=r.AssemblyLinearVelocity.Y
    if vertical>1 or vertical< -5 then return false end
    return ui.courseSupport(r,h,ui.courseRayParams(r))~=nil
end
-- [JM-DOC] Confere se o primeiro quadro da gravação representa um início válido.
local function recordedStartValid(f)
    if not f or f.grounded~=true then return false end
    local velocity=Vector3.new(table.unpack(f.velocity))
    if f.startGroundTolerance==true then return ui.tasStartVelocity(velocity) end
    return velocity.Magnitude<=0.35
end
-- [JM-DOC] Valida a condição de início e retorna disponibilidade, mensagem e motivo.
local function nearStart()
    local f = frames[1]
    if not f then return false, "Grave um percurso", "empty" end
    if not recordedStartValid(f) then return false, "Início gravado em movimento. Grave novamente.", "invalid" end
    local char = player.Character
    local r = char and char:FindFirstChild("HumanoidRootPart")
    local h = char and char:FindFirstChildOfClass("Humanoid")
    if not r or not h or h.Health <= 0 then return false, "Sem personagem" end
    local target = Vector3.new(table.unpack(f.position))
    local distance = (r.Position-target).Magnitude
    local radius=ui.markerCourse and ui.courseApproachRadius or PLAY_RADIUS
    if distance > radius then return false, string.format("StartPos: %.1f studs | Alcance: %.1f", distance, radius), "distance" end
    local height=ui.markerCourse and ui.courseApproachHeight or PLAY_HEIGHT
    if math.abs(r.Position.Y-target.Y) > height then return false, "Altura diferente do StartPos", "height" end
    local onGround
    if ui.markerCourse then onGround=ui.courseGroundContact(r,h) else onGround=ui.tasGroundContact(r,h,true) end
    if not onGround then return false, "Aguarde o chão", "ground" end
    if r.Anchored then return false, "Personagem pausado", "anchored" end
    return true, "Reproduzir"
end
-- [JM-DOC] Registra a conexão na lista central; cleanup desconecta as conexões armazenadas.
local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(connections, c)
    return c
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-08] OTIMIZAÇÃO: MÓDULO COMPLETO
-- [JM-DOC] Integração do módulo de otimização 206; não há dependência de rede.
-- [JM-DOC] =============================================================
do
    local function buildOptimizationModule()
-- JAMERSON 206 | Aba Otimização | ModuleScript de cliente do Roblox Studio
-- Em um LocalScript da experiência, passe o Frame de conteúdo da aba (464 × 286).
-- local tab = require(moduloDeOtimizacao).mount(frameDaAba, preferenciasOpcionais)
-- tab:getPreferences() devolve uma cópia. tab:Destroy() restaura os filtros.
-- A aba usa apenas seu próprio conteúdo e não controla a janela ou a navegação.

local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Optimization={}
local active

function Optimization.mount(host,saved,onPreference,onLiteMode,onCard)
    local player=Players.LocalPlayer
    assert(player,"A aba Otimização precisa rodar no cliente.")
    local playerGui=player:FindFirstChildOfClass("PlayerGui")
    assert(typeof(host)=="Instance" and host:IsA("Frame") and playerGui and host:IsDescendantOf(playerGui),
        "Otimização precisa de um Frame da aba dentro do PlayerGui.")
    if active then
        assert(active.host==host,"Já existe uma aba Otimização ativa.")
        return active.handle
    end
    for _,child in ipairs(host:GetChildren()) do
        assert(not child:IsA("GuiObject"),"Use o Frame de conteúdo sem os controles antigos para evitar sobreposição.")
    end

    local ui={}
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
        sceneLevel=14,playerLevel=14,hidePlayers=false,removeClones=false,simplifyClones=false,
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
        -- Primeira configuração de Personalizado. Restaurar padrão devolve a cena original.
        ui.initialCustom=preset(4,7,{"particles","snow","wind","transparency","postFX","liteMode"})
        function ui.currentOptimization()
            return ui.optimizationProfiles[ui.preferences.profile] or ui.preferences
        end
    end

    -- Copiar somente os campos desta aba. As opções das outras páginas ficam com o menu.
    local hasSaved=false
    if type(saved)=="table" then
        hasSaved=type(saved.renderLevel)=="number"
        for key,default in pairs(ui.optimizationDefaults) do
            if type(saved[key])==type(default) then hasSaved=true; break end
        end
    end
    ui.preferences=table.clone(hasSaved and ui.optimizationDefaults or ui.initialCustom)
    ui.preferences.profile=4
    if type(saved)=="table" then
        for key,default in pairs(ui.preferences) do
            local value=saved[key]
            if key=="sceneLevel" and value==nil and type(saved.renderLevel)=="number" then
                value=math.clamp(saved.renderLevel,1,11)+3
            end
            if type(default)=="number" then
                if type(value)=="number" and value==value and math.abs(value)<math.huge then
                    ui.preferences[key]=math.clamp(math.floor(value+0.5),1,key=="profile" and 4 or #ui.distanceChoices)
                end
            elseif type(value)=="boolean" then
                ui.preferences[key]=value
            end
        end
    end
    function ui.savePreference(key,value)
        ui.preferences[key]=value
        if onPreference then onPreference(key,value) end
    end
    -- Uma configuração antiga ou editada à mão também precisa ser coerente.
    if ui.preferences.removeClones and ui.preferences.simplifyClones then
        ui.savePreference("simplifyClones",false)
    end
    function ui.setLiteMode(enabled)
        ui.liteMode=enabled
        if onLiteMode then onLiteMode(enabled) end
    end

    local page=Instance.new("Frame")
    page.Name="Optimization206"
    page.Size=UDim2.fromOffset(464,286)
    page.BackgroundTransparency=1
    page.Visible=true
    ui.optimizationPage=page
    local muted=Color3.fromRGB(157,157,165)
    local white=Color3.fromRGB(238,238,240)
    local panel=Color3.fromRGB(26,26,26)
    function ui.surface(parent,x,y,w,h,color,radius,card)
        local item=Instance.new("Frame")
        item.Position=UDim2.fromOffset(x,y)
        item.Size=UDim2.fromOffset(w,h)
        item.BackgroundColor3=color or panel
        item.BorderSizePixel=0
        if radius then Instance.new("UICorner",item).CornerRadius=UDim.new(0,radius) end
        item.Parent=parent
        if card then
            item.BackgroundTransparency=0.24
            local outline=Instance.new("UIStroke",item)
            outline.Color=Color3.fromRGB(47,47,51)
            outline.Transparency=0.25
            outline.Thickness=1
            outline.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
            outline.LineJoinMode=Enum.LineJoinMode.Round
            if onCard then onCard(item,outline) end
        end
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

    do
        local C={surface=Color3.fromRGB(36,36,40),line=Color3.fromRGB(47,47,51),text=Color3.fromRGB(235,235,239)}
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
        ui.surface(page,0,0,464,48,nil,10,true)
        label("Perfil",16,8,140,32,14,nil,page).Font=Enum.Font.GothamBold
        cfg.profile=buttonAt(page,"Profile","",264,8,184,32)
        cfg.profile.ZIndex=6
        cfg.dismiss=buttonAt(page,"DismissProfiles","",0,0,464,286)
        cfg.dismiss.BackgroundTransparency=1
        cfg.dismiss.ZIndex=5
        cfg.dismiss.Visible=false
        cfg.dismiss.Selectable=false
        cfg.menu=ui.surface(page,264,44,184,148,C.surface,9,true)
        cfg.menu.BackgroundTransparency=0.05
        cfg.menu.Name="ProfileOptions"
        cfg.menu.Visible=false
        cfg.menu.Active=true
        cfg.menu.ZIndex=7
        addDropdownIcon(cfg.profile,cfg.menu)
        for i,title in ipairs({"Equilibrado","Desempenho","Ultra leve","Personalizado"}) do
            local choice=buttonAt(cfg.menu,"Profile"..i,title,5,5+(i-1)*35,174,33)
            choice.ZIndex=8
            cfg.buttons[i]=choice
        end
        ui.surface(page,0,58,464,228,nil,10,true)
        local list=Instance.new("ScrollingFrame")
        list.Name="OptimizationList"
        list.BackgroundTransparency=1
        list.BorderSizePixel=0
        list.Position=UDim2.fromOffset(8,64)
        list.Size=UDim2.fromOffset(450,216)
        list.ScrollingDirection=Enum.ScrollingDirection.Y
        list.ScrollBarThickness=3
        list.ScrollBarImageColor3=muted
        list.ScrollingEnabled=true
        list.CanvasSize=UDim2.fromOffset(0,561)
        list.Parent=page
        cfg.list=list
        local function section(title,y,width)
            label(title,8,y,width,18,11,muted,list).Font=Enum.Font.GothamBold
            ui.surface(list,16+width,y+9,423-width,1,C.line)
        end
        local function slider(key,title,y)
            local name=label(title,8,y,101,30,13,nil,list)
            local badge=ui.surface(list,347,y+4,92,22,C.surface,6)
            local value=label("Normal",0,0,92,22,12,nil,badge)
            value.TextXAlignment=Enum.TextXAlignment.Center
            local hit=Instance.new("Frame",list)
            hit.Name=key
            hit.Position=UDim2.fromOffset(111,y)
            hit.Size=UDim2.fromOffset(222,30)
            hit.BackgroundTransparency=1
            hit.Active=true
            local track=ui.surface(hit,6,13,210,4,C.surface,2)
            local fill=ui.surface(track,0,0,210,4,C.text,2)
            local knob=ui.surface(track,210,2,12,12,C.text,6)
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
        slider("sceneLevel","Cenário",24)
        slider("playerLevel","Jogadores",58)
        section("PERSONAGENS",98,99)
        option("hidePlayers","Ocultar jogadores",121)
        option("removeClones","Remover clones",152)
        option("simplifyClones","Simplificar clones",183)
        section("AMBIENTE",226,65)
        option("particles","Ocultar partículas",248)
        option("snow","Remover neve",279)
        option("wind","Remover vento",310)
        section("GRÁFICOS",352,65)
        option("transparency","Reduzir transparências",374)
        option("postFX","Remover pós-processamento",405)
        section("SISTEMA",448,56)
        option("liteMode","Modo leve do menu",470)
        cfg.reset=buttonAt(list,"ResetOptimization","Restaurar gráficos originais",8,513,431,34)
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
        -- A caixa visual usa o alcance atual de Cenário, medido até seu centro.
        function ui.withinSceneRange(position)
            local radius=distances[level]
            if radius==0 then return true end
            local eye,avatar=origins()
            return (eye and within(position,eye,radius)) or (avatar and within(position,avatar,radius)) or false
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
                    for _=1,math.min(ui.liteMode and 32 or 64,#recordList) do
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
                        elseif not pause(ui.liteMode and 0.15 or 0.1) then return end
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
        -- Uma máscara por personagem. Clones podem ser ocultos ou simplificados.
        local collection=game:GetService("CollectionService")
        local masks,bindings,playerNames={},{},{}
        local hideAll,radius,clones=false,0,false
        local joined,leaving,pulse
        local function restore(state,obj)
            local rec=state.original[obj]
            if not rec then return end
            state.original[obj]=nil
            if rec==true then
                ui.releaseOptimizationParticle(obj,state)
            else
                for key,change in pairs(rec) do
                    pcall(function()
                        if obj[key]==change.applied then obj[key]=change.original end
                    end)
                end
            end
        end
        -- Registra apenas as propriedades que mudaram. Não desfaz alterações do jogo.
        local function override(state,obj,key,value)
            local ok,before=pcall(function()
                local old=obj[key]
                if old~=value then obj[key]=value end
                return old
            end)
            if ok and before~=value then
                local changes=state.original[obj] or {}
                changes[key]={original=before,applied=value}
                state.original[obj]=changes
            end
        end
        -- Mantém o corpo do avatar e suas animações, sem duplicar o rig.
        local function simplify(state,obj)
            if obj:IsA("BasePart") then
                override(state,obj,"CastShadow",false)
                if obj:FindFirstAncestorWhichIsA("Accoutrement") or obj:FindFirstAncestorWhichIsA("Tool") then
                    override(state,obj,"LocalTransparencyModifier",1)
                elseif obj.Transparency<1 then
                    override(state,obj,"MaterialVariant","")
                    override(state,obj,"Material",Enum.Material.SmoothPlastic)
                    override(state,obj,"Reflectance",0)
                    if obj:IsA("MeshPart") then override(state,obj,"TextureID","") end
                end
            elseif obj:IsA("SpecialMesh") then
                override(state,obj,"TextureId","")
            elseif obj:IsA("Shirt") then
                override(state,obj,"ShirtTemplate","")
            elseif obj:IsA("Pants") then
                override(state,obj,"PantsTemplate","")
            elseif obj:IsA("ShirtGraphic") then
                override(state,obj,"Graphic","")
            elseif obj:IsA("CharacterMesh") then
                override(state,obj,"BaseTextureId",0)
                override(state,obj,"OverlayTextureId",0)
            else
                return false
            end
            return true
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
            local state={kind=kind,original={},connections={},simple=kind=="clone" and clones=="simple"}
            masks[model]=state
            local function apply(obj)
                if masks[model]~=state or state.original[obj] or not obj:IsDescendantOf(model) then return end
                if ui.isOptimizationParticle(obj) then
                    if ui.claimOptimizationParticle(obj,state) then state.original[obj]=true end
                    return
                end
                if state.simple and simplify(state,obj) then return end
                local key,value
                if obj:IsA("BasePart") or obj:IsA("Decal") or obj:IsA("Texture") then
                    key,value="LocalTransparencyModifier",1
                elseif obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") or obj:IsA("Highlight") or obj:IsA("Light") then
                    key,value="Enabled",false
                elseif obj:IsA("Humanoid") then
                    key,value="DisplayDistanceType",Enum.HumanoidDisplayDistanceType.None
                else return end
                override(state,obj,key,value)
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
            local b={name=other.Name:lower()}
            bindings[other]=b
            playerNames[b.name]=other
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
            if playerNames[b.name]==other then playerNames[b.name]=nil end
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
                    if elapsed<(ui.liteMode and 0.3 or 0.2) then return end
                    elapsed=0
                    updateDistances(false)
                end)
            elseif pulse then pulse:Disconnect(); pulse=nil end
        end
        function ui.restoreHiddenPlayers() ui.setPlayerVisibility(false,0) end

        -- Clones podem ser identificados por nome, marcação, pasta própria ou nome de conta.
        -- NPCs explícitos, personagens reais, ferramentas e o fantasma TAS ficam protegidos.
        local cloneNames={clone=true,clones=true,playerclone=true,playerclones=true,avatarclone=true,avatarclones=true,characterclone=true,characterclones=true}
        local cloneTags={"PlayerClone","AvatarClone","CharacterClone","Clone"}
        local cloneAttributes={"IsClone","IsPlayerClone","IsAvatarClone","IsCharacterClone"}
        local function normalized(name)
            return name:lower():gsub("[%s_%-]","")
        end
        local function hasPart(model,key)
            local part=model:FindFirstChild(key)
            return part and part:IsA("BasePart")
        end
        local function markedClone(obj,name)
            if cloneNames[name] or name:match("^playerclone%d+$") or name:match("^avatarclone%d+$") or name:match("^characterclone%d+$") or name:match("^clone%d+$") then return true end
            for _,key in ipairs(cloneAttributes) do
                if obj:GetAttribute(key)==true then return true end
            end
            for _,tag in ipairs(cloneTags) do
                if collection:HasTag(obj,tag) then return true end
            end
            return false
        end
        local function isClone(model)
            if not model:IsDescendantOf(workspace) or not hasPart(model,"Head") then return false end
            if not (hasPart(model,"HumanoidRootPart") or hasPart(model,"Torso") or hasPart(model,"UpperTorso") or hasPart(model,"LowerTorso")) then return false end
            if not (model:FindFirstChildOfClass("Humanoid") or model:FindFirstChildOfClass("AnimationController")) then return false end
            local marked=playerNames[model.Name:lower()]~=nil
            local node=model
            while node and node~=workspace do
                if node:IsA("Camera") or node:IsA("Tool") or node.Name=="TASV8_StartPoint" or node.Name=="JamersonTASGhost" then return false end
                local name=normalized(node.Name)
                if name=="npc" or name=="npcs" or node:GetAttribute("IsNPC")==true or collection:HasTag(node,"NPC") then return false end
                if node:IsA("Model") and Players:GetPlayerFromCharacter(node) then return false end
                if not marked and markedClone(node,name) then marked=true end
                node=node.Parent
            end
            if not marked then return false end
            -- Reutiliza os jogadores já observados, sem recriar a lista por clone.
            for other in pairs(bindings) do
                local char=other.Character
                if char and (char==model or char:IsDescendantOf(model) or model:IsDescendantOf(char)) then return false end
            end
            return true
        end
        local watchers,pending,jobs={},{},{}
        local first,last=1,0
        local initial,cursor=nil,1
        local generation,scheduled=0,false
        local CLONE_SLICE=0.0025
        local queue
        local function refresh(model)
            if not isClone(model) then reveal(model,"clone"); return end
            local current=masks[model]
            if current then
                if current.kind~="clone" or current.simple==(clones=="simple") then return end
                reveal(model,"clone")
            end
            local state=conceal(model,"clone")
            if not state then return end
            local function recheck() queue(model) end
            local list=state.connections
            list[#list+1]=model:GetPropertyChangedSignal("Name"):Connect(recheck)
            list[#list+1]=model.AttributeChanged:Connect(function(key)
                if key=="IsClone" or key=="IsPlayerClone" or key=="IsAvatarClone" or key=="IsCharacterClone" or key=="IsNPC" then recheck() end
            end)
            list[#list+1]=model.AncestryChanged:Connect(recheck)
            list[#list+1]=model.ChildRemoved:Connect(recheck)
        end
        -- Agrupa os eventos do mesmo rig no ciclo atual. Novos clones têm
        -- prioridade sobre a varredura inicial, sem espera fixa ou loop ocioso.
        local function processClones(token)
            while clones and generation==token do
                local deadline=os.clock()+CLONE_SLICE
                repeat
                    if first<=last then
                        local index=first
                        local model=jobs[index]
                        jobs[index]=nil
                        first=index+1
                        if pending[model]==index then
                            pending[model]=nil
                            refresh(model)
                        end
                    elseif initial then
                        local limit=math.min(cursor+127,#initial)
                        while cursor<=limit do
                            local obj=initial[cursor]
                            cursor+=1
                            if obj:IsA("Model") and not masks[obj] and obj:FindFirstChild("Head") then
                                refresh(obj)
                                if os.clock()>=deadline then break end
                            end
                        end
                        if cursor>#initial then initial=nil end
                    end
                    if first>last and not initial then
                        first,last=1,0
                        scheduled=false
                        return
                    end
                until os.clock()>=deadline
                RunService.Heartbeat:Wait()
            end
        end
        local function scheduleClones()
            if scheduled then return end
            scheduled=true
            task.defer(processClones,generation)
        end
        queue=function(model)
            if not clones or not model or pending[model] or not model:IsA("Model") then return end
            last+=1
            jobs[last]=model
            pending[model]=last
            scheduleClones()
        end
        function ui.setCloneMode(value)
            if value==clones then return end
            if clones and value then
                -- Troca de modo em lotes, mantendo a fila e os observadores do mapa.
                clones=value
                for model,state in pairs(masks) do
                    if state.kind=="clone" then queue(model) end
                end
                return
            end
            clones=value
            generation+=1
            watchPlayers()
            if not clones then
                for _,c in ipairs(watchers) do c:Disconnect() end
                table.clear(watchers)
                table.clear(pending)
                table.clear(jobs)
                first,last=1,0
                initial=nil
                scheduled=false
                for model,state in pairs(masks) do if state.kind=="clone" then reveal(model,"clone") end end
                return
            end
            watchers[1]=workspace.DescendantAdded:Connect(function(obj)
                if obj:IsA("Model") then queue(obj)
                elseif obj:IsA("Humanoid") or obj:IsA("AnimationController") or obj.Name=="Head" or obj.Name=="HumanoidRootPart" or obj.Name=="Torso" or obj.Name=="UpperTorso" or obj.Name=="LowerTorso" then
                    queue(obj.Parent)
                end
            end)
            watchers[2]=workspace.DescendantRemoving:Connect(function(obj)
                pending[obj]=nil
                if masks[obj] then reveal(obj,"clone") end
            end)
            local function recheckTagged(obj)
                if not clones or not obj:IsDescendantOf(workspace) then return end
                if obj:IsA("Model") then queue(obj) end
                if obj:IsA("Folder") or obj:IsA("Model") then
                    for _,child in ipairs(obj:GetDescendants()) do
                        if child:IsA("Model") and child:FindFirstChild("Head") then queue(child) end
                    end
                end
            end
            for _,tag in ipairs({"PlayerClone","AvatarClone","CharacterClone","Clone","NPC"}) do
                watchers[#watchers+1]=collection:GetInstanceAddedSignal(tag):Connect(recheckTagged)
                watchers[#watchers+1]=collection:GetInstanceRemovedSignal(tag):Connect(recheckTagged)
            end
            initial,cursor=ui.mapSnapshot(),1
            scheduleClones()
        end
        function ui.restoreClones() ui.setCloneMode(false) end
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
            cfg.profile.Text=cfg.buttons[ui.preferences.profile].Text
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
            if closed or page.Parent~=host then return end
            local v=ui.currentOptimization()
            draw(v)
            ui.setLiteMode(v.liteMode)
            ui.setSceneLevel(v.sceneLevel)
            ui.setPlayerVisibility(v.hidePlayers,choices[v.playerLevel])
            ui.setVisualOptions(v)
            ui.setCloneMode(v.removeClones and "hide" or v.simplifyClones and "simple" or false)
        end
        local function edit(key,value)
            local previous=ui.currentOptimization()
            if previous[key]==value then return end
            if previous~=ui.preferences then
                for k in pairs(ui.optimizationDefaults) do ui.savePreference(k,previous[k]) end
                ui.savePreference("profile",4)
            end
            if value and key=="simplifyClones" then ui.savePreference("removeClones",false) end
            if value and key=="removeClones" then ui.savePreference("simplifyClones",false) end
            ui.savePreference(key,value)
            apply()
        end
        local function stopDrag(commit)
            local d=dragging
            if not d then return end
            dragging=nil
            for _,conn in ipairs(d.listeners) do conn:Disconnect() end
            if closed then return end
            cfg.list.ScrollingEnabled=true
            if commit and d.index and ui.visible then edit(d.key,d.index) else draw(ui.currentOptimization()) end
        end
        local focusConnection
        local function setOpen(open)
            if focusConnection then focusConnection:Disconnect(); focusConnection=nil end
            if closed then return end
            if open then
                stopDrag(false)
                focusConnection=input.WindowFocusReleased:Connect(function() setOpen(false) end)
            end
            cfg.menu.Visible=open
            cfg.dismiss.Visible=open
            cfg.list.ScrollingEnabled=not open and not dragging
        end
        connect(cfg.profile.Activated,function()
            if closed or not ui.visible then return end
            setOpen(not cfg.menu.Visible)
        end)
        connect(cfg.dismiss.Activated,function() setOpen(false) end)
        local function preview(x)
            local c=cfg.sliders[dragging.key]
            local fraction=math.clamp((x-c.track.AbsolutePosition.X)/math.max(1,c.track.AbsoluteSize.X),0,1)
            dragging.index=1+math.floor(fraction*(#choices-1)+0.5)
            drawSlider(dragging.key,dragging.index,false)
        end
        -- Nenhum evento global de movimento fica conectado com os controles em repouso.
        for k,c in pairs(cfg.sliders) do
            connect(c.hit.InputBegan,function(io)
                local touch=io.UserInputType==Enum.UserInputType.Touch
                if closed or not ui.visible or cfg.menu.Visible or dragging or not c.hit.Active or not (touch or io.UserInputType==Enum.UserInputType.MouseButton1) then return end
                local d={key=k,listeners={}}
                dragging=d
                cfg.list.ScrollingEnabled=false
                preview(io.Position.X)
                d.listeners[1]=input.InputChanged:Connect(function(event)
                    if dragging~=d then return end
                    if (touch and event==io) or (not touch and event.UserInputType==Enum.UserInputType.MouseMovement) then
                        preview(event.Position.X)
                    end
                end)
                d.listeners[2]=input.InputEnded:Connect(function(event)
                    if dragging~=d then return end
                    if event==io or (not touch and event.UserInputType==Enum.UserInputType.MouseButton1) then
                        stopDrag(event.UserInputState~=Enum.UserInputState.Cancel)
                    end
                end)
                d.listeners[3]=input.WindowFocusReleased:Connect(function()
                    if dragging==d then stopDrag(false) end
                end)
            end)
        end
        function ui.cancelPreview()
            stopDrag(false)
            setOpen(false)
        end
        for i,b in ipairs(cfg.buttons) do
            connect(b.Activated,function()
                if closed or not ui.visible or not cfg.menu.Visible then return end
                setOpen(false)
                if ui.preferences.profile==i then return end
                ui.savePreference("profile",i)
                apply()
            end)
        end
        for key,t in pairs(cfg.toggles) do
            connect(t.button.Activated,function()
                if closed or not ui.visible or cfg.menu.Visible then return end
                stopDrag(false)
                edit(key,not ui.currentOptimization()[key])
            end)
        end
        connect(cfg.reset.Activated,function()
            if closed or not ui.visible or cfg.menu.Visible then return end
            stopDrag(false)
            for k,v in pairs(ui.optimizationDefaults) do ui.savePreference(k,v) end
            ui.savePreference("profile",4)
            cfg.list.CanvasPosition=Vector2.zero
            apply()
        end)
        ui.applyOptimizationPreferences=apply
        draw(ui.currentOptimization())
    end

    -- Remover esta aba não deve remover a janela, a página hospedeira nem os irmãos.
    local handle={withinSceneRange=ui.withinSceneRange}
    local visibilitySignals={}
    local function clearVisibilitySignals()
        for _,connection in ipairs(visibilitySignals) do connection:Disconnect() end
        table.clear(visibilitySignals)
    end
    local function shutdown(destroyContent)
        if closed then return end
        closed=true
        active=nil
        if onLiteMode then onLiteMode(false) end
        ui.cancelPreview()
        clearVisibilitySignals()
        for _,connection in ipairs(connections) do connection:Disconnect() end
        table.clear(connections)
        ui.restoreRenderDistance()
        ui.restoreHiddenPlayers()
        ui.restoreClones()
        ui.restoreVisualOptions()
        if destroyContent then page:Destroy() end
    end
    function handle:Destroy()
        shutdown(true)
    end
    function handle:getPreferences()
        return table.clone(ui.preferences)
    end

    -- Uma aba oculta mantém os filtros e cancela o arrasto em andamento.
    -- Observar apenas a cadeia desta página, sem verificar a interface a cada quadro.
    local function updateVisibility()
        if closed then return end
        local visible=true
        local node=page
        while node and node~=playerGui do
            if (node:IsA("GuiObject") and not node.Visible) or (node:IsA("LayerCollector") and not node.Enabled) then
                visible=false
                break
            end
            node=node.Parent
        end
        ui.visible=visible and node==playerGui
        if not ui.visible then ui.cancelPreview() end
    end
    local function watchParents()
        if closed then return end
        if page.Parent~=host or not host:IsDescendantOf(playerGui) then
            shutdown(true)
            return
        end
        clearVisibilitySignals()
        local node=page
        while node and node~=playerGui do
            local property
            if node:IsA("GuiObject") then property="Visible"
            elseif node:IsA("LayerCollector") then property="Enabled" end
            if property then
                local signal=node:GetPropertyChangedSignal(property)
                visibilitySignals[#visibilitySignals+1]=signal:Connect(updateVisibility)
            end
            node=node.Parent
        end
        updateVisibility()
    end
    active={host=host,handle=handle}
    connect(page.Destroying,function() shutdown(false) end)
    page.Parent=host
    connect(page.AncestryChanged,watchParents)
    watchParents()
    ui.applyOptimizationPreferences()
    return handle

end

return Optimization

    end
    local optimization=buildOptimizationModule()
    ui.mountOptimization=function()
        if ui.optimizationHandle then return end
        local ok,handle=pcall(optimization.mount,ui.optimizationPage,ui.preferences,
            function(key,value) ui.savePreference(key,value) end,
            function(enabled) ui.optimizationLiteMode=enabled end,
            function(frame,outline)
                table.insert(ui.contentHover,{frame=frame,stroke=outline,hovered=false})
            end)
        if ok then ui.optimizationHandle=handle
        else warn("[Jamerson v"..ui.version.."] Otimização: "..tostring(handle)) end
    end
    ui.restoreOptimization=function()
        if ui.optimizationHandle then
            ui.optimizationHandle:Destroy()
            ui.optimizationHandle=nil
        end
    end
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-11] INTERFACE: HOVER E ESTATÍSTICAS
-- [JM-DOC] Realce de bordas, atualização de métricas do dashboard e notificações de percursos.
-- [JM-DOC] =============================================================
do
    local input=game:GetService("UserInputService")
    local guiService=game:GetService("GuiService")
    local normal=Color3.fromRGB(47,47,51)
    local highlighted=Color3.fromRGB(120,120,120)
    -- [JM-DOC] Testa se um ponto está dentro do retângulo de um elemento de interface.
    local function contains(obj,point)
        local pos,size=obj.AbsolutePosition,obj.AbsoluteSize
        return size.X>0 and size.Y>0 and point.X>=pos.X and point.Y>=pos.Y and point.X<=pos.X+size.X and point.Y<=pos.Y+size.Y
    end
    connect(RunService.RenderStepped,function()
        if closed then return end
        local point=input:GetMouseLocation()
        if not gui.IgnoreGuiInset then point=point-guiService:GetGuiInset() end
        local enabled=gui.Enabled and input.MouseEnabled
        for i=#ui.contentHover,1,-1 do
            local entry=ui.contentHover[i]
            local frame=entry.frame
            if not frame.Parent then
                if entry.tween then entry.tween:Cancel() end
                table.remove(ui.contentHover,i)
            else
                local floating=ui.CombatFloatingWindow
                local inFloating=floating and floating.Visible and frame:IsDescendantOf(floating)
                local hovered=enabled and (panel.Visible or inFloating) and (not ui.optimizationLiteMode or frame:GetAttribute("CombatHover")==true) and contains(frame,point)
                local ancestor=frame
                while hovered and ancestor and ancestor~=gui do
                    if ancestor:IsA("GuiObject") and (not ancestor.Visible or (ancestor.ClipsDescendants and not contains(ancestor,point))) then
                        hovered=false
                    end
                    ancestor=ancestor.Parent
                end
                if hovered~=entry.hovered then
                    entry.hovered=hovered
                    if entry.tween then entry.tween:Cancel() end
                    local props={Color=hovered and highlighted or normal}
                    if frame:GetAttribute("HoverOutlineOnly") then
                        props.Transparency=hovered and 0.25 or 1
                    end
                    if ui.optimizationLiteMode then
                        for key,value in pairs(props) do entry.stroke[key]=value end
                        entry.tween=nil
                    else
                        entry.tween=ui.tweenService:Create(entry.stroke,TweenInfo.new(ui.motion(hovered and 0.16 or 0.22),Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
                        entry.tween:Play()
                    end
                end
            end
        end
    end)
end
do
    local d=ui.homeDashboard
    local statsService=game:GetService("Stats")
    local count,elapsed=0,0
    -- [JM-DOC] Atualiza uma métrica e mantém uma janela de amostras para o painel.
    local function updateMetric(m,value,isPing)
        if type(value)~="number" or value~=value or value<0 or value==math.huge then return end
        value=math.floor(value+0.5)
        table.insert(m.values,value)
        if #m.values>40 then table.remove(m.values,1) end
        if not ui.homePage.Visible or not panel.Visible then return end
        local lo,hi,sum=math.huge,0,0
        for _,v in ipairs(m.values) do lo=math.min(lo,v); hi=math.max(hi,v); sum=sum+v end
        m.value.Text=tostring(value)..' <font size="10" color="#A6A6AF">'..m.unit..'</font>'
        m.range.Text=string.format("min %d  méd %d  máx %d",lo,math.floor(sum/#m.values+0.5),hi)
        local ceiling=math.max(isPing and 200 or 60,hi)
        local pad=40-#m.values
        for i,bar in ipairs(m.bars) do
            local v=m.values[i-pad]
            bar.Visible=v~=nil
            if v then
                bar.Size=UDim2.fromOffset(3.3,math.max(2,36*v/ceiling))
                local good=isPing and v<=100 or not isPing and v>=50
                local mid=isPing and v<=180 or not isPing and v>=25
                bar.BackgroundColor3=good and Color3.fromRGB(100,216,128) or mid and Color3.fromRGB(228,181,90) or Color3.fromRGB(218,92,96)
            end
        end
    end
    connect(RunService.RenderStepped,function(dt)
        count=count+1
        elapsed=elapsed+dt
        if elapsed<0.5 then return end
        local fps=count/math.max(elapsed,0.001)
        count,elapsed=0,0
        updateMetric(d.fps,fps,false)
        local ok,ping=pcall(function() return statsService.Network.ServerStatsItem["Data Ping"]:GetValue() end)
        if ok then updateMetric(d.ping,ping,true) end
        if not ui.homePage.Visible or not panel.Visible then return end
        d.players.Text=string.format("%d/%d",#Players:GetPlayers(),Players.MaxPlayers)
        d.execs.Text=tostring(ui.serverExecutions)
        local seconds=math.floor(os.clock()-ui.sessionStarted)
        d.session.Text=seconds>=3600 and string.format("%dh %02dm",math.floor(seconds/3600),math.floor(seconds/60)%60) or string.format("%dm %02ds",math.floor(seconds/60),seconds%60)
    end)
end
do
    local toast=Instance.new("Frame",gui)
    toast.Name="CourseNotification"
    toast.AnchorPoint=Vector2.new(1,1)
    toast.Position=UDim2.new(1,-16,1,-18)
    toast.Size=UDim2.fromOffset(250,65)
    toast.BackgroundColor3=Color3.fromRGB(24,24,27)
    toast.BackgroundTransparency=1
    toast.BorderSizePixel=0
    toast.Visible=false
    toast.ZIndex=65
    Instance.new("UICorner",toast).CornerRadius=UDim.new(0,12)
    local border=Instance.new("UIStroke",toast)
    border.Color=Color3.fromRGB(99,99,106)
    border.Transparency=1
    local scale=Instance.new("UIScale",toast)
    scale.Scale=ui.scale.Scale
    connect(ui.scale:GetPropertyChangedSignal("Scale"),function() scale.Scale=ui.scale.Scale end)
    local symbol=label("✓",15,8,23,26,20,Color3.fromRGB(98,213,128),toast)
    local title=label("Parkour",45,7,175,21,14,Color3.fromRGB(98,213,128),toast)
    title.Font=Enum.Font.GothamBold
    local desc=label("",45,29,190,18,12,Color3.fromRGB(226,226,232),toast)
    local close=Instance.new("TextButton",toast)
    close.Size=UDim2.fromOffset(22,22)
    close.Position=UDim2.fromOffset(222,5)
    close.BackgroundTransparency=1
    close.TextColor3=Color3.fromRGB(205,205,213)
    close.TextSize=16
    close.Text="×"
    close.Modal=false
    local track=ui.surface(toast,16,54,218,4,Color3.fromRGB(76,76,82),2)
    local bar=Instance.new("Frame",track)
    bar.Size=UDim2.fromScale(1,1)
    bar.BackgroundColor3=Color3.fromRGB(98,213,128)
    bar.BorderSizePixel=0
    Instance.new("UICorner",bar).CornerRadius=UDim.new(0,2)
    for _,obj in ipairs({symbol,title,desc,close,track}) do obj.ZIndex=66 end
    bar.ZIndex=67
    local fades={
        {toast,"BackgroundTransparency",0.04},
        {border,"Transparency",0.30},
        {symbol,"TextTransparency",0},
        {title,"TextTransparency",0},
        {desc,"TextTransparency",0},
        {close,"TextTransparency",0},
        {track,"BackgroundTransparency",0},
        {bar,"BackgroundTransparency",0}
    }
    -- [JM-DOC] Anima a opacidade da notificação.
    local function setOpacity(visible,duration)
        for i,item in ipairs(fades) do
            local target=visible and item[3] or 1
            if duration==0 then
                local prior=ui.tweens["toastOpacity"..i]
                if prior then prior:Cancel() end
                item[1][item[2]]=target
            else
                ui.tween(item[1],duration,{[item[2]]=target},"toastOpacity"..i)
            end
        end
    end
    setOpacity(false,0)
    local generation=0
    local progressTween
    local function position(offset)
        local corner=ui.preferences.toastCorner
        local right=corner==2 or corner==4
        local bottom=corner>2
        local x,y=right and 1 or 0,bottom and 1 or 0
        toast.AnchorPoint=Vector2.new(x,y)
        return UDim2.new(x,right and -16 or 16,y,(bottom and -1 or 1)*(18-offset))
    end
    local function hide()
        generation=generation+1
        local token=generation
        if progressTween then progressTween:Cancel(); progressTween=nil end
        setOpacity(false,0.20)
        local t=ui.tween(toast,0.20,{Position=position(10)},"courseToast")
        t.Completed:Once(function(state)
            if not closed and token==generation and state==Enum.PlaybackState.Completed then toast.Visible=false end
        end)
    end
    connect(close.Activated,hide)
    function ui.refreshToast()
        if not toast.Visible or not progressTween then return end
        if ui.tweens.courseToast then ui.tweens.courseToast:Cancel() end
        if ui.tweens.toastOpacity1 then ui.tweens.toastOpacity1:Cancel() end
        toast.Position=position(0)
        toast.BackgroundTransparency=ui.preferences.toastAlpha/100
    end
    -- [JM-DOC] Exibe uma notificação de percurso, com mensagem e indicação de sucesso.
    function ui.notifyCourse(name,message,success,overrideColor,alwaysShow)
        if closed or (ui.preferences.alertsOnly and not alwaysShow and (success or overrideColor)) then return end
        fades[1][3]=ui.preferences.toastAlpha/100
        generation=generation+1
        local token=generation
        if progressTween then progressTween:Cancel() end
        local color=overrideColor or (success and Color3.fromRGB(123,245,155) or Color3.fromRGB(255,197,112))
        symbol.Text=success and "✓" or "!"
        symbol.TextColor3=color
        title.Text=name
        title.TextColor3=color
        desc.Text=message
        bar.BackgroundColor3=color
        bar.Size=UDim2.fromScale(1,1)
        if not toast.Visible then
            toast.Position=position(10)
            setOpacity(false,0)
        end
        toast.Visible=true
        setOpacity(true,0.18)
        ui.tween(toast,0.24,{Position=position(0)},"courseToast")
        progressTween=ui.tweenService:Create(bar,TweenInfo.new(ui.preferences.toastSeconds,Enum.EasingStyle.Linear),{Size=UDim2.fromScale(0,1)})
        progressTween.Completed:Once(function(state)
            if not closed and generation==token and state==Enum.PlaybackState.Completed then hide() end
        end)
        progressTween:Play()
    end
    connect(gui.Destroying,function() if progressTween then progressTween:Cancel() end end)
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-12] TAS: ESTADO E CAPTURA
-- [JM-DOC] Conversões de dados, estado do personagem, captura de quadros e funções de edição.
-- [JM-DOC] =============================================================
-- [JM-DOC] Serializa Vector3 como uma lista de três números.
local function vec(v) return {v.X, v.Y, v.Z} end
-- [JM-DOC] Serializa CFrame como seus componentes numéricos.
local function cf(c) return {c:GetComponents()} end
-- [JM-DOC] Reconstrói Vector3 a partir de uma lista.
local function v3(v) return Vector3.new(v[1], v[2], v[3]) end
-- [JM-DOC] Reconstrói CFrame a partir dos componentes armazenados.
local function cframe(v) return CFrame.new(table.unpack(v)) end
-- [JM-DOC] Relógio monotônico utilizado para intervalos internos.
local function now() return os.clock() end
-- [JM-DOC] Atualiza o texto de estado.
local function setStatus(s)
    if not closed then status.Text = s end
end
-- [JM-DOC] Retorna o tempo associado ao estado atual.
local function elapsed()
    if mode == "step" then return clock end
    if mode == "record" then
        if ui.tasSlow then return ui.tasSlow.time end
        return math.max(0,savedElapsed+(now()-recordStart))
    elseif mode == "replay" then
        return math.min(clock,math.max(0,ui.replayOffset+(now()-ui.replayStamp)*ui.tasReplayRate))
    end
    return clock
end
-- [JM-DOC] Sincroniza os elementos de interface com o estado do TAS.
local function update()
    if closed then return end
    local t = elapsed()
    stats.Text = string.format("%02d:%02d.%03d", math.floor(t/60), math.floor(t%60), math.floor(t*1000)%1000)
    ui.tasFrameCount.Text=tostring(#frames)..(#frames==1 and " frame" or " frames")
    local capturing = mode == "record" or mode == "paused" or mode == "step"
    if primary then primary.Text = capturing and not ui.tasAdvanced and "Controles do TAS" or "Iniciar TAS" end
    if exportButton then
        local canSave = not exporting and mode == "idle" and #frames >= 2
        exportButton.Text = exporting and "Salvando..." or "Salvar"
        exportButton.Active = canSave
        exportButton.AutoButtonColor = canSave
        exportButton.TextColor3 = canSave and Color3.fromRGB(237,237,240) or muted
    end
    progress.Size = UDim2.fromScale(mode == "replay" and clock > 0 and math.clamp(t/clock, 0, 1) or (#frames > 0 and mode == "idle" and 1 or 0), 1)

end
-- [JM-DOC] Obtém as referências atuais do personagem.
local function character()
    local char = player.Character
    if not char then return false end
    root = char:FindFirstChild("HumanoidRootPart")
    hum = char:FindFirstChildOfClass("Humanoid")
    return root ~= nil and hum ~= nil and hum.Health > 0
end
-- [JM-DOC] Verifica a disponibilidade do personagem.
local function validCharacter()
    return root and root.Parent and hum and hum.Parent and hum.Health > 0 and player.Character == root.Parent
end
-- O relógio do TAS mede o tempo do percurso. A contagem usa segundos reais.
ui.tasRate=1
ui.tasCountdown=3
ui.tasReplayRate=1
do
    -- A câmera lenta da gravação atua só no avatar local. Aceleração varia com
    -- a taxa ao quadrado, velocidade com a taxa e distância permanece igual.
    local function setScaled(s,key,factor)
        local current=s.hum[key]
        if s.applied[key]~=current then s.original[key]=current end
        local value=s.original[key]*factor
        if current~=value then s.hum[key]=value end
        s.applied[key]=s.hum[key]
    end
    local function horizontal(v)
        return Vector3.new(v.X,0,v.Z)
    end
    local function movingState(h)
        local state=h:GetState()
        return state==Enum.HumanoidStateType.Running or state==Enum.HumanoidStateType.Jumping
            or state==Enum.HumanoidStateType.Freefall or state==Enum.HumanoidStateType.Landed
    end
    -- Mede a resposta do próprio personagem em velocidade normal. Desconsidera
    -- o último passo da arrancada (limitado pela velocidade alvo) e impactos.
    local motion={}
    function ui.observeTasMotion(dt)
        local char=player.Character
        if ui.tasSlow or not char or (mode~="idle" and mode~="record" and mode~="paused")
            or ui.tasResume or not dt or dt<=0 or dt>0.1 then
            motion.v=nil
            return
        end
        if motion.char~=char or not motion.h or not motion.r or motion.h.Parent~=char or motion.r.Parent~=char then
            motion={char=char,h=char:FindFirstChildOfClass("Humanoid"),r=char:FindFirstChild("HumanoidRootPart")}
        end
        local h,r=motion.h,motion.r
        if not h or not r or not r:IsA("BasePart") or r.Anchored or h.Sit or h.PlatformStand or h.Health<=0
            or h.WalkSpeed<=0 or h.MoveDirection.Magnitude<0.05 or not movingState(h) then
            motion.v=nil
            return
        end
        local air=h.FloorMaterial==Enum.Material.Air
        local v=horizontal(r.AssemblyLinearVelocity)
        if motion.v and motion.air==air and motion.speed==h.WalkSpeed then
            local gain=v-motion.v
            local needed=motion.target-motion.v
            local amount=gain.Magnitude
            -- Perto da velocidade desejada, pequenas oscilações não medem a arrancada.
            if needed.Magnitude>h.WalkSpeed*0.2 and amount>0.05 and amount<needed.Magnitude*0.95
                and gain:Dot(needed)>0.98*amount*needed.Magnitude then
                local value=amount/motion.dt
                local key=air and "airControl" or "groundControl"
                local ref=motion[key]
                if not ref or ref.speed~=h.WalkSpeed then ref={speed=h.WalkSpeed} end
                if ref.sample and math.abs(value-ref.sample)<=value*0.2 then
                    ref.accel=(value+ref.sample)*0.5
                end
                ref.sample=value
                motion[key]=ref
            end
        end
        motion.v,motion.dt,motion.air,motion.speed=v,dt,air,h.WalkSpeed
        motion.target=horizontal(h.MoveDirection)*h.WalkSpeed
    end
    -- Limita a variação do comando durante um único passo, sem segurar
    -- as teclas do jogador nem misturar a resposta do chão com a do ar.
    local function prepareMotion(s,dt)
        if motion.r~=root or motion.h~=hum or s.applied.WalkSpeed<=0 then return end
        local ref=motion[hum.FloorMaterial==Enum.Material.Air and "airControl" or "groundControl"]
        if not ref or not ref.accel or ref.speed~=s.original.WalkSpeed or not movingState(hum) then return end
        local v=horizontal(root.AssemblyLinearVelocity)
        local input=hum.MoveDirection
        local speed=s.applied.WalkSpeed
        local delta=horizontal(input)*speed-v
        local budget=ref.accel*dt*s.rate*s.rate
        if input.Magnitude<0.01 or delta.Magnitude<=budget or v.Magnitude>speed+0.01 then return end
        s.input=input
        hum:Move((v+delta.Unit*budget)/speed,false)
        s.appliedInput=hum.MoveDirection
    end
    local function restoreMotion(s)
        if not s.input then return end
        local input=s.input
        s.input=nil
        if s.hum.Parent and s.hum.Health>0 and not s.hum.Sit and not s.hum.PlatformStand
            and s.hum.MoveDirection==s.appliedInput then
            s.hum:Move(input,false)
        end
    end
    function ui.endTasSlow()
        local s=ui.tasSlow
        if not s then return end
        ui.tasSlow=nil
        restoreMotion(s)
        if s.force then s.force:Destroy() end
        if s.attachment then s.attachment:Destroy() end
        if s.hum.Parent then
            for key,value in pairs(s.original) do
                if s.hum[key]==s.applied[key] then s.hum[key]=value end
            end
        end
        if s.scaled and s.root.Parent and not s.root.Anchored and s.hum.Health>0 and not s.hum.Sit
            and not s.hum.PlatformStand and not (ui.courseRestrained and ui.courseRestrained()) then
            s.root.AssemblyLinearVelocity=s.root.AssemblyLinearVelocity/s.rate
            s.root.AssemblyAngularVelocity=s.root.AssemblyAngularVelocity/s.rate
        end
        for track,speed in pairs(s.tracks) do
            pcall(function()
                if track.IsPlaying and track.Speed==speed.applied then track:AdjustSpeed(speed.original) end
            end)
        end
    end
    function ui.stepTasSlow(dt)
        local s=ui.tasSlow
        if not s then return end
        if mode~="record" or not validCharacter() or root~=s.root or hum~=s.hum
            or root.Anchored or hum.Sit or hum.PlatformStand or root.AssemblyMass==math.huge
            or not s.force.Parent or not s.attachment.Parent or (ui.courseRestrained and ui.courseRestrained()) then
            return false
        end
        setScaled(s,"WalkSpeed",s.rate)
        setScaled(s,"JumpPower",s.rate)
        setScaled(s,"JumpHeight",s.rate*s.rate)
        s.force.Force=Vector3.new(0,root.AssemblyMass*workspace.Gravity*(1-s.rate*s.rate),0)
        -- Só o passo de física consome tempo. Abrir, trocar a taxa ou parar
        -- entre dois passos não encurta o próximo quadro.
        if dt and dt>0 and dt<math.huge then
            restoreMotion(s)
            s.time=s.time+dt*s.rate
            s.dt=dt
            s.from=root.Position
            if not ui.resumeAnimation then prepareMotion(s,dt) end
        end
        return true
    end
    -- A velocidade pedida ao Humanoid pode ser reaplicada pelo jogo durante
    -- o passo. Confere o avanço real antes de converter a velocidade para 1×.
    function ui.finishTasStep(s)
        restoreMotion(s)
        local dt=s.dt
        s.dt=nil
        if not dt or dt>0.1 or s.root~=root or s.hum~=hum or root.Anchored
            or hum.PlatformStand or hum.Sit then return end
        if not movingState(hum) then return end
        local velocity=root.AssemblyLinearVelocity
        local planar=horizontal(velocity)
        local shift=horizontal(root.Position-s.from)
        local limit=math.max(s.applied.WalkSpeed,s.carry)
        local speed=planar.Magnitude
        local length=shift.Magnitude
        local input=horizontal(hum.MoveDirection)
        -- Preserva o impulso de entrada, a queda e deslocamentos externos.
        if limit>0 and input.Magnitude>0.01 and shift:Dot(input)>0.95*length*input.Magnitude
            and length<=s.original.WalkSpeed*dt+0.1
            and (length>limit*dt+0.001 or speed>limit+0.01)
            and not (ui.courseRestrained and ui.courseRestrained()) then
            if length>limit*dt+0.001 then
                root.CFrame=root.CFrame+shift*(limit*dt/length-1)
            end
            if speed>limit and planar:Dot(input)>0 then
                velocity=velocity+planar*(limit/speed-1)
                speed=limit
            end
            root.AssemblyLinearVelocity=velocity
        end
        s.carry=math.min(limit,speed)
    end
    local function startSlow(rate)
        if not validCharacter() or root.Anchored or hum.Sit or hum.PlatformStand or
            (ui.courseRestrained and ui.courseRestrained()) then return false end
        local s={rate=rate,root=root,hum=hum,original={},applied={},tracks={},
            time=clock,carry=horizontal(root.AssemblyLinearVelocity).Magnitude*rate}
        ui.tasSlow=s
        s.attachment=Instance.new("Attachment",root)
        s.attachment.Name="TASSlowAnchor"
        s.force=Instance.new("VectorForce")
        s.force.Name="TASSlowGravity"
        s.force.Attachment0=s.attachment
        s.force.ApplyAtCenterOfMass=true
        s.force.RelativeTo=Enum.ActuatorRelativeTo.World
        s.force.Force=Vector3.zero
        s.force.Parent=root
        -- Mede as faixas em 1× antes de reduzir o movimento do personagem.
        ui.slowTasAnimations()
        root.AssemblyLinearVelocity=root.AssemblyLinearVelocity*rate
        root.AssemblyAngularVelocity=root.AssemblyAngularVelocity*rate
        s.scaled=true
        return ui.stepTasSlow()
    end
    function ui.startTasSlow()
        if ui.tasRate==1 or not ui.tasAdvanced or mode~="record" or ui.tasSlow then return end
        local ok,ready=pcall(startSlow,ui.tasRate)
        if not ok or not ready then
            ui.endTasSlow()
            ui.tasRate=1
            ui.notifyCourse("TAS","Câmera lenta indisponível. Gravação em 1×.",false)
        end
    end
    function ui.setTasRate(rate)
        if rate~=1 and rate~=0.5 and rate~=0.25 then return end
        if ui.tasRate==rate or ui.courseRunning or ui.markerCourse or (mode=="replay" and not ui.manualAdvancedReplay) then return end
        local t=now()
        if mode=="record" then
            if not ui.tasAdvanced or not validCharacter() then return end
            savedElapsed=ui.tasSlow and ui.tasSlow.time or clock
            ui.tasFirstStep=rate==1 or nil
            recordStart=t
            ui.endTasSlow()
        elseif mode=="replay" then
            local at=ui.replayOffset+(t-ui.replayStamp)*ui.tasReplayRate
            ui.replayStamp,ui.replayOffset,ui.tasReplayRate=t,at,rate
        end
        if ui.changeGhostSpeed then ui.changeGhostSpeed(rate,t) end
        ui.tasRate=rate
        if mode=="record" then ui.startTasSlow() end
    end
    -- Velocidade que o arquivo deve usar em 1×. O Animator pode reaplicar
    -- sua própria velocidade entre dois passos, inclusive no meio da corrida.
    function ui.tasAnimationSpeed(s,track)
        local speed=track.Speed
        local last=s.tracks[track]
        if last then
            if speed==last.applied then return last.original end
            if not last.byMotion and speed==last.original then return speed end
        end
        local pace=math.abs(speed)
        if not s.scaled or pace==0 or pace>=1 or not track.Looped then return speed end
        -- Algumas passadas começam com a velocidade já reduzida pelo Animate.
        -- Confere o ritmo pelo deslocamento horizontal, inclusive durante o salto.
        local name=(track.Name.." "..(track.Animation and track.Animation.Name or "")):lower()
        if name:find("run",1,true) or name:find("walk",1,true)
            or name:find("sprint",1,true) or name:find("corr",1,true) then
            local v=s.root.AssemblyLinearVelocity
            local stride=math.sqrt(v.X*v.X+v.Z*v.Z)/16
            local limit=math.max(1.5*s.rate,(s.applied.WalkSpeed or 0)/16*1.25)
            if pace==s.rate or (pace<=limit and math.abs(pace-stride)<=stride*0.25) then
                return speed/s.rate
            end
        end
        return speed
    end
    function ui.slowTasAnimations()
        local s=ui.tasSlow
        if not s or not validCharacter() or hum~=s.hum then return end
        local animator=hum:FindFirstChildOfClass("Animator")
        if not animator then return end
        local playing={}
        for _,track in ipairs(animator:GetPlayingAnimationTracks()) do
            if track.IsPlaying and track.Speed~=0 then
                local timing=s.tracks[track]
                if not timing or track.Speed~=timing.applied then
                    local original=ui.tasAnimationSpeed(s,track)
                    local target=original*s.rate
                    local byMotion=track.Speed==target
                    if not byMotion then track:AdjustSpeed(target) end
                    timing={original=original,applied=track.Speed,byMotion=byMotion}
                    -- Se a próxima faixa falhar, a saída já pode restaurar esta.
                    s.tracks[track]=timing
                end
                playing[track]=timing
            end
        end
        s.tracks=playing
    end
end
local animSession
-- [JM-DOC] Identificador de uma articulação no modelo.
local function jointKey(joint, char)
    local names = {}
    local item = joint
    while item and item ~= char do
        table.insert(names, 1, tostring(#item.Name)..":"..item.Name)
        item = item.Parent
    end
    if item ~= char then return nil end
    return table.concat(names,"/")
end
-- [JM-DOC] Reúne as articulações do personagem para os dados de pose.
local function collectJoints(char)
    local joints = {}
    for _, item in ipairs(char:GetDescendants()) do
        if item:IsA("Motor6D") or item:IsA("Bone") then
            local key = jointKey(item,char)
            if key then joints[key] = item end
        end
    end
    return joints
end
-- [JM-DOC] Captura as informações de pose.
local function capturePose()
    local pose = {}
    for key, joint in pairs(collectJoints(root.Parent)) do
        pose[key] = cf(joint.Transform)
    end
    return pose
end
-- [JM-DOC] Representação de um quadro da gravação.
local function snapshot(t)
    local camera = workspace.CurrentCamera
    local pose = cf(root.CFrame)
    local slow=ui.tasSlow
    local rate=slow and slow.rate or 1
    local velocity=vec(root.AssemblyLinearVelocity/rate)
    local animations = {}
    local animator = hum:FindFirstChildOfClass("Animator")
    if animator then
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            local animation = track.Animation
            if animation then
                local speed=slow and ui.tasAnimationSpeed(slow,track) or track.Speed
                animations[#animations+1] = {Name=track.Name, Id=animation.AnimationId, Time=track.TimePosition, Weight=track.WeightCurrent, Speed=speed, Priority=track.Priority.Name, Looped=track.Looped}
            end
        end
    end
    return {
        t=t, time=t, position=vec(root.Position), rotation=pose, CCFrame=pose,
        velocity=velocity, VVelocity=velocity, angularVelocity=vec(root.AssemblyAngularVelocity/rate),
        moveDirection=vec(hum.MoveDirection),
        CCameraCFrame=camera and cf(camera.CFrame) or {}, animations=animations, jointPose=capturePose(),
        speed=slow and slow.original.WalkSpeed or hum.WalkSpeed, state=hum:GetState().Name, floor=hum.FloorMaterial.Name,
        grounded=hum.FloorMaterial~=Enum.Material.Air, air=hum.FloorMaterial==Enum.Material.Air,
        jumpPower=slow and slow.original.JumpPower or hum.JumpPower,
        jumpHeight=slow and slow.original.JumpHeight or hum.JumpHeight, useJumpPower=hum.UseJumpPower,
        gravity=workspace.Gravity
    }
end
-- [JM-DOC] Adiciona um quadro à sequência de dados.
local function appendFrame(t)
    if #frames >= maxFrames then return false end
    if #frames > 0 and t <= frames[#frames].t then return true end
    frames[#frames+1] = snapshot(t)
    clock = t
    return true
end
-- [JM-DOC] Coloca o estado da sessão em pausa física.
local function freeze()
    if freezeRoot == root then return end
    freezeRoot = root
    freezeOriginal = root.Anchored
    freezeVelocity = root.AssemblyLinearVelocity
    freezeAngular = root.AssemblyAngularVelocity
    root.Anchored = true
end
-- [JM-DOC] Restaura o estado físico após a pausa.
local function unfreeze(velocity, angular)
    if freezeRoot and freezeRoot.Parent then
        freezeRoot.Anchored = freezeOriginal
        if not freezeOriginal then
            freezeRoot.AssemblyLinearVelocity = velocity or freezeVelocity or Vector3.zero
            freezeRoot.AssemblyAngularVelocity = angular or freezeAngular or Vector3.zero
        end
    end
    freezeRoot, freezeOriginal, freezeVelocity, freezeAngular = nil, nil, nil, nil
end
-- [JM-DOC] Rotina que aplica um quadro armazenado.
local function applyFrame(f)
    if not validCharacter() then return end
    root.CFrame = cframe(f.CCFrame)
    freezeVelocity = v3(f.VVelocity)
    freezeAngular = v3(f.angularVelocity)
    ui.tasHeldFrame=f
    ui.tasHeldJoints=collectJoints(root.Parent)
    for key, transform in pairs(f.jointPose or {}) do
        local joint=ui.tasHeldJoints[key]
        if joint and joint.Parent then joint.Transform=cframe(transform) end
    end
    if ui.tasResume and not ui.tasResume.replay then return end
    local animator=hum:FindFirstChildOfClass("Animator")
    if animator then
        local saved={}
        for _,a in ipairs(f.animations or {}) do
            if a.Id then saved[a.Id]=a end
        end
        for _,track in ipairs(animator:GetPlayingAnimationTracks()) do
            local a=track.Animation and saved[track.Animation.AnimationId]
            if a then
                pcall(function()
                    if track.Length>0 then track.TimePosition=math.clamp(tonumber(a.Time) or 0,0,math.max(0,track.Length-0.0001)) end
                end)
            end
        end
    end
end
-- [JM-DOC] Marca uma gravação como editada e sinaliza atualização da biblioteca.
function ui.tasMarkEdited(deferLibrary)
    if activeSaveId then
        activeSaveId=nil
        if nameBox then
            local name=nameBox.Text:match("^%s*(.-)%s*$")
            if name~="" then nameBox.Text=name.." - editado" end
        end
        if deferLibrary then
            ui.tasLibraryPending=true
        else
            refreshLibrary()
        end
    end
    ui.tasAuditCache=nil
end
ui.tasHistory={undo={},redo={},limit=12}
-- [JM-DOC] Limpa as pilhas de histórico de edição.
function ui.resetTasHistory()
    if ui.tasSegment then ui.tasSegment.clear() end
    table.clear(ui.tasHistory.undo)
    table.clear(ui.tasHistory.redo)
end
-- [JM-DOC] Captura um estado para o histórico.
function ui.captureTasHistory()
    return {frames=table.clone(frames),saves=table.clone(savestates),cursor=ui.tasCursor or #frames,saveId=activeSaveId,name=nameBox and nameBox.Text or ""}
end
-- [JM-DOC] Adiciona uma operação ao histórico de edição.
function ui.pushTasHistory(label,entry)
    if not ui.tasAdvanced or #frames==0 then return end
    local history=ui.tasHistory
    entry=entry or ui.captureTasHistory()
    entry.label=label
    history.undo[#history.undo+1]=entry
    if #history.undo>history.limit then table.remove(history.undo,1) end
    table.clear(history.redo)
end
-- [JM-DOC] Aplica uma operação de desfazer ou refazer.
function ui.applyTasHistory(redo)
    if closed or not ui.tasAdvanced or mode~="paused" or exporting or ui.tasResume or #frames==0 then return end
    local history=ui.tasHistory
    if ui.tasSegment.take or ui.ghostActive then return end
    local source=redo and history.redo or history.undo
    local target=redo and history.undo or history.redo
    local entry=source[#source]
    if not entry then return end
    ui.tasSegment.clear()
    local current=ui.captureTasHistory()
    current.label=entry.label
    target[#target+1]=current
    if #target>history.limit then table.remove(target,1) end
    table.remove(source)
    if ui.stopTimelinePreview then ui.stopTimelinePreview() end
    frames=entry.frames
    savestates=entry.saves
    activeSaveId=entry.saveId
    if nameBox then nameBox.Text=entry.name end
    ui.tasCursor=math.clamp(entry.cursor,1,#frames)
    ui.tasPositionIndex=ui.tasCursor
    clock=frames[ui.tasCursor].t
    savedElapsed=clock
    ui.tasAuditCache=nil
    if ui.showTimelinePreview then ui.showTimelinePreview(ui.tasCursor) end
    refreshLibrary()
    setStatus((redo and "Refeito | " or "Desfeito | ")..(entry.label or "Alteração"))
    update()
end
-- [JM-DOC] Cria uma nova ramificação da sequência de edição.
function ui.tasBranch(deferLibrary)
    if ui.tasSegment.b then
        ui.tasSegment.begin()
    else
        ui.tasSegment.clear()
        ui.pushTasHistory("Trecho da gravação")
        ui.tasMarkEdited(deferLibrary)
    end
    local index=math.clamp(ui.tasCursor or #frames,1,#frames)
    while #frames>index do table.remove(frames) end
    for i=#savestates,1,-1 do
        if type(savestates[i])~="number" or savestates[i]>index then table.remove(savestates,i) end
    end
    clock=frames[index].t
    savedElapsed=clock
    ui.tasCursor=index
end
-- [JM-DOC] Libera recursos temporários da sessão TAS.
function ui.tasRelease(keepTransition)
    if not keepTransition then ui.tasFirstStep=nil; ui.endTasSlow() end
    if not keepTransition and ui.clearResumeJumpGuard then ui.clearResumeJumpGuard() end
    if not keepTransition and ui.stopResumeAnimation then ui.stopResumeAnimation() end
    if ui.cancelTasResume then ui.cancelTasResume() end
    if ui.stopTimelinePreview then ui.stopTimelinePreview() end
    ui.tasHeldFrame=nil
    ui.tasHeldJoints=nil
    ui.tasStepArmed=false
    ui.tasStepDelta=nil
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-13] TAS: ANIMAÇÕES
-- [JM-DOC] Gerenciamento dos dados de animação e limpeza do estado visual.
-- [JM-DOC] =============================================================
-- [JM-DOC] Extrai as chaves de animação associadas a um quadro.
local function animationKeys(f)
    local counts = {}
    local entries = {}
    for _, a in ipairs(f.animations or {}) do
        if type(a.Id) == "string" and a.Id ~= "" then
            local base = a.Id .. "|" .. tostring(a.Name)
            counts[base] = (counts[base] or 0) + 1
            entries[base .. "|" .. counts[base]] = a
        end
    end
    return entries
end
-- [JM-DOC] Usa o tempo real das amostras. Não escreve nos quadros do histórico.
function ui.tasBetween(a,b,t)
    if not b or b.t<=a.t or b.t-a.t>0.10 then return 0 end
    return math.clamp((t-a.t)/(b.t-a.t),0,1)
end
function ui.tasPoseAt(a,b,alpha)
    local result={}
    for key,value in pairs(a.jointPose or {}) do
        local first=cframe(value)
        local second=b and b.jointPose and b.jointPose[key]
        result[key]=second and alpha>0 and first:Lerp(cframe(second),alpha) or first
    end
    return result
end
function ui.tasRootAt(a,b,alpha)
    local first=cframe(a.CCFrame)
    return b and alpha>0 and first:Lerp(cframe(b.CCFrame),alpha) or first
end

-- A prévia usa o avatar clonado. Na retomada só ajustamos a fase das
-- animações reais, sem iniciar uma segunda corrida ou um segundo salto.
function ui.stopResumeAnimation()
    ui.resumeAnimation=nil
end
function ui.prepareResumeAnimation(frame,index)
    ui.stopResumeAnimation()
    if not validCharacter() then return end
    local transition={character=root.Parent,frame=frame,joints=collectJoints(root.Parent),
        samples={frame},tracks={},synced={},index=1}
    -- O trecho pode ser cortado ao sair da contagem. Guarde só a pose
    -- dos primeiros instantes seguintes, nunca a trajetória ou os comandos.
    for i=index+1,math.min(#frames,index+60) do
        local f=frames[i]
        if f.t-frames[i-1].t>0.1 then break end
        table.insert(transition.samples,f)
        if f.t-frame.t>=0.16 then break end
    end
    for _,a in pairs(animationKeys(frame)) do
        local weight=tonumber(a.Weight) or 1
        local existing=transition.tracks[a.Id]
        if weight>0.01 and (not existing or weight>(tonumber(existing.Weight) or 1)) then
            transition.tracks[a.Id]=a
        end
    end
    ui.resumeAnimation=transition
end
function ui.startResumeAnimation()
    local transition=ui.resumeAnimation
    if not transition then return end
    transition.started=clock
    local frame=transition.frame
    local input=frame.moveDirection
    local velocity=v3(frame.VVelocity)
    local direction=Vector3.new(velocity.X,0,velocity.Z)
    if type(input)=="table" and type(input[1])=="number" and type(input[3])=="number" then
        direction=Vector3.new(input[1],0,input[3])
    end
    if direction.Magnitude>0.05 then
        transition.direction=direction.Magnitude>1 and direction.Unit or direction
    end
end
function ui.resumeTracks()
    local tr=ui.resumeAnimation
    if not tr or not tr.started or mode~="record" or not validCharacter() or root.Parent~=tr.character then return end
    local dt=elapsed()-tr.started
    if dt>=0.14 then return end
    local animator=hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    for _,track in ipairs(animator:GetPlayingAnimationTracks()) do
        local a=track.Animation and tr.tracks[track.Animation.AnimationId]
        if a and track.IsPlaying and not tr.synced[track] and track.Length>0 then
            local phase=(tonumber(a.Time) or 0)+dt*(tonumber(a.Speed) or 1)
            if track.Looped then phase=phase%track.Length end
            if phase>=0 and phase<track.Length then track.TimePosition=phase end
            tr.synced[track]=true
        end
    end
end
function ui.updateResumeAnimation()
    local tr=ui.resumeAnimation
    if not tr or not tr.started then return end
    if not validCharacter() or root.Parent~=tr.character or mode~="record" then
        ui.stopResumeAnimation()
        return
    end
    local dt=math.max(0,elapsed()-tr.started)
    local input=hum.MoveDirection
    if input.Magnitude>0.05 then
        if tr.direction and input.Unit:Dot(tr.direction.Unit)<0.6 then tr.turned=true end
        tr.controlled=true
    elseif dt<0.10 and tr.direction and not tr.controlled then
        hum:Move(tr.direction,false)
    end
    local airborne=hum.FloorMaterial==Enum.Material.Air
    if dt>0.025 and airborne~=tr.frame.air and tr.frame.air~=nil then tr.changed=true end
    local span=(tr.changed or tr.turned) and 0.075 or 0.15
    if dt>=span then ui.stopResumeAnimation(); return end
    local at=tr.frame.t+dt
    local samples=tr.samples
    while samples[tr.index+1] and samples[tr.index+1].t<=at do tr.index=tr.index+1 end
    local a,b=samples[tr.index],samples[tr.index+1]
    -- Não arrasta a pose congelada do último quadro para o novo trecho.
    if not b then span=math.min(span,a.t-tr.frame.t+0.055) end
    if dt>=span and tr.controlled then ui.stopResumeAnimation(); return end
    local blend=math.clamp(dt/span,0,1)
    blend=blend*blend*(3-2*blend)
    local pose=ui.tasPoseAt(a,b,ui.tasBetween(a,b,at))
    for key,transform in pairs(pose) do
        local joint=tr.joints[key]
        if joint and joint.Parent then joint.Transform=transform:Lerp(joint.Transform,blend) end
    end
end
-- Distribui a diferença da passada pelos últimos instantes da tentativa.
-- B e todo o trecho posterior ficam idênticos aos originais.
function ui.smoothTasJoin(merged,first,join,p,q,t)
    local b=merged[join]
    if not b.jointPose then return end
    local observed=ui.tasPoseAt(p,q,ui.tasBetween(p,q,t))
    local span=math.min(0.10,t-merged[first].t)
    if span<=0 then return end
    for i=join-1,first+1,-1 do
        local frame=merged[i]
        local alpha=1-(t-frame.t)/span
        if alpha<=0 then break end
        if frame.jointPose then
            alpha=alpha*alpha*(3-2*alpha)
            local copy=table.clone(frame)
            copy.jointPose=table.clone(frame.jointPose)
            for key,value in pairs(frame.jointPose) do
                local target=b.jointPose[key]
                if target and observed[key] then
                    local delta=observed[key]:ToObjectSpace(cframe(target))
                    copy.jointPose[key]=cf(cframe(value)*CFrame.identity:Lerp(delta,alpha))
                end
            end
            merged[i]=copy
        end
    end
end
-- [JM-DOC] Inicializa o estado de animações da sessão.
local function beginAnimations()
    local firstPose = frames[1] and frames[1].jointPose
    if firstPose and next(firstPose) then
        local joints = collectJoints(root.Parent)
        local saved = {}
        local matched = 0
        for key, joint in pairs(joints) do
            if firstPose[key] then matched = matched + 1 end
            saved[key] = joint.Transform
        end
        if matched > 0 then
            animSession = {kind="joint_pose", character=root.Parent, joints=joints, saved=saved, target=nil, applied=0, missing=0}
            return
        end
    end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    local session = {animator=animator, tracks={}, assets={}, active={}, unavailable={}, previous={}, controller=nil}
    for _, f in ipairs(frames) do
        for key, a in pairs(animationKeys(f)) do
            if not session.tracks[key] and not session.unavailable[key] then
                local asset = Instance.new("Animation")
                asset.AnimationId = a.Id
                local ok, track = pcall(function() return animator:LoadAnimation(asset) end)
                if ok and track then
                    session.assets[key] = asset
                    session.tracks[key] = track
                else
                    asset:Destroy()
                    session.unavailable[key] = true
                end
            end
        end
    end
    if next(session.tracks) == nil then return end
    local controller = root.Parent:FindFirstChild("Animate")
    if controller and controller:IsA("LocalScript") then
        session.controller = controller
        session.controllerWasDisabled = controller.Disabled
        controller.Disabled = true
    end
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        session.previous[#session.previous+1] = {track=track,time=track.TimePosition,weight=track.WeightCurrent,speed=track.Speed}
        pcall(function() track:Stop(0) end)
    end
    animSession = session
end
-- [JM-DOC] Aplica o estado de animação associado ao quadro.
local function applyAnimations(f,b,alpha)
    local session = animSession
    if not session then return 0, 0 end
    if session.kind == "joint_pose" then
        session.target = f.jointPose or {}
        session.nextPose=b and b.jointPose
        session.alpha=alpha or 0
        return 0, 0
    end
    local desired = animationKeys(f)
    local applied, missing = 0, 0
    for key, track in pairs(session.active) do
        if not desired[key] then
            pcall(function() track:Stop(0) end)
            session.active[key] = nil
        end
    end
    for key, a in pairs(desired) do
        local track = session.tracks[key]
        if not track or track.Length <= 0 then
            missing = missing + 1
        else
            local ok = pcall(function()
                if a.Priority and Enum.AnimationPriority[a.Priority] then
                    track.Priority = Enum.AnimationPriority[a.Priority]
                end
                track.Looped = a.Looped == true
                local weight = math.clamp(tonumber(a.Weight) or 1, 0, 1)
                if not track.IsPlaying then track:Play(0, weight, 0) end
                track:AdjustSpeed(0)
                track:AdjustWeight(weight, 0)
                track.TimePosition = math.clamp(tonumber(a.Time) or 0, 0, math.max(0, track.Length - 0.0001))
                session.active[key] = track
            end)
            if ok then applied = applied + 1 else missing = missing + 1 end
        end
    end
    return applied, missing
end
-- [JM-DOC] Atualiza as informações de pose das articulações.
local function applyJointPose()
    local session = animSession
    if mode ~= "replay" or not session or session.kind ~= "joint_pose" or not session.target then return end
    if not validCharacter() or root.Parent ~= session.character then return end
    local applied, missing = 0, 0
    for key, transform in pairs(session.target) do
        local joint = session.joints[key]
        if joint and joint:IsDescendantOf(session.character) then
            local ok = pcall(function()
                local pose=cframe(transform)
                local following=session.nextPose and session.nextPose[key]
                joint.Transform=following and session.alpha>0 and pose:Lerp(cframe(following),session.alpha) or pose
            end)
            if ok then applied = applied + 1 else missing = missing + 1 end
        else
            missing = missing + 1
        end
    end
    session.applied, session.missing = applied, missing
    if currentTrial then
        currentTrial.poseUpdates = (currentTrial.poseUpdates or 0) + 1
        currentTrial.poseJointsApplied = applied
        currentTrial.poseMissingTotal = (currentTrial.poseMissingTotal or 0) + missing
    end
end
-- [JM-DOC] Libera os recursos de animação da sessão.
local function endAnimations(completed)
    local session = animSession
    animSession = nil
    if not session then return end
    if session.kind == "joint_pose" then
        -- A saída normal começa na última pose, nunca na pose anterior à largada.
        if completed and ui.manualAdvancedReplay and session.target and validCharacter() and root.Parent==session.character then
            ui.tasExitPose={character=session.character,joints=session.joints,pose=session.target}
            return
        end
        for key, transform in pairs(session.saved) do
            local joint = session.joints[key]
            if joint and joint.Parent then pcall(function() joint.Transform = transform end) end
        end
        return
    end
    for _, track in pairs(session.tracks) do
        pcall(function() track:Stop(0) track:Destroy() end)
    end
    for _, asset in pairs(session.assets) do asset:Destroy() end
    if session.controller and session.controller.Parent then
        session.controller.Disabled = session.controllerWasDisabled
    end
    if not session.controller or session.controllerWasDisabled then
        if validCharacter() then
            for _, item in ipairs(session.previous) do
                pcall(function()
                    item.track:Play(0, item.weight, item.speed)
                    item.track.TimePosition = item.time
                end)
            end
        end
    end
end
local showMarker, clearMarker
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-14] TAS: MARCADORES E CICLO DE VIDA
-- [JM-DOC] Conclusão de sessões, marcadores e controles de gravação.
-- [JM-DOC] =============================================================
-- [JM-DOC] Finaliza a reprodução e registra seu resultado.
local function finishReplay(reason, completed)
    if completed and ui.manualAdvancedReplay then applyJointPose() end
    endAnimations(completed)
    ui.manualAdvancedReplay=nil
    ui.tasReplayRate=1
    if currentTrial then
        currentTrial.reason = reason
        currentTrial.duration = now() - replayStart
        currentTrial.completed = completed
        currentTrial.meanError = currentTrial.sampleCount>0 and currentTrial.sum/currentTrial.sampleCount or 0
        currentTrial.sum = nil
        trials[1]=currentTrial
        currentTrial = nil
    end
    mode = "idle"
    local course=ui.courseRunning
    ui.courseRunning=nil
    clearMarker()
    ui.markerCourse=nil
    if course then
        ui.notifyCourse(course,completed and "Trajeto concluído!" or reason,completed)
    elseif not closed and #frames>=2 and ui.tasDock and ui.tasDock.isOpen() then
        showMarker()
    end
    setStatus(reason)
    update()
end
-- [JM-DOC] Remove o marcador existente.
clearMarker = function()
    ui.markerInfo=nil
    ui.markerOwner=nil
    if marker then marker:Destroy() marker = nil end
end
-- [JM-DOC] Descarta o modelo utilizado como referência do marcador.
local function clearMarkerTemplate()
    if markerTemplate then markerTemplate:Destroy() markerTemplate = nil end
end
-- [JM-DOC] Cria o avatar utilizado em uma prévia visual.
function ui.newGhostAvatar(char,firstFrame)
    if not char then return end
    local modified = {}
    local clone
    local ok, err = pcall(function()
        local function enableCopy(obj)
            if not obj.Archivable then
                modified[#modified+1] = obj
                obj.Archivable = true
            end
        end
        enableCopy(char)
        for _, obj in ipairs(char:GetDescendants()) do enableCopy(obj) end
        clone = char:Clone()
    end)
    for _, obj in ipairs(modified) do pcall(function() obj.Archivable = false end) end
    if not ok or not clone then warn("TAS marker: " .. tostring(err)) return end
    local prepared, problem = pcall(function()
        clone.Name = "StartAvatar"
        clone.Archivable = true
        for _, obj in ipairs(clone:GetDescendants()) do
            if obj:IsA("LuaSourceContainer") or obj:IsA("Animator") or obj:IsA("AnimationController") or obj:IsA("Sound") or obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") or obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Highlight") or obj:IsA("ForceField") or obj:IsA("BodyMover") or obj:IsA("Constraint") or obj:IsA("Light") then
                obj:Destroy()
            elseif obj:IsA("BasePart") then
                obj.Anchored = true
                obj.CanCollide = false
                obj.CanTouch = false
                obj.CanQuery = false
                obj.CastShadow = false
                obj.LocalTransparencyModifier = 0
                obj.Transparency = 1 - (1 - obj.Transparency)*0.78
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                obj.Transparency = 1 - (1 - obj.Transparency)*0.78
            elseif obj:IsA("Humanoid") then
                obj.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                obj.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
                obj.AutoRotate = false
                pcall(function() obj.EvaluateStateMachine = false end)
            elseif obj:IsA("Motor6D") or obj:IsA("Bone") then
                local key = jointKey(obj, clone)
                local transform = key and (firstFrame.jointPose or {})[key]
                if transform then obj.Transform = cframe(transform) end
            end
        end
        local tint = Instance.new("Highlight")
        tint.Name = "GreenTint"
        tint.Adornee = clone
        tint.FillColor = Color3.fromRGB(78, 194, 117)
        tint.OutlineColor = Color3.fromRGB(155, 245, 184)
        tint.FillTransparency = 0.68
        tint.OutlineTransparency = 0.08
        tint.DepthMode = Enum.HighlightDepthMode.Occluded
        tint.Parent = clone
    end)
    if prepared then return clone end
    clone:Destroy()
    warn("TAS marker: " .. tostring(problem))
end
-- [JM-DOC] Atualiza a referência visual do marcador.
local function captureMarkerTemplate()
    clearMarkerTemplate()
    markerTemplate=ui.newGhostAvatar(root and root.Parent,frames[1])
end
-- [JM-DOC] Sincroniza as informações exibidas pelo marcador.
function ui.updateMarkerInfo()
    local info=ui.markerInfo
    if not info or not info.detail.Parent or not frames[1] then return end
    local char=player.Character
    local r=char and char:FindFirstChild("HumanoidRootPart")
    if not r then info.detail.Text="Aguardando personagem"; return end
    local distance=(r.Position-Vector3.new(table.unpack(frames[1].position))).Magnitude
    local ready=nearStart()
    info.detail.Text=ready and string.format("%.1f studs  |  PRONTO",distance) or string.format("%.1f studs",distance)
    info.detail.TextColor3=ready and Color3.fromRGB(166,246,190) or Color3.fromRGB(158,218,178)
end
-- [JM-DOC] Cria e exibe o marcador do percurso.
showMarker = function()
    clearMarker()
    if not frames[1] then return end
    local pose = cframe(frames[1].CCFrame)
    marker = Instance.new("Folder")
    marker.Name = "TASV8_StartPoint"
    ui.markerOwner=ui.markerCourse and "course" or "tas"
    marker.Parent = ui.worldVisuals
    local function badge(part,height)
        local course=ui.markerOwner=="course"
        local w,h=course and 216 or 140,course and 58 or 30
        local bill=Instance.new("BillboardGui",marker)
        bill.Name=course and "CourseStartInfo" or "TASStartInfo"
        bill.Adornee=part
        bill.Size=UDim2.fromOffset(w,h)
        bill.StudsOffsetWorldSpace=Vector3.new(0,height,0)
        bill.AlwaysOnTop=true
        bill.MaxDistance=120
        bill.LightInfluence=0
        local bg=ui.surface(bill,0,0,w,h,Color3.fromRGB(23,25,24),course and 11 or 8)
        bg.BackgroundTransparency=0.12
        local border=Instance.new("UIStroke",bg)
        border.Color=Color3.fromRGB(117,214,151)
        border.Thickness=1.2
        border.Transparency=0.12
        local detail
        if course then
            ui.surface(bg,8,10,3,38,Color3.fromRGB(117,214,151),2)
            local recordingName=nameBox and nameBox.Text or ""
            if recordingName=="" then recordingName=ui.markerCourse or "Gravação" end
            local title=label(recordingName,18,8,190,22,14,nil,bg)
            title.Font=Enum.Font.GothamBold
            title.TextTruncate=Enum.TextTruncate.AtEnd
            detail=label("",18,32,190,17,11,Color3.fromRGB(158,218,178),bg)
        else
            detail=label("",4,0,w-8,h,12,Color3.fromRGB(158,218,178),bg)
            detail.TextXAlignment=Enum.TextXAlignment.Center
            detail.Font=Enum.Font.GothamBold
        end
        ui.markerInfo={detail=detail}
        ui.updateMarkerInfo()
    end
    if markerTemplate then
        local ghost = markerTemplate:Clone()
        if ghost then
            local ghostRoot = ghost:FindFirstChild("HumanoidRootPart")
            if ghostRoot then
                local origin=ghostRoot.CFrame
                local parts={}
                for _,part in ipairs(ghost:GetDescendants()) do
                    if part:IsA("BasePart") then
                        local key=jointKey(part,ghost)
                        local saved=key and markerPartPose[key]
                        parts[#parts+1]={part=part,target=pose*(saved and cframe(saved) or origin:ToObjectSpace(part.CFrame))}
                    end
                end
                for _,item in ipairs(parts) do item.part.CFrame=item.target end
                ghost.Parent=marker
                local lowest
                for _,item in ipairs(parts) do
                    local part=item.part
                    local name=string.lower(part.Name)
                    if name=="leftfoot" or name=="rightfoot" or name=="left leg" or name=="right leg" then
                        local c,h=part.CFrame,part.Size*0.5
                        local bottom=c.Position.Y-math.abs(c.RightVector.Y)*h.X-math.abs(c.UpVector.Y)*h.Y-math.abs(c.LookVector.Y)*h.Z
                        lowest=lowest and math.min(lowest,bottom) or bottom
                    end
                end
                if lowest and frames[1].grounded then
                    local params=RaycastParams.new()
                    params.FilterType=Enum.RaycastFilterType.Exclude
                    params.FilterDescendantsInstances=player.Character and {marker,player.Character} or {marker}
                    params.RespectCanCollide=true
                    local floor=workspace:Raycast(pose.Position,Vector3.new(0,-9,0),params)
                    if floor and floor.Normal.Y>0.55 then
                        local lift=floor.Position.Y+0.025-lowest
                        if lift>0 and lift<=3 then ghost:PivotTo(ghost:GetPivot()+Vector3.new(0,lift,0)) end
                    end
                end
                local head=ghost:FindFirstChild("Head")
                local height=head and math.clamp(head.Position.Y+head.Size.Y/2-ghostRoot.Position.Y+1.5,2.5,6) or 4
                badge(ghostRoot,height)
                return
            end
            ghost:Destroy()
        end
    end
    local obj=Instance.new("Part")
    obj.Name="Fallback"
    obj.Size=Vector3.new(2,2,1)
    obj.CFrame=pose
    obj.Anchored=true
    obj.CanCollide=false
    obj.CanTouch=false
    obj.CanQuery=false
    obj.CastShadow=false
    obj.Material=Enum.Material.Neon
    obj.Color=Color3.fromRGB(65,220,125)
    obj.Transparency=0.55
    obj.Parent=marker
    badge(obj,3.5)
end
-- [JM-DOC] Finaliza o estado de retorno e comunica o resultado.
local function finishReturn(reason, success, validation)
    local r = returnData
    returnData = nil
    if ui.stopCourseRunVisual then ui.stopCourseRunVisual(r) end
    if r and r.returnHumanoid and r.returnHumanoid.Parent then
        r.returnHumanoid.AutoRotate = r.originalAutoRotate
    end
    if validCharacter() then
        hum.Jump = false
        hum:Move(Vector3.zero, false)
    end
    mode = "idle"
    if r then
        r.trial.returnDuration = now() - r.started
        r.trial.startValidation = validation
        r.trial.returnStages = r.stages
        r.trial.approachPulses = r.pulses or 0
        r.trial.lastAlignment = r.lastMetrics
        if not success or not r.play then
            r.trial.completed = success
            r.trial.reason = reason
            r.trial.sum = nil
            r.trial.meanError = 0
            trials[1]=r.trial
        end
    end
    clearMarker()
    if (not success or not (r and r.play)) and not closed and not ui.markerCourse and #frames>=2 and ui.tasDock and ui.tasDock.isOpen() then
        showMarker()
    end
    setStatus(reason)
    update()
    return r
end
-- [JM-DOC] Encerra a atividade TAS atual.
local function stop()
    if mode == "align" then
        finishReturn("Retorno interrompido", false)
        return
    end
    if mode == "replay" then
        finishReplay("Reproducao interrompida", false)
        return
    end
    if ui.tasSegment.take then ui.tasSegment.resolve(false,true) end
    ui.tasSegment.clear()
    -- O clique acontece entre passos da física. Não duplica a pose final com um tempo fictício.
    if mode=="record" and validCharacter() and (not ui.tasAdvanced or #frames<2) then appendFrame(elapsed()) end
    if mode=="paused" and #frames>0 and ui.tasCursor and ui.tasCursor<#frames then
        ui.tasCursor=#frames
        clock=frames[#frames].t
    end
    pendingStep = false
    ui.tasRelease()
    ui.tasCursor=nil
    ui.tasPositionIndex=nil
    unfreeze()
    mode = "idle"
    clearMarker()
    if #frames > 0 and ui.tasDock and ui.tasDock.isOpen() and not ui.markerCourse then showMarker() end
    setStatus(ui.hasDraft() and "Rascunho ainda não salvo" or (#frames>0 and "Gravação carregada" or "Pronto para gravar"))
    update()
    if ui.tasLibraryPending then refreshLibrary() end
end
-- [JM-DOC] Descarta a gravação atual e atualiza a interface.
function ui.tasDiscardRecording()
    if ui.tasSegment.take then return false end
    if exporting or mode=="align" or mode=="replay" or ui.ghostActive or #frames==0 then return false end
    pendingStep=false
    ui.tasRelease()
    ui.tasCursor=nil
    ui.tasPositionIndex=nil
    unfreeze()
    mode="idle"
    ui.resetTasHistory()
    frames,savestates,trials={},{},{}
    clock,savedElapsed,recordStart=0,0,0
    currentTrial=nil
    activeSaveId=nil
    ui.tasAuditCache=nil
    markerPartPose={}
    ui.markerCourse=nil
    clearMarker()
    if markerTemplate then markerTemplate:Destroy(); markerTemplate=nil end
    if nameBox then nameBox.Text="" end
    setStatus("Gravação descartada | Pronto para gravar")
    refreshLibrary()
    update()
    return true
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-15] TAS: GRAVAÇÃO E LINHA DO TEMPO
-- [JM-DOC] Início, pausa, retomada, edição, pontos salvos e navegação temporal.
-- [JM-DOC] =============================================================
-- [JM-DOC] Inicia no primeiro quadro válido. Só leituras transitórias permitem nova tentativa.
local function startRecord()
    if root.Anchored then return "Personagem ancorado." end
    local grounded,reason=ui.tasGroundContact(root,hum,false,true)
    if reason=="state" then return "Fique de pé no chão antes de gravar." end
    if not grounded then return "Aguarde o contato com o chão.",true end
    if not ui.tasStartVelocity(root.AssemblyLinearVelocity) then
        return "Diminua o movimento antes de gravar.",true
    end
    local first=snapshot(0)
    first.grounded=true
    first.air=false
    first.startGroundTolerance=true
    if not recordedStartValid(first) then
        return "Diminua o movimento antes de gravar.",true
    end
    disableQTE()
    clearMarker()
    ui.markerCourse=nil
    ui.resetTasHistory()
    frames, savestates, trials = {}, {}, {}
    activeSaveId = nil
    if nameBox then nameBox.Text = "" end
    clock, savedElapsed = 0, 0
    frames[1] = first
    recordStart = now()
    markerPartPose = {}
    for _, part in ipairs(root.Parent:GetDescendants()) do
        if part:IsA("BasePart") then
            local key = jointKey(part, root.Parent)
            if key then markerPartPose[key] = cf(root.CFrame:ToObjectSpace(part.CFrame)) end
        end
    end
    captureMarkerTemplate()
    ui.tasCursor=1
    ui.tasPositionIndex=1
    ui.tasAuditCache=nil
    recordStart=now()
    mode="record"
    ui.startTasSlow()
    setStatus("Gravando")
    update()
end
-- [JM-DOC] Pausa a sessão de gravação.
local function pauseRecord()
    if mode ~= "record" or not validCharacter() then return end
    if not ui.tasAdvanced or #frames<2 then appendFrame(elapsed()) end
    ui.tasFirstStep=nil
    ui.endTasSlow()
    clock = frames[#frames].t
    ui.tasCursor=#frames
    ui.tasPositionIndex=#frames
    if not ui.tasAdvanced then freeze() end
    mode="paused"
    if ui.clearResumeJumpGuard then ui.clearResumeJumpGuard() end
    ui.stopResumeAnimation()
    if ui.tasAdvanced and ui.showTimelinePreview then ui.showTimelinePreview(#frames) end
    setStatus(ui.tasAdvanced and "Pausado | Prévia visual, personagem livre" or "Pausado.")
    update()
    if ui.tasLibraryPending then refreshLibrary() end
end
-- [JM-DOC] Entra no modo de edição da gravação.
function ui.tasEditRecording()
    if closed or not ui.tasAdvanced or exporting or ui.ghostActive or mode~="idle" or #frames<2 then return false end
    if not character() then setStatus("Personagem indisponivel"); return false end
    if root.Anchored then setStatus("Personagem ja esta ancorado"); return false end
    if ui.cancelCourseSelection then ui.cancelCourseSelection() end
    clearMarker()
    ui.markerCourse=nil
    ui.tasCursor=#frames
    ui.tasPositionIndex=nil
    clock=frames[#frames].t
    savedElapsed=clock
    mode="paused"
    if ui.showTimelinePreview then ui.showTimelinePreview(#frames) end
    setStatus("Edição reaberta | Timeline em prévia visual.")
    update()
    return true
end
-- [JM-DOC] Retoma a sessão de gravação.
local function resumeRecord()
    if mode ~= "paused" or not validCharacter() or #frames==0 then return end
    if ui.tasAdvanced then
        if ui.tasSegment.a then
            ui.tasCursor=ui.tasSegment.a
            clock=frames[ui.tasCursor].t
            savedElapsed=clock
            ui.showTimelinePreview(ui.tasCursor)
        end
        if ui.beginTasResume then ui.beginTasResume() end
        return
    end
    if #frames>=maxFrames then setStatus("Limite de frames atingido"); return end
    ui.tasRelease()
    pendingStep=false
    savedElapsed=clock
    recordStart=now()
    mode="record"
    unfreeze()
    setStatus("Gravando")
    update()
end
-- [JM-DOC] Alterna entre pausa e retomada.
local function togglePause()
    if mode == "record" then pauseRecord()
    elseif mode == "paused" then resumeRecord() end
end
-- [JM-DOC] Salva um ponto da linha do tempo.
local function saveState()
    if mode~="paused" or ui.tasResume or #frames==0 then return end
    local index=ui.tasCursor or #frames
    for _,v in ipairs(savestates) do
        if v==index then setStatus("Checkpoint já salvo no frame "..index); return end
    end
    ui.pushTasHistory("Marco criado")
    ui.tasMarkEdited()
    savestates[#savestates+1]=index
    setStatus("Checkpoint salvo | Frame "..index)
    update()
end
-- [JM-DOC] Remove um ponto salvo.
local function removeState()
    if mode~="paused" or ui.tasResume then return end
    if #savestates>0 then
        ui.pushTasHistory("Marco excluído")
        ui.tasMarkEdited()
        table.remove(savestates)
    end
    setStatus("Último marco removido")
    update()
end
-- [JM-DOC] Restaura a posição da linha do tempo pelo índice do quadro.
local function restoreIndex(index,reposition)
    if mode~="paused" or ui.tasResume or not validCharacter() or not frames[index] then return end
    ui.tasCursor=index
    if ui.tasAdvanced then
        if ui.showTimelinePreview then ui.showTimelinePreview(index) end
        ui.tasPositionIndex=index
    elseif reposition then
        applyFrame(frames[index])
        ui.tasPositionIndex=index
    end
    clock=frames[index].t
    savedElapsed=clock
    setStatus(ui.tasAdvanced and ("Prévia visual | Frame "..index) or (reposition and ("Posição restaurada | Frame "..index) or ("Tempo selecionado | Frame "..index)))
    update()
end
-- [JM-DOC] Volta na sequência de quadros.
local function rewind()
    if mode=="paused" then restoreIndex(math.max(1,(ui.tasCursor or #frames)-1)) end
end
-- [JM-DOC] Avança na sequência de quadros.
function ui.tasForward()
    if mode~="paused" then return end
    local index=ui.tasCursor or #frames
    if index<#frames then restoreIndex(index+1) end
end
-- [JM-DOC] Seleciona um instante da gravação.
function ui.tasSeekTime(t,reposition)
    if mode~="paused" or ui.tasResume or #frames==0 then return end
    t=math.clamp(t,0,frames[#frames].t)
    local lo,hi=1,#frames
    while lo<hi do
        local mid=math.floor((lo+hi)/2)
        if frames[mid].t<t then lo=mid+1 else hi=mid end
    end
    if lo>1 and math.abs(frames[lo-1].t-t)<math.abs(frames[lo].t-t) then lo=lo-1 end
    if lo~=(ui.tasCursor or #frames) or (reposition and ui.tasPositionIndex~=lo) then restoreIndex(lo,reposition) end
end
-- [JM-DOC] Desloca a seleção temporal em relação ao instante atual.
function ui.tasSeekRelative(delta)
    if mode=="paused" and #frames>0 then
        ui.tasSeekTime(frames[ui.tasCursor or #frames].t+delta)
    end
end
-- Edição A–B. A tentativa é provisória até o usuário aprovar a emenda.
ui.tasSegment={}
do
    local segment=ui.tasSegment
    function segment.clear()
        if segment.target then segment.target:Destroy() end
        segment.target,segment.a,segment.b=nil,nil,nil
    end
    function segment.mark(which)
        if mode~="paused" or ui.tasResume or ui.ghostActive or segment.take then return end
        local i=ui.tasCursor or #frames
        if which=="a" then
            if i>=#frames then return "Escolha um ponto antes do fim na linha do tempo." end
            segment.clear()
            segment.a=i
            return "Agora avance até um trecho reto e marque B."
        end
        local a=segment.a
        if not a or i<=a or frames[i].t-frames[a].t<0.15 then
            return "Marque B pelo menos 0,15 s depois de A."
        end
        segment.clear()
        segment.a,segment.b=a,i
        -- Referência local do fim do trecho, sem colisão ou interação.
        local pin=Instance.new("Part")
        pin.Name="TASPointB"
        pin.Anchored=true
        pin.CanCollide=false
        pin.CanTouch=false
        pin.CanQuery=false
        pin.CastShadow=false
        pin.Transparency=1
        pin.Size=Vector3.new(0.1,0.1,0.1)
        pin.Position=v3(frames[i].position)
        local badge=Instance.new("BillboardGui",pin)
        badge.Size=UDim2.fromOffset(36,58)
        badge.StudsOffsetWorldSpace=Vector3.new(0,1.7,0)
        badge.MaxDistance=300
        local tag=Instance.new("TextLabel",badge)
        tag.Size=UDim2.fromScale(1,1)
        tag.Font=Enum.Font.GothamBold
        tag.TextSize=18
        tag.BackgroundTransparency=1
        tag.Text="B\n▼"
        tag.TextColor3=Color3.fromRGB(255,212,134)
        tag.TextStrokeTransparency=0.3
        segment.target=pin
        pin.Parent=ui.worldVisuals
        restoreIndex(a)
        return "Gravar A–B leva você direto ao fantasma em A."
    end
    function segment.nearest()
        if not validCharacter() or not frames[1] then return end
        local best,distance
        local cursor=ui.tasCursor or #frames
        for i,f in ipairs(frames) do
            local d=(v3(f.position)-root.Position).Magnitude
            if not best or d<distance-0.01 or (math.abs(d-distance)<=0.01 and math.abs(i-cursor)<math.abs(best-cursor)) then
                best,distance=i,d
            end
        end
        restoreIndex(best)
        return string.format("Ponto mais próximo • %.2f s • %.1f studs",frames[best].t,distance)
    end
    -- Antes de gravar, guarda a sequência inteira, sem consumir o histórico.
    function segment.begin()
        local a,b=segment.a,segment.b
        local original=ui.captureTasHistory()
        original.cursor=a
        local distance=(v3(frames[a].position)-v3(frames[b].position)).Magnitude
        segment.take={original=original,distance=distance,armed=distance>0.6}
    end
    function segment.resolve(accept,closing)
        local take=segment.take
        if not take or (accept and not take.join) then return end
        ui.stopGhost(true)
        ui.tasRelease()
        mode="paused"
        segment.take=nil
        local index=segment.a
        if accept then
            ui.pushTasHistory("Trecho A–B",take.original)
            index=take.join
            segment.clear()
        else
            frames,savestates=take.original.frames,take.original.saves
            activeSaveId=take.original.saveId
        end
        ui.tasAuditCache=nil
        ui.tasCursor,ui.tasPositionIndex=index,index
        clock=frames[index].t
        savedElapsed=clock
        if accept then ui.tasMarkEdited() end
        if not closing then
            ui.showTimelinePreview(index)
            setStatus(accept and "Trecho aplicado. Desfazer recupera a versão anterior." or "Tentativa cancelada. Trecho original mantido.")
            update()
        end
    end
    -- Procura a passagem real por B entre duas amostras. Uma passagem em
    -- sentido contrário, em outra altura ou com velocidade incompatível não fecha o trecho.
    local function crossing(p,q,b)
        local dt=q.t-p.t
        if dt<=0 or dt>0.1 then return nil,"Intervalo longo em B" end
        if q.grounded~=b.grounded then return nil,"Passe por B na mesma altura" end
        local velocity,expected=v3(q.VVelocity),v3(b.VVelocity)
        if (velocity-expected).Magnitude>math.max(3,expected.Magnitude*0.3) then
            return nil,"Ajuste a velocidade e a direção em B"
        end
        if cframe(q.CCFrame).LookVector:Dot(cframe(b.CCFrame).LookVector)<0.82 then
            return nil,"Vire na direção original em B"
        end
        local from=v3(p.position)
        local move=v3(q.position)-from
        local toB=v3(b.position)-from
        local length2=move:Dot(move)
        local u=length2>0.000001 and toB:Dot(move)/length2 or 1
        if expected.Magnitude<1 and velocity.Magnitude<1 then u=1 end
        if u<0 or u>1.001 or (toB-move*math.min(1,u)).Magnitude>0.24 then
            return nil,"Passe mais perto de B"
        end
        if move.Magnitude>(math.max(velocity.Magnitude,v3(p.VVelocity).Magnitude)+5)*dt+0.3 then
            return nil,"Movimento descontínuo em B"
        end
        return p.t+dt*math.min(1,u)
    end
    function segment.check()
        local take=segment.take
        if not take or take.join or #frames<=segment.a then return end
        local source=take.original.frames
        local b=source[segment.b]
        local q=frames[#frames]
        local distance=(v3(q.position)-v3(b.position)).Magnitude
        take.distance=distance
        if distance>0.6 then take.armed=true end
        if not take.armed then
            take.reason,take.untilTime="Afaste-se de B antes de voltar",now()+0.2
            return
        end
        if q.t-frames[segment.a].t<0.1 then return end
        local p=frames[#frames-1]
        if distance>0.25+(v3(q.position)-v3(p.position)).Magnitude then return end
        local t,reason=crossing(p,q,b)
        if not t then
            take.reason,take.untilTime=reason,now()+1.2
            return
        end
        local join=#frames
        if t-p.t<0.002 then join=join-1 end
        if join<=segment.a+1 then return end
        local prev=frames[join-1]
        local dt=t-prev.t
        local limit=math.max(v3(prev.VVelocity).Magnitude,v3(b.VVelocity).Magnitude)+3
        if dt<=0 or dt>0.1 or (v3(prev.position)-v3(b.position)).Magnitude>limit*dt+0.3 then return end
        if join+#source-segment.b>maxFrames then
            segment.resolve(false)
            setStatus("Limite de frames. Trecho original mantido.")
            return
        end
        -- Reusa B e o final original. Cada quadro deslocado ganha sua própria
        -- tabela para que a prévia, o histórico e o arquivo continuem independentes.
        local delta=t-b.t
        local merged=table.create(join+#source-segment.b)
        table.move(frames,1,join-1,1,merged)
        for i=segment.b,#source do
            local f=table.clone(source[i])
            f.t=t+(source[i].t-b.t)
            f.time=f.t
            merged[join+i-segment.b]=f
        end
        ui.smoothTasJoin(merged,segment.a,join,p,q,t)
        local marks={}
        for _,index in ipairs(take.original.saves) do
            if type(index)=="number" and source[index] then
                if index<=segment.a then marks[#marks+1]=index
                elseif index>=segment.b then marks[#marks+1]=join+index-segment.b end
            end
        end
        frames,savestates=merged,marks
        take.join,take.delta=join,delta
        ui.tasCursor,ui.tasPositionIndex=join,join
        clock,savedElapsed=t,t
        mode="paused"
        ui.tasRelease()
        ui.showTimelinePreview(join)
        setStatus("Trecho pronto para revisar.")
    end
end
-- Encerra a gravação no cursor sem acrescentar outro quadro ou mudar os tempos.
function ui.trimTasEnd()
    local index=ui.tasCursor
    if mode~="paused" or not ui.tasAdvanced or ui.tasResume or ui.ghostActive or ui.tasSegment.take then return end
    if not index or index<2 or index>=#frames then return "Escolha um quadro entre o início e o fim." end
    ui.tasSegment.clear()
    ui.tasBranch(false)
    ui.tasPositionIndex=index
    ui.showTimelinePreview(index)
    update()
    return "Final cortado no cursor. Desfazer recupera o trecho."
end
-- [JM-DOC] Rotina de auditoria dos dados da gravação.
function ui.tasAudit()
    local cache=ui.tasAuditCache
    if cache and cache.run==frames and cache.count==#frames then return cache end
    local result={run=frames,count=#frames,gaps=0,motion=0,first=nil}
    for i=2,#frames do
        local a,b=frames[i-1],frames[i]
        local dt=b.t-a.t
        local gap=dt<=0 or dt>0.1
        local motion=false
        if dt>0 then
            local distance=(v3(b.position)-v3(a.position)).Magnitude
            local velocity=math.max(v3(a.VVelocity).Magnitude,v3(b.VVelocity).Magnitude)
            local expected=(velocity+math.max(tonumber(a.speed) or 16,tonumber(b.speed) or 16)*0.2+3)*dt+0.3
            motion=distance>expected
        end
        if gap then result.gaps=result.gaps+1 end
        if motion then result.motion=result.motion+1 end
        if (gap or motion) and not result.first then result.first=i end
    end
    ui.tasAuditCache=result
    return result
end
-- [JM-DOC] Controle de ponto de referência da sessão.
function ui.tasCheckpoint()
    if mode~="paused" then return end
    local index=savestates[#savestates]
    if type(index)=="number" and frames[index] then restoreIndex(index) end
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-16] TAS: PERCURSOS
-- [JM-DOC] Rotinas associadas ao estado de percurso, alinhamento e reprodução.
-- [JM-DOC] =============================================================
local function flat(v) return Vector3.new(v.X,0,v.Z) end
local function grounded()
    if mode=="align" and returnData and returnData.courseApproach then return ui.courseGroundContact(root,hum) end
    return ui.tasGroundContact(root,hum,mode=="align")
end
local function metrics(f)
    local pose = cframe(f.CCFrame)
    local _, angle = pose:ToObjectSpace(root.CFrame):ToAxisAngle()
    return {positionError=(root.Position-pose.Position).Magnitude, rotationError=math.deg(math.abs(angle)), velocityError=(root.AssemblyLinearVelocity-v3(f.velocity)).Magnitude, angularError=(root.AssemblyAngularVelocity-v3(f.angularVelocity)).Magnitude, grounded=grounded(), state=hum:GetState().Name, walkSpeed=hum.WalkSpeed, actual=vec(root.Position), rotation=cf(root.CFrame)}
end
local RETURN_POSITION = 0.12
local MAX_FINAL_ADJUST = 0.25
local CLOSE_APPROACH = 4
-- [JM-DOC] Inicializa o estado de reprodução.
local function beginReplay(trial, startedAt)
    clearMarker()
    clock = frames[#frames].t
    replayIndex = 2
    currentTrial = trial
    trial.animationMode = animSession and (animSession.kind or "tracks") or "none"
    replayStart = startedAt
    ui.manualAdvancedReplay=ui.tasAdvanced and not ui.markerCourse and ui.tasPanelOpen()
    ui.tasReplayRate=ui.manualAdvancedReplay and ui.tasRate or 1
    ui.replayStamp,ui.replayOffset=startedAt,0
    ui.tasExitPose=nil
    mode = "replay"
    ui.courseRunning=ui.markerCourse
    ui.courseMotionSample=ui.courseRunning and {root=root,position=root.Position,time=now(),speed=root.AssemblyLinearVelocity.Magnitude,mode="replay"} or nil
    if ui.courseRunning then ui.notifyCourse(ui.courseRunning,"Percurso iniciado.",true) end
    setStatus("Reproduzindo | Camera livre")
    update()
end
local function commitReturn(r, t)
    local f = frames[1]
    hum.Jump = false
    hum:Move(Vector3.zero,false)
    if ui.stopCourseRunVisual then ui.stopCourseRunVisual(r) end
    if r.play then beginAnimations() end
    if not validCharacter() or root.Anchored then
        endAnimations()
        finishReturn("Personagem alterado",false)
        return
    end
    local before = metrics(f)
    if not before.grounded or before.positionError > MAX_FINAL_ADJUST then
        endAnimations()
        finishReturn("Inicio fora do alcance final",false,before)
        return
    end
    r.trial.beforeSnap = before
    root.CFrame = cframe(f.CCFrame)
    root.AssemblyLinearVelocity = v3(f.velocity)
    root.AssemblyAngularVelocity = v3(f.angularVelocity)
    local startedAt = now()
    local after = metrics(f)
    r.trial.finalAdjustment = {distance=before.positionError,rotation=before.rotationError,afterPositionError=after.positionError,afterRotationError=after.rotationError,t=startedAt-r.started}
    r.stages[#r.stages+1] = {stage="snap",t=startedAt-r.started,position=vec(root.Position)}
    if after.positionError > 0.005 or after.rotationError > 0.1 then
        endAnimations()
        finishReturn("Ajuste inicial nao confirmado",false,after)
        return
    end
    if r.play then applyAnimations(f) end
    local result = finishReturn("StartPoint ajustado",true,after)
    if result and result.play then
        local replayAt = now()
        result.trial.transitionDelay = replayAt-startedAt
        beginReplay(result.trial,replayAt)
    end
end
local function clearNearRoute(r,destination)
    local delta=flat((destination or r.goal)-root.Position)
    if delta.Magnitude>(r.approachRadius or PLAY_RADIUS) or math.abs(root.Position.Y-r.goal.Y)>(r.heightTolerance or PLAY_HEIGHT) then return false end
    if r.courseApproach then
        -- Verifica os próximos passos, não uma caixa única de 100 studs.
        -- A física do Humanoid continua responsável por colisões reais.
        local support=ui.courseSupport(root,hum,r.rayParams)
        if not support then return false,"Chão indisponível sob o personagem" end
        local distance=delta.Magnitude
        if distance<=0.005 then return true end
        local direction=delta.Unit
        local checkDistance=math.min(distance,math.max(2,hum.WalkSpeed*0.20))
        local move=direction*checkDistance
        local facing=CFrame.lookAt(root.Position,root.Position+direction)
        local size=Vector3.new(math.max(0.6,root.Size.X*0.85),math.max(0.6,root.Size.Y*0.75),math.max(0.6,root.Size.Z*0.85))
        local obstruction=workspace:Blockcast(facing+Vector3.new(0,0.15,0),size,move,r.rayParams)
        if obstruction then return false,"Obstáculo à frente" end
        local right=facing.RightVector*math.min(0.45,root.Size.X*0.25)
        local segments=math.max(1,math.ceil(checkDistance/0.5))
        local lastY=support.Position.Y
        local offset=root.Position.Y-lastY
        for i=1,segments do
            local probe=root.Position+move*(i/segments)
            local best,bestDiff
            for _,shift in ipairs({Vector3.zero,right,-right}) do
                local hit=workspace:Raycast(probe+shift+Vector3.new(0,0.3,0),Vector3.new(0,-offset-1.15,0),r.rayParams)
                if hit and hit.Normal.Y>=0.65 then
                    local diff=math.abs(hit.Position.Y-lastY)
                    if diff<=0.55 and (not bestDiff or diff<bestDiff) then best,bestDiff=hit,diff end
                end
            end
            if not best then return false,"Sem chão contínuo à frente" end
            lastY=best.Position.Y
        end
        return true
    end
    if delta.Magnitude>0.005 then
        local size=Vector3.new(math.max(2,root.Size.X),math.max(2,root.Size.Y),math.max(2,root.Size.Z))
        if workspace:Blockcast(CFrame.new(root.Position),size,delta,r.rayParams) then return false end
    end
    local segments = math.max(1,math.ceil(delta.Magnitude/0.5))
    for i=1,segments do
        local probe=root.Position+delta*(i/segments)
        local hit=workspace:Raycast(probe,Vector3.new(0,-(r.footOffset+0.7),0),r.rayParams)
        if not hit or hit.Normal.Y<0.7 or math.abs((probe.Y-hit.Position.Y)-r.footOffset)>0.7 then return false end
    end
    return true
end
-- Navegação física pelo chão; não desativa colisões nem força saltos.
function ui.requestCourseRoute(r)
    if r.routePending or returnData~=r or not validCharacter() then return end
    r.routeAttempts=(r.routeAttempts or 0)+1
    if r.routeAttempts>4 then r.routeFailed=true; return end
    r.routePending=true
    r.routePoints=nil
    r.routeFailed=false
    local start=root.Position
    local goal=r.goal
    local radius=math.max(1.5,root.Size.X*0.65,root.Size.Z*0.65)
    local height=math.max(4,(r.footOffset or 3)+root.Size.Y*0.5+1)
    local char=root.Parent
    task.spawn(function()
        local ok,points=pcall(function()
            local path=game:GetService("PathfindingService"):CreatePath({
                AgentRadius=radius,AgentHeight=height,AgentCanJump=false,
                AgentCanClimb=false,WaypointSpacing=3
            })
            local computed,waypoints=pcall(function()
                path:ComputeAsync(start,goal)
                if path.Status~=Enum.PathStatus.Success then return end
                return path:GetWaypoints()
            end)
            path:Destroy()
            if not computed or not waypoints then return end
            local result={}
            local previous=start
            local total=0
            for _,waypoint in ipairs(waypoints) do
                if waypoint.Action~=Enum.PathWaypointAction.Walk then return end
                local p=waypoint.Position
                total+=flat(p-previous).Magnitude
                previous=p
                if flat(p-start).Magnitude>0.6 or #result>0 then result[#result+1]=p end
            end
            if total>r.approachRadius*3 then return end
            result[#result+1]=goal
            return result
        end)
        if returnData~=r or mode~="align" or not validCharacter() or root.Parent~=char then return end
        r.routePending=false
        if ok and points and #points>0 then
            r.routePoints=points
            r.routeIndex=1
            r.routeProgress=math.huge
            r.progressAt=now()
        else
            r.routeFailed=true
        end
    end)
end
function ui.courseRouteTarget(r)
    if r.routePending then return nil,"pending" end
    if r.routeFailed then return nil,"failed" end
    local points=r.routePoints
    if not points then return r.goal end
    local threshold=math.clamp(hum.WalkSpeed*0.055,0.65,1.25)
    while r.routeIndex<#points and flat(points[r.routeIndex]-root.Position).Magnitude<=threshold do
        r.routeIndex+=1
        r.routeProgress=math.huge
        r.progressAt=now()
    end
    return points[r.routeIndex] or r.goal
end
ui.tasGhostRadius=5
function ui.nearTasGhost(frame,editing)
    if not frame then return false,"Grave um percurso","empty" end
    local char=player.Character
    local r=char and char:FindFirstChild("HumanoidRootPart")
    local h=char and char:FindFirstChildOfClass("Humanoid")
    if not r or not h or h.Health<=0 then return false,"Personagem indisponível","character" end
    if r.Anchored then return false,"Personagem pausado","anchored" end
    if editing then
        if h.Sit or h.PlatformStand or ui.freecamActive or (ui.courseRestrained and ui.courseRestrained())
            or (r.AssemblyRootPart and not r.AssemblyRootPart:IsDescendantOf(char)) then
            return false,"Recupere o controle do personagem para editar."
        end
        return true,"Entrar no quadro selecionado."
    end
    local distance=(r.Position-cframe(frame.CCFrame).Position).Magnitude
    if distance>ui.tasGhostRadius then
        return false,string.format("Fantasma: %.1f studs | Alcance: %d",distance,ui.tasGhostRadius),"distance"
    end
    return true,"Pronto"
end
function ui.clearResumeJumpGuard()
    local guard=ui.resumeJumpGuard
    ui.resumeJumpGuard=nil
    if guard and guard.humanoid and guard.humanoid.Parent then
        pcall(function()
            guard.humanoid.Jump=false
            guard.humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping,guard.jumpEnabled)
        end)
    end
end
function ui.armResumeJumpGuard(frame)
    ui.clearResumeJumpGuard()
    if not validCharacter() then return end
    local air=frame.air==true or frame.grounded==false or frame.state=="Jumping" or frame.state=="Freefall"
    if not air then return end
    local guard={humanoid=hum,root=root,jumpEnabled=hum:GetStateEnabled(Enum.HumanoidStateType.Jumping),started=now()}
    ui.resumeJumpGuard=guard
    hum.Jump=false
    hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,false)
end
function ui.updateResumeJumpGuard()
    local guard=ui.resumeJumpGuard
    if not guard then return end
    if mode~="record" or not validCharacter() or hum~=guard.humanoid or root~=guard.root then
        ui.clearResumeJumpGuard()
        return
    end
    local humanoidState=hum:GetState()
    if humanoidState==Enum.HumanoidStateType.Swimming or humanoidState==Enum.HumanoidStateType.Climbing or humanoidState==Enum.HumanoidStateType.Seated or humanoidState==Enum.HumanoidStateType.Dead then
        ui.clearResumeJumpGuard()
        return
    end
    local grounded=hum.FloorMaterial~=Enum.Material.Air and (humanoidState==Enum.HumanoidStateType.Landed or humanoidState==Enum.HumanoidStateType.Running or humanoidState==Enum.HumanoidStateType.RunningNoPhysics) and root.AssemblyLinearVelocity.Y<=1
    if grounded or now()-guard.started>4 then
        ui.clearResumeJumpGuard()
    else
        hum.Jump=false
    end
end
function ui.cancelTasResume(reason)
    local state=ui.tasResume
    if not state then return end
    if state.number then state.number:Destroy() end
    local same=validCharacter() and root==state.root and hum==state.humanoid
    local committed=state.committed and not reason and mode=="record" and same
    if state.humanoid and state.humanoid.Parent then
        if not committed then
            state.humanoid:Move(Vector3.zero,false)
            state.humanoid.Jump=false
        end
        state.humanoid.AutoRotate=state.autoRotate
    end
    if state.holding then
        ui.tasHeldFrame=nil
        ui.tasHeldJoints=nil
        if committed then
            local velocity=v3(state.frame.velocity or state.frame.VVelocity)
            local angular=v3(state.frame.angularVelocity)
            ui.armResumeJumpGuard(state.frame)
            unfreeze(velocity,angular)
            if ui.resumeJumpGuard then
                -- O impulso já está na velocidade gravada. Não dispara outro salto.
                hum:ChangeState(Enum.HumanoidStateType.Freefall)
                hum.Jump=false
            elseif state.jumpUntil and state.jumpUntil>=now() then
                hum.Jump=true
            end
            root.AssemblyLinearVelocity=velocity
            root.AssemblyAngularVelocity=angular
            if ui.resumeOrientation then ui.resumeOrientation(state.pose) end
        elseif state.origin and same and root.Anchored and (root.Position-state.goal).Magnitude<0.09
            and not hum.Sit and not hum.PlatformStand and not (ui.courseRestrained and ui.courseRestrained()) then
            root.CFrame=state.origin
            unfreeze(state.originalVelocity,state.originalAngular)
            if state.camera and state.camera==workspace.CurrentCamera and state.camera.CameraType~=Enum.CameraType.Scriptable then
                state.camera.CFrame=state.view
                state.camera.Focus=state.focus
            end
        else
            unfreeze(Vector3.zero,Vector3.zero)
        end
    end
    ui.tasResume=nil
    if mode~="record" then ui.stopResumeAnimation() end
    if state.replay and mode=="countdown" then
        endAnimations()
        mode="idle"
        if not closed and validCharacter() then showMarker() end
    end
    if reason and not closed then
        if state.holding and mode=="paused" and same and frames[state.index]==state.frame and ui.showTimelinePreview then
            ui.showTimelinePreview(state.index)
        end
        setStatus(reason)
        update()
    end
end
function ui.beginTasResume(replay)
    if ui.tasResume or exporting or ui.ghostActive then return end
    if replay then
        if mode~="idle" or #frames<2 then return end
    elseif mode~="paused" or not ui.tasAdvanced then
        return
    end
    if not character() then setStatus("Personagem indisponível."); return end
    local index=replay and 1 or (ui.tasCursor or #frames)
    local frame=frames[index]
    if not frame or (not replay and index>=maxFrames) then setStatus("Frame indisponível."); return end
    local ready,reason=ui.nearTasGhost(frame,not replay)
    if not ready then setStatus(reason); return end
    local pose=cframe(frame.CCFrame)
    local state={index=index,frame=frame,goal=pose.Position,pose=pose,root=root,humanoid=hum,autoRotate=hum.AutoRotate,replay=replay==true}
    if not replay then
        state.origin=root.CFrame
        state.originalVelocity=root.AssemblyLinearVelocity
        state.originalAngular=root.AssemblyAngularVelocity
        local camera=workspace.CurrentCamera
        if camera and camera.CameraType~=Enum.CameraType.Scriptable then
            state.camera,state.view,state.focus=camera,camera.CFrame,camera.Focus
        end
    end
    ui.tasResume=state
    if replay then mode="countdown" end
    hum.AutoRotate=false
    hum:Move(Vector3.zero,false)
    hum.Jump=false
    local ok,err=pcall(ui.tickTasResume,now())
    if not ok then warn("[TAS Resume] "..tostring(err)); ui.cancelTasResume("Falha ao entrar no fantasma.") end
end
function ui.tickTasResume(t)
    local state=ui.tasResume
    if not state then return end
    if mode~=(state.replay and "countdown" or "paused") or not validCharacter() or root~=state.root or frames[state.index]~=state.frame then
        ui.cancelTasResume("Operação cancelada.")
        return
    end
    if state.holding then
        local _,angle=state.pose:ToObjectSpace(root.CFrame):ToAxisAngle()
        if not root.Anchored or (root.Position-state.goal).Magnitude>0.08 or math.abs(angle)>math.rad(3) then
            ui.cancelTasResume("Posição alterada | Operação cancelada.")
            return
        end
        if not state.replay and (hum.Sit or hum.PlatformStand or (ui.courseRestrained and ui.courseRestrained())) then
            ui.cancelTasResume("Retomada cancelada. Controle indisponível.")
            return
        end
        if not state.replay and hum.Jump then state.jumpUntil=t+0.12 end
        local remaining=state.ends-t
        if remaining>0 then
            local digit=tostring(math.max(1,math.ceil(remaining)))
            if state.number.Text~=digit then state.number.Text=digit end
            hum.Jump=false
            return
        end
        if state.replay then
            local trial={id=HttpService:GenerateGUID(false),test="frame_replay",sampleCount=0,alignment={},startTarget=state.frame.position,maxError=0,sum=0}
            beginReplay(trial,now())
            ui.tasRelease()
            if validCharacter() then
                root.AssemblyLinearVelocity=v3(state.frame.velocity)
                root.AssemblyAngularVelocity=v3(state.frame.angularVelocity)
            end
        else
            ui.tasBranch(true)
            pendingStep=false
            savedElapsed=clock
            recordStart=now()
            mode="record"
            state.committed=true
            ui.startResumeAnimation()
            ui.tasRelease(true)
            ui.startTasSlow()
            ui.tasFirstStep=true
            recordStart=now()
            setStatus("Gravando")
            update()
        end
        return
    end
    local ready,reason=ui.nearTasGhost(state.frame,not state.replay)
    if not ready then ui.cancelTasResume(reason); return end
    freeze()
    state.holding=true
    applyFrame(state.frame)
    if state.replay then
        beginAnimations()
        applyAnimations(state.frame)
        clearMarker()
    else
        ui.prepareResumeAnimation(state.frame,state.index)
        -- Recupera o ângulo uma vez. A câmera continua livre durante a contagem.
        if state.camera then
            local view=state.frame.CCameraCFrame
            local goal=type(view)=="table" and #view==12 and cframe(view) or (state.view+(state.goal-state.origin.Position))
            state.camera.CFrame=goal
            state.camera.Focus=CFrame.new(state.goal)
        end
    end
    freezeVelocity=Vector3.zero
    freezeAngular=Vector3.zero
    root.AssemblyLinearVelocity=Vector3.zero
    root.AssemblyAngularVelocity=Vector3.zero
    local number=Instance.new("TextLabel",gui)
    number.Name="TASResumeCountdown"
    number.AnchorPoint=Vector2.new(0.5,0.5)
    number.Position=UDim2.fromScale(0.5,0.27)
    number.Size=UDim2.fromOffset(210,170)
    number.BackgroundTransparency=1
    local seconds=state.replay and 3 or ui.tasCountdown
    number.Text=tostring(seconds)
    number.TextColor3=Color3.fromRGB(250,250,252)
    number.TextStrokeColor3=Color3.fromRGB(12,12,14)
    number.TextStrokeTransparency=0.25
    number.Font=Enum.Font.GothamBlack
    number.TextSize=76
    number.ZIndex=90
    number.Active=false
    state.number=number
    if ui.stopTimelinePreview then ui.stopTimelinePreview() end
    state.ends=now()+seconds
    setStatus(state.replay and "Preparando reprodução | 3 segundos" or "Prepare a direção. O movimento volta no zero.")
    update()
end
-- [JM-DOC] Atualização do estado de alinhamento do percurso.
local function align(t)
    local r = returnData
    if not r or not validCharacter() or root.Anchored then finishReturn("Personagem alterado",false) return end
    local dt = math.clamp(r.lastTick and t-r.lastTick or 1/60,1/240,0.10)
    r.lastTick=t
    local f=frames[1]
    local m=metrics(f)
    m.t,m.returnStage=t-r.started,r.stage
    r.lastMetrics=m
    if t>=r.nextSample then
        r.trial.alignment[#r.trial.alignment+1]=m
        r.nextSample=t+0.08
        setStatus(string.format("%s | %.2f studs",m.positionError<=CLOSE_APPROACH and "Alinhando" or "Correndo",m.positionError))
    end
    if t-r.started>(r.timeout or 5) then finishReturn("Aproxime-se manualmente",false,m) return end
    if not m.grounded then
        if r.courseApproach and r.stage=="walk" then
            hum:Move(Vector3.zero,false)
            r.noGroundSince=r.noGroundSince or t
            if t-r.noGroundSince<0.18 then return end
        end
        finishReturn("Aguarde o chao",false,m)
        return
    end
    r.noGroundSince=nil
    if m.positionError>(r.approachRadius or PLAY_RADIUS) or math.abs(root.Position.Y-r.goal.Y)>(r.heightTolerance or PLAY_HEIGHT) then finishReturn("Fora do alcance inicial",false,m) return end
    local delta=flat(r.goal-root.Position)
    local d,ws=delta.Magnitude,hum.WalkSpeed
    local speedNow=root.AssemblyLinearVelocity.Magnitude
    if r.courseApproach and r.routePending then
        hum:Move(Vector3.zero,false)
        setStatus("Calculando caminho até a largada")
        return
    end
    local target=r.goal
    if r.courseApproach then
        local routeStatus
        target,routeStatus=ui.courseRouteTarget(r)
        if routeStatus=="failed" then
            if not clearNearRoute(r) then
                finishReturn("Não foi encontrado um caminho livre pelo chão",false,m)
                return
            end
            r.routeFailed=false
            target=r.goal
        end
        if not target then hum:Move(Vector3.zero,false); return end
    end
    -- O último waypoint do Roblox fica no chão, sob a posição gravada da raiz.
    if target~=r.goal and flat(target-r.goal).Magnitude<=0.10 then target=r.goal end
    local direction=flat(target-root.Position)
    local remaining=direction.Magnitude
    -- Só freia na reta final. Enquanto houver um desvio, segue os pontos da rota.
    local final=target==r.goal
    local rotate=r.courseApproach and not (final and d<=2)
    if hum.AutoRotate~=rotate then hum.AutoRotate=rotate end
    local clear,reason=clearNearRoute(r,target)
    if not clear then
        hum:Move(Vector3.zero,false)
        if not r.courseApproach or reason=="Chão indisponível sob o personagem" or (r.routeAttempts or 0)>=4 then
            finishReturn(reason or "Caminho bloqueado | Aproxime-se",false,m)
        else
            ui.requestCourseRoute(r)
        end
        return
    end
    -- Mede a aceleração apenas quando o personagem ainda não atingiu a velocidade pedida.
    local horizontal=flat(root.AssemblyLinearVelocity).Magnitude
    if r.previousSpeed and r.lastCommand and r.lastCommand>horizontal+0.1 then
        local observed=(horizontal-r.previousSpeed)/dt
        if observed>25 then r.brake=math.clamp(observed,50,160) end
    end
    r.previousSpeed=horizontal
    local brake=r.brake or 100
    if final and m.positionError<=MAX_FINAL_ADJUST then
        hum:Move(Vector3.zero,false)
        hum.Jump=false
        if speedNow<=0.35 then
            commitReturn(r,t)
        else
            r.closeStoppedAt=r.closeStoppedAt or t
            if t-r.closeStoppedAt>=0.8 then finishReturn("Inicio nao estabilizou | Aproxime-se",false,m) end
        end
        return
    end
    r.closeStoppedAt=nil
    if ws<=0 or remaining<=0.005 then
        finishReturn("Aproxime-se manualmente",false,m)
        return
    end
    if remaining<(r.routeProgress or math.huge)-0.01 then
        r.routeProgress,r.progressAt=remaining,t
    end
    local close=final and d<=CLOSE_APPROACH
    if t-r.progressAt>(close and 1.5 or 1.8) then
        hum:Move(Vector3.zero,false)
        if close or (r.routeAttempts or 0)>=4 then
            finishReturn("Aproxime-se manualmente",false,m)
        else
            ui.requestCourseRoute(r)
        end
        return
    end
    if not final then
        r.lastCommand=ws
        hum:Move(direction.Unit,false)
        return
    end
    -- Distância de frenagem em studs. Limita também o avanço de um quadro lento.
    local travel=math.max(0,d-RETURN_POSITION)
    local vdt=brake*dt
    local speed=math.min(ws,math.sqrt(2*brake*travel+vdt*vdt)-vdt,travel/dt)
    -- Se a altura ainda difere, termina o passo até o ponto de apoio.
    if m.positionError>MAX_FINAL_ADJUST then speed=math.max(speed,math.min(ws,2,d/dt)) end
    -- Vira para a orientação gravada durante os últimos passos, mantendo a posição física.
    if d<=2 and m.rotationError>0.1 then
        local fraction=math.clamp(dt/math.max(dt,(d-MAX_FINAL_ADJUST)/math.max(1,speed)),0,1)
        local pose=root.CFrame
        root.CFrame=CFrame.new(pose.Position)*pose.Rotation:Lerp(r.goalRotation,fraction)
    end
    r.lastCommand=speed
    hum:Move(direction.Unit*(speed/ws),false)
end
-- [JM-DOC] Prepara o estado de retorno.
local function prepareReturn(playAfter)
    if mode ~= "idle" or exporting then return end
    if #frames == 0 or (playAfter and #frames < 2) then setStatus("Grave um percurso primeiro") return end
    if not character() or root.Anchored then setStatus("Personagem indisponivel") return end
    local ready,message=nearStart()
    if not ready then setStatus(message) showMarker() update() return end
    local f=frames[1]
    if not recordedStartValid(f) then setStatus("Início inválido | Grave novamente") return end
    local pose=cframe(f.CCFrame)
    local t=now()
    local courseApproach=playAfter==true and ui.markerCourse~=nil
    local radius=courseApproach and ui.courseApproachRadius or PLAY_RADIUS
    returnData={play=playAfter,goal=pose.Position,stage="walk",stages={},started=t,nextSample=t,progressAt=t,footOffset=math.max(1,hum.HipHeight+root.Size.Y/2),courseApproach=courseApproach,approachRadius=radius,heightTolerance=courseApproach and ui.courseApproachHeight or PLAY_HEIGHT,timeout=courseApproach and math.clamp(radius*3/math.max(1,hum.WalkSpeed)+12,15,60) or 5,trial={id=HttpService:GenerateGUID(false),test=playAfter and "frame_replay" or "startpoint",sampleCount=0,alignment={},startTarget=f.position,returnTolerances={activationRadius=radius,activationHeight=PLAY_HEIGHT,position=RETURN_POSITION,maxFinalAdjustment=MAX_FINAL_ADJUST,stable=0},maxError=0,sum=0}}
    local rayParams=RaycastParams.new()
    rayParams.FilterType=Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances={root.Parent}
    rayParams.RespectCanCollide=true
    if courseApproach then rayParams=ui.courseRayParams(root) end
    returnData.rayParams=rayParams
    local distance=flat(pose.Position-root.Position).Magnitude
    returnData.goalRotation=pose.Rotation
    returnData.closeCourseStart=courseApproach and distance<=CLOSE_APPROACH
    returnData.trial.closeCourseStart=returnData.closeCourseStart
    local hit
    if courseApproach then hit=ui.courseSupport(root,hum,rayParams)
    else hit=workspace:Raycast(root.Position,Vector3.new(0,-10,0),rayParams) end
    if hit then returnData.footOffset=root.Position.Y-hit.Position.Y end
    returnData.returnHumanoid = hum
    returnData.originalAutoRotate = hum.AutoRotate
    returnData.trial.approachFacing = cf(root.CFrame)
    returnData.trial.originalAutoRotate = hum.AutoRotate
    if courseApproach and not ui.courseGroundContact(root,hum) then
        finishReturn("Aguarde o chão",false)
        return
    end
    if courseApproach and not returnData.closeCourseStart and ui.prepareCourseRunVisual then
        local ok,err=pcall(ui.prepareCourseRunVisual,returnData,root.Parent,frames)
        if not ok then warn("[Parkour Corrida] "..tostring(err)) end
    end
    if not marker or marker.Parent~=ui.worldVisuals then showMarker() end
    mode="align"
    ui.courseMotionSample=courseApproach and {root=root,position=root.Position,time=now(),speed=root.AssemblyLinearVelocity.Magnitude,mode="align"} or nil
    hum.AutoRotate = courseApproach and distance>2
    if courseApproach and not returnData.closeCourseStart then
        ui.requestCourseRoute(returnData)
    end
    setStatus(distance<=CLOSE_APPROACH and "Alinhando início" or "Correndo até a largada")
    update()
end
-- [JM-DOC] Solicita retorno ao início.
local function returnStart() prepareReturn(false) end
-- [JM-DOC] Solicita reprodução da gravação.
local function play()
    if exporting or #frames<2 or mode~="idle" then return end
    if ui.stopGhost then ui.stopGhost(true) end
    prepareReturn(true)
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-17] TAS: FANTASMA
-- [JM-DOC] Prévia visual independente e descarte dos recursos temporários.
-- [JM-DOC] =============================================================
do
    local state
    -- [JM-DOC] Encerra a prévia e destrói seus recursos.
    function ui.stopGhost(quiet)
        local old=state
        state=nil
        ui.ghostActive=false
        ui.ghostElapsed=0
        if old then
            if old.connection then old.connection:Disconnect() end
            local camera=old.camera
            if camera and camera==workspace.CurrentCamera and camera.CameraSubject==old.focusRoot then
                if old.subject and old.subject.Parent then camera.CameraSubject=old.subject end
                if camera.CameraType==Enum.CameraType.Custom then
                    camera.CFrame=old.view
                    camera.Focus=old.focus
                end
            end
            if old.model then old.model:Destroy() end
            if not quiet and not closed then ui.notifyCourse("Fantasma","Prévia encerrada.",true) end
        end
    end
    -- [JM-DOC] Remove a prévia da linha do tempo.
    function ui.stopTimelinePreview()
        if state and state.preview then ui.stopGhost(true) end
    end
    -- [JM-DOC] Mostra a prévia do quadro selecionado.
    function ui.showTimelinePreview(index)
        if closed or mode~="paused" or not ui.tasAdvanced or not frames[index] then return false end
        if state and state.preview and state.run==frames and state.model.Parent then
            local ok,err=pcall(state.draw,frames[index])
            if not ok then
                warn("[TAS Timeline] "..tostring(err))
                ui.stopGhost(true)
            end
            return ok
        end
        return ui.startGhost(1,index)
    end
    -- [JM-DOC] Constrói a rotina de renderização da prévia.
    function ui.ghostRenderer(ghost,gr,partPose)
        ghost.Name="JamersonTASGhost"
        local graph,parts,bones={}, {}, {}
        local base={}
        for _,obj in ipairs(ghost:GetDescendants()) do
            if obj:IsA("BasePart") then
                local key=jointKey(obj,ghost)
                local saved=key and partPose[key]
                base[obj]=saved and cframe(saved) or gr.CFrame:ToObjectSpace(obj.CFrame)
                parts[#parts+1]=obj
                graph[obj]={}
                obj.Anchored=true
                obj.CanCollide=false
                obj.CanTouch=false
                obj.CanQuery=false
                obj.CastShadow=false
            elseif obj:IsA("Bone") then
                bones[#bones+1]={obj=obj,key=jointKey(obj,ghost),original=obj.Transform}
            elseif obj:IsA("Highlight") then
                obj.FillColor=Color3.fromRGB(83,185,230)
                obj.OutlineColor=Color3.fromRGB(165,225,255)
                obj.FillTransparency=0.82
                obj.OutlineTransparency=0.18
            end
        end
        for _,obj in ipairs(ghost:GetDescendants()) do
            local edge
            if obj:IsA("JointInstance") and obj.Part0 and obj.Part1 and graph[obj.Part0] and graph[obj.Part1] then
                local motor=obj:IsA("Motor6D")
                edge={a=obj.Part0,b=obj.Part1,c0=obj.C0,c1=obj.C1,key=motor and jointKey(obj,ghost) or nil,transform=motor and obj.Transform or CFrame.identity}
            elseif obj:IsA("WeldConstraint") and obj.Part0 and obj.Part1 and graph[obj.Part0] and graph[obj.Part1] then
                edge={a=obj.Part0,b=obj.Part1,fixed=base[obj.Part0]:ToObjectSpace(base[obj.Part1])}
            end
            if edge then
                graph[edge.a][#graph[edge.a]+1]=edge
                graph[edge.b][#graph[edge.b]+1]=edge
                obj:Destroy()
            end
        end
        local function draw(f,approach)
            local origin=approach and approach.origin or cframe(f.CCFrame)
            local transforms=f.jointPose or {}
            local placed={[gr]=origin}
            local queue={gr}
            local head=1
            while head<=#queue do
                local part=queue[head]
                head=head+1
                for _,edge in ipairs(graph[part]) do
                    local other=part==edge.a and edge.b or edge.a
                    if not placed[other] then
                        local relation=edge.fixed
                        if not relation then
                            local saved=edge.key and transforms[edge.key]
                            local transform=approach and approach.pose[edge.key] or (saved and cframe(saved) or edge.transform)
                            relation=edge.c0*transform*edge.c1:Inverse()
                        end
                        placed[other]=placed[part]*(part==edge.a and relation or relation:Inverse())
                        queue[#queue+1]=other
                    end
                end
            end
            local shift=approach and approach.groundShift and approach.groundShift(placed)
            for _,part in ipairs(parts) do
                local pose=placed[part] or origin*base[part]
                part.CFrame=shift and pose+shift or pose
            end
            for _,entry in ipairs(bones) do
                local saved=entry.key and transforms[entry.key]
                entry.obj.Transform=(approach and approach.pose[entry.key]) or (saved and cframe(saved) or entry.original)
            end
        end
        return draw
    end
    function ui.changeGhostSpeed(rate,stamp)
        if not state or state.preview then return end
        state.at=state.at+(stamp-state.stamp)*state.speed
        state.stamp=stamp
        state.speed=rate
    end
    -- [JM-DOC] Inicia a prévia visual da gravação.
    function ui.startGhost(speed,previewIndex,clipA,clipB,fromCursor)
        speed=math.clamp(tonumber(speed) or 1,0.25,1)
        if closed or exporting or #frames<1 or (previewIndex and (mode~="paused" or not frames[previewIndex]) or not previewIndex and ((mode~="idle" and not (mode=="paused" and ui.tasAdvanced and not ui.tasResume)) or #frames<2)) then return false,"Carregue ou grave um percurso." end
        if not markerTemplate then
            if not character() then return false,"Personagem indisponível." end
            captureMarkerTemplate()
        end
        if not markerTemplate then return false,"Avatar indisponível." end
        ui.stopGhost(true)
        local ghost=markerTemplate:Clone()
        if not ghost then return false,"Não foi possível copiar o avatar." end
        local gr=ghost:FindFirstChild("HumanoidRootPart")
        if not gr then ghost:Destroy(); return false,"Avatar sem raiz." end
        local draw=ui.ghostRenderer(ghost,gr,markerPartPose)
        local run=frames
        local first,last=1,#run
        if not previewIndex and clipA and clipB and run[clipA] and run[clipB] and clipA<clipB then
            first,last=clipA,clipB
            while first>1 and run[first].t>run[clipA].t-0.6 do first=first-1 end
            while last<#run and run[last].t<run[clipB].t+0.8 do last=last+1 end
        end
        if fromCursor and not previewIndex and not clipB and run[fromCursor] then
            first=fromCursor
            -- Ao editar o último instante, dê contexto suficiente para ver a chegada.
            local lead=run[last].t-run[first].t<0.35 and 1.5 or 0.35
            while first>1 and run[first].t>run[fromCursor].t-lead do first=first-1 end
        end
        local item={model=ghost,index=first,stamp=now(),at=run[first].t,speed=speed,preview=previewIndex~=nil,draw=draw,run=run,playMode=mode}
        local ok,err=pcall(draw,run[previewIndex or first])
        if not ok then ghost:Destroy(); warn("[TAS Ghost] "..tostring(err)); return false,"Falha ao montar a pose." end
        ghost.Parent=ui.worldVisuals
        state=item
        if item.preview then return true,"Prévia visual da timeline." end
        local camera=workspace.CurrentCamera
        if mode=="paused" and validCharacter() and not ui.freecamActive and camera
            and camera.CameraType==Enum.CameraType.Custom and (camera.CameraSubject==hum or camera.CameraSubject==root)
            and (gr.Position-root.Position).Magnitude>12 then
            item.camera,item.subject,item.focusRoot=camera,camera.CameraSubject,gr
            item.view,item.focus=camera.CFrame,camera.Focus
            camera.CameraSubject=gr
        end
        ui.ghostActive=true
        ui.ghostElapsed=item.at
        local function finish(problem)
            ui.stopGhost(true)
            if item.playMode=="paused" and mode=="paused" and not ui.tasResume then ui.showTimelinePreview(ui.tasCursor or #frames) end
            if problem then
                warn("[TAS Ghost] "..tostring(problem))
                ui.notifyCourse("Fantasma","Falha na prévia visual.",false)
            else
                ui.notifyCourse("Fantasma","Prévia concluída.",true)
            end
        end
        local function render()
            local t=math.min(run[last].t,item.at+(now()-item.stamp)*item.speed)
            ui.ghostElapsed=t
            while item.index<last and run[item.index+1].t<=t do item.index=item.index+1 end
            local a=run[item.index]
            local b=item.index<last and run[item.index+1] or nil
            local alpha=ui.tasBetween(a,b,t)
            if alpha>0 then
                draw(a,{origin=ui.tasRootAt(a,b,alpha),pose=ui.tasPoseAt(a,b,alpha)})
            else
                draw(a)
            end
            item.finished=item.index==last
        end
        item.connection=RunService.RenderStepped:Connect(function()
            if closed or state~=item or frames~=run or mode~=item.playMode or ui.tasResume or not ghost.Parent then
                if state==item then ui.stopGhost(true) end
                return
            end
            -- Exibe o último quadro antes de destruir o modelo.
            if item.finished then finish(); return end
            local success,problem=pcall(render)
            if not success then finish(problem) end
        end)
        return true,run[1].jointPose and next(run[1].jointPose) and "Fantasma reproduzindo." or "Prévia: gravação sem poses completas."
    end
end

local STORE = "EB_Gravacoes"
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-18] TAS: ARMAZENAMENTO
-- [JM-DOC] Leitura e escrita de gravações, validação de esquema, identificação e biblioteca local.
-- [JM-DOC] =============================================================
-- [JM-DOC] Verifica se as funções necessárias ao armazenamento estão disponíveis.
local function storageAvailable()
    return type(isfolder)=="function" and type(makefolder)=="function" and type(listfiles)=="function" and type(writefile)=="function" and type(readfile)=="function" and type(delfile)=="function"
end
-- [JM-DOC] Garante a existência da pasta de gravações.
local function ensureStore()
    if not storageAvailable() then error("Armazenamento local indisponivel neste ambiente") end
    if not isfolder(STORE) then makefolder(STORE) end
end
-- [JM-DOC] Valida o formato do identificador de gravação.
local function validId(id)
    return type(id)=="string" and #id==36 and id:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$")~=nil
end
-- [JM-DOC] Constrói o caminho do arquivo a partir de um identificador válido.
local function savePath(id)
    assert(validId(id), "ID invalido")
    return STORE .. "/" .. id .. ".json"
end
-- [JM-DOC] Aceita apenas números finitos.
local function finite(x)
    return type(x)=="number" and x==x and math.abs(x)<math.huge
end
-- [JM-DOC] Verifica quantidade e validade dos valores de uma lista numérica.
local function numericArray(x,n)
    if type(x)~="table" or #x~=n then return false end
    for i=1,n do if not finite(x[i]) then return false end end
    return true
end
-- [JM-DOC] Valida o esquema da gravação e a consistência de seus quadros.
local function validateRun(data,id)
    if type(data)~="table" or data.schema~="EBRecording1" or data.id~=id or not validId(id) or type(data.name)~="string" or not finite(data.duration) or not finite(data.createdAt) or not finite(data.placeId) or type(data.frames)~="table" or #data.frames<2 or #data.frames>maxFrames or data.count~=#data.frames then return false end
    local prev=-1
    for _,f in ipairs(data.frames) do
        if type(f)~="table" or not finite(f.t) or f.t<0 or f.t<=prev or not numericArray(f.position,3) or not numericArray(f.CCFrame,12) or not numericArray(f.velocity,3) or not numericArray(f.VVelocity,3) or not numericArray(f.angularVelocity,3) or type(f.grounded)~="boolean" then return false end
        if f.jointPose~=nil then
            if type(f.jointPose)~="table" then return false end
            for _,v in pairs(f.jointPose) do if not numericArray(v,12) then return false end end
        end
        if f.animations~=nil and type(f.animations)~="table" then return false end
        prev=f.t
    end
    return data.frames[1].t==0 and math.abs(data.duration-prev)<0.001
end
-- [JM-DOC] Lê, decodifica e valida um arquivo de gravação.
local function readRun(id)
    local data=HttpService:JSONDecode(readfile(savePath(id)))
    assert(validateRun(data,id), "Gravacao invalida")
    return data
end
-- [JM-DOC] Renomeia uma gravação com verificação do arquivo salvo.
-- Metadados válidos nesta sessão. Nunca mantém os frames no índice.
ui.libraryIndex={}
function ui.indexRun(data)
    local id=data.id
    if data.placeId~=game.PlaceId then ui.libraryIndex[id]=false; return end
    local first=data.frames[1]
    ui.libraryIndex[id]={id=id,name=data.name,duration=data.duration,createdAt=data.createdAt,count=data.count,
        startPosition=recordedStartValid(first) and Vector3.new(table.unpack(first.position)) or nil}
end
function ui.renameRecording(id,newName)
    if closed or exporting or mode~="idle" or not validId(id) then return false,"Finalize a atividade primeiro." end
    newName=type(newName)=="string" and newName:match("^%s*(.-)%s*$") or ""
    if newName=="" then return false,"Digite um nome para a gravação." end
    local original,path,writing
    local ok,problem=pcall(function()
        path=savePath(id)
        original=readfile(path)
        local data=HttpService:JSONDecode(original)
        assert(validateRun(data,id),"Gravação inválida")
        assert(data.placeId==game.PlaceId,"Gravação de outro mapa")
        if data.name==newName then return end
        data.name=newName
        local raw=HttpService:JSONEncode(data)
        writing=true
        writefile(path,raw)
        assert(readfile(path)==raw,"Falha na verificação")
    end)
    if not ok then
        if writing and original then
            local restored,err=pcall(function()
                writefile(path,original)
                assert(readfile(path)==original,"Falha ao restaurar")
            end)
            if not restored then warn("[TAS Rename] "..tostring(err)) end
        end
        warn("[TAS Rename] "..tostring(problem))
        return false,"Não foi possível renomear. Confira o console."
    end
    if activeSaveId==id and nameBox then nameBox.Text=newName end
    if ui.tasHistory then
        for _,stack in ipairs({ui.tasHistory.undo,ui.tasHistory.redo}) do
            for _,entry in ipairs(stack) do
                if entry.saveId==id then entry.name=newName end
            end
        end
    end
    setStatus("Gravação renomeada")
    if ui.libraryIndex[id] then ui.libraryIndex[id].name=newName end
    refreshLibrary()
    return true,"Nome atualizado."
end
-- [JM-DOC] Serializa a sessão atual e atualiza a biblioteca após salvar.
local function saveRecording()
    if exporting or mode~="idle" or #frames<2 then return end
    exporting=true
    update()
    local id=HttpService:GenerateGUID(false)
    local ok,err=pcall(function()
        ensureStore()
        local name=nameBox and nameBox.Text:match("^%s*(.-)%s*$") or ""
        if name=="" then name="Run "..os.date("%d/%m %H:%M:%S") end
        local data={schema="EBRecording1",version=8,revision="EB2",id=id,name=name,createdAt=os.time(),placeId=game.PlaceId,duration=frames[#frames].t,count=#frames,startPoint=frames[1],frames=frames,savestates=savestates,markerPartPose=markerPartPose}
        assert(validateRun(data,id),"Gravação inválida")
        local raw=HttpService:JSONEncode(data)
        writefile(savePath(id),raw)
        assert(readfile(savePath(id))==raw,"Falha na verificacao do arquivo")
        ui.indexRun(data)
        activeSaveId=id
        if nameBox then nameBox.Text=name end
    end)
    exporting=false
    if ok then setStatus("Gravacao salva no PC") else setStatus("Falha ao salvar | Confira console") warn("[EB] "..tostring(err)) end
    refreshLibrary()
    update()
    return ok
end
-- [JM-DOC] Carrega uma gravação válida, verificando o mapa e o estado da sessão.
local function loadRecording(id,courseName,isCurrent,approvedDraft,automatic)
    local function allowed()
        return not closed and mode=="idle" and not ui.draftBusy()
            and not (automatic and ui.tasPanelOpen())
            and (not ui.hasDraft() or approvedDraft==frames)
    end
    if not allowed() then return end
    local ok,data=pcall(readRun,id)
    if isCurrent and not isCurrent() then return end
    if not allowed() then return end
    if not ok or data.placeId~=game.PlaceId then
        ui.libraryIndex[id]=nil
        ui.notifyCourse("TAS","Falha ao abrir. A gravação atual foi mantida.",false)
        if not ok then warn(data) end
        return
    end
    if not character() then ui.notifyCourse("TAS","Personagem indisponível.",false); return end
    ui.indexRun(data)
    if not courseName and ui.cancelCourseSelection then ui.cancelCourseSelection() end
    if ui.stopGhost then ui.stopGhost(true) end
    ui.markerCourse=courseName
    clearMarker()
    ui.resetTasHistory()
    ui.tasAuditCache=nil
    frames=data.frames
    savestates=type(data.savestates)=="table" and data.savestates or {}
    trials={}
    markerPartPose={}
    if type(data.markerPartPose)=="table" then
        for k,v in pairs(data.markerPartPose) do if type(k)=="string" and numericArray(v,12) then markerPartPose[k]=v end end
    end
    clock=frames[#frames].t
    savedElapsed=clock
    activeSaveId=id
    ui.autoPreviewId=automatic and id or nil
    if nameBox then nameBox.Text=data.name end
    captureMarkerTemplate()
    showMarker()
    setStatus("Carregado | "..data.name)
    update()
    if not courseName then refreshLibrary() end
    return true
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-19] ENCERRAMENTO E COMPONENTES
-- [JM-DOC] Liberação de recursos, desconexão de eventos e elementos reutilizáveis da interface.
-- [JM-DOC] =============================================================
-- [JM-DOC] Encerramento central: libera módulos, desconecta eventos e remove a interface.
local function cleanup(animated)
    if ui.stopGhost then ui.stopGhost(true) end
    if closed then
        if not animated and gui.Parent then gui:Destroy() end
        return
    end
    if ui.orientationDock then ui.orientationDock.close() end
    if ui.mainWindowDrag then ui.mainWindowDrag.stop() end
    if ui.stopFreecam then ui.stopFreecam() end
    if ui.stopPublicChatLogs then ui.stopPublicChatLogs() end
    if ui.stopAutoTimerChat then ui.stopAutoTimerChat() end
    if ui.flushPreferences then ui.flushPreferences() end
    if ui.stopHitbox then ui.stopHitbox() end
    if ui.stopReloadIndicators then ui.stopReloadIndicators() end
    if ui.flushNotes then ui.flushNotes() end
    if ui.restoreOptimization then ui.restoreOptimization() end
    shutdownQTE()
    stop()
    closed = true
    RunService:UnbindFromRenderStep(renderName)
    clearMarker()
    clearMarkerTemplate()
    for _, c in ipairs(connections) do c:Disconnect() end
    for _, tween in pairs(ui.tweens) do tween:Cancel() end
    if not animated then
        gui:Destroy()
        return
    end
    local entries, roots = {}, {}
    local contentDuration=0.13
    local backgroundStart=0.19
    local backgroundDuration=0.15
    local contentHidden=false
    for _, obj in ipairs(gui:GetDescendants()) do
        if obj:IsA("GuiButton") then
            obj.Active=false
            obj.Interactable=false
        elseif obj:IsA("TextBox") then
            obj:ReleaseFocus()
            obj.TextEditable=false
        end
    end
    local function collect(obj)
        if obj:IsA("GuiObject") and not obj.Visible then return end
        local function add(prop)
            local base=obj[prop]
            if base>=1 then return end
            local owner=obj:IsA("UIStroke") and obj.Parent or obj
            local delay,duration=0,contentDuration
            if owner==panel and (prop=="BackgroundTransparency" or obj:IsA("UIStroke")) then
                delay,duration=backgroundStart,backgroundDuration
            end
            entries[#entries+1]={obj=obj,prop=prop,base=base,delay=delay,duration=duration}
        end
        if obj:IsA("CanvasGroup") then
            add("GroupTransparency")
            return
        end
        if obj:IsA("GuiObject") then add("BackgroundTransparency") end
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            add("TextTransparency")
            add("TextStrokeTransparency")
        elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
            add("ImageTransparency")
        elseif obj:IsA("UIStroke") then
            add("Transparency")
        end
        if obj:IsA("ScrollingFrame") then add("ScrollBarImageTransparency") end
        for _, child in ipairs(obj:GetChildren()) do collect(child) end
    end
    for _, obj in ipairs(gui:GetChildren()) do
        if obj:IsA("GuiObject") and obj.Visible then
            roots[#roots+1]={obj=obj,position=obj.Position}
            collect(obj)
        end
    end
    local started=os.clock()
    local exitConnection
    exitConnection=RunService.RenderStepped:Connect(function()
        if not gui.Parent then exitConnection:Disconnect(); return end
        local elapsed=(os.clock()-started)/ui.motion(1)
        local function ease(value)
            local t=math.clamp(value,0,1)
            return t*t*(3-2*t)
        end
        for _, entry in ipairs(entries) do
            if entry.obj.Parent then
                local alpha=ease((elapsed-entry.delay)/entry.duration)
                entry.obj[entry.prop]=entry.base+(1-entry.base)*alpha
            end
        end
        if not contentHidden and elapsed>=contentDuration then
            contentHidden=true
            for _,child in ipairs(panel:GetChildren()) do
                if child:IsA("GuiObject") then child.Visible=false end
            end
            for _,item in ipairs(roots) do
                if item.obj~=panel and item.obj.Parent then item.obj.Visible=false end
            end
        end
        local movement=ease((elapsed-backgroundStart)/backgroundDuration)
        for _, item in ipairs(roots) do
            if item.obj==panel and item.obj.Parent then item.obj.Position=item.position+UDim2.fromOffset(0,10*movement) end
        end
        if elapsed>=backgroundStart+backgroundDuration then
            exitConnection:Disconnect()
            gui:Destroy()
        end
    end)
end
local hook = Instance.new("BindableFunction")
hook.Name = "TASCleanup"
hook.OnInvoke = function(caller)
    if caller=="Jamerson227" and not closed and (ui.hasDraft() or ui.draftBusy()) then
        ui.notifyCourse("TAS","Reabertura cancelada. Finalize e salve ou descarte o rascunho.",false)
        return "TAS_BUSY"
    end
    cleanup(false)
end
hook.Parent = gui
-- [JM-DOC] Fábrica de botões: posição, dimensões, função de clique e estilo.
local function button(text, x, y, w, h, fn, emphasis, parent)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w, h)
    b.Position = UDim2.fromOffset(x, y)
    b.BackgroundColor3 = emphasis and Color3.fromRGB(235,235,235) or Color3.fromRGB(48,48,48)
    b.BackgroundTransparency=emphasis and 0.04 or 0.24
    b.TextColor3 = emphasis and Color3.fromRGB(19, 19, 21) or Color3.fromRGB(237, 237, 240)
    b.TextSize = 12
    b.Font = Enum.Font.GothamMedium
    b.Text = text
    b.Modal = false
    b.AutoButtonColor = true
    b.BorderSizePixel=0
    b.Parent = parent or panel
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    connect(b.Activated, fn)
    return b
end
-- Uma única confirmação, compartilhada pelas ações que podem substituir dados.
do
    local shade=Instance.new("TextButton")
    shade.Name="TASConfirmation"
    shade.Size=UDim2.fromScale(1,1)
    shade.Text=""
    shade.BackgroundColor3=Color3.fromRGB(5,5,8)
    shade.BackgroundTransparency=0.37
    shade.BorderSizePixel=0
    shade.ZIndex=150
    shade.Active=true
    shade.AutoButtonColor=false
    shade.Modal=true
    shade.Visible=false
    shade.Parent=gui
    local card=ui.surface(shade,0,0,404,174,Color3.fromRGB(25,25,28),12,true)
    card.BackgroundTransparency=0
    card.AnchorPoint=Vector2.new(0.5,0.5)
    card.Position=UDim2.fromScale(0.5,0.5)
    card.ZIndex=151
    card.Active=true
    local scale=Instance.new("UIScale",card)
    local function fit()
        scale.Scale=math.clamp(math.min((gui.AbsoluteSize.X-20)/404,(gui.AbsoluteSize.Y-20)/174),0.35,1)
    end
    connect(gui:GetPropertyChangedSignal("AbsoluteSize"),fit)
    local title=label("",18,14,368,25,16,nil,card)
    title.Font=Enum.Font.GothamBold
    local body=label("",18,42,368,46,13,Color3.fromRGB(210,210,218),card)
    body.TextWrapped=true
    local hint=label("",18,88,368,20,11,Color3.fromRGB(252,191,115),card)
    local function dismiss()
        ui.tasPrompt=nil
        shade.Visible=false
    end
    local function cancel()
        if ui.tasPrompt and not ui.tasPrompt.busy then dismiss() end
    end
    local function accept(save)
        local p=ui.tasPrompt
        if not p or p.busy or closed then return end
        if exporting or mode~="idle" or frames~=p.frames or activeSaveId~=p.id then
            dismiss()
            ui.notifyCourse("TAS","A atividade mudou. Tente novamente.",false)
            return
        end
        p.busy=true
        if save then
            if p.delete or #frames<2 then p.busy=false; return end
            hint.Text="Salvando..."
            local ok,saved=pcall(saveRecording)
            if not ok or not saved then
                p.busy=false
                hint.Text="Falha ao salvar. Seu rascunho foi mantido."
                if not ok then warn(saved) end
                return
            end
        end
        if ui.tasPrompt~=p or closed then return end
        dismiss()
        -- O descarte só se efetiva se a próxima gravação realmente abrir.
        p.action(not save and not p.delete and p.frames or nil)
    end
    local cancelButton=button("Cancelar",18,119,102,36,cancel,false,card)
    local discard=button("Descartar",128,119,100,36,function() accept(false) end,false,card)
    discard.TextColor3=Color3.fromRGB(255,151,151)
    local save=button("Salvar e continuar",236,119,150,36,function() accept(true) end,true,card)
    for _,obj in ipairs({title,body,hint,cancelButton,discard,save}) do obj.ZIndex=152 end
    function ui.confirmTAS(message,action,deleting)
        if closed or ui.tasPrompt then return end
        if mode~="idle" or exporting or ui.tasResume then
            ui.notifyCourse("TAS","Finalize a atividade antes de continuar.",false)
            return
        end
        if not deleting and not ui.hasDraft() then action(); return end
        if ui.cancelPlayerPick then ui.cancelPlayerPick() end
        ui.tasPrompt={action=action,delete=deleting,frames=frames,id=activeSaveId}
        title.Text=deleting and "Excluir gravação?" or "Gravação não salva"
        body.Text=message
        hint.Text=deleting and "O arquivo será removido do computador."
            or (#frames<2 and "São necessários dois frames para salvar." or "Cancelar mantém o rascunho aberto.")
        save.Visible=not deleting and #frames>=2
        discard.Text=deleting and "Excluir" or "Descartar"
        discard.Position=UDim2.fromOffset(save.Visible and 128 or 286,119)
        fit()
        shade.Visible=true
    end
    connect(game:GetService("UserInputService").InputBegan,function(input)
        if input.KeyCode==Enum.KeyCode.Escape then cancel() end
    end)
    function ui.requestClose()
        if ui.draftBusy() or ui.hasDraft() then
            ui.confirmTAS("Salvar a gravação antes de fechar o menu?",function() cleanup(true) end)
        else
            cleanup(true)
        end
    end
end
-- [JM-DOC] Cria um controle de arraste reutilizável para janelas.
function ui.makeWindowDraggable(window,handle,channel,canDrag,onMove)
    local inputService=game:GetService("UserInputService")
    local drag=nil
    local function stopDrag()
        drag=nil
    end
    local function clampPosition(position)
        local viewport=gui.AbsoluteSize
        local size=window.AbsoluteSize
        local anchor=window.AnchorPoint
        local x=position.X.Scale*viewport.X+position.X.Offset
        local y=position.Y.Scale*viewport.Y+position.Y.Offset
        local left=math.clamp(x-size.X*anchor.X,0,math.max(0,viewport.X-size.X))
        local top=math.clamp(y-size.Y*anchor.Y,0,math.max(0,viewport.Y-size.Y))
        return UDim2.new(position.X.Scale,left+size.X*anchor.X-position.X.Scale*viewport.X,position.Y.Scale,top+size.Y*anchor.Y-position.Y.Scale*viewport.Y)
    end
    handle.Active=true
    connect(handle.InputBegan,function(input)
        if closed or drag or not window.Visible or (canDrag and not canDrag()) then return end
        local kind=input.UserInputType
        if kind~=Enum.UserInputType.MouseButton1 and kind~=Enum.UserInputType.Touch then return end
        if channel and ui.tweens[channel] then ui.tweens[channel]:Cancel() end
        drag={input=input,kind=kind,start=Vector2.new(input.Position.X,input.Position.Y),origin=window.Position}
    end)
    connect(inputService.InputChanged,function(input)
        if not drag then return end
        if closed or not window.Visible or (canDrag and not canDrag()) then stopDrag(); return end
        if drag.kind==Enum.UserInputType.Touch then
            if input~=drag.input then return end
        elseif input.UserInputType~=Enum.UserInputType.MouseMovement then return end
        local delta=Vector2.new(input.Position.X,input.Position.Y)-drag.start
        local nextPosition=clampPosition(drag.origin+UDim2.fromOffset(delta.X,delta.Y))
        window.Position=nextPosition
        if onMove then onMove(nextPosition) end
    end)
    connect(inputService.InputEnded,function(input)
        if drag and (input==drag.input or (drag.kind==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseButton1)) then stopDrag() end
    end)
    connect(inputService.WindowFocusReleased,stopDrag)
    return {stop=stopDrag,clamp=clampPosition}
end
local activeTab = "Home"
local parkourTab, exerciseTab, collapseButton
ui.openMotion={nav={},header={},sections={},wasOpen=false}
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-20] INTERFACE: TRANSIÇÕES
-- [JM-DOC] Organização das páginas em seções, animação de abertura, navegação e minimização.
-- [JM-DOC] =============================================================
do
    local m=ui.openMotion
    -- [JM-DOC] Anima uma transição identificada por canal.
    function m.play(obj,duration,props,channel,delay,style)
        if ui.optimizationLiteMode then duration=math.min(duration,0.03); delay=0 end
        if ui.tweens[channel] then ui.tweens[channel]:Cancel() end
        local tween=ui.tweenService:Create(obj,TweenInfo.new(ui.motion(duration),style or Enum.EasingStyle.Quart,Enum.EasingDirection.Out,0,false,ui.motion(delay or 0)),props)
        ui.tweens[channel]=tween
        tween:Play()
        return tween
    end
    -- [JM-DOC] Localiza a página e organiza seus elementos em seções.
    function m.preparePage(page,key)
        if m.sections[key] then return m.sections[key] end
        -- Estas abas alternam painéis próprios que precisam manter a hierarquia.
        if key=="Optimization" or key=="Combat" or key=="Others" or key=="Settings" then
            m.sections[key]={}
            return m.sections[key]
        end
        local split=key=="Optimization" and 80 or key=="Exercicios" and 182 or key=="Parkour" and 68 or key=="Parkours" and 240 or (key=="Settings" or key=="Combat" or key=="Volvers") and 286 or 126
        local sections={}
        for i=1,2 do
            local y=i==1 and 0 or split
            sections[i]={y=y,height=i==1 and split or (key=="Parkours" and 312 or 286)-split}
        end
        local children=page:GetChildren()
        for _,child in ipairs(children) do
            if child:IsA("GuiObject") then
                local pos=child.Position
                local section=sections[pos.Y.Offset>=split and 2 or 1]
                if child:IsA("Frame") and pos.X.Offset==0 and pos.Y.Offset==section.y and child.Size.X.Offset==464 then
                    section.background=child
                    section.backgroundAlpha=child.BackgroundTransparency
                    section.stroke=child:FindFirstChildOfClass("UIStroke")
                    if section.stroke then section.strokeAlpha=section.stroke.Transparency end
                else
                    if not section.group then
                        local g=Instance.new("CanvasGroup")
                        g.Name="SectionContent"
                        g.BackgroundTransparency=1
                        g.BorderSizePixel=0
                        g.Position=UDim2.fromOffset(0,section.y)
                        g.Size=UDim2.fromOffset(464,section.height)
                        g.ZIndex=2
                        g.Parent=page
                        section.group=g
                    end
                    child.Position=UDim2.new(pos.X.Scale,pos.X.Offset,pos.Y.Scale,pos.Y.Offset-section.y)
                    child.Parent=section.group
                end
            end
        end
        m.sections[key]=sections
        return sections
    end
    function m.showPage(page,key,reopening)
        local sections=m.preparePage(page,key)
        local delay=reopening and 0.065 or 0
        if ui.tweens["page"] then ui.tweens["page"]:Cancel() end
        page.Position=UDim2.fromOffset(198,134)
        page.Visible=true
        m.play(page,0.27,{Position=UDim2.fromOffset(198,128)},"openPage_"..key,0)
        for i,section in ipairs(sections) do
            local id=key..tostring(i)
            local offset=delay+(i-1)*0.065
            if section.background then
                local bg=section.background
                if ui.tweens["openBackground_"..id] then ui.tweens["openBackground_"..id]:Cancel() end
                bg.BackgroundTransparency=1
                m.play(bg,0.16,{BackgroundTransparency=section.backgroundAlpha},"openBackground_"..id,offset)
            end
            if section.stroke then
                if ui.tweens["openStroke_"..id] then ui.tweens["openStroke_"..id]:Cancel() end
                section.stroke.Transparency=1
                m.play(section.stroke,0.18,{Transparency=section.strokeAlpha},"openStroke_"..id,offset)
            end
            if section.group then
                local g=section.group
                local channel="openContent_"..id
                if ui.tweens[channel] then ui.tweens[channel]:Cancel() end
                g.GroupTransparency=1
                g.Position=UDim2.fromOffset(0,section.y+5)
                m.play(g,0.28,{GroupTransparency=0,Position=UDim2.fromOffset(0,section.y)},channel,offset+0.09)
            end
        end
    end
    function m.showHeader(key)
        for id,entry in pairs(m.header) do
            entry.group.Visible=id==key
        end
        local entry=m.header[key]
        if not entry then return end
        for _,channel in ipairs({"openHeaderIcon","openHeaderScale","openHeaderRotation","openHeaderText"}) do
            if ui.tweens[channel] then ui.tweens[channel]:Cancel() end
        end
        entry.group.GroupTransparency=1
        entry.scale.Scale=0.65
        entry.icon.Rotation=-12
        ui.pageTitle.Position=UDim2.fromOffset(238,76)
        ui.pageTitle.TextTransparency=1
        m.play(entry.group,0.19,{GroupTransparency=0},"openHeaderIcon")
        m.play(entry.scale,0.27,{Scale=1},"openHeaderScale",0,Enum.EasingStyle.Back)
        m.play(entry.icon,0.27,{Rotation=0},"openHeaderRotation")
        m.play(ui.pageTitle,0.23,{Position=UDim2.fromOffset(232,76),TextTransparency=0},"openHeaderText",0.025)
    end
    function m.showNav()
        for i,key in ipairs({"Home","Parkour","Parkours","Exercicios","Combat","Volvers","Optimization","Others","Settings"}) do
            local entry=m.nav[key]
            if entry then
                local channel="openNav_"..key
                if ui.tweens[channel] then ui.tweens[channel]:Cancel() end
                entry.group.Position=UDim2.fromOffset(2,entry.y)
                entry.group.GroupTransparency=1
                m.play(entry.group,0.25,{Position=UDim2.fromOffset(10,entry.y),GroupTransparency=0},channel,0.045+(i-1)*0.065)
            end
        end
    end
    function m.ripple(b,input)
        if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
        local size=b.AbsoluteSize
        if size.X<=0 or size.Y<=0 then return end
        local x=math.clamp((input.Position.X-b.AbsolutePosition.X)/size.X,0,1)
        local y=math.clamp((input.Position.Y-b.AbsolutePosition.Y)/size.Y,0,1)
        local w,h=b.Size.X.Offset,b.Size.Y.Offset
        local d=2*math.sqrt((math.max(x,1-x)*w)^2+(math.max(y,1-y)*h)^2)
        local circle=Instance.new("Frame")
        circle.Name="ClickRipple"
        circle.BackgroundColor3=Color3.fromRGB(255,255,255)
        circle.BackgroundTransparency=0.74
        circle.AnchorPoint=Vector2.new(0.5,0.5)
        circle.Position=UDim2.fromScale(x,y)
        circle.Size=UDim2.fromOffset(2,2)
        circle.BorderSizePixel=0
        circle.Active=false
        circle.ZIndex=2
        Instance.new("UICorner",circle).CornerRadius=UDim.new(0.5,0)
        circle.Parent=b
        local tween=ui.tweenService:Create(circle,TweenInfo.new(ui.motion(0.39),Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(d,d),BackgroundTransparency=1})
        tween.Completed:Once(function() circle:Destroy() end)
        tween:Play()
    end
end
-- [JM-DOC] Sincroniza a aba ativa e a visibilidade dos componentes.
-- O estado de exibição dura apenas nesta execução. Os objetos de cena
-- continuam com o mesmo pai mesmo quando o grupo sai do Workspace.
ui.worldVisuals=Instance.new("Folder")
ui.worldVisuals.Name="JamersonVisuals"
ui.worldVisuals.Parent=workspace
gui.Destroying:Connect(function() ui.worldVisuals:Destroy() end)
local function refreshTabs()
    if ui.minimizing or ui.hidden then return end
    if ui.mainWindowDrag then ui.mainWindowDrag.stop() end
    if collapsed or activeTab~="Settings" then
        if ui.closeCourseDropdown then ui.closeCourseDropdown() end
        if ui.endSettingsInput then ui.endSettingsInput() end
    end
    if ui.preferences.rememberTab then ui.savePreference("lastTab",activeTab) end
    local pages={Home=ui.homePage,Parkour=parkourPage,Parkours=ui.parkourPage,Exercicios=exercisePage,Settings=ui.preferencesPage,Optimization=ui.optimizationPage,Combat=ui.CombatPage,Volvers=ui.volversPage,Others=ui.othersPage}
    local desired=not collapsed and pages[activeTab] or nil
    local reopening=not collapsed and not ui.openMotion.wasOpen
    local changed=desired~=nil and (ui.page~=desired or reopening)
    for _,page in pairs(pages) do
        if page~=desired then page.Visible=false end
    end
    if changed then
        ui.openMotion.showPage(desired,activeTab,reopening)
    elseif desired then desired.Visible=true end
    ui.page=desired
    ui.openMotion.wasOpen=not collapsed
    ui.sidebar.Visible=not collapsed
    ui.divider.Visible=not collapsed
    ui.headerLine.Visible=not collapsed
    ui.subtitle.Visible=not collapsed
    ui.pageTitle.Visible=not collapsed
    ui.footer.Visible=not collapsed
    ui.footer.Position=UDim2.fromOffset(198,activeTab=="Parkours" and 496 or 486)
    local tabInfo={{ui.homeTab,"Home"},{parkourTab,"Parkour"},{ui.parkoursTab,"Parkours"},{exerciseTab,"Exercicios"},{ui.CombatTab,"Combat"},{ui.volversTab,"Volvers"},{ui.optimizationTab,"Optimization"},{ui.othersTab,"Others"},{ui.settingsTab,"Settings"}}
    for _,entry in ipairs(tabInfo) do
        local selected=activeTab==entry[2]
        ui.tween(entry[1],0.18,{BackgroundColor3=selected and Color3.fromRGB(55,55,55) or Color3.fromRGB(18,18,18),BackgroundTransparency=selected and 0.28 or 1},entry[2])
        ui.tween(ui.art.navText[entry[2]],0.18,{TextColor3=selected and Color3.fromRGB(250,250,252) or muted},"navText_"..entry[2])
    end
    local y=ui.openMotion.nav[activeTab].y
    ui.tween(ui.indicator,0.2,{Position=UDim2.fromOffset(5,y+8)},"indicator")
    ui.pageTitle.Text=activeTab=="Home" and "Bem-vindo ao Jamerson's Menu!" or activeTab=="Parkour" and "TAS" or activeTab=="Parkours" and "Parkour" or activeTab=="Settings" and "Configurações" or activeTab=="Optimization" and "Otimização" or activeTab=="Combat" and "Combate" or activeTab=="Volvers" and "Volver's" or activeTab=="Others" and "Outros" or "Exercícios"
    if collapsed then
        for _,entry in pairs(ui.openMotion.header) do entry.group.Visible=false end
    else
        if changed then ui.openMotion.showHeader(activeTab) end
        if reopening then ui.openMotion.showNav() end
    end
    collapseButton.Text=collapsed and "+" or "–"
    collapseButton.Position=UDim2.fromOffset(collapsed and 258 or 682,15)
    ui.close.Position=UDim2.fromOffset(collapsed and 286 or 712,15)
    local pos=collapsed and UDim2.new(0.5,0,0,40) or ui.expandedPos or UDim2.fromScale(0.5,0.5)
    ui.tween(panel,0.26,{Size=UDim2.fromOffset(collapsed and 320 or ui.full.X,collapsed and 54 or ui.full.Y),Position=pos},"panel")
    panel.Visible=not collapsed
    if ui.miniSet then ui.miniSet(collapsed) end
end
-- [JM-DOC] Minimiza o painel e inicia a transição correspondente.
function ui.minimize()
    if ui.hidden or collapsed or ui.minimizing or closed then return end
    ui.flushPreferences()
    if ui.mainWindowDrag then ui.mainWindowDrag.stop() end
    ui.minimizing=true
    if ui.closeCourseDropdown then ui.closeCourseDropdown() end
    if ui.tweens.panel then ui.tweens.panel:Cancel() end
    local originalPosition=panel.Position
    ui.expandedPos=originalPosition
    local entries={}
    local function collect(obj)
        if obj:IsA("GuiObject") and not obj.Visible then return end
        local function add(prop)
            local base=obj[prop]
            if base<1 then entries[#entries+1]={obj=obj,prop=prop,base=base} end
        end
        if obj:IsA("CanvasGroup") then
            add("GroupTransparency")
            return
        end
        if obj:IsA("GuiObject") then add("BackgroundTransparency") end
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            add("TextTransparency")
            add("TextStrokeTransparency")
        elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
            add("ImageTransparency")
        elseif obj:IsA("UIStroke") then
            add("Transparency")
        elseif obj:IsA("UIGradient") then
            return
        end
        if obj:IsA("ScrollingFrame") then add("ScrollBarImageTransparency") end
        for _,child in ipairs(obj:GetChildren()) do collect(child) end
    end
    collect(panel)
    local started=os.clock()
    local fadeConnection
    fadeConnection=connect(RunService.RenderStepped,function()
        if closed or not panel.Parent then fadeConnection:Disconnect(); return end
        local t=math.clamp((os.clock()-started)/ui.motion(0.11),0,1)
        local alpha=t*t*(3-2*t)
        for _,entry in ipairs(entries) do
            if entry.obj.Parent then entry.obj[entry.prop]=entry.base+(1-entry.base)*alpha end
        end
        panel.Position=originalPosition+UDim2.fromOffset(0,-7*alpha)
        if t>=1 then
            fadeConnection:Disconnect()
            panel.Visible=false
            for _,entry in ipairs(entries) do
                if entry.obj.Parent then entry.obj[entry.prop]=entry.base end
            end
            panel.Position=originalPosition
            ui.minimizing=false
            collapsed=true
            refreshTabs()
        end
    end)
end
collapseButton=button("–",682,15,26,25,ui.minimize)
ui.close=button("×",712,15,26,25,ui.requestClose)
do
    for _,b in ipairs({collapseButton,ui.close}) do
        b.Font=Enum.Font.GothamBold
        b.TextSize=14
        b.BackgroundColor3=Color3.fromRGB(34,34,36)
        b.BackgroundTransparency=0.18
        b.AutoButtonColor=false
        local c=b:FindFirstChildOfClass("UICorner")
        if c then c.CornerRadius=UDim.new(0,8) end
        connect(b.MouseEnter,function() ui.tween(b,0.13,{BackgroundColor3=Color3.fromRGB(59,59,62)},"window_"..b.Text) end)
        connect(b.MouseLeave,function() ui.tween(b,0.13,{BackgroundColor3=Color3.fromRGB(34,34,36)},"window_"..b.Text) end)
    end
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-21] INTERFACE: MODO MINIMIZADO
-- [JM-DOC] Layout compacto, indicadores de sessão e transições visuais.
-- [JM-DOC] =============================================================
function ui.buildMinimized()
    local mini=Instance.new("Frame")
    mini.Name="JamersonMini"
    mini.AnchorPoint=Vector2.new(0.5,0)
    mini.Position=UDim2.new(0.5,0,0,18)
    mini.Size=UDim2.fromOffset(282,38)
    mini.BackgroundColor3=Color3.fromRGB(255,255,255)
    mini.BackgroundTransparency=0.12
    mini.BorderSizePixel=0
    mini.ClipsDescendants=true
    mini.Visible=false
    mini.Parent=gui
    local corner=Instance.new("UICorner",mini)
    corner.CornerRadius=UDim.new(0,19)
    local gradient=panelGradient:Clone()
    gradient.Parent=mini
    local stroke=outline:Clone()
    stroke.Parent=mini
    local edge=stroke:FindFirstChildOfClass("UIGradient")
    local borderTween
    if edge then
        borderTween=ui.tweenService:Create(edge,TweenInfo.new(9,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1,false),{Rotation=edge.Rotation+360})
        borderTween:Play()
    end
    local inputService=game:GetService("UserInputService")
    local compactX,compactY=0,18
    local press=nil
    local dragging=false
    local waitForExit=false
    local miniIntro=false
    local introGeneration=0
    local introTween
    local HOLD_TIME=0.18
    local DRAG_DISTANCE=5
    local scale=Instance.new("UIScale",mini)
    local function group(w,h)
        local g=Instance.new("Frame",mini)
        g.AnchorPoint=Vector2.new(0.5,0)
        g.Position=UDim2.new(0.5,0,0,0)
        g.Size=UDim2.fromOffset(w,h)
        g.BackgroundTransparency=1
        g.BorderSizePixel=0
        return g
    end
    local pref=ui.preferences
    local bright=Color3.fromRGB(246,246,249)
    local secondaryText=Color3.fromRGB(166,166,175)
    local widths={282,178,38,196,38}
    local preview
    local function style()
        if pref.miniStyle==5 and not inputService.KeyboardEnabled then return 3 end
        return pref.miniStyle
    end
    -- A prévia e o minimizado usam as mesmas dimensões e os mesmos elementos.
    local function createFace(parent)
        local face={root=parent,bars={}}
        face.logo=ui.surface(parent,9,5,28,28)
        face.logo.BackgroundTransparency=1
        ui.art.fitLogo(face.logo)
        face.title=label("Jamerson's Menu",46,2,195,18,13,bright,parent)
        face.title.Font=Enum.Font.GothamBold
        face.game=label("",46,19,195,15,11,secondaryText,parent)
        face.metrics=label("— fps   •   — ms",41,0,145,38,12,bright,parent)
        face.metrics.Font=Enum.Font.GothamBold
        face.metrics.TextXAlignment=Enum.TextXAlignment.Center
        for i=1,4 do
            face.bars[i]=ui.surface(parent,247+(i-1)*5,28-i*4,3,i*4,Color3.fromRGB(65,65,65),1)
        end
        return face
    end
    local function layoutFace(face,id)
        face.root.Size=UDim2.fromOffset(widths[id],38)
        face.logo.Position=id==3 and UDim2.fromOffset(0,0) or UDim2.fromOffset(9,5)
        face.logo.Size=id==3 and UDim2.fromOffset(38,38) or UDim2.fromOffset(28,28)
        face.title.Visible=id<=2
        face.title.Position=UDim2.fromOffset(46,id==2 and 10 or 2)
        face.title.Size=UDim2.fromOffset(id==2 and 128 or 195,18)
        face.game.Visible=id==1
        face.metrics.Visible=id==4
        for _,bar in ipairs(face.bars) do bar.Visible=id==1 end
    end
    local capsule=group(282,38)
    local face=createFace(capsule)
    local logo,capsuleGame,signalBars=face.logo,face.game,face.bars
    layoutFace(face,style())
    local card=group(356,206)
    card.Visible=false
    local avatarGroup=Instance.new("Frame",card)
    avatarGroup.Name="AvatarEntrance"
    avatarGroup.AnchorPoint=Vector2.new(0.5,0.5)
    avatarGroup.Position=UDim2.fromOffset(39,37)
    avatarGroup.Size=UDim2.fromOffset(46,46)
    avatarGroup.BackgroundTransparency=1
    avatarGroup.BorderSizePixel=0
    avatarGroup.ClipsDescendants=false
    local avatarScale=Instance.new("UIScale",avatarGroup)
    avatarScale.Scale=1
    local avatar=Instance.new("ImageLabel",avatarGroup)
    avatar.Position=UDim2.fromOffset(0,0)
    avatar.Size=UDim2.fromOffset(46,46)
    avatar.BackgroundColor3=Color3.fromRGB(33,33,33)
    avatar.BorderSizePixel=0
    avatar.Image=ui.avatar.Image
    Instance.new("UICorner",avatar).CornerRadius=UDim.new(0,11)
    local avatarStroke=Instance.new("UIStroke",avatar)
    avatarStroke.Color=Color3.fromRGB(255,255,255)
    avatarStroke.Thickness=1.3
    avatarStroke.Transparency=0.12
    connect(ui.avatar:GetPropertyChangedSignal("Image"),function() avatar.Image=ui.avatar.Image end)
    local online=ui.surface(avatarGroup,35,35,12,12,Color3.fromRGB(105,196,126),6)
    local onlineOutline=Instance.new("UIStroke",online)
    onlineOutline.Color=Color3.fromRGB(25,25,25)
    onlineOutline.Thickness=1.5
    online.ZIndex=8
    local displayName=label(player.DisplayName,72,14,164,23,15,bright,card)
    displayName.Font=Enum.Font.GothamBold
    label("@"..player.Name,72,37,164,16,11,secondaryText,card)
    local session=label("0m 00s",236,14,104,23,15,bright,card)
    session.Font=Enum.Font.GothamBold
    session.TextXAlignment=Enum.TextXAlignment.Right
    local sessionHint=label("TEMPO DE SESSÃO",226,37,114,16,10,secondaryText,card)
    sessionHint.TextXAlignment=Enum.TextXAlignment.Right
    ui.surface(card,16,71,324,1,Color3.fromRGB(58,58,58))
    local fpsLabel=label("— fps",16,80,96,29,22,bright,card)
    fpsLabel.Font=Enum.Font.GothamBold
    fpsLabel.RichText=true
    local fpsHint=label("FRAME RATE",102,85,68,19,10,secondaryText,card)
    fpsHint.TextXAlignment=Enum.TextXAlignment.Right
    local pingLabel=label("— ms",186,80,108,29,22,bright,card)
    pingLabel.Font=Enum.Font.GothamBold
    pingLabel.RichText=true
    local pingHint=label("PING",295,85,45,19,10,secondaryText,card)
    pingHint.TextXAlignment=Enum.TextXAlignment.Right
    local function bar(x)
        local track=ui.surface(card,x,116,154,5,Color3.fromRGB(56,56,56),3)
        local fill=Instance.new("Frame",track)
        fill.Size=UDim2.fromScale(0,1)
        fill.BackgroundColor3=Color3.fromRGB(112,198,132)
        fill.BorderSizePixel=0
        Instance.new("UICorner",fill).CornerRadius=UDim.new(0,3)
        return fill
    end
    local fpsBar,pingBar=bar(16),bar(186)
    local chipsGroup=Instance.new("Frame",card)
    chipsGroup.Name="InfoEntrance"
    chipsGroup.AnchorPoint=Vector2.new(0,0.5)
    chipsGroup.Position=UDim2.fromOffset(16,150)
    chipsGroup.Size=UDim2.fromOffset(324,28)
    chipsGroup.BackgroundTransparency=1
    chipsGroup.BorderSizePixel=0
    chipsGroup.ClipsDescendants=false
    local chipsScale=Instance.new("UIScale",chipsGroup)
    chipsScale.Scale=1
    local playersCard=ui.surface(chipsGroup,0,0,136,28,Color3.fromRGB(38,38,38),8)
    playersCard.BackgroundTransparency=0.18
    local usersIcon=Instance.new("Frame",playersCard)
    usersIcon.Position=UDim2.fromOffset(8,7)
    usersIcon.Size=UDim2.fromOffset(14,14)
    usersIcon.BackgroundTransparency=1
    ui.art.draw(usersIcon,"0000000000000000000000000000000000000000000019ffe800000000000001cfffff80488200000008fe529ffaffff6000000bf8000dffd56ee000000bf8000dff8009f4000008fe529fffa01df2000001cfffff8cfdefa000000019ffe801afe81000000024444400022000000018efffffd60efc700001effcbbbeff88fff90008fe4000018ff216ef601ef60000000bf9006ff04fd000000005fb000ff04fb000000004fb000ff02ea000000002ea000cc00000000000000000000000000000000000000000",20,false,3)
    local playersLabel=label("Jogadores  —",26,0,106,28,11,bright,playersCard)
    playersLabel.RichText=true
    local gameCard=ui.surface(chipsGroup,144,0,180,28,Color3.fromRGB(38,38,38),8)
    gameCard.BackgroundTransparency=0.18
    local gridIcon=Instance.new("Frame",gameCard)
    gridIcon.Position=UDim2.fromOffset(8,7)
    gridIcon.Size=UDim2.fromOffset(14,14)
    gridIcon.BackgroundTransparency=1
    ui.art.draw(gridIcon,"000000000000000000000004444420024444400000cfffffe44efffffc0004febbbcf99fcbbbef4004fb0004fbbf4000bf4004fb0004fbbf4000bf4004fb0004fbbf4000bf4004fc4447fbbf7444cf4002effffff77ffffffe200049bbbb7007bbbb94000049bbbb7007bbbb940002effffff77ffffffe2004fc4447fbbf7444cf4004fb0004fbbf4000bf4004fb0004fbbf4000bf4004fb0004fbbf4000bf4004febbbcf99fcbbbef4000cfffffe44efffffc000004444420024444400000000000000000000000",20,false,3)
    local gameLabel=label("Jogo: ...",26,0,148,28,11,bright,gameCard)
    gameLabel.RichText=true
    local activeLabel=label("●  Nenhuma atividade",16,172,324,20,12,secondaryText,card)
    local hit=Instance.new("TextButton",mini)
    hit.Name="OpenMenu"
    hit.Size=UDim2.fromScale(1,1)
    hit.BackgroundTransparency=1
    hit.Text=""
    hit.AutoButtonColor=false
    hit.Modal=false
    hit.ZIndex=50
    local hovering=false
    local fps=0
    local frameCount,frameTime=0,0
    local nextUpdate=0
    local nextSession=0
    local lastFpsColor,lastPingColor
    local anim={value=0,from=0,target=0,started=0,duration=0.55}
    local leaveAt=nil
    local cardOpacity=0
    local introFactor=0
    local numbers={}
    local signalLevel=-1
    local statsService=game:GetService("Stats")
    local gameName=game.Name
    if gameName=="" or gameName=="Game" or gameName=="Place" then gameName="Mapa "..tostring(game.PlaceId) end
    local function setGameName(name)
        gameName=name
        capsuleGame.Text=name
        if preview then preview.game.Text=name end
        local escaped=name:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")
        gameLabel.Text='<font color="#A6A6AF">Jogo: </font><b>'..escaped..'</b>'
    end
    setGameName(gameName)
    task.spawn(function()
        local ok,info=pcall(function()
            return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId,Enum.InfoType.Asset)
        end)
        if not closed and mini.Parent and ok and type(info)=="table" and type(info.Name)=="string" and info.Name~="" then
            setGameName(info.Name)
        end
    end)
    local function previewActive()
        return preview and not collapsed and activeTab=="Settings" and preview.page.Visible
    end
    local function fadeEntries(parent,minY,maxY)
        local entries={}
        local function visit(obj)
            if obj:IsA("CanvasGroup") then
                table.insert(entries,{object=obj,property="GroupTransparency",base=obj.GroupTransparency})
                return
            end
            if obj:IsA("GuiObject") and obj.BackgroundTransparency<1 then
                table.insert(entries,{object=obj,property="BackgroundTransparency",base=obj.BackgroundTransparency})
            end
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                table.insert(entries,{object=obj,property="TextTransparency",base=obj.TextTransparency})
                if obj.TextStrokeTransparency<1 then
                    table.insert(entries,{object=obj,property="TextStrokeTransparency",base=obj.TextStrokeTransparency})
                end
            elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                table.insert(entries,{object=obj,property="ImageTransparency",base=obj.ImageTransparency})
            elseif obj:IsA("UIStroke") then
                table.insert(entries,{object=obj,property="Transparency",base=obj.Transparency})
            end
            for _,child in ipairs(obj:GetChildren()) do visit(child) end
        end
        for _,child in ipairs(parent:GetChildren()) do
            if not minY or (child:IsA("GuiObject") and child.Position.Y.Offset>=minY and child.Position.Y.Offset<maxY) then visit(child) end
        end
        return entries
    end
    local capsuleFade=fadeEntries(capsule)
    local headerFade=fadeEntries(card,0,80)
    local metricsFade=fadeEntries(card,80,136)
    local chipsFade=fadeEntries(card,136,172)
    local footerFade=fadeEntries(card,172,math.huge)
    local rings={}
    for i=1,2 do
        local ring=Instance.new("Frame",avatarGroup)
        ring.AnchorPoint=Vector2.new(0.5,0.5)
        ring.Position=UDim2.fromOffset(41,41)
        ring.Size=UDim2.fromOffset(12,12)
        ring.BackgroundColor3=Color3.fromRGB(105,196,126)
        ring.BackgroundTransparency=1
        ring.BorderSizePixel=0
        ring.ZIndex=6
        Instance.new("UICorner",ring).CornerRadius=UDim.new(1,0)
        local line=Instance.new("UIStroke",ring)
        line.Color=Color3.fromRGB(105,196,126)
        line.Thickness=0.9
        line.Transparency=1
        rings[i]={frame=ring,line=line}
    end
    local function drawPulse(t)
        for i,item in ipairs(rings) do
            local phase=(t/1.65+(i-1)*0.5)%1
            local d=12+14*phase
            local opacity=(1-phase)^1.6*cardOpacity
            item.frame.Size=UDim2.fromOffset(d,d)
            item.frame.BackgroundTransparency=1-0.16*opacity
            item.line.Transparency=1-0.36*opacity
        end
    end
    local sheen=Instance.new("Frame",card)
    sheen.Name="SoftReflection"
    sheen.Size=UDim2.fromScale(1,1)
    sheen.BackgroundColor3=Color3.new(1,1,1)
    sheen.BackgroundTransparency=1
    sheen.BorderSizePixel=0
    sheen.Active=false
    sheen.ZIndex=3
    Instance.new("UICorner",sheen).CornerRadius=UDim.new(0,17)
    local sheenGradient=Instance.new("UIGradient",sheen)
    sheenGradient.Rotation=24
    sheenGradient.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.37,1),NumberSequenceKeypoint.new(0.50,0.20),NumberSequenceKeypoint.new(0.63,1),NumberSequenceKeypoint.new(1,1)})
    local function drawSheen(t)
        local cycle=t%5.4
        local progress=math.clamp(cycle/2.3,0,1)
        sheenGradient.Offset=Vector2.new(-1.25+2.5*progress,0)
        sheen.BackgroundTransparency=1-0.075*cardOpacity
    end
    local function fade(entries,opacity)
        if entries.lastOpacity==opacity then return end
        entries.lastOpacity=opacity
        for _,entry in ipairs(entries) do
            entry.object[entry.property]=1-(1-entry.base)*opacity
        end
    end
    function ui.makeMiniPreview(stage)
        local bg=ui.surface(stage,0,0,282,38,Color3.fromRGB(255,255,255),19)
        bg.Name="MiniPreview"
        bg.AnchorPoint=Vector2.new(0.5,0.5)
        bg.Position=UDim2.fromScale(0.5,0.5)
        panelGradient:Clone().Parent=bg
        preview=createFace(bg)
        preview.stroke=outline:Clone()
        preview.stroke.Parent=bg
        preview.logoFade=fadeEntries(preview.logo)
        preview.scale=Instance.new("UIScale",bg)
        preview.note=label("",12,0,440,68,13,bright,stage)
        preview.note.TextXAlignment=Enum.TextXAlignment.Center
        preview.note.Font=Enum.Font.GothamBold
        preview.page=stage.Parent
    end
    function ui.refreshMiniPreview()
        if not preview then return end
        local id=style()
        layoutFace(preview,id)
        preview.scale.Scale=pref.miniSize/100
        preview.root.BackgroundTransparency=id==3 and 1 or pref.miniAlpha/100
        preview.stroke.Enabled=id~=3
        fade(preview.logoFade,id==3 and 1-pref.miniAlpha/100 or 1)
        preview.game.Text=gameName
        preview.root.Visible=id~=5
        preview.note.Visible=id==5
        preview.note.Text="Invisível   •   Reabrir com "..pref.menuKey
        preview.metrics.Text=face.metrics.Text
        for i,bar in ipairs(preview.bars) do bar.BackgroundColor3=signalBars[i].BackgroundColor3 end
    end
    local function setText(obj,value)
        if obj.Text~=value then obj.Text=value end
    end
    local function ease(t)
        t=math.clamp(t,0,1)
        return t*t*(3-2*t)
    end
    local function numberValue(key)
        local n=numbers[key]
        if not n or n.target==nil then return nil end
        local t=math.clamp((os.clock()-n.started)/n.duration,0,1)
        return n.from+(n.target-n.from)*ease(t)
    end
    local function numberOffset(n)
        if not n then return 0 end
        local t=math.clamp((os.clock()-n.started)/n.duration,0,1)
        return math.clamp((n.offsetFrom or 0)*(1-t)^2+(n.impulse or 0)*math.sin(t*math.pi),-3,3)
    end
    local function targetNumber(key,value,instant)
        if value==nil then numbers[key]=nil; return end
        value=math.floor(value+0.5)
        local old=numbers[key]
        if old and old.target==value and not instant then return end
        local current=instant and value or numberValue(key) or value
        local delta=value-current
        local change=old and value-old.target or 0
        local magnitude=math.abs(change)
        local duration=key=="players" and 0.26 or math.clamp(0.26+math.abs(delta)*0.003,0.26,0.46)
        local impulse=0
        if not instant and change~=0 and key~="players" then
            local sensitivity=key=="fps" and 0.14 or 0.045
            impulse=-(change>0 and 1 or -1)*math.min(2.6,0.12+magnitude*sensitivity)
        end
        numbers[key]={from=current,target=value,started=os.clock(),duration=duration,offsetFrom=instant and 0 or numberOffset(old),impulse=impulse}
    end
    local function metricMotion(key,obj,x)
        obj.Position=UDim2.fromOffset(x,80+numberOffset(numbers[key]))
    end
    local function drawNumbers()
        local f,p,players=numberValue("fps"),numberValue("ping"),numberValue("players")
        metricMotion("fps",fpsLabel,16)
        metricMotion("ping",pingLabel,186)
        local function metric(value,unit)
            local number=value and tostring(math.floor(value*introFactor+0.5)) or "—"
            return number..' <font size="12" color="#A6A6AF">'..unit..'</font>'
        end
        setText(fpsLabel,metric(f,"fps"))
        setText(pingLabel,metric(p,"ms"))
        local count=players and string.format("%d/%d",math.floor(players+0.5),Players.MaxPlayers) or "—"
        setText(playersLabel,'<font color="#A6A6AF">Jogadores  </font><b>'..count..'</b>')
        if f then fpsBar.Size=UDim2.fromScale(math.clamp(f/60,0,1)*introFactor,1) else fpsBar.Size=UDim2.fromScale(0,1) end
        if p then pingBar.Size=UDim2.fromScale(math.clamp(1-p/350,0.04,1)*introFactor,1) else pingBar.Size=UDim2.fromScale(0,1) end
    end
    local function signal(ping,instant)
        local level=not ping and 0 or ping<=60 and 4 or ping<=110 and 3 or ping<=180 and 2 or 1
        if signalLevel==level and not instant then return end
        signalLevel=level
        for i,bar in ipairs(signalBars) do
            local color=i<=level and Color3.fromRGB(186,186,186) or Color3.fromRGB(65,65,65)
            if instant then
                if ui.tweens["miniSignal"..i] then ui.tweens["miniSignal"..i]:Cancel() end
                bar.BackgroundColor3=color
            else
                ui.tween(bar,0.22,{BackgroundColor3=color},"miniSignal"..i)
            end
        end
    end
    local function updateSession()
        local seconds=math.max(0,math.floor(os.clock()-ui.sessionStarted))
        if seconds>=3600 then setText(session,string.format("%dh %02dm",math.floor(seconds/3600),math.floor(seconds/60)%60))
        else setText(session,string.format("%dm %02ds",math.floor(seconds/60),seconds%60)) end
        local activity
        if exporting then activity="Salvando TAS"
        elseif ui.tasResume or mode=="countdown" then activity="Preparando TAS"
        elseif mode=="record" or mode=="step" then activity="Gravando TAS"
        elseif ui.ghostActive then activity="Fantasma em reprodução"
        elseif mode=="paused" then activity="TAS pausado"
        elseif mode=="align" then activity="Voltando ao início"
        elseif mode=="replay" then activity=ui.courseRunning or "Reproduzindo TAS"
        elseif ui.hasDraft() then activity="TAS ainda não salvo"
        elseif ui.freecamActive then activity="Câmera livre"
        elseif ui.qteState or ui.qteAutoActivate then activity="Exercícios ativos"
        elseif ui.autoSelectionEnabled and ui.tasPanelOpen() then activity="Auto Seleção pausada • TAS"
        elseif ui.autoSelectionEnabled and ui.autoTimerEnabled then activity="Auto Seleção e Timer ativos"
        elseif ui.autoSelectionEnabled then activity="Auto Seleção ativa"
        elseif ui.autoTimerEnabled then activity="Auto Timer ativo"
        else activity="Nenhuma atividade" end
        setText(activeLabel,"●  "..activity)
    end
    local function updateMini(instant)
        local showPreview=previewActive()
        if not mini.Visible and not showPreview then return end
        if style()~=1 and style()~=4 and not pref.miniHover then return end
        local ping
        local ok,value=pcall(function()
            return statsService.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if ok and type(value)=="number" and value==value and value>=0 and value<math.huge then ping=value end
        if style()==4 then
            local text=(fps>0 and fps.." fps" or "— fps").."   •   "..(ping and math.floor(ping+0.5).." ms" or "— ms")
            setText(face.metrics,text)
            if showPreview then setText(preview.metrics,text) end
        elseif style()==1 then
            signal(ping,instant or showPreview)
            if showPreview then
                for i,bar in ipairs(preview.bars) do bar.BackgroundColor3=signalBars[i].BackgroundColor3 end
            end
        end
        if not mini.Visible or not pref.miniHover then return end
        targetNumber("fps",fps>0 and fps or nil,instant)
        targetNumber("ping",ping,instant)
        targetNumber("players",#Players:GetPlayers(),instant)
        local fColor=fps>=50 and Color3.fromRGB(112,198,132) or fps>=25 and Color3.fromRGB(216,174,98) or Color3.fromRGB(205,99,99)
        local pColor=ping and (ping<=80 and Color3.fromRGB(112,198,132) or ping<=150 and Color3.fromRGB(216,174,98) or Color3.fromRGB(205,99,99)) or Color3.fromRGB(94,94,94)
        if instant or lastFpsColor~=fColor then
            lastFpsColor=fColor
            if instant then
                if ui.tweens["miniFpsColor"] then ui.tweens["miniFpsColor"]:Cancel() end
                fpsBar.BackgroundColor3=fColor
            else
                ui.tween(fpsBar,0.18,{BackgroundColor3=fColor},"miniFpsColor")
            end
        end
        if instant or lastPingColor~=pColor then
            lastPingColor=pColor
            if instant then
                if ui.tweens["miniPingColor"] then ui.tweens["miniPingColor"]:Cancel() end
                pingBar.BackgroundColor3=pColor
            else
                ui.tween(pingBar,0.18,{BackgroundColor3=pColor},"miniPingColor")
            end
        end
        if card.Visible then drawNumbers() end
    end
    local function placeMini(w,h)
        local viewport=gui.AbsoluteSize
        local width,height=w*scale.Scale,h*scale.Scale
        local maxX=math.max(0,(viewport.X-width)/2-3)
        local x=math.clamp(compactX,-maxX,maxX)
        local y=math.clamp(compactY,0,math.max(0,viewport.Y-height-3))
        mini.Position=UDim2.new(0.5,x,0,y)
    end
    local function dragBorder(active)
        if active then
            if borderTween then borderTween:Pause() end
            if edge then edge.Enabled=false end
            stroke.Color=Color3.new(1,1,1)
            stroke.Transparency=0
        else
            if edge then edge.Enabled=true end
            stroke.Color=outline.Color
            stroke.Transparency=outline.Transparency
            if borderTween then borderTween:Play() end
        end
    end
    local function drawMorph(p)
        local function softExpand(t)
            t=math.clamp(t,0,1)
            return 1-(1-t)^2*(1+t)
        end
        local widthExpansion=softExpand(p/0.36)
        local heightExpansion=softExpand(p/0.46)
        local compactOpacity=1-ease(p/0.20)
        local base=widths[style()]
        local w,h=base+(356-base)*widthExpansion,38+168*heightExpansion
        mini.Size=UDim2.fromOffset(w,h)
        placeMini(w,h)
        local iconOnly=style()==3
        local alpha=math.max(0,pref.miniAlpha/100-0.085*heightExpansion)
        mini.BackgroundTransparency=iconOnly and 1-(1-alpha)*(1-compactOpacity) or alpha
        stroke.Enabled=not iconOnly or compactOpacity<=0.001
        corner.CornerRadius=UDim.new(0,19-2*heightExpansion)
        local contentDrop=softExpand((p-0.22)/0.42)
        card.Position=UDim2.new(0.5,0,0,-5*(1-contentDrop))
        cardOpacity=ease((p-0.22)/0.28)
        local metricsOpacity=ease((p-0.36)/0.26)
        local avatarEntrance=math.clamp((p-0.22)/0.32,0,1)
        local chipsEntrance=math.clamp((p-0.67)/0.32,0,1)
        local chipsOpacity=ease((p-0.67)/0.28)
        avatarScale.Scale=0.68+0.32*softExpand(avatarEntrance)
        chipsScale.Scale=0.57+0.43*softExpand(chipsEntrance)
        local footerOpacity=ease((p-0.60)/0.34)
        introFactor=math.clamp((p-0.32)/0.68,0,1)
        capsule.Visible=compactOpacity>0.001
        logo.Visible=compactOpacity>0.001
        card.Visible=p>0.22
        fade(capsuleFade,compactOpacity*(iconOnly and 1-pref.miniAlpha/100 or 1))
        fade(headerFade,cardOpacity)
        fade(metricsFade,metricsOpacity)
        fade(chipsFade,chipsOpacity)
        fade(footerFade,footerOpacity)
    end
    local function hover(value,instant)
        if not instant and hovering==value then return end
        hovering=value
        anim.from=anim.value
        anim.target=value and 1 or 0
        anim.duration=ui.motion(math.max(0.06,(value and 0.55 or 0.30)*math.abs(anim.target-anim.from)))
        anim.started=os.clock()
        if instant then
            anim.value=anim.target
            anim.from=anim.target
            drawMorph(anim.value)
        end
    end
    local function savePosition()
        local v=gui.AbsoluteSize
        if not pref.saveMini or v.X<=0 or v.Y<=0 then return end
        ui.savePreference("miniX",10000*(0.5+compactX/v.X))
        ui.savePreference("miniY",10000*compactY/v.Y)
    end
    function ui.miniPosition(reset)
        if reset then
            compactX,compactY=0,18
            ui.savePreference("miniX",5000)
            ui.savePreference("miniY",-1)
        elseif pref.saveMini then
            savePosition()
        end
    end
    function ui.fitMini()
        local v=gui.AbsoluteSize
        if not dragging and pref.saveMini and pref.miniY>=0 and v.X>0 and v.Y>0 then
            compactX=(pref.miniX/10000-0.5)*v.X
            compactY=pref.miniY/10000*v.Y
        end
        layoutFace(face,style())
        local desired=(ui.screenScale or 1)*pref.miniSize/100
        local width=pref.miniHover and 356 or widths[style()]
        local height=pref.miniHover and 206 or 38
        if v.X>0 and v.Y>0 then desired=math.min(desired,(v.X-6)/width,(v.Y-6)/height) end
        scale.Scale=math.max(0.1,desired)
        if not miniIntro then drawMorph(anim.value) end
    end
    local enterAt
    local function requestHover()
        if not pref.miniHover or waitForExit or press or miniIntro or not collapsed or not mini.Visible then return end
        if pref.hoverDelay==0 then hover(true,false)
        else enterAt=os.clock()+pref.hoverDelay/1000 end
    end
    ui.fitMini()
    ui.miniSet=function(value)
        value=value and not ui.hidden and style()~=5
        if mini.Visible==value and not miniIntro then return end
        introGeneration=introGeneration+1
        local generation=introGeneration
        if introTween then introTween:Cancel(); introTween=nil end
        miniIntro=false
        enterAt=nil
        leaveAt=nil
        press=nil
        dragging=false
        waitForExit=false
        dragBorder(false)
        if value then ui.fitMini() end
        hover(false,true)
        mini.Visible=value
        if borderTween and not value then borderTween:Pause() end
        if value then
            miniIntro=true
            local destination=mini.Position
            mini.Position=UDim2.new(destination.X.Scale,destination.X.Offset,0,-38*scale.Scale-6)
            hit.Active=false
            nextUpdate=os.clock()+0.40
            nextSession=os.clock()+0.5
            updateMini(true)
            if pref.miniHover then updateSession() end
            local overshoot=math.min(9,math.max(0,gui.AbsoluteSize.Y-destination.Y.Offset-38*scale.Scale-3))
            local beyond=destination+UDim2.fromOffset(0,overshoot)
            local function finishIntro()
                if closed or generation~=introGeneration then return end
                miniIntro=false
                placeMini(widths[style()],38)
                introTween=nil
                hit.Active=true
                local mouse=inputService:GetMouseLocation()
                if not gui.IgnoreGuiInset then
                    local inset=game:GetService("GuiService"):GetGuiInset()
                    mouse=mouse-inset
                end
                local pos,size=hit.AbsolutePosition,hit.AbsoluteSize
                if mouse.X>=pos.X and mouse.X<=pos.X+size.X and mouse.Y>=pos.Y and mouse.Y<=pos.Y+size.Y then
                    requestHover()
                end
            end
            introTween=ui.tweenService:Create(mini,TweenInfo.new(ui.motion(0.21),Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Position=beyond})
            introTween.Completed:Once(function(state)
                if state~=Enum.PlaybackState.Completed or closed or generation~=introGeneration then return end
                if overshoot<=0.01 then finishIntro(); return end
                introTween=ui.tweenService:Create(mini,TweenInfo.new(ui.motion(0.12),Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Position=destination})
                introTween.Completed:Once(function(result)
                    if result==Enum.PlaybackState.Completed then finishIntro() end
                end)
                introTween:Play()
            end)
            introTween:Play()
        else
            hit.Active=true
        end
    end
    connect(inputService:GetPropertyChangedSignal("KeyboardEnabled"),function()
        ui.fitMini()
        if collapsed then ui.miniSet(true) end
        if ui.refreshSettings then ui.refreshSettings() end
    end)
    local function point(input)
        return Vector2.new(input.Position.X,input.Position.Y)
    end
    local function beginDrag()
        if not press or dragging or pref.lockMini then return end
        dragging=true
        leaveAt=nil
        dragBorder(true)
        compactX=mini.Position.X.Offset
        compactY=mini.Position.Y.Offset
        hover(false,false)
        press.dragOrigin=press.latest
        press.x=compactX
        press.y=compactY
    end
    local function moveDrag(pos)
        if not press or not dragging then return end
        local d=pos-press.dragOrigin
        local viewport=gui.AbsoluteSize
        local maxX=math.max(0,(viewport.X-widths[style()]*scale.Scale)/2-3)
        compactX=math.clamp(press.x+d.X,-maxX,maxX)
        compactY=math.clamp(press.y+d.Y,0,math.max(0,viewport.Y-38*scale.Scale-3))
        placeMini(mini.Size.X.Offset,mini.Size.Y.Offset)
    end
    connect(hit.MouseEnter,function()
        leaveAt=nil
        requestHover()
    end)
    connect(hit.MouseLeave,function()
        enterAt=nil
        waitForExit=false
        if collapsed and mini.Visible and not miniIntro and not press then leaveAt=os.clock()+0.075 end
    end)
    connect(hit.InputBegan,function(input)
        local touch=input.UserInputType==Enum.UserInputType.Touch
        if not touch and input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
        if not collapsed or not mini.Visible or miniIntro or press then return end
        enterAt=nil
        local pos=point(input)
        press={started=os.clock(),origin=pos,latest=pos,touch=touch and input or nil}
        leaveAt=nil
    end)
    connect(inputService.InputChanged,function(input)
        if not press or (press.touch and press.touch~=input) or (not press.touch and input.UserInputType~=Enum.UserInputType.MouseMovement) then return end
        local pos=point(input)
        press.latest=pos
        if pref.lockMini then
            if (pos-press.origin).Magnitude>=DRAG_DISTANCE then press.moved=true end
            return
        end
        if not dragging and (pos-press.origin).Magnitude>=DRAG_DISTANCE then
            beginDrag()
        end
        moveDrag(pos)
    end)
    connect(inputService.InputEnded,function(input)
        if not press or (press.touch and press.touch~=input) or (not press.touch and input.UserInputType~=Enum.UserInputType.MouseButton1) then return end
        if press.moved then
            press=nil
            hover(false,false)
            return
        end
        local held=dragging or (not pref.lockMini and os.clock()-press.started>=HOLD_TIME)
        if held and not dragging then beginDrag() end
        press=nil
        if held then
            savePosition()
            dragging=false
            waitForExit=true
            leaveAt=nil
            dragBorder(false)
            hover(false,false)
        elseif collapsed and mini.Visible then
            collapsed=false
            refreshTabs()
        end
    end)
    connect(inputService.WindowFocusReleased,function()
        enterAt=nil
        if not press then return end
        if dragging then savePosition() end
        press=nil
        dragging=false
        waitForExit=false
        leaveAt=nil
        dragBorder(false)
        hover(false,false)
    end)
    connect(RunService.RenderStepped,function(dt)
        frameCount=frameCount+1
        frameTime=frameTime+dt
        if frameTime>=0.50 then
            fps=math.floor(frameCount/frameTime+0.5)
            frameCount,frameTime=0,0
        end
        local t=os.clock()
        if not collapsed or not mini.Visible then
            if previewActive() and t>=nextUpdate then
                nextUpdate=t+0.40
                updateMini(true)
            end
            return
        end
        if enterAt and t>=enterAt then
            enterAt=nil
            if pref.miniHover and not press and not waitForExit then hover(true,false) end
        end
        if press and not pref.lockMini and not dragging and t-press.started>=HOLD_TIME then beginDrag() end
        if leaveAt and t>=leaveAt and not press then
            leaveAt=nil
            hover(false,false)
        end
        if t>=nextUpdate then
            nextUpdate=t+0.40
            updateMini(false)
        end
        if pref.miniHover and t>=nextSession then
            nextSession=t+0.5
            updateSession()
        end
        if anim.value~=anim.target then
            local k=math.clamp((t-anim.started)/anim.duration,0,1)
            anim.value=anim.from+(anim.target-anim.from)*k
            if k>=1 then anim.value=anim.target end
            drawMorph(anim.value)
        end
        if card.Visible then
            drawNumbers()
            drawPulse(t)
            drawSheen(t)
        end
    end)
    gui.Destroying:Connect(function()
        introGeneration=introGeneration+1
        if introTween then introTween:Cancel() end
        if borderTween then borderTween:Cancel() end
    end)
end
ui.buildMinimized()
-- [JM-DOC] [JM-21B] CONFIGURAÇÕES DA INTERFACE
-- Controles independentes do conteúdo dos vínculos de TAS.
function ui.mountInterfaceSettings()
    local page=ui.preferencesPage
    local pref=ui.preferences
    local input=game:GetService("UserInputService")
    local guiService=game:GetService("GuiService")
    local names={"Geral","Minimizado","Avisos","Vínculos TAS"}
    local tabs,panes,drawers={},{},{}
    local dark=Color3.fromRGB(36,36,40)
    local soft=Color3.fromRGB(51,51,56)
    local white=Color3.fromRGB(235,235,239)
    local ink=Color3.fromRGB(20,20,23)
    local selected=pref.rememberTab and pref.settingsSection or 1
    local drag,capture,resetUntil
    local function draw(fn)
        drawers[#drawers+1]=fn
    end
    local function paint()
        for _,fn in ipairs(drawers) do fn() end
        if selected==2 then ui.refreshMiniPreview() end
    end
    ui.refreshSettings=paint
    local function finishDrag()
        if not drag then return end
        local key=drag.key
        drag=nil
        if key=="menuScale" then ui.fit() end
    end
    function ui.endSettingsInput()
        finishDrag()
        capture=nil
        resetUntil=nil
        paint()
    end
    local function change(key,value)
        if pref[key]==value then return end
        ui.savePreference(key,value)
        if key=="menuAlpha" then panel.BackgroundTransparency=pref.menuAlpha/100
        elseif key=="menuScale" and not drag then ui.fit()
        elseif key=="rememberTab" then
            ui.savePreference("lastTab",value and activeTab or "Home")
            ui.savePreference("settingsSection",value and selected or 1)
        elseif key=="saveMini" then
            if value then ui.miniPosition(false)
            else
                ui.savePreference("miniX",5000)
                ui.savePreference("miniY",-1)
            end
        elseif key=="toastCorner" or key=="toastAlpha" then ui.refreshToast() end
        paint()
    end
    local function selectPane(id)
        if ui.closeCourseDropdown then ui.closeCourseDropdown() end
        ui.endSettingsInput()
        selected=id
        if pref.rememberTab then ui.savePreference("settingsSection",id) end
        for i,tab in ipairs(tabs) do
            local active=i==id
            panes[i].Visible=active
            tab.BackgroundTransparency=active and 0 or 1
            tab.TextColor3=active and white or muted
            tab.Font=active and Enum.Font.GothamBold or Enum.Font.GothamMedium
        end
        paint()
    end
    local nav=ui.surface(page,0,0,464,31,nil,9,true)
    for i,title in ipairs(names) do
        local tab=button(title,4+(i-1)*115,3,111,25,function() selectPane(i) end,false,nav)
        tab.Name="SettingsTab"..i
        tab.BackgroundColor3=soft
        tabs[i]=tab
        if i==4 then panes[i]=ui.settingsPage
        else
            local body=ui.surface(page,0,38,464,264)
            body.Name="SettingsBody"..i
            body.BackgroundTransparency=1
            body.Visible=false
            panes[i]=body
        end
    end
    local function card(parent,y,h)
        return ui.surface(parent,0,y,464,h,nil,10,true)
    end
    local function line(parent,y)
        ui.surface(parent,14,y,436,1,Color3.fromRGB(48,48,52))
    end
    local function caption(parent,title,x,y,w)
        local l=label(title,x,y,w,24,12,white,parent)
        l.Font=Enum.Font.GothamMedium
        return l
    end
    local function switch(parent,key,title,x,y,w,available)
        local b=button("",x,y,w,29,function()
            if available and not available() then return end
            change(key,not pref[key])
        end,false,parent)
        b.Name="Setting_"..key
        b.BackgroundTransparency=1
        b.AutoButtonColor=false
        local titleLabel=caption(b,title,0,2,w-48)
        local track=ui.surface(b,w-42,3,42,23,dark,12)
        local knob=ui.surface(track,3,3,17,17,white,9)
        draw(function()
            local enabled=not available or available()
            local on=pref[key]
            b.Active=enabled
            titleLabel.TextColor3=enabled and white or muted
            track.BackgroundColor3=on and (enabled and white or muted) or dark
            knob.BackgroundColor3=on and ink or (enabled and white or muted)
            knob.Position=UDim2.fromOffset(on and 22 or 3,3)
        end)
    end
    local function slide(pos)
        if not drag then return end
        local fraction=math.clamp((pos.X-drag.track.AbsolutePosition.X)/math.max(1,drag.track.AbsoluteSize.X),0,1)
        local v=drag.lo+math.floor((drag.hi-drag.lo)*fraction/drag.step+0.5)*drag.step
        change(drag.key,math.clamp(v,drag.lo,drag.hi))
    end
    local function slider(parent,key,title,y,lo,hi,step,unit,column,available)
        local x=column==2 and 244 or 14
        local width=column and 206 or 436
        local name=caption(parent,title,x,y,width-(column and 55 or 260))
        local value=label("",x+width-56,y,56,24,11,white,parent)
        value.TextXAlignment=Enum.TextXAlignment.Right
        value.Font=Enum.Font.GothamBold
        local hit=button("",column and x or 190,column and y+21 or y,column and width or 198,24,function() end,false,parent)
        hit.Name="Setting_"..key
        hit.AutoButtonColor=false
        hit.BackgroundTransparency=1
        local track=ui.surface(hit,6,10,(column and width or 198)-12,4,soft,2)
        local fill=ui.surface(track,0,0,0,4,white,2)
        local knob=ui.surface(track,0,2,12,12,white,6)
        knob.AnchorPoint=Vector2.new(0.5,0.5)
        connect(hit.InputBegan,function(io)
            local touch=io.UserInputType==Enum.UserInputType.Touch
            if drag or ui.minimizing or (available and not available()) then return end
            if not touch and io.UserInputType~=Enum.UserInputType.MouseButton1 then return end
            drag={key=key,lo=lo,hi=hi,step=step,track=track,touch=touch and io or nil}
            slide(io.Position)
        end)
        draw(function()
            local enabled=not available or available()
            local fraction=(pref[key]-lo)/(hi-lo)
            hit.Active=enabled
            name.TextColor3=enabled and white or muted
            value.TextColor3=enabled and white or muted
            value.Text=tostring(pref[key])..unit
            fill.BackgroundColor3=enabled and white or muted
            knob.BackgroundColor3=fill.BackgroundColor3
            fill.Size=UDim2.fromScale(fraction,1)
            knob.Position=UDim2.new(fraction,0,0,2)
        end)
    end
    connect(input.InputChanged,function(io)
        if not drag then return end
        if drag.touch==io or (not drag.touch and io.UserInputType==Enum.UserInputType.MouseMovement) then slide(io.Position) end
    end)
    connect(input.InputEnded,function(io)
        if drag and (drag.touch==io or (not drag.touch and io.UserInputType==Enum.UserInputType.MouseButton1)) then finishDrag() end
    end)
    connect(input.WindowFocusReleased,ui.endSettingsInput)
    local function center()
        ui.miniPosition(true)
        ui.fitMini()
        if ui.mainWindowDrag then ui.mainWindowDrag.stop() end
        if ui.tweens.panel then ui.tweens.panel:Cancel() end
        ui.expandedPos=UDim2.fromScale(0.5,0.5)
        panel.Position=ui.expandedPos
        panel.Size=UDim2.fromOffset(ui.full.X,ui.full.Y)
    end
    -- Geral
    local general=panes[1]
    local window=card(general,0,90)
    slider(window,"menuScale","Escala do menu",5,70,130,5,"%")
    slider(window,"menuAlpha","Transparência do fundo",33,0,80,1,"%")
    slider(window,"motionSpeed","Velocidade das animações",61,50,200,5,"%")
    local startup=card(general,98,126)
    switch(startup,"startMini","Iniciar minimizado",14,2,436)
    switch(startup,"rememberTab","Lembrar última aba",14,31,436)
    line(startup,62)
    local function shortcutRow(key,name,title,y)
        local keyLabel=caption(startup,title,14,y,260)
        local keyButton=button("",278,y,172,25,function()
            if not input.KeyboardEnabled then return end
            if capture and capture.key==key then
                capture=nil
            else
                capture={key=key,message="Pressione uma tecla"}
            end
            resetUntil=nil
            paint()
        end,false,startup)
        keyButton.Name=name
        draw(function()
            local editing=capture and capture.key==key
            keyLabel.Text=editing and (key=="hideKey" and "Esc cancela • Backspace remove" or "Esc cancela") or title
            keyLabel.TextColor3=editing and muted or white
            keyButton.Text=editing and capture.message or (pref[key]~="" and pref[key] or "Sem tecla")
            keyButton.Active=input.KeyboardEnabled
        end)
    end
    shortcutRow("menuKey","MenuShortcut","Abrir e minimizar",67)
    shortcutRow("hideKey","HideShortcut","Esconder",96)
    local function showInterface(restorePrevious)
        if closed or not ui.hidden then return end
        ui.hidden=false
        ui.worldVisuals.Parent=workspace
        if not restorePrevious then collapsed=false end
        gui.Enabled=true
        refreshTabs()
    end
    local function hideInterface()
        if closed or ui.hidden or ui.minimizing or ui.tasPrompt then return end
        if not input.KeyboardEnabled and not input.TouchEnabled then return end
        ui.endSettingsInput()
        if ui.mainWindowDrag then ui.mainWindowDrag.stop() end
        ui.flushPreferences()
        ui.hidden=true
        if collapsed then ui.miniSet(false) end
        gui.Enabled=false
        panel.Visible=false
        ui.worldVisuals.Parent=nil
    end
    local hide=button("Esconder",0,232,108,32,hideInterface,false,general)
    hide.Name="HideInterface"
    connect(input.TouchTap,function(points)
        if ui.hidden and #points==3 then showInterface() end
    end)
    local function checkRecovery()
        local available=input.KeyboardEnabled or input.TouchEnabled
        hide.Active=available
        hide.TextTransparency=available and 0 or 0.55
        if not available then showInterface() end
    end
    connect(input:GetPropertyChangedSignal("KeyboardEnabled"),checkRecovery)
    connect(input:GetPropertyChangedSignal("TouchEnabled"),checkRecovery)
    checkRecovery()
    button("Centralizar posições",116,232,158,32,function()
        ui.endSettingsInput()
        center()
    end,false,general).Name="CenterMenu"
    local restore=button("",282,232,182,32,function()
        if not resetUntil or os.clock()>resetUntil then
            capture=nil
            resetUntil=os.clock()+3
            local token=resetUntil
            paint()
            task.delay(3,function()
                if not closed and resetUntil==token then resetUntil=nil; paint() end
            end)
            return
        end
        ui.endSettingsInput()
        for key,value in pairs(ui.interfaceDefaults) do ui.savePreference(key,value) end
        panel.BackgroundTransparency=pref.menuAlpha/100
        center()
        ui.fit()
        ui.refreshToast()
        paint()
        ui.notifyCourse("Interface","Padrões restaurados.",true)
    end,false,general)
    restore.Name="ResetInterface"
    draw(function()
        restore.Text=resetUntil and "Confirmar restauração" or "Restaurar interface"
        restore.TextColor3=resetUntil and Color3.fromRGB(255,194,128) or white
    end)
    -- Miniatura e controles de tamanho, aparência e interação.
    local small=panes[2]
    local stage=card(small,0,68)
    stage.BackgroundColor3=Color3.fromRGB(46,46,51)
    stage.ClipsDescendants=true
    ui.makeMiniPreview(stage)
    local styles={"Padrão","Compacto","Ícone","Monitor","Invisível"}
    for id,title in ipairs(styles) do
        local b=button(title,(id-1)*94,76,88,28,function()
            if id==5 and not input.KeyboardEnabled then return end
            change("miniStyle",id)
        end,false,small)
        b.Name="MiniStyle"..id
        b.TextSize=11
        draw(function()
            local selectedStyle=input.KeyboardEnabled and pref.miniStyle or (pref.miniStyle==5 and 3 or pref.miniStyle)
            local chosen=selectedStyle==id
            b.Active=id~=5 or input.KeyboardEnabled
            b.TextColor3=chosen and ink or (b.Active and white or muted)
            b.BackgroundColor3=chosen and white or soft
            b.BackgroundTransparency=chosen and 0 or 0.27
            b.Font=chosen and Enum.Font.GothamBold or Enum.Font.GothamMedium
        end)
    end
    local miniBox=card(small,112,152)
    local function visibleMini() return pref.miniStyle~=5 or not input.KeyboardEnabled end
    slider(miniBox,"miniSize","Tamanho",5,50,150,5,"%",1,visibleMini)
    slider(miniBox,"miniAlpha","Transparência",5,0,80,1,"%",2,visibleMini)
    line(miniBox,53)
    switch(miniBox,"miniHover","Expandir no hover",14,66,206,visibleMini)
    slider(miniBox,"hoverDelay","Atraso do hover",58,0,1500,50," ms",2,function() return visibleMini() and pref.miniHover end)
    line(miniBox,106)
    switch(miniBox,"lockMini","Bloquear posição",14,114,206,visibleMini)
    switch(miniBox,"saveMini","Salvar posição",244,114,206,visibleMini)
    -- Notificações
    local notices=panes[3]
    local locations=card(notices,0,113)
    caption(locations,"Posição dos avisos",14,6,220).Font=Enum.Font.GothamBold
    for i,title in ipairs({"Superior esquerdo","Superior direito","Inferior esquerdo","Inferior direito"}) do
        local x=14+((i-1)%2)*222
        local y=35+math.floor((i-1)/2)*36
        local b=button(title,x,y,214,30,function() change("toastCorner",i) end,false,locations)
        b.Name="ToastCorner"..i
        local mark=ui.surface(b,i%2==1 and 7 or 191,i<=2 and 6 or 20,16,4,white,2)
        draw(function()
            local chosen=i==pref.toastCorner
            b.BackgroundColor3=chosen and Color3.fromRGB(64,64,69) or dark
            b.TextColor3=chosen and white or muted
            mark.BackgroundColor3=chosen and white or Color3.fromRGB(87,87,95)
        end)
    end
    local alerts=card(notices,121,102)
    slider(alerts,"toastSeconds","Duração",5,2,10,1," s")
    slider(alerts,"toastAlpha","Transparência do fundo",36,0,80,1,"%")
    switch(alerts,"alertsOnly","Apenas alertas e erros",14,66,436)
    button("Testar notificação",0,232,464,32,function()
        ui.notifyCourse("Notificações","Prévia do aviso",true,nil,true)
    end,false,notices).Name="TestToast"
    selectPane(selected)
    -- A abertura do menu é independente da montagem das outras abas.
    connect(input.InputBegan,function(io,processed)
        if closed or not ui.menuReady or io.UserInputType~=Enum.UserInputType.Keyboard then return end
        if input:GetFocusedTextBox() or guiService.MenuIsOpen then return end
        local key=io.KeyCode
        local rescue=key==Enum.KeyCode.G and
            (input:IsKeyDown(Enum.KeyCode.LeftControl) or input:IsKeyDown(Enum.KeyCode.RightControl))
        local hidePressed=not processed and pref.hideKey~="" and key.Name==pref.hideKey
        if ui.hidden then
            if rescue or hidePressed or (not processed and key.Name==pref.menuKey) then
                ui.capturedMenuInput=io
                showInterface(hidePressed and not rescue)
            end
            return
        end
        if ui.minimizing or ui.tasPrompt then return end
        if capture and not collapsed and activeTab=="Settings" and selected==1 then
            ui.capturedMenuInput=io
            local other=capture.key=="hideKey" and "menuKey" or "hideKey"
            if key==Enum.KeyCode.Escape then
                capture=nil
            elseif key==Enum.KeyCode.Backspace and capture.key=="hideKey" then
                ui.savePreference("hideKey","")
                capture=nil
            elseif processed or key.Name==pref[other] or not ui.validMenuKey(key.Name) then
                capture.message="Em uso ou reservada"
            else
                ui.savePreference(capture.key,key.Name)
                capture=nil
            end
            paint()
            return
        end
        if processed or (ui.isBindingKey and ui.isBindingKey()) then return end
        if hidePressed and not rescue then
            ui.capturedMenuInput=io
            hideInterface()
            return
        end
        local recovery=collapsed and pref.miniStyle==5 and rescue
        if key.Name~=pref.menuKey and not recovery then return end
        if collapsed then
            collapsed=false
            refreshTabs()
        else
            ui.minimize()
        end
    end)
    connect(input.InputEnded,function(io)
        if io==ui.capturedMenuInput then ui.capturedMenuInput=nil end
    end)
end
ui.mountInterfaceSettings()
ui.loading.stage()
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-22] MENU LATERAL
-- [JM-DOC] Criação dos itens de navegação e vínculo entre rótulos e chaves internas das abas.
-- [JM-DOC] =============================================================
-- [JM-DOC] Cria o botão lateral associado à chave interna da página.
local function nav(text,y,key)
    local group=Instance.new("CanvasGroup",ui.sidebar)
    group.Name="Nav_"..key
    group.Position=UDim2.fromOffset(10,y)
    group.Size=UDim2.fromOffset(160,35)
    group.BackgroundTransparency=1
    group.BorderSizePixel=0
    Instance.new("UICorner",group).CornerRadius=UDim.new(0,7)
    local b=button("",0,0,160,35,function() activeTab=key; refreshTabs() end,false,group)
    b.ClipsDescendants=true
    ui.openMotion.nav[key]={group=group,y=y}
    connect(b.InputBegan,function(input) ui.openMotion.ripple(b,input) end)
    local header=Instance.new("CanvasGroup",panel)
    header.Name="Header_"..key
    header.Position=UDim2.fromOffset(198,77)
    header.Size=UDim2.fromOffset(30,30)
    header.BackgroundTransparency=1
    header.Visible=false
    local headerIcon=Instance.new("Frame",header)
    headerIcon.AnchorPoint=Vector2.new(0.5,0.5)
    headerIcon.Position=UDim2.fromScale(0.5,0.5)
    headerIcon.Size=UDim2.fromOffset(20,20)
    headerIcon.BackgroundTransparency=1
    headerIcon.BorderSizePixel=0
    local headerScale=Instance.new("UIScale",headerIcon)
    ui.art.draw(headerIcon,ui.art.icons[key],20,false,3)
    ui.openMotion.header[key]={group=header,icon=headerIcon,scale=headerScale}
    local icon=Instance.new("Frame",b)
    icon.AnchorPoint=Vector2.new(0.5,0.5)
    icon.Position=UDim2.new(0,20,0.5,0)
    icon.ZIndex=3
    icon.Size=UDim2.fromOffset(19,19)
    icon.BackgroundTransparency=1
    ui.art.draw(icon,ui.art.icons[key],20,false,4)
    ui.art.nav[key]=icon
    local title=label(text,41,0,113,35,13,muted,b)
    title.ZIndex=3
    title.Active=false
    ui.art.navText[key]=title
    b.AutoButtonColor=false
    return b
end
ui.homeTab=nav("Início",34,"Home")
parkourTab=nav("TAS",75,"Parkour")
ui.parkoursTab=nav("Parkour",116,"Parkours")
exerciseTab=nav("Exercícios",157,"Exercicios")
ui.CombatTab=nav("Combate",198,"Combat")
ui.volversTab=nav("Volver's",239,"Volvers")
ui.optimizationTab=nav("Otimização",280,"Optimization")
ui.othersTab=nav("Outros",321,"Others")
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-27] SWITCH PADRÃO
-- [JM-DOC] Componente reutilizável com estado booleano e animação do botão deslizante.
-- [JM-DOC] =============================================================
-- [JM-DOC] Cria um switch inicialmente desativado; onChanged recebe true/false a cada alternância.
function ui.parkourSwitch(page,name,y,onChanged)
    local enabled=false
    local off=Color3.fromRGB(36,36,40)
    local on=Color3.fromRGB(235,235,239)
    local toggle=Instance.new("TextButton",page)
    toggle.Name=name
    toggle.Position=UDim2.fromOffset(408,y)
    toggle.Size=UDim2.fromOffset(42,23)
    toggle.BackgroundColor3=off
    toggle.BorderSizePixel=0
    toggle.Text=""
    toggle.AutoButtonColor=false
    toggle.Modal=false
    Instance.new("UICorner",toggle).CornerRadius=UDim.new(0,12)
    local knob=ui.surface(toggle,3,3,17,17,on,9)
    local function setEnabled(value)
        value=value==true
        if value==enabled then return end
        enabled=value
        ui.tween(toggle,0.18,{BackgroundColor3=enabled and on or off},name.."Toggle")
        ui.tween(knob,0.18,{Position=UDim2.fromOffset(enabled and 22 or 3,3),BackgroundColor3=enabled and Color3.fromRGB(14,14,16) or on},name.."Knob")
        onChanged(enabled)
    end
    connect(toggle.Activated,function() setEnabled(not enabled) end)
    return setEnabled
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-23] OUTROS: CHAT LOGS
-- [JM-DOC] Histórico local de mensagens públicas, cópia individual e integral, limpeza e controle de assinatura.
-- [JM-DOC] =============================================================
do
    local page=ui.surface(ui.othersList,0,0,464,178,nil,10,true)
    page.Name="ChatLogsCard"
    local active=false
    local subscription
    local rows={}
    local seen={}
    local LIMIT=100
    local C={off=Color3.fromRGB(36,36,40),on=Color3.fromRGB(235,235,239),red=Color3.fromRGB(233,113,113)}
    label("Chat Logs",14,10,94,24,15,nil,page).Font=Enum.Font.GothamBold
    local toggle=Instance.new("TextButton",page)
    toggle.Name="PublicChatLogsToggle"
    toggle.Position=UDim2.fromOffset(408,11)
    toggle.Size=UDim2.fromOffset(42,23)
    toggle.BackgroundColor3=C.off
    toggle.BorderSizePixel=0
    toggle.Text=""
    toggle.AutoButtonColor=false
    toggle.Modal=false
    Instance.new("UICorner",toggle).CornerRadius=UDim.new(0,12)
    local knob=ui.surface(toggle,3,3,17,17,C.on,9)
    local status=label("",108,10,110,24,10,muted,page)
    local list=Instance.new("ScrollingFrame",page)
    list.Name="PublicChatLogs"
    list.Position=UDim2.fromOffset(14,46)
    list.Size=UDim2.fromOffset(436,118)
    list.BackgroundColor3=Color3.fromRGB(20,20,23)
    list.BackgroundTransparency=0.2
    list.BorderSizePixel=0
    list.ScrollBarThickness=4
    list.ScrollBarImageColor3=Color3.fromRGB(125,125,133)
    list.ScrollingDirection=Enum.ScrollingDirection.Y
    list.AutomaticCanvasSize=Enum.AutomaticSize.Y
    list.CanvasSize=UDim2.fromOffset(0,0)
    Instance.new("UICorner",list).CornerRadius=UDim.new(0,7)
    local pad=Instance.new("UIPadding",list)
    pad.PaddingTop=UDim.new(0,6)
    pad.PaddingBottom=UDim.new(0,6)
    pad.PaddingLeft=UDim.new(0,7)
    pad.PaddingRight=UDim.new(0,7)
    local layout=Instance.new("UIListLayout",list)
    layout.SortOrder=Enum.SortOrder.LayoutOrder
    layout.Padding=UDim.new(0,5)
    local sequence=0
    local empty=label("Nenhuma mensagem",0,0,410,25,11,muted,list)
    empty.LayoutOrder=-1
    local function updateStatus()
        empty.Visible=#rows==0
    end
    local feedbackId=0
    -- [JM-DOC] Apresenta confirmação visual de uma ação.
    local function feedback(value)
        feedbackId+=1
        local id=feedbackId
        status.Text=value
        task.delay(1.8,function()
            if id==feedbackId and status.Parent and not closed then status.Text="" end
        end)
    end
    -- Alternativa local para ambientes que não disponibilizam a área de transferência.
    local copyPanel=ui.surface(page,14,46,436,118,Color3.fromRGB(20,20,23),7)
    copyPanel.Visible=false
    label("Selecione o texto e copie (Ctrl+C).",9,4,318,23,11,muted,copyPanel)
    local copyScroll=Instance.new("ScrollingFrame",copyPanel)
    copyScroll.Position=UDim2.fromOffset(9,32)
    copyScroll.Size=UDim2.fromOffset(418,78)
    copyScroll.BackgroundColor3=Color3.fromRGB(33,33,37)
    copyScroll.BorderSizePixel=0
    copyScroll.ScrollBarThickness=4
    copyScroll.ScrollingDirection=Enum.ScrollingDirection.Y
    copyScroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
    copyScroll.CanvasSize=UDim2.fromOffset(0,0)
    local copyText=Instance.new("TextBox",copyScroll)
    copyText.Position=UDim2.fromOffset(5,4)
    copyText.Size=UDim2.new(1,-12,0,70)
    copyText.AutomaticSize=Enum.AutomaticSize.Y
    copyText.BackgroundTransparency=1
    copyText.ClearTextOnFocus=false
    copyText.MultiLine=true
    copyText.TextWrapped=true
    copyText.TextXAlignment=Enum.TextXAlignment.Left
    copyText.TextYAlignment=Enum.TextYAlignment.Top
    copyText.Font=Enum.Font.GothamMedium
    copyText.TextSize=12
    copyText.TextColor3=Color3.fromRGB(231,231,235)
    copyText.Text=""
    -- [JM-DOC] Fecha a interface auxiliar de cópia.
    local function closeCopy()
        copyText:ReleaseFocus()
        copyText.Text=""
        copyPanel.Visible=false
        list.Visible=true
    end
    button("Voltar",337,4,90,24,closeCopy,false,copyPanel)
    -- [JM-DOC] Copia o texto recebido ou apresenta a alternativa manual.
    local function copy(value,notice)
        if value=="" then feedback("Sem mensagens"); return end
        local clipboard=type(setclipboard)=="function" and setclipboard or type(toclipboard)=="function" and toclipboard or nil
        if clipboard then
            local ok,result=pcall(clipboard,value)
            if ok and result~=false then feedback(notice); return end
        end
        copyText.Text=value
        copyScroll.CanvasPosition=Vector2.zero
        list.Visible=false
        copyPanel.Visible=true
        task.defer(function()
            if copyPanel.Visible and copyText.Parent and not closed then
                copyText:CaptureFocus()
                copyText.CursorPosition=#value+1
                copyText.SelectionStart=1
            end
        end)
    end
    -- [JM-DOC] Limpa as linhas registradas no histórico.
    local function clearLogs()
        closeCopy()
        for _,entry in ipairs(rows) do entry.row:Destroy() end
        table.clear(rows)
        table.clear(seen)
        list.CanvasPosition=Vector2.zero
        updateStatus()
    end
    button("Copiar tudo",222,10,96,24,function()
        local values={}
        for _,entry in ipairs(rows) do values[#values+1]=entry.row.Text end
        copy(table.concat(values,"\n"),"Histórico copiado")
    end,false,page)
    button("Limpar",324,10,70,24,clearLogs,false,page)
    -- [JM-DOC] Adiciona uma mensagem pública ao histórico local.
    local function append(message)
        if not active or closed then return end
        if message.Status~=Enum.TextChatMessageStatus.Success or not message.TextSource then return end
        local channel=message.TextChannel
        -- Somente o canal público padrão e a mensagem filtrada recebida pelo cliente.
        if not channel or channel.Name~="RBXGeneral" then return end
        local id=message.MessageId
        if id and id~="" and seen[id] then return end
        local raw=message.Text
        if type(raw)~="string" or raw=="" then return end
        local atBottom=list.CanvasPosition.Y>=math.max(0,list.AbsoluteCanvasSize.Y-list.AbsoluteWindowSize.Y-20)
        local sender=Players:GetPlayerByUserId(message.TextSource.UserId)
        local name=sender and sender.DisplayName or "Jogador"
        sequence+=1
        local row=Instance.new("TextButton")
        row.Name="ChatMessage"
        row.LayoutOrder=sequence
        row.Size=UDim2.new(1,-6,0,0)
        row.AutomaticSize=Enum.AutomaticSize.Y
        row.BackgroundTransparency=1
        row.AutoButtonColor=false
        row.BorderSizePixel=0
        row.Font=Enum.Font.GothamMedium
        row.TextSize=12
        row.TextColor3=Color3.fromRGB(231,231,235)
        row.TextXAlignment=Enum.TextXAlignment.Left
        row.TextYAlignment=Enum.TextYAlignment.Top
        row.TextWrapped=true
        row.RichText=false
        row.Text=string.format("[%s] %s: %s",os.date("%H:%M:%S"),name,raw)
        row.Parent=list
        row.Activated:Connect(function() copy(raw,"Mensagem copiada") end)
        rows[#rows+1]={row=row,id=id}
        if id and id~="" then seen[id]=true end
        if #rows>LIMIT then
            local old=table.remove(rows,1)
            if old.id and old.id~="" then seen[old.id]=nil end
            old.row:Destroy()
        end
        updateStatus()
        if atBottom then
            task.defer(function()
                if list.Parent and active then
                    list.CanvasPosition=Vector2.new(0,math.max(0,list.AbsoluteCanvasSize.Y-list.AbsoluteWindowSize.Y))
                end
            end)
        end
    end
    -- [JM-DOC] Encerra a assinatura do chat e atualiza o estado.
    local function stopLogs()
        active=false
        if subscription then subscription:Disconnect(); subscription=nil end
    end
    ui.stopPublicChatLogs=stopLogs
    gui.Destroying:Connect(stopLogs)
    -- [JM-DOC] Alterna o registro de mensagens públicas.
    local function setEnabled(value)
        if value then
            local ok,signal=pcall(function() return game:GetService("TextChatService").MessageReceived end)
            if not ok or not signal then
                feedback("Chat indisponível")
                return
            end
            active=true
            subscription=signal:Connect(append)
        else
            stopLogs()
        end
        ui.tween(toggle,0.18,{BackgroundColor3=active and C.on or C.off},"publicChatLogsToggle")
        ui.tween(knob,0.18,{Position=active and UDim2.fromOffset(22,3) or UDim2.fromOffset(3,3),BackgroundColor3=active and Color3.fromRGB(14,14,16) or C.on},"publicChatLogsKnob")
        updateStatus()
    end
    connect(toggle.Activated,function() setEnabled(not active) end)
    updateStatus()
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-23B] OUTROS: BLOCO DE NOTAS
-- [JM-DOC] Caderno local com páginas independentes. O arquivo .txt da 237 é só para importação.
-- [JM-DOC] =============================================================
function ui.mountNotebook()
    local input=game:GetService("UserInputService")
    local textService=game:GetService("TextService")
    local page=ui.othersPage
    local row=ui.surface(ui.othersList,0,188,227,44,nil,10,true)
    row.Name="NotesRow"
    label("Bloco de notas",14,7,123,29,13,nil,row).Font=Enum.Font.GothamBold

    -- Os textos completos ficam nos dados da página, sem depender da altura de um TextBox.
    local function blank()
        return {title="",text=""}
    end
    local function newBook()
        return {version=1,active=1,fontSize=17,pages={blank()}}
    end
    local path,backup,legacy="Jamerson_Notas.json","Jamerson_Notas.bak.json","Jamerson_Notas.txt"
    local available=type(readfile)=="function" and type(writefile)=="function" and type(isfile)=="function"
    local book=newBook()
    local previousRaw
    local notice=available and "Salvamento automático" or "Só nesta sessão"
    local function decode(raw)
        local data=HttpService:JSONDecode(raw)
        assert(data.version==1 and type(data.pages)=="table" and #data.pages>0)
        for i,note in ipairs(data.pages) do
            assert(type(note.title)=="string" and type(note.text)=="string")
            assert(utf8.len(note.title) and utf8.len(note.text))
        end
        data.active=math.clamp(math.floor(tonumber(data.active) or 1),1,#data.pages)
        data.fontSize=math.clamp(math.floor(tonumber(data.fontSize) or 17),13,24)
        return data
    end
    if available then
        local ok,err=pcall(function()
            local function readBook(file)
                local raw=readfile(file)
                book=decode(raw)
                previousRaw=raw
            end
            if isfile(path) then
                if pcall(readBook,path) then notice="Salvo";return end
                assert(isfile(backup),"Arquivo de notas ilegível")
            end
            if isfile(backup) then
                readBook(backup)
                notice="Backup recuperado"
            elseif isfile(legacy) then
                local text=readfile(legacy)
                assert(type(text)=="string" and utf8.len(text))
                book.pages[1].text=text
                notice="Notas importadas"
            end
        end)
        if not ok then
            available=false
            notice="Erro de leitura • Só nesta sessão"
            warn("[Jamerson Notas] "..tostring(err))
        end
    end

    -- A janela independe da escala do menu para aproveitar a área de leitura.
    local ink=Color3.fromRGB(230,230,230)
    local surface=Color3.fromRGB(34,34,34)
    local line=Color3.fromRGB(51,51,51)
    local selectedSurface=Color3.fromRGB(51,51,51)
    local red=Color3.fromRGB(255,158,154)
    local function round(obj,r)
        Instance.new("UICorner",obj).CornerRadius=UDim.new(0,r)
    end
    local function cover(parent,z)
        local layer=Instance.new("TextButton")
        layer.Text=""
        layer.AutoButtonColor=false
        layer.Modal=true
        layer.Active=true
        layer.Visible=false
        layer.BorderSizePixel=0
        layer.Size=UDim2.fromScale(1,1)
        layer.BackgroundColor3=Color3.fromRGB(5,5,7)
        layer.BackgroundTransparency=0.18
        layer.ZIndex=z
        layer.Parent=parent
        return layer
    end
    local shade=cover(gui,140)
    shade.Name="NotesOverlay"
    -- O ScreenGui usa camadas globais. Ordena só o caderno, sem alterar
    -- as demais janelas. Reserva 140–145 para a leitura e 146–148 para o diálogo.
    local function stackNote(obj)
        obj.ZIndex=math.max(obj.ZIndex,obj.Parent.ZIndex+1)
        for _,child in ipairs(obj:GetChildren()) do
            if child:IsA("GuiObject") then stackNote(child) end
        end
    end
    local editor=ui.surface(shade,0,0,800,540,Color3.fromRGB(22,22,22),15)
    editor.Name="NotesEditor"
    editor.BackgroundTransparency=0
    editor.AnchorPoint=Vector2.new(0.5,0.5)
    editor.Position=UDim2.fromScale(0.5,0.5)
    editor.Active=true
    local edge=Instance.new("UIStroke",editor)
    edge.Color=line
    local function field(parent,name,placeholder,size)
        local box=Instance.new("TextBox")
        box.Name=name
        box.ClearTextOnFocus=false
        box.BackgroundTransparency=1
        box.BorderSizePixel=0
        box.Text=""
        box.TextColor3=ink
        box.TextSize=size
        box.Font=Enum.Font.Gotham
        box.TextXAlignment=Enum.TextXAlignment.Left
        box.PlaceholderText=placeholder
        box.PlaceholderColor3=muted
        box.RichText=false
        box.ClipsDescendants=true
        box.ZIndex=parent.ZIndex+1
        box.Parent=parent
        return box
    end
    local function scrolling(parent,name)
        local s=Instance.new("ScrollingFrame")
        s.Name=name
        s.ScrollBarThickness=5
        s.ScrollBarImageColor3=Color3.fromRGB(125,125,137)
        s.ScrollingDirection=Enum.ScrollingDirection.Y
        s.BackgroundTransparency=1
        s.BorderSizePixel=0
        s.CanvasSize=UDim2.fromOffset(0,0)
        s.ClipsDescendants=true
        s.Parent=parent
        return s
    end
    local heading=label("Bloco de notas",20,0,204,56,17,ink,editor)
    heading.Font=Enum.Font.GothamBold
    local divider=ui.surface(editor,0,55,0,1,line)
    divider.Size=UDim2.new(1,0,0,1)
    local status=label("",218,0,260,56,12,muted,editor)
    status.TextXAlignment=Enum.TextXAlignment.Right
    local function showStatus(text,failed)
        status.Text=text
        status.TextColor3=failed and red or muted
    end
    showStatus(notice,not available)
    local sidebar=ui.surface(editor,0,56,230,0,Color3.fromRGB(26,26,26),12)
    sidebar.Name="NotesPages"
    local searchBg=ui.surface(sidebar,12,58,0,34,surface,8)
    searchBg.Size=UDim2.new(1,-24,0,34)
    local search=field(searchBg,"Search","Buscar nas páginas",13)
    search.Position=UDim2.fromOffset(10,0)
    search.Size=UDim2.new(1,-20,1,0)
    local pagesView=scrolling(sidebar,"PageList")
    pagesView.Position=UDim2.fromOffset(8,104)
    pagesView.Size=UDim2.new(1,-16,1,-114)
    local empty=label("Nenhuma página encontrada",0,6,0,24,12,muted,pagesView)
    empty.Size=UDim2.new(1,-6,0,24)
    empty.TextXAlignment=Enum.TextXAlignment.Center
    local main=ui.surface(editor,230,56,0,0)
    main.BackgroundTransparency=1
    main.Name="NotesPage"
    local title=field(main,"PageTitle","Nome da página",21)
    title.Font=Enum.Font.GothamBold
    title.Position=UDim2.fromOffset(18,8)
    title.Size=UDim2.new(1,-110,0,44)
    local rule=ui.surface(main,18,57,0,1,line)
    rule.Size=UDim2.new(1,-36,0,1)
    local scroll=scrolling(main,"NotesScroll")
    scroll.Position=UDim2.fromOffset(12,66)
    scroll.Size=UDim2.new(1,-24,1,-118)
    local footer=ui.surface(main,14,0,0,1,line)
    footer.Position=UDim2.new(0,14,1,-46)
    footer.Size=UDim2.new(1,-28,0,1)
    local count=label("",16,0,0,44,12,muted,main)
    count.Position=UDim2.new(0,16,1,-45)
    count.Size=UDim2.new(1,-80,0,44)

    local mounted,blocks=nil,{}
    local scrollPositions={}
    local compact,showList=false,false
    local rows={}
    local mount,layout,refreshRows,closeNotes
    local function displayName(i)
        local value=book.pages[i].title:match("^%s*(.-)%s*$")
        return value~="" and value or "Página "..i
    end
    local revision,saved,writing=0,0,false
    local function collect()
        if not mounted then return end
        local pieces={}
        for _,part in ipairs(blocks) do
            pieces[#pieces+1]=part.box.Text
            pieces[#pieces+1]=part.sep
        end
        local content=table.concat(pieces)
        -- Inclui a última tecla mesmo se o evento de edição ainda estiver na fila.
        if revision==saved and (mounted.text~=content or mounted.title~=title.Text) then
            revision=revision+1
        end
        mounted.text=content
        mounted.title=title.Text
    end
    local function flushNotes()
        if not available or writing then return end
        if mounted and scroll.Parent then collect() end
        if revision==saved then return end
        local stamp=revision
        writing=true
        local ok,err=pcall(function()
            local raw=HttpService:JSONEncode(book)
            if raw~=previousRaw then
                -- Só substitui o arquivo principal depois de verificar a cópia anterior.
                if previousRaw then
                    assert(writefile(backup,previousRaw)~=false and readfile(backup)==previousRaw,"Falha no backup")
                end
                assert(writefile(path,raw)~=false and readfile(path)==raw,"Falha na gravação")
                previousRaw=raw
            end
        end)
        writing=false
        if ok then
            saved=stamp
            if status.Parent then showStatus(revision==saved and "Salvo" or "Salvando...") end
            if revision~=saved then task.defer(flushNotes) end
        else
            if status.Parent then showStatus("Falha ao salvar",true) end
            warn("[Jamerson Notas] "..tostring(err))
        end
    end
    local queued=false
    local function changed()
        revision=revision+1
        if not available then return end
        showStatus("Salvando...")
        if queued then return end
        queued=true
        task.delay(0.8,function()
            queued=false
            if not closed and gui.Parent then flushNotes() end
        end)
    end
    ui.flushNotes=flushNotes
    gui.Destroying:Connect(flushNotes)

    -- Um campo enorme pode deixar de renderizar as últimas linhas. As divisões são
    -- internas: concatenar texto e separadores recompõe cada byte da nota original.
    local function splitText(text)
        local result={}
        local first=1
        while first<=#text do
            local stop=math.min(first+4095,#text)
            local window=text:sub(first,stop)
            local scan,last=1,nil
            for _=1,96 do
                local pos=window:find("\n",scan,true)
                if not pos then break end
                last=first+pos-1
                scan=pos+1
            end
            if stop==#text and not window:find("\n",scan,true) then
                result[#result+1]={text=text:sub(first),sep=""}
                break
            end
            if last then
                result[#result+1]={text=text:sub(first,last-1),sep="\n"}
                first=last+1
            else
                -- Palavra sem quebra: corta somente entre caracteres UTF-8.
                local nextByte=utf8.offset(text,0,stop+1)
                local space=text:sub(first,nextByte-1):match("^.*()%s")
                if space and space>2048 then nextByte=first+space end
                result[#result+1]={text=text:sub(first,nextByte-1),sep=""}
                first=nextByte
            end
        end
        if #result==0 then result[1]={text="",sep=""} end
        return result
    end
    local function textHeight(value,width)
        if value=="" or value:sub(-1)=="\n" then value=value.."M" end
        local size=textService:GetTextSize(value,book.fontSize,Enum.Font.Gotham,Vector2.new(width,1000000))
        return math.max(book.fontSize,math.ceil(size.Y))
    end
    local function scrollTo(y)
        local maxY=math.max(0,scroll.AbsoluteCanvasSize.Y-scroll.AbsoluteWindowSize.Y)
        scroll.CanvasPosition=Vector2.new(0,math.clamp(y,0,maxY))
    end
    local function followCaret(part)
        local box=part.box
        if not box.Parent or not box:IsFocused() or box.CursorPosition<1 or not part.width then return end
        local y=part.top+textHeight(box.Text:sub(1,box.CursorPosition-1),part.width)
        local top=scroll.CanvasPosition.Y
        local view=scroll.AbsoluteWindowSize.Y
        if y+12>top+view then scrollTo(y+12-view)
        elseif y-book.fontSize-10<top then scrollTo(y-book.fontSize-10) end
    end
    local checkQueued=false
    local function measure()
        if not mounted or not main.Visible or not shade.Visible then return end
        local width=math.floor(scroll.AbsoluteSize.X)-24
        if width<32 then return end
        local y,total=6,0
        for i,part in ipairs(blocks) do
            local box=part.box
            if part.width~=width or part.size~=book.fontSize or part.changed then
                box.TextSize=book.fontSize
                part.width,part.size,part.changed=width,book.fontSize,false
                part.height=textHeight(box.Text,width)+4
                part.padding=0
                part.chars=(utf8.len(box.Text) or #box.Text)+#part.sep
            end
            part.top=y
            box.Position=UDim2.fromOffset(6,y)
            local h=part.height
            if i==#blocks then h=math.max(h,scroll.AbsoluteSize.Y-y-10) end
            box.Size=UDim2.fromOffset(width,h)
            y=y+h
            total=total+part.chars
        end
        scroll.CanvasSize=UDim2.fromOffset(0,y+10)
        count.Text=tostring(total)..(total==1 and " caractere" or " caracteres")
        -- Confere o resultado do próprio renderizador, inclusive para fontes de emoji.
        if checkQueued then return end
        checkQueued=true
        task.defer(function()
            checkQueued=false
            if closed or not mounted or not shade.Visible or not main.Visible then return end
            local resized=false
            for _,part in ipairs(blocks) do
                if part.height and part.box.TextFits==false and part.padding<4 then
                    part.padding=part.padding+1
                    part.height=part.height+math.max(book.fontSize+2,math.ceil(part.height*0.1))
                    resized=true
                end
            end
            if resized then measure() end
        end)
    end
    local function placeCursor(box,position)
        if not shade.Visible or not main.Visible or not box.Parent or closed then return end
        box:CaptureFocus()
        box.SelectionStart=-1
        box.CursorPosition=math.clamp(position,1,#box.Text+1)
    end
    local function focusAt(index)
        local offset=1
        for i,part in ipairs(blocks) do
            local last=offset+#part.box.Text
            if index<=last or i==#blocks then
                placeCursor(part.box,index-offset+1)
                followCaret(part)
                return
            end
            offset=last+#part.sep
        end
    end
    local function releaseFocus()
        local focused=input:GetFocusedTextBox()
        if focused and focused:IsDescendantOf(shade) then focused:ReleaseFocus() end
    end
    -- O tamanho ocupa espaço no rodapé somente enquanto é ajustado.
    local fontTools=ui.surface(main,0,0,108,34,surface,8)
    fontTools.Name="NoteFontControls"
    fontTools.Position=UDim2.new(1,-166,1,-40)
    fontTools.Visible=false
    local fontValue=label(tostring(book.fontSize),36,0,36,34,13,ink,fontTools)
    fontValue.TextXAlignment=Enum.TextXAlignment.Center
    local fontIcon
    local function setFontOpen(open)
        fontTools.Visible=open
        fontIcon.BackgroundTransparency=open and 0.25 or 1
        fontIcon.TextColor3=open and ink or Color3.fromRGB(185,185,185)
        count.Size=UDim2.new(1,open and -192 or -80,0,44)
    end
    fontIcon=button("Aa",0,0,42,36,function()
        setFontOpen(not fontTools.Visible)
    end,false,main)
    fontIcon.Name="NoteFontSize"
    fontIcon.Position=UDim2.new(1,-52,1,-41)
    fontIcon.TextSize=17
    fontIcon.Font=Enum.Font.GothamMedium
    setFontOpen(false)
    local function fontStep(symbol,x,delta)
        local control=button(symbol,x,0,36,34,function()
            local size=math.clamp(book.fontSize+delta,13,24)
            if size==book.fontSize then return end
            book.fontSize=size
            fontValue.Text=tostring(size)
            measure()
            changed()
        end,false,fontTools)
        control.BackgroundTransparency=1
        control.TextSize=19
        control.TextColor3=ink
        return control
    end
    fontStep("−",0,-1).Name="DecreaseNoteFont"
    fontStep("+",72,1).Name="IncreaseNoteFont"
    connect(input.TextBoxFocused,function(box)
        if fontTools.Visible and box:IsDescendantOf(editor) then setFontOpen(false) end
    end)

    local rebuilding=false
    local function renderText(value)
        rebuilding=true
        local pieces=splitText(value)
        for i,part in ipairs(blocks) do part.box:Destroy() end
        blocks={}
        for i,entry in ipairs(pieces) do
            local box=field(scroll,"NotesText",#pieces==1 and "Escreva suas notas aqui..." or "",book.fontSize)
            box.MultiLine=true
            box.TextWrapped=true
            box.TextYAlignment=Enum.TextYAlignment.Top
            box.Text=entry.text
            local part={box=box,sep=entry.sep,changed=true}
            blocks[i]=part
            box:GetPropertyChangedSignal("Text"):Connect(function()
                if rebuilding or not box.Parent then return end
                part.changed=true
                changed()
                task.defer(function()
                    if not box.Parent or closed or not shade.Visible then return end
                    local _,lines=box.Text:gsub("\n","")
                    if #box.Text>6400 or lines>150 then
                        local caret=box:IsFocused() and box.CursorPosition or -1
                        if caret>0 then
                            for k=1,i-1 do caret=caret+#blocks[k].box.Text+#blocks[k].sep end
                        end
                        collect()
                        renderText(mounted.text)
                        if caret>0 then focusAt(caret) end
                    else
                        measure()
                        followCaret(part)
                    end
                end)
            end)
            box:GetPropertyChangedSignal("CursorPosition"):Connect(function()
                task.defer(function() if box.Parent and not closed then followCaret(part) end end)
            end)
            box.FocusLost:Connect(function()
                if rebuilding or not box.Parent then return end
                collect()
                flushNotes()
                if refreshRows and shade.Visible then refreshRows() end
            end)
        end
        rebuilding=false
        measure()
    end

    -- Entre dois trechos, as setas atravessam a divisão. Backspace e Delete
    -- juntam as linhas quando a quebra está guardada no separador.
    connect(input.InputBegan,function(io)
        if not shade.Visible or not mounted or #blocks<2 or not main.Visible then return end
        local key=io.KeyCode
        local left=key==Enum.KeyCode.Left or key==Enum.KeyCode.Backspace
        local right=key==Enum.KeyCode.Right or key==Enum.KeyCode.Delete
        if not left and not right then return end
        local box=input:GetFocusedTextBox()
        if not box or box.Parent~=scroll or box.SelectionStart~=-1 and box.SelectionStart~=box.CursorPosition then return end
        local caret=box.CursorPosition
        if left and caret~=1 or right and caret~=#box.Text+1 then return end
        local offset=1
        for i,part in ipairs(blocks) do
            if part.box==box then
                local adjacent=blocks[left and i-1 or i+1]
                if not adjacent then return end
                local previous=left and adjacent or part
                local before=box.Text
                local split=left and offset-#previous.sep or offset+#before
                task.defer(function()
                    if closed or not mounted or not box.Parent or not box:IsFocused()
                        or box.CursorPosition~=caret or box.Text~=before then return end
                    if previous.sep~="" and (key==Enum.KeyCode.Backspace or key==Enum.KeyCode.Delete) then
                        previous.sep=""
                        collect()
                        changed()
                        renderText(mounted.text)
                        focusAt(split)
                    else
                        placeCursor(adjacent.box,left and #adjacent.box.Text+1 or 1)
                        followCaret(adjacent)
                    end
                end)
                return
            end
            offset=offset+#part.box.Text+#part.sep
        end
    end)

    -- Lista filtrável de páginas. Reutiliza os botões para preservar o clique
    -- que tirou o foco do editor, inclusive no celular.
    local function preview(note)
        local pos=utf8.offset(note.text,85)
        local sample=note.text:sub(1,pos and pos-1 or #note.text):gsub("%s+"," "):match("^%s*(.-)%s*$")
        return sample~="" and sample or "Página vazia"
    end
    local function ensureSelectedVisible()
        local active=rows[book.active]
        if not active or not active.button.Visible then return end
        local y=active.button.Position.Y.Offset
        local top=pagesView.CanvasPosition.Y
        local view=pagesView.AbsoluteWindowSize.Y
        if y<top then pagesView.CanvasPosition=Vector2.new(0,y)
        elseif y+62>top+view then pagesView.CanvasPosition=Vector2.new(0,math.max(0,y+62-view)) end
    end
    refreshRows=function()
        local query=search.Text:lower():match("^%s*(.-)%s*$")
        local y=0
        for i,note in ipairs(book.pages) do
            local view=rows[i]
            if not view then
                local b=Instance.new("TextButton",pagesView)
                b.Name="NotePage"
                b.Text=""
                b.Size=UDim2.new(1,-8,0,58)
                b.BorderSizePixel=0
                round(b,8)
                local name=label("",12,6,0,22,14,ink,b)
                name.Font=Enum.Font.GothamBold
                local snippet=label("",12,28,0,22,12,muted,b)
                name.Size=UDim2.new(1,-22,0,22)
                snippet.Size=name.Size
                stackNote(b)
                b.Activated:Connect(function()
                    if not book.pages[i] then return end
                    mount(i)
                end)
                view={button=b,name=name,snippet=snippet}
                rows[i]=view
            end
            local active=i==book.active
            local name=displayName(i)
            local matches=query=="" or name:lower():find(query,1,true) or note.text:lower():find(query,1,true)
            view.button.Visible=not not matches
            if matches then
                view.button.Position=UDim2.fromOffset(1,y)
                view.button.BackgroundColor3=active and selectedSurface or surface
                view.button.BackgroundTransparency=active and 0 or 0.45
                view.name.Text=name
                view.name.TextColor3=active and ink or Color3.fromRGB(198,198,198)
                view.snippet.Text=preview(note)
                y=y+63
            end
        end
        for i=#rows,#book.pages+1,-1 do
            rows[i].button:Destroy()
            rows[i]=nil
        end
        empty.Visible=y==0
        pagesView.CanvasSize=UDim2.fromOffset(0,y)
    end
    local pagesToggle=button("Páginas",10,10,92,36,function()
        setFontOpen(false)
        releaseFocus()
        showList=not showList
        layout()
        if showList then ensureSelectedVisible() end
    end,false,editor)
    local function leavePage()
        setFontOpen(false)
        releaseFocus()
        if mounted then
            collect()
            scrollPositions[mounted]=scroll.CanvasPosition.Y
        end
        mounted=nil
    end
    mount=function(index)
        if not book.pages[index] then return end
        local same=mounted==book.pages[index]
        if not same then
            leavePage()
            if index~=book.active then book.active=index;changed() end
            mounted=book.pages[index]
            title.Text=mounted.title
            title.PlaceholderText="Página "..index
        end
        showList=false
        layout()
        if not same then renderText(mounted.text) end
        refreshRows()
        local current=mounted
        task.defer(function()
            if closed or not shade.Visible or mounted~=current then return end
            measure()
            if not same then scrollTo(scrollPositions[current] or 0) end
            ensureSelectedVisible()
        end)
    end
    local function editTitle()
        if not mounted then return end
        placeCursor(title,#title.Text+1)
        if #title.Text>0 then title.SelectionStart=1 end
    end
    local newPage=button("+  Nova página",12,12,0,36,function()
        releaseFocus()
        search.Text=""
        book.pages[#book.pages+1]=blank()
        mount(#book.pages)
        changed()
        task.defer(function() if not closed and shade.Visible then editTitle() end end)
    end,false,sidebar)
    newPage.Name="NewNotePage"
    newPage.Size=UDim2.new(1,-24,0,36)
    newPage.TextSize=13
    newPage.TextColor3=ink
    local confirm=cover(editor,shade.ZIndex+6)
    confirm.Name="ConfirmDeleteNote"
    local dialog=ui.surface(confirm,0,0,340,146,surface,12)
    dialog.AnchorPoint=Vector2.new(0.5,0.5)
    dialog.Position=UDim2.fromScale(0.5,0.5)
    local question=label("Excluir esta página?",18,12,0,28,16,ink,dialog)
    question.Size=UDim2.new(1,-36,0,28)
    question.Font=Enum.Font.GothamBold
    local deletingName=label("",18,44,0,25,14,muted,dialog)
    deletingName.Size=UDim2.new(1,-36,0,25)
    local deleting
    local remove=button("Excluir",0,14,66,32,function()
        setFontOpen(false)
        releaseFocus()
        deleting=mounted
        deletingName.Text=displayName(book.active)
        confirm.Visible=true
    end,false,main)
    remove.TextColor3=red
    remove.Position=UDim2.new(1,-80,0,14)
    local cancel=button("Cancelar",0,0,100,34,function()
        deleting=nil
        confirm.Visible=false
    end,false,dialog)
    cancel.Position=UDim2.new(1,-226,1,-51)
    local erase=button("Excluir",0,0,100,34,function()
        confirm.Visible=false
        if not deleting or deleting~=mounted then return end
        leavePage()
        scrollPositions[deleting]=nil
        deleting=nil
        table.remove(book.pages,book.active)
        if #book.pages==0 then book.pages[1]=blank() end
        book.active=math.min(book.active,#book.pages)
        search.Text=""
        mount(book.active)
        changed()
        flushNotes()
    end,false,dialog)
    erase.Position=UDim2.new(1,-116,1,-51)
    erase.BackgroundColor3=Color3.fromRGB(158,57,61)
    erase.BackgroundTransparency=0
    connect(search:GetPropertyChangedSignal("Text"),function()
        pagesView.CanvasPosition=Vector2.zero
        refreshRows()
    end)
    connect(title:GetPropertyChangedSignal("Text"),function()
        if not mounted or title.Text==mounted.title then return end
        mounted.title=title.Text
        if rows[book.active] then rows[book.active].name.Text=displayName(book.active) end
        changed()
    end)
    connect(title.FocusLost,function(enter)
        if not mounted then return end
        collect()
        refreshRows()
        flushNotes()
        if enter and blocks[1] then placeCursor(blocks[1].box,1) end
    end)
    closeNotes=function()
        if not shade.Visible then return end
        leavePage()
        confirm.Visible=false
        deleting=nil
        shade.Visible=false
        flushNotes()
    end
    local back=button("Voltar",0,10,76,36,closeNotes,false,editor)
    back.Name="CloseNotes"
    back.Position=UDim2.new(1,-88,0,10)
    stackNote(editor)
    layout=function()
        if not shade.Visible then return end
        local screen=gui.AbsoluteSize
        if screen.X<=0 or screen.Y<=0 then return end
        local keyboard=input.OnScreenKeyboardVisible and input.OnScreenKeyboardSize.Y or 0
        -- Mantém os controles inferiores acima da barra de itens do Roblox.
        local bottom=math.min(72,math.max(0,screen.Y-252))
        local free=math.max(0,screen.Y-math.max(keyboard,bottom))
        local pad=math.min(screen.X,free)<520 and 6 or 22
        local width=math.min(1060,screen.X-2*pad)
        local height=math.min(760,math.max(220,free-2*pad),screen.Y-2*pad)
        editor.Size=UDim2.fromOffset(width,height)
        local center=math.min(screen.Y/2,free-height/2-pad)
        editor.Position=UDim2.new(0.5,0,0,math.max(height/2+pad,center))
        compact=width<680
        if not compact then showList=false end
        heading.Visible=not compact
        pagesToggle.Visible=compact
        pagesToggle.Text=showList and "Escrever" or "Páginas"
        local x=compact and 108 or 202
        status.Position=UDim2.fromOffset(x,0)
        status.Size=UDim2.new(1,-x-100,0,56)
        status.TextSize=width<440 and 10 or 12
        sidebar.Visible=not compact or showList
        sidebar.Size=UDim2.new(compact and 1 or 0,compact and 0 or 230,1,-56)
        main.Visible=not compact or not showList
        local inset=compact and 0 or 230
        main.Position=UDim2.fromOffset(inset,56)
        main.Size=UDim2.new(1,-inset,1,-56)
        title.TextSize=width<460 and 17 or 21
        dialog.Size=UDim2.fromOffset(math.min(340,width-24),140)
        measure()
    end
    connect(gui:GetPropertyChangedSignal("AbsoluteSize"),layout)
    connect(input:GetPropertyChangedSignal("OnScreenKeyboardSize"),layout)
    connect(input:GetPropertyChangedSignal("OnScreenKeyboardVisible"),layout)
    connect(scroll:GetPropertyChangedSignal("AbsoluteSize"),function()
        measure()
        for _,part in ipairs(blocks) do
            if part.box:IsFocused() then followCaret(part);break end
        end
    end)
    button("Abrir",143,8,70,28,function()
        search.Text=""
        shade.Visible=true
        mount(book.active)
    end,false,row).Name="OpenNotes"
    connect(page:GetPropertyChangedSignal("Visible"),function()
        if not page.Visible then closeNotes() end
    end)
    connect(panel:GetPropertyChangedSignal("Visible"),function()
        if not panel.Visible then closeNotes() end
    end)
end
ui.mountNotebook()
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-24] OUTROS: FREECAM
-- [JM-DOC] Controle da câmera livre e restauração da câmera original.
-- [JM-DOC] =============================================================
do
    local page=ui.surface(ui.othersList,0,242,144,44,nil,10,true)
    page.Name="FreecamCard"
    local input=game:GetService("UserInputService")
    local actions=game:GetService("ContextActionService")
    local actionName="JamersonFreecamInput"
    local FREECAM_FOV=65
    local BASE_SPEED=54
    local FAST_SPEED=108
    local ACCEL_PER_SECOND=0.4
    local MAX_SPEED_MULTIPLIER=3
    local DIRECTION_DOT_MIN=0.94
    local state
    local setFreecam
    label("Freecam",14,7,68,29,13,nil,page).Font=Enum.Font.GothamBold
    local back=Instance.new("TextButton",gui)
    back.Name="FreecamReturn"
    back.AnchorPoint=Vector2.new(0.5,1)
    back.Position=UDim2.new(0.5,0,1,-70)
    back.Size=UDim2.fromOffset(242,56)
    back.BackgroundColor3=Color3.fromRGB(70,24,30)
    back.BackgroundTransparency=0.15
    back.BorderSizePixel=0
    back.Text="Voltar"
    back.Font=Enum.Font.GothamBold
    back.TextSize=16
    back.TextColor3=Color3.fromRGB(245,245,248)
    back.AutoButtonColor=false
    back.Modal=false
    back.Visible=false
    back.Active=false
    back.ZIndex=70
    Instance.new("UICorner",back).CornerRadius=UDim.new(0,15)
    local outline=Instance.new("UIStroke",back)
    outline.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    outline.Color=Color3.fromRGB(246,69,84)
    outline.Thickness=1.5
    local scale=Instance.new("UIScale",back)
    scale.Scale=ui.scale.Scale
    connect(ui.scale:GetPropertyChangedSignal("Scale"),function() scale.Scale=ui.scale.Scale end)
    -- [JM-DOC] Encerra o modo de câmera livre e restaura seu estado anterior.
    local function stopFreecam()
        local old=state
        if not old then return end
        state=nil
        ui.freecamActive=false
        if old.render then old.render:Disconnect() end
        actions:UnbindAction(actionName)
        local camera=old.camera
        if camera and camera.Parent then
            pcall(function()
                camera.CameraType=Enum.CameraType.Scriptable
                camera.CFrame=old.cframe
                camera.Focus=old.focus
                camera.FieldOfView=old.fieldOfView
                local subject=old.subject
                if not subject or not subject.Parent then
                    local char=player.Character
                    subject=char and char:FindFirstChildOfClass("Humanoid")
                end
                if subject then camera.CameraSubject=subject end
                camera.CameraType=old.cameraType
            end)
        end
        input.MouseBehavior=old.mouseBehavior
        input.MouseIconEnabled=old.mouseIcon
        back.Visible=false
        back.Active=false
        if not closed and page.Parent then setFreecam(false) end
    end
    ui.stopFreecam=stopFreecam
    gui.Destroying:Connect(stopFreecam)
    connect(player.CharacterRemoving,stopFreecam)
    connect(input.WindowFocusReleased,function()
        if state then
            state.moveTime=0
            state.moveDirection=nil
            input.MouseBehavior=Enum.MouseBehavior.Default
            input.MouseIconEnabled=true
        end
    end)
    connect(back.Activated,stopFreecam)
    -- [JM-DOC] Inicializa o modo de câmera livre.
    local function startFreecam()
        if state or closed or mode~="idle" then return end
        local camera=workspace.CurrentCamera
        if not camera or not player.Character then return end
        local pitch,yaw=camera.CFrame:ToOrientation()
        local old={camera=camera,cframe=camera.CFrame,focus=camera.Focus,cameraType=camera.CameraType,
            subject=camera.CameraSubject,fieldOfView=camera.FieldOfView,mouseBehavior=input.MouseBehavior,mouseIcon=input.MouseIconEnabled,
            position=camera.CFrame.Position,pitch=pitch,yaw=yaw,looking=false,moveTime=0,moveDirection=nil}
        state=old
        ui.freecamActive=true
        camera.CameraType=Enum.CameraType.Scriptable
        camera.FieldOfView=FREECAM_FOV
        input.MouseBehavior=Enum.MouseBehavior.Default
        input.MouseIconEnabled=true
        actions:BindActionAtPriority(actionName,function()
            if not state or input:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
            return Enum.ContextActionResult.Sink
        end,false,Enum.ContextActionPriority.High.Value+1,Enum.KeyCode.W,Enum.KeyCode.A,Enum.KeyCode.S,Enum.KeyCode.D,
            Enum.KeyCode.Q,Enum.KeyCode.E,Enum.KeyCode.Up,Enum.KeyCode.Down,Enum.KeyCode.Left,Enum.KeyCode.Right,
            Enum.KeyCode.LeftShift,Enum.KeyCode.RightShift,Enum.KeyCode.Space)
        back.Visible=true
        back.Active=true
        ui.minimize()
        old.render=RunService.RenderStepped:Connect(function(dt)
            if state~=old then return end
            if closed or workspace.CurrentCamera~=camera or not camera.Parent or mode~="idle" or not player.Character then
                stopFreecam()
                return
            end
            local focused=input:GetFocusedTextBox()~=nil
            local looking=not focused and input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
            if looking~=old.looking then
                old.looking=looking
                input.MouseBehavior=looking and Enum.MouseBehavior.LockCurrentPosition or Enum.MouseBehavior.Default
                input.MouseIconEnabled=not looking
            end
            if looking then
                local delta=input:GetMouseDelta()
                old.yaw-=delta.X*0.0025
                old.pitch=math.clamp(old.pitch-delta.Y*0.0025,-math.rad(85),math.rad(85))
            end
            local rotation=CFrame.fromOrientation(old.pitch,old.yaw,0)
            local function down(key)
                return not focused and input:IsKeyDown(key)
            end
            local forward=(down(Enum.KeyCode.W) or down(Enum.KeyCode.Up)) and 1 or 0
            local backward=(down(Enum.KeyCode.S) or down(Enum.KeyCode.Down)) and 1 or 0
            local right=(down(Enum.KeyCode.D) or down(Enum.KeyCode.Right)) and 1 or 0
            local left=(down(Enum.KeyCode.A) or down(Enum.KeyCode.Left)) and 1 or 0
            local up=down(Enum.KeyCode.E) and 1 or 0
            local downwards=down(Enum.KeyCode.Q) and 1 or 0
            local movement=rotation.LookVector*(forward-backward)+rotation.RightVector*(right-left)+Vector3.yAxis*(up-downwards)
            if movement.Magnitude>0.001 then
                local fast=down(Enum.KeyCode.LeftShift) or down(Enum.KeyCode.RightShift)
                local direction=movement.Unit
                local step=math.clamp(dt,0,0.05)
                -- Acelera apenas enquanto o deslocamento permanece na mesma direção geral.
                if not old.moveDirection or direction:Dot(old.moveDirection)<DIRECTION_DOT_MIN then
                    old.moveDirection=direction
                    old.moveTime=0
                end
                local multiplier=math.min(MAX_SPEED_MULTIPLIER,1+old.moveTime*ACCEL_PER_SECOND)
                local offset=direction*(fast and FAST_SPEED or BASE_SPEED)*multiplier*step
                old.moveTime=math.min(old.moveTime+step,(MAX_SPEED_MULTIPLIER-1)/ACCEL_PER_SECOND)
                -- Somente a câmera livre se move; o personagem permanece no lugar.
                old.position+=offset
            else
                old.moveTime=0
                old.moveDirection=nil
            end
            camera.CFrame=CFrame.new(old.position)*rotation
            camera.Focus=camera.CFrame*CFrame.new(0,0,-12)
        end)
    end
    setFreecam=ui.parkourSwitch(page,"FreecamSwitch",11,function(enabled)
        if not enabled then stopFreecam() return end
        startFreecam()
        if not state then setFreecam(false) end
    end)
    page.FreecamSwitch.Position=UDim2.fromOffset(88,11)
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-24A] OUTROS: ANTI AFK
-- [JM-DOC] Limpa o marcador de ausência do EB pelo evento do próprio mapa.
-- [JM-DOC] =============================================================
do
    local page=ui.surface(ui.othersList,154,242,144,44,nil,10,true)
    page.Name="AntiAFKCard"
    label("Anti AFK",14,7,68,29,13,nil,page).Font=Enum.Font.GothamBold
    local allowed=game.PlaceId==73283852203739
    local storage=game:GetService("ReplicatedStorage")
    local active,nextCheck,failures=false,0,0
    local setAntiAFK

    local function clearAFK()
        local remotes=storage:FindFirstChild("Remotes")
        local events=remotes and remotes:FindFirstChild("Events")
        local afk=events and events:FindFirstChild("AFK")
        local state=afk and afk:FindFirstChild("Estado")
        if not state or not state:IsA("RemoteEvent") then return false end
        return pcall(function() state:FireServer(false) end)
    end
    local function refresh()
        if not active or closed or not gui.Parent then return end
        local now=os.clock()
        if now<nextCheck then return end
        nextCheck=now+5
        if clearAFK() then
            failures=0
            return
        end
        -- O evento pode ainda estar carregando. Avise uma vez por indisponibilidade.
        failures+=1
        if failures<4 then
            nextCheck=now+1
        elseif failures==4 then
            ui.notifyCourse("Anti AFK","Evento de ausência indisponível. Nova tentativa em 5 s.",false)
        end
    end
    -- Aplica após a mudança de estado do mapa e reúne eventos que chegam juntos.
    local function refreshSoon()
        if active then nextCheck=math.min(nextCheck,os.clock()+0.15) end
    end
    setAntiAFK=ui.parkourSwitch(page,"AntiAFKSwitch",11,function(enabled)
        if not allowed then
            if enabled then
                setAntiAFK(false)
                ui.notifyCourse("Anti AFK","Disponível apenas no mapa EB.",false)
            end
            return
        end
        active,nextCheck,failures=enabled,0,0
        ui.savePreference("antiAFK",enabled)
        if enabled then refresh() end
    end)
    page.AntiAFKSwitch.Position=UDim2.fromOffset(88,11)
    if allowed then
        connect(game:GetService("UserInputService").WindowFocusReleased,refreshSoon)
        connect(player.Idled,refreshSoon)
        connect(player.CharacterAdded,refreshSoon)
        connect(RunService.Heartbeat,refresh)
        ui.applyAntiAFKPreference=function() setAntiAFK(ui.preferences.antiAFK) end
    end
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-24B] OUTROS: FAST TYPE
-- [JM-DOC] Envio compartilhado com Título. Cada clique solicita uma única mensagem.
function ui.sendChatMessage(message,phrase)
    local chat=game:GetService("TextChatService")
    local channels=chat:FindFirstChild("TextChannels")
    local channel=channels and channels:FindFirstChild("RBXGeneral")
    if not channel then
        local bar=chat:FindFirstChildOfClass("ChatInputBarConfiguration")
        channel=bar and bar.TargetTextChannel
    end
    if not channel then return false,"Nenhum canal de chat disponível." end
    local ok,result=pcall(function() return channel:SendAsync(message) end)
    if not ok then return false,"Erro ao chamar o chat." end
    local status=result and result.Status
    if status==Enum.TextChatMessageStatus.Success then return true end
    if not status or status==Enum.TextChatMessageStatus.Sending or status==Enum.TextChatMessageStatus.Unknown then
        -- O chat pode entregar a mensagem sem devolver um estado final.
        return nil
    end
    local what=phrase and "a mensagem" or "o comando"
    return false,"O chat recusou "..what.." ("..status.Name..")."
end
function ui.mountFastType()
    local page=ui.othersPage
    local row=ui.surface(ui.othersList,308,242,156,44,nil,10,true)
    row.Name="FastTypeRow"
    label("Fast Type",14,7,70,29,13,nil,row).Font=Enum.Font.GothamBold
    local card=ui.surface(page,0,0,464,286,nil,10,true)
    card.Name="FastTypePanel"
    card.Visible=false
    local heading=label("Fast Type",14,8,145,28,15,nil,card)
    heading.Font=Enum.Font.GothamBold
    local status=label("",160,8,201,28,12,muted,card)
    status.TextXAlignment=Enum.TextXAlignment.Right
    local box=Instance.new("TextBox",card)
    box.Name="FastTypeText"
    box.Position=UDim2.fromOffset(14,46)
    box.Size=UDim2.fromOffset(328,34)
    box.BackgroundColor3=Color3.fromRGB(42,42,46)
    box.BorderSizePixel=0
    box.Text=""
    box.ClearTextOnFocus=false
    box.PlaceholderText="Escreva uma frase"
    box.PlaceholderColor3=muted
    box.TextColor3=Color3.fromRGB(225,225,232)
    box.TextSize=13
    box.Font=Enum.Font.GothamMedium
    box.TextXAlignment=Enum.TextXAlignment.Left
    box.ClipsDescendants=true
    Instance.new("UICorner",box).CornerRadius=UDim.new(0,7)
    local pad=Instance.new("UIPadding",box)
    pad.PaddingLeft=UDim.new(0,10)
    pad.PaddingRight=UDim.new(0,10)
    ui.surface(card,14,92,436,1,Color3.fromRGB(57,57,62))
    local list=Instance.new("ScrollingFrame",card)
    list.Name="FastTypeList"
    list.Position=UDim2.fromOffset(14,105)
    list.Size=UDim2.fromOffset(436,168)
    list.ScrollingDirection=Enum.ScrollingDirection.Y
    list.ScrollBarThickness=3
    list.ScrollBarImageColor3=Color3.fromRGB(121,121,130)
    list.BackgroundTransparency=1
    list.BorderSizePixel=0
    list.ClipsDescendants=true
    local empty=label("Nenhuma frase salva.",0,46,436,44,13,muted,list)
    empty.TextXAlignment=Enum.TextXAlignment.Center
    local phrases,rows={},{}
    for text in ui.preferences.fastTypePhrases:gmatch("[^\r\n]+") do
        if text:find("%S") then phrases[#phrases+1]=text end
    end
    local editing,removed,save,cancel,undo,refresh
    local sending=false
    local textService=game:GetService("TextService")
    local function persist()
        ui.savePreference("fastTypePhrases",table.concat(phrases,"\n"))
        refresh()
    end
    local function edit(index)
        editing=index
        box.Text=phrases[index] or ""
        refresh()
        if index then box:CaptureFocus() end
    end
    local function submit()
        local text=box.Text:gsub("%c+"," "):match("^%s*(.-)%s*$")
        if text=="" then
            ui.notifyCourse("Fast Type","Escreva uma frase antes de salvar.",false)
            return
        end
        if editing then
            phrases[editing]=text
        else
            table.insert(phrases,1,text)
            list.CanvasPosition=Vector2.new(0,0)
        end
        editing,removed=nil,nil
        box.Text=""
        persist()
    end
    save=button("Adicionar",350,46,100,34,submit,false,card)
    save.Name="SaveFastType"
    cancel=button("Cancelar",269,46,75,34,function() edit(nil) end,false,card)
    undo=button("Desfazer",275,8,86,28,function()
        if not removed then return end
        table.insert(phrases,removed.index,removed.text)
        if editing and editing>=removed.index then editing=editing+1 end
        removed=nil
        persist()
    end,false,card)
    connect(box.FocusLost,function(enter)
        if enter and card.Visible and page.Visible then submit() end
    end)
    local function makeRow(index)
        local item=ui.surface(list,0,0,429,48,Color3.fromRGB(33,33,37),8)
        local text=label("",10,0,195,48,12,nil,item)
        text.TextWrapped=true
        local send=button("Mandar",213,9,66,30,function()
            if sending or not phrases[index] then return end
            sending=true
            refresh()
            local ok,notice=ui.sendChatMessage(phrases[index],true)
            sending=false
            if closed or not card.Parent then return end
            refresh()
            if ok~=nil then ui.notifyCourse("Fast Type",notice or "Mensagem enviada.",ok) end
        end,false,item)
        send.Name="SendPhrase"..index
        send.BackgroundColor3=Color3.fromRGB(57,57,65)
        local change=button("Editar",285,9,56,30,function() edit(index) end,false,item)
        change.Name="EditPhrase"..index
        local remove=button("Remover",347,9,74,30,function()
            if not phrases[index] then return end
            removed={index=index,text=table.remove(phrases,index)}
            if editing==index then
                editing=nil
                box.Text=""
            elseif editing and editing>index then
                editing=editing-1
            end
            persist()
        end,false,item)
        remove.Name="RemovePhrase"..index
        remove.TextColor3=Color3.fromRGB(231,151,153)
        return {frame=item,text=text,send=send,change=change,remove=remove}
    end
    refresh=function()
        empty.Visible=#phrases==0
        undo.Visible=removed~=nil
        status.Visible=not undo.Visible
        status.Text=#phrases==1 and "1 frase" or #phrases.." frases"
        save.Text=editing and "Salvar" or "Adicionar"
        cancel.Visible=editing~=nil
        box.Size=UDim2.fromOffset(editing and 248 or 328,34)
        local y=0
        for i,value in ipairs(phrases) do
            local r=rows[i] or makeRow(i)
            rows[i]=r
            if r.text.Text~=value then
                r.text.Text=value
                local size=textService:GetTextSize(value,12,Enum.Font.GothamMedium,Vector2.new(192,100000))
                local h=math.max(48,math.ceil(size.Y)+20)
                r.height=h
                r.text.Size=UDim2.fromOffset(195,h)
                r.frame.Size=UDim2.fromOffset(429,h)
                local top=math.floor((h-30)/2)
                r.send.Position=UDim2.fromOffset(213,top)
                r.change.Position=UDim2.fromOffset(285,top)
                r.remove.Position=UDim2.fromOffset(347,top)
            end
            r.frame.Visible=true
            r.frame.Position=UDim2.fromOffset(0,y)
            r.frame.BackgroundColor3=editing==i and Color3.fromRGB(45,45,52) or Color3.fromRGB(33,33,37)
            r.send.Interactable=not sending
            y=y+r.height+8
        end
        for i=#phrases+1,#rows do rows[i].frame.Visible=false end
        list.CanvasSize=UDim2.fromOffset(0,math.max(0,y-8))
    end
    local function show(open)
        card.Visible=open
        ui.othersList.Visible=not open
    end
    button("Voltar",374,8,76,28,function() show(false) end,false,card).Name="CloseFastType"
    button("Abrir",92,8,50,28,function() show(true) end,false,row).Name="OpenFastType"
    connect(page:GetPropertyChangedSignal("Visible"),function()
        if not page.Visible and card.Visible and not collapsed then show(false) end
    end)
    refresh()
end
ui.mountFastType()
ui.settingsTab=nav("Configurações",362,"Settings")
ui.indicator=ui.surface(ui.sidebar,5,42,3,19,Color3.fromRGB(237,237,241),2)
primary = button("Iniciar TAS",14,13,216,32,function()
    if ui.tasDock and not exporting then ui.tasDock.open(false) end
end,false,parkourPage)
primary.Font=Enum.Font.GothamBold
local advancedButton=button("Avançado",234,13,216,32,function()
    if ui.tasDock and not exporting then ui.tasDock.open(true) end
end,false,parkourPage)
advancedButton.Font=Enum.Font.GothamBold
nameBox = Instance.new("TextBox")
nameBox.Size = UDim2.fromOffset(338,28)
nameBox.Position = UDim2.fromOffset(14,181)
nameBox.BackgroundColor3 = Color3.fromRGB(43,43,43)
nameBox.BackgroundTransparency=0.24
nameBox.TextColor3 = Color3.fromRGB(237,237,240)
nameBox.PlaceholderColor3 = muted
nameBox.PlaceholderText = "Nome da gravacao"
nameBox.Text = ""
nameBox.ClearTextOnFocus = false
nameBox.Font = Enum.Font.GothamMedium
nameBox.TextSize = 12
nameBox.Parent = parkourPage
nameBox.Visible=false
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-25] TAS: CONTROLES RÁPIDOS
-- [JM-DOC] Painel flutuante, ações de edição e interface de linha do tempo.
-- [JM-DOC] =============================================================
function ui.mountTasDock()
    local dock=Instance.new("Frame",gui)
    dock.Name="TASQuickControls"
    dock.AnchorPoint=Vector2.new(1,0)
    dock.Position=UDim2.new(1,320,0,86)
    dock.Size=UDim2.fromOffset(306,164)
    dock.BackgroundColor3=Color3.fromRGB(255,255,255)
    dock.BackgroundTransparency=0.17
    dock.BorderSizePixel=0
    dock.ClipsDescendants=true
    dock.Visible=false
    dock.ZIndex=52
    Instance.new("UICorner",dock).CornerRadius=UDim.new(0,12)
    local mainGradient=panel:FindFirstChildOfClass("UIGradient")
    if mainGradient then mainGradient:Clone().Parent=dock end
    local mainStroke=panel:FindFirstChildOfClass("UIStroke")
    local outline=mainStroke and mainStroke:Clone() or Instance.new("UIStroke")
    outline.Color=Color3.fromRGB(255,255,255)
    outline.Transparency=0.12
    outline.Thickness=1.5
    outline.Parent=dock
    local edge=outline:FindFirstChildOfClass("UIGradient")
    local edgeMotion
    if edge then
        edge.Rotation=0
        edgeMotion=ui.tweenService:Create(edge,TweenInfo.new(9,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1,false),{Rotation=360})
        connect(gui.Destroying,function() edgeMotion:Cancel() end)
    end
    local scale=Instance.new("UIScale",dock)
    scale.Scale=ui.scale.Scale
    local heading=label("TAS  /  CONTROLE RÁPIDO",14,8,210,24,12,Color3.fromRGB(238,238,240),dock)
    heading.Font=Enum.Font.GothamBold
    local dot=ui.surface(dock,15,36,9,9,Color3.fromRGB(140,140,150),5)
    local timer=label("00:00.000",32,28,166,26,20,Color3.fromRGB(247,247,250),dock)
    timer.Font=Enum.Font.GothamBold
    local count=label("0 frames",192,32,98,19,10,muted,dock)
    count.TextXAlignment=Enum.TextXAlignment.Right
    local hint=label("Pronto para gravar.",14,135,278,26,10,Color3.fromRGB(185,185,194),dock)
    hint.TextWrapped=true
    hint.TextTruncate=Enum.TextTruncate.None
    local running=false
    local generation=0
    local minimized=false
    local transitioning=false
    local targetSize=UDim2.fromOffset(306,164)
    local compactSize=UDim2.fromOffset(264,40)
    local body,separator,minButton,field
    local bodyPosition=UDim2.fromOffset(0,14)
    local function dockTween(obj,duration,props,channel,direction)
        if ui.tweens[channel] then ui.tweens[channel]:Cancel() end
        local tween=ui.tweenService:Create(obj,TweenInfo.new(ui.motion(duration),Enum.EasingStyle.Quart,direction or Enum.EasingDirection.Out),props)
        ui.tweens[channel]=tween
        tween:Play()
        return tween
    end
    local function clampDock()
        if running and dock.Visible and ui.tasDockDrag then
            dock.Position=ui.tasDockDrag.clamp(dock.Position)
            ui.tasDockPosition=dock.Position
        end
    end
    local function animateDock(size,duration,finish,direction)
        generation+=1
        local token=generation
        transitioning=true
        if ui.tasDockDrag then ui.tasDockDrag.stop() end
        local tween=dockTween(dock,duration,{Size=size},"tasDockSize",direction)
        tween.Completed:Once(function(playback)
            if closed or generation~=token or playback~=Enum.PlaybackState.Completed then return end
            transitioning=false
            if finish then finish() end
            if running and not minimized and dock.Size~=targetSize then
                dockTween(dock,0.23,{Size=targetSize},"tasDockSize").Completed:Once(function() clampDock() end)
            end
            clampDock()
        end)
    end
    local function setMinimized(value)
        if not running or transitioning or value==minimized then return end
        minimized=value
        minButton.Text=value and "+" or "–"
        if value then
            ui.tasStartPending=nil
            if field and field:IsFocused() then field:ReleaseFocus() end
            dockTween(body,0.25,{Position=bodyPosition+UDim2.fromOffset(0,12)},"tasDockBody")
            animateDock(compactSize,0.30,function()
                body.Visible=false
                separator.Visible=false
            end,Enum.EasingDirection.InOut)
        else
            body.Position=bodyPosition+UDim2.fromOffset(0,12)
            body.Visible=true
            separator.Visible=true
            animateDock(targetSize,0.34)
            dockTween(body,0.34,{Position=bodyPosition},"tasDockBody")
        end
    end
    local layoutState=""
    local discardUntil=0
    local noteUntil=0
    local note=""
    local currentFrames
    local rec,pause,finish,save,close,reproduce,ghostButton
    local checkpoint,restore,deleteCheckpoint,undo,redo
    local timeline,timelineFill,timelineCursor,timelineInfo,auditButton,orientationButton
    local cpMarkers={}
    local draggingTimeline=false
    local ownReplay=false
    local function isCapturing()
        return mode=="record" or mode=="paused" or mode=="step"
    end
    -- [JM-DOC] Atualiza a mensagem temporária do painel rápido.
    local function setNote(value,seconds)
        note=value
        noteUntil=os.clock()+(seconds or 3)
        hint.Text=value
    end
    local function enable(b,value)
        b.Active=value
        b.AutoButtonColor=false
        b.TextTransparency=value and 0 or 0.48
        b.BackgroundTransparency=value and 0.08 or 0.56
    end
    local segment=ui.tasSegment
    local tools={}
    local function sizeDock()
        local screen=gui.AbsoluteSize
        local factor=ui.scale.Scale
        if screen.X>0 and screen.Y>0 then
            factor=math.min(factor,(screen.X-8)/306,(screen.Y-8)/targetSize.Y.Offset)
        end
        scale.Scale=math.max(0.1,factor)
        clampDock()
    end
    connect(ui.scale:GetPropertyChangedSignal("Scale"),sizeDock)
    connect(gui:GetPropertyChangedSignal("AbsoluteSize"),sizeDock)
    local function drawRange(duration,editing,editReady,take)
        local a=segment.a
        local b=take and take.join or segment.b
        local range=tools.range
        range.Visible=editing and a~=nil and duration>0 and (not take or take.join~=nil)
        if range.Visible then
            local start=frames[a].t
            local finishTime=b and frames[b].t or start
            range.Position=UDim2.fromScale(start/duration,0)
            range.Size=UDim2.new((finishTime-start)/duration,b and 0 or 3,1,0)
            timelineInfo.Text=string.format("A  %.3f s     B  %s     •     %.3f s",start,b and string.format("%.3f s",finishTime) or "—",finishTime-start)
        end
        for _,btt in ipairs(tools.seek) do enable(btt,editReady) end
        enable(tools.markA,editReady and (ui.tasCursor or #frames)<#frames)
        enable(tools.markB,editReady and a~=nil)
        enable(tools.clear,editReady and a~=nil)
    end
    local function segmentHint(take)
        if take then
            if take.join then
                local diff=math.abs(take.delta)
                local result=diff<0.0005 and "Mesmo tempo" or string.format("%.3f s mais %s",diff,take.delta<0 and "rápido" or "lento")
                return result.." • Confira a prévia antes de usar o trecho."
            end
            if take.reason and now()<take.untilTime then return take.reason..". Tente passar por B novamente." end
            return string.format("Passe por B no sentido original • %.1f studs",take.distance or 0)
        end
        if segment.b then
            return "Gravar A–B entra em A e mantém o final depois de B."
        end
        if segment.a then return "Avance até uma parte reta e marque B para preservar o final." end
        return "Retome no fantasma ou marque A e B para preservar o final."
    end
    -- [JM-DOC] Sincroniza os controles rápidos com a sessão TAS.
    local function sync(force)
        if not running or closed then return end
        local capture=isCapturing()
        local editing=capture and ui.tasAdvanced
        local review=mode=="idle" and #frames>=2 and not activeSaveId
        local advancedIdle=ui.tasAdvanced and not capture
        local showAudit=advancedIdle and #frames>=2
        local take=segment.take
        local state=take and (take.join and "segmentReview" or "segmentRecord") or editing and ("advanced"..mode) or capture and "capture" or advancedIdle and (review and "advancedReview" or "advancedReady") or review and "review" or "ready"
        heading.Text=take and (take.join and "TAS  /  REVISAR A–B" or "TAS  /  GRAVANDO A–B") or ui.tasAdvanced and "TAS  /  AVANÇADO" or "TAS  /  CONTROLE RÁPIDO"
        if ownReplay and mode~="align" and mode~="replay" then
            ownReplay=false
            setNote(status.Text,4)
        end
        if currentFrames~=frames then
            currentFrames=frames
            if not field:IsFocused() then field.Text=nameBox.Text end
            discardUntil=0
        end
        if state~=layoutState or force or auditButton.Visible~=showAudit then
            layoutState=state
            if review and not field:IsFocused() then field.Text=nameBox.Text end
            field.Visible=review
            save.Visible=review
            field.Position=UDim2.fromOffset(14,advancedIdle and 236 or 163)
            save.Position=UDim2.fromOffset(210,advancedIdle and 236 or 163)
            local full=editing and not take and mode=="paused"
            for _,b in ipairs({checkpoint,restore,deleteCheckpoint,undo,redo,tools.markA,tools.markB,tools.clear}) do b.Visible=full end
            for _,b in ipairs(tools.seek) do b.Visible=full end
            timeline.Visible=editing and (not take or take.join~=nil)
            timelineInfo.Visible=timeline.Visible
            auditButton.Visible=showAudit
            local hintY=full and 310 or take and (take.join and 137 or 98) or editing and 171 or advancedIdle and 173 or 135
            tools.rate.Visible=ui.tasAdvanced
            tools.countdown.Visible=full
            tools.trim.Visible=full
            tools.rate.Position=UDim2.fromOffset(14,hintY)
            tools.rate.Size=UDim2.fromOffset(full and 106 or 278,29)
            if ui.tasAdvanced then hintY=hintY+35 end
            hint.Position=UDim2.fromOffset(14,hintY)
            reproduce.Visible=not editing
            ghostButton.Visible=not editing or full
            ghostButton.Position=UDim2.fromOffset(full and 14 or 156,full and 277 or 100)
            local sharedRow=full or showAudit
            orientationButton.Visible=ui.tasAdvanced and not take
            orientationButton.Position=UDim2.fromOffset(sharedRow and 156 or 14,full and 277 or 137)
            orientationButton.Size=UDim2.fromOffset(sharedRow and 136 or 278,29)
            targetSize=UDim2.fromOffset(306,14+(editing and (hintY+33) or advancedIdle and (review and 277 or 239) or review and 204 or 164))
            sizeDock()
            if not minimized and not transitioning then
                dockTween(dock,0.23,{Size=targetSize},"tasDockSize").Completed:Once(function() clampDock() end)
            end
        end
        local t=ui.ghostActive and ui.ghostElapsed or elapsed()
        local speed=ui.tasRate==0.25 and "0,25×" or ui.tasRate==0.5 and "0,5×" or "1×"
        tools.rate.Text=(tools.trim.Visible and "Câm. lenta  " or "Câmera lenta  ·  ")..speed
        tools.rate.BackgroundColor3=ui.tasRate==1 and Color3.fromRGB(48,48,48) or Color3.fromRGB(39,59,70)
        tools.rate.TextColor3=ui.tasRate==1 and Color3.fromRGB(222,222,229) or Color3.fromRGB(178,225,248)
        tools.countdown.Text="Contagem  "..ui.tasCountdown.." s"
        enable(tools.rate,not exporting and not ui.courseRunning and not ui.markerCourse and not ui.tasResume)
        timer.Text=string.format("%02d:%02d.%03d",math.floor(t/60),math.floor(t%60),math.floor(t*1000)%1000)
        count.Text=editing and (tostring(ui.tasCursor or #frames).."/"..#frames.." f") or tostring(#frames).." frames"
        local record=mode=="record" or mode=="step"
        local paused=mode=="paused" and not ui.tasResume
        local editReady=editing and paused and not ui.ghostActive and not take
        local canRecord=mode=="idle" and not exporting and not ui.ghostActive
        local hasRecording=#frames>0
        local canDiscard=hasRecording and (capture or mode=="idle") and not exporting and not ui.ghostActive and not ui.tasResume
        if not canDiscard then discardUntil=0 end
        rec.Text=ui.tasStartPending and "Aguarde" or hasRecording and (discardUntil>os.clock() and "Confirmar" or "Descartar") or "Novo"
        rec.BackgroundColor3=hasRecording and Color3.fromRGB(89,42,46) or Color3.fromRGB(48,48,48)
        rec.TextColor3=hasRecording and Color3.fromRGB(255,207,210) or Color3.fromRGB(237,237,240)
        local canEdit=ui.tasAdvanced and canRecord and #frames>=2
        pause.Text=canEdit and "Editar" or paused and "Retomar" or "Pausar"
        local cursor=ui.tasCursor or #frames
        enable(tools.trim,editReady and cursor>1 and cursor<#frames)
        enable(tools.countdown,editReady)
        if paused and editing then
            if segment.b then pause.Text="Gravar A–B"
            elseif segment.a then pause.Text="De A ao fim"
            elseif cursor<#frames then pause.Text="Daqui ao fim" end
        end
        local canEnter=editing and paused and ui.ghostActive and not segment.a and not take and not exporting
        if canEnter then pause.Text="Entrar" end
        if ui.tasResume then pause.Text="Cancelar" end
        finish.Text="Finalizar"
        enable(undo,editReady and #ui.tasHistory.undo>0)
        enable(redo,editReady and #ui.tasHistory.redo>0)
        enable(checkpoint,editReady)
        enable(restore,editReady and #savestates>0)
        enable(deleteCheckpoint,editReady and #savestates>0)
        checkpoint.Text="Marco ("..#savestates..")"
        timeline.Active=editReady and #frames>1
        timelineInfo.Text=string.format("TIMELINE   %.2f / %.2fs",t,#frames>0 and frames[#frames].t or 0)
        local duration=#frames>0 and frames[#frames].t or 0
        local progress=duration>0 and math.clamp(t/duration,0,1) or 0
        drawRange(duration,editing,editReady,take)
        timelineFill.Size=UDim2.fromScale(progress,1)
        timelineCursor.Position=UDim2.fromScale(progress,0.5)
        for i,m in ipairs(cpMarkers) do
            local index=savestates[#savestates-#cpMarkers+i]
            local frame=type(index)=="number" and frames[index]
            m.Visible=editing and frame~=nil and frame~=false and duration>0
            if m.Visible then m.Position=UDim2.fromScale(math.clamp(frame.t/duration,0,1),1) end
        end
        enable(auditButton,showAudit and mode=="idle" and not ui.ghostActive)
        enable(rec,not ui.tasStartPending and (canDiscard or (canRecord and not hasRecording)))
        enable(pause,canEnter or canEdit or ((record or paused) and not exporting and not ui.ghostActive))
        enable(finish,capture and not exporting and not ui.ghostActive and not ui.tasResume)
        if ui.tasResume and not ui.tasResume.replay then enable(pause,true) end
        if take then
            rec.Text="Voltar a A"
            pause.Text=ui.ghostActive and "Parar prévia" or "Ver trecho"
            finish.Text="Usar trecho"
            enable(rec,true)
            enable(pause,take.join~=nil)
            enable(finish,take.join~=nil and not ui.ghostActive)
        end
        local ready,reason,why=nearStart()
        local busy=mode=="align" or mode=="replay"
        local unavailable=why=="invalid" and "Início inválido" or why=="height" and "Ajuste a altura" or why=="distance" and "Aproxime-se" or "Aguarde"
        reproduce.Text=ownReplay and busy and "Parar" or (#frames>=2 and mode=="idle" and not ready and unavailable or "Reproduzir")
        ghostButton.Text=ui.ghostActive and "Parar prévia" or segment.b and "Ver trecho"
            or editing and (cursor==#frames and "Ver final" or "Ver daqui") or "Fantasma"
        enable(reproduce,not exporting and not ui.ghostActive and ((ownReplay and busy) or (mode=="idle" and #frames>=2 and ready)))
        enable(ghostButton,not exporting and not ui.tasResume and #frames>=2 and (mode=="idle" or (editing and paused)))
        enable(close,not capture and not exporting and not ownReplay)
        enable(save,review and not exporting and not ui.ghostActive)
        save.Text=exporting and "Salvando..." or "Salvar"
        local color=record and Color3.fromRGB(245,94,100) or paused and Color3.fromRGB(240,189,94) or review and Color3.fromRGB(119,221,149) or Color3.fromRGB(139,139,149)
        dot.BackgroundColor3=color
        if ui.tasResume then hint.Text=status.Text
        elseif ui.tasStartPending then hint.Text="Verificando posição inicial..."
        elseif canEnter then hint.Text="Entrar retoma deste instante após a contagem."
        elseif take and ui.ghostActive then hint.Text="Prévia do novo trecho e das duas emendas."
        elseif take then hint.Text=segmentHint(take)
        elseif os.clock()<noteUntil then hint.Text=note
        elseif record then hint.Text=editing and "Pause para marcar o trecho que quer refazer." or "Gravando seu percurso..."
        elseif ui.ghostActive then hint.Text="Fantasma reproduzindo | Personagem livre."
        elseif paused then hint.Text=ui.tasAdvanced and segmentHint() or "Pausado."
        elseif mode=="align" or mode=="replay" then hint.Text=status.Text
        elseif #frames>=2 and not ready then hint.Text=reason
        elseif review then hint.Text=ui.tasAdvanced and "Gravação pronta | Edite ou salve." or "Gravação pronta."
        elseif activeSaveId then hint.Text=ui.tasAdvanced and "Gravação salva | Editar preserva o original." or "Gravação carregada."
        else hint.Text="Pronto para gravar." end
    end
    local function hide()
        if not running or transitioning then return end
        if isCapturing() or exporting or ownReplay then
            setNote("Finalize a atividade antes de fechar.")
            return
        end
        if field:IsFocused() then field:ReleaseFocus() end
        ui.stopGhost(true)
        ui.tasRate=1
        draggingTimeline=false
        discardUntil=0
        if ui.markerOwner=="tas" then clearMarker() end
        ui.tasStartPending=nil
        running=false
        dockTween(body,0.24,{Position=bodyPosition+UDim2.fromOffset(0,14)},"tasDockBody")
        dockTween(dock,0.24,{BackgroundTransparency=1},"tasDockFade")
        dockTween(outline,0.24,{Transparency=1},"tasDockBorder")
        dockTween(heading,0.20,{TextTransparency=1},"tasDockTitle")
        animateDock(UDim2.fromOffset(264,0),0.28,function()
            dock.Visible=false
            if edgeMotion then edgeMotion:Pause() end
            minimized=false
            minButton.Text="–"
            body.Visible=true
            separator.Visible=true
            body.Position=bodyPosition
        end,Enum.EasingDirection.InOut)
    end
    close=button("×",270,7,26,26,hide,false,dock)
    close.Name="TASWindowClose"
    close.TextSize=19
    close.Position=UDim2.new(1,-36,0,7)
    minButton=button("–",240,7,26,26,function() setMinimized(not minimized) end,false,dock)
    minButton.Name="TASWindowMinimize"
    minButton.TextSize=18
    minButton.Position=UDim2.new(1,-66,0,7)
    local function styleChrome(btn,channel)
        btn.BackgroundColor3=Color3.fromRGB(34,34,36)
        btn.BackgroundTransparency=0.18
        btn.Font=Enum.Font.GothamBold
        btn.AutoButtonColor=false
        local corner=btn:FindFirstChildOfClass("UICorner")
        if corner then corner.CornerRadius=UDim.new(0,8) end
        connect(btn.MouseEnter,function() ui.tween(btn,0.13,{BackgroundColor3=Color3.fromRGB(59,59,62)},channel) end)
        connect(btn.MouseLeave,function() ui.tween(btn,0.13,{BackgroundColor3=Color3.fromRGB(34,34,36)},channel) end)
    end
    styleChrome(close,"tasCloseHover")
    styleChrome(minButton,"tasMinHover")
    -- O clique pode cair entre a atualização da física e a do Humanoid.
    -- Revalida pelo Heartbeat do painel, sem tarefas paralelas nem tempo extra no TAS.
    local function checkNewRecording()
        local request=ui.tasStartPending
        if not request then return end
        ui.tasStartPending=nil
        if closed or not running or minimized or ui.hidden or not gui.Parent
            or mode~="idle" or exporting or ui.ghostActive or ui.tasResume or ui.tasPrompt
            or request.frames~=frames or #frames>0 or request.advanced~=ui.tasAdvanced then return end
        local problem,retry
        if root~=request.root or hum~=request.hum or not validCharacter() or hum.Parent~=root.Parent then
            problem="Personagem indisponível."
        elseif now()>request.deadline then
            problem=request.reason or "Tente iniciar a gravação novamente."
        else
            problem,retry=startRecord()
        end
        if retry then
            request.reason=problem
            ui.tasStartPending=request
        elseif problem then
            setStatus(problem)
            setNote(problem,4)
        else
            noteUntil=0
        end
    end
    rec=button("Novo",14,63,88,29,function()
        if segment.take then
            segment.resolve(false)
            setNote(status.Text)
            sync(true)
            return
        end
        if ui.tasStartPending or exporting or ui.ghostActive or ui.tasResume or (mode~="idle" and not isCapturing()) then return end
        if #frames>0 then
            if os.clock()>=discardUntil then
                discardUntil=os.clock()+5
                setNote("Clique em Confirmar para descartar a gravação atual.",5)
                sync()
                return
            end
            discardUntil=0
            if field:IsFocused() then field:ReleaseFocus() end
            draggingTimeline=false
            if ui.tasDiscardRecording() then
                field.Text=""
                setNote("Gravação descartada.",3)
            end
            sync(true)
            return
        end
        discardUntil=0
        noteUntil=0
        if field:IsFocused() then field:ReleaseFocus() end
        if not character() then
            setStatus("Personagem indisponível.")
            setNote(status.Text,4)
            return
        end
        ui.tasStartPending={root=root,hum=hum,frames=frames,advanced=ui.tasAdvanced,deadline=now()+0.30}
        checkNewRecording()
        sync()
    end,false,dock)
    rec.BackgroundColor3=Color3.fromRGB(89,42,46)
    rec.TextColor3=Color3.fromRGB(255,207,210)
    local function preview()
        if ui.ghostActive then
            ui.stopGhost(true)
            if mode=="paused" then ui.showTimelinePreview(ui.tasCursor or #frames) end
            setNote("Prévia encerrada.")
        else
            local last=segment.take and segment.take.join or segment.b
            local from=mode=="paused" and (segment.a or ui.tasCursor) or nil
            local ok,reason=ui.startGhost(ui.tasAdvanced and ui.tasRate or 1,nil,segment.a,last,from)
            setNote(reason,ok and 2 or 4)
        end
        sync()
    end
    pause=button("Pausar",108,63,88,29,function()
        if segment.take then
            if segment.take.join then preview() end
            return
        end
        if ui.tasResume then
            if not ui.tasResume.replay then
                ui.cancelTasResume("Retomada cancelada. Gravação mantida.")
                setNote(status.Text)
                sync()
            end
            return
        end
        if ui.ghostActive then
            if mode~="paused" or not ui.tasAdvanced or segment.a or exporting then return end
            -- Congela o tempo visto, antes que stopGhost zere o relógio da prévia.
            local at=ui.ghostElapsed
            ui.stopGhost(true)
            ui.tasSeekTime(at,true)
            resumeRecord()
            noteUntil=0
            if not ui.tasResume then
                ui.showTimelinePreview(ui.tasCursor or #frames)
                setNote(status.Text,4)
            end
            sync()
            return
        end
        if mode=="idle" and ui.tasAdvanced and #frames>=2 and not exporting and not ui.ghostActive then
            if field.Visible then nameBox.Text=field.Text end
            if field:IsFocused() then field:ReleaseFocus() end
            disableQTE()
            local ok=ui.tasEditRecording()
            noteUntil=0
            if not ok then setNote(status.Text,4) end
            sync(true)
        elseif mode=="record" or mode=="paused" then
            local wasPaused=mode=="paused"
            togglePause()
            noteUntil=0
            if wasPaused and mode=="paused" and ui.tasAdvanced and not ui.tasResume then setNote(status.Text,4) end
            sync()
        end
    end,false,dock)
    finish=button("Finalizar",202,63,90,29,function()
        if not isCapturing() or ui.tasResume or ui.ghostActive then return end
        if segment.take then
            if segment.take.join then
                segment.resolve(true)
                setNote(status.Text,4)
                sync(true)
            end
            return
        end
        stop()
        noteUntil=0
        if ui.tasAdvanced and #frames>=2 then
            local audit=ui.tasAudit()
            setNote(audit.first and ("Revisar: "..audit.gaps.." intervalos longos, "..audit.motion.." deslocamentos suspeitos.") or "Gravação concluída | Nenhuma anomalia sinalizada.",5)
        end
        field.Text=nameBox.Text
        sync()
    end,false,dock)
    timelineInfo=label("TIMELINE",14,96,278,15,9,muted,dock)
    timeline=Instance.new("TextButton",dock)
    timeline.Position=UDim2.fromOffset(14,114)
    timeline.Size=UDim2.fromOffset(278,15)
    timeline.Text=""
    timeline.AutoButtonColor=false
    timeline.BackgroundColor3=Color3.fromRGB(42,42,47)
    timeline.BorderSizePixel=0
    timeline.ClipsDescendants=false
    Instance.new("UICorner",timeline).CornerRadius=UDim.new(0,4)
    timelineFill=ui.surface(timeline,0,0,0,15,Color3.fromRGB(79,79,82),4)
    for i=1,21 do
        local tick=Instance.new("Frame",timeline)
        tick.AnchorPoint=Vector2.new(0.5,0.5)
        tick.Position=UDim2.fromScale((i-1)/20,0.5)
        tick.Size=UDim2.fromOffset(1,i%5==1 and 11 or 5)
        tick.BackgroundColor3=Color3.fromRGB(147,147,151)
        tick.BackgroundTransparency=0.35
        tick.BorderSizePixel=0
    end
    for i=1,32 do
        local m=ui.surface(timeline,0,0,3,6,Color3.fromRGB(230,186,105),1)
        m.AnchorPoint=Vector2.new(0.5,1)
        m.Visible=false
        cpMarkers[i]=m
    end
    tools.range=ui.surface(timeline,0,0,0,15,Color3.fromRGB(211,171,102),3)
    tools.range.BackgroundTransparency=0.34
    tools.range.Visible=false
    local function editorButton(text,x,y,w,action)
        local b=button(text,x,y,w,29,function()
            if mode~="paused" or ui.tasResume or ui.ghostActive or segment.take then return end
            draggingTimeline=false
            noteUntil=0
            local message=action()
            if message then setNote(message,3) end
            sync()
        end,false,dock)
        b.TextSize=11
        b.Visible=false
        return b
    end
    tools.rate=button("Câmera lenta",14,310,106,29,function()
        if not running or not ui.tasAdvanced or exporting or ui.tasResume or ui.markerCourse or ui.courseRunning then return end
        ui.setTasRate(ui.tasRate==1 and 0.5 or ui.tasRate==0.5 and 0.25 or 1)
        setNote(ui.tasRate==1 and "Velocidade normal." or "Grave mais devagar. O arquivo mantém o tempo do percurso.",2.5)
        sync()
    end,false,dock)
    tools.rate.Name="TASSlowMotion"
    tools.rate.TextSize=11
    tools.countdown=editorButton("Contagem",126,310,90,function()
        ui.tasCountdown=ui.tasCountdown==1 and 3 or ui.tasCountdown-1
        return "Tempo para preparar o movimento antes de retomar."
    end)
    tools.countdown.Name="TASCountdown"
    tools.trim=editorButton("Cortar fim",222,310,70,ui.trimTasEnd)
    tools.trim.Name="TASTrimEnd"
    tools.seek={
        editorButton("−0,5 s",14,137,51,function() ui.tasSeekRelative(-0.5) end),
        editorButton("−1 f",70,137,44,rewind),
        editorButton("Perto de mim",119,137,68,segment.nearest),
        editorButton("+1 f",192,137,44,ui.tasForward),
        editorButton("+0,5 s",241,137,51,function() ui.tasSeekRelative(0.5) end)
    }
    tools.seek[3].TextSize=10
    tools.markA=editorButton("Marcar A",14,172,88,function() return segment.mark("a") end)
    tools.markB=editorButton("Marcar B",108,172,88,function() return segment.mark("b") end)
    tools.clear=editorButton("Limpar A–B",202,172,90,segment.clear)
    timelineCursor=ui.surface(timeline,0,0,3,21,Color3.fromRGB(234,234,234),2)
    timelineCursor.AnchorPoint=Vector2.new(0.5,0.5)
    timelineCursor.Position=UDim2.fromScale(0,0.5)
    local UIS=game:GetService("UserInputService")
    -- [JM-DOC] Converte posição do ponteiro em seleção temporal.
    local function seekPointer(x)
        if not running or not ui.tasAdvanced or mode~="paused" or ui.tasResume or ui.ghostActive or segment.take or #frames<2 then return end
        local ratio=math.clamp((x-timeline.AbsolutePosition.X)/math.max(1,timeline.AbsoluteSize.X),0,1)
        ui.tasSeekTime(ratio*frames[#frames].t,true)
        noteUntil=0
        sync()
    end
    connect(timeline.InputBegan,function(input)
        if mode~="paused" or ui.tasResume or ui.ghostActive or segment.take or not ui.tasAdvanced then return end
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            draggingTimeline=input
            seekPointer(input.Position.X)
        end
    end)
    connect(UIS.InputChanged,function(input)
        if draggingTimeline and (draggingTimeline==input or (draggingTimeline.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then seekPointer(input.Position.X) end
    end)
    connect(UIS.InputEnded,function(input)
        if draggingTimeline==input or input.UserInputType==Enum.UserInputType.MouseButton1 then draggingTimeline=false end
    end)
    checkpoint=button("Marco (0)",14,207,88,29,function()
        if mode=="paused" and not segment.take and not ui.tasResume and not ui.ghostActive then saveState(); setNote(status.Text); sync() end
    end,false,dock)
    restore=button("Ir ao marco",108,207,88,29,function()
        if mode=="paused" and not segment.take and not ui.tasResume and not ui.ghostActive then ui.tasCheckpoint(); setNote(status.Text); sync() end
    end,false,dock)
    deleteCheckpoint=button("Excluir marco",202,207,90,29,function()
        if mode=="paused" and not segment.take and not ui.tasResume and not ui.ghostActive then removeState(); setNote(status.Text); sync() end
    end,false,dock)
    undo=button("Desfazer",14,242,136,29,function()
        if mode=="paused" and not ui.tasResume then ui.applyTasHistory(false); setNote(status.Text); sync() end
    end,false,dock)
    redo=button("Refazer",156,242,136,29,function()
        if mode=="paused" and not ui.tasResume then ui.applyTasHistory(true); setNote(status.Text); sync() end
    end,false,dock)
    for _,b in ipairs({checkpoint,restore,deleteCheckpoint,undo,redo,timeline,timelineInfo}) do b.Visible=false end
    reproduce=button("Reproduzir",14,100,136,29,function()
        if exporting or ui.ghostActive then return end
        if ownReplay and (mode=="align" or mode=="replay") then
            stop()
            ownReplay=false
            setNote("Reprodução interrompida.")
            sync()
            return
        end
        if mode~="idle" or #frames<2 then return end
        local ready,reason=nearStart()
        if not ready then
            showMarker()
            setNote(reason,3)
            return
        end
        if ui.cancelCourseSelection then ui.cancelCourseSelection() end
        ui.markerCourse=nil
        disableQTE()
        local ok,err=pcall(play)
        ownReplay=mode=="align" or mode=="replay"
        if not ok then
            warn("[TAS] "..tostring(err))
            if ownReplay then pcall(stop) end
            ownReplay=false
            setNote("Erro ao iniciar. Confira o console.",4)
        elseif not ownReplay then setNote(status.Text,4)
        else noteUntil=0 end
        sync()
    end,false,dock)
    ghostButton=button("Fantasma",156,100,136,29,function()
        if ui.tasResume or exporting or (mode~="idle" and not (mode=="paused" and ui.tasAdvanced)) then return end
        preview()
    end,false,dock)
    ghostButton.BackgroundColor3=Color3.fromRGB(39,59,70)
    ghostButton.TextColor3=Color3.fromRGB(178,225,248)
    auditButton=button("Verificar",14,137,136,29,function()
        if mode~="idle" or #frames<2 then return end
        local audit=ui.tasAudit()
        setNote(audit.first and ("Sinalizados: "..audit.gaps.." intervalos e "..audit.motion.." movimentos. Primeiro: frame "..audit.first) or "Nenhuma anomalia sinalizada.",6)
        sync()
    end,false,dock)
    auditButton.TextSize=12
    auditButton.Visible=false
    orientationButton=button("Orientação",14,137,278,29,function()
        if running and ui.tasAdvanced and ui.orientationDock then ui.orientationDock.open() end
    end,false,dock)
    orientationButton.Visible=false
    field=Instance.new("TextBox",dock)
    field.Name="QuickRecordingName"
    field.Position=UDim2.fromOffset(14,163)
    field.Size=UDim2.fromOffset(190,28)
    field.BackgroundColor3=Color3.fromRGB(43,43,47)
    field.BackgroundTransparency=0.08
    field.BorderSizePixel=0
    field.TextColor3=Color3.fromRGB(241,241,245)
    field.PlaceholderColor3=Color3.fromRGB(160,160,170)
    field.PlaceholderText="Nome da gravação"
    field.Text=""
    field.ClearTextOnFocus=false
    field.Font=Enum.Font.GothamMedium
    field.TextSize=12
    field.TextTruncate=Enum.TextTruncate.AtEnd
    field.Visible=false
    Instance.new("UICorner",field).CornerRadius=UDim.new(0,7)
    save=button("Salvar",210,163,82,28,function()
        if mode~="idle" or exporting or ui.ghostActive or #frames<2 or activeSaveId then return end
        if field:IsFocused() then field:ReleaseFocus() end
        nameBox.Text=field.Text
        local ok=saveRecording()
        if ok then setNote("Gravação salva no PC.",4) else setNote(status.Text,4) end
        sync()
    end,true,dock)
    save.Visible=false
    connect(field.FocusLost,function() if mode=="idle" and not activeSaveId then nameBox.Text=field.Text end end)
    -- Mantém as posições dos controles existentes dentro de um corpo animável.
    body=Instance.new("Frame",dock)
    body.Name="TASWindowContent"
    body.BackgroundTransparency=1
    body.BorderSizePixel=0
    body.Position=bodyPosition
    body.Size=UDim2.new(1,0,1,-14)
    body.ZIndex=53
    for _,child in ipairs(dock:GetChildren()) do
        if child:IsA("GuiObject") and child~=body and child~=heading and child~=close and child~=minButton then
            child.Parent=body
        end
    end
    heading.Size=UDim2.new(1,-86,0,24)
    separator=ui.surface(dock,10,36,286,1,Color3.fromRGB(43,43,47))
    separator.Size=UDim2.new(1,-20,0,1)
    for _,obj in ipairs(dock:GetDescendants()) do
        if obj:IsA("GuiObject") then obj.ZIndex=53 end
    end
    close.ZIndex=55
    minButton.ZIndex=55
    for _,obj in ipairs(timeline:GetDescendants()) do
        if obj:IsA("GuiObject") then obj.ZIndex=54 end
    end
    tools.range.ZIndex=55
    timelineCursor.ZIndex=56
    do
        local handle=Instance.new("Frame",dock)
        handle.Name="WindowDragHandle"
        handle.Position=UDim2.fromOffset(8,3)
        handle.Size=UDim2.new(1,-79,0,32)
        handle.BackgroundTransparency=1
        handle.BorderSizePixel=0
        handle.ZIndex=54
        ui.tasDockDrag=ui.makeWindowDraggable(dock,handle,nil,function() return running and not transitioning end,function(position)
            ui.tasDockPosition=position
        end)
    end
    ui.tasDock={}
    -- [JM-DOC] Consulta se o painel de controles rápidos está aberto.
    function ui.tasDock.isOpen()
        return running
    end
    -- [JM-DOC] Abre o painel de controles rápidos.
    function ui.tasDock.open(advanced)
        if closed or transitioning then return end
        if mode=="idle" and not exporting and not ui.ghostActive then
            ui.tasAdvanced=advanced==true
            if not ui.tasAdvanced then ui.tasRate=1 end
        elseif advanced~=nil and ui.tasAdvanced~=(advanced==true) then
            setNote("Finalize a atividade para trocar de modo.",3)
        end
        local wasOpen=running
        running=true
        if ui.cancelCourseSelection then ui.cancelCourseSelection() end
        -- Libera só a prévia automática em memória. O arquivo salvo fica na biblioteca.
        if not wasOpen and ui.autoPreviewId and activeSaveId==ui.autoPreviewId
            and mode=="idle" and not ui.draftBusy() and not ui.ghostActive then
            if ui.tasDiscardRecording() then
                ui.autoPreviewId=nil
                setStatus("Pronto para gravar")
            end
        end
        if mode=="idle" and #frames>=2 and not ui.markerCourse and not marker then showMarker() end
        if not wasOpen then
            minimized=false
            minButton.Text="–"
            transitioning=true
            sync(true)
            dock.Size=compactSize
            body.Visible=true
            separator.Visible=true
            body.Position=bodyPosition+UDim2.fromOffset(0,14)
            dock.BackgroundTransparency=1
            outline.Transparency=1
            heading.TextTransparency=1
            dock.Visible=true
            dock.Position=ui.tasDockDrag.clamp(ui.tasDockPosition or UDim2.new(1,-14,0,86))
            if edgeMotion then edgeMotion:Play() end
            animateDock(targetSize,0.36)
            dockTween(body,0.36,{Position=bodyPosition},"tasDockBody")
            dockTween(dock,0.25,{BackgroundTransparency=0.17},"tasDockFade")
            dockTween(outline,0.25,{Transparency=0.12},"tasDockBorder")
            dockTween(heading,0.22,{TextTransparency=0},"tasDockTitle")
        else
            sync(true)
            if minimized then setMinimized(false) end
        end
        ui.minimize()
    end
    local nextRefresh=0
    connect(RunService.Heartbeat,function()
        if not running or closed then return end
        if ui.tasStartPending then
            checkNewRecording()
            if not ui.tasStartPending then nextRefresh=0 end
        end
        local t=os.clock()
        if t>=nextRefresh then
            nextRefresh=t+0.08
            sync()
        end
        dot.BackgroundTransparency=(mode=="record" or mode=="step") and (0.18+0.18*math.sin(t*5)) or 0
    end)
end
ui.mountTasDock()
local libraryPanel = Instance.new("ScrollingFrame",parkourPage)
libraryPanel.Position = UDim2.fromOffset(14,110)
libraryPanel.Size = UDim2.fromOffset(436,166)
libraryPanel.BackgroundTransparency = 1
libraryPanel.BorderSizePixel = 0
libraryPanel.ScrollBarThickness = 3
libraryPanel.ScrollBarImageColor3=Color3.fromRGB(105,105,110)
libraryPanel.ScrollBarImageTransparency=0.25
libraryPanel.CanvasSize = UDim2.fromOffset(0,0)
libraryPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
libraryPanel.ScrollingDirection = Enum.ScrollingDirection.Y
libraryPanel.Visible = true
local layout = Instance.new("UIListLayout",libraryPanel)
layout.Padding = UDim.new(0,6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
local libraryPadding=Instance.new("UIPadding",libraryPanel)
libraryPadding.PaddingTop=UDim.new(0,2)
libraryPadding.PaddingBottom=UDim.new(0,2)
libraryPadding.PaddingLeft=UDim.new(0,2)
libraryPadding.PaddingRight=UDim.new(0,2)
do
    local search=Instance.new("TextBox",parkourPage)
    search.Name="SearchRecordings"
    search.Position=UDim2.fromOffset(14,77)
    search.Size=UDim2.fromOffset(330,26)
    search.BackgroundColor3=Color3.fromRGB(39,39,43)
    search.BorderSizePixel=0
    search.Font=Enum.Font.GothamMedium
    search.TextColor3=Color3.fromRGB(237,237,240)
    search.PlaceholderColor3=muted
    search.PlaceholderText="Buscar gravação por nome"
    search.ClearTextOnFocus=false
    search.TextXAlignment=Enum.TextXAlignment.Left
    search.TextSize=12
    search.Text=""
    Instance.new("UICorner",search).CornerRadius=UDim.new(0,7)
    Instance.new("UIPadding",search).PaddingLeft=UDim.new(0,9)
    local empty=label("Nenhuma gravação encontrada",16,120,425,22,12,muted,parkourPage)
    empty.Visible=false
    ui.libraryRows={}
    local accents={}
    for _,pair in ipairs({{"áàãâäÁÀÃÂÄ","a"},{"éêèÉÊÈ","e"},{"íìÍÌ","i"},{"óòôõÓÒÔÕ","o"},{"úüÚÜ","u"},{"çÇ","c"}}) do
        for ch in pair[1]:gmatch("\195[\128-\191]") do accents[ch]=pair[2] end
    end
    local function normalizeName(s)
        return (s:lower():gsub("\195[\128-\191]",accents))
    end
    function ui.filterLibrary()
        local query=normalizeName(search.Text:match("^%s*(.-)%s*$"))
        local matches=0
        for _,entry in ipairs(ui.libraryRows) do
            local visible=query=="" or entry.key:find(query,1,true)~=nil
            entry.row.Visible=visible
            if visible then matches=matches+1 end
        end
        empty.Visible=matches==0 and #ui.libraryRows>0
    end
    function ui.addLibraryRow(row,name)
        ui.libraryRows[#ui.libraryRows+1]={row=row,key=normalizeName(name)}
    end
    connect(search:GetPropertyChangedSignal("Text"),function()
        libraryPanel.CanvasPosition=Vector2.zero
        ui.filterLibrary()
    end)
    libraryButton=button("Atualizar",350,77,100,26,function()
        if closed or mode~="idle" or exporting or ui.tasPrompt then return end
        refreshLibrary(true)
    end,false,parkourPage)
end
local rowConnections={}
connect(gui.Destroying,function() for _,c in ipairs(rowConnections) do c:Disconnect() end end)
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-26] TAS: BIBLIOTECA
-- [JM-DOC] Lista de gravações, elementos de cada linha e atualização dos metadados.
-- [JM-DOC] =============================================================
-- [JM-DOC] Cria o botão associado a uma linha da biblioteca.
local function rowButton(parent,text,x,y,w,h,callback)
    local b=Instance.new("TextButton")
    b.Position=UDim2.fromOffset(x,y)
    b.Size=UDim2.fromOffset(w,h)
    b.BackgroundColor3=Color3.fromRGB(48,48,48)
    b.BackgroundTransparency=0.24
    b.BorderSizePixel=0
    b.TextColor3=Color3.fromRGB(237,237,240)
    b.TextSize=12
    b.Font=Enum.Font.GothamBold
    b.Text=text
    b.Modal=false
    b.Parent=parent
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,7)
    rowConnections[#rowConnections+1]=b.Activated:Connect(callback)
    return b
end
-- A listagem detecta inclusões e exclusões. Atualizar também relê arquivos editados fora do menu.
refreshLibrary = function(force)
    if force then ui.libraryIndex={} end
    table.clear(ui.libraryRows)
    if closed then return end
    ui.tasLibraryPending=false
    for _,c in ipairs(rowConnections) do c:Disconnect() end
    rowConnections={}
    for _,obj in ipairs(libraryPanel:GetChildren()) do if obj~=layout and obj~=libraryPadding then obj:Destroy() end end
    local entries={}
    local ok,err=pcall(function()
        ensureStore()
        local kept={}
        for _,path in ipairs(listfiles(STORE)) do
            local id=tostring(path):match("([^/\\]+)%.json$")
            if validId(id) then
                if ui.libraryIndex[id]==nil then
                    local readOk,data=pcall(readRun,id)
                    if readOk then ui.indexRun(data) else warn("[TAS] Arquivo inválido: "..id) end
                end
                local meta=ui.libraryIndex[id]
                kept[id]=meta
                if meta then entries[#entries+1]=meta end
            end
        end
        ui.libraryIndex=kept
    end)
    table.sort(entries,function(a,b) if a.createdAt==b.createdAt then return a.id>b.id end return a.createdAt>b.createdAt end)
    if ui.slotLibrary then ui.slotLibrary(entries,ok) end
    if not ok or #entries==0 then
        ui.filterLibrary()
        local empty=label(not ok and "Armazenamento indisponível" or "Nenhuma gravação neste mapa",0,0,431,42,11,muted,libraryPanel)
        empty.TextXAlignment=Enum.TextXAlignment.Center
        if not ok then warn("[EB] "..tostring(err)) end
        return
    end
    for i,item in ipairs(entries) do
        local row=ui.surface(libraryPanel,0,0,431,74,Color3.fromRGB(26,26,26),8,false)
        ui.addLibraryRow(row,item.name)
        row.BackgroundTransparency=1
        row.Size=UDim2.new(1,-5,0,74)
        row.LayoutOrder=i
        local recordingTitle=label((activeSaveId==item.id and "• " or "")..item.name,10,6,381,22,12,nil,row)
        recordingTitle.Font=Enum.Font.GothamBold
        recordingTitle.TextTruncate=Enum.TextTruncate.AtEnd
        local info=Instance.new("TextButton",row)
        info.Name="RecordingInfo"
        info.Position=UDim2.fromOffset(398,7)
        info.Size=UDim2.fromOffset(22,20)
        info.BackgroundTransparency=1
        info.BorderSizePixel=0
        info.Text=""
        info.AutoButtonColor=false
        info.ZIndex=row.ZIndex+2
        local symbol=Instance.new("Frame",info)
        symbol.AnchorPoint=Vector2.new(0.5,0.5)
        symbol.Position=UDim2.fromScale(0.5,0.5)
        symbol.Size=UDim2.fromOffset(13,13)
        symbol.BackgroundTransparency=1
        symbol.BorderSizePixel=0
        symbol.ZIndex=info.ZIndex+1
        Instance.new("UICorner",symbol).CornerRadius=UDim.new(1,0)
        local dot=Instance.new("Frame",symbol)
        dot.Position=UDim2.fromOffset(5.25,2)
        dot.Size=UDim2.fromOffset(2.5,2.5)
        dot.BackgroundColor3=Color3.fromRGB(158,158,158)
        dot.BackgroundTransparency=0.28
        dot.BorderSizePixel=0
        dot.ZIndex=symbol.ZIndex+1
        Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
        local stem=Instance.new("Frame",symbol)
        stem.Position=UDim2.fromOffset(5.25,5.5)
        stem.Size=UDim2.fromOffset(2.5,5.5)
        stem.BackgroundColor3=dot.BackgroundColor3
        stem.BackgroundTransparency=0.28
        stem.BorderSizePixel=0
        stem.ZIndex=symbol.ZIndex+1
        Instance.new("UICorner",stem).CornerRadius=UDim.new(1,0)
        local details=label(string.format("%.3f s  ·  %d frames",item.duration,item.count),206,6,187,22,10,muted,row)
        details.TextXAlignment=Enum.TextXAlignment.Right
        details.ZIndex=info.ZIndex
        details.Visible=false
        do
            local over,pinned,nameOver,editingName=false,false,false,false
            local textService=game:GetService("TextService")
            local hit=Instance.new("TextButton",row)
            hit.Name="RecordingTitleEdit"
            hit.Position=UDim2.fromOffset(6,5)
            hit.BackgroundTransparency=1
            hit.BorderSizePixel=0
            hit.Text=""
            hit.AutoButtonColor=false
            hit.ZIndex=info.ZIndex
            Instance.new("UICorner",hit).CornerRadius=UDim.new(0,3)
            local hoverOutline=Instance.new("UIStroke",hit)
            hoverOutline.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
            hoverOutline.Color=Color3.fromRGB(245,245,248)
            hoverOutline.Thickness=1
            hoverOutline.Enabled=false
            local input=Instance.new("TextBox",row)
            input.Name="RecordingRenameInput"
            input.Position=UDim2.fromOffset(6,5)
            input.BackgroundTransparency=1
            input.BorderSizePixel=0
            input.TextColor3=recordingTitle.TextColor3
            input.Font=recordingTitle.Font
            input.TextSize=recordingTitle.TextSize
            input.TextXAlignment=Enum.TextXAlignment.Left
            input.ClearTextOnFocus=false
            input.MultiLine=false
            input.Text=""
            input.Visible=false
            input.ZIndex=info.ZIndex+2
            Instance.new("UICorner",input).CornerRadius=UDim.new(0,3)
            local inputOutline=Instance.new("UIStroke",input)
            inputOutline.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
            inputOutline.Color=hoverOutline.Color
            inputOutline.Thickness=1
            local pad=Instance.new("UIPadding",input)
            pad.PaddingLeft=UDim.new(0,4)
            pad.PaddingRight=UDim.new(0,4)
            -- [JM-DOC] Mede a largura de um texto para o layout.
            local function textWidth(value)
                return math.ceil(textService:GetTextSize(value,recordingTitle.TextSize,recordingTitle.Font,Vector2.new(100000,24)).X)
            end
            -- [JM-DOC] Ajusta o campo de entrada ao texto.
            local function resizeInput()
                input.Size=UDim2.fromOffset(math.clamp(textWidth(input.Text)+12,48,389),24)
            end
            local function showInfo()
                local visible=(over or pinned) and not editingName
                details.Visible=visible
                local width=visible and 194 or 381
                recordingTitle.Size=UDim2.fromOffset(width,22)
                hit.Size=UDim2.fromOffset(math.clamp(textWidth(recordingTitle.Text)+8,12,width+8),24)
                dot.BackgroundColor3=visible and Color3.fromRGB(215,215,215) or Color3.fromRGB(158,158,158)
                stem.BackgroundColor3=dot.BackgroundColor3
                dot.BackgroundTransparency=visible and 0.08 or 0.28
                stem.BackgroundTransparency=dot.BackgroundTransparency
                hoverOutline.Enabled=nameOver and not editingName
            end
            -- [JM-DOC] Alterna o estado de edição do nome.
            local function setEditing(value)
                editingName=value
                nameOver=false
                input.Visible=value
                hit.Visible=not value
                recordingTitle.Visible=not value
                showInfo()
                if value then resizeInput() end
            end
            rowConnections[#rowConnections+1]=info.MouseEnter:Connect(function() over=true; showInfo() end)
            rowConnections[#rowConnections+1]=info.MouseLeave:Connect(function() over=false; showInfo() end)
            rowConnections[#rowConnections+1]=info.Activated:Connect(function() pinned=not pinned; showInfo() end)
            rowConnections[#rowConnections+1]=hit.MouseEnter:Connect(function() nameOver=true; showInfo() end)
            rowConnections[#rowConnections+1]=hit.MouseLeave:Connect(function() nameOver=false; showInfo() end)
            rowConnections[#rowConnections+1]=hit.Activated:Connect(function()
                if closed or mode~="idle" or exporting or editingName then return end
                input.Text=item.name
                setEditing(true)
                input:CaptureFocus()
                input.CursorPosition=#input.Text+1
            end)
            rowConnections[#rowConnections+1]=input:GetPropertyChangedSignal("Text"):Connect(function()
                if editingName then resizeInput() end
            end)
            rowConnections[#rowConnections+1]=input.FocusLost:Connect(function(enterPressed,inputObject)
                if not editingName then return end
                if not enterPressed or (inputObject and inputObject.KeyCode==Enum.KeyCode.Escape) then
                    setEditing(false)
                    return
                end
                local ok,message=ui.renameRecording(item.id,input.Text)
                ui.notifyCourse("Gravação",message,ok)
                if not ok and input.Parent then
                    task.defer(function()
                        if input.Parent and editingName then input:CaptureFocus() end
                    end)
                end
            end)
            showInfo()
        end
        local function openRecording(advanced)
            ui.confirmTAS("Salvar antes de abrir “"..item.name.."”?",function(approvedDraft)
                if loadRecording(item.id,nil,nil,approvedDraft) and ui.tasDock then
                    ui.tasDock.open(advanced)
                end
            end)
        end
        rowButton(row,"Abrir TAS",10,32,133,34,function() openRecording(false) end)
        local advanced=rowButton(row,"Avançado",148,32,133,34,function() openRecording(true) end)
        advanced.BackgroundColor3=Color3.fromRGB(48,48,48)
        advanced.BackgroundTransparency=0.24
        advanced.TextColor3=Color3.fromRGB(237,237,240)
        rowButton(row,"Excluir",286,32,133,34,function()
            ui.confirmTAS("Excluir “"..item.name.."” da biblioteca?",function()
                local deleted,problem=pcall(function()
                    local path=savePath(item.id)
                    delfile(path)
                    if type(isfile)=="function" then assert(not isfile(path),"Arquivo ainda existe") end
                end)
                if deleted then
                    ui.libraryIndex[item.id]=nil
                    local current=activeSaveId==item.id
                    if current then
                        activeSaveId=nil
                        if ui.cancelCourseSelection then ui.cancelCourseSelection() end
                    end
                    for _,stack in ipairs({ui.tasHistory.undo,ui.tasHistory.redo}) do
                        for _,entry in ipairs(stack) do
                            if entry.saveId==item.id then entry.saveId=nil end
                        end
                    end
                    ui.notifyCourse("TAS",current and "Arquivo excluído. Rascunho mantido." or "Gravação excluída.",true)
                    refreshLibrary()
                else
                    ui.notifyCourse("TAS","Falha ao excluir a gravação.",false)
                    warn(problem)
                end
            end,true)
        end)
    end
    ui.filterLibrary()
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-28] CombatE: UNIVERSAL TOOLS INTEGRADO
-- [JM-DOC] Implementação integral das funções Main + Visuals do arquivo fornecido.
-- [JM-DOC] Usa interface Jamerson, sem Modal remota e sem Drawing externo.
-- [JM-DOC] =============================================================
local CombatOK,CombatErr=xpcall(function()
do
    local page=ui.CombatPage
    local UIS=game:GetService("UserInputService")
    local GuiService=game:GetService("GuiService")
    local HttpService=game:GetService("HttpService")
    local renderName="JamersonUniversalCombat_"..HttpService:GenerateGUID(false)
    local S={
        Hitbox=false,
        HitboxIndividual=ui.preferences.CombatHitboxIndividual,
        HitboxPlayer=nil,
        HitboxColor=Color3.fromHex(ui.preferences.CombatHitboxColor),
        HitboxSize=ui.preferences.CombatHitboxSize or 10,
        HeadSize=ui.preferences.CombatHitboxHeadSize or 4,
        WallCheck=ui.preferences.CombatHitboxWallCheck~=false,
        HitboxVisuals=ui.preferences.CombatHitboxVisuals,
        PlayerOverlay=ui.preferences.CombatOverlay,
        Aimbot=ui.preferences.CombatAimbot,
        ClearSight=ui.preferences.CombatClearSight,
        Nearest=ui.preferences.CombatNearest,
        IgnoreTeam=ui.preferences.CombatIgnoreTeam,
        AimbotMode=ui.preferences.CombatMode=="Toggle" and "Toggle" or "Hold",
        AimbotActive=false,
        AimPart="Head",
        AimKey=Enum.UserInputType.MouseButton2,
        MaxRange=ui.preferences.CombatMaxRange,
        TrackingFactor=ui.preferences.CombatTrackingTenths/10,
        SwitchDelay=ui.preferences.CombatSwitchDelayTenths/10,
        WindowFocused=true,
        MenuOpen=GuiService.MenuIsOpen,
        BindingKey=false,
        BindingShortcut=nil,
        DropdownOpen=false,
        LastTarget=nil,
        SelectedPlayer=nil,
        PlayerDropdownOpen=false,
        PickingPlayer=false
    }
    -- Restaurar opções salvas; a ativação momentânea nunca é gravada.
    do
        local validParts={Head=true,HumanoidRootPart=true,UpperTorso=true,LowerTorso=true,Torso=true}
        if validParts[ui.preferences.CombatPart] then
            S.AimPart=ui.preferences.CombatPart
        end
        if ui.preferences.CombatKey~="MouseButton2" then
            local ok,key=pcall(function() return Enum.KeyCode[ui.preferences.CombatKey] end)
            if ok and key and key~=Enum.KeyCode.Unknown then S.AimKey=key end
        end
        -- Restaurar a escolha somente se o jogador ainda estiver nesta sessão.
        for _,other in ipairs(Players:GetPlayers()) do
            if other~=player and tostring(other.UserId)==ui.preferences.CombatSelectedUserId then
                S.SelectedPlayer=other
                break
            end
        end
        if not S.SelectedPlayer then ui.savePreference("CombatSelectedUserId","") end
        if S.HitboxIndividual then
            for _,other in ipairs(Players:GetPlayers()) do
                if other~=player and tostring(other.UserId)==ui.preferences.CombatHitboxUserId then
                    S.HitboxPlayer=other
                    break
                end
            end
            if not S.HitboxPlayer then
                ui.savePreference("CombatHitboxUserId","")
                ui.savePreference("CombatHitboxEnabled",false)
            end
        end
    end
    local R={overlay={},connections={},choices={},toggleRows={},sliders={},shortcutRows={}}
    -- Um jogador neutro não pertence ao time, mesmo que a propriedade Team ainda esteja preenchida.
    function R.canTarget(other)
        if not other or other==player or other.Parent~=Players then return false end
        return not S.IgnoreTeam or player.Neutral or other.Neutral or player.Team==nil or player.Team~=other.Team
    end
    local shortcuts={
        {id="Aimbot",title="Ativar / desativar Aimbot",pref="CombatAimToggleKey"},
        {id="PlayerOverlay",title="Ativar / desativar Overlay",pref="CombatOverlayToggleKey"},
        {id="Pick",title="Escolher Player",pref="CombatPickKey"},
        {id="Nearest",title="Jogador mais perto",pref="CombatNearestKey"},
        {id="IgnoreTeam",title="Ignorar time",pref="CombatIgnoreTeamKey"},
        {id="Hitbox",title="Ativar / desativar Hitbox",pref="CombatHitboxToggleKey",Hitbox=true},
        {id="HitboxPanel",title="Mostrar / ocultar painel",pref="CombatHitboxPanelKey",Hitbox=true},
        {id="HitboxIndividual",title="Jogador individual",pref="CombatHitboxIndividualKey",Hitbox=true},
        {id="HitboxPlayers",title="Abrir / fechar lista de jogadores",pref="CombatHitboxPlayersKey",Hitbox=true},
        {id="HitboxNext",title="Próximo jogador",pref="CombatHitboxNextKey",Hitbox=true},
        {id="HitboxAll",title="Selecionar todos",pref="CombatHitboxAllKey",Hitbox=true},
        {id="HitboxColor",title="Abrir / fechar cor do Visuals",pref="CombatHitboxColorKey",Hitbox=true},
        {id="HitboxVisuals",title="Ativar / desativar Visuals",pref="CombatHitboxVisualsKey",Hitbox=true},
        {id="HitboxPart",title="Próxima parte da Hitbox",pref="CombatHitboxPartKey",Hitbox=true}
    }
    local shortcutKeys={}
    local reservedKeys={G=true,Escape=true,Backspace=true,Unknown=true}
    for _,entry in ipairs(shortcuts) do
        local name=ui.preferences[entry.pref]
        local ok,key=pcall(function() return Enum.KeyCode[name] end)
        if ok and key and not reservedKeys[key.Name] and key.Name~=ui.preferences.menuKey and key.Name~=ui.preferences.hideKey and key~=S.AimKey then
            local duplicate=false
            for _,existing in pairs(shortcutKeys) do if existing==key then duplicate=true; break end end
            if not duplicate then shortcutKeys[entry.id]=key end
        end
    end
    local ink=Color3.fromRGB(238,238,240)
    local dim=Color3.fromRGB(157,157,165)
    local cardBg=Color3.fromRGB(26,26,26)
    local rowBg=Color3.fromRGB(36,36,40)
    local activeBg=Color3.fromRGB(62,62,66)

    -- Descarta TODO o módulo antigo da aba Combate, mantendo a página do menu.
    if ui.contentHover then
        for i=#ui.contentHover,1,-1 do
            local item=ui.contentHover[i]
            if item.frame and item.frame:IsDescendantOf(page) then
                table.remove(ui.contentHover,i)
            end
        end
    end
    -- Preservar o UIScale 1.16 criado por makePage, comum às demais abas.
    for _,child in ipairs(page:GetChildren()) do
        if not child:IsA("UIScale") then child:Destroy() end
    end
    if not page:FindFirstChildOfClass("UIScale") then
        Instance.new("UIScale",page).Scale=1.16
    end

    local function on(signal,callback)
        local conn=signal:Connect(callback)
        table.insert(R.connections,conn)
        return conn
    end
    local function corner(parent,r)
        local obj=Instance.new("UICorner",parent)
        obj.CornerRadius=UDim.new(0,r or 8)
        return obj
    end
    local function stroke(parent,color,alpha)
        local obj=Instance.new("UIStroke",parent)
        obj.Color=color or Color3.fromRGB(58,58,64)
        obj.Transparency=alpha or 0.25
        return obj
    end
    local function text(parent,value,height,size,color,bold)
        local t=Instance.new("TextLabel")
        t.Name="JamersonText"
        t.BackgroundTransparency=1
        t.Size=UDim2.new(1,0,0,height)
        t.Text=tostring(value)
        t.Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
        t.TextSize=size or 12
        t.TextColor3=color or ink
        t.TextXAlignment=Enum.TextXAlignment.Left
        t.TextYAlignment=Enum.TextYAlignment.Center
        t.TextWrapped=true
        t.Parent=parent
        return t
    end
    local function button(parent,value,plain)
        local btn=Instance.new("TextButton")
        btn.Name="CombatControl"
        btn.Size=UDim2.new(1,0,0,34)
        btn.BackgroundColor3=rowBg
        btn.BackgroundTransparency=0.12
        btn.BorderSizePixel=0
        btn.AutoButtonColor=false
        btn.Font=Enum.Font.GothamMedium
        btn.TextSize=12
        btn.TextColor3=ink
        btn.Text=tostring(value)
        btn.Parent=parent
        corner(btn,7)
        if not plain then
            local border=stroke(btn,Color3.fromRGB(47,47,51),1)
            border.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
            border.Thickness=1
            border.LineJoinMode=Enum.LineJoinMode.Round
            btn:SetAttribute("HoverOutlineOnly",true)
            btn:SetAttribute("CombatHover",true)
            table.insert(ui.contentHover,{frame=btn,stroke=border,hovered=false})
        end
        return btn
    end

    -- As duas abas viajam juntas entre o menu e a janela destacada.
    local CombatContent=Instance.new("Frame",page)
    CombatContent.Name="CombatSections"
    CombatContent.BackgroundTransparency=1
    CombatContent.Size=UDim2.fromScale(1,1)
    local mainHeading=ui.surface(CombatContent,2,1,0,36,cardBg,9)
    mainHeading.Name="CombatSectionTabs"
    mainHeading.Size=UDim2.new(1,-5,0,36)
    local function CombatScroll(name)
        local scroll=Instance.new("ScrollingFrame")
        scroll.Name=name
        scroll.Position=UDim2.fromOffset(0,44)
        scroll.Size=UDim2.new(1,0,1,-44)
        scroll.ClipsDescendants=true
        scroll.ElasticBehavior=Enum.ElasticBehavior.Never
        scroll.VerticalScrollBarInset=Enum.ScrollBarInset.ScrollBar
        scroll.BackgroundTransparency=1
        scroll.BorderSizePixel=0
        scroll.ScrollBarThickness=3
        scroll.ScrollBarImageColor3=Color3.fromRGB(110,110,122)
        scroll.ScrollingDirection=Enum.ScrollingDirection.Y
        scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
        scroll.CanvasSize=UDim2.fromOffset(0,0)
        scroll.Parent=CombatContent
        local list=Instance.new("UIListLayout",scroll)
        list.SortOrder=Enum.SortOrder.LayoutOrder
        list.Padding=UDim.new(0,8)
        local pad=Instance.new("UIPadding",scroll)
        pad.PaddingTop=UDim.new(0,2)
        pad.PaddingLeft=UDim.new(0,2)
        pad.PaddingBottom=UDim.new(0,14)
        pad.PaddingRight=UDim.new(0,7)
        return scroll
    end
    local scroll=CombatScroll("UniversalCombatScroll")
    local function card(order,heading,subtitle,host)
        local panelCard=ui.surface(host or scroll,0,0,452,0,cardBg,10,true)
        panelCard.Name="CombatCard"..order
        panelCard.Size=UDim2.new(1,-2,0,0)
        panelCard.AutomaticSize=Enum.AutomaticSize.Y
        panelCard.ClipsDescendants=false
        panelCard:SetAttribute("CombatHover",true)
        panelCard.LayoutOrder=order
        local outline=panelCard:FindFirstChildOfClass("UIStroke")
        if outline then
            outline.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
            outline.Thickness=1
            outline.LineJoinMode=Enum.LineJoinMode.Round
        end
        local innerPad=Instance.new("UIPadding",panelCard)
        innerPad.PaddingTop=UDim.new(0,9)
        innerPad.PaddingBottom=UDim.new(0,10)
        innerPad.PaddingLeft=UDim.new(0,14)
        innerPad.PaddingRight=UDim.new(0,14)
        local column=Instance.new("UIListLayout",panelCard)
        column.SortOrder=Enum.SortOrder.LayoutOrder
        column.Padding=UDim.new(0,5)
        local title=text(panelCard,heading,20,13,ink,true)
        if subtitle then text(panelCard,subtitle,20,11,dim,false) end
        return panelCard,title
    end
    local function toggle(parent,key,title,description)
        local row=button(parent,title,true)
        row.Size=UDim2.new(1,0,0,30)
        row.Text=""
        row.BackgroundTransparency=1
        local rowStroke=row:FindFirstChildOfClass("UIStroke")
        if rowStroke then rowStroke:Destroy() end
        local name=text(row,title,30,12,ink,false)
        name.Size=UDim2.new(1,-54,1,0)
        local track=ui.surface(row,0,0,42,23,rowBg,12)
        track.AnchorPoint=Vector2.new(1,0.5)
        track.Position=UDim2.new(1,0,0.5,0)
        local knob=ui.surface(track,3,3,17,17,Color3.fromRGB(235,235,239),9)
        R.toggleRows[key]={row=row,track=track,knob=knob}
        on(row.MouseButton1Click,function()
            R.toggleFeature(key)
        end)
        return row
    end
    function R.toggleFeature(key,notify)
            if key=="Hitbox" then
                if not closed then R.setHitbox(not S.Hitbox,notify) end
                return
            end
            if key=="HitboxIndividual" then
                if closed then return end
                R.setHitboxSelection(not S.HitboxIndividual,nil,notify)
                if S.HitboxIndividual then
                    if notify then R.toggleHitboxPanel(true) else R.toggleHitboxPlayers(true) end
                end
                return
            end
            if key=="WallCheck" then
                if closed then return end
                S.WallCheck=not S.WallCheck
                ui.savePreference("CombatHitboxWallCheck",S.WallCheck)
                R.refresh()
                return
            end
            if key=="HitboxVisuals" then
                if closed then return end
                S.HitboxVisuals=not S.HitboxVisuals
                ui.savePreference("CombatHitboxVisuals",S.HitboxVisuals)
                R.refresh()
                if notify then ui.notifyCourse("Visuals",S.HitboxVisuals and "Ativado" or "Desativado",S.HitboxVisuals) end
                return
            end
            if key=="Nearest" or key=="IgnoreTeam" then
                if closed then return end
                S[key]=not S[key]
                ui.savePreference(key=="Nearest" and "CombatNearest" or "CombatIgnoreTeam",S[key])
                R.aimFollow=nil
                if S.PickingPlayer then R.cancelPick() end
                if S.Nearest then S.PlayerDropdownOpen=false end
                if key=="IgnoreTeam" then R.rebuildPlayers() end
                R.refresh()
                if notify then
                    ui.notifyCourse(key=="Nearest" and "Jogador mais perto" or "Ignorar time",
                        S[key] and "Ativado" or "Desativado",S[key])
                end
                return
            end
            if key~="Aimbot" and key~="PlayerOverlay" and key~="ClearSight" then return end
            S[key]=not S[key]
            if key=="Aimbot" then
                ui.savePreference("CombatAimbot",S[key])
                R.aimFollow=nil
                S.AimbotActive=false
            elseif key=="ClearSight" then
                ui.savePreference("CombatClearSight",S[key])
            elseif key=="PlayerOverlay" then
                ui.savePreference("CombatOverlay",S[key])
            end
            if key=="PlayerOverlay" and not S.PlayerOverlay then
                for plr in pairs(R.overlay) do
                    local objects=R.overlay[plr]
                    if objects.frame then objects.frame:Destroy() end
                    if objects.info then objects.info:Destroy() end
                    R.overlay[plr]=nil
                end
            end
            if R.refresh then R.refresh() end
            if notify and ui.notifyCourse then
                local enabled=S[key]
                local name=key=="Aimbot" and "Aimbot" or key=="ClearSight" and "WallCheck" or "Overlay"
                local message=enabled and "Ativado" or "Desativado"
                local color=enabled and Color3.fromRGB(123,245,155) or Color3.fromRGB(245,125,135)
                ui.notifyCourse(name,message,enabled,color)
            end
    end
    function R.BodySizeHitbox()
        return ui.preferences.CombatHitboxPart=="Head" and S.HeadSize or S.HitboxSize
    end
    local function hitboxSizeLimit()
        return ui.hitboxSizeLimits[ui.preferences.CombatHitboxPart]
    end
    local function slider(parent,title,key,minVal,maximum,step,format)
        local root=Instance.new("Frame")
        root.Name="CombatSlider_"..key
        root.BackgroundTransparency=1
        root.Size=UDim2.new(1,0,0,44)
        root.Parent=parent
        local heading=text(root,title,20,12,ink,false)
        heading.Size=UDim2.new(0.70,0,0,20)
        local editable=key=="HitboxSize"
        local valueLabel
        if editable then
            valueLabel=Instance.new("TextBox",root)
            valueLabel.Name="HitboxSizeInput"
            valueLabel.ClearTextOnFocus=false
            valueLabel.BackgroundColor3=rowBg
            valueLabel.BorderSizePixel=0
            valueLabel.Font=Enum.Font.GothamBold
            valueLabel.TextColor3=ink
            corner(valueLabel,5)
        else
            valueLabel=text(root,"",20,11,ink,true)
        end
        valueLabel.Position=UDim2.new(0.7,0,0,0)
        valueLabel.Size=UDim2.new(0.3,0,0,20)
        valueLabel.TextScaled=true
        local valueConstraint=Instance.new("UITextSizeConstraint",valueLabel)
        valueConstraint.MaxTextSize=11
        valueConstraint.MinTextSize=8
        valueLabel.TextXAlignment=editable and Enum.TextXAlignment.Center or Enum.TextXAlignment.Right

        local hit=Instance.new("TextButton",root)
        hit.Name="SliderHit"
        hit.Position=UDim2.fromOffset(0,20)
        hit.Size=UDim2.new(1,0,0,24)
        hit.BackgroundTransparency=1
        hit.AutoButtonColor=false
        hit.Text=""
        local track=Instance.new("Frame",hit)
        track.AnchorPoint=Vector2.new(0,0.5)
        track.Position=UDim2.new(0,6,0.5,0)
        track.Size=UDim2.new(1,-12,0,4)
        track.BackgroundColor3=rowBg
        track.BorderSizePixel=0
        corner(track,4)
        local fill=Instance.new("Frame",track)
        fill.Size=UDim2.fromScale(0,1)
        fill.BackgroundColor3=Color3.fromRGB(228,228,235)
        fill.BorderSizePixel=0
        corner(fill,4)
        local knob=Instance.new("Frame",track)
        knob.AnchorPoint=Vector2.new(0.5,0.5)
        knob.Size=UDim2.fromOffset(12,12)
        knob.BackgroundColor3=Color3.fromRGB(245,245,249)
        knob.BorderSizePixel=0
        corner(knob,7)
        local dragging=false
        local function draw()
            local value=editable and R.BodySizeHitbox() or S[key]
            local maxVal=editable and maximum() or maximum
            local ratio=(value-minVal)/(maxVal-minVal)
            if editable then ratio=math.log(value/minVal)/math.log(maxVal/minVal) end
            ratio=math.clamp(ratio,0,1)
            fill.Size=UDim2.fromScale(ratio,1)
            knob.Position=UDim2.fromScale(ratio,0.5)
            valueLabel.Text=format(value)
        end
        if editable then
            on(valueLabel.FocusLost,function(_,input)
                if input and input.KeyCode==Enum.KeyCode.Escape then draw(); return end
                if valueLabel.Text==format(R.BodySizeHitbox()) then return end
                local raw=valueLabel.Text:gsub(",",".")
                local n=tonumber(raw)
                if not n or not R.setHitboxSize(n) then
                    ui.notifyCourse("Hitbox","Use um tamanho maior que 0 e até "..format(maximum())..".",false)
                end
                draw()
            end)
        end
        local function apply(x)
            if track.AbsoluteSize.X<=0 then return end
            local maxVal=editable and maximum() or maximum
            local ratio=math.clamp((x-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
            if editable then
                -- A escala logarítmica reserva mais espaço para ajustes em valores pequenos.
                local n=minVal*(maxVal/minVal)^ratio
                local scale=1/step
                R.setHitboxSize(math.clamp(math.round(n*scale)/scale,minVal,maxVal))
                draw()
                return
            end
            local value=minVal+math.floor(((maxVal-minVal)*ratio)/step+0.5)*step
            S[key]=math.clamp(value,minVal,maxVal)
            if key=="MaxRange" then
                ui.savePreference("CombatMaxRange",S[key])
            elseif key=="TrackingFactor" then
                ui.savePreference("CombatTrackingTenths",math.round(S[key]*10))
            elseif key=="SwitchDelay" then
                ui.savePreference("CombatSwitchDelayTenths",math.round(S[key]*10))
            end
            draw()
        end
        on(hit.InputBegan,function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or
                input.UserInputType==Enum.UserInputType.Touch then
                dragging=true
                apply(input.Position.X)
            end
        end)
        on(UIS.InputChanged,function(input)
            if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement
                or input.UserInputType==Enum.UserInputType.Touch) then
                apply(input.Position.X)
            end
        end)
        on(UIS.InputEnded,function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or
                input.UserInputType==Enum.UserInputType.Touch then
                dragging=false
            end
        end)
        on(UIS.WindowFocusReleased,function() dragging=false end)
        R.sliders[key]=draw
        draw()
        return root
    end

    -- [JM-DOC] Jamerson Menu 245. A aba Hitbox controla a parte, o BodySize e a WallCheck.
    do
        local session
        local function removeVisual(record)
            if record.box then
                record.box:Destroy()
                record.box=nil
                record.visualSize=nil
                record.visualColor=nil
            end
        end
        -- A caixa acompanha a posição, a rotação e o BodySize da parte sem alterar a colisão.
        local function updateVisual(record,BodySize)
            local scene=ui.optimizationHandle
            if not S.HitboxVisuals or (scene and not scene.withinSceneRange(record.root.Position)) then
                if record.box then removeVisual(record) end
                return
            end
            if not record.box then
                local box=Instance.new("SelectionBox")
                record.box=box
                box.Name="JamersonHitboxVisual"
                box.Adornee=record.root
                box.Transparency=0.08
                box.SurfaceTransparency=0.89
                box.Parent=ui.worldVisuals
            end
            if record.visualColor~=S.HitboxColor then
                record.box.Color3=S.HitboxColor
                record.box.SurfaceColor3=S.HitboxColor
                record.visualColor=S.HitboxColor
            end
            if record.visualSize~=BodySize then
                record.box.LineThickness=math.clamp(BodySize*0.006,0.008,0.12)
                record.visualSize=BodySize
            end
        end
        local function restore(record)
            if not record then return end
            removeVisual(record)
            local root=record.root
            local ok,err=pcall(function()
                root.Size=record.size
                if record.alpha~=nil then
                    root.Transparency=record.alpha
                    root.Color=record.color
                    root.Material=record.material
                end
                root.CanCollide=record.collide
            end)
            if not ok then warn("[Hitbox] "..tostring(err)) end
        end
        local function stopEffect(s)
            if s.frame then s.frame:Disconnect(); s.frame=nil end
            if s.join then s.join:Disconnect(); s.join=nil end
            if s.leave then s.leave:Disconnect(); s.leave=nil end
            for _,record in pairs(s.players) do restore(record) end
            table.clear(s.players)
        end
        local function updateParts(s)
            local partName=ui.preferences.CombatHitboxPart
            local BodySize=R.BodySizeHitbox()
            local size=Vector3.new(BodySize,BodySize,BodySize)
            local own=player.Character
            local origem=workspace.CurrentCamera or (own and own:FindFirstChild("Head"))
            for other,record in pairs(s.players) do
                local included=not S.HitboxIndividual or S.HitboxPlayer==other
                local char=included and other.Character or nil
                -- A troca restaura a parte anterior, mesmo se a nova não existir neste personagem.
                local root=char and char:FindFirstChild(partName)
                if root and not root:IsA("BasePart") then root=nil end
                if root and S.WallCheck then
                    if not origem or not R.hasClearSight(origem,own,char,root.Position-origem.CFrame.Position,true) then
                        root=nil
                    end
                end
                if record and record.root~=root then
                    restore(record)
                    record=false
                    s.players[other]=false
                end
                if root then
                    if not record then
                        record={root=root,size=root.Size,collide=root.CanCollide}
                        if partName~="Head" then
                            record.alpha,record.color,record.material=root.Transparency,root.Color,root.Material
                        end
                        s.players[other]=record
                    end
                    if root.Size~=size then root.Size=size end
                    if partName~="Head" then
                        if root.Transparency~=1 then root.Transparency=1 end
                        if root.Color~=s.blue then root.Color=s.blue end
                        if root.Material~=Enum.Material.Neon then root.Material=Enum.Material.Neon end
                    end
                    if root.CanCollide then root.CanCollide=false end
                    updateVisual(record,BodySize)
                end
            end
        end
        local function startEffect(s)
            if s.frame then return end
            local function add(other)
                if other~=player and s.players[other]==nil then s.players[other]=false end
            end
            s.join=Players.PlayerAdded:Connect(function(other)
                if session==s and s.frame then add(other) end
            end)
            s.leave=Players.PlayerRemoving:Connect(function(other)
                restore(s.players[other])
                s.players[other]=nil
            end)
            for _,other in ipairs(Players:GetPlayers()) do add(other) end
            s.frame=RunService.RenderStepped:Connect(function()
                if session~=s or closed or not s.frame then return end
                local ok,err=pcall(updateParts,s)
                if not ok then
                    R.setHitbox(false)
                    warn("[Hitbox] "..tostring(err))
                    ui.notifyCourse("Hitbox","Falha ao aplicar. Alterações desfeitas.",false)
                end
            end)
        end
        function R.setHitboxSize(n)
            if not (n>0 and n<=hitboxSizeLimit()) then return false end
            if ui.preferences.CombatHitboxPart=="Head" then
                S.HeadSize=n
                ui.savePreference("CombatHitboxHeadSize",n)
            else
                S.HitboxSize=n
                ui.savePreference("CombatHitboxSize",n)
            end
            return true
        end
        local function unload()
            local current=session
            session=nil
            S.Hitbox=false
            if current then stopEffect(current) end
        end
        ui.stopHitbox=unload
        function R.setHitbox(value,notify)
            if value then
                if closed or session then return end
                session={players={},blue=BrickColor.new("Really blue").Color}
                S.Hitbox=true
                local ok,err=pcall(startEffect,session)
                if not ok then
                    unload()
                    warn("[Hitbox] "..tostring(err))
                    ui.notifyCourse("Hitbox","Não foi possível ativar.",false)
                    notify=false
                end
            else
                unload()
            end
            -- unload() só faz limpeza ao fechar. A preferência acompanha apenas a escolha do usuário.
            ui.savePreference("CombatHitboxEnabled",S.Hitbox)
            if not closed and R.refresh then R.refresh() end
            if S.Hitbox and S.HitboxIndividual and not S.HitboxPlayer then
                R.showHitboxPlayers(true)
                ui.notifyCourse("Hitbox","Escolha um jogador para aplicar a Hitbox.",false)
            elseif notify and not closed then
                ui.notifyCourse("Hitbox",S.Hitbox and "Ativada" or "Desativada",S.Hitbox,S.Hitbox and Color3.fromRGB(123,245,155) or Color3.fromRGB(255,197,112))
            end
        end
    end
    -- Main: todas as opções da fonte, no padrão gráfico Jamerson.
    local main=card(1,"ATIVAÇÃO")
    toggle(main,"Aimbot","Ativar Aimbot","Acompanha alvos somente durante a ativação.")
    local modeTitle=text(main,"Modo de ativação",18,11,dim,true)
    local modeBar=Instance.new("Frame",main)
    modeBar.Size=UDim2.new(1,0,0,33)
    modeBar.BackgroundTransparency=1
    local modeGrid=Instance.new("UIGridLayout",modeBar)
    modeGrid.CellPadding=UDim2.fromOffset(7,0)
    modeGrid.CellSize=UDim2.new(0.5,-4,1,0)
    modeGrid.SortOrder=Enum.SortOrder.LayoutOrder
    local holdBtn=button(modeBar,"SEGURAR")
    local toggleBtn=button(modeBar,"ALTERNAR")
    holdBtn.Size=UDim2.new(0,0,0,0)
    toggleBtn.Size=UDim2.new(0,0,0,0)
    on(holdBtn.MouseButton1Click,function()
        S.AimbotMode="Hold"
        ui.savePreference("CombatMode",S.AimbotMode)
        R.aimFollow=nil
        S.AimbotActive=false
        R.refresh()
    end)
    on(toggleBtn.MouseButton1Click,function()
        S.AimbotMode="Toggle"
        ui.savePreference("CombatMode",S.AimbotMode)
        R.aimFollow=nil
        S.AimbotActive=false
        R.refresh()
    end)

    local selection=card(2,"SELEÇÃO")
    toggle(selection,"Nearest","Jogador mais perto").Name="CombatNearest"
    toggle(selection,"IgnoreTeam","Ignorar time").Name="CombatIgnoreTeam"
    local choosePlayerBtn=button(selection,"Escolher Player")
    choosePlayerBtn.Name="ChoosePlayerInWorld"
    local playerSelectBtn=button(selection,"Selecionar player: Nenhum")
    on(playerSelectBtn.MouseButton1Click,function()
        if R.cancelPick then R.cancelPick() end
        S.PlayerDropdownOpen=not S.PlayerDropdownOpen
        R.refresh()
    end)
    local playerDropdown=Instance.new("ScrollingFrame",selection)
    playerDropdown.Name="SpecificPlayerDropdown"
    playerDropdown.Size=UDim2.new(1,0,0,0)
    playerDropdown.BackgroundColor3=Color3.fromRGB(24,24,28)
    playerDropdown.BorderSizePixel=0
    playerDropdown.ScrollBarThickness=3
    playerDropdown.ScrollBarImageColor3=Color3.fromRGB(115,115,126)
    playerDropdown.AutomaticCanvasSize=Enum.AutomaticSize.Y
    playerDropdown.CanvasSize=UDim2.fromOffset(0,0)
    playerDropdown.Visible=false
    corner(playerDropdown,7)
    stroke(playerDropdown)
    addDropdownIcon(playerSelectBtn,playerDropdown,true)
    local playerListLayout=Instance.new("UIListLayout",playerDropdown)
    playerListLayout.SortOrder=Enum.SortOrder.LayoutOrder
    playerListLayout.Padding=UDim.new(0,4)
    local playerListPadding=Instance.new("UIPadding",playerDropdown)
    playerListPadding.PaddingTop=UDim.new(0,5)
    playerListPadding.PaddingBottom=UDim.new(0,5)
    playerListPadding.PaddingLeft=UDim.new(0,5)
    playerListPadding.PaddingRight=UDim.new(0,9)
    R.rebuildPlayers=function()
        for _,obj in ipairs(playerDropdown:GetChildren()) do
            if obj:IsA("TextButton") or obj:IsA("TextLabel") then
                obj:Destroy()
            end
        end
        local count=0
        for _,other in ipairs(Players:GetPlayers()) do
            if R.canTarget(other) then
                count+=1
                local item=button(playerDropdown,other.DisplayName.." (@"..other.Name..")"..
                    (S.SelectedPlayer==other and "  ✓" or ""),true)
                item.Name="Select_"..other.UserId
                item.Size=UDim2.new(1,0,0,29)
                item.LayoutOrder=count
                item.BackgroundColor3=S.SelectedPlayer==other and activeBg or rowBg
                -- Conexão gerida pelo próprio botão: destruí-lo desfaz o listener.
                item.MouseButton1Click:Connect(function()
                    R.selectPlayer(other)
                end)
            end
        end
        if count==0 then
            local empty=text(playerDropdown,"Nenhum jogador disponível",32,11,dim,false)
            empty.TextXAlignment=Enum.TextXAlignment.Center
        end
    end
    R.rebuildPlayers()

    -- Atualiza o seletor manual sem recriar a lista a cada quadro.
    do
        local watchers={}
        local function teamChanged()
            if closed or not S.IgnoreTeam then return end
            if R.aimFollow and not R.canTarget(R.aimFollow.player) then R.aimFollow=nil end
            R.rebuildPlayers()
            if R.refresh then R.refresh() end
        end
        local function watch(other)
            if watchers[other] then return end
            watchers[other]={
                other:GetPropertyChangedSignal("Team"):Connect(teamChanged),
                other:GetPropertyChangedSignal("Neutral"):Connect(teamChanged)
            }
        end
        local function unwatch(other)
            for _,connection in ipairs(watchers[other] or {}) do connection:Disconnect() end
            watchers[other]=nil
        end
        for _,other in ipairs(Players:GetPlayers()) do watch(other) end
        on(Players.PlayerAdded,watch)
        on(Players.PlayerRemoving,unwatch)
        on(gui.Destroying,function()
            for other in pairs(watchers) do unwatch(other) end
        end)
    end

    local keyBtn=button(main,"Tecla: MouseButton2")
    on(keyBtn.MouseButton1Click,function()
        if R.cancelPick then R.cancelPick() end
        S.BindingShortcut=nil
        S.BindingKey=true
        if R.refresh then R.refresh() end
        keyBtn.Text="Pressione uma tecla ou M2... (Esc cancela)"
    end)
    local aimPartBtn=button(selection,"Parte: Head")
    on(aimPartBtn.MouseButton1Click,function()
        S.DropdownOpen=not S.DropdownOpen
        R.refresh()
    end)
    local dropdown=Instance.new("Frame",selection)
    dropdown.Size=UDim2.new(1,0,0,0)
    dropdown.BackgroundTransparency=1
    dropdown.Visible=false
    addDropdownIcon(aimPartBtn,dropdown)
    local aimList=Instance.new("UIListLayout",dropdown)
    aimList.Padding=UDim.new(0,4)
    for _,partName in ipairs({"Head","Torso","UpperTorso","LowerTorso"}) do
        local choice=button(dropdown,partName)
        choice.Size=UDim2.new(1,0,0,27)
        on(choice.MouseButton1Click,function()
            S.AimPart=partName
            ui.savePreference("CombatPart",partName)
            S.DropdownOpen=false
            R.refresh()
        end)
        table.insert(R.choices,choice)
    end
    local tracking=card(3,"RASTREAMENTO")
    toggle(tracking,"ClearSight","WallCheck").Name="CombatClearSight"
    slider(tracking,"Alcance máximo (studs)","MaxRange",50,2000,1,function(v)
        return tostring(v).." studs"
    end)
    slider(tracking,"Velocidade de rastreamento","TrackingFactor",0.1,1,0.1,function(v)
        return string.format("%.1f",v)..(v>=1 and " • instantâneo" or "")
    end)
    slider(tracking,"Atraso na troca de alvo","SwitchDelay",0,5,0.1,function(v)
        if v==0 then return "Instantâneo" end
        return (string.format("%.1f s",v):gsub("%.",","))
    end)
    local stateLabel=text(tracking,"Aimbot desativado.",20,11,dim,false)
    R.stateLabel=stateLabel

    -- Visuals: equivalente às duas opções de overlay da fonte.
    local visual=card(4,"VISUAIS")
    toggle(visual,"PlayerOverlay","Overlay do player selecionado","Caixa, distância e vida em porcentagem.")
    -- [JM-DOC] Hitbox usa os mesmos componentes e a mesma janela do Aimbot.
    do
        local HitboxPage=CombatScroll("HitboxSection")
        local options=card(1,"Mukaz Expander",nil,HitboxPage)
        options.Name="HitboxOptions"
        local switch=toggle(options,"Hitbox","Ativar Hitbox")
        switch.Name="HitboxSwitch"
        toggle(options,"WallCheck","WallCheck").Name="HitboxWallCheckSwitch"
        toggle(options,"HitboxVisuals","Visuals").Name="HitboxVisualsSwitch"
        -- Cor do Visuals. A arte original é carregada apenas na primeira abertura.
        do
            local control=button(options,"")
            control.Name="HitboxColorButton"
            local swatch=Instance.new("Frame",control)
            swatch.Size=UDim2.fromOffset(19,19)
            swatch.Position=UDim2.new(0,12,0.5,0)
            swatch.AnchorPoint=Vector2.new(0,0.5)
            swatch.BorderSizePixel=0
            corner(swatch,6)
            stroke(swatch,Color3.fromRGB(255,255,255),0.7)
            local caption=text(control,"Cor do Visuals",34,12,ink,true)
            caption.Position=UDim2.fromOffset(40,0)
            caption.Size=UDim2.new(0.6,-40,1,0)
            local code=text(control,"",34,11,ink,false)
            code.Position=UDim2.fromScale(0.6,0)
            code.Size=UDim2.new(0.4,-30,1,0)
            code.TextXAlignment=Enum.TextXAlignment.Right
            local body=Instance.new("Frame",options)
            body.Name="HitboxColorPicker"
            addDropdownIcon(control,body)
            body.BackgroundColor3=Color3.fromRGB(21,21,25)
            body.BorderSizePixel=0
            body.Size=UDim2.new(1,0,0,208)
            body.Visible=false
            corner(body,9)
            local wheel=Instance.new("ImageButton",body)
            wheel.Name="RGBWheel"
            wheel.BackgroundTransparency=1
            wheel.AutoButtonColor=false
            wheel.AnchorPoint=Vector2.new(0.5,0.5)
            wheel.Position=UDim2.new(0.25,0,0,88)
            wheel.Size=UDim2.new(0.46,0,0,158)
            local ratio=Instance.new("UIAspectRatioConstraint",wheel)
            ratio.AspectRatio=1
            ratio.AspectType=Enum.AspectType.FitWithinMaxSize
            local loaded=false
            local function loadWheel()
                if loaded then return end
                -- colorwheel.webp • 320 x 320, RGBA original em Zstd/Base64.
                local data=table.concat({
                    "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",
                    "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",
                    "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",
                    "HuNdI5PuMe7Nra3+J9ua/c809D/R6uaZWRnZGJj9H19cIFtaWVbz1YoNg7PdEakRJxLtdlukBfq5fd5k5z7BMUGhmflb5WWlhYXFZeVbXmJmam5yeFBOhrRJJCMjUtkqrwg4HLYiX5mzuKpeXV9hYx5pZ9F0WpqzeV5rczr+W1zT8eGYcnTLRjs8ZePf1c09Y3wc9QPvllXhSe0kBC9TiYCH3bBwr6c31wJreRaWl/ylGntVZJBCxYoLvPBPhaHXleDA2wY9cDbCDhz8BwHDkg4yPFIP/RXo6THtznWLyTnHVyqTb21sj69kQz9zDY32eJZeOqNd9lO3sqrmO6Q8vq1AvtgqKigmLBLJkUlJkI+WZyfnLjGJgWm5UVj+JGUF5VZhObHfBcbEfhmt/TQ2OtoSHiASoaIjkSQlJieoKxc7VeUN+YatyFPq7Ty3uSUX5ZLKxIeDa854N6gIXi0qg6FZtgQX2zF0LyQ810qyc/NyFZmXwV1cfvXdEoevulZgCVCsuMBVZICBX5BihWdwooWrMNzAVZzQwFGkMOEoLhg0UUjog4WC/jbYwo9ClLCi3ZPhBagejU/m4TW+so5ubvGRco2PjHvkQLo5fnK55vgdybVz4zvPHP95dm6OoV/JDEs/vaZaWGXqFVkcBn90qUSmpKKuT09NS0rbJKMiIiGgn54dHZKRGhoYmBcXllvlJAVFJSWl5CVmxkaHxwfoJwg7VHQ9SlJicoKyhkhNgXSr37AV1aw1vbekthaXF5gY1OxZ10r7zZbpL2synqUxGX9tyfhsbkvEZ1Nr1ng1KIwX0KourJCRjOBgNBw41xKcm71iLh9fgbPMVv4V+4bCEoKEhN43aOhwfhx4uO8B7tKhA1pPZB6M57ib8R1zh8kOuEYKNphQM8eHjjU+VMzxzPTiSpdvqrhaZeV+QC1lgbI82WzN/XKXkKjcKSb3yEg2C1IVI1smbfSPlTkTFZWLr5bGnPFny8MnWx5qiT1hcPEMuplpzc1UXhvc0AQgCickHBQk9Dk/DZwKBAi+0yEFj+mAQqCWbwPvQRfjl3KJn4xT/I44xrfgzfEr6GhTa/xlWuNvqKWdlUHBvOxnOreyzFdjDyvwt4oKZArkAyRkaw0hGhIS8enRybnB0ryIjEtLCgmKibaEZCSbzcLI1OTs8PgACREZIYFsP5qeorgfVNWqqdcDLB6Ty2YtqJ21Be36eqbTYGLM9Ict0R8W5lQsex6+GRPt7Kwp48meMF7MAwSBYFYMOFh2BPfSUsC5ZlyUfQwuu1g8drCVWMMGn8ABcIJECi/0O+ElAk2ICCzheiJWOF2IAHhbCBcu9qAAKApdCwtYxs34JByN74Cr8RttbIpPwZriW6CmuOw4Y/yNsvNvfNmPVH49UtnV1LK/aS7fV7aUfIe/3q/3P6ScloysQkFWnBiYv7bcWRaUk5EsSUmJCcqISAoWe43B0bnu9PwEDRUdfSQpVZmqTlBS1A9bja+wsp61Wcvp1UxzLRefi4l4CAYm1hwbQyp+WDJxAV/NGNAuLAm+hVPoW0V1roU05+YmNTdXmbEk2LDBSwCe+Cv0QkATTuLPhKHfCEGfC8HCt3gVcJg6FmRY6lhgYYTOhW92tB0+x1riK9GWybPFT5oxfkeY193R9TUHF/qRS3P9TGg5Ta7HdhRcQ7vTrlTUTY2qPk2ZqEpbkOpRkVAQ0E/PDk6IjU3NjAzMC8uKigk2qy0p0Z5ksVcVFheYmetNzk6IDk8IkBCREdJ2idr0FMWd2lNVXrB4DK3LV1jNrC0u5fm5lo5ezUTE5+Liej5leDln/NeXcwQsfFFbkOm6nuBbJSB41gwLz1pKcyxz+WvlZCuyu/sIvxQnRgia8A+CJZxEoF+gexBR6G8eWvjYXgfexdeBO+kxoAjEbgUZLIAbwTfTavwzOFBPTk3bJKSjH/oR6gH6CRoy4qkfaWmnfieonaicekpHByweX2Ftddm8F5gYWVkZDMyLC5xci12rnJho7fKy2RB9I65P4i8EhLD6g9QS09ujJpSaiKa/8MQT",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "uCG3Zq35MWxmzVXlTqqpOYPU7g/6xHlT56pHPCio1bWn5+Dc2tJ0XhcXYZMtYlhknygxzHH8wx0dvrq4IxwU0Pqji7SKNjkAAAkDIKC1DtFqxRfUCK2Q8TUpRviWYuNPKSlGLiY+IXySAqzii9Lb27Lbn8UFRmamxrZWJ2cnlsLPEOsXpfYOSKh/hLo3mJaSjmoI/ZTyfCr+U1WaV1eWlZSPWo19i2urK7GQcFCwzw9MLKyCHhieXV2Pg3t7trVPO1Prn5amxnb2VjZXtr8OT2+P729ssDAwUKzwEOyLX1jsanSElLTEzNrU1OS04lSdU1D/oE5OTUxLSkpJ38GoPweiIaGgVdZXWNmdWhzaG5sZW5kX35b/YBaVF0bhwMEl8wuPENkhJUA6yk/CA/mGjR9Rw6JNdAISCNChJFxovRITOJEU3xgxkfwlJcpfMjxiC/NglF+V+Vlu500jO+PowPLP2en5sB+IVRUotQMvOh0ynY02bNLyF43uR1IK/fR0guJ8KQxb86WoMjG7VaXW5EP2LcfFvbMQZ61Cwfm5AgH/wPg62N5/5eFxr7o5ubf5w9zK2jpZGjdDQ0tba3Mj2w8nRze2/y5vf4Ux/hUs9P0FDoL939f8gYNe8xceXuhS3NLC2u8IebX3X15lWlHNnzm1MaVmqQxRUNzzM1SUNAnpfzoFCq2uODeyNTQgbmF0QwALBwtz2HjhDhEdM0CQ4TT70kJzNqFqRDHFAgDYFUahQ0XE0GolMhj7QRHCsxDX+BEUxl9iUgL5T4ZNSMxfImIuB+83AQ7h+ya7/AQlJUWFxcV2P0zMzGx/mlj+Nq/7bVw5zk3r/pweH1YPqR2GUPvpDxWVciLR+Y007D8CnT/pk6mpaZP/k+ZnftTUJeWkZCTkI+PiY2llJR4aXg0Czp+19efXt6eX59VVR9e/iysOzm3+L7Y1tD12xp+srJedmaGN/auttb3F2eHdgfHP0wsD2+PzA/T66n5d+wEFCQ0RExO1shgZHa2sLKuoHjNKc7PzyYlzZvgM1YB0dMqhiO9HHeJ/egrk49PTw7OTQ2szGwtTa4vL66tysn9Neu/vyH7fECLl/w1JfmCQ5GARHsg0XhhkxguHfPAhPkDQYGzWJYY2DarVjWCMek8DIEH/Cg9rEMEo9IZgFzpQxAR1PiZC+JETx69SwvhZSCB/CgnjPxmB/CYijt9EOPi4/NtLePl+FNv+KSstLzAyr5yVP44Oj2r/nlQOP6gbulDQUGkXEg2d50dK6ty/xKS5MWR+E+Zl5TtRRs5SkI5Wihd4IuLhnircX0W4A7G0+vgq6OHVzcm9Ftwb25z2W4zsw8bEyMzQwtLW2uS+6Oy8OJ7eHp8fF+/7G8zahViJihcWqagmK6ekPlOz6Zk0MSh1eib1/wwl1bmBlXlZWpdcXd7dXhHkX2AO4wf2GOFDjGTwviQXyKhThYmhL582aMSvVv+wslMv1WFjY5mW/mmTkHCN/nV5i/53e4dCBAP9PO/hwcFBUTwj8ypc+rNwwZLyL2KUfIyR/YIF8rvwMP4XHjV+gY8ZD0AAsoEetiGhN7sg9Z9cnQQJJVYQ61MXL3RYAxcQoAMDAQiv4gCNH2HA+EMUiLG/I0afobG5yem/vv19ertQbtc9ugXRn2Y7VCx/+sBb++qWUk29wjrd4GUqVsrHtoYu5pmhc1Mz0/InJSP5meP+tDXGxcQ2tza3vf1ucHp5L2dXNyfX8ejm7vLi+uvtvfm57Q98KxwsRHTrf2Gx7fHxMXJSDTNtV56VLzM1OTvFtoZTD6tUr7BLHMQt0fMG9V4fm26iRAznKlikwCB5EYLApvEtJtAgoAEDjvUIFhiaE6tSA8bNoUiBQsOuaKEFX0SguRbIIKmngQ6+xYEZb7JAjReJgfweMObngMGRJ8AofwIuPkJclLDgKXgx8YmXGBMwI2JkaGpucHR4enx+gnSFcItyn+jItpZWNhb2tbs+sb6H/VGpURyoqq6ySknBREdFHzTDDuvk5NTMxCw7sywzk+T7yyAbZzNGxQuHn1ao",
                    "Ngj419dmgf+a3v62N7w6Dkc3FzdXR/fWf67ODU+Pbf/eH1vgGu8vOFh4mKjImMZ/Ea3x8azSbJv9ZRm3xMSw6Rmm4etDRbv6KBcn1dqmG66sqqZao56g3tXJtfU1FsmoqH+trtDuz/5fYAr8f3d0eH9gYOGa/xHDNDGc+KWFmGVFJaXFCX8WLl6MbBYhIvO7ACl/i4/kZ+GBvKLD+Is5bjyKCcg/fMBzGkkmQjrQI04m0LI8v7qy61HzkUjBQtOqaKEjXzSgoRTYoEILAwrUeJMYMEhMUEy8zAQD5+zw7uYK3QrZgiiqVZJ9de296YkDKp+isiLdohq6vj63Or82MXnYpVjlpOQY5ONY2ZlhIaEgYOf80/bwOJvbWpsc3FucWxt//nNrO09tP5+fGic0RLyQqMgIWSZJSbbfsvIyM4xr6JpRmWbWpTJsEX/Zof6zQtw2qGfvEDciZjoK4hTFKkpIdgsVICtScCCrQOCA8ptAILkCio4QdO/LC03KVKojwRS1oJqfBiAFMQu9QgVxsYZV4ULntbhAO72YMYoDY4RXiXHjQ14gf8eLMoeLFiQrVKQo3o9C3FFMUJgo0TI8IkZ4psa3t3dX1wcXCEQtLe1sLGyTa6vTh6fVT/3+TU5QUaalVqOjGl4LlINybXV9hWGw7GJhYmSOjYplFxIJCQfRAv/8zs7QKvydXd3cW5wb3FsbG5zcXN1d3h5fn18aGhqhIeLZJyoyOkJKjnVKsa+8zAT7+gr16qAaQkVHR0tHS6uoplSjPjz1/a2sSknzf0Da7+pKFDtbGwR0+8NxdSn06Ozn9fUNETxDAqYESx82cSKFPzGKYhP+KUhWjPTikJ3iozzh+ItRjJhgPPorIkPfuiigUYlm9WJZod6jg6uD09Mpilfo4uJiLUzcQruaeEA7EmOgoVjIINHyoobxJ5BAi+Pk95h/hHh+EpMT5UcxMT9KCW5S4ke4BL/AyOzq4t7+6/CA+AkaijVyXWJlUh3lVKFc6zND53NubnVhglFCRn59KSKOHRaSAQb29XUzNDy6Obm3Nje2zpbW+6NY/0hIMA4pGTlZednFleFza2dtUKy5XLU/lGq0FBXKqYlpafNfRdoejuZPNSqrFs1BXJa2h1Potrg7Ofxvb+Zcm5oY/jKCZXiFp5SHS5TskeKO+YlRmJhg44cnGL+JBIyfGIEbX2LCCCR4QUDQrDAvtCZTqkYEe9R6bX16bq4OjzgFcQpdfKKFTkEChoYtAYG2QJyBdloRggctK2w8B4tjkBXJxv+hAvk/UiR/SHHyg4ickBgm8U8iAkVlBbglhO+79L7EzOTi2P7n7NTSyvoAvboGjumoBKmZF2icDQgIAEFAADO1eyDFEAQEtLgHAGTU8yphhSUyikwgABAIAAQEICHQQzBw876LS+vLPjTfQXePc4f38D6oWSgpefyRc2uf7uOOdjR5oCgx79QBxuKzCDgYp4nnNpT7xNreM+umTPQzjsflUSZv14Ii+Z/fD80wRnHTSjQh1RkK2K/AhDfOxzED7TK3dh9XdsgwzYzbnvXivc/mPn1Byy0Hp7PU0YJ/VsXv90RgJIkGozLQnBv1Muc/EbIvTx6/KP6f+chO1No9vNwQ9Q+QU+cjMd4tTFBstAZSMzHjA3Vpe8fjmAXRz8Mf8oRN2HFovzbnRPTBDS58nY3OWzvznliW14l5PFHwi3crRsOy6YN2AjYSI/qws89JURT2o2SH00XW/58PYF9Kr27zPovhy4fMuzLuB808142I/PcPxKXD9OYdue0O/uj/0+s34w80DmIiRSuNh3OD2Aei8Z5I+0G/jxtHuepn5XPhL7QjqOkEP4YlhcN/D2SPY/YRnD5H1lTyiWT7N90Yyd1oLUSzX4mSN3RCBxqembj7ZO4hqlmnuPVFp+OvSLT9aFjHSh4fypHsRc2X52EfMqXfR09Eq54U3dgmSOIN+nrwh9uP+55pZMg0Tz8PhMcz8E6Od1shQ8fCj9RO/mCd/23DXiioBxEHkpUVyJgzw6gsHBxEXppJ6wTVP3OQDSvW",
                    "3ntPutf7iHNfB5lrgricfRoO1NazQSQyAAl4H8raxX/0QPrz+/wJufp86R+RL2ROyA+UcQ87+2ZA+8cr7LjlnOPHMq0PBAFmQKcfhD9OCSAQSPvIiPZy/3PkqkLw1UAPCnKA/nO8DjpMGJSBaidOGr4gYD+o9P+zrQPtfrTXbc5AywPV9wn/iDUHIkw5ehDus57Cg18/P+YciqI3zFH8KDP14uxAOZ3/qMabr+zzZufLSvbOITfr/5DPDeQiDjrn+1yadyqDe4o5ieVSbME70DpBHIjV2YvjeLh3xznKAfR5T9oeyMX7Vl4CUnfNdWGKuA9E5d1BWQAS1EL6J4xah5TuoMc1SBD6+A+Z0j/Qh5OWECC+Q6/JVXyrZg2+B/jPBudK3i3g4W9lsm/kQE3VOGtBftyJj1qeqw+KGgeHjhbXWXcPNm5/cCGvn6nw3oMWeUFcYl0HfVVQdaOGrdvvnG5/xumChrxfNOavN5F7++3sPv76UKWOc5T/hH25J2rtIuvG/yFSb2vOt7vfI9/HJsKnfWiHuPk3E0o+yDVcNCrucB7drGuv33NwG5gH2jvOEhwUKrpzbMQAk10oVWUIhoLr7PwRF+qGEjds0+fwi0bj/LWVWtjF/G0jr+ctCC0kLhz4Fwpi4XML8nskonWe48B6Kgvn+zw6FyQZ9dAzA1x8ivc9eW7uJc4bXH8b/mAe//MR5z6lzrWGvkEftPl0XN1HRfAu1ST4BSGS7r1Q8oyM/GQeAu6hEGk3+9DU/hnwQKziyf9JV/gG73uo+bCFMBdH0pErLNjvf+KPB5V7NkcIniFwFlEhOuwDg4s/kB00bmS/uVE+opd89h3rP2rft18n3cVVzPX7/7PfQSs63N6SDkSJ6ZmL3RAKhvqHZHhCnT88aLy24MzuzsjqRLx5sCipTeBANf8gBbdIbKn7pGn6gPiL37tr34lajRsoZTmqLCwPFL6P8N104etC9yN7UruRcOJ2X8ZtDhto/QMUmLog3ThDiyOe2XCGWdZn5ivQ+UGM2waYDnRnr5AZiNv2aM8Vl02i77O0/We4H+Dz7tz5jA0HYQ+fTs9HP+JFhCx6/28MGLxLR8XXmPB20f2kg6IJAeftf4/jJBPTg7YRuv0A8ULmQhYGZNa9ZFPeGlxbH9o3cp4+Qr7HPSFp7srX70Gge3rWcUDq7zme0DyE/UDlH9Rrn/E2cj+R7hxfeoIHXbv4PGNKnVGDnu0IxmEHWLigwIMEVB7e0de+tJEIOT3YnxCLV9IRDSTCCB7J3275fUjT1q2JdG/ieZ7c4ZxDhlLPZ3v+PqrJPg2GIXWHxaXz/t5Bs8XlByxkJHzXCG77/rmN7QdGnPfK5H8GevTDTgPuDnokuQrDFcfIQPU+4nqe9+HPP9B+IFVeo8gRHQhE+Zhm1oGVZIFQ0+kIQlOQ6kAr3T9NTi4u7uyQiCBgIPkfldLAk0CvtRjAFKNEysxa6r+PYYnne/DrINIkxHa8R7QClCORS39/LoYRB+E8AE6Cch8fnDWZf7aHDJJTF9dPXutIGOaBrhlxvDrIW7+2/6O6N2V+PrXuHQuCmQKJRrKGxARyk+FQKxs0Hv4fKHn2PpHdo7x154Os1BTZmDYyQ4w+zzg3djx3eg6EHgr7R9YdPPz30fa4Q2KH7fi6PiEkeIvDkZl43pAr/4XKxbOH4E9I+16NzDOhvLh4PtS6/X57Ay0IzlTbR6be813tKM7k64243X+r+dn+43kG7iPoRw81f6HkRPcADhjtLgFUsj4otR2yIHzmnrie20Zom+diXKfx2cL34QDug86mX73YOOxlEoPznY0fyoXtYOtzTuT0hOT12QfPo3MPCdSDzic0B+GuK188/n24OtDIgxDPs+9x34dubz5ez0OjLQhNjwOBgwRw9UOeOIdHSuc52f92ILd93w/7vZf5IeQdJVvvQMahf+xWzWPg7kGeVQH9H0SmGfcJy1LQ+LYdpZ7cG8IgwR6Q/0xVAyX0K+6k+Md6k+hj8j5DV7OkOJk//5QDqYP4aB+IV6S8QjHJ3eRL8Qw2",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "NwfyXtMDkR0g3AcSkLr3/M7RLGMbr+W+J+vWyYPMwbL0uD/O71A2Y9vT1Ko9wa2P7Peg8zQTPw/95+g+sta/h8vye6j2e3R8TuS+4246ft9oz7qjPMMuEhu3glflx6utu8p+uLkeqNFFRZPtdfZOPHK4T0RH1aMzP36A3XnsXiB0dO0pqZFOPhH1d2vsdoX9ol9MWSLnEnY13swJIp43J/r83D870PE+AiiV/04RrweR9BTczjncWbbmiSR22Uoenn5QgWjXButrx/m48j57jrvhwW5IJpyBfNs/yL4HMcXQhtre/+6eUrxj3ggHipkccfqBJrJpVZQ67wxTaPxB1M+BNVDNJJ/HCx40IgLOf86BU4AcP/n4dCCt/9l4fOdr3UepiArB/tOk52cZ/Lf02Q/0D1R60NTTPpapP3gGWjYHZWE7aec+0E3+j9v9DMaz7i8c6MObUv3Psv+7+bA68XXsF84zWMwNpEK/v08LzdmI+z3fcIZ/8jYNAyHm8jhPWw9W8I+aj3vm90kt464e3Ti7lSrWGgX1T/UKUjrkkKD8c88YYiCHUunFXCPxT8S3HK5V+DwQREdqLuPy41VXehA3VFAYIT8K121Bsad24oZQmNf6FwAR2A/a5QcKeg0fz2Pkx3k2kP4j8xskmQgcURxR7gcB4Oq6D1HpWgqfmvFEwkpC648CVHu2vx9I3Nbrf6z/GS9zRmJsIpnfTtffHdSIaN/n9ECkvW89H1hW0iqvJ1stRT+IF1nfAxmAO12ehYN1DI7nqfkNE//xubeN+m8bI1PFIb3zpPseCmO4EHscJVm3zD1Xn3f4QZLi1+3E06OFbEGv/fwQ5cPfPELkJ6yzRqXKN/q/j73bg1jHG9wj9Tvv6QKDXkRY1RTzTwybJ84InhDesVsAn0nB9+E/2NDFffh7/jJ74bh9HHYHnOcb0neUpV64F3TcjCmS4DMOFQDQxjFFhVrxWM9TC93/cpKXixMpCQTGhwTqXhda3nkL+vNx56Tj+p4z55no8ASzkOKAB1o/kvIhmY/Ig3SO0vzr4OMeCHcdeKKDJv/j4yMX5W/f0HsoayJ5vfV5v1x4QcrFY58zPOmx4nkpgT8OZP+77xs49z+mHKj/2UcuQbi9GOXU5ITfPK32P9GIOQfKTPq6acsH0nMQmZkwEAantRyzMe3/k1ghcedjRoQd/E9cgqb2EbqBcpBnlIYYaB0kXA3BteMdcx57EJRbz5A5kBdXbp+4MpT6RChgdxhrDtRxj6w9t//zsf/0e3jMMZcHAhL/D8jYoPt5aL6jqJvGaPC49H/ChUAfsl3asGttZzYPtDevMPifquwa+0AJgsWbp3dhtF7tanUe/uOc97Vuebinx8GRy2v7kNhG8pTGu7adf6CwNE+PZbP5ZwkzoXf9Qz4rEAlvqfs2nJjOQU4vE96bwxhohGJ/8D/AgU9i5BadKcGBb+WgxJ/X7z9wEfSb9Auol8f5/uNMRai6iOsRxITHPihjP6Ct2WcRMuiB7IHh+gT0mPhP5khQvlGy4fvZJptgG2Ux0I7DQl0QZ8PpoETmgYT3kHADmDwE1AdFlhuo7p8OCEb+1r77g1+UGCqnx0HUxGdjn4X0fcPgHubz39xpHf/bw62usS+fd1wfWgdSJFTrjIOTNuMgcNNyfStkXTgOcNOe2neohJtl/6snAofzQM/Y7Xz5JjHhNjnqIfYGkO8+5Nztn0GQBGneM2JtfugHEsZ9cEXu8yyV1MyNwKUJ8brwhS3/YvbuW/mfGMi78jmBGeSe/iqotn/6eqAURp7zP39A5/N4Mdm8W5m3c286eduikD/0peZXuHU3UJXApIR8ICXtgdNrC+c72SwNVImw9z+qvufwu5ni5fL2s95iRZ7+g3rmKQTl5Fb/+A5/UNwbOixRf88jv6kKjH3u9Qf6enBSizauI8EgHogl/PNSfWMTeEBcBxxiHu1Bv3eyUIbd/0FfH4Cu2VnRiJz6Bxpybud4kPVwmoj+I+f3AGvl3KPBfjXt4vtKXu8WMQFq6oUWaxjdbsLszhkiYRRw",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "r+h5yB1K7EKaxEX2L4cGyK1c5yTPAnXhVS8EiYXQw/XiwAth0DmVFlKBhfm/fQdZDGQOCHtIhxAP9Ap4tLBy7EDTMrU/s/o9yABrecq/CNet6pm49czCUdI6wU1LMntH/wlWp+x7iA7eA7xTIegz8NFxQL8+5HsgCDWhgZzltgPP/fuG//jTPUA2jTTdtM8HWus6Pw/4ts2C7LqtqP+TqmfLgkTSpA6/IJa6Z25R5zmp9Y49uXnck3Pgu0//ARADOrsZmnPieUVG7noQwEWrdPvP30MIPgcycqFXA+G+y77/g/bnBdH+UzakD3qcS7D/bv5xh7oHDXTvaoR6DmT4DJyYJgReiEXhgIgbuG6ibv1FeQ1kZSxx/qAI08YdaGkOCRaiHfTtPKRLX9Fh50JvRP/L34HqD75A0fiGjYOJovXwbr+QfNAdiA0UsfE6oPxCli8kaBL1TvynwwnbKxrlhVw8YvsDDfBBnAMxRzz1kB50DuRy2SHxfZwRjikyKgN53rKTeR4HqCBi3zuv+M9jPv3rGuW926eJLevZBsbvY6vknuSx7+mvZ7i3x6JOT9Hs86Df/7TfPNby9wj6JxnIS/w+hH5y555FvCRQ7DDcLpLzO/BpoP7P2vf9J/dD9h+wSr04zi75W09h4tnH050Hp1F8/LP/VC+pffTAJR9w8rCD7J9M9C4+II5ZlAfifCg7qP5zBtqHepaqCvCrAY8NEJoWPOQH2gfakNtqQXw+fdA9QMyAIshC2usJIn+496sTuiZGnHULbgdyF6PzIWcHca7BjiMnqgbwhRQQ4eav5DWIgxziQOGHaHIvFirDSXnKdiBEC4lTjJGyzj8oeCF7RXbC0oEQB3TBnwRywwPEaHqEBxW/B++JG3Bw4zL2uSbA5mOGv3fE6beR3pPCrRcIrqXwfzO946rswgYikLWH7JPMJ8jzBu/D/Ed0J+DP+/g+yud5nfx2XR9/3OYH8sLsezv3T8E9ARMdv302mAZoEUuDrlCSN1CsYxIszETFKgC7RuWBtNXPuTjj/4jvqOUi+n6OBvFTdR4ieKcsuo/vdpg9uAXSzgNlqh+o+KKLZMmC1r/yQPS8gaiD/sLrowHuASJ53bUsPLWjC28fgln+QcTCP7FMDuS/f1AC9uAtuTfc7nHhQxzIwB2o8KDsg+JAEG2gSh7zoEeePUBGMqDvdsMHacDa9J/S8YDwQLgBehPSOGg95MNJ7W+QhY8KEw5qC4UJxYdcgZ19UJ5c6A92qD8gKz3gXS8ciAx2EPX/0B+4pQtSFgya27dtD4SCAUnfvNnKH9wcmn0Mf5AHnenhPVJx+acHo284kNM9KCMIJf2DeR6XrYS1IMskFDAtMOjlfYorcWP4seXKKkBdeQ9nzUO0dqAOZBePWtCkamgmtIG1mz8/iDB3HYg6uXTCfnIDYf/b/xAm8o7CgSQ4Dg6IdjZwuP6JneKg5C58OaDsHRd67dQbfKBZ4iDVP52v2UBl/XjwP/y/YUQ4LdgA/QKg5H+UbrQLAxXq/yjRgZFti2KaDEDJGxkHBKjfsZoQBJr3PPL609NO/yIJcYE3kmkYSP6ZMO5yvocAR/ifq+3nLiP/PymYr6Y55SB0Bgrlfwb39B3fI3/78AN/1xmqqEjNwECu/yewrxuOxnMp1eAOP3SPg7nNe7CB0O+D/Cfuj2t3zObxFv9P2vt9ynofLPug9B98eCDfeJzxz1ENKLoOcr1ztA9kGcg8tO/9XRCgKFR7HIwufAdtg0LR+zTMANGIDITfRwaeg1CduPQfYSNjGAjoCR3U/sheexxcsIUzNJKlcKD9I9oHkVlTayCcuuyVr4PggMcTmR+4odiIs/SH14CuCxVz5oAZIdbhvlQfBBpo/kDVC8cf9NP84u9Ae2H3QZRV9eyguFD4Ik0HTvrjvhxkqBFRp2IXddLXB93AQJ4P65/UEHTZQJ8edNyzMB0oynyriyhzaf/guTadOD0U1mYhjd4/kIhTHOXnkt9Hew3bP+baPrADZdTC4IetTblPQkHapdRAFvSuJO7zHhmE/6eb",
                    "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",
                    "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",
                    "P2mgJSK/DxG/muczHwjdHfI/2Pcc6PB4mfzzY/tQFdxjsWfpguw/tL9NohMRt31Y/Gnjtk0/6L9Q8geR2McDpSw9SBjQIprQ/iHCAYmB+FEcr+G4n1ULKWQrvxBoqmPb3tfLPNBTfZ2sCFiQJCSnw7Pg3aU3RL1r9yCHjKx18IP0ByInykEw0XS+ePVQ/+mACgOpqWkg4lxtB8R5vQ9Okw+KByktCNB2lXpnY6F0UMKdG/jn/B05UNQBCgey/iAC7E4lfQ9B/GSASNbtUaL4gdI/Yw2cUJpHonuf2OVSk4Fkj6feba/O6/G79ww5kHWg7B/+nvM6pwNJC3vwxHdPZ2x4z9i3OtAJhSfGQ+cehNGBLP1Pza7ztNyby/5ps/9JA/FgGUlHL0tz/ZMMtGussR6Yy9jyhPy43z5+GpFu+pEU9LlPlt85kQcoqw7uM8b66EqeZ2rnxTS27Sj91onCTdLNe6f63MDagHK6ga9FLB70HXT/n//iXoWFKH0gwkSxDh7ftg9elOXAI6eBrNBEzJLLTqT3y+F2u9lJ3Xjjl+xAtNRfzSQ5eNAsGNqAzgcOpV88YCcKnBAPNHr/dAeK8kEGLUib6P6RPxDuR568HlBds0+DJx3IWEkU2IhkxPIO5D0ZTQXjgbZFJfSg9RS3/8jNShsg6uBYkqM+Vf4Yv4DcTfkJ2+xTfHlmz6KGvTnuzz6GfQrs/Ld1gEIhnnuE79Tk7wkeTd+TrEcYcEZ/82+LzTzUXLuHUs/9ieztPJe8J985q8g7rLJwfBPPur4N77pr43kM4GHc2d7zHbrrcVak7DORwqOOqJyBxP9sZfuk64+ieYsTnLq8KJ1qmB/2I+wTQA6EAduH2Wt86AcR9AboMg+BRfQMEAY0DVy/oB7hQJT+hG/QxWcfRJn4QBcfpNROr33kBzd7UP9CuxXcPkg44qwHfj+Q+qGoKTe047SgIOESAt9Ahm8htXSCHlI5B0o+HtzeOGHkDjpeofdGdNtzINGB6x30ixP7QBktqLrmg0JZEDrtPEf9qYPSCeWIzHVYD6L2QuKAgnlQEugheWCHhz8Odb3ZyCh3Iu3gciDJ+A9x345m1Qcn6/jzYNI/r65WUjn6akPil/F1U4D7nlG73r+P97h7qQbiYREu7lFxn/DR1uyeAamRnHmcLErU94bhHycwl8HjuPWPwNoA5pZDkrboa+7B70nb+UeZeJ9lG1c3GzXZmc93uF7+M9i6D79njvtvNNA8yT/fZ/O8cZ3C4aXtG8BSQSfcPmT6NeHNwWPHg95DccWTTfKATnHgx0HGj80/woPSA0ExWm4cYCAAqXAjF+qgozJIv/Qfv/HXQdFdSfv9P3IgW44G2nQMcJDn/xw+iIPVQMUPXh3lQewJ9cb1yOFB/1M3qB+ezoEgXqgYofPjMXzEt60NlBI/kFT9gsLURImkLh5Q0eQdFPkfOwuR+2fxKQN5g88e8uaD6N/lQEq/nzjRdBCyYO+nPbiby3f/JvVoITiw3TAaC+AoiH2t5CBj43yb9RX/uBH5NavuIYHR7KBHX33842DxxAfKEV4m/Mbz3JJwnXjsp5/+ByvIONIw+uHAbh5Q+Rl/5sXugSeNbdnQi7gywZgLukRhr5sqqTYvdbRH/kctQxmQwCmtsubv67T66Ms/u+RA+dtYED9IN5OX8aDMm1z/xvXgDEPF2MWYLHogIKs/7j664la6eB7o+DftN35QYQNZfIarpDBQG/8D8mL/Se5/8jnl787NuP6B5PNA8s/C3w+QHOdeY4TxAfz2TwE5oPs89+WbnXxyGQj/2b6F5fOY/4EA/zbJPUAw64Z/wHjuI8vq6T3G7ZPOEP0fe64Ge9S9qylzoEL/s82dd9bDk3L/Pvd79LyNNeWyNGmeOJF9kt7zadR6xBGXG32+SaKSDfl9et/fEAdCA5mVIUcPBJgflMg1NIcPDvAfpOcrfrqFSzl4Vkod6E8AlJr9k5TAVzgAiWFiVBb/uzgG/A+6lN0z+MdQBmJOUFU9eJDDk1cfRO0PklYeXd/PQMmzBycbwMnb",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "2JgX9RBC783OTlLT1FVWVxQpNogRIx5jmwCiTYMU2as/ooSJFi5ewmwZH6NlvIy+vYEDhw04b2xcs5khI80ZGD8ZGV42Fy0GuHhspcWTHFG9/oGq48aJGSdgWVM57JvQ8BAX/g7PcAFTs8J1JuV1TGHCpGTko+ODRsYGjYlHdCD453c9xGs8w29vmZ/uyruj21d1h3pzQ1rTQ0JpPmi5twnCHieBmsvmgFV6IYCVWRiQynI8SVnIZygBT97Z0dHRydnJBAqciTEUkxQn7kO2uGn38fGi/QAF/XzT1C4UA2k2I6TttvS3urpf3W5L3+XloW2/q7nR2e316ULDQ8QPEhIWFjaIIElhR56CllCJqbkpfFNT8LywLR+qL49Ba15DvHkOH0LoThH3DD3pzvDTveGpmsNZXfWHo0ihRVzFihd69DK2CRr6xG9s0ufQpOfhA4g+DaJVi8SuR6IkRvEmULYKKFI07KdUwXKAFu3Ci44xJqZxM2fSrInZxDPa6Bq3gQPHc7tf+LtxXNfeuHFDdo0aNDSuY2Vcm5mhydD4FjPj+0uXvSVGjKXKp7Rg8T+BvT6TFEZar4sQYf2D+Eg93CPHael3DRqlv4wXJb5bjJIQ8UGjdjhsKir6mPTEaGio7uD5zWED57WGzevQC5+al9cWKh9nWl5jVjhcSeFfysnDenIS0jFC5PcDSAeLDx4cEgYuAirqPgabL/Hu8LCd4bcXLd5eellYVlVTc481FNz1nd6+mdy+ldjY3IiE2L6B1q5/1B73qMFdBWfHnc0JCzsaHTAxYgrIyjEQVGW8nyGkHiGgHOTzk396fIAyDhosXqSg0ZqRhHBz19Te811be9D3B4jobm9MV39b0O/vwRkjTFJW2J0jDhqq4aUdXncNvV1vRKOIwkXD0eGNb6tj/2tsnKkRxouMrSXLvt47vtakpBAp+X1FBhvua6bB+K51ZycV1aSE9PbWxgb/rNnS5pCt0TlTQFfGkaOV+4ikMpPSUz4iYspHRUo5ySgpJx0VHR1lHTJcsGAhA0XOUIQD49qYwxvR3r6dp7vW420L8n5hNp+47Ue7Be22t7i4OCcpKqusLL0V53F9hZHdTI3t7X+Pm7vL04eI9wvciYHaEFGxgSPkHyEjSE6gPCaIfeFLmLjGx8A1buZMfAOHjh07dsQ64m4OXB2Hb3e8YbMGB44bcayNGjTORcZXi4x/v1VePNZTXmgnKw4n0URimLIooRkhHzf4fqEOdPAX6z2O49y+aXDZ329ld11VR0c358SUBBf35hbU9hiI7V8fNS9P2m91ysreRofsbMSOpoAXow4FXBkQySpDPU3lJiWp3LQE5ZSfmJqamjKOFDYyDhUpYqzIKWag4PAEzczhi2xz4Xq6bv8J8r5dyAd++9FAF9pwL0JSYtp0U1VXOk9r63Fpvi6w+/ndDO0L1trg5Ojq8PR04v3+NoMvDt5B42HiogPHDRkZGaGCZaYFzs7OT9AMGzTnO+hPEBr0RCmqauurJvEVe/QtYAjRRuIUS5w8ygaza5CJRaNGxzjc6Nix47a7x3F1Dx65O2LcHjxy7JDNca1Gx0aD498nch3CQmwZT5iUoB/8hoB6T5GBlnsbhNH+zBY8Hgvr8+Pa0srKq7prkoP7hd6ugd6+ubazbnLGnuYA2JMePF65sEkrW1FFZWUqqatMNVWVrbCmqDINFTYyDdgZ2UYLFlnGixWZBYwVObVGa94QRER2QOXyX2oGPxT0040D+sIFwXI+MNx/Yg0HtIV0nNHpjqS06+4Ete2idp5V1tbu69ILvMTIDpj2NDa3uLk6u+9EBouLDQ4ouBsE2sF39AAihIiGYARJkiVOokT4FCtYLjnBC4UzbLTl27zZl4cz+8zX3u7Md7/wN/Ow7mbGuJqZj2ffsLGspIzPVJKp4IVLhestB/wKhQmTktd/4iTC9xLI7yd5/I88XheBMARCI48djA1oIH7PYJC4ovBaRQrD67sWfrOqnupREiL8Hn94h71fNO9aw93jDHbXoXaHP+kOc84dxqzAtnZ4Atth",
                    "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",
                    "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",
                    "DcvHM2K8YDHhVyHhO8Vr5GFWyFTH75eeaPwuwXhNYkSIBhwUDf++Kf3wHjige7yomPj2bdjG9gOuffup/X1pv97Z9x3ZX1dWtoZ2MKwqLq2pKCcpJs2UpIRU9B0iAgL6rQ/QbXt+XrsD9DgKfv5GB+htEghd1kDQvxwokiuiY5Q/+BhlNqOhXHQElIN+enLPzk5OkCABAgIFZAIECGQCAghgAAEAGECAE5Q5MnNZGDM0R7dGF+oCBcFEQkNFm8iICQlpqanpXWBiZWhqbW90WqyszOzsCzagTvvgYeLidoNjbIzxDgHWO2QEeO8TYL8K8YJK/XdMTS14Tk89+AtxYYx4DaIeQGgGH1GixHawH6jYkd+TE2rc2BWeI7a8jn15HvryQTbmh2jMF/nmi2zOH0miOe8EyqXszypXDtDCZWP4EmZnOJlYNGq0KBs4s7W3uN34Qwx7P9iCiPOhAwcOsWBieGsoTZYgOVKEyKYFIJqZj3VgXuPIvHws4zAqUFJ4lbxGIeEw62oE1NJHExAaH3yLAOFhUbRBKOJj0EPNwetMzE1hwfUEv2/JPr5vSD29PLy6x4oM5r4R474L3d7e3NjYfr61Pw+NzuxN7N82tq9rNbDrs022df3VdWWVdXUqKKffaen7TUpJ37BXSCg3KAj3R4gn6E3O0NDfEChC46aAo+wjBynzFRVlpKWhHFQElH+EgDLPD4+PAp3so6Mg5xQwAAEFZAAEcF01bVVtzSlSW/Nrqmp+VUXNrKuneROHhb2xMGgPsk26EG7SgbpG3yEjHy9R0Tb6kDY6OmJy2khRVVdaYJ+i+phZ2pobnNy/5k72up2mttnYXrjbHnfGHfdA6+1JoHDEL5Kirrbe8bAtXuwJFIAI+WWmESRTQEFBv7kxbu3sh284IdZ4QCP6L5oNHETFfPHiJQOGf7OE3nsFdMrn55FOIp+dQDh3WLih+cLyFcWEUQgdIPkK4/7c7M7SvjaYVpbVt9WnpL6EhHR9ZGRU5A0CGjquT4/QbXeGgg5HwdDQbwsM3RJwtEckAVIOTErKS1BGWcjJKAc1EeWiJKKMdDSUl4qC8hLRkA7PTibggIEsAAEEAGD6ippRVV1Xc+vq6mo+dTXNJFaMyB1gaMiPRRxltWLF7oM7lKvUExMVAcVGQUNFO0kJSUmJiWnqT1LH2lPn+rJ62JjZs552rS2vw22vsI12PY32Pr0WqNvejshgw83NvXHX3cExIKUO3KDa8MMVFU2csdHx8XFykkIFS8vLA8nkPBEjSJo8uQCKAcOxZNnyDF7AXFT0Zs6kWdPmHUCECBHCC8dfEN5uiNsR17Nv2oCQhTUaM2XEbPDypcuGW6ESBbTJBSSen0E+V1RSUnjswAEog8cXEDEb9fC+59DMHruxrYU9RgMjG+vSuqqqmoL6fnJqYmJKeoykdG2U9E10VHQYKMgo94eoiOi2CohOq8CoQNFzCRjdSyBJlgqCpfxZxJTnmqaUchJVUn6SUspTUUpLmcqJCQgIKCPIyckEFFCAqysra05lXc0lMrgQkSl3bObBJol5aF7ervTG6j65uEHdpKKf7xEQjLSVlpaWnJyiqqqs/vWrsJ2VpfW0NTc4DSa3xT63y16HpxZYiMhAx70BY+ODR0sLoBo2bAbn8GE3eAgS24GJ/cD0EJ7K6vrICCkuQcUKFzBo2LhxI8cOH888kG3B0wiS/fkmT6JQoWIFy87wLFu6bA1izJxJs0Z3+NBGg3ATh9YWNzcecS8MjxARd0eIgDWubRw3JESsAfGnCaHPePgu88HDH0Y09sIli4bDWDK8yhQNTpiE/ktAL/zo1LGJwwIMVlXUUhOPjZ+chY8zCS0FJSxQtPsR5wbl4PDU1sbiMS8wrsNcWVcbC2tLRTm9aanpO2np8dHSdZGSkBfo6Lc/PkjH7TF67k7RcXWMjl6bAKnobgoYnbaApMcWYMprktOUSYWaMh5UU77CespbXFlWVVNNAZiqIM2or6ZZVbWVNZ9oXc0cLLwYzYxAMPPclrrYLlmtP9E+/QgX1+lIud4l",
                    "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",
                    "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",
                    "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",
                    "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",
                    "kbjBESVMNOOh7EYvXsCIMXMmzV7DZkeQjKMnJ9Te4n7hr5cS7lL4N3fCF9eWAhw3spNqJkzGZ8qQCfPF0UsXyMNaDnhwxUqVKY2Ho0Bx4mBRcTEWAsQH4jWP79Bx+K+NwsOaBuHgXrHg8X51bU3lIz1RgoSIf5iji9ucmJdolJNlY38EMQgPvBQZJGZhXX0TVk358T09feM9PbZjWjMiEwML0l9dPoe1fO692rkt1M5nm/4GqcDfJBVwOEgD/EwSgR1PkhLk0qahjEeFlZWdrrByk1UOYIDSVNUswtVEDo0RmhuPNCgsIxP2qNmkV1XdAvlIeXmmqGIfLA0UFCZGdqOysx8h/U2Objc9vW7jbar37aov0FYXzNL6odY6omKDRgg77JF7k0XYZ5+ksNNeudcwNTd3m5vbQzPsuG/Qc3Tv4AFEiBEl9t4eX2q84A82FmwRG96FPjyM+PA0bOCIExn40A0eZBdB8iTKH0yxgiXLlnfRETYYLXkyZvaEn0mjJ8juNpoCnFldSWu7LY+bG1da/uutjLuXcC7ubQU0E/SZyW8zZMB88RK5JdLR8YoVKjvKAyaM10scMP67SANNZJHB93kofudA/LeG4WE9o5CQxYYF/PsDfKrp3vUJE6Mj7q5D0Hmo25BBDs7tcOfetHCplkZBUkLZHwk5Fvb4QQOvRMRDrazvQauq7wVU331S34uCelzndJiu6bHcktJjN6Tvqx0V/WVFQ3/Y/vIKwvJ5t4pKihZOnKMCs0dFBAqfIOnkC05JGS9qKm9RVeWnqisAMoEsqmqqapp6YYaF7CdlL4NJwVE6E26PkzfBn56gorK2vLTYhps7E+DG+qCW1pgZGqUFzwsYNIi+7sPxvld6qsqq/44ixQoXMLThaezDG4qKe3EIkRvZjI0QHB8fryVStk1MeTdbVx5ObElrqy+PG18+F7a89wt7MWHcbTsb5w2bNRSe5gzlYR1bZgyYScnvLhIec5l8rCXC422AlSqP31QcH28oTpYoSXIE1kMcKF77WPzesaj4olDw+rCD16+trIGpfyf6rk2Mksj7cHdnB+r5zbdrzbZry8q1xjDELcIsrD2qqLim77c1NSWko2+xoqHvexENPda6AprieTeq57ZOOrddUkLw2SQDRwWQKSqQoxD1ZFQkpCwH9YQUdSWV1OH0NXdAdc2mrKwjMmeOyYwGZqwHUi3T98CbvjpNTl8pKdgq5tpES05Z5+ry8gor+xqbGxxcnNzd1tt8faaoXwD41wvCnvAQcXGxwYUQaWx8AAkJGcnlEuLkYrapUKGLlwlaJq8NwCIpQYJkhOsoUJ48XgmExsdEGB3waCDjkAUh4QdPBU34XZcY5dv7BuEhLw/P7rEGDBc6N+N+C3HXmW5o3xHOfsiy70eysUUGP/Qy7PoHA//69qqqfrypqKfrOaenbzc1Jqb/LEljBR2u8vmXSsppSUFSgtciGTiuUYHfvjEa4G6GCPSo/cnJR4aCciCUUma6ispKV1JZyYpqaiov5SwAKaoJE6quqiWyayuI7Jljso/tS9k350xO3Zwl786ZnmChZ8VE5/pacoqSmnpe34JjaRGeq8vriw4gPEK+DG3N8m1unJ6gGDRs4KCv9w96j+8kTuxSvcAUdf99tfVVxR5kAUNGjc3gijt6ABFCZDcaQbKkCRQpf4SscuUALZfAZUuCEVMmFo0aTZmr921n48C5lK3csWYexguXLhSyULjGcsVKlUOJAOmIBMLePhANYVGcVXWL6Pv+oPdrzmvqCfuPiV//F2T9fFZ/nlybUzwV9VN7hOC4RQdeW2TgskYEzoaIwG99cvqaDAHlRKijbHXVlKWqpLIUFVXU1NQAqKakrx6y6AzM7JiE8GRkjHJ7FCh5c5K+O1eCed4U9xxK+xwqBnoUVdWVli56F9iRxpKexuYWN0d3t7dgZz1Q8F0nPGSwyAhhkzk+RkpO2GyvcJnJ6QmKQYO26wBCRIkTpTGgaeqq66sKXWgI6wLGjK2IIz8VpmspT5gsUYIk6ftIESJBgPQwMiISqhGk",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "QWounN1I+HEWxP9ZhYMCeZcXNZD4Bx4B7nd+5ZCoP6izFXkM3xzIuJAVUhshgLITyz0ZHwpbPExBSpO+o2dqXLtlq0vWcVAEkIrNBqrNwp/au8U9dm7BeoqsA3FR7IcL4/af4oN63eg3Rjw3VHieYe/hczv+PFTNBe5zuw3m91H/ndkrx0ni+Dq02QMeJp4OUanTGT7UceapROituYo3Z3tIN3miC81+d355DgvVi5gfIvsQNv9s6xPhT/onze//O8F7Ij+I/tGJz1wT3gfSNjRXLkUWH+RfEoGlHANN/37/kJEPuyspC7EPwcOEHlZI1X/XibwLIWY2IHUk8yD5IHEbBD9k4sBI1l0IpPu++xMHMv+DF/9Q5CDVf8YYXj6o/vsT28fh10DgglAbV+dB248s7C8vHmjBznpB9T88MbfCnn3BmQQuZCr+HCN9xcvEPu63NBZm5QOZVR76n8J75sA+Asr+Ycd5a2IWlH04XKBhF5we3EwxfxTOcoDSAeeFq5Ut57wtoXFF77ne9Z5CdmvdMg/2PWMfp+v8QmYg8o507km4dloXwhGTfB4Ku9p7gqyox4NyxXcmnpO5FprtW8uuEbUxwOs8tfbWtlxdk5m0UZWnjRDyA5R86AfiKrND4HvYSb/U93NEB0x5HlHdqPj0XcyF/JHzvOh0pI46KcL6++MH/w3lbPs9buDIQT5Q9W/sRezQhSh1z0OMbOH+J++nsI/aQWUpA2L0fyZ3QkT2oPhH8gfhP8CYPv+HXWhm2n/sgXwQSiOlxY2vB40cBG0kEA80GctE/iMTHwQWvqNP2sepZpetXLX/IefBvQ0ECMpwdyHaueJr9TXbmFG/POimLGJ4GJ7O6uiRZObAi60ww7+i6+7FMvtDDzSa5XptWRj5eiP/vN22rQ/LGcjd9p/ece+SzvEq132W90zwHqXJFpqWUdfRsxhsX8+pdkR+WLOO+PzaN9t8Tv3Cl5N4bv2ZfUj/WK98fqdEc5t2yN3GQBwDp9y1D1PjOBfqLlQC+W3I0rfs/xnNgv+niVAkyLUKApMbNyR0H9DGj9H/3Q3UWugdl//Ig8yDtEcTAvxPu294ofLvzX/mhvl+IEmduPbR/2QDSZn7dvwjOu3Vv6l4iPRgoF/oPFybkFrYjf/obHJe0NhwHILPLi/0lXbLvu2Ga3r/EzgGGQ3/AD77Xs4zHGfne4efGGglC8Uh1zw3AKa08hp0v85634hoKjQGvrIAhwYSH3zg2hb+lIPLe5iIvIL9b9EaAzX6T33vtKF5YJzHPxrI0PcdCI//6Fnv69atamlL3riy2/aWfMN4dkHraxtpA3keqIvSuL+HMo6QQk7SdP4hYiAiEgYo/eE+LLhQ1nQE5zlQpbBtIG0uVIKh/zwGolX00NZNKDPBRe1CTHHjXzCSqs4Lfaz/QBIPNogc1GRdH6RhowbSg8gTafVCAN1HbLmcG+hfpHtQ/8Op6DAQ6+KIhtXGw7v+JxsIZ+HiXoe4+2j5HYg/uG8WtH10kE//9sHpkNdA8oKIPUJsyTYQog/SD0pxVmY9YIVf2z+Q0428MMpS3sKD+O+W97j/Dc1zcM/DDTRIbjZP9p7Fz3DowG2f1uq3RMQaqP++4X6CMgSDVR/oUJwQTPJPLNgf5j8O2LkAf6CJP/s+682H68hTwBN+Qf6ZCqg4r/V2CFDxeJCe7yzoO7aX9QO1OhYupBO1sNVxeGwoHiH2cQs5Ogfofil6kF5kD6K15KSHUHrnUh3EwAPJGogFJh9EcOLftlkmPPoghw13RIwOSrmb+w/1H6o9koO+DbcXdKX7uiZWkJ6BIoi85e4LCpQHVfbErn+c87ILbz6cBeZAqBpxfUGJ/TtkCx55Bh3kYocPVNkN6qibXpDW4GM+EN2fpx1T+Tqgj9gIXW5ZXuRCE0nMuwz2ubqB2sjYjvwivQJgUvmmZ+0NgPvkCKdUN8s/Trdv6MDfBjLrq34dR/lH7D2+UPh/HBmazzkZVPyZUO8P9qL/6A5cu3Op4UBONhw2/fhUfUaf17a46N8PtU+4TKCb",
                    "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",
                    "3Q3Q4kD2okbxeMOjHKBwkx3UDghvBD89lEnfKj4grrY7uJmp6uiO/PwTHPzk2x7IHxhsVopo48dAcdvE1Z6D+B/SzyFgzQwL8UCID9GrHDRLDOjqGujZEM69Yvli7LEQEV/QDK5rIBachMc//j1k1vj3zG2AlIw+CNPt/sf0GsUHbv+PofFUtX8qRWqJYAdYvD6PAEB7the6VR6kqUq+6xRG8w7mDszgS/P5G11YHhQhX63dBwrZ3X1SLm+d/D1zQFpN+icDjfQDvsDbP31PHq3wQ6o1feyf9CHvAbw3M571wl0ebyBjQPCQ/NhfObzYHihsOCtsQBeIScoZiB5UeJnQMC6IOFTw9Z8zDyWuNYW2j+tB+jw8LzJw+TslsoFFvX1jPVDqHxrifLa/+GQULv9TITSwj9/TeBlrrfO2u/OIaB+gg/Kftp+nPlCiEySWNP6AR2v+MfCx2PjanQPJXvzT4foeccB9QC9dMPmfHPbHxp7pvMs6QgH/nncEBLn/6ICBiLJzgLjP2sB3FZ0bCFplvu3ns1NsAcihsCvv7gcZGk8P2ws34YMQeTH+2ctBahfmwROcdCAGgtS8m/KF02xCMwOtZIHEQfCPc0Ck61ZbKPd1ELJLfQdKM//hAAsHPlwPHxTj3gvSkC1EYB3AoV0YCP5HMJELeZHRoSbGxnnim/4MRcY5yE5kuTrbQG9BqP+gvETTtQVi9+MWvEu11H75j4/AP30aSLWBU98x391hfWAs/zcLrXr04wPSYiBwcymP01a4/g8Isnn7mK0jnt28jiKE8HLgH7voL/IV+dePtf1AlKSeA1DZPz0fTf9py7MtMUCnurWZ5/ib3O4Wyvab8spxkBzhinUG8FJVTA9isebZd9pE7DPt/fKScnYEkLD/+fX9UAvqOnpecgNLvcwDhAJJdCCW8Dj/z/28G1SqelkwpC24AgQwK32wGA5HrhuUDjR+oaKjhz78lQVnvgqC0S0e6Mj8h5xXgIFndhi4wAy0+J5/ctZdJ3bY3utRirRP3kMnbYbE6D+vFZD7tEu+I/WoPK+FP91THvaRV48Q715PG/mPeHs9dh87H+Dlnpk2A/TFAacHss+93G/JhkY77+rJqy1WfAaK85/MvcdqipDEuqh92YeZM17DlJwYKhM/UIQBu22nMh0sdjuPBVwZ54Bat0MxQ/n8EwuQt2ikvd8PpTryNw1xwKmLkpON+Cvi1F0I9uUGiDqQI4mDKmD28FsTziLPsxM/1QQpvJD3QAhGyMEvviR3HLV36h9R8uC+OejlDvT+gQNf5YM0QNhwLQxU/5SbAA7IesWZaI+DC0KO1zFQKnE03StZ48H9HyT1tdRC1yE9qIOnwIAucw/E6gAfBshi/4Pyb2O8R4yzbxeZvO2PXdBi91Ewz3T8idLbd/Q7UO08Y3a6A2uAlJ199zmKjqP3+fOR/8e2+1TzGWsjjqZUkGSg5yI2ifchQKw5c5gfRv/xAQm48HS8DKS9Dc+n5Ga5ncmtfeD5TekwYeF65EDCG8dv8X77Tqu4dSSB9gdeJqloZ1Lss0YNUNqSjhPif44bbuRR6jwA49PYPflYY/rz1b04RIaMteq9k+h23D3gRyRF13uqT6uPByIYLkzFA00UGMeYt3WQ85A49kIS9EFhWBiYZ0GK98kelMjMgeD6A1pMx0ABBQYOsF+i7wfedT5Eee+Dl3N+oH3uaVsEI7X8ZCAotcC1nuP5zWO7qfX04B8dD6iDU899XzdQNqcLPS31gQwX13oncM9bkHZAVS4Q5le4eTuv+YQL39HFAt9jFVVT4ju+kWT2zvmAkH3UfP4DValsEdsco3s0QHGe3vsQLazTja5OgqfCmx/yJrVrcLBgjqKUgXwH29AVMW4u2pUfxPQGstEFXUfAj10gWhqduE7hoPsDyc0+0vUhwTdycTyQ5QCtHhTt8B8N/43Xrz4k4yD8j9CtELqgoCoe/xnrQDXz30JWdNCTRtw3uaDrSMZBNvIekL3jmPk/UJXWMEG8/9qSDwuhfxBiMzyT9C/EBTtcctTkZHqo",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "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",
                    "Em40QaSBbI8y1//J5//THRAhWZC2U6Nzvs+N2n4+HgSFFOYhgTFo11Ht+UATuwPpbbHvuWmX0Wogl5VNsfnIVQcEEpSSv+G/FFH9qXc0PQwSDfaJYPy1jHTOB4CFfMtL+RV+ne+g21zHsctAM07TJRz2Mbjq49uNGB3k6oHquB8R7/dZ9vn5CZle4vkfjeCsJQajbQSRv4/Hng5UPfRzgVM0cNFuEC6U0XOe+GCE5jha8QnH7omq",
                })
                local asset
                local ok=pcall(function()
                    local codec=game:GetService("EncodingService")
                    local bytes=codec:DecompressBuffer(codec:Base64Decode(buffer.fromstring(data)),Enum.CompressionAlgorithm.Zstd)
                    assert(buffer.len(bytes)==320*320*4)
                    local size=Vector2.new(320,320)
                    asset=assert(game:GetService("AssetService"):CreateEditableImage({Size=size}))
                    asset:WritePixelsBuffer(Vector2.zero,size,bytes)
                    wheel.ImageContent=Content.fromObject(asset)
                    table.insert(ui.art.live,asset)
                end)
                if not ok then
                    if asset then asset:Destroy() end
                    -- Mesma orientação de cores em ambientes sem EditableImage.
                    for y=0,127 do
                        local dy=(y+0.5)/64-1
                        local span=math.sqrt(1-dy*dy)
                        local strip=Instance.new("Frame")
                        strip.BorderSizePixel=0
                        strip.BackgroundColor3=Color3.new(1,1,1)
                        strip.Position=UDim2.fromScale((1-span)/2,y/128)
                        strip.Size=UDim2.new(span,0,1/128,1)
                        local points={}
                        for i=0,16 do
                            local dx=span*(i/8-1)
                            local hue=(math.atan2(dx,-dy)/(2*math.pi))%1
                            points[i+1]=ColorSequenceKeypoint.new(i/16,Color3.fromHSV(hue,math.min(1,math.sqrt(dx*dx+dy*dy)),1))
                        end
                        Instance.new("UIGradient",strip).Color=ColorSequence.new(points)
                        strip.Parent=wheel
                    end
                end
                loaded=true
            end
            local function marker(parent)
                local dot=Instance.new("Frame")
                dot.Name="Cursor"
                dot.AnchorPoint=Vector2.new(0.5,0.5)
                dot.Size=UDim2.fromOffset(14,14)
                dot.BorderSizePixel=0
                dot.ZIndex=3
                dot.Parent=parent
                corner(dot,7)
                stroke(dot,Color3.fromRGB(255,255,255),0).Thickness=2
                local edge=Instance.new("Frame",dot)
                edge.BackgroundTransparency=1
                edge.Position=UDim2.fromOffset(-2,-2)
                edge.Size=UDim2.new(1,4,1,4)
                corner(edge,9)
                stroke(edge,Color3.fromRGB(12,12,17),0.18)
                return dot
            end
            local cursor=marker(wheel)
            local fields={}
            for i,name in ipairs({"R","G","B"}) do
                local y=12+(i-1)*39
                local label=text(body,name,30,13,ink,true)
                label.Position=UDim2.new(0.52,0,0,y)
                label.Size=UDim2.fromOffset(19,30)
                label.TextColor3=({Color3.fromRGB(255,134,139),Color3.fromRGB(129,232,168),Color3.fromRGB(129,192,255)})[i]
                local field=Instance.new("TextBox",body)
                field.Name="HitboxColor"..name
                field.BackgroundColor3=rowBg
                field.BorderSizePixel=0
                field.Size=UDim2.new(0.48,-40,0,30)
                field.Position=UDim2.new(0.52,24,0,y)
                field.Font=Enum.Font.GothamMedium
                field.TextSize=13
                field.TextColor3=ink
                field.ClearTextOnFocus=false
                field.Text=""
                corner(field,6)
                fields[i]=field
            end
            local reset=button(body,"Cor padrão",true)
            reset.Position=UDim2.new(0.52,0,0,129)
            reset.Size=UDim2.new(0.48,-16,0,30)
            local light=text(body,"Brilho",28,11,dim,false)
            light.Size=UDim2.fromOffset(42,28)
            light.Position=UDim2.fromOffset(12,173)
            local bar=Instance.new("TextButton",body)
            bar.Name="Brightness"
            bar.Text=""
            bar.AutoButtonColor=false
            bar.BackgroundTransparency=1
            bar.Position=UDim2.fromOffset(61,173)
            bar.Size=UDim2.new(1,-81,0,28)
            local track=Instance.new("Frame",bar)
            track.BackgroundColor3=Color3.new(1,1,1)
            track.Position=UDim2.fromOffset(0,9)
            track.Size=UDim2.new(1,0,0,10)
            track.BorderSizePixel=0
            corner(track,5)
            local gradient=Instance.new("UIGradient",track)
            local knob=marker(bar)
            local hue,saturation,value=S.HitboxColor:ToHSV()
            local function paint()
                local color=S.HitboxColor
                swatch.BackgroundColor3=color
                code.Text="#"..color:ToHex():upper()
                local angle=hue*math.pi*2
                cursor.Position=UDim2.fromScale(0.5+0.5*saturation*math.sin(angle),0.5-0.5*saturation*math.cos(angle))
                cursor.BackgroundColor3=color
                knob.Position=UDim2.fromScale(value,0.5)
                knob.BackgroundColor3=color
                gradient.Color=ColorSequence.new(Color3.new(0,0,0),Color3.fromHSV(hue,saturation,1))
                for i,component in ipairs({color.R,color.G,color.B}) do
                    if not fields[i]:IsFocused() then fields[i].Text=tostring(math.round(component*255)) end
                end
            end
            local function applyColor(color)
                S.HitboxColor=color
                ui.savePreference("CombatHitboxColor",color:ToHex():upper())
                paint()
            end
            for i,field in ipairs(fields) do
                on(field.FocusLost,function(_,input)
                    if closed then return end
                    local n=tonumber(field.Text)
                    if (input and input.KeyCode==Enum.KeyCode.Escape) or not n or n~=n then paint(); return end
                    local old=S.HitboxColor
                    local rgb={old.R,old.G,old.B}
                    rgb[i]=math.clamp(math.round(n),0,255)/255
                    local color=Color3.new(rgb[1],rgb[2],rgb[3])
                    hue,saturation,value=color:ToHSV()
                    applyColor(color)
                end)
            end
            on(reset.Activated,function()
                local color=Color3.fromRGB(110,225,255)
                hue,saturation,value=color:ToHSV()
                applyColor(color)
            end)
            local drag,source,wasScrolling
            local function finish()
                if drag then HitboxPage.ScrollingEnabled=wasScrolling end
                drag,source=nil,nil
            end
            local function move(point)
                if not drag then return end
                local size=drag.AbsoluteSize
                if size.X<=0 or size.Y<=0 then return end
                local x=(point.X-drag.AbsolutePosition.X)/size.X
                local y=(point.Y-drag.AbsolutePosition.Y)/size.Y
                if drag==wheel then
                    local dx,dy=x*2-1,y*2-1
                    saturation=math.min(1,math.sqrt(dx*dx+dy*dy))
                    if saturation>0.001 then hue=(math.atan2(dx,-dy)/(2*math.pi))%1 end
                else
                    value=math.clamp(x,0,1)
                end
                applyColor(Color3.fromHSV(hue,saturation,value))
            end
            for _,surface in ipairs({wheel,bar}) do
                on(surface.InputBegan,function(input)
                    local kind=input.UserInputType
                    if drag or (kind~=Enum.UserInputType.MouseButton1 and kind~=Enum.UserInputType.Touch) then return end
                    drag,source=surface,input
                    wasScrolling=HitboxPage.ScrollingEnabled
                    HitboxPage.ScrollingEnabled=false
                    move(input.Position)
                end)
            end
            on(UIS.InputChanged,function(input)
                if not drag then return end
                if input==source or (source.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then
                    move(input.Position)
                end
            end)
            on(UIS.InputEnded,function(input)
                if input==source or (drag and input.UserInputType==Enum.UserInputType.MouseButton1 and source.UserInputType==input.UserInputType) then finish() end
            end)
            on(UIS.WindowFocusReleased,finish)
            function R.showHitboxColor(open)
                finish()
                if open then
                    R.showHitboxPlayers(false)
                    R.showHitboxParts(false)
                    loadWheel()
                    HitboxPage.CanvasPosition=Vector2.zero
                end
                body.Visible=open
                paint()
            end
            function R.toggleHitboxColor(forceOpen)
                R.showHitboxColor(forceOpen or not body.Visible)
            end
            on(control.Activated,function() R.toggleHitboxColor(false) end)
            on(HitboxPage:GetPropertyChangedSignal("Visible"),function()
                if not HitboxPage.Visible then R.showHitboxColor(false) end
            end)
            on(body:GetPropertyChangedSignal("Visible"),finish)
            on(panel:GetPropertyChangedSignal("Visible"),finish)
            on(gui:GetPropertyChangedSignal("Enabled"),finish)
            paint()
        end
        toggle(options,"HitboxIndividual","Jogador individual").Name="HitboxIndividualSwitch"
        -- Seleção independente da mira. Cada linha existe só enquanto o jogador está no servidor.
        do
            local selector=button(options,"Jogador: Todos")
            selector.Name="HitboxPlayerDropdown"
            local list=Instance.new("ScrollingFrame",options)
            list.Name="HitboxPlayerList"
            addDropdownIcon(selector,list,true)
            list.BackgroundColor3=Color3.fromRGB(24,24,28)
            list.BorderSizePixel=0
            list.ScrollBarThickness=3
            list.ScrollBarImageColor3=Color3.fromRGB(115,115,126)
            list.ScrollingDirection=Enum.ScrollingDirection.Y
            list.AutomaticCanvasSize=Enum.AutomaticSize.Y
            list.CanvasSize=UDim2.fromOffset(0,0)
            list.Visible=false
            corner(list,7)
            local layout=Instance.new("UIListLayout",list)
            layout.SortOrder=Enum.SortOrder.LayoutOrder
            layout.Padding=UDim.new(0,4)
            local pad=Instance.new("UIPadding",list)
            pad.PaddingTop=UDim.new(0,5)
            pad.PaddingBottom=UDim.new(0,5)
            pad.PaddingLeft=UDim.new(0,5)
            pad.PaddingRight=UDim.new(0,9)
            local rows={}
            local ordered={}
            local function label(other)
                if not other then return "Todos" end
                if other.DisplayName==other.Name then return "@"..other.Name end
                return other.DisplayName.." (@"..other.Name..")"
            end
            local function paint()
                local selected=S.HitboxPlayer
                local caption="Todos"
                if S.HitboxIndividual then
                    caption=selected and "@"..selected.Name or (#ordered==0 and "Nenhum disponível" or "Selecione um jogador")
                end
                selector.Text="Jogador: "..caption
                for target,row in pairs(rows) do
                    local active=(not S.HitboxIndividual and target==false) or target==selected
                    row.Text=(active and "✓  " or "")..label(target)
                    row.BackgroundColor3=active and activeBg or rowBg
                    row.TextColor3=active and Color3.fromRGB(110,225,255) or ink
                end
            end
            function R.showHitboxPlayers(open)
                if open and R.showHitboxColor then R.showHitboxColor(false) end
                if open and R.showHitboxParts then R.showHitboxParts(false) end
                list.Visible=open
                if open then list.CanvasPosition=Vector2.new(0,0) end
                paint()
            end
            function R.toggleHitboxPlayers(forceOpen)
                R.showHitboxPlayers(forceOpen or not list.Visible)
                if list.Visible then HitboxPage.CanvasPosition=Vector2.new(0,0) end
            end
            function R.setHitboxSelection(individual,other,notify)
                if other and (not rows[other] or other.Parent~=Players) then return end
                S.HitboxIndividual=individual
                S.HitboxPlayer=individual and other or nil
                ui.savePreference("CombatHitboxIndividual",individual)
                ui.savePreference("CombatHitboxUserId",S.HitboxPlayer and tostring(S.HitboxPlayer.UserId) or "")
                R.showHitboxPlayers(false)
                R.refresh()
                if notify then
                    local name=other and "@"..other.Name or (individual and "Escolha um jogador" or "Todos")
                    ui.notifyCourse("Hitbox",name,true)
                end
            end
            function R.selectHitboxPlayer(other,notify)
                R.setHitboxSelection(other~=nil,other,notify)
            end
            function R.nextHitboxPlayer()
                if #ordered==0 then
                    ui.notifyCourse("Hitbox","Nenhum outro jogador no servidor.",false)
                    return
                end
                local index=S.HitboxPlayer and table.find(ordered,S.HitboxPlayer) or 0
                R.selectHitboxPlayer(ordered[index%#ordered+1],true)
            end
            local function addRow(other)
                if other==player or rows[other or false] then return end
                local row=button(list,label(other),true)
                row.Name=other and "HitboxPlayer_"..other.UserId or "HitboxAll"
                row.Size=UDim2.new(1,0,0,29)
                row.TextTruncate=Enum.TextTruncate.AtEnd
                rows[other or false]=row
                row.Activated:Connect(function() R.selectHitboxPlayer(other) end)
            end
            local function reorder()
                table.clear(ordered)
                for other in pairs(rows) do
                    if other then table.insert(ordered,other) end
                end
                table.sort(ordered,function(a,b) return a.Name:lower()<b.Name:lower() end)
                for i,other in ipairs(ordered) do rows[other].LayoutOrder=i end
                list.Size=UDim2.new(1,0,0,39+33*math.min(#ordered,3))
                paint()
            end
            addRow(nil)
            for _,other in ipairs(Players:GetPlayers()) do addRow(other) end
            reorder()
            on(Players.PlayerAdded,function(other)
                addRow(other)
                reorder()
            end)
            on(Players.PlayerRemoving,function(other)
                if not rows[other] then return end
                local wasSelected=S.HitboxPlayer==other
                if wasSelected then
                    if S.Hitbox then R.setHitbox(false) end
                    S.HitboxPlayer=nil
                    ui.savePreference("CombatHitboxUserId","")
                end
                rows[other]:Destroy()
                rows[other]=nil
                reorder()
                if wasSelected then ui.notifyCourse("Hitbox","O jogador selecionado saiu. Hitbox desligada.",false) end
            end)
            on(selector.Activated,function() R.toggleHitboxPlayers(false) end)
            on(HitboxPage:GetPropertyChangedSignal("Visible"),function()
                if not HitboxPage.Visible then R.showHitboxPlayers(false) end
            end)
        end
        slider(options,"Tamanho","HitboxSize",0.1,hitboxSizeLimit,0.1,function(value)
            local digits=string.format("%.6f",value):gsub("0+$",""):gsub("%.$","")
            if digits=="0" and value>0 then return "<0,000001" end
            return (digits:gsub("%.",","))
        end)
        do
            local rows={}
            local toggleList=button(options,"")
            toggleList.Name="HitboxDropdown"
            local function partLabel(name)
                return name=="HumanoidRootPart" and "Torso" or name
            end
            local list=Instance.new("Frame",options)
            list.Name="HitboxDropdownList"
            addDropdownIcon(toggleList,list)
            list.BackgroundTransparency=1
            list.Size=UDim2.new(1,0,0,0)
            list.AutomaticSize=Enum.AutomaticSize.Y
            local layout=Instance.new("UIListLayout",list)
            layout.SortOrder=Enum.SortOrder.LayoutOrder
            layout.Padding=UDim.new(0,4)
            local function showList(open)
                if open then
                    if R.showHitboxColor then R.showHitboxColor(false) end
                    R.showHitboxPlayers(false)
                end
                list.Visible=open
                local selected=ui.preferences.CombatHitboxPart
                toggleList.Text="Parte da Hitbox: "..partLabel(selected)
                for name,row in pairs(rows) do
                    row.Text=partLabel(name)..(name==selected and "  ✓" or "")
                    row.BackgroundColor3=name==selected and activeBg or rowBg
                end
            end
            R.showHitboxParts=showList
            local parts=table.clone(ui.HitboxParts)
            for _,name in ipairs({"HumanoidRootPart","Head"}) do
                if not table.find(parts,name) then table.insert(parts,name) end
            end
            local function selectPart(item)
                ui.savePreference("CombatHitboxPart",item)
                R.sliders.HitboxSize()
                showList(false)
            end
            function R.nextHitboxPart()
                local index=table.find(parts,ui.preferences.CombatHitboxPart) or 0
                local item=parts[index%#parts+1]
                selectPart(item)
                ui.notifyCourse("Hitbox",partLabel(item),true)
            end
            for i,item in ipairs(parts) do
                local row=button(list,partLabel(item))
                rows[item]=row
                row.Size=UDim2.new(1,0,0,27)
                row.LayoutOrder=i
                on(row.Activated,function()
                    selectPart(item)
                end)
            end
            showList(false)
            on(toggleList.Activated,function() showList(not list.Visible) end)
            on(HitboxPage:GetPropertyChangedSignal("Visible"),function()
                if not HitboxPage.Visible then showList(false) end
            end)
        end
        local keysCard=card(5,"TECLAS")
        local HitboxKeys=card(2,"TECLAS",nil,HitboxPage)
        HitboxKeys.Name="HitboxKeys"
        local help="Esc cancela • Backspace limpa"
        local aimHint=text(keysCard,help,22,10,dim,false)
        local HitboxHint=text(HitboxKeys,help,22,10,dim,false)
        R.shortcutHints={}
        for _,entry in ipairs(shortcuts) do
            local id=entry.id
            local hint=entry.Hitbox and HitboxHint or aimHint
            local row=button(entry.Hitbox and HitboxKeys or keysCard,entry.title)
            R.shortcutRows[id]=row
            R.shortcutHints[id]=hint
            on(row.Activated,function()
                if R.cancelPick then R.cancelPick() end
                S.BindingKey=false
                S.BindingShortcut=id
                hint.Text="Pressione uma tecla • Esc cancela • Backspace limpa"
                R.refresh()
            end)
        end
        local function cancelBinding()
            if S.BindingShortcut or S.BindingKey then
                S.BindingShortcut=nil
                S.BindingKey=false
                if R.refresh then R.refresh() end
            end
            aimHint.Text=help
            HitboxHint.Text=help
        end
        local aimTab=button(mainHeading,"Aimbot",true)
        local HitboxTab=button(mainHeading,"Hitbox",true)
        aimTab.Name="AimbotTab"
        HitboxTab.Name="HitboxTab"
        aimTab.Position=UDim2.fromOffset(4,4)
        HitboxTab.Position=UDim2.new(0.5,-13,0,4)
        aimTab.Size=UDim2.new(0.5,-21,0,28)
        HitboxTab.Size=aimTab.Size
        local function chooseSection(Hitbox)
            cancelBinding()
            R.HitboxPageOpen=Hitbox
            ui.savePreference("CombatHitboxPage",Hitbox)
            scroll.Visible=not Hitbox
            HitboxPage.Visible=Hitbox
            aimTab.BackgroundColor3=activeBg
            HitboxTab.BackgroundColor3=activeBg
            aimTab.BackgroundTransparency=Hitbox and 1 or 0.14
            HitboxTab.BackgroundTransparency=Hitbox and 0.14 or 1
            aimTab.TextColor3=Hitbox and dim or ink
            HitboxTab.TextColor3=Hitbox and ink or dim
            if Hitbox then
                S.PlayerDropdownOpen=false
                S.DropdownOpen=false
                if R.cancelPick then R.cancelPick() end
            end
        end
        R.chooseSection=chooseSection
        on(aimTab.Activated,function() chooseSection(false) end)
        on(HitboxTab.Activated,function() chooseSection(true) end)
        chooseSection(ui.preferences.CombatHitboxPage)
    end

    -- [JM-DOC] Janela destacável de Combate. Reutiliza o scroll original e todas as conexões.
    local floating=ui.surface(gui,0,0,464,396,Color3.fromRGB(20,20,23),12,true)
    floating.Name="JamersonCombatFloating"
    floating.AnchorPoint=Vector2.new(1,0)
    floating.Position=UDim2.new(1,-14,0,86)
    floating.BackgroundColor3=Color3.fromRGB(255,255,255)
    floating.BackgroundTransparency=0.17
    floating.ClipsDescendants=true
    floating.Visible=false
    floating.ZIndex=52
    local themeGradient=panel:FindFirstChildOfClass("UIGradient")
    if themeGradient then themeGradient:Clone().Parent=floating end
    local ownStroke=floating:FindFirstChildOfClass("UIStroke")
    if ownStroke then ownStroke:Destroy() end
    local mainStroke=panel:FindFirstChildOfClass("UIStroke")
    local floatingStroke=mainStroke and mainStroke:Clone() or Instance.new("UIStroke")
    floatingStroke.Parent=floating
    local floatingEdge=floatingStroke:FindFirstChildOfClass("UIGradient")
    local edgeMotion
    if floatingEdge then
        floatingEdge.Rotation=0
        edgeMotion=ui.tweenService:Create(floatingEdge,TweenInfo.new(9,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1,false),{Rotation=360})
        on(gui.Destroying,function() edgeMotion:Cancel() end)
    end
    ui.CombatFloatingWindow=floating
    local floatingScale=Instance.new("UIScale",floating)
    floatingScale.Scale=ui.scale.Scale
    local floatingTitle=label("CombatE",14,8,390,24,12,ink,floating)
    floatingTitle.Font=Enum.Font.GothamBold
    floatingTitle.Size=UDim2.new(1,-86,0,24)
    floatingTitle.ZIndex=53
    local separator=ui.surface(floating,10,36,444,1,Color3.fromRGB(43,43,47))
    separator.Size=UDim2.new(1,-20,0,1)
    separator.ZIndex=53
    local body=Instance.new("Frame",floating)
    body.Name="CombatFloatingContent"
    body.Position=UDim2.fromOffset(10,44)
    body.Size=UDim2.new(1,-20,1,-54)
    body.BackgroundTransparency=1
    body.ZIndex=53
    local dragHandle=Instance.new("Frame",floating)
    dragHandle.Name="WindowDragHandle"
    dragHandle.Position=UDim2.fromOffset(8,3)
    dragHandle.Size=UDim2.new(1,-79,0,32)
    dragHandle.BackgroundTransparency=1
    dragHandle.ZIndex=54
    local transitioning=false
    local resizeState=nil
    local dragControl=ui.makeWindowDraggable(floating,dragHandle,nil,function() return not transitioning and not resizeState end)
    local detached=false
    local floatingMinimized=false
    function ui.isBindingKey()
        if ui.hidden or not (S.BindingShortcut or S.BindingKey) then return false end
        if detached then return floating.Visible and not floatingMinimized end
        return panel.Visible and activeTab=="Combat" and not collapsed
    end
    local minimizeFloating
    local expandedSize=UDim2.fromOffset(464,396)
    local compactSize=UDim2.fromOffset(264,40)
    local resizeHandles={}
    local function stopResize()
        resizeState=nil
    end
    local function syncResizeHandles()
        for _,handle in ipairs(resizeHandles) do
            handle.Visible=detached and not floatingMinimized and not transitioning
        end
    end
    local function fitExpandedSize()
        local scale=math.max(floatingScale.Scale,0.01)
        local viewport=gui.AbsoluteSize
        if viewport.X>0 and viewport.Y>0 then
            expandedSize=UDim2.fromOffset(math.min(expandedSize.X.Offset,viewport.X/scale),math.min(expandedSize.Y.Offset,viewport.Y/scale))
        end
    end
    local normalBodyPos=UDim2.fromOffset(10,44)
    local motionToken=0
    -- As transições da janela são pontuais e preservam a duração mesmo no modo leve.
    -- Usam os mesmos canais de tween do menu para permitir a limpeza central.
    local function windowTween(obj,duration,props,channel,style,direction)
        local previous=ui.tweens[channel]
        if previous then previous:Cancel() end
        local tween=ui.tweenService:Create(obj,TweenInfo.new(ui.motion(duration),style or Enum.EasingStyle.Quint,direction or Enum.EasingDirection.Out),props)
        ui.tweens[channel]=tween
        tween:Play()
        return tween
    end
    local function clampFloating()
        if not closed and floating.Parent and floating.Visible then
            floating.Position=dragControl.clamp(floating.Position)
        end
    end
    local function animateFloating(size,finish,duration,direction)
        motionToken+=1
        local token=motionToken
        transitioning=true
        stopResize()
        syncResizeHandles()
        dragControl.stop()
        local t=windowTween(floating,duration or 0.32,{Size=size},"CombatFloatingSize",Enum.EasingStyle.Quart,direction)
        t.Completed:Once(function(state)
            if closed or token~=motionToken or state~=Enum.PlaybackState.Completed then return end
            transitioning=false
            if finish then finish() end
            syncResizeHandles()
            clampFloating()
        end)
    end
    local function setFloatingMinimized(value,instant)
        if transitioning and not instant then return end
        floatingMinimized=value
        if value then ui.flushPreferences() end
        stopResize()
        dragControl.stop()
        if not value then fitExpandedSize() end
        if minimizeFloating then minimizeFloating.Text=value and "+" or "–" end
        if instant then
            motionToken+=1
            transitioning=false
            for _,channel in ipairs({"CombatFloatingSize","CombatFloatingBody","CombatFloatingFade","CombatFloatingBorder","CombatFloatingTitle"}) do
                if ui.tweens[channel] then ui.tweens[channel]:Cancel() end
            end
            floating.BackgroundTransparency=0.17
            floatingStroke.Transparency=0.12
            floatingTitle.TextTransparency=0
            floating.Size=value and compactSize or expandedSize
            body.Position=normalBodyPos
            body.Visible=not value
            separator.Visible=not value
            syncResizeHandles()
            return
        end
        if value then
            windowTween(body,0.25,{Position=normalBodyPos+UDim2.fromOffset(0,12)},"CombatFloatingBody")
            animateFloating(compactSize,function()
                body.Visible=false
                separator.Visible=false
            end,0.30,Enum.EasingDirection.InOut)
        else
            body.Position=normalBodyPos+UDim2.fromOffset(0,12)
            body.Visible=true
            separator.Visible=true
            animateFloating(expandedSize,nil,0.34)
            windowTween(body,0.34,{Position=normalBodyPos},"CombatFloatingBody")
        end
    end
    -- [JM-DOC] Redimensionamento pelos quatro cantos: mantém o canto oposto fixo.
    -- As dimensões do usuário são reutilizadas ao minimizar, restaurar ou recolher.
    do
        local gripSize=14
        local function makeGrip(x,y)
            local grip=Instance.new("Frame",floating)
            grip.Name="ResizeCorner_"..x.."_"..y
            grip.AnchorPoint=Vector2.new(x,y)
            grip.Position=UDim2.fromScale(x,y)
            grip.Size=UDim2.fromOffset(gripSize,gripSize)
            grip.BackgroundTransparency=1
            grip.BorderSizePixel=0
            grip.Active=true
            grip.Visible=false
            grip.ZIndex=72
            resizeHandles[#resizeHandles+1]=grip
            local accent={}
            for _,horizontal in ipairs({true,false}) do
                local line=Instance.new("Frame",grip)
                line.AnchorPoint=Vector2.new(x,y)
                line.Position=UDim2.new(x,x==0 and 3 or -3,y,y==0 and 3 or -3)
                line.Size=horizontal and UDim2.fromOffset(8,1) or UDim2.fromOffset(1,8)
                line.BackgroundColor3=Color3.fromRGB(190,190,198)
                line.BackgroundTransparency=0.74
                line.BorderSizePixel=0
                line.ZIndex=73
                accent[#accent+1]=line
            end
            local function highlight(value)
                for i,line in ipairs(accent) do
                    ui.tween(line,0.13,{BackgroundTransparency=value and 0.15 or 0.74},"CombatGrip_"..x.."_"..y.."_"..i)
                end
            end
            on(grip.MouseEnter,function() highlight(true) end)
            on(grip.MouseLeave,function() highlight(false) end)
            on(grip.InputBegan,function(input)
                if closed or not detached or floatingMinimized or transitioning or resizeState then return end
                local kind=input.UserInputType
                if kind~=Enum.UserInputType.MouseButton1 and kind~=Enum.UserInputType.Touch then return end
                dragControl.stop()
                resizeState={
                    input=input,kind=kind,x=x,y=y,
                    start=Vector2.new(input.Position.X,input.Position.Y),
                    size=floating.AbsoluteSize,
                    topLeft=floating.AbsolutePosition-gui.AbsolutePosition,
                    position=floating.Position,
                    scale=math.max(floatingScale.Scale,0.01)
                }
            end)
        end
        for _,x in ipairs({0,1}) do
            for _,y in ipairs({0,1}) do makeGrip(x,y) end
        end
        on(UIS.InputChanged,function(input)
            local state=resizeState
            if not state then return end
            if closed or not floating.Visible or floatingMinimized or transitioning then stopResize(); return end
            if state.kind==Enum.UserInputType.Touch then
                if input~=state.input then return end
            elseif input.UserInputType~=Enum.UserInputType.MouseMovement then return end
            local delta=Vector2.new(input.Position.X,input.Position.Y)-state.start
            local viewport=gui.AbsoluteSize
            local left,top=state.topLeft.X,state.topLeft.Y
            local right,bottom=left+state.size.X,top+state.size.Y
            local maxW=math.max(1,state.x==0 and right or viewport.X-left)
            local maxH=math.max(1,state.y==0 and bottom or viewport.Y-top)
            local minW=math.min(320*state.scale,maxW)
            local minH=math.min(210*state.scale,maxH)
            local w=math.clamp(state.size.X+(state.x==0 and -delta.X or delta.X),minW,maxW)
            local h=math.clamp(state.size.Y+(state.y==0 and -delta.Y or delta.Y),minH,maxH)
            expandedSize=UDim2.fromOffset(w/state.scale,h/state.scale)
            floating.Size=expandedSize
            -- AnchorPoint=(1,0): a borda direita e o topo são a referência de Position.
            floating.Position=state.position+UDim2.fromOffset(state.x==1 and w-state.size.X or 0,state.y==0 and state.size.Y-h or 0)
        end)
        on(UIS.InputEnded,function(input)
            local state=resizeState
            if state and (input==state.input or (state.kind==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseButton1)) then
                stopResize()
                clampFloating()
            end
        end)
        on(UIS.WindowFocusReleased,stopResize)
    end
    -- Eleva todas as camadas do conteúdo junto com a janela, preservando a ordem relativa.
    local originalLayers={}
    local layerOffset=53-CombatContent.ZIndex
    local function raiseLayer(obj)
        if not obj:IsA("GuiObject") or originalLayers[obj]~=nil then return end
        originalLayers[obj]=obj.ZIndex
        obj.ZIndex=obj.ZIndex+layerOffset
    end
    local function restoreLayer(obj)
        local original=originalLayers[obj]
        if original==nil then return end
        originalLayers[obj]=nil
        pcall(function() obj.ZIndex=original end)
    end
    on(CombatContent.DescendantAdded,function(obj)
        if detached then raiseLayer(obj) end
    end)
    on(CombatContent.DescendantRemoving,restoreLayer)
    local placeholder=ui.surface(page,2,2,452,44,cardBg,10,true)
    placeholder.Name="CombatDetachedNotice"
    placeholder.Visible=false
    local detachedNotice=button(placeholder,"Combate aberto em uma janela separada.",true)
    detachedNotice.Position=UDim2.fromOffset(4,4)
    detachedNotice.Size=UDim2.new(1,-8,1,-8)
    detachedNotice.BackgroundTransparency=1
    local function showDetached(visible)
        if not detached or transitioning then return end
        dragControl.stop()
        stopResize()
        floating.Visible=visible
        if not visible then ui.flushPreferences() end
        detachedNotice.Text=visible and "Combate aberto em uma janela separada." or "Mostrar janela de Combate"
        if edgeMotion then
            if visible then edgeMotion:Play() else edgeMotion:Pause() end
        end
    end
    on(detachedNotice.Activated,function()
        if detached and not floating.Visible then showDetached(true) end
    end)
    function R.toggleHitboxPanel(playersList)
        if closed or transitioning or ui.minimizing or ui.hidden then return end
        local visible=R.HitboxPageOpen and ((detached and floating.Visible and not floatingMinimized)
            or (not detached and activeTab=="Combat" and panel.Visible and not collapsed))
        if visible then
            if playersList then R.toggleHitboxPlayers(false)
            elseif detached then showDetached(false)
            else ui.minimize() end
            return
        end
        R.chooseSection(true)
        if detached then
            showDetached(true)
            if floatingMinimized then setFloatingMinimized(false) end
        else
            activeTab="Combat"
            collapsed=false
            refreshTabs()
        end
        if playersList then R.toggleHitboxPlayers(true) end
    end
    function R.openHitboxColor()
        if closed or transitioning or ui.minimizing or ui.hidden then return end
        local shown=R.HitboxPageOpen and ((detached and floating.Visible and not floatingMinimized)
            or (not detached and activeTab=="Combat" and panel.Visible and not collapsed))
        if not shown then R.toggleHitboxPanel() end
        R.toggleHitboxColor(not shown)
    end
    local function moveBack()
        if not detached or transitioning then return end
        dragControl.stop()
        local function finish()
            detached=false
            for obj in pairs(originalLayers) do restoreLayer(obj) end
            CombatContent.Parent=page
            floating.Visible=false
            if edgeMotion then edgeMotion:Pause() end
            setFloatingMinimized(false,true)
            placeholder.Visible=false
        end
        windowTween(body,0.24,{Position=normalBodyPos+UDim2.fromOffset(0,14)},"CombatFloatingBody")
        windowTween(floating,0.24,{BackgroundTransparency=1},"CombatFloatingFade")
        windowTween(floatingStroke,0.24,{Transparency=1},"CombatFloatingBorder")
        windowTween(floatingTitle,0.20,{TextTransparency=1},"CombatFloatingTitle")
        animateFloating(UDim2.fromOffset(264,0),finish,0.28,Enum.EasingDirection.InOut)
    end
    local function moveOut()
        if closed or detached or transitioning then return end
        detached=true
        setFloatingMinimized(false,true)
        raiseLayer(CombatContent)
        for _,obj in ipairs(CombatContent:GetDescendants()) do raiseLayer(obj) end
        CombatContent.Parent=body
        placeholder.Visible=true
        floating.Size=compactSize
        body.Position=normalBodyPos+UDim2.fromOffset(0,14)
        floating.BackgroundTransparency=1
        floatingStroke.Transparency=1
        floatingTitle.TextTransparency=1
        floating.Visible=true
        if edgeMotion then edgeMotion:Play() end
        animateFloating(expandedSize,nil,0.36)
        windowTween(body,0.36,{Position=normalBodyPos},"CombatFloatingBody")
        windowTween(floating,0.25,{BackgroundTransparency=0.17},"CombatFloatingFade")
        windowTween(floatingStroke,0.25,{Transparency=0.12},"CombatFloatingBorder")
        windowTween(floatingTitle,0.22,{TextTransparency=0},"CombatFloatingTitle")
    end
    local closeFloating=button(floating,"×",true)
    closeFloating.Name="CombatFloatingClose"
    closeFloating.Position=UDim2.new(1,-36,0,7)
    closeFloating.Size=UDim2.fromOffset(26,26)
    closeFloating.TextSize=19
    closeFloating.ZIndex=55
    on(closeFloating.Activated,moveBack)
    minimizeFloating=button(floating,"–",true)
    minimizeFloating.Name="CombatFloatingMinimize"
    minimizeFloating.Position=UDim2.new(1,-66,0,7)
    minimizeFloating.Size=UDim2.fromOffset(26,26)
    minimizeFloating.TextSize=18
    minimizeFloating.ZIndex=55
    on(minimizeFloating.Activated,function()
        if detached then setFloatingMinimized(not floatingMinimized) end
    end)
    local function styleWindowButton(b,channel)
        b.BackgroundColor3=Color3.fromRGB(34,34,36)
        b.BackgroundTransparency=0.18
        b.Font=Enum.Font.GothamBold
        b.AutoButtonColor=false
        local c=b:FindFirstChildOfClass("UICorner")
        if c then c.CornerRadius=UDim.new(0,8) end
        on(b.MouseEnter,function() ui.tween(b,0.13,{BackgroundColor3=Color3.fromRGB(59,59,62)},channel) end)
        on(b.MouseLeave,function() ui.tween(b,0.13,{BackgroundColor3=Color3.fromRGB(34,34,36)},channel) end)
    end
    styleWindowButton(closeFloating,"CombatCloseHover")
    styleWindowButton(minimizeFloating,"CombatMinHover")
    local popout=button(mainHeading,"",true)
    popout.Name="CombatPopout"
    popout.AnchorPoint=Vector2.new(1,0.5)
    popout.Position=UDim2.new(1,-5,0.5,0)
    popout.Size=UDim2.fromOffset(26,26)
    popout.ZIndex=mainHeading.ZIndex+1
    popout.BackgroundColor3=Color3.fromRGB(40,40,43)
    popout.BackgroundTransparency=1
    on(popout.MouseEnter,function() ui.tween(popout,0.13,{BackgroundTransparency=0.3},"CombatPopoutHover") end)
    on(popout.MouseLeave,function() ui.tween(popout,0.13,{BackgroundTransparency=1},"CombatPopoutHover") end)
    local glyph=Instance.new("Frame",popout)
    glyph.Name="PopoutGlyph"
    glyph.BackgroundTransparency=1
    glyph.BorderSizePixel=0
    glyph.AnchorPoint=Vector2.new(0.5,0.5)
    glyph.Position=UDim2.fromScale(0.5,0.5)
    glyph.Size=UDim2.fromOffset(12,12)
    glyph.ZIndex=popout.ZIndex+1
    ui.art.draw(glyph,"0000000000000000000000000000000000000000000000000000000000000000000007bbbbbb70000000000007bbbbbbb00000000000000019bbb0000000000000019b9bb000000688860019b91bb0000008a886019b910bb0000008800019b9100bb000000880019b910007700000088008b910000000000008800781066000000000088000000880000000000880000008800000000008a888888a8000000000068888888860000000000000000000000000000000000000000000000000000000000000000000",20,false,glyph.ZIndex+1)
    on(popout.Activated,function()
        if detached then moveBack() else moveOut() end
    end)
    on(ui.scale:GetPropertyChangedSignal("Scale"),function()
        stopResize()
        floatingScale.Scale=ui.scale.Scale
        fitExpandedSize()
        if detached and not floatingMinimized and not transitioning then floating.Size=expandedSize end
        if floating.Visible then task.defer(function()
            if not closed and floating.Parent and floating.Visible then floating.Position=dragControl.clamp(floating.Position) end
        end) end
    end)

    function R.showAimReady()
        R.trackingState=nil
        S.LastTarget=nil
        if not S.Aimbot then
            stateLabel.Text="Aimbot desativado."
        elseif S.AimbotMode=="Toggle" then
            stateLabel.Text=S.AimbotActive and "Mira ativa (alternar)." or "Mira pronta: pressione a tecla."
        else
            stateLabel.Text="Mira pronta: segure "..S.AimKey.Name.."."
        end
        if S.Aimbot and not S.Nearest and not R.canTarget(S.SelectedPlayer) then
            stateLabel.Text=S.SelectedPlayer and "Jogador do mesmo time ignorado." or "Nenhum jogador selecionado."
        end
    end
    R.refresh=function()
        for _,entry in ipairs(shortcuts) do
            local key=shortcutKeys[entry.id]
            local row=R.shortcutRows[entry.id]
            local keyName=key and (key==Enum.KeyCode.KeypadMultiply and "* (numérico)" or key.Name) or "Sem tecla"
            row.Text=S.BindingShortcut==entry.id and "Pressione uma tecla..." or entry.title.."  :  "..keyName
            row.BackgroundColor3=S.BindingShortcut==entry.id and activeBg or rowBg
        end
        choosePlayerBtn.Text=S.PickingPlayer and "Clique para escolher • Esc cancela" or "Escolher Player"
        choosePlayerBtn.BackgroundColor3=S.PickingPlayer and activeBg or rowBg
        for key,entry in pairs(R.toggleRows) do
            local enabled=S[key]
            entry.track.BackgroundColor3=enabled and Color3.fromRGB(235,235,239) or rowBg
            entry.knob.Position=UDim2.fromOffset(enabled and 22 or 3,3)
            entry.knob.BackgroundColor3=enabled and Color3.fromRGB(14,14,16) or Color3.fromRGB(235,235,239)
        end
        holdBtn.BackgroundColor3=S.AimbotMode=="Hold" and activeBg or rowBg
        toggleBtn.BackgroundColor3=S.AimbotMode=="Toggle" and activeBg or rowBg
        choosePlayerBtn.Visible=not S.Nearest
        playerSelectBtn.Visible=not S.Nearest
        playerDropdown.Visible=not S.Nearest and S.PlayerDropdownOpen
        playerDropdown.Size=UDim2.new(1,0,0,playerDropdown.Visible and 130 or 0)
        if R.canTarget(S.SelectedPlayer) then
            playerSelectBtn.Text="Player: "..S.SelectedPlayer.DisplayName.." (@"..S.SelectedPlayer.Name..")"
        else
            playerSelectBtn.Text="Selecionar player: Nenhum"
        end
        if not S.BindingKey then
            keyBtn.Text="Tecla de mira: "..S.AimKey.Name
        end
        aimPartBtn.Text="Parte da mira: "..S.AimPart
        dropdown.Visible=S.DropdownOpen
        dropdown.Size=UDim2.new(1,0,0,S.DropdownOpen and (5*27+4*4) or 0)
        R.showAimReady()
    end
    R.refresh()

    -- [JM-DOC] Seleção manual por proximidade na tela; não depende de acertar o personagem com um raio.
    local hoverHighlight
    local hoverPlayer
    local function clearPickHighlight()
        hoverPlayer=nil
        if hoverHighlight then hoverHighlight:Destroy(); hoverHighlight=nil end
    end
    local function overMenu()
        if ui.hidden then return false end
        local point=UIS:GetMouseLocation()
        if not gui.IgnoreGuiInset then point=point-GuiService:GetGuiInset() end
        for _,root in ipairs({panel,floating}) do
            if root.Visible then
                local pos,size=root.AbsolutePosition,root.AbsoluteSize
                if point.X>=pos.X and point.Y>=pos.Y and point.X<pos.X+size.X and point.Y<pos.Y+size.Y then
                    return true
                end
            end
        end
        return false
    end
    local function canPick()
        return S.PickingPlayer and not ui.tasPrompt and not closed and S.WindowFocused and not S.MenuOpen
            and not GuiService.MenuIsOpen and UIS:GetFocusedTextBox()==nil and not overMenu()
    end
    local function liveCharacter(other)
        if not R.canTarget(other) then return nil end
        local char=other.Character
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        if not char or not char:IsDescendantOf(workspace) or not hum or hum.Health<=0 then return nil end
        return char
    end
    local function highlightedPlayer()
        local char=liveCharacter(hoverPlayer)
        if char and hoverHighlight and hoverHighlight.Adornee==char then return hoverPlayer end
        return nil
    end
    local function nearestPlayerToCursor()
        if not canPick() then return nil end
        local camera=workspace.CurrentCamera
        if not camera then return nil end
        -- WorldToViewportPoint e GetMouseLocation usam coordenadas do viewport.
        local cursor=UIS:GetMouseLocation()
        local best,bestDistance=nil,math.huge
        local function screenPoint(part)
            if not part or not part:IsA("BasePart") then return nil end
            local projected,onScreen=camera:WorldToViewportPoint(part.Position)
            if onScreen and projected.Z>0 then
                return Vector2.new(projected.X,projected.Y)
            end
            return nil
        end
        for _,other in ipairs(Players:GetPlayers()) do
            local char=liveCharacter(other)
            if char then
                local center=screenPoint(char:FindFirstChild("HumanoidRootPart"))
                local head=screenPoint(char:FindFirstChild("Head"))
                local point=center or head
                if center and head then
                    -- Usa o segmento entre o tronco e a cabeça como referência visual.
                    local segment=head-center
                    local lengthSquared=segment:Dot(segment)
                    if lengthSquared>0 then
                        point=center+segment*math.clamp((cursor-center):Dot(segment)/lengthSquared,0,1)
                    end
                end
                if point then
                    local delta=point-cursor
                    local distance=delta:Dot(delta)
                    if distance<bestDistance or (distance==bestDistance and other==hoverPlayer) then
                        best,bestDistance=other,distance
                    end
                end
            end
        end
        return best
    end
    -- [JM-DOC] O clique tem prioridade sobre ações de itens só durante a escolha.
    local pickActions=game:GetService("ContextActionService")
    local pickActionName=renderName.."_Pick"
    local function stopPicking()
        if S.PickingPlayer then
            S.PickingPlayer=false
            pickActions:UnbindAction(pickActionName)
        end
        clearPickHighlight()
    end
    R.cancelPick=function()
        stopPicking()
        if R.refresh then R.refresh() end
    end
    ui.cancelPlayerPick=function() if S.PickingPlayer then R.cancelPick() end end
    R.selectPlayer=function(other)
        if not R.canTarget(other) then return end
        stopPicking()
        if S.Nearest then
            S.Nearest=false
            ui.savePreference("CombatNearest",false)
        end
        S.SelectedPlayer=other
        R.aimFollow=nil
        S.AimbotActive=false
        S.LastTarget=nil
        S.PlayerDropdownOpen=false
        ui.savePreference("CombatSelectedUserId",tostring(other.UserId))
        R.rebuildPlayers()
        R.refresh()
    end
    local function confirmPick(input,processed)
        if not canPick() then return false end
        local other=highlightedPlayer()
        -- Confirma apenas o destaque exibido, mesmo se o alvo sair entre dois eventos.
        if not other then return false end
        -- Uma Tool equipada pode já ter processado o clique.
        if processed then
            local char=player.Character
            if not char or not char:FindFirstChildOfClass("Tool") then return false end
        end
        -- InputObject.Position já considera o recuo da interface do Roblox.
        local point=input.Position
        if point.X<0 or point.Y<0 then return false end
        for _,obj in ipairs(playerGui:GetGuiObjectsAtPosition(point.X,point.Y)) do
            if obj.Active or obj:IsA("GuiButton") or obj:IsA("TextBox") or obj:IsA("ScrollingFrame") then
                return false
            end
        end
        R.selectPlayer(other)
        return true
    end
    local function handlePickAction(_,state,input)
        if state==Enum.UserInputState.Begin and confirmPick(input,false) then
            return Enum.ContextActionResult.Sink
        end
        return Enum.ContextActionResult.Pass
    end
    function R.togglePick()
        if S.PickingPlayer then R.cancelPick(); return end
        S.PickingPlayer=true
        S.BindingKey=false
        S.BindingShortcut=nil
        R.aimFollow=nil
        S.AimbotActive=false
        S.PlayerDropdownOpen=false
        pickActions:BindActionAtPriority(pickActionName,handlePickAction,false,
            Enum.ContextActionPriority.High.Value+1,Enum.UserInputType.MouseButton1)
        R.refresh()
    end
    on(choosePlayerBtn.Activated,R.togglePick)
    -- O jogador mais próximo do cursor recebe o destaque até mudar a proximidade.
    local function updatePickHighlight()
        local other=nearestPlayerToCursor()
        if not other then clearPickHighlight(); return end
        if hoverPlayer==other and hoverHighlight and hoverHighlight.Adornee==other.Character then return end
        clearPickHighlight()
        hoverPlayer=other
        hoverHighlight=Instance.new("Highlight")
        hoverHighlight.Name="JamersonManualPlayerSelection"
        hoverHighlight.Adornee=other.Character
        hoverHighlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
        hoverHighlight.FillTransparency=1
        hoverHighlight.OutlineColor=Color3.fromRGB(255,50,50)
        hoverHighlight.OutlineTransparency=0
        hoverHighlight.Parent=ui.worldVisuals
    end

    local function clearPlayer(other)
        local entry=R.overlay[other]
        if not entry then return end
        if entry.frame then entry.frame:Destroy() end
        if entry.info then entry.info:Destroy() end
        R.overlay[other]=nil
    end
    local function hiddenPlayer(other)
        local entry=R.overlay[other]
        if entry then
            entry.frame.Visible=false
            entry.info.Visible=false
        end
    end
    local function createOverlay(other)
        local frame=Instance.new("Frame")
        frame.Name="UniversalPlayerBox_"..other.UserId
        frame.BackgroundTransparency=1
        frame.BorderSizePixel=0
        frame.ZIndex=33
        frame.Visible=false
        frame.Parent=gui

        -- Moldura leve: traço discreto e quatro cantos destacados.
        local border=Instance.new("UIStroke",frame)
        border.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
        border.Thickness=1
        border.Color=Color3.fromRGB(255,255,255)
        border.Transparency=0.77
        for _,x in ipairs({0,1}) do
            for _,y in ipairs({0,1}) do
                for _,horizontal in ipairs({true,false}) do
                    local segment=Instance.new("Frame",frame)
                    segment.Name="CornerAccent"
                    segment.AnchorPoint=Vector2.new(x,y)
                    segment.Position=UDim2.fromScale(x,y)
                    segment.Size=horizontal and UDim2.new(0.24,0,0,2) or UDim2.new(0,2,0.18,0)
                    segment.BackgroundColor3=Color3.fromRGB(255,255,255)
                    segment.BorderSizePixel=0
                    segment.ZIndex=34
                    local limit=Instance.new("UISizeConstraint",segment)
                    limit.MaxSize=horizontal and Vector2.new(26,2) or Vector2.new(2,26)
                    local edge=Instance.new("UIStroke",segment)
                    edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
                    edge.Color=Color3.fromRGB(12,14,17)
                    edge.Thickness=0.75
                    edge.Transparency=0.35
                end
            end
        end

        -- Barra vertical de vida, alinhada à esquerda e preenchida de baixo para cima.
        local healthBack=Instance.new("Frame",frame)
        healthBack.Name="HealthTrack"
        healthBack.AnchorPoint=Vector2.new(1,0)
        healthBack.Position=UDim2.fromOffset(-6,0)
        healthBack.Size=UDim2.new(0,5,1,0)
        healthBack.BackgroundColor3=Color3.fromRGB(17,21,20)
        healthBack.BackgroundTransparency=0.15
        healthBack.BorderSizePixel=0
        healthBack.ZIndex=34
        corner(healthBack,3)
        local healthFill=Instance.new("Frame",healthBack)
        healthFill.Name="HealthFill"
        healthFill.AnchorPoint=Vector2.new(0,1)
        healthFill.Position=UDim2.fromScale(0,1)
        healthFill.Size=UDim2.fromScale(1,1)
        healthFill.BackgroundColor3=Color3.fromRGB(75,233,132)
        healthFill.BorderSizePixel=0
        healthFill.ZIndex=35
        corner(healthFill,3)

        -- Placa de informação independente, mantida pelo ciclo de vida do overlay.
        local info=Instance.new("Frame")
        info.Name="UniversalPlayerInfo_"..other.UserId
        info.AnchorPoint=Vector2.new(0.5,0)
        info.Size=UDim2.fromOffset(122,26)
        info.BackgroundColor3=Color3.fromRGB(15,16,19)
        info.BackgroundTransparency=0.22
        info.BorderSizePixel=0
        info.ZIndex=34
        info.Visible=false
        info.Parent=gui
        corner(info,7)
        stroke(info,Color3.fromRGB(105,108,116),0.55)
        local function numberLabel(x,w)
            local t=Instance.new("TextLabel",info)
            t.BackgroundTransparency=1
            t.Position=UDim2.fromOffset(x,0)
            t.Size=UDim2.fromOffset(w,26)
            t.Font=Enum.Font.GothamBold
            t.TextSize=14
            t.TextColor3=Color3.fromRGB(255,255,255)
            t.TextStrokeColor3=Color3.fromRGB(9,10,12)
            t.TextStrokeTransparency=0.65
            t.TextXAlignment=Enum.TextXAlignment.Center
            t.Text=""
            t.ZIndex=35
            return t
        end
        local distanceText=numberLabel(2,58)
        local healthText=numberLabel(62,58)
        local divider=Instance.new("Frame",info)
        divider.Position=UDim2.fromOffset(60,6)
        divider.Size=UDim2.fromOffset(1,14)
        divider.BackgroundColor3=Color3.fromRGB(113,120,122)
        divider.BackgroundTransparency=0.45
        divider.BorderSizePixel=0
        divider.ZIndex=35
        local entry={frame=frame,info=info,healthFill=healthFill,distanceText=distanceText,healthText=healthText}
        R.overlay[other]=entry
        return entry
    end
    local bboxSigns={
        Vector3.new(1,1,1),Vector3.new(1,1,-1),
        Vector3.new(1,-1,1),Vector3.new(1,-1,-1),
        Vector3.new(-1,1,1),Vector3.new(-1,1,-1),
        Vector3.new(-1,-1,1),Vector3.new(-1,-1,-1)
    }
    local function drawOverlay(other,camera,localRoot)
        local character=other.Character
        local hum=character and character:FindFirstChildOfClass("Humanoid")
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not character or not hum or hum.Health<=0 or not root or not localRoot then
            clearPlayer(other)
            return
        end
        local cf,size=character:GetBoundingBox()
        local half=size*0.5
        local minX,minY,maxX,maxY=math.huge,math.huge,-math.huge,-math.huge
        for _,sign in ipairs(bboxSigns) do
            local point=cf:PointToWorldSpace(Vector3.new(
                sign.X*half.X,sign.Y*half.Y,sign.Z*half.Z))
            local projection,onScreen=camera:WorldToViewportPoint(point)
            if not onScreen or projection.Z<=0 then hiddenPlayer(other);return end
            minX=math.min(minX,projection.X)
            maxX=math.max(maxX,projection.X)
            minY=math.min(minY,projection.Y)
            maxY=math.max(maxY,projection.Y)
        end
        local width,height=maxX-minX,maxY-minY
        if width<1 or height<1 then hiddenPlayer(other);return end
        local entry=R.overlay[other] or createOverlay(other)
        local inset=gui.IgnoreGuiInset and Vector2.zero or GuiService:GetGuiInset()
        entry.frame.Position=UDim2.fromOffset(minX-inset.X,minY-inset.Y)
        entry.frame.Size=UDim2.fromOffset(width,height)
        entry.frame.Visible=true
        local distance=(localRoot.Position-root.Position).Magnitude
        local ratio=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
        local health=math.floor(ratio*100+0.5)
        local roundedDistance=math.floor(distance+0.5)
        if entry.lastRatio~=ratio then
            entry.lastRatio=ratio
            entry.healthFill.Size=UDim2.fromScale(1,ratio)
        end
        if entry.lastDistance~=roundedDistance then
            entry.lastDistance=roundedDistance
            entry.distanceText.Text=tostring(roundedDistance).."m"
        end
        if entry.lastHealth~=health then
            entry.lastHealth=health
            entry.healthText.Text=tostring(health).."%"
        end
        entry.info.Position=UDim2.fromOffset((minX+maxX)*0.5-inset.X,maxY+7-inset.Y)
        entry.info.Visible=true
    end
    local function isPressed(key)
        if key.EnumType==Enum.UserInputType then
            return UIS:IsMouseButtonPressed(key)
        end
        return UIS:IsKeyDown(key)
    end
    local function isActivationOn()
        if S.PickingPlayer or not S.Aimbot then return false end
        if S.AimbotMode=="Toggle" then return S.AimbotActive end
        return isPressed(S.AimKey)
    end
    -- Só verifica o segmento até a parte escolhida. Mantém a seleção durante a pausa.
    do
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.IgnoreWater=true
        local excluded={}
        function R.hasClearSight(origem,own,target,direction,WallCheck)
            -- O personagem local pode estar reaparecendo e ainda não existir.
            if excluded[1]~=target or excluded[2]~=origem or excluded[3]~=own or excluded[4] then
                table.clear(excluded)
                excluded[1],excluded[2],excluded[3]=target,origem,own
                params.FilterDescendantsInstances=excluded
            end
            local pass=1
            while true do
                local hit=workspace:Raycast(origem.CFrame.Position,direction,params)
                if not hit then return true end
                local obj=hit.Instance
                if obj==workspace.Terrain or not obj:IsA("BasePart") then return false end
                if WallCheck then
                    if obj.CanCollide and obj.Transparency<0.9 then return false end
                elseif obj.Transparency<1 or pass==8 then
                    return false
                end
                -- Continua o raio para detectar também uma parede atrás de um enfeite.
                excluded[#excluded+1]=obj
                params.FilterDescendantsInstances=excluded
                pass=pass+1
            end
        end
    end
    -- Compara as raízes dos personagens em studs. A câmera só determina a linha de visão.
    local function nearestPlayer(camera,own,ownRoot)
        if not ownRoot or not ownRoot:IsA("BasePart") then return nil end
        local best,bestDistance=nil,S.MaxRange
        local origin=camera.CFrame.Position
        for _,other in ipairs(Players:GetPlayers()) do
            local char=liveCharacter(other)
            local root=char and char:FindFirstChild("HumanoidRootPart")
            if root and root:IsA("BasePart") then
                local distance=(ownRoot.Position-root.Position).Magnitude
                if distance<bestDistance or (distance==bestDistance and (not best or other==S.LastTarget)) then
                    local part=char:FindFirstChild(S.AimPart)
                    if part and part:IsA("BasePart") then
                        local direction=part.Position-origin
                        if direction.Magnitude>=0.001 and (not S.ClearSight or R.hasClearSight(camera,own,char,direction)) then
                            best,bestDistance=other,distance
                        end
                    end
                end
            end
        end
        return best
    end
    -- Só prolonga uma mira que já acompanhava esse personagem em vida.
    local POST_DEATH_SECONDS=1.4
    local function aimPoint(selected,own,ownRoot,now)
        if not selected or not ownRoot then return end
        local char=selected.Character
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local part=char and char:FindFirstChild(S.AimPart)
        local follow=R.aimFollow
        if follow and (follow.player~=selected or follow.own~=own or follow.aimPart~=S.AimPart
            or (char and follow.char~=char) or (hum and follow.hum~=hum)) then
            R.aimFollow=nil
            follow=nil
        end
        if hum and hum.Health>0 then
            if follow then follow.endsAt=nil end
            if not root or not part or not part:IsA("BasePart") then return end
            return char,part.Position,(ownRoot.Position-root.Position).Magnitude,hum,part
        end
        if not follow then return end
        -- Prazo único, mesmo se o corpo for removido ou a visão ficar bloqueada.
        if not follow.endsAt then follow.endsAt=now+POST_DEATH_SECONDS end
        if now>=follow.endsAt then return end
        if follow.part:IsDescendantOf(workspace) then
            follow.position=follow.part.Position
        end
        local reference=root and root.Position or follow.position
        return follow.char,follow.position,(ownRoot.Position-reference).Magnitude
    end
    -- O painel pode ser atualizado quando um jogador sai. O atraso não depende de S.LastTarget.
    local autoTarget,switchStartedAt
    local lastMessage=0
    local pickElapsed=0
    local function render(dt)
        if S.PickingPlayer then
            pickElapsed+=dt
            if pickElapsed>=1/30 then pickElapsed=0; updatePickHighlight() end
        end
        local camera=workspace.CurrentCamera
        if not camera then
            autoTarget,switchStartedAt=nil,nil
            R.aimFollow=nil
            if R.trackingState then R.showAimReady() end
            return
        end
        local safeFocus=S.WindowFocused and not S.MenuOpen and not GuiService.MenuIsOpen
            and not panel.Visible and UIS:GetFocusedTextBox()==nil

        local active=safeFocus and isActivationOn()
        local now=os.clock()
        if not active or not S.Nearest then autoTarget,switchStartedAt=nil,nil end
        local own=player.Character
        local ownRoot=own and own:FindFirstChild("HumanoidRootPart")
        -- O alvo automático é temporário. A escolha manual permanece salva separadamente.
        local selected
        if S.Nearest then
            if active or (safeFocus and S.PlayerOverlay) then
                selected=nearestPlayer(camera,own,ownRoot)
                if autoTarget and selected~=autoTarget then
                    -- A contagem começa na perda do alvo, mesmo sem um substituto disponível.
                    -- Mudar de candidato durante a espera não reinicia o relógio.
                    switchStartedAt=switchStartedAt or now
                    if now-switchStartedAt<S.SwitchDelay then
                        selected=nil
                    else
                        autoTarget,switchStartedAt=nil,nil
                    end
                else
                    switchStartedAt=nil
                end
            end
        elseif R.canTarget(S.SelectedPlayer) then
            selected=S.SelectedPlayer
        end
        for other in pairs(R.overlay) do
            if other~=selected or not S.PlayerOverlay then clearPlayer(other) end
        end
        if S.PlayerOverlay and selected and safeFocus then
            drawOverlay(selected,camera,ownRoot)
        elseif selected then
            hiddenPlayer(selected)
        end

        if not active then
            R.aimFollow=nil
            if R.trackingState then R.showAimReady() end
            return
        end
        if switchStartedAt then
            R.aimFollow=nil
            S.LastTarget=nil
            if R.trackingState~="switching" then
                R.trackingState="switching"
                R.stateLabel.Text="Aguardando troca de alvo…"
            end
            return
        end
        local char,destination,distance,liveHum,livePart=aimPoint(selected,own,ownRoot,now)
        if not distance or distance>S.MaxRange then
            R.aimFollow=nil
            S.LastTarget=nil
            if R.trackingState~="waiting" then
                R.trackingState="waiting"
                R.stateLabel.Text=S.Nearest and "Nenhum alvo disponível no alcance."
                    or selected and ("Aguardando "..selected.Name.." ficar disponível.")
                    or S.SelectedPlayer and "Jogador do mesmo time ignorado."
                    or "Nenhum jogador selecionado."
            end
            return
        end
        local origin=camera.CFrame.Position
        local direction=destination-origin
        if direction.Magnitude<0.001 then
            R.aimFollow=nil
            if R.trackingState then R.showAimReady() end
            return
        end
        if not S.Nearest and S.ClearSight and not R.hasClearSight(camera,own,char,direction) then
            if liveHum then R.aimFollow=nil end
            S.LastTarget=nil
            if R.trackingState~="blocked" then
                R.trackingState="blocked"
                R.stateLabel.Text="WallCheck • Mira pausada por obstáculo"
            end
            return
        end
        local goal=CFrame.lookAt(origin,destination)
        camera.CFrame=camera.CFrame:Lerp(goal,S.TrackingFactor)
        if S.Nearest then autoTarget=selected end
        if liveHum and not S.Nearest then
            local follow=R.aimFollow
            if not follow then
                follow={player=selected,own=own,char=char,hum=liveHum,aimPart=S.AimPart}
                R.aimFollow=follow
            end
            follow.part=livePart
            follow.position=destination
        end
        if R.trackingState~="tracking" or S.LastTarget~=selected or now-lastMessage>0.5 then
            R.stateLabel.Text="Rastreando: "..selected.Name.." ("..tostring(math.floor(distance)).." studs)"
            lastMessage=now
        end
        R.trackingState="tracking"
        S.LastTarget=selected
    end

    on(UIS.WindowFocusReleased,function()
        S.WindowFocused=false
        R.aimFollow=nil
        S.AimbotActive=false
        S.BindingShortcut=nil
        S.BindingKey=false
        R.cancelPick()
    end)
    on(UIS.WindowFocused,function()
        S.WindowFocused=true
    end)
    on(GuiService.MenuOpened,function()
        S.MenuOpen=true
        R.aimFollow=nil
        S.AimbotActive=false
        S.BindingShortcut=nil
        S.BindingKey=false
        R.cancelPick()
    end)
    on(GuiService.MenuClosed,function()
        S.MenuOpen=false
    end)
    on(Players.PlayerRemoving,function(other)
        if hoverPlayer==other then clearPickHighlight() end
        clearPlayer(other)
        if S.SelectedPlayer==other then
            S.SelectedPlayer=nil
            ui.savePreference("CombatSelectedUserId","")
            if not S.Nearest then
                R.aimFollow=nil
                S.AimbotActive=false
                S.LastTarget=nil
                S.PlayerDropdownOpen=true
            end
        end
        -- O evento ocorre antes da remoção do objeto de Players.
        task.defer(function()
            if closed or not gui.Parent then return end
            R.rebuildPlayers()
            R.refresh()
        end)
    end)
    on(Players.PlayerAdded,function()
        task.defer(function()
            if closed or not gui.Parent then return end
            R.rebuildPlayers()
            R.refresh()
        end)
    end)
    on(UIS.InputBegan,function(input,processed)
        if ui.tasPrompt or input==ui.capturedMenuInput then return end
        if (S.BindingShortcut or S.BindingKey) and not ui.isBindingKey() then
            S.BindingShortcut=nil
            S.BindingKey=false
            R.refresh()
        end
        if S.BindingShortcut then
            if input.UserInputType~=Enum.UserInputType.Keyboard then return end
            local id=S.BindingShortcut
            local shortcutHint=R.shortcutHints[id]
            local key=input.KeyCode
            if key==Enum.KeyCode.Escape then
                S.BindingShortcut=nil
                shortcutHint.Text="Configuração cancelada."
                R.refresh()
                return
            end
            if key~=Enum.KeyCode.Backspace then
                local conflict=reservedKeys[key.Name] or key.Name==ui.preferences.menuKey or key.Name==ui.preferences.hideKey or key==S.AimKey
                for other,existing in pairs(shortcutKeys) do
                    if other~=id and existing==key then conflict=true; break end
                end
                if conflict then
                    shortcutHint.Text="Tecla em uso ou reservada. Escolha outra."
                    return
                end
            end
            if key==Enum.KeyCode.Backspace then shortcutKeys[id]=nil else shortcutKeys[id]=key end
            for _,entry in ipairs(shortcuts) do
                if entry.id==id then ui.savePreference(entry.pref,shortcutKeys[id] and shortcutKeys[id].Name or ""); break end
            end
            S.BindingShortcut=nil
            shortcutHint.Text="Atalho salvo."
            R.refresh()
            return
        end
        if S.PickingPlayer and input.UserInputType==Enum.UserInputType.Keyboard and not processed and UIS:GetFocusedTextBox()==nil and S.WindowFocused and not S.MenuOpen and not GuiService.MenuIsOpen and shortcutKeys.Pick==input.KeyCode then
            R.cancelPick()
            return
        end
        if S.PickingPlayer then
            if input.KeyCode==Enum.KeyCode.Escape then R.cancelPick(); return end
            if input.UserInputType==Enum.UserInputType.MouseButton1 then
                -- Se a ação já confirmou a escolha, S.PickingPlayer já está desativado.
                confirmPick(input,processed)
                return
            end
            return
        end
        if S.BindingKey then
            if input.UserInputType==Enum.UserInputType.Keyboard then
                if input.KeyCode==Enum.KeyCode.Escape then
                    S.BindingKey=false
                    R.refresh()
                    return
                end
                if reservedKeys[input.KeyCode.Name] or input.KeyCode.Name==ui.preferences.menuKey or input.KeyCode.Name==ui.preferences.hideKey then return end
                for _,key in pairs(shortcutKeys) do
                    if key==input.KeyCode then
                        keyBtn.Text="Tecla em uso. Escolha outra ou Esc."
                        return
                    end
                end
                S.AimKey=input.KeyCode
            elseif input.UserInputType==Enum.UserInputType.MouseButton2 then
                S.AimKey=Enum.UserInputType.MouseButton2
            else
                return
            end
            ui.savePreference("CombatKey",S.AimKey.Name)
            S.BindingKey=false
            R.aimFollow=nil
            S.AimbotActive=false
            R.refresh()
            return
        end
        if processed or UIS:GetFocusedTextBox()~=nil then return end
        if input.UserInputType==Enum.UserInputType.Keyboard and S.WindowFocused and not S.MenuOpen and not GuiService.MenuIsOpen then
            local key=input.KeyCode
            if shortcutKeys.Aimbot==key then R.toggleFeature("Aimbot",true); return end
            if shortcutKeys.PlayerOverlay==key then R.toggleFeature("PlayerOverlay",true); return end
            if shortcutKeys.Pick==key then R.togglePick(); return end
            if shortcutKeys.Nearest==key then R.toggleFeature("Nearest",true); return end
            if shortcutKeys.IgnoreTeam==key then R.toggleFeature("IgnoreTeam",true); return end
            if shortcutKeys.Hitbox==key then R.toggleFeature("Hitbox",true); return end
            if shortcutKeys.HitboxPanel==key then R.toggleHitboxPanel(); return end
            if shortcutKeys.HitboxIndividual==key then R.toggleFeature("HitboxIndividual",true); return end
            if shortcutKeys.HitboxPlayers==key then R.toggleHitboxPanel(true); return end
            if shortcutKeys.HitboxNext==key then R.nextHitboxPlayer(); return end
            if shortcutKeys.HitboxAll==key then R.selectHitboxPlayer(nil,true); return end
            if shortcutKeys.HitboxColor==key then R.openHitboxColor(); return end
            if shortcutKeys.HitboxVisuals==key then R.toggleFeature("HitboxVisuals",true); return end
            if shortcutKeys.HitboxPart==key then R.nextHitboxPart(); return end
        end
        if not S.Aimbot or S.AimbotMode~="Toggle" or not S.WindowFocused then
            return
        end
        local matches=false
        if S.AimKey.EnumType==Enum.UserInputType then
            matches=input.UserInputType==S.AimKey
        else
            matches=input.KeyCode==S.AimKey
        end
        if matches then
            R.aimFollow=nil
            S.AimbotActive=not S.AimbotActive
            R.refresh()
        end
    end)

    local renderEnabled=true
    RunService:BindToRenderStep(renderName,Enum.RenderPriority.Camera.Value+1,function(dt)
        if not renderEnabled or closed or not gui.Parent then return end
        local ok,err=pcall(render,dt)
        if not ok then
            renderEnabled=false
            stopPicking()
            warn("[Jamerson v"..ui.version.."] Combate: "..tostring(err))
            RunService:UnbindFromRenderStep(renderName)
        end
    end)
    ui.stopAimbot=function()
        R.cancelPick()
        S.Aimbot=false
        R.aimFollow=nil
        S.AimbotActive=false
        S.PlayerOverlay=false
        for other in pairs(R.overlay) do clearPlayer(other) end
        R.refresh()
    end
    ui.stopReloadIndicators=ui.stopAimbot
    on(gui.Destroying,function()
        ui.stopHitbox()
        stopPicking()
        renderEnabled=false
        RunService:UnbindFromRenderStep(renderName)
        for other in pairs(R.overlay) do clearPlayer(other) end
        for _,conn in ipairs(R.connections) do conn:Disconnect() end
    end)
    if ui.preferences.CombatHitboxEnabled and not closed then R.setHitbox(true,false) end
end
end,function(err)
    return tostring(err).."\n"..debug.traceback()
end)
if not CombatOK then
    warn("[Jamerson v"..ui.version.."] Falha na montagem da aba Combate: "..tostring(CombatErr))
    ui.CombatInitializationError=CombatErr
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-29] PARKOUR: AUTO TIMER
-- [JM-DOC] Controle existente associado ao temporizador visível e seu ciclo de vida.
-- [JM-DOC] =============================================================
-- [JM-DOC] Inicializa o controle Auto Timer e suas conexões.
-- [JM-DOC] Interrompe o movimento automatizado quando o jogo sinaliza restrição.
-- Não remove algemas, não modifica os atributos de restrição e não retoma sozinho.
function ui.courseRestrained()
    local char=player.Character
    if not char then return false end
    local humanoid=char:FindFirstChildOfClass("Humanoid")
    local flags={"Cuffed","IsCuffed","Handcuffed","IsHandcuffed","Arrested","IsArrested","Restrained","IsRestrained","Algemado","Algemada","Detained","IsDetained"}
    local function active(value)
        return value==true or value==1 or type(value)=="string" and (value:lower()=="true" or value:lower()=="cuffed" or value:lower()=="handcuffed" or value:lower()=="arrested" or value:lower()=="restrained" or value:lower()=="algemado")
    end
    for _,obj in ipairs({player,char,humanoid}) do
        for _,name in ipairs(flags) do
            if active(obj:GetAttribute(name)) then return true end
            local flag=obj:FindFirstChild(name)
            if flag and (flag:IsA("BoolValue") or flag:IsA("StringValue") or flag:IsA("IntValue")) and active(flag.Value) then return true end
        end
    end
    if not ui.restraintCache or ui.restraintCache.character~=char or os.clock()>=ui.restraintCache.nextCheck then
        local found=false
        for _,obj in ipairs(char:GetDescendants()) do
            local name=obj.Name:lower():gsub("[^%w]","")
            local named=name:find("handcuff",1,true) or name:find("algema",1,true) or name=="cuffweld" or name=="arrestweld" or name=="restrainweld" or name=="cuffed" or name=="iscuffed" or name=="arrested" or name=="restrained"
            if named then
                if (obj:IsA("BoolValue") or obj:IsA("StringValue") or obj:IsA("IntValue")) and active(obj.Value) then found=true; break end
                if obj:IsA("WeldConstraint") and obj.Enabled and obj.Part0 and obj.Part1 then found=true; break end
                if obj:IsA("Weld") and obj.Part0 and obj.Part1 then found=true; break end
            end
        end
        ui.restraintCache={character=char,nextCheck=os.clock()+0.05,active=found}
    end
    return ui.restraintCache.active
end
-- [JM-DOC] Proteção de cancelamento: cede o movimento ao jogo quando a sessão
-- sofre restrição ou deslocamento externo. Nunca reposiciona o personagem.
function ui.cancelRestrainedCourse()
    if mode~="align" and mode~="replay" then
        ui.courseMotionSample=nil
        return false
    end
    if not ui.markerCourse and not ui.courseRunning then return false end
    local reason
    if ui.courseRestrained() then
        reason="Parkour interrompido: personagem algemado."
    elseif validCharacter() then
        local assemblyRoot=root.AssemblyRootPart
        if hum.PlatformStand or hum.Sit or root.Anchored or (assemblyRoot and not assemblyRoot:IsDescendantOf(root.Parent)) then
            reason="Parkour interrompido: controle do personagem indisponível."
        else
            local sample=ui.courseMotionSample
            if sample and sample.root==root and sample.mode==mode then
                local dt=math.max(0,now()-sample.time)
                local allowance=4+math.min(8,math.max(sample.speed,hum.WalkSpeed,16)*dt)
                if (root.Position-sample.position).Magnitude>allowance then
                    reason="Parkour interrompido: deslocamento externo."
                end
            end
            if not reason and mode=="align" then
                ui.courseMotionSample={root=root,position=root.Position,time=now(),speed=root.AssemblyLinearVelocity.Magnitude,mode=mode}
            end
        end
    else
        reason="Parkour interrompido: personagem alterado."
    end
    if not reason then return false end
    ui.courseRestartBlocked=true
    ui.courseMotionSample=nil
    -- A mesma mensagem informa o motivo no histórico e na notificação.
    warn("[Jamerson Parkour] "..reason)
    local notice=reason
    if mode=="replay" then
        finishReplay(notice,false)
    else
        finishReturn(notice,false)
        ui.notifyCourse("Parkour",notice,false)
    end
    if ui.clearInterruptedCourse then ui.clearInterruptedCourse(notice) end
    return true
end
-- Compartilha a leitura do sinal de Hint entre o timer e o verificador de comandos.
function ui.connectHDHint(receiveHint,onAvailability)
    local storage=game:GetService("ReplicatedStorage")
    local clientName="HDAdminClient"
    local hint,hintConnection
    local function bindHint()
        local client=storage:FindFirstChild(clientName)
        local signals=client and client:FindFirstChild("Signals")
        local target=signals and signals:FindFirstChild("Hint")
        if target==hint then return end
        if hintConnection then
            hintConnection:Disconnect()
            local index=table.find(connections,hintConnection)
            if index then table.remove(connections,index) end
            hintConnection=nil
        end
        hint=target
        if hint and hint:IsA("RemoteEvent") then
            hintConnection=connect(hint.OnClientEvent,receiveHint)
        elseif hint and hint:IsA("BindableEvent") then
            hintConnection=connect(hint.Event,receiveHint)
        end
        if onAvailability then onAvailability(hintConnection~=nil) end
    end
    connect(storage.DescendantAdded,function(obj)
        if obj.Name=="Hint" or obj.Name=="Signals" or obj.Name==clientName then bindHint() end
    end)
    connect(storage.DescendantRemoving,function(obj)
        if hint and (obj==hint or hint:IsDescendantOf(obj)) then
            task.defer(function() if not closed and gui.Parent then bindHint() end end)
        end
    end)
    bindHint()
end
function ui.setupAutoTimer(page,onTimerStarted)
    -- Contador escuta o Countdown do HD Admin. Mensagem escuta o comando de um jogador.
    local messageMode=ui.preferences.autoTimerMessage
    local autoTimer=false
    local pendingStart,hintUntil,generation=nil,0,0
    local RETRY_WINDOW=1.5
    local seen,order,echoes={},{},{}
    local chatListeners={}
    local resetSource

    label("Auto Timer",14,245,80,23,12,muted,page)
    local timerStatus=label("",14,268,436,13,10,muted,page)
    timerStatus.Name="AutoTimerStatus"
    timerStatus.Visible=false
    local function showTimerStatus(text)
        timerStatus.Text=text or ""
        timerStatus.Visible=timerStatus.Text~=""
    end
    local counterAvailable,checkCounterAt=false,nil
    local missingCounter="Contador não encontrado."
    local function updateCounter(available)
        counterAvailable=available
        -- Dá tempo para o HD Admin carregar ou recriar o sinal de contagem.
        checkCounterAt=autoTimer and not messageMode and not available and os.clock()+2 or nil
        if available and timerStatus.Text==missingCounter then showTimerStatus() end
    end
    -- O campo é o mesmo, mas cada modo guarda seu próprio atraso.
    local modeButton,delayInput,delayKey
    local function paintTiming()
        modeButton.Text=messageMode and "Mensagem" or "Contador"
        delayKey=messageMode and "autoTimerMessageDelayMs" or "autoTimerDelayMs"
        delayInput.Text=tostring(ui.preferences[delayKey] or 0)
    end
    local function saveDelay()
        local n=tonumber(delayInput.Text:match("^%s*(%d+)%s*$") or "")
        if n then ui.savePreference(delayKey,n) end
        delayInput.Text=tostring(ui.preferences[delayKey] or 0)
    end
    modeButton=button("",187,245,203,23,function()
        if delayInput:IsFocused() then saveDelay() end
        messageMode=not messageMode
        ui.savePreference("autoTimerMessage",messageMode)
        resetSource()
        paintTiming()
    end,false,page)
    modeButton.Name="AutoTimerSource"
    delayInput=Instance.new("TextBox",page)
    delayInput.Name="AutoTimerDelayMs"
    delayInput.Position=UDim2.fromOffset(100,245)
    delayInput.Size=UDim2.fromOffset(52,23)
    delayInput.BackgroundColor3=Color3.fromRGB(36,36,40)
    delayInput.BorderSizePixel=0
    delayInput.Font=Enum.Font.GothamMedium
    delayInput.TextSize=12
    delayInput.TextColor3=Color3.fromRGB(237,237,240)
    delayInput.PlaceholderText="0"
    delayInput.ClearTextOnFocus=false
    Instance.new("UICorner",delayInput).CornerRadius=UDim.new(0,6)
    label("ms",158,245,21,23,11,muted,page)
    connect(delayInput.FocusLost,saveDelay)
    paintTiming()
    -- Com atraso zero, a largada continua no próprio evento.
    local function tryStart(now)
        local attempt=pendingStart
        if not attempt or now<attempt.nextTry then return end
        pendingStart=nil
        if not attempt.character or player.Character~=attempt.character then
            showTimerStatus("Timer cancelado • Personagem alterado")
            return
        end
        if now>attempt.deadline then
            showTimerStatus("Não iniciou • "..(attempt.reason or "Tempo esgotado"))
            return
        end
        if ui.tasPrompt or ui.hasDraft() or ui.tasResume then
            showTimerStatus("Timer pausado • confira o TAS")
            return
        end
        local token=generation
        local ok,reason,retry=onTimerStarted(attempt.seconds,attempt)
        if token~=generation or closed or not gui.Parent then return end
        if not ok and retry and not pendingStart then
            attempt.reason=reason
            attempt.nextTry=attempt.message and now or now+0.10
            pendingStart=attempt
            return
        end
        if not ok then showTimerStatus("Não iniciou • "..(reason or "Falha ao iniciar")) end
    end
    local function requestStart(seconds,now)
        local delay=ui.preferences[delayKey] or 0
        local due=now+delay/1000
        pendingStart={seconds=seconds,deadline=due+RETRY_WINDOW,nextTry=due,character=player.Character,message=messageMode}
        showTimerStatus()
        if delay==0 then tryStart(now) end
    end
    ui.connectHDHint(function(kind,value)
        if not autoTimer or messageMode or closed or not gui.Parent then return end
        if type(kind)=="table" then kind,value=kind[1],kind[2] end
        if kind~="Countdown" or type(value)~="number" or not (value>=4 and value<math.huge) then return end
        local now=os.clock()
        if pendingStart or now<hintUntil then return end
        hintUntil=now+value
        requestStart(value,now)
    end,updateCounter)

    -- O prefixo pode conter letras, números, símbolos ou vários caracteres.
    -- Só aceita o comando completo no início da mensagem, seguido dos segundos.
    local function commandSeconds(text)
        if type(text)~="string" then return end
        local token,digits=text:gsub("\194\160"," "):match("^%s*(%S+)%s+(%d+)%+?%s*$")
        if not token then return end
        token=token:lower()
        if not (token:match("^.+cd$") or token:match("^.+countdown$")) then return end
        local value=tonumber(digits)
        if value and value>=4 and value<math.huge then return value end
    end
    local function receiveCommand(text,userId,source,id)
        if not autoTimer or not messageMode or closed or not gui.Parent or not userId then return end
        local seconds=commandSeconds(text)
        if not seconds then return end
        -- O mesmo envio pode chegar pelos dois sinais. Não espere pelo segundo.
        if id and id~="" then
            if seen[id] then return end
            seen[id]=true
            order[#order+1]=id
            if #order>48 then seen[table.remove(order,1)]=nil end
        end
        local now=os.clock()
        local last=echoes[userId]
        if last and last.source~=source and last.seconds==seconds and now-last.at<2 then return end
        echoes[userId]={source=source,seconds=seconds,at=now}
        if not pendingStart then requestStart(seconds,now) end
    end
    local function watchPlayer(other)
        if not autoTimer or not messageMode or closed or chatListeners[other] then return end
        local ok,signal=pcall(function() return other.Chatted end)
        if not ok or not signal then return end
        chatListeners[other]=signal:Connect(function(text,recipient)
            if not recipient then receiveCommand(text,other.UserId,"player") end
        end)
    end
    local function forgetPlayer(other)
        local listener=chatListeners[other]
        if listener then listener:Disconnect(); chatListeners[other]=nil end
        echoes[other.UserId]=nil
    end
    local function stopChat()
        for other in pairs(chatListeners) do forgetPlayer(other) end
        table.clear(seen)
        table.clear(order)
        table.clear(echoes)
    end
    local ok,received=pcall(function() return game:GetService("TextChatService").MessageReceived end)
    if ok and received then
        connect(received,function(message)
            if not autoTimer or not messageMode or closed or not message.TextSource
                or message.Status~=Enum.TextChatMessageStatus.Success then return end
            local channel=message.TextChannel
            if channel and channel.Name:sub(1,11)=="RBXWhisper:" then return end
            receiveCommand(message.Text,message.TextSource.UserId,"chat",message.MessageId)
        end)
    end
    connect(Players.PlayerAdded,watchPlayer)
    connect(Players.PlayerRemoving,forgetPlayer)
    ui.stopAutoTimerChat=stopChat
    gui.Destroying:Connect(stopChat)
    resetSource=function()
        generation+=1
        pendingStart,hintUntil=nil,0
        stopChat()
        if autoTimer and messageMode then
            for _,other in ipairs(Players:GetPlayers()) do watchPlayer(other) end
        end
        showTimerStatus()
        updateCounter(counterAvailable)
    end
    local setTimerEnabled=ui.parkourSwitch(page,"AutoTimer",246,function(value)
        ui.savePreference("autoTimer",value)
        autoTimer=value
        ui.autoTimerEnabled=value
        resetSource()
    end)
    connect(RunService.Heartbeat,function()
        if not autoTimer or closed or not gui.Parent then return end
        if checkCounterAt and os.clock()>=checkCounterAt then
            checkCounterAt=nil
            showTimerStatus(missingCounter)
        end
        if pendingStart then tryStart(os.clock()) end
    end)
    ui.applyAutoTimerPreference=function()
        if not closed and gui.Parent then setTimerEnabled(ui.preferences.autoTimer) end
    end
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-30] PARKOUR: AUTO SELEÇÃO
-- [JM-DOC] Controle existente da seleção por proximidade e seu estado.
-- [JM-DOC] =============================================================
-- [JM-DOC] Inicializa o controle Auto Seleção e suas conexões.
function ui.setupAutoSelection(page,findNearest,selectNearest,isSelected,onDisabled)
    local enabled=false
    ui.autoSelectionEnabled=false
    local nextCheck=0
    local retryAt=0
    local lastSlot,lastId
    local variants={"Normal","Sem burla","De costas","De lado"}
    local selectedVariant=ui.preferences.autoSelectionVariant
    local autoLabel=label("Auto Seleção",14,283,166,23,12,muted,page)
    local variantButton
    variantButton=button(variants[selectedVariant],187,283,203,23,function()
        selectedVariant=selectedVariant%#variants+1
        ui.savePreference("autoSelectionVariant",selectedVariant)
        variantButton.Text=variants[selectedVariant]
        lastSlot,lastId=nil,nil
        nextCheck=0
    end,false,page)
    -- O filtro é exclusivo: somente a variante escolhida entra na busca.
    local setSelectionEnabled=ui.parkourSwitch(page,"AutoSelection",283,function(value)
        ui.savePreference("autoSelection",value)
        enabled=value
        ui.autoSelectionEnabled=value
        autoLabel.Text="Auto Seleção"
        lastSlot,lastId=nil,nil
        retryAt=0
        nextCheck=0
        if not value and onDisabled then onDisabled() end
    end)
    function ui.checkAutoSelection(immediate)
        if not enabled or closed or (immediate~=true and os.clock()<nextCheck) then return end
        nextCheck=os.clock()+0.15
        local caption="Auto Seleção"
        if ui.tasPanelOpen() then
            caption="Auto Seleção • Pausada"
            lastSlot,lastId,retryAt=nil,nil,0
        elseif mode=="idle" and ui.hasDraft() then
            caption="Auto Seleção • TAS não salvo"
        end
        if autoLabel.Text~=caption then autoLabel.Text=caption end
        if not ui.canSelectCourse(true) then return end
        local slot,id,ready=findNearest(selectedVariant)
        if not ready then return end
        if not slot then
            lastSlot,lastId=nil,nil
            return
        end
        -- O cache só impede trabalho repetido enquanto a seleção existe.
        -- Uma seleção limpa após parar pode ser refeita sem alternar o switch.
        if isSelected and isSelected(slot,id) then
            lastSlot,lastId=slot,id
            retryAt=0
            return
        end
        if immediate~=true and slot==lastSlot and id==lastId and os.clock()<retryAt then return end
        lastSlot,lastId=slot,id
        retryAt=os.clock()+1.5
        selectNearest(slot,id)
    end
    connect(RunService.Heartbeat,ui.checkAutoSelection)
    ui.applyAutoSelectionPreference=function()
        if not closed and gui.Parent then setSelectionEnabled(ui.preferences.autoSelection) end
    end
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-31] PARKOUR E CONFIGURAÇÕES
-- [JM-DOC] Grade dos percursos, variantes, vínculo com gravações e painel de automações.
-- [JM-DOC] =============================================================
function ui.mountCoursePages()
do
    local page=ui.parkourPage
    -- Em studs. A margem evita perder e retomar a seleção na borda do raio.
    local AUTO_SELECT_RADIUS=12
    local AUTO_RELEASE_RADIUS=15
    local courses={"Parkour 1","Parkour 2","Parkour 3","Parkour 4","Torre 1","Torre 2"}
    local variants={"Normal","Sem burla","De costas","De lado"}
    local names,slots,courseOf,variantOf={},{},{},{}
    -- [JM-DOC] Converte percurso e variante em um índice de vínculo.
    local function slotIndex(course,variant)
        return variant==1 and course or 6+(course-1)*3+variant-1
    end
    for i,course in ipairs(courses) do
        for v,variant in ipairs(variants) do
            local index=slotIndex(i,v)
            names[index]=v==1 and course or course.." • "..variant
            slots[index]=""
            courseOf[index]=i
            variantOf[index]=v
        end
    end
    local expandedCourse=nil
    local settingsCourse=nil
    local displayedSettings=nil
    local settingsBusy=false
    local settingsArrows={}
    local courseButtons,settingsButtons,courseArrows={},{},{}
    local variantPanel,variantHeading
    local entries,byId={},{}
    local selecting,activeSlot,selectedSlot,selectedId
    ui.courseSelectedAutomatically=false
    local selectionRequest=nil
    local selectionBusy=false
    local nextMarkerRepair=0
    local updateSlots
    local available=false
    local legacyConfigPath=STORE.."/parkours_"..tostring(game.PlaceId)..".json"
    local configPath=STORE.."/parkours_variants_"..tostring(game.PlaceId)..".json"
    local runButtons,slotButtons={},{}
    local slotViews={}
    local chooseConnections={}
    local message=label("Selecione um percurso e sua variante.",14,217,436,13,10,muted,page)
    local configMessage=label("",14,241,436,16,10,muted,ui.settingsPage)
    configMessage.ZIndex=3
    local action=Instance.new("TextButton",gui)
    action.Name="ParkourAction"
    action.AnchorPoint=Vector2.new(0.5,1)
    action.Position=UDim2.new(0.5,0,1,-70)
    action.Size=UDim2.fromOffset(242,56)
    action.BackgroundColor3=Color3.fromRGB(19,19,21)
    action.BackgroundTransparency=0.15
    action.BorderSizePixel=0
    action.Text="INICIAR"
    action.Font=Enum.Font.GothamBold
    action.TextSize=16
    action.TextColor3=Color3.fromRGB(245,245,248)
    action.AutoButtonColor=false
    action.Modal=false
    action.Visible=false
    action.Active=false
    action.ZIndex=60
    Instance.new("UICorner",action).CornerRadius=UDim.new(0,15)
    local actionStroke=Instance.new("UIStroke",action)
    actionStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    actionStroke.Color=Color3.fromRGB(90,90,98)
    actionStroke.Thickness=1.5
    local actionScale=Instance.new("UIScale",action)
    actionScale.Scale=ui.scale.Scale
    connect(ui.scale:GetPropertyChangedSignal("Scale"),function() actionScale.Scale=ui.scale.Scale end)
    local feedback=label("",0,0,330,38,12,Color3.fromRGB(245,245,248),gui)
    feedback.Name="ParkourFeedback"
    feedback.AnchorPoint=Vector2.new(0.5,1)
    feedback.Position=UDim2.new(0.5,0,1,-134)
    feedback.BackgroundColor3=Color3.fromRGB(28,28,30)
    feedback.BackgroundTransparency=0.12
    feedback.TextXAlignment=Enum.TextXAlignment.Center
    feedback.TextWrapped=true
    feedback.TextTruncate=Enum.TextTruncate.None
    feedback.ZIndex=61
    feedback.Visible=false
    Instance.new("UICorner",feedback).CornerRadius=UDim.new(0,9)
    local feedbackScale=Instance.new("UIScale",feedback)
    feedbackScale.Scale=ui.scale.Scale
    connect(ui.scale:GetPropertyChangedSignal("Scale"),function() feedbackScale.Scale=ui.scale.Scale end)
    local feedbackGeneration=0
    -- [JM-DOC] Exibe a mensagem de feedback do percurso.
    local function showFeedback(reason)
        feedbackGeneration=feedbackGeneration+1
        local generation=feedbackGeneration
        feedback.Text=tostring(reason)
        feedback.Visible=true
        task.delay(4,function()
            if not closed and generation==feedbackGeneration then feedback.Visible=false end
        end)
    end
    local actionState="hidden"
    local actionGeneration=0
    -- [JM-DOC] Define a aparência do controle de ação conforme seu estado.
    local function setAction(state)
        if state==actionState and (state=="hidden" or (action.Visible and action.Active==(state~="waiting") and action.TextTransparency<0.99)) then return end
        local previous=actionState
        actionState=state
        actionGeneration=actionGeneration+1
        local generation=actionGeneration
        if state=="hidden" then
            action.Active=false
            ui.tween(actionStroke,0.14,{Transparency=1},"parkourActionStrokeFade")
            local t=ui.tween(action,0.14,{Position=UDim2.new(0.5,0,1,-58),BackgroundTransparency=1,TextTransparency=1},"parkourActionFade")
            t.Completed:Once(function(result)
                if not closed and result==Enum.PlaybackState.Completed and generation==actionGeneration then action.Visible=false end
            end)
            return
        end
        action.Text=state=="running" and "PARAR" or state=="waiting" and "AGUARDANDO STARTPOS" or "INICIAR"
        local color=state=="running" and Color3.fromRGB(70,24,30) or Color3.fromRGB(19,19,21)
        local border=state=="running" and Color3.fromRGB(246,69,84) or Color3.fromRGB(90,90,98)
        if previous=="hidden" and not action.Visible then
            action.Position=UDim2.new(0.5,0,1,-58)
            action.BackgroundTransparency=1
            action.TextTransparency=1
            actionStroke.Transparency=1
            action.BackgroundColor3=color
            actionStroke.Color=border
        end
        action.Visible=true
        action.Active=state~="waiting"
        ui.tween(action,0.10,{Position=UDim2.new(0.5,0,1,-70),BackgroundTransparency=0.15,TextTransparency=0},"parkourActionFade")
        ui.tween(actionStroke,0.20,{Transparency=0},"parkourActionStrokeFade")
        ui.tween(action,0.18,{BackgroundColor3=color},"parkourActionColor")
        ui.tween(actionStroke,0.18,{Color=border},"parkourActionStrokeColor")
    end
    -- [JM-DOC] Limpa a seleção atual e, quando solicitado, seu marcador.
    local function clearSelection(removeMarker)
        selectionRequest=nil
        if removeMarker and ui.markerOwner=="course" then clearMarker() end
        selectedSlot=nil
        selectedId=nil
        ui.courseSelectedAutomatically=false
        ui.markerCourse=nil
        setAction("hidden")
    end
    function ui.cancelCourseSelection()
        if selectedSlot or selectionRequest or selectionBusy then
            clearSelection(true)
            if updateSlots then updateSlots() end
        end
    end
    -- [JM-DOC] Encerra também a seleção e impede que um timer antigo retome a execução.
    function ui.clearInterruptedCourse(reason)
        activeSlot=nil
        clearSelection(true)
        message.Text=reason
        feedbackGeneration=feedbackGeneration+1
        feedback.Visible=false
        if updateSlots then updateSlots() end
    end
    local function autoCourseInRange(id,radius)
        local entry=byId[id]
        local char=player.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        return root and entry and entry.startPosition and (root.Position-entry.startPosition).Magnitude<=radius
    end
    local function releaseDistantCourse()
        if not ui.courseSelectedAutomatically or autoCourseInRange(selectedId,AUTO_RELEASE_RADIUS) then return false end
        clearSelection(true)
        message.Text="Aproxime-se do início de um percurso."
        updateSlots()
        return true
    end
    -- [JM-DOC] Atualiza a interface associada à seleção atual.
    local function syncSelectedCourse()
        if not selectedSlot or not selectedId or releaseDistantCourse() then return end
        ui.markerCourse=names[selectedSlot]
        if not marker or marker.Parent~=ui.worldVisuals or ui.markerOwner~="course" or not ui.markerInfo or not ui.markerInfo.detail.Parent then
            if os.clock()>=nextMarkerRepair then
                nextMarkerRepair=os.clock()+0.25
                local ok,err=pcall(showMarker)
                if not ok then warn("[Parkour StartPos] "..tostring(err)) end
            end
        end
        local ready,reason,why=nearStart()
        setAction(ready and "ready" or (why=="ground" or why=="height" or why=="anchored") and "waiting" or "hidden")
        message.Text=ready and "Clique em INICIAR." or (names[selectedSlot].." | "..reason)
    end
    -- [JM-DOC] Processa a solicitação de seleção de percurso.
    local function requestCourse(i,id,automatic,approvedDraft,relink)
        if ui.tasPrompt or (automatic and not ui.canSelectCourse(true)) then return end
        if ui.courseRestrained() then
            message.Text="Personagem algemado."
            return
        end
        if automatic and (ui.courseRestartBlocked or (selectionBusy and not relink) or selectedSlot==i and selectedId==id) then return end
        if not automatic and not relink then ui.courseRestartBlocked=nil end
        if selectionRequest and selectionRequest.slot==i and selectionRequest.id==id or not selectionBusy and selectedSlot==i and selectedId==id then
            clearSelection(true)
            message.Text="Seleção cancelada."
            updateSlots()
            return
        end
        selectionRequest={slot=i,id=id,automatic=automatic==true,approvedDraft=approvedDraft,relink=relink}
        setAction("hidden")
        feedbackGeneration=feedbackGeneration+1
        feedback.Visible=false
        message.Text="Carregando "..names[i].."..."
        if selectionBusy then return end
        selectionBusy=true
        while selectionRequest and not closed do
            local request=selectionRequest
            local ok,loaded=pcall(loadRecording,request.id,names[request.slot],function()
                return selectionRequest==request and not closed and mode=="idle" and slots[request.slot]==request.id
            end,request.approvedDraft,request.automatic)
            if selectionRequest==request then
                selectionRequest=nil
                if ok and loaded and mode=="idle" and activeSaveId==request.id and slots[request.slot]==request.id then
                    selectedSlot,selectedId=request.slot,request.id
                    ui.courseSelectedAutomatically=request.automatic
                    nextMarkerRepair=0
                    syncSelectedCourse()
                    updateSlots()
                    if not request.automatic and not request.relink then ui.minimize() end
                else
                    if not ok then warn("[Parkour Selection] "..tostring(loaded)) end
                    clearSelection(true)
                    message.Text="Não foi possível carregar o TAS."
                    updateSlots()
                end
            end
        end
        selectionBusy=false
    end
    -- Restaura somente a prévia do percurso já carregado, sem iniciar movimento.
    function ui.restoreStoppedCourseSelection(slot)
        if not ui.autoSelectionEnabled or ui.courseRestartBlocked or not ui.canSelectCourse(true)
            or selectionBusy or not slot then return false end
        local id=slots[slot]
        if not id or id=="" or not byId[id] or activeSaveId~=id or #frames<2 then return false end
        if ui.courseRestrained() or not autoCourseInRange(id,AUTO_SELECT_RADIUS) then return false end
        selectedSlot,selectedId=slot,id
        ui.courseSelectedAutomatically=true
        nextMarkerRepair=0
        syncSelectedCourse()
        return true
    end
    -- [JM-DOC] Controle da ação de início ou encerramento do percurso.
    local function activateCourse(automatic,immediate)
        if closed or exporting or selectionBusy or ui.courseRestartBlocked then return end
        if ui.courseRestrained() then
            ui.cancelRestrainedCourse()
            message.Text="Personagem algemado."
            return
        end
        if activeSlot and (mode=="align" or mode=="replay") then
            if automatic then return end
            local previousSlot=activeSlot
            stop()
            activeSlot=nil
            clearSelection(false)
            feedback.Visible=false
            if not ui.restoreStoppedCourseSelection(previousSlot) then
                message.Text="Percurso interrompido."
            end
            if updateSlots then updateSlots() end
            return
        end
        if actionState~="ready" or not selectedSlot or mode~="idle" or selectedId~=activeSaveId or slots[selectedSlot]~=selectedId or not byId[selectedId] then return end
        if releaseDistantCourse() then return end
        local ready,reason,why=nearStart()
        if not ready then
            setAction((why=="ground" or why=="height" or why=="anchored") and "waiting" or "hidden")
            message.Text=reason
            showFeedback(reason)
            return
        end
        disableQTE()
        local i=selectedSlot
        feedback.Visible=false
        local ok,problem=pcall(function()
            play()
            -- Na largada, executa já o primeiro alinhamento, com as mesmas
            -- verificações de chão, posição e percurso do ciclo de renderização.
            if immediate and mode=="align" and not ui.cancelRestrainedCourse() then align(now()) end
        end)
        if not ok then
            warn("[Jamerson Parkour] "..tostring(problem))
            if mode=="align" or mode=="replay" then pcall(stop) end
            setStatus("Erro ao iniciar | Confira o console")
        end
        if ok and (mode=="align" or mode=="replay") then
            activeSlot=i
            selectedSlot=nil
            selectedId=nil
            ui.courseSelectedAutomatically=false
            setAction("running")
        else
            message.Text=status.Text
            showFeedback(status.Text)
            setAction("hidden")
        end
        if updateSlots then updateSlots() end
    end
    connect(action.Activated,function() activateCourse(false) end)
    local bg=ui.surface(page,0,0,464,232,nil,10,true)
    bg.ZIndex=1
    ui.surface(page,0,240,464,72,nil,10,true)
    local courseGrid=Instance.new("Frame",page)
    courseGrid.Position=UDim2.fromOffset(14,26)
    courseGrid.Size=UDim2.fromOffset(436,190)
    courseGrid.BackgroundTransparency=1
    variantPanel=ui.surface(courseGrid,0,0,436,92,Color3.fromRGB(38,38,38),8,true)
    variantPanel.Visible=false
    variantPanel.ClipsDescendants=true
    variantPanel.Size=UDim2.fromOffset(436,0)
    variantHeading=label("",10,3,416,18,10,muted,variantPanel)
    local displayedCourse=nil
    local courseLayoutBusy=false
    local courseLayoutGeneration=0
    -- [JM-DOC] Reorganiza as linhas da grade conforme a variante expandida.
    local function layoutCourses(instant)
        courseLayoutGeneration=courseLayoutGeneration+1
        local generation=courseLayoutGeneration
        local desired=expandedCourse
        local function valid()
            return not closed and generation==courseLayoutGeneration and variantPanel.Parent~=nil
        end
        local function moveRows(course,duration)
            local expandedRow=course and math.floor((course-1)/2)
            for i=1,#courses do
                local row=math.floor((i-1)/2)
                local target=UDim2.fromOffset(((i-1)%2)*220,row*32+(expandedRow and row>expandedRow and 98 or 0))
                if instant then
                    courseButtons[i].Position=target
                else
                    ui.tween(courseButtons[i],duration,{Position=target},"courseRowMotion"..i)
                end
            end
        end
        local function finish()
            if not valid() then return end
            courseLayoutBusy=false
            if updateSlots then updateSlots() end
        end
        local function openDesired()
            if not valid() then return end
            displayedCourse=desired
            if not desired then
                variantPanel.Visible=false
                finish()
                return
            end
            local row=math.floor((desired-1)/2)
            variantPanel.Position=UDim2.fromOffset(0,row*32+31)
            variantPanel.Size=UDim2.fromOffset(436,0)
            variantHeading.Text="VARIANTES  •  "..string.upper(courses[desired])
            variantPanel.Visible=true
            if updateSlots then updateSlots() end
            moveRows(desired,0.24)
            local tween=ui.tween(variantPanel,0.24,{Size=UDim2.fromOffset(436,92)},"courseVariantMotion")
            tween.Completed:Once(function(state)
                if state==Enum.PlaybackState.Completed then finish() end
            end)
        end
        if instant then
            moveRows(nil,0)
            displayedCourse=nil
            courseLayoutBusy=false
            variantPanel.Visible=false
            return
        end
        courseLayoutBusy=true
        if updateSlots then updateSlots() end
        if variantPanel.Visible then
            moveRows(nil,0.16)
            local tween=ui.tween(variantPanel,0.16,{Size=UDim2.fromOffset(436,0)},"courseVariantMotion")
            tween.Completed:Once(function(state)
                if state~=Enum.PlaybackState.Completed or not valid() then return end
                variantPanel.Visible=false
                openDesired()
            end)
        else
            openDesired()
        end
    end
    for i=1,#courses do
        courseButtons[i]=button(courses[i],((i-1)%2)*220,math.floor((i-1)/2)*32,216,27,function()
            if expandedCourse==i then expandedCourse=nil else expandedCourse=i end
            layoutCourses()
            updateSlots()
        end,false,courseGrid)
        courseButtons[i].Font=Enum.Font.GothamBold
        local arrow=Instance.new("Frame",courseButtons[i])
        arrow.Name="ExpandIcon"
        arrow.AnchorPoint=Vector2.new(0.5,0.5)
        arrow.Position=UDim2.new(1,-16,0.5,0)
        arrow.Size=UDim2.fromOffset(16,16)
        arrow.BackgroundTransparency=1
        arrow.ZIndex=courseButtons[i].ZIndex+1
        for j=1,2 do
            local line=Instance.new("Frame",arrow)
            line.AnchorPoint=Vector2.new(0.5,0.5)
            line.Position=UDim2.fromOffset(j==1 and 5.5 or 10.5,8)
            line.Size=UDim2.fromOffset(8,3)
            line.BackgroundColor3=Color3.fromRGB(156,156,163)
            line.BorderSizePixel=0
            line.Rotation=j==1 and 45 or -45
            line.ZIndex=arrow.ZIndex+1
            Instance.new("UICorner",line).CornerRadius=UDim.new(0.5,0)
        end
        courseArrows[i]=arrow
    end
    for i=1,#names do
        if courseOf[i]>4 and variantOf[i]==2 then continue end
        local v=variantOf[i]
        local x=10+(((courseOf[i]>4 and v>2 and v-1 or v)-1)%2)*210
        local y=23+math.floor(((courseOf[i]>4 and v>2 and v-1 or v)-1)/2)*31
        runButtons[i]=button(variants[v],x,y,206,27,function()
            if exporting then return end
            if mode=="align" or mode=="replay" then
                if activeSlot==i then
                    activateCourse(false)
                else
                    message.Text="Pare o percurso atual primeiro."
                end
                return
            end
            if mode~="idle" then message.Text="Finalize a gravação no TAS primeiro."; return end
            local id=slots[i]
            if not byId[id] then message.Text="Configure o TAS de "..names[i].." em Configurações."; return end
            ui.confirmTAS("Salvar antes de abrir "..names[i].."?",function(approvedDraft)
                if slots[i]==id and byId[id] then requestCourse(i,id,false,approvedDraft) end
            end)
        end,false,variantPanel)
        runButtons[i].Font=Enum.Font.GothamBold
        runButtons[i].Visible=false
    end
    label("PARKOURS E TORRES",14,6,280,20,13,nil,page)
    do
        -- Captura local, temporária e somente visual das poses reais de locomoção.
        -- PreSimulation ocorre depois de o Animator atualizar os Motor6D.
        local motion={char=nil,cycles={},joints={},lastSample=0}
        local function locomotionTrack(human)
            local animator=human:FindFirstChildOfClass("Animator")
            if not animator then return end
            local chosen,best,named=nil,-math.huge,false
            for _,track in ipairs(animator:GetPlayingAnimationTracks()) do
                local animation=track.Animation
                local name=(track.Name.." "..(animation and animation.Name or "")):lower()
                local run=name:find("run",1,true) or name:find("sprint",1,true) or name:find("corr",1,true)
                local excluded=name:find("idle",1,true) or name:find("jump",1,true) or name:find("fall",1,true)
                    or name:find("climb",1,true) or name:find("swim",1,true) or name:find("land",1,true)
                if animation and track.IsPlaying and track.Length>0.12 and track.Speed>0.05 and track.WeightCurrent>0.10
                    and (track.Looped or run) and not excluded then
                    local score=track.WeightCurrent+(run and 2 or 0)+(track.Priority==Enum.AnimationPriority.Movement and 0.5 or 0)
                    if score>best then chosen,best,named=track,score,run~=nil end
                end
            end
            return chosen,named
        end
        connect(RunService.PreSimulation,function()
            if closed then return end
            local char=player.Character
            if motion.char~=char then
                motion.char=char
                motion.cycles={}
                motion.joints=char and collectJoints(char) or {}
            end
            if not char then return end
            local rootPart=char:FindFirstChild("HumanoidRootPart")
            local human=char:FindFirstChildOfClass("Humanoid")
            if not rootPart or not human or human.FloorMaterial==Enum.Material.Air or human.MoveDirection.Magnitude<0.2 then return end
            local v=rootPart.AssemblyLinearVelocity
            local speed=Vector3.new(v.X,0,v.Z).Magnitude
            if speed<5 then return end
            local stamp=os.clock()
            if stamp-motion.lastSample<1/60 then return end
            local track,named=locomotionTrack(human)
            if not track then return end
            motion.lastSample=stamp
            local id=track.Animation.AnimationId
            if id=="" then id=track.Name end
            local period=track.Length/track.Speed
            if period<0.12 or period>4 then return end
            local cycle=motion.cycles[id]
            if not cycle or stamp-cycle.last>120 or speed>cycle.speed*1.25 then
                cycle={bins={},speed=speed,period=period,named=named,last=stamp}
                motion.cycles[id]=cycle
            end
            -- Não substitui a corrida já capturada por passadas mais lentas.
            if speed<cycle.speed*0.80 then return end
            cycle.last=stamp
            cycle.speed=cycle.speed*0.90+speed*0.10
            cycle.period=cycle.period*0.90+period*0.10
            cycle.named=cycle.named or named
            local phase=(track.TimePosition/track.Length)%1
            local pose={}
            for key,joint in pairs(motion.joints) do
                if joint.Parent then pose[key]=joint.Transform end
            end
            if next(pose) then cycle.bins[math.floor(phase*32)]={phase=phase,pose=pose} end
        end)
        local function liveCycle(char)
            if char~=motion.char then return end
            local best,score
            for _,cycle in pairs(motion.cycles) do
                if cycle.last then
                    local samples={}
                    for _,sample in pairs(cycle.bins) do samples[#samples+1]=sample end
                    table.sort(samples,function(a,b) return a.phase<b.phase end)
                    if #samples>=8 then
                        local gap=1+samples[1].phase-samples[#samples].phase
                        for i=2,#samples do gap=math.max(gap,samples[i].phase-samples[i-1].phase) end
                        local rank=cycle.speed+(cycle.named and 4 or 0)
                        if gap<=0.34 and (not score or rank>score) then
                            best={samples=samples,speed=cycle.speed,period=cycle.period,rank=rank,source="live"}
                            score=rank
                        end
                    end
                end
            end
            return best
        end
        -- Cache local por mapa e estrutura do avatar; gravações originais não são modificadas.
        local cachePath=STORE.."/parkour_run_cycle_"..tostring(game.PlaceId)..".json"
        local cached,cacheSignature,lastLiveSave
        local function rigSignature(char)
            local names={}
            for key in pairs(collectJoints(char)) do names[#names+1]=key end
            table.sort(names)
            local h=char:FindFirstChildOfClass("Humanoid")
            return (h and h.RigType.Name or "")..":"..table.concat(names,"|")
        end
        local function validCycle(cycle)
            if type(cycle)~="table" or not finite(cycle.speed) or cycle.speed<5 or cycle.speed>150
                or not finite(cycle.period) or cycle.period<0.12 or cycle.period>4
                or type(cycle.samples)~="table" or #cycle.samples<8 or #cycle.samples>40 then return false end
            local prev=-1
            local gap=0
            for _,sample in ipairs(cycle.samples) do
                if type(sample)~="table" or not finite(sample.phase) or sample.phase<=prev or sample.phase<0
                    or sample.phase>=1 or type(sample.pose)~="table" or not next(sample.pose) then return false end
                if prev>=0 then gap=math.max(gap,sample.phase-prev) end
                prev=sample.phase
            end
            return math.max(gap,1+cycle.samples[1].phase-prev)<=0.34
        end
        local function rememberCycle(char,cycle)
            if not validCycle(cycle) then return nil end
            local signature=rigSignature(char)
            cached,cacheSignature=cycle,signature
            pcall(function()
                if not storageAvailable() then return end
                ensureStore()
                local data={schema=1,rig=signature,speed=cycle.speed,period=cycle.period,rank=cycle.rank,source=cycle.source,samples={}}
                for _,sample in ipairs(cycle.samples) do
                    local pose={}
                    for key,value in pairs(sample.pose) do pose[key]=cf(value) end
                    data.samples[#data.samples+1]={phase=sample.phase,pose=pose}
                end
                writefile(cachePath,HttpService:JSONEncode(data))
            end)
            return cycle
        end
        local function loadCycle(char)
            local signature=rigSignature(char)
            if cacheSignature==signature then return cached end
            cacheSignature,cached=signature,nil
            lastLiveSave=nil
            local ok,cycle=pcall(function()
                if not storageAvailable() or not isfile or not isfile(cachePath) then return end
                local data=HttpService:JSONDecode(readfile(cachePath))
                if type(data)~="table" or data.schema~=1 or data.rig~=signature or not validCycle(data) then return end
                local allowed=collectJoints(char)
                for _,sample in ipairs(data.samples) do
                    local pose={}
                    for key,value in pairs(sample.pose) do
                        if allowed[key] and numericArray(value,12) then pose[key]=cframe(value) end
                    end
                    if not next(pose) then return end
                    sample.pose=pose
                end
                if not finite(data.rank) then data.rank=data.speed end
                return data
            end)
            if ok and cycle then cached=cycle end
            return cached
        end
        local function runningName(name)
            name=string.lower(name or "")
            return name:find("run",1,true)~=nil or name:find("sprint",1,true)~=nil or name:find("corr",1,true)~=nil
        end
        local function animationId(id)
            return type(id)=="string" and id:match("^rbxassetid://%d+$") and id or nil
        end
        -- Reaproveita quadros já gravados e identifica as animações de locomoção do avatar.
        local function recordingMotion(run)
            local groups={}
            for _,f in ipairs(run) do
                if f.grounded and type(f.animations)=="table" and type(f.jointPose)=="table" and next(f.jointPose) then
                    local velocity=v3(f.velocity)
                    local speed=Vector3.new(velocity.X,0,velocity.Z).Magnitude
                    if speed>=5 and speed<=150 then
                        for _,a in ipairs(f.animations) do
                            if type(a)=="table" and animationId(a.Id) and finite(a.Time) and a.Time>=0 and finite(a.Speed)
                                and a.Speed>0.05 and finite(a.Weight) and a.Weight>0.15 then
                                local name=type(a.Name)=="string" and string.lower(a.Name) or ""
                                local named=runningName(name)
                                local excluded=name:find("idle",1,true) or name:find("jump",1,true) or name:find("fall",1,true)
                                    or name:find("climb",1,true) or name:find("swim",1,true) or name:find("land",1,true)
                                if not excluded and (named or (a.Looped and a.Priority=="Movement")) then
                                    local g=groups[a.Id]
                                    if not g then
                                        g={id=a.Id,named=named,speed=0,rate=0,weight=0,n=0,samples={},wraps={}}
                                        groups[a.Id]=g
                                    end
                                    g.named=g.named or named
                                    g.speed+=speed; g.rate+=a.Speed; g.weight+=a.Weight; g.n+=1
                                    local last=g.last
                                    if last and f.t-last.t>0 and f.t-last.t<=0.15 and a.Time<last.phase-0.04 then
                                        local length=last.phase+(f.t-last.t)*(last.rate+a.Speed)*0.5-a.Time
                                        if length>=0.12 and length<=4 then g.wraps[#g.wraps+1]=length end
                                    end
                                    g.last={phase=a.Time,t=f.t,rate=a.Speed}
                                    if #g.samples<1200 then g.samples[#g.samples+1]={phase=a.Time,pose=f.jointPose} end
                                end
                            end
                        end
                    end
                end
            end
            local candidates={}
            for _,g in pairs(groups) do
                g.speed=g.speed/g.n
                g.rate=g.rate/g.n
                g.rank=g.speed+(g.named and 12 or 0)+g.weight/g.n
                candidates[#candidates+1]=g
            end
            table.sort(candidates,function(a,b) return a.rank>b.rank end)
            local best=candidates[1]
            if best and #best.wraps>0 then
                table.sort(best.wraps)
                local length=best.wraps[math.ceil(#best.wraps/2)]
                local bins={}
                for _,sample in ipairs(best.samples) do
                    local phase=(sample.phase/length)%1
                    bins[math.floor(phase*32)]={phase=phase,pose=sample.pose}
                end
                local samples={}
                for _,sample in pairs(bins) do
                    local pose={}
                    for key,value in pairs(sample.pose) do pose[key]=cframe(value) end
                    samples[#samples+1]={phase=sample.phase,pose=pose}
                end
                table.sort(samples,function(a,b) return a.phase<b.phase end)
                local cycle={samples=samples,speed=best.speed,period=length/best.rate,rank=best.rank,source="recording"}
                if validCycle(cycle) then return cycle,candidates end
            end
            return nil,candidates
        end
        local function cyclePose(cycle,phase)
            local samples=cycle.samples
            phase=phase%1
            local a,b,at,bt
            for i=1,#samples do
                if samples[i].phase>=phase then
                    b=samples[i]; bt=b.phase
                    a=samples[i-1] or samples[#samples]
                    at=a.phase-(i==1 and 1 or 0)
                    break
                end
            end
            if not b then a=samples[#samples]; at=a.phase; b=samples[1]; bt=b.phase+1 end
            local alpha=math.clamp((phase-at)/math.max(bt-at,0.0001),0,1)
            return a.pose,b.pose,alpha
        end

        -- Nos originais, a movimentação física continua a cargo do Humanoid.
        -- O ciclo salvo serve apenas à aparência; nunca altera WalkSpeed ou a posição.
        function ui.prepareCourseRunVisual(r,char,run)
            local cycle=loadCycle(char)
            local live=liveCycle(char)
            if live and validCycle(live) and (not cycle or cycle.source~="live" or live.rank>(cycle.rank or 0)+1) then
                cycle=rememberCycle(char,live)
            end
            if not cycle then
                local recorded=recordingMotion(run)
                if recorded then cycle=rememberCycle(char,recorded) end
            end
            if not cycle or not validCycle(cycle) then return end
            local rootPart=char:FindFirstChild("HumanoidRootPart")
            if not rootPart then return end
            r.runVisual={cycle=cycle,joints=collectJoints(char),lastPosition=rootPart.Position,distance=0,base={}}
        end
        function ui.stopCourseRunVisual(r)
            local visual=r and r.runVisual
            if not visual then return end
            r.runVisual=nil
            for key,transform in pairs(visual.base) do
                local joint=visual.joints[key]
                if joint and joint.Parent then pcall(function() joint.Transform=transform end) end
            end
        end
        function ui.updateCourseRunVisual(r)
            local visual=r and r.runVisual
            if not visual or not validCharacter() or r.stage~="walk" or not r.courseApproach then return end
            local v=root.AssemblyLinearVelocity
            local speed=Vector3.new(v.X,0,v.Z).Magnitude
            local movement=root.Position-visual.lastPosition
            visual.lastPosition=root.Position
            visual.distance+=Vector3.new(movement.X,0,movement.Z).Magnitude
            local a,b,alpha=cyclePose(visual.cycle,visual.distance/math.max(0.1,visual.cycle.speed*visual.cycle.period))
            local weight=math.clamp(speed/math.max(1,hum.WalkSpeed*0.75),0,1)
            for key,joint in pairs(visual.joints) do
                if joint.Parent then
                    local pa,pb=a[key],b[key]
                    if pa or pb then
                        local base=joint.Transform
                        visual.base[key]=base
                        local pose=pa and pb and pa:Lerp(pb,alpha) or pa or pb
                        joint.Transform=base:Lerp(pose,weight)
                    end
                end
            end
        end

    end
    ui.surface(ui.settingsPage,0,0,464,264,nil,10,true)
    label("VÍNCULOS DE TAS",14,6,280,20,13,nil,ui.settingsPage)
    local linkedLabel=label("0/22 vinculados",298,6,152,20,10,muted,ui.settingsPage)
    linkedLabel.TextXAlignment=Enum.TextXAlignment.Right
    local settingsGrid=Instance.new("Frame",ui.settingsPage)
    settingsGrid.Position=UDim2.fromOffset(14,30)
    settingsGrid.Size=UDim2.fromOffset(436,220)
    settingsGrid.BackgroundTransparency=1
    local grid=ui.surface(settingsGrid,0,0,436,110,Color3.fromRGB(38,38,38),8,true)
    grid.Visible=false
    grid.ClipsDescendants=true
    grid.Size=UDim2.fromOffset(436,0)
    local variantConfigTitle=label("",10,3,280,18,10,muted,grid)
    local variantCountLabel=label("",290,3,136,18,10,muted,grid)
    variantCountLabel.TextXAlignment=Enum.TextXAlignment.Right
    local settingsGeneration=0
    -- [JM-DOC] Reorganiza as linhas da página de configurações.
    local function layoutSettings(instant)
        settingsGeneration=settingsGeneration+1
        local generation=settingsGeneration
        local desired=settingsCourse
        local function valid()
            return not closed and generation==settingsGeneration and grid.Parent~=nil
        end
        local function moveRows(course,duration)
            local expandedRow=course and math.floor((course-1)/2)
            for i=1,#courses do
                local row=math.floor((i-1)/2)
                local target=UDim2.fromOffset(((i-1)%2)*220,row*32+(expandedRow and row>expandedRow and 116 or 0))
                if instant then
                    settingsButtons[i].Position=target
                else
                    ui.tween(settingsButtons[i],duration,{Position=target},"settingsRowMotion"..i)
                end
            end
        end
        local function finish()
            if not valid() then return end
            settingsBusy=false
            if updateSlots then updateSlots() end
        end
        local function openDesired()
            if not valid() then return end
            displayedSettings=desired
            if not desired then
                grid.Visible=false
                finish()
                return
            end
            grid.Position=UDim2.fromOffset(0,math.floor((desired-1)/2)*32+31)
            grid.Size=UDim2.fromOffset(436,0)
            variantConfigTitle.Text="VARIANTES  •  "..string.upper(courses[desired])
            grid.Visible=true
            if updateSlots then updateSlots() end
            moveRows(desired,0.24)
            local tween=ui.tween(grid,0.24,{Size=UDim2.fromOffset(436,110)},"settingsVariantMotion")
            tween.Completed:Once(function(state)
                if state==Enum.PlaybackState.Completed then finish() end
            end)
        end
        if instant then
            moveRows(nil,0)
            displayedSettings=nil
            settingsBusy=false
            grid.Visible=false
            return
        end
        settingsBusy=true
        if updateSlots then updateSlots() end
        if grid.Visible then
            moveRows(nil,0.16)
            local tween=ui.tween(grid,0.16,{Size=UDim2.fromOffset(436,0)},"settingsVariantMotion")
            tween.Completed:Once(function(state)
                if state~=Enum.PlaybackState.Completed or not valid() then return end
                grid.Visible=false
                openDesired()
            end)
        else
            openDesired()
        end
    end
    local chooser=Instance.new("CanvasGroup",panel)
    chooser.Name="CourseDropdown"
    chooser.BackgroundColor3=Color3.fromRGB(25,25,27)
    chooser.BackgroundTransparency=0.04
    chooser.BorderSizePixel=0
    chooser.ZIndex=30
    chooser.ClipsDescendants=true
    chooser.Visible=false
    chooser.GroupTransparency=1
    Instance.new("UICorner",chooser).CornerRadius=UDim.new(0,8)
    local dropdownStroke=Instance.new("UIStroke",chooser)
    dropdownStroke.Color=Color3.fromRGB(83,83,88)
    dropdownStroke.Transparency=0.35
    local list=Instance.new("ScrollingFrame",chooser)
    list.Position=UDim2.fromOffset(5,5)
    list.Size=UDim2.fromOffset(206,112)
    list.BackgroundTransparency=1
    list.BorderSizePixel=0
    list.ScrollBarThickness=3
    list.CanvasSize=UDim2.fromOffset(0,0)
    list.AutomaticCanvasSize=Enum.AutomaticSize.Y
    list.ScrollingDirection=Enum.ScrollingDirection.Y
    list.ZIndex=31
    local order=Instance.new("UIListLayout",list)
    order.Padding=UDim.new(0,3)
    order.SortOrder=Enum.SortOrder.LayoutOrder
    local arrows={}
    local dropdownGeneration=0
    local dropdownTween
    -- [JM-DOC] Persiste a tabela de vínculos entre percursos e gravações.
    local function saveSlots()
        local ok=pcall(function()
            ensureStore()
            local raw=HttpService:JSONEncode({placeId=game.PlaceId,slots=slots,defaultsRevision=game.PlaceId==73283852203739 and 2 or nil})
            writefile(configPath,raw)
            assert(readfile(configPath)==raw)
        end)
        return ok
    end
    do
        local defaultIds={"14D78885-B3AC-4796-A38D-76A926F6440A","530A242E-C483-4BF2-8CE4-B35E3319CB7C","B172124D-ACEC-45F8-A922-78756BD03635","E45D9FA6-0A19-4543-89A2-B28568E51544","65F39A2F-884D-49A6-980A-FF417B33F142","089010FD-3FB9-440A-ABE7-594162938ED6","F4567267-D554-4AFF-97EC-B4E17C2EC6F0","B803E99D-975B-4BD5-93B0-921849910890","BB9BAA75-B828-47FE-A0B0-5E32E505CB8B","8C471705-25EA-4E58-A173-0D9BC9BC61D3","2545E069-9272-401F-B646-80655B271EF4","25442033-AC33-4B59-A965-E0682B64A9E0","6842A0FA-28FA-4A74-9D29-6A9CA53164F5","866423CA-2776-4CDC-B5CB-FD5F10A25D6D","51E50883-2FFD-481F-B80F-B005B2047890","7A26507E-8B38-4825-A264-CFFF998E69D2","57718DAC-1442-485E-BAA5-4E9D54A784AC","4E03AB6F-669B-45AC-AE8D-C994BD020B92","","0705E1C3-7C80-43E8-A265-730BF10B85CA","E2E44456-DB6C-4BB1-A4E3-56AA3AD3AA77","","98B69249-5F41-4ED2-9F92-00D88BFC8755","19510639-5B57-491B-95BC-1902661B1DDC"}
        local defaultPlace=game.PlaceId==73283852203739
        -- [JM-DOC] Aplica a configuração de vínculos armazenada.
        local function applyConfig(raw)
            local ok,data=pcall(function() return HttpService:JSONDecode(raw) end)
            if not ok or type(data)~="table" or data.placeId~=game.PlaceId or type(data.slots)~="table" then return false end
            local migrate=defaultPlace and data.defaultsRevision~=2
            for i=1,#names do
                if courseOf[i]>4 and variantOf[i]==2 then continue end
                local id=data.slots[i]
                if migrate and ((i==5 and id=="E2E44456-DB6C-4BB1-A4E3-56AA3AD3AA77") or (i==6 and id=="19510639-5B57-491B-95BC-1902661B1DDC")) then
                    id=defaultIds[i]
                end
                if validId(id) then slots[i]=id
                elseif id=="" and not migrate then slots[i]="" end
            end
            return true,migrate
        end
        local function fileExists(path)
            if type(isfile)=="function" then
                local ok,exists=pcall(isfile,path)
                if ok then return exists end
            end
            return pcall(readfile,path)
        end
        local ok,problem=pcall(function()
            ensureStore()
            if defaultPlace then
                for i,id in ipairs(defaultIds) do slots[i]=id end
            end
            local hasConfig=fileExists(configPath)
            local loaded,migrate=false,false
            if hasConfig then
                local readOk,raw=pcall(readfile,configPath)
                if readOk then loaded,migrate=applyConfig(raw) end
            elseif fileExists(legacyConfigPath) then
                local readOk,raw=pcall(readfile,legacyConfigPath)
                if readOk then loaded,migrate=applyConfig(raw) end
            end
            if defaultPlace and (not hasConfig or not loaded or migrate) then saveSlots() end
            if defaultPlace then
                local wanted={}
                for _,id in ipairs(slots) do wanted[id]=true end
                local base="https://raw.githubusercontent.com/vythzo/things/main/eb/defaults/73283852203739/v2/"
                for _,id in ipairs(defaultIds) do
                    if not validId(id) then continue end
                    local path=savePath(id)
                    if wanted[id] and not fileExists(path) then
                        local imported,err=pcall(function()
                            local raw=game:HttpGet(base..id..".json")
                            local data=HttpService:JSONDecode(raw)
                            assert(validateRun(data,id) and data.placeId==game.PlaceId,"Gravacao padrao invalida")
                            if not fileExists(path) then
                                writefile(path,raw)
                                assert(readfile(path)==raw,"Falha ao verificar gravacao padrao")
                            end
                        end)
                        if not imported then warn("[Jamerson] Falha ao importar TAS padrao "..id..": "..tostring(err)) end
                    end
                end
            end
        end)
        if not ok then warn("[Jamerson] Falha ao carregar vinculos: "..tostring(problem)) end
    end
    updateSlots=function()
        local linked=0
        for i=1,#names do
            if courseOf[i]>4 and variantOf[i]==2 then continue end
            local entry=byId[slots[i]]
            local view=slotViews[i]
            if entry then linked=linked+1 end
            view.record.Text=entry and entry.name or (slots[i]~="" and "Gravação indisponível" or "")
            view.record.TextColor3=entry and Color3.fromRGB(190,190,190) or muted
            view.record.Visible=courseOf[i]==displayedSettings and slots[i]~=""
            slotButtons[i].BackgroundColor3=Color3.fromRGB(48,48,48)
            slotButtons[i].BackgroundTransparency=0.24
            slotButtons[i].TextColor3=entry and Color3.fromRGB(238,238,240) or Color3.fromRGB(136,136,144)
            local title=variants[variantOf[i]]
            runButtons[i].Text=activeSlot==i and (mode=="align" or mode=="replay") and "Parar "..title or selectionRequest and selectionRequest.slot==i and "Carregando..." or selectedSlot==i and "Cancelar "..title or title
            runButtons[i].TextColor3=entry and Color3.fromRGB(238,238,240) or Color3.fromRGB(136,136,144)
            runButtons[i].Visible=courseOf[i]==displayedCourse
            runButtons[i].Active=not courseLayoutBusy and courseOf[i]==displayedCourse
            slotButtons[i].Visible=courseOf[i]==displayedSettings
            slotButtons[i].Active=not settingsBusy and courseOf[i]==displayedSettings
        end
        for course=1,#courses do
            local count=0
            for v=1,#variants do
                if (course<=4 or v~=2) and byId[slots[slotIndex(course,v)]] then count=count+1 end
            end
            local current=(activeSlot and courseOf[activeSlot]==course) or (selectedSlot and courseOf[selectedSlot]==course)
            courseButtons[course].Text=courses[course]..(current and " •" or "")
            local arrow=courseArrows[course]
            local rotation=expandedCourse==course and 180 or 0
            if arrow:GetAttribute("TargetRotation")~=rotation then
                arrow:SetAttribute("TargetRotation",rotation)
                ui.tween(arrow,0.18,{Rotation=rotation},"courseExpandArrow"..course)
            end
            local highlighted=expandedCourse==course
            if courseButtons[course]:GetAttribute("ExpandedVisual")~=highlighted then
                courseButtons[course]:SetAttribute("ExpandedVisual",highlighted)
                ui.tween(courseButtons[course],0.18,{BackgroundColor3=highlighted and Color3.fromRGB(66,66,70) or Color3.fromRGB(48,48,48)},"courseHighlight"..course)
            end
            settingsButtons[course].Text=courses[course]
            local settingHighlighted=settingsCourse==course
            local settingArrow=settingsArrows[course]
            local settingRotation=settingHighlighted and 180 or 0
            if settingArrow:GetAttribute("TargetRotation")~=settingRotation then
                settingArrow:SetAttribute("TargetRotation",settingRotation)
                ui.tween(settingArrow,0.18,{Rotation=settingRotation},"settingsExpandArrow"..course)
            end
            if settingsButtons[course]:GetAttribute("ExpandedVisual")~=settingHighlighted then
                settingsButtons[course]:SetAttribute("ExpandedVisual",settingHighlighted)
                ui.tween(settingsButtons[course],0.18,{BackgroundColor3=settingHighlighted and Color3.fromRGB(66,66,70) or Color3.fromRGB(48,48,48)},"settingsHighlight"..course)
            end
            if displayedSettings==course then variantCountLabel.Text=tostring(count).."/"..(course<=4 and "4" or "3").." vinculados" end
        end
        linkedLabel.Text=tostring(linked).."/22 vinculados"
    end
    -- [JM-DOC] Limpa as linhas da lista de seleção.
    local function clearRows()
        for _,c in ipairs(chooseConnections) do c:Disconnect() end
        table.clear(chooseConnections)
        for _,obj in ipairs(list:GetChildren()) do if obj~=order then obj:Destroy() end end
    end
    -- [JM-DOC] Fecha a lista de escolha de gravação.
    local function closeChooser(instant)
        local previous=selecting
        selecting=nil
        dropdownGeneration=dropdownGeneration+1
        local generation=dropdownGeneration
        if dropdownTween then dropdownTween:Cancel(); dropdownTween=nil end
        if previous and arrows[previous] then
            ui.tween(arrows[previous],0.16,{Rotation=0},"courseArrow"..previous)
        end
        for _,c in ipairs(chooseConnections) do c:Disconnect() end
        table.clear(chooseConnections)
        if instant or not chooser.Visible then
            chooser.Visible=false
            chooser.GroupTransparency=1
            clearRows()
            return
        end
        dropdownTween=ui.tweenService:Create(chooser,TweenInfo.new(ui.motion(0.16),Enum.EasingStyle.Quad,Enum.EasingDirection.InOut),{Size=UDim2.fromOffset(216,0),GroupTransparency=1})
        dropdownTween.Completed:Once(function(state)
            if not closed and generation==dropdownGeneration and state==Enum.PlaybackState.Completed then
                chooser.Visible=false
                clearRows()
            end
        end)
        dropdownTween:Play()
    end
    ui.closeCourseDropdown=function() closeChooser(true) end
    -- [JM-DOC] Atualiza o vínculo do item selecionado.
    local function setSlot(id)
        if not selecting then return end
        local i=selecting
        -- Se a variante já estava selecionada, troque a gravação sem
        -- perder a seleção manual nem depender do próximo ciclo automático.
        local current=selectionRequest and selectionRequest.slot or selectedSlot
        local relink=current==i and slots[i]~=id
        local automatic=ui.courseSelectedAutomatically
        if selectionRequest then automatic=selectionRequest.automatic end
        if relink then clearSelection(true) end
        slots[i]=id
        local saved=saveSlots()
        closeChooser(false)
        updateSlots()
        configMessage.Text=saved and "Vínculo salvo." or "Configurado nesta sessão | Falha ao salvar."
        if saved then task.delay(2.5,function() if configMessage.Parent and configMessage.Text=="Vínculo salvo." then configMessage.Text="" end end) end
        if not relink or id=="" or not byId[id] or slots[i]~=id or activeSlot
            or selectedSlot or selectionRequest or ui.courseRestartBlocked or not ui.canSelectCourse(automatic) then return end
        if automatic and (not ui.autoSelectionEnabled or variantOf[i]~=ui.preferences.autoSelectionVariant
            or not autoCourseInRange(id,AUTO_SELECT_RADIUS)) then return end
        requestCourse(i,id,automatic,nil,true)
    end
    -- [JM-DOC] Preenche a lista de gravações disponíveis para escolha.
    local function showChoices(i,refresh)
        if selecting==i and not refresh then closeChooser(false); return end
        closeChooser(true)
        selecting=i
        dropdownGeneration=dropdownGeneration+1
        list.CanvasPosition=Vector2.zero
        local function option(text,id,n,selected)
            local row=Instance.new("TextButton",list)
            row.Size=UDim2.new(1,-4,0,26)
            row.LayoutOrder=n
            row.Text=text
            row.TextXAlignment=Enum.TextXAlignment.Left
            row.TextSize=11
            row.Font=Enum.Font.GothamMedium
            row.TextTruncate=Enum.TextTruncate.AtEnd
            row.TextColor3=selected and Color3.fromRGB(246,246,248) or Color3.fromRGB(191,191,198)
            row.BackgroundColor3=selected and Color3.fromRGB(62,62,65) or Color3.fromRGB(36,36,38)
            row.BorderSizePixel=0
            row.Modal=false
            row.ZIndex=32
            Instance.new("UICorner",row).CornerRadius=UDim.new(0,5)
            local padding=Instance.new("UIPadding",row)
            padding.PaddingLeft=UDim.new(0,7)
            table.insert(chooseConnections,row.Activated:Connect(function()
                if selecting==i then setSlot(id) end
            end))
        end
        local rows=0
        if #entries==0 then
            local empty=label(available and "Nenhum TAS salvo." or "Armazenamento indisponível.",0,0,200,26,11,muted,list)
            empty.LayoutOrder=1
            empty.ZIndex=32
            rows=1
        end
        for n,item in ipairs(entries) do
            local selected=slots[i]==item.id
            option((selected and "✓  " or "")..item.name,item.id,n,selected)
            rows=rows+1
        end
        if slots[i]~="" then
            option("Desvincular","",rows+1,false)
            rows=rows+1
        end
        local height=math.min(126,math.max(36,rows*29+7))
        local factor=math.max(ui.scale.Scale,0.01)
        local b=slotButtons[i]
        local pos=(b.AbsolutePosition-panel.AbsolutePosition)/factor
        local x=math.clamp(pos.X,4,ui.full.X-220)
        local y=pos.Y
        chooser.AnchorPoint=Vector2.new(0,1)
        chooser.Position=UDim2.fromOffset(x,y-4)
        chooser.Size=UDim2.fromOffset(216,0)
        list.Size=UDim2.fromOffset(206,height-10)
        chooser.GroupTransparency=1
        chooser.Visible=true
        ui.tween(arrows[i],0.19,{Rotation=180},"courseArrow"..i)
        dropdownTween=ui.tweenService:Create(chooser,TweenInfo.new(ui.motion(0.23),Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(216,height),GroupTransparency=0})
        dropdownTween:Play()
    end
    for course=1,#courses do
        settingsButtons[course]=button(courses[course],((course-1)%2)*220,math.floor((course-1)/2)*32,216,27,function()
            closeChooser(true)
            if settingsCourse==course then settingsCourse=nil else settingsCourse=course end
            layoutSettings()
        end,false,settingsGrid)
        settingsButtons[course].Font=Enum.Font.GothamBold
        local arrow=Instance.new("Frame",settingsButtons[course])
        arrow.Name="ExpandIcon"
        arrow.AnchorPoint=Vector2.new(0.5,0.5)
        arrow.Position=UDim2.new(1,-16,0.5,0)
        arrow.Size=UDim2.fromOffset(16,16)
        arrow.BackgroundTransparency=1
        arrow.ZIndex=settingsButtons[course].ZIndex+1
        for j=1,2 do
            local line=Instance.new("Frame",arrow)
            line.AnchorPoint=Vector2.new(0.5,0.5)
            line.Position=UDim2.fromOffset(j==1 and 5.5 or 10.5,8)
            line.Size=UDim2.fromOffset(8,3)
            line.BackgroundColor3=Color3.fromRGB(156,156,163)
            line.BorderSizePixel=0
            line.Rotation=j==1 and 45 or -45
            line.ZIndex=arrow.ZIndex+1
            Instance.new("UICorner",line).CornerRadius=UDim.new(0.5,0)
        end
        settingsArrows[course]=arrow
    end
    for i=1,#names do
        if courseOf[i]>4 and variantOf[i]==2 then continue end
        local v=variantOf[i]
        local x=10+(((courseOf[i]>4 and v>2 and v-1 or v)-1)%2)*210
        local y=23+math.floor(((courseOf[i]>4 and v>2 and v-1 or v)-1)/2)*42
        slotButtons[i]=button(variants[v],x,y,206,27,function() if not settingsBusy then showChoices(i) end end,false,grid)
        local card=slotButtons[i]
        card.BackgroundColor3=Color3.fromRGB(48,48,48)
        card.BackgroundTransparency=0.24
        card.Font=Enum.Font.GothamBold
        card.TextColor3=muted
        card.ClipsDescendants=true
        local record=label("",x+4,y+27,198,12,9,muted,grid)
        record.Visible=false
        record.TextXAlignment=Enum.TextXAlignment.Center
        record.Active=false
        slotViews[i]={record=record}
        local arrow=Instance.new("Frame",slotButtons[i])
        arrow.AnchorPoint=Vector2.new(0.5,0.5)
        arrow.Position=UDim2.new(1,-15,0.5,0)
        arrow.Size=UDim2.fromOffset(12,12)
        arrow.BackgroundTransparency=1
        arrow.ZIndex=4
        local function stroke(x,angle)
            local line=Instance.new("Frame",arrow)
            line.AnchorPoint=Vector2.new(0.5,0.5)
            line.Position=UDim2.fromOffset(x,6)
            line.Size=UDim2.fromOffset(6,1.5)
            line.BackgroundColor3=Color3.fromRGB(156,156,163)
            line.BorderSizePixel=0
            line.Rotation=angle
            line.ZIndex=5
        end
        stroke(4,45)
        stroke(8,-45)
        arrows[i]=arrow
    end
    connect(game:GetService("UserInputService").InputBegan,function(input)
        if not selecting or not chooser.Visible then return end
        if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
        local point=Vector2.new(input.Position.X,input.Position.Y)
        local function contains(obj)
            local pos,size=obj.AbsolutePosition,obj.AbsoluteSize
            return point.X>=pos.X and point.X<=pos.X+size.X and point.Y>=pos.Y and point.Y<=pos.Y+size.Y
        end
        if contains(chooser) or contains(slotButtons[selecting]) then return end
        closeChooser(false)
    end)
    ui.slotLibrary=function(newEntries,ok)
        entries=newEntries
        available=ok
        byId={}
        for _,item in ipairs(entries) do byId[item.id]=item end
        updateSlots()
        if selecting then showChoices(selecting,true) end
    end
    ui.setupAutoTimer(page,function(timerSeconds,attempt)
        if ui.courseRestartBlocked then return false,"Selecione manualmente" end
        if ui.courseRestrained() then return false,"Algemado" end
        if activeSlot or mode~="idle" or exporting then return false,"Ocupado" end
        -- A mensagem pode chegar antes do próximo ciclo de seleção por proximidade.
        if attempt.message and not attempt.slot and not attempt.variant and not selectionRequest
            and ui.autoSelectionEnabled and ui.checkAutoSelection and (not selectedSlot
                or ui.courseSelectedAutomatically and variantOf[selectedSlot]~=ui.preferences.autoSelectionVariant) then
            ui.checkAutoSelection(true)
        end
        -- Não transfira uma tentativa pendente para outro percurso.
        local slot=selectionRequest and selectionRequest.slot or selectedSlot
        local id=selectionRequest and selectionRequest.id or selectedId
        if attempt.slot and (slot~=attempt.slot or id~=attempt.id) then return false,"Seleção alterada" end
        local automatic=ui.courseSelectedAutomatically
        if selectionRequest then automatic=selectionRequest.automatic end
        if attempt.variant and (not ui.autoSelectionEnabled or attempt.variant~=ui.preferences.autoSelectionVariant
            or slot and not automatic) then return false,"Seleção alterada" end
        if not slot or automatic and variantOf[slot]~=ui.preferences.autoSelectionVariant then
            if not ui.autoSelectionEnabled or attempt.slot then return false,"Sem seleção" end
            attempt.variant=ui.preferences.autoSelectionVariant
            return false,"Sem seleção",true
        end
        attempt.slot,attempt.id=slot,id
        if selectionBusy or selectionRequest then return false,"Carregando percurso",true end
        if not selectedId or selectedId~=activeSaveId or slots[selectedSlot]~=selectedId or #frames<2 then
            return false,"Gravação indisponível"
        end
        -- Só o Contador compara o tempo do percurso com a duração da contagem.
        if not attempt.message and frames[#frames].t>=timerSeconds+2 then
            return false,"Tempo insuficiente"
        end
        syncSelectedCourse()
        if actionState~="ready" then return false,"Fora do início",actionState=="waiting" end
        activateCourse(true,attempt.message)
        if activeSlot then return true end
        return false,"Falha ao iniciar"
    end)
    ui.setupAutoSelection(page,function(wantedVariant)
        if ui.courseRestartBlocked or selectionBusy or selectionRequest or activeSlot or ui.tasResume or ui.courseRestrained() then return nil,nil,false end
        local char=player.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health<=0 or root.Anchored then return nil,nil,false end
        local bestSlot,bestId
        local bestDistance=math.huge
        for i=1,#names do
            if variantOf[i]~=wantedVariant or courseOf[i]>4 and variantOf[i]==2 then continue end
            local id=slots[i]
            local entry=byId[id]
            if entry and entry.startPosition then
                local distance=(root.Position-entry.startPosition).Magnitude
                if distance<=AUTO_SELECT_RADIUS and distance<bestDistance then
                    bestSlot,bestId,bestDistance=i,id,distance
                end
            end
        end
        if bestSlot and selectedSlot and variantOf[selectedSlot]==wantedVariant and selectedId==slots[selectedSlot] then
            local entry=byId[selectedId]
            if entry and entry.startPosition then
                local distance=(root.Position-entry.startPosition).Magnitude
                if distance<=AUTO_SELECT_RADIUS and distance<=bestDistance+1 then
                    return selectedSlot,selectedId,true
                end
            end
        end
        return bestSlot,bestId,true
    end,function(slot,id)
        if selectedSlot==slot and selectedId==id then return end
        if selectionBusy or mode~="idle" or exporting or slots[slot]~=id or not byId[id] then return end
        requestCourse(slot,id,true)
    end,function(slot,id)
        return selectedSlot==slot and selectedId==id
    end,function()
        -- Desligar o modo elimina a prévia automática, sem parar um percurso
        -- em execução nem apagar uma seleção feita manualmente.
        if not activeSlot and (ui.courseSelectedAutomatically or (selectionRequest and selectionRequest.automatic)) then
            clearSelection(true)
            message.Text="Auto Seleção desativada."
            updateSlots()
        end
    end)
    local nextRefresh=0
    connect(RunService.Heartbeat,function()
        if os.clock()<nextRefresh then return end
        nextRefresh=os.clock()+(selectedSlot and 0.033 or 0.12)
        if selectionBusy then return end
        if activeSlot then
            message.Text=status.Text
            if mode~="align" and mode~="replay" then
                local previousSlot=activeSlot
                activeSlot=nil
                clearSelection(true)
                ui.restoreStoppedCourseSelection(previousSlot)
                local trial=trials[#trials]
                if trial and trial.completed==false then
                    local reason=trial.reason or status.Text
                    warn("[Jamerson Parkour] "..tostring(reason))
                    showFeedback(reason)
                end
                updateSlots()
            else
                setAction("running")
            end
        elseif selectedSlot then
            if mode~="idle" or activeSaveId~=selectedId or slots[selectedSlot]~=selectedId or not byId[selectedId] then
                clearSelection(true)
                updateSlots()
            elseif not exporting then
                syncSelectedCourse()
            else
                setAction("hidden")
            end
        else
            setAction("hidden")
        end
    end)
    connect(gui.Destroying,function()
        for _,c in ipairs(chooseConnections) do c:Disconnect() end
    end)
    layoutCourses(true)
    layoutSettings(true)
    updateSlots()
end
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-32] TAS: ORIENTAÇÃO
-- [JM-DOC] Painel flutuante e estado dos controles de orientação.
-- [JM-DOC] =============================================================
do
    local dock=Instance.new("Frame",gui)
    dock.Name="TASOrientationControls"
    dock.AnchorPoint=Vector2.new(0,0)
    dock.Position=UDim2.new(0,-320,0,86)
    dock.Size=UDim2.fromOffset(306,151)
    dock.BackgroundColor3=Color3.fromRGB(20,20,23)
    dock.BackgroundTransparency=0.06
    dock.BorderSizePixel=0
    dock.ClipsDescendants=true
    dock.Visible=false
    dock.ZIndex=52
    Instance.new("UICorner",dock).CornerRadius=UDim.new(0,13)
    local outline=Instance.new("UIStroke",dock)
    outline.Color=Color3.fromRGB(88,88,96)
    outline.Transparency=0.25
    outline.Thickness=1.2
    local scale=Instance.new("UIScale",dock)
    scale.Scale=ui.scale.Scale
    connect(ui.scale:GetPropertyChangedSignal("Scale"),function() scale.Scale=ui.scale.Scale end)
    local heading=label("TAS AVANÇADO  /  ORIENTAÇÃO",14,8,240,17,10,Color3.fromRGB(179,179,188),dock)
    heading.Font=Enum.Font.GothamBold
    local current=label("Desativado",14,31,278,24,16,nil,dock)
    current.Font=Enum.Font.GothamBold
    local hint=label("Escolha a orientação para travar.",14,115,278,23,10,Color3.fromRGB(185,185,194),dock)
    local selected=nil
    local baseYaw=nil
    local targetYaw=nil
    local adjustment={offset=0,referenceYaw=nil,writing=false,eventBudget=2,guards={},diagnostic={},nextSample=0,samples=0,saved=false}
    local input=game:GetService("UserInputService")
    local boundHumanoid=nil
    local oldAutoRotate=nil
    local oldRoot=nil
    local simConnection=nil
    local heartbeatConnection=nil
    local renderBound=false
    local renderId="JamersonOrientation_"..HttpService:GenerateGUID(false)
    local open=false
    local generation=0
    local controls={}
    -- [JM-DOC] Obtém as referências do personagem para o painel de orientação.
    local function getCharacter()
        local char=player.Character
        local h=char and char:FindFirstChildOfClass("Humanoid")
        local r=char and char:FindFirstChild("HumanoidRootPart")
        if not h or not r or not r:IsA("BasePart") or h.Health<=0 then return nil,nil end
        return r,h
    end
    -- [JM-DOC] Libera o estado associado ao personagem.
    local function releaseCharacter()
        for _,connection in ipairs(adjustment.guards) do connection:Disconnect() end
        table.clear(adjustment.guards)
        if boundHumanoid and boundHumanoid.Parent and oldAutoRotate~=nil then
            pcall(function() if boundHumanoid.AutoRotate==false then boundHumanoid.AutoRotate=oldAutoRotate end end)
        end
        boundHumanoid=nil
        oldAutoRotate=nil
        oldRoot=nil
    end
    -- [JM-DOC] Sincroniza os controles do painel.
    local function sync()
        for key,b in pairs(controls) do
            local active=selected==key
            b.BackgroundColor3=active and Color3.fromRGB(235,235,239) or Color3.fromRGB(48,48,48)
            b.TextColor3=active and Color3.fromRGB(19,19,21) or Color3.fromRGB(237,237,240)
        end
        current.Text=selected=="side" and "De lado" or selected=="back" and "De costas" or "Desativado"
        hint.Text=selected and "ShiftLock • rotação livre em 360°." or "Escolha a orientação para travar."
    end
    local function enforce(stage)
        if closed or not selected or adjustment.writing or ui.tasResume or ui.manualAdvancedReplay then return end
        local r,h=getCharacter()
        if not r then
            releaseCharacter()
            return
        end
        if h~=boundHumanoid or r~=oldRoot then
            releaseCharacter()
            boundHumanoid=h
            oldRoot=r
            oldAutoRotate=h.AutoRotate
            local function changed()
                if not selected or adjustment.writing or oldRoot~=r or adjustment.eventBudget<=0 then return end
                adjustment.eventBudget-=1
                enforce("property")
            end
            adjustment.guards[#adjustment.guards+1]=r:GetPropertyChangedSignal("CFrame"):Connect(changed)
            adjustment.guards[#adjustment.guards+1]=h:GetPropertyChangedSignal("AutoRotate"):Connect(changed)
        end
        if targetYaw==nil then return end
        local desired=CFrame.Angles(0,targetYaw+adjustment.offset,0)
        local actual=r.CFrame
        local wrong=actual.LookVector:Dot(desired.LookVector)<0.999999 or actual.UpVector:Dot(Vector3.yAxis)<0.999999
        if stage and input.MouseBehavior==Enum.MouseBehavior.LockCenter and not adjustment.saved then
            local d=adjustment.diagnostic[stage] or {checks=0,corrections=0,maxError=0}
            adjustment.diagnostic[stage]=d
            d.checks+=1
            if wrong then d.corrections+=1 end
            local _,errorAngle=desired:ToObjectSpace(actual.Rotation):ToAxisAngle()
            d.maxError=math.max(d.maxError,math.deg(math.abs(errorAngle)))
        end
        adjustment.writing=true
        if h.AutoRotate then h.AutoRotate=false end
        if wrong then
            local velocity=r.AssemblyLinearVelocity
            r.CFrame=CFrame.new(actual.Position)*desired
            if not r.Anchored then r.AssemblyLinearVelocity=velocity end
        end
        if not r.Anchored then
            local angular=r.AssemblyAngularVelocity
            if math.abs(angular.Y)>0.01 then r.AssemblyAngularVelocity=Vector3.new(angular.X,0,angular.Z) end
        end
        adjustment.writing=false
    end
    local function cameraYaw()
        local camera=workspace.CurrentCamera
        if not camera then return nil end
        local look=camera.CFrame.LookVector
        if look.X*look.X+look.Z*look.Z<=0.00001 then return nil end
        return math.atan2(-look.X,-look.Z)
    end
    function ui.resumeOrientation(pose)
        if not selected then return end
        local look=pose.LookVector
        targetYaw=math.atan2(-look.X,-look.Z)
        baseYaw=targetYaw-(selected=="side" and math.pi/2 or math.pi)
        adjustment.referenceYaw=cameraYaw()
        adjustment.offset=0
    end
    local function updateOrientation()
        if closed or not selected or ui.tasResume or ui.manualAdvancedReplay then return end
        if input.MouseBehavior==Enum.MouseBehavior.LockCenter then
            local yaw=cameraYaw()
            if yaw and adjustment.referenceYaw then
                local delta=yaw-adjustment.referenceYaw
                adjustment.offset=math.atan2(math.sin(delta),math.cos(delta))
            end
        end
        enforce("render")
        if input.MouseBehavior==Enum.MouseBehavior.LockCenter and not adjustment.saved and os.clock()>=adjustment.nextSample then
            adjustment.nextSample=os.clock()+0.25
            adjustment.samples+=1
            if adjustment.samples>=16 then
                adjustment.saved=true
                if type(writefile)=="function" then
                    pcall(function()
                        local r,h=getCharacter()
                        local torso=r and (r.Parent:FindFirstChild("LowerTorso") or r.Parent:FindFirstChild("Torso"))
                        local torsoYaw=nil
                        if torso and torso:IsA("BasePart") then
                            local look=torso.CFrame.LookVector
                            torsoYaw=math.deg(math.atan2(-look.X,-look.Z))
                        end
                        local actualYaw=nil
                        if r then
                            local look=r.CFrame.LookVector
                            actualYaw=math.deg(math.atan2(-look.X,-look.Z))
                        end
                        writefile("Jamerson_Orientation_Diagnostic.json",HttpService:JSONEncode({version=123,placeId=game.PlaceId,mode=selected,center=math.deg(targetYaw),offset=math.deg(adjustment.offset),rootYaw=actualYaw,torsoYaw=torsoYaw,autoRotate=h and h.AutoRotate,stages=adjustment.diagnostic}))
                    end)
                end
            end
        end
    end
    local function deactivate()
        selected=nil
        baseYaw=nil
        targetYaw=nil
        adjustment.offset=0
        adjustment.referenceYaw=nil
        adjustment.writing=false
        if renderBound then RunService:UnbindFromRenderStep(renderId); renderBound=false end
        if simConnection then simConnection:Disconnect(); simConnection=nil end
        if heartbeatConnection then heartbeatConnection:Disconnect(); heartbeatConnection=nil end
        releaseCharacter()
        sync()
    end
    local function activate(key)
        if selected==key then deactivate(); return end
        local r=getCharacter()
        if not r then hint.Text="Aguarde o personagem aparecer."; return end
        if not selected then
            local look=r.CFrame.LookVector
            baseYaw=cameraYaw() or math.atan2(-look.X,-look.Z)
            adjustment.referenceYaw=baseYaw
        end
        selected=key
        targetYaw=baseYaw+(key=="side" and math.pi/2 or math.pi)
        adjustment.offset=0
        adjustment.eventBudget=2
        adjustment.diagnostic={}
        adjustment.samples=0
        adjustment.nextSample=0
        adjustment.saved=false
        if not renderBound then
            RunService:BindToRenderStep(renderId,Enum.RenderPriority.Last.Value+100,updateOrientation)
            renderBound=true
            simConnection=RunService.PreSimulation:Connect(function()
                adjustment.eventBudget=2
                enforce("preSimulation")
            end)
            heartbeatConnection=RunService.PostSimulation:Connect(function() enforce("postSimulation") end)
        end
        enforce("activation")
        sync()
    end
    controls.side=button("De lado",14,64,136,31,function() activate("side") end,false,dock)
    controls.back=button("De costas",156,64,136,31,function() activate("back") end,false,dock)
    button("Desativar",14,98,278,21,deactivate,false,dock)
    -- [JM-DOC] Fecha o painel de orientação.
    local function closeDock()
        deactivate()
        generation+=1
        local token=generation
        open=false
        if not dock.Visible then return end
        if ui.orientationDockDrag then ui.orientationDockDrag.stop() end
        local t=ui.tween(dock,0.20,{Position=UDim2.new(0,-320,dock.Position.Y.Scale,dock.Position.Y.Offset)},"orientationDockSlide")
        t.Completed:Once(function(state)
            if token==generation and state==Enum.PlaybackState.Completed then dock.Visible=false end
        end)
    end
    local closeButton=button("×",273,7,22,20,closeDock,false,dock)
    closeButton.TextSize=16
    for _,obj in ipairs(dock:GetDescendants()) do
        if obj:IsA("GuiObject") then obj.ZIndex=53 end
    end
    closeButton.ZIndex=54
    do
        local handle=Instance.new("Frame",dock)
        handle.Name="WindowDragHandle"
        handle.Position=UDim2.fromOffset(8,3)
        handle.Size=UDim2.fromOffset(254,25)
        handle.BackgroundTransparency=1
        handle.BorderSizePixel=0
        handle.ZIndex=54
        ui.orientationDockDrag=ui.makeWindowDraggable(dock,handle,"orientationDockSlide",function() return open end,function(position)
            ui.orientationDockPosition=position
        end)
    end
    ui.orientationDock={}
    -- [JM-DOC] Abre o painel de orientação.
    function ui.orientationDock.open()
        if closed then return end
        generation+=1
        open=true
        if not dock.Visible then dock.Position=UDim2.new(0,-320,0,86) end
        dock.Visible=true
        ui.orientationDockPosition=ui.orientationDockDrag.clamp(ui.orientationDockPosition or UDim2.new(0,14,0,86))
        ui.tween(dock,0.29,{Position=ui.orientationDockPosition},"orientationDockSlide")
        ui.minimize()
    end
    -- [JM-DOC] Fecha o painel de orientação pela interface pública.
    function ui.orientationDock.close()
        if open or selected then closeDock() else deactivate() end
    end
    connect(gui.Destroying,function()
        deactivate()
    end)
    sync()
end
ui.loading.stage()
refreshLibrary()
-- [JM-DOC] =============================================================
-- [JM-DOC] Outros: configura a aparência do título e envia o comando pelo chat.
function ui.mountTitle()
    local page=ui.othersPage
    local row=ui.surface(ui.othersList,237,188,227,44,nil,10,true)
    row.Name="TitleRow"
    label("Título",14,7,123,29,13,nil,row).Font=Enum.Font.GothamBold
    local card=ui.surface(page,0,0,464,286,nil,10,true)
    card.Name="TitlePanel"
    card.Visible=false
    local pref=ui.preferences
    local roles={"XERIFE","XERIFA","XERIFINHA","SUB-XERIFINHA","SUB-XERIFE"}
    local targets={"me","others","all","Jogador específico"}
    local palette={
        {"Padrão","",241,241,244},{"Vermelho","r",231,68,70},{"Laranja","o",246,146,55},
        {"Amarelo","y",248,217,71},{"Verde","g",87,215,83},{"Verde escuro","dg",32,121,64},
        {"Azul","b",60,163,247},{"Azul escuro","db",48,74,193},{"Roxo","p",158,88,218},
        {"Rosa","pk",235,116,187},{"Preto","bk",19,19,22}
    }
    local codes={}
    for _,color in ipairs(palette) do codes[color[1]]=color[2] end
    if codes[pref.tafColor]==nil then ui.savePreference("tafColor","Padrão") end
    for key,options in pairs({tafRole=roles,tafTarget=targets}) do
        if not table.find(options,pref[key]) then ui.savePreference(key,options[1]) end
    end

    local function command()
        if pref.tafPrefix:find("%c") then return nil,"Use uma única linha para o prefixo." end
        if pref.tafEnding:find("%c") then
            return nil,"Use uma única linha para o comando."
        end
        local target=pref.tafTarget
        if target==targets[4] then
            local name=pref.tafUser:match("^%s*@?([%w_]+)%s*$")
            if not name then return nil,"Digite o @usuário do jogador." end
            target=nil
            for _,other in ipairs(Players:GetPlayers()) do
                if other.Name:lower()==name:lower() then target=other.Name; break end
            end
            if not target then return nil,"Esse usuário não está no servidor." end
        end
        return pref.tafPrefix.."title"..codes[pref.tafColor].." "..target.." "..pref.tafRole..pref.tafEnding
    end

    ui.surface(card,14,38,436,1,Color3.fromRGB(57,57,62))
    local previewBox=ui.surface(card,14,241,295,34,Color3.fromRGB(33,33,35),7)
    local preview=label("",10,0,275,34,12,nil,previewBox)
    preview.Name="SheriffPreview"
    preview.TextWrapped=true
    local function swatch(parent,index,y,color,onClick)
        local b=button("",18+(index-1)*40,y,28,28,onClick,false,parent)
        b.Name="TitleColor_"..color[1]
        b.BackgroundTransparency=0
        b.BackgroundColor3=Color3.fromRGB(color[3],color[4],color[5])
        b:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(1,0)
        local light=color[3]*0.21+color[4]*0.72+color[5]*0.07>140
        b.TextColor3=light and Color3.fromRGB(22,22,26) or Color3.fromRGB(250,250,252)
        b.Font=Enum.Font.GothamBold
        b.TextSize=15
        local edge=Instance.new("UIStroke",b)
        edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
        edge.Color=Color3.fromRGB(173,173,183)
        edge.Transparency=0.5
        return b
    end
    -- Os atalhos só montam a prévia. O envio fica sempre no mesmo lugar.
    local swatches,choices,fields={},{},{}
    local send
    local sending=false
    local sendCaptions={me="Enviar para mim",others="Enviar aos outros",all="Enviar a todos"}
    local function refresh()
        for name,b in pairs(swatches) do b.Text=name==pref.tafColor and "✓" or "" end
        for _,item in ipairs(choices) do
            local on=pref[item.key]==item.value
            item.edge.Enabled=on
            item.box.BackgroundColor3=on and Color3.fromRGB(60,60,68) or Color3.fromRGB(45,45,49)
            item.box.TextColor3=on and Color3.fromRGB(232,232,239) or Color3.fromRGB(186,186,194)
        end
        local message,reason=command()
        preview.Text=message or reason
        preview.TextColor3=message and Color3.fromRGB(225,225,232) or muted
        if send then
            send.Text=sending and "Enviando…" or sendCaptions[pref.tafTarget] or "Enviar ao jogador"
            send.Interactable=message~=nil and not sending
            send.BackgroundTransparency=send.Interactable and 0.18 or 0.6
            send.TextColor3=send.Interactable and Color3.fromRGB(210,210,217) or muted
        end
    end

    local function choose(key,value)
        ui.savePreference(key,value)
        if fields[key] then fields[key].Text=value end
        refresh()
    end
    local function choice(key,value,caption,x,y,w,action)
        local b=button(caption,x,y,w,28,action or function() choose(key,value) end,false,card)
        b.Name=key.."_"..value
        local edge=Instance.new("UIStroke",b)
        edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
        edge.Color=Color3.fromRGB(105,105,119)
        edge.Transparency=0.28
        choices[#choices+1]={key=key,value=value,box=b,edge=edge}
        return b
    end
    local function field(key,x,y,w,placeholder)
        local box=Instance.new("TextBox",card)
        box.Name=key
        box.Position=UDim2.fromOffset(x,y)
        box.Size=UDim2.fromOffset(w,28)
        box.BackgroundColor3=Color3.fromRGB(36,36,40)
        box.BorderSizePixel=0
        box.Font=Enum.Font.GothamMedium
        box.TextSize=13
        box.TextColor3=Color3.fromRGB(221,221,229)
        box.PlaceholderColor3=muted
        box.PlaceholderText=placeholder
        box.ClearTextOnFocus=false
        box.Text=pref[key]
        Instance.new("UICorner",box).CornerRadius=UDim.new(0,7)
        fields[key]=box
        connect(box:GetPropertyChangedSignal("Text"),function()
            if box.Text==pref[key] then return end
            if key=="tafUser" then ui.savePreference("tafTarget",targets[4]) end
            ui.savePreference(key,box.Text)
            refresh()
        end)
        return box
    end

    local widths={65,65,83,104,91}
    local x=14
    for i,caption in ipairs({"Xerife","Xerifa","Xerifinha","Sub-xerifinha","Sub-xerife"}) do
        choice("tafRole",roles[i],caption,x,48,widths[i])
        x=x+widths[i]+7
    end
    for i,color in ipairs(palette) do
        local name=color[1]
        swatches[name]=swatch(card,i,87,color,function() choose("tafColor",name) end)
    end
    label("Final",14,125,51,28,12,muted,card)
    for i,symbol in ipairs({"!","?",".",",",":",";","$","-","_",'"'}) do
        choice("tafEnding",symbol,symbol,68+(i-1)*29,125,25).TextSize=16
    end
    choice("tafEnding","","Sem",358,125,42)
    field("tafEnding",406,125,44,"Outro")

    label("Prefixo",14,162,51,28,12,muted,card)
    for i,symbol in ipairs({";",":","!",".","/","?",",","-","#","$"}) do
        choice("tafPrefix",symbol,symbol,68+(i-1)*29,162,25).TextSize=16
    end
    field("tafPrefix",358,162,92,"Outro")

    label("Alvo",14,199,51,28,12,muted,card)
    choice("tafTarget","me","Eu",68,199,46)
    choice("tafTarget","others","Outros",120,199,62)
    choice("tafTarget","all","Todos",188,199,56)
    local userField=field("tafUser",336,199,114,"@usuário")
    connect(userField.Focused,function() choose("tafTarget",targets[4]) end)

    -- A lista de nomes só ocupa espaço quando o alvo é um jogador específico.
    local activeList=Instance.new("ScrollingFrame",card)
    activeList.Name="SheriffPlayers"
    activeList.Position=UDim2.fromOffset(220,47)
    activeList.Size=UDim2.fromOffset(230,145)
    activeList.ScrollingDirection=Enum.ScrollingDirection.Y
    activeList.ScrollBarThickness=3
    activeList.BackgroundColor3=Color3.fromRGB(31,31,35)
    activeList.BorderSizePixel=0
    activeList.ClipsDescendants=true
    activeList.ZIndex=9
    activeList.Visible=false
    Instance.new("UICorner",activeList).CornerRadius=UDim.new(0,8)
    local rows={}
    local function listPlayers()
        local names={}
        for _,p in ipairs(Players:GetPlayers()) do names[#names+1]=p.Name end
        table.sort(names,function(a,b) return a:lower()<b:lower() end)
        for i,name in ipairs(names) do
            if not rows[i] then
                local row=button("",6,6+(i-1)*33,215,28,function()
                    local selected=rows[i].Text:sub(2)
                    activeList.Visible=false
                    ui.savePreference("tafTarget",targets[4])
                    choose("tafUser",selected)
                end,false,activeList)
                row.ZIndex=10
                rows[i]=row
            end
            rows[i].Text="@"..name
            rows[i].Visible=true
        end
        for i=#names+1,#rows do rows[i].Visible=false end
        activeList.CanvasSize=UDim2.fromOffset(0,#names*33+7)
    end
    local dismiss=button("",0,0,464,286,function() activeList.Visible=false end,false,card)
    dismiss.BackgroundTransparency=1
    dismiss.ZIndex=7
    dismiss.Visible=false
    local picker=choice("tafTarget",targets[4],"Jogador",250,199,80,function()
        if not activeList.Visible then
            listPlayers()
            activeList.CanvasPosition=Vector2.new(0,0)
        end
        activeList.Visible=not activeList.Visible
    end)
    picker.TextXAlignment=Enum.TextXAlignment.Left
    picker.Text="  Jogador"
    addDropdownIcon(picker,activeList)
    connect(activeList:GetPropertyChangedSignal("Visible"),function()
        dismiss.Visible=activeList.Visible
        picker.ZIndex=activeList.Visible and 8 or 1
    end)
    ui.surface(card,14,234,436,1,Color3.fromRGB(57,57,62))
    send=button("Enviar",317,241,133,34,function()
        if sending then return end
        sending=true
        if closed or not card.Parent then return end
        local message,reason=command()
        if not message then
            sending=false
            refresh()
            ui.notifyCourse("Título",reason,false)
            return
        end
        refresh()
        local sent,notice=ui.sendChatMessage(message)
        sending=false
        if closed or not card.Parent then return end
        refresh()
        if sent~=nil then ui.notifyCourse("Título",notice or "Comando enviado no chat.",sent) end
    end,false,card)
    send.Name="SendSheriffTitle"
    send.BackgroundColor3=Color3.fromRGB(53,53,58)
    local numbers=ui.surface(page,0,0,464,286,nil,10,true)
    numbers.Name="NumberPanel"
    numbers.Visible=false
    local mode=pref.titleMode=="Valor" and "Valor" or "Escala"
    local armed,busy=false,false
    local assigned,used={},{}
    local lastIssued=0
    local mouse=player:GetMouse()
    local input=game:GetService("UserInputService")
    local outline=Instance.new("Highlight",ui.worldVisuals)
    outline.DepthMode=Enum.HighlightDepthMode.Occluded
    outline.FillColor=Color3.fromRGB(71,210,119)
    outline.OutlineColor=Color3.fromRGB(127,255,162)
    outline.FillTransparency=0.83
    outline.Enabled=false
    local line=Color3.fromRGB(57,57,62)
    ui.surface(numbers,14,40,436,1,line)
    ui.surface(numbers,14,233,436,1,line)
    local scroll=Instance.new("ScrollingFrame",numbers)
    scroll.Name="NumberScroll"
    scroll.BackgroundTransparency=1
    scroll.BorderSizePixel=0
    scroll.Position=UDim2.fromOffset(0,41)
    scroll.Size=UDim2.fromOffset(464,192)
    scroll.ScrollBarThickness=4
    scroll.ScrollBarImageColor3=Color3.fromRGB(121,121,130)
    scroll.ScrollingDirection=Enum.ScrollingDirection.Y
    scroll.ClipsDescendants=true
    scroll.Active=true
    local function jump(y)
        local height=scroll.AbsoluteWindowSize.Y
        scroll.CanvasPosition=Vector2.new(0,math.max(0,y*height/192))
    end
    local hint=label("",228,10,222,34,12,muted,scroll)
    hint.TextWrapped=true
    hint.TextXAlignment=Enum.TextXAlignment.Right
    local multiple=false
    local strip=ui.surface(gui,0,0,320,50,Color3.fromRGB(29,29,33),10)
    strip.Name="TitlePicker"
    strip.AnchorPoint=Vector2.new(0.5,1)
    strip.Position=UDim2.new(0.5,0,1,-48)
    strip.Active=true
    strip.Visible=false
    strip.ZIndex=80
    local stripTitle=label("",12,3,226,19,12,nil,strip)
    stripTitle.Font=Enum.Font.GothamBold
    stripTitle.ZIndex=81
    local stripPreview=label("",12,23,226,21,11,muted,strip)
    stripPreview.ZIndex=81
    local function disarm()
        armed=false
        outline.Enabled=false
        outline.Adornee=nil
        strip.Visible=false
    end
    local function returnToMenu()
        disarm()
        if collapsed and not closed and not ui.hidden and activeTab=="Others" then
            collapsed=false
            refreshTabs()
        end
    end
    local back=button("Voltar",244,10,66,30,returnToMenu,false,strip)
    back.ZIndex=81
    local function styleMode(b,selected)
        b.BackgroundColor3=Color3.fromRGB(54,54,59)
        b.BackgroundTransparency=selected and 0.16 or 0.84
        b.TextColor3=selected and Color3.fromRGB(216,216,222) or muted
    end
    local function tab(parent,caption,x,selected,action)
        local b=button(caption,x,6,130,27,action,false,parent)
        styleMode(b,selected)
    end
    local function switchPanel(numeric)
        disarm()
        if activeList then activeList.Visible=false end
        card.Visible=not numeric
        numbers.Visible=numeric
        ui.savePreference("titleSection",numeric and "Numeração" or "Xerife")
        if not numeric then refresh() end
    end
    tab(card,"Xerife",14,true,function() end)
    tab(card,"Numeração",148,false,function() switchPanel(true) end)
    tab(numbers,"Xerife",14,false,function() switchPanel(false) end)
    tab(numbers,"Numeração",148,true,function() jump(0) end)
    local function entry(parent,title,x,y,w,initial)
        local caption=label(title,x,y,w,16,12,muted,parent)
        local box=Instance.new("TextBox",parent)
        box.Position=UDim2.fromOffset(x,y+20)
        box.Size=UDim2.fromOffset(w,29)
        box.ClearTextOnFocus=false
        box.Text=initial
        box.Font=Enum.Font.GothamMedium
        box.TextSize=13
        box.TextColor3=Color3.fromRGB(226,226,230)
        box.BackgroundColor3=Color3.fromRGB(44,44,47)
        box.BorderSizePixel=0
        Instance.new("UICorner",box).CornerRadius=UDim.new(0,7)
        connect(box.Focused,disarm)
        return box,caption
    end
    local first=entry(scroll,"Início",14,56,210,pref.titleStart)
    local step=entry(scroll,"Passo",240,56,210,pref.titleStep)
    local scaleEnd,endLabel=entry(scroll,"Fim da escala",14,123,210,pref.titleScaleEnd)
    local digits,digitLabel=entry(scroll,"Dígitos mínimos",240,123,210,pref.titleDigits)
    local commandTop=194
    local commandPage=ui.surface(scroll,0,commandTop,464,100)
    commandPage.Name="ScaleCommandPanel"
    commandPage.BackgroundTransparency=1
    local editor=ui.surface(scroll,0,0,464,308)
    editor.Name="NumberColorEditor"
    editor.BackgroundTransparency=1
    local scaleBtn,valueBtn
    local commandLink=button("Comandos da escala",240,12,210,32,function()
        jump(commandTop)
    end,false,scroll)
    commandLink.Name="JumpToCommands"
    local completed={}
    local function setMode(value)
        disarm()
        mode=value
        ui.savePreference("titleMode",mode)
        local scale=mode=="Escala"
        styleMode(scaleBtn,scale)
        styleMode(valueBtn,not scale)
        hint.Text="Um número por jogador na fila."
        hint.Visible=not scale
        commandLink.Visible=scale
        commandPage.Visible=scale
        scaleEnd.Visible=scale
        endLabel.Visible=scale
        local w=scale and 210 or 436
        local x=scale and 240 or 14
        digitLabel.Position=UDim2.fromOffset(x,123)
        digitLabel.Size=UDim2.fromOffset(w,16)
        digits.Position=UDim2.fromOffset(x,143)
        digits.Size=UDim2.fromOffset(w,29)
        local y=commandTop+(scale and commandPage.Size.Y.Offset or 0)
        editor.Position=UDim2.fromOffset(0,y)
        scroll.CanvasSize=UDim2.fromOffset(0,y+308)
        jump(0)
    end
    scaleBtn=button("Escala",14,12,99,32,function() setMode("Escala") end,false,scroll)
    valueBtn=button("Valor",119,12,99,32,function() setMode("Valor") end,false,scroll)
    button("Cores",290,7,76,25,function() jump(editor.Position.Y.Offset) end,false,numbers)
    ui.surface(editor,14,0,436,1,line)
    label("Cores dos números",14,15,420,26,14,nil,editor).Font=Enum.Font.GothamBold
    local low=entry(editor,"Número",14,55,110,pref.titleColorFrom)
    local high=entry(editor,"Até (opcional)",134,55,116,pref.titleColorTo)
    high.PlaceholderText="Só um"
    high.PlaceholderColor3=muted
    local rangeLabel=label("",14,226,436,21,12,muted,editor)
    local pageLabel=label("",301,75,108,29,12,muted,editor)
    pageLabel.TextXAlignment=Enum.TextXAlignment.Center
    local function integer(box,limit)
        local n=box.Text:match("^%d+$") and tonumber(box.Text)
        if n and n>=1 and n<=limit then return n end
    end
    -- Uma linha por ação. Comandos do mesmo número seguem a ordem de cadastro.
    local rules,byNumber,rows={},{},{}
    local editing,removed
    for raw in pref.scaleCommands:gmatch("[^\n]+") do
        local number,text=raw:match("^(%d+) (.+)$")
        local n=tonumber(number)
        if n and n>=1 and n<=1000 and not text:find("%c") and text:find("%S") then
            rules[#rules+1]={number=n,text=text}
        end
    end
    local function renderCommand(text,name)
        -- Só a palavra isolada é um alvo. Preserva espaços, sinais e argumentos.
        return (text:gsub("%f[%w_]pessoa%f[^%w_]",function() return name end))
    end
    ui.surface(commandPage,14,0,436,1,line)
    local heading=label("Comandos",14,14,198,30,14,nil,commandPage)
    heading.Font=Enum.Font.GothamBold
    local help=label("",14,51,436,34,12,muted,commandPage)
    help.TextWrapped=true
    local commandForm=ui.surface(commandPage,14,93,436,183,Color3.fromRGB(34,34,38),9)
    commandForm.Name="ScaleCommandForm"
    commandForm.Visible=false
    local commandNumber=entry(commandForm,"Número",12,11,94,"")
    commandNumber.Name="ScaleCommandNumber"
    commandNumber.PlaceholderText="1–1000"
    commandNumber.PlaceholderColor3=muted
    local tip=label("Use pessoa no lugar do jogador.\nInclua o prefixo e o texto do comando.",122,11,302,49,12,muted,commandForm)
    tip.TextWrapped=true
    local commandName=entry(commandForm,"Comando completo",12,70,412,"")
    commandName.Name="ScaleCommandName"
    commandName.PlaceholderText="Ex.  ;titler pessoa Salve"
    commandName.PlaceholderColor3=muted
    commandName.TextXAlignment=Enum.TextXAlignment.Left
    local pad=Instance.new("UIPadding",commandName)
    pad.PaddingLeft=UDim.new(0,9)
    pad.PaddingRight=UDim.new(0,9)
    local example=label("",12,128,219,43,12,muted,commandForm)
    example.Name="ScalePreview"
    example.TextWrapped=true
    local function draft()
        local n=integer(commandNumber,1000)
        if not n then return nil,"Escolha de 1 a 1000." end
        local text=commandName.Text:match("^%s*(.-)%s*$")
        if text=="" or text:find("%c") then return nil,"Digite um comando em uma linha." end
        return n,text
    end
    local function previewCommand()
        local n,text=draft()
        example.Text=n and renderCommand(text,"Jogador") or text
    end
    connect(commandNumber:GetPropertyChangedSignal("Text"),previewCommand)
    connect(commandName:GetPropertyChangedSignal("Text"),previewCommand)
    local refreshRules,openRule
    local pause=button("",229,14,101,30,function()
        ui.savePreference("scaleCommandEnabled",not pref.scaleCommandEnabled)
        table.clear(completed)
        refreshRules()
    end,false,commandPage)
    pause.Name="ScaleCommandEnabled"
    local add=button("Adicionar",340,14,110,30,function() openRule(nil) end,false,commandPage)
    add.Name="OpenScaleCommand"
    local undo=button("Desfazer",340,54,110,28,function()
        if not removed then return end
        table.insert(rules,removed.index,removed.rule)
        removed=nil
        refreshRules(true)
    end,false,commandPage)
    local function makeRow(index)
        local row=ui.surface(commandPage,14,0,436,46,Color3.fromRGB(34,34,37),8)
        local number=label("",6,7,47,32,13,nil,row)
        number.TextXAlignment=Enum.TextXAlignment.Center
        number.Font=Enum.Font.GothamBold
        ui.surface(row,56,10,1,26,line)
        local text=label("",69,6,212,34,12,nil,row)
        text.TextWrapped=true
        local edit=button("Editar",287,8,61,30,function() openRule(index) end,false,row)
        local remove=button("Remover",354,8,74,30,function()
            removed={index=index,rule=table.remove(rules,index)}
            refreshRules(true)
        end,false,row)
        edit.Name="EditCommand"..index
        remove.Name="RemoveCommand"..index
        remove.TextColor3=Color3.fromRGB(227,155,155)
        return {frame=row,number=number,text=text,edit=edit,remove=remove}
    end
    refreshRules=function(save)
        local data={}
        table.clear(byNumber)
        local active=pref.scaleCommandEnabled
        local start,limit=integer(first,1000),integer(scaleEnd,1000)
        local top=commandForm.Visible and 290 or 96
        for i,rule in ipairs(rules) do
            local n=rule.number
            local group=byNumber[n] or {}
            byNumber[n]=group
            group[#group+1]=rule.text
            data[i]=n.." "..rule.text
            local row=rows[i] or makeRow(i)
            rows[i]=row
            row.frame.Visible=true
            row.frame.Position=UDim2.fromOffset(14,top+(i-1)*55)
            row.number.Text=tostring(n)
            row.text.Text=rule.text
            local inRange=start and limit and n>=start and n<=limit
            row.text.TextColor3=active and inRange and Color3.fromRGB(220,220,226) or muted
            row.edit.Interactable=not commandForm.Visible
            row.remove.Interactable=not commandForm.Visible
        end
        for i=#rules+1,#rows do rows[i].frame.Visible=false end
        if save then
            ui.savePreference("scaleCommands",table.concat(data,"\n"))
            table.clear(completed)
        end
        heading.Text="Comandos  ·  "..#rules
        commandLink.Text="Comandos da escala"..(#rules>0 and ("  ·  "..(active and tostring(#rules) or "Pausa")) or "")
        pause.Visible=#rules>0
        pause.Text=active and "Pausar" or "Ativar"
        add.Interactable=not commandForm.Visible
        undo.Visible=removed~=nil
        help.Size=UDim2.fromOffset(removed and 310 or 436,34)
        if removed then help.Text="Comando removido do número "..removed.rule.number.."."
        elseif #rules==0 then help.Text="Escolha um número para enviar um comando no lugar do título."
        elseif not active then help.Text="Comandos pausados. A escala segue só com números."
        else help.Text="Um comando por clique. Se o número se repetir, vale a ordem da lista." end
        local h=top+#rules*55+12
        commandPage.Size=UDim2.fromOffset(464,h)
        if mode=="Escala" then
            editor.Position=UDim2.fromOffset(0,commandTop+h)
            scroll.CanvasSize=UDim2.fromOffset(0,commandTop+h+308)
        end
    end
    openRule=function(index)
        local rule=index and rules[index]
        editing=index
        removed=nil
        commandNumber.Text=rule and tostring(rule.number) or ""
        commandName.Text=rule and rule.text or ""
        commandForm.Visible=true
        previewCommand()
        refreshRules()
        jump(commandTop+89)
    end
    button("Cancelar",235,134,90,32,function()
        commandForm.Visible=false
        editing=nil
        refreshRules()
        jump(commandTop)
    end,false,commandForm)
    button("Salvar",333,134,91,32,function()
        local n,text=draft()
        if not n then previewCommand(); return end
        if #rules==0 then ui.savePreference("scaleCommandEnabled",true) end
        local index=editing or #rules+1
        if rules[index] and rules[index].number~=n then
            table.remove(rules,index)
            index=#rules+1
        end
        rules[index]={number=n,text=text}
        while index>1 and rules[index-1].number>n do
            rules[index-1],rules[index]=rules[index],rules[index-1]
            index=index-1
        end
        editing=nil
        commandForm.Visible=false
        refreshRules(true)
        jump(commandTop+(index>1 and 83+(index-2)*55 or 0))
    end,false,commandForm).Name="SaveScaleCommand"
    for _,box in ipairs({first,step,scaleEnd}) do
        connect(box:GetPropertyChangedSignal("Text"),function()
            table.clear(completed)
            refreshRules()
        end)
    end
    refreshRules()
    -- Um dígito hexadecimal por número guarda a cor dos títulos de 1 a 1000.
    local map=pref.titleNumberColors
    if #map~=1000 or map:find("[^0-9a]") then map=string.rep("0",1000) end
    local fields={titleStart=first,titleStep=step,titleScaleEnd=scaleEnd,titleDigits=digits,
        titleColorFrom=low,titleColorTo=high}
    for key,box in pairs(fields) do
        box.Name=key
        connect(box:GetPropertyChangedSignal("Text"),function()
            if (box==high and box.Text=="") or integer(box,box==digits and 100 or 1000) then
                ui.savePreference(key,box.Text)
            end
        end)
    end
    local function colorAt(n) return palette[tonumber(map:sub(n,n),16)+1] end
    local rangeSwatches,numberButtons={},{}
    local previousPage,nextPage
    local function colorRange()
        local a=integer(low,1000)
        local b=high.Text=="" and a or integer(high,1000)
        if a and b and a<=b then return a,b end
    end
    local function showRange()
        local a,b=colorRange()
        local selected
        if not a then
            rangeLabel.Text="Confira a faixa de 1 a 1000."
        else
            if not map:sub(a,b):find("[^"..map:sub(a,a).."]") then selected=colorAt(a)[1] end
            local span=a==b and tostring(a) or (a.."–"..b)
            rangeLabel.Text=span.."  ·  "..(selected or "Cores variadas")
        end
        for name,sw in pairs(rangeSwatches) do sw.Text=name==selected and "✓" or "" end
        local base=math.floor(((integer(low,1000) or 1)-1)/10)*10
        pageLabel.Text=(base+1).." – "..(base+10)
        previousPage.Interactable=base>0
        nextPage.Interactable=base<990
        for i,item in ipairs(numberButtons) do
            local n=base+i
            local color=colorAt(n)
            local rgb=Color3.fromRGB(color[3],color[4],color[5])
            item.slot.Text=tostring(n)
            item.dot.BackgroundColor3=rgb
            local active=a and a<=n and n<=b
            styleMode(item.slot,active)
            item.border.Enabled=active==true
        end
    end
    local function pickNumber(n)
        high.Text=""
        low.Text=tostring(n)
        showRange()
    end
    local function pageArrow(x,direction)
        local b=button("",x,75,32,29,function()
            local current=integer(low,1000) or 1
            local base=math.floor((current-1)/10)*10
            pickNumber(math.clamp(base+direction*10,0,990)+1)
        end,false,editor)
        b.Name=direction<0 and "PreviousColors" or "NextColors"
        for _,side in ipairs({-1,1}) do
            local stroke=ui.surface(b,12,13+side*2,8,2,Color3.fromRGB(185,185,192),1)
            stroke.Rotation=-direction*side*45
        end
        return b
    end
    previousPage=pageArrow(260,-1)
    nextPage=pageArrow(418,1)
    for i=1,10 do
        local item={}
        local x=14+((i-1)%5)*89
        local y=i<=5 and 124 or 170
        item.slot=button("",x,y,80,33,function() pickNumber(item.slot.Text) end,false,editor)
        item.slot.Name="EditNumber"..i
        item.dot=ui.surface(item.slot,9,12,9,9,nil,5)
        item.border=Instance.new("UIStroke",item.slot)
        item.border.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
        item.border.Color=Color3.fromRGB(128,128,138)
        numberButtons[i]=item
    end
    connect(low:GetPropertyChangedSignal("Text"),showRange)
    connect(high:GetPropertyChangedSignal("Text"),showRange)
    for i,color in ipairs(palette) do
        rangeSwatches[color[1]]=swatch(editor,i,259,color,function()
            local a,b=colorRange()
            if not a then showRange(); return end
            map=map:sub(1,a-1)..string.rep(string.format("%x",i-1),b-a+1)..map:sub(b+1)
            ui.savePreference("titleNumberColors",map)
            showRange()
        end)
    end
    -- Só lê o título do jogador. Outros textos acima da cabeça podem ser contadores.
    local function readNumber(other)
        local head=other.Character and other.Character:FindFirstChild("Head")
        if not head then return nil end
        local title=head:FindFirstChild("HDAdminTitle")
        local overhead=head:FindFirstChild("Overhead")
        if not title and overhead then
            title=overhead:FindFirstChild("HDAdminTitle",true) or overhead:FindFirstChild("Title",true)
                or overhead:FindFirstChild("Titulo",true) or overhead:FindFirstChild("Título",true)
        end
        if not title then return 0,"" end
        local text=title:IsA("TextLabel") and title or title:FindFirstChildWhichIsA("TextLabel",true)
        if not text then return nil end
        local raw=text.Text:gsub("<[^>]+>",""):match("^%s*(.-)%s*$")
        if raw=="" or raw:match("^#+$") then return nil end
        return tonumber(raw:match("^(%d+)$") or "0"),raw
    end
    local function nextTitle(other)
        local n,delta,width=integer(first,1000),integer(step,1000),integer(digits,100)
        if not n or not delta or not width then return nil,"Início e passo: 1–1000. Dígitos: 1–100." end
        if pref.tafPrefix:find("%c") then return nil,"Revise o prefixo em Xerife." end
        if mode=="Escala" then
            local limit=integer(scaleEnd,1000)
            if not limit or limit<n then return nil,"Fim da escala deve estar entre o início e 1000." end
            local current,raw=readNumber(other)
            if current==nil then return nil,"Aguardando o título do jogador." end
            if current>0 then n=current+delta end
            if pref.scaleCommandEnabled then
                local done=completed[other]
                -- Um title com texto pode substituir o contador. Aceita apenas o título
                -- anterior ou a resposta esperada da última ação deste jogador.
                if done and (done.character~=other.Character or
                    (raw~=done.previous and raw~=done.expected)) then
                    completed[other]=nil
                    done=nil
                end
                local index=1
                if done then
                    n=done.number
                    index=done.index+1
                    if not byNumber[n] or not byNumber[n][index] then
                        n=n+delta
                        index=1
                    end
                end
                local template=byNumber[n] and byNumber[n][index]
                if n<=limit and template then
                    local message=renderCommand(template,other.Name)
                    local action,target,value=message:match("^(%S+)%s+(%S+)%s+(.+)$")
                    local expected=done and done.expected or nil
                    if action and action:lower():match("title%a*$") and target==other.Name then
                        expected=value:gsub("<[^>]+>",""):match("^%s*(.-)%s*$")
                    end
                    return message,n,{character=other.Character,previous=raw,expected=expected,number=n,index=index}
                end
            end
            if n>limit then return nil,"Fim da escala atingido ("..limit..")." end
        else
            if assigned[other.UserId] then return nil,"Este jogador já recebeu um número nesta fila." end
            if n<=lastIssued then n=n+(math.floor((lastIssued-n)/delta)+1)*delta end
            local occupied={}
            for _,p in ipairs(Players:GetPlayers()) do
                local num=readNumber(p)
                if num then occupied[num]=true end
            end
            while n<=1000 and (used[n] or occupied[n]) do n=n+delta end
        end
        if n>1000 then return nil,"Limite de 1000 atingido." end
        local value=tostring(n)
        value=string.rep("0",math.max(0,width-#value))..value
        return pref.tafPrefix.."title"..colorAt(n)[2].." "..other.Name.." "..value,n
    end
    local function hovered()
        if input:GetFocusedTextBox() or game:GetService("GuiService").MenuIsOpen then return end
        for _,obj in ipairs(playerGui:GetGuiObjectsAtPosition(mouse.X,mouse.Y)) do
            if obj.Active or obj:IsA("GuiButton") or obj:IsDescendantOf(panel) or obj:IsDescendantOf(strip) then return end
        end
        local part=mouse.Target
        while part and part~=workspace do
            if part:IsA("Model") then
                local other=Players:GetPlayerFromCharacter(part)
                if other and other~=player then return other end
            end
            part=part.Parent
        end
    end
    local lastTarget,lastUpdate
    local function startPick(repeatPick)
        if busy or collapsed or ui.hidden then return end
        if not integer(first,1000) or not integer(step,1000) or not integer(digits,100) then
            jump(0)
            ui.notifyCourse("Numeração","Revise o início, o passo e os dígitos.",false)
            return
        end
        if mode=="Escala" and (not integer(scaleEnd,1000) or integer(scaleEnd,1000)<integer(first,1000)) then
            jump(0)
            ui.notifyCourse("Numeração","Revise o campo Fim da escala.",false)
            return
        end
        if mode=="Escala" and commandForm.Visible then
            jump(commandTop+89)
            return
        end
        multiple=repeatPick
        armed=true
        lastTarget,lastUpdate=nil,nil
        stripTitle.Text=mode..(multiple and " · Seleção em série" or " · Selecionar jogador")
        stripPreview.Text="Passe o mouse sobre um jogador."
        strip.Visible=true
        ui.expandedPos=panel.Position
        collapsed=true
        refreshTabs()
    end
    for i,caption in ipairs({"Selecionar um","Selecionar vários"}) do
        local b=button(caption,14+(i-1)*221,243,215,33,function() startPick(i==2) end,false,numbers)
        b.TextColor3=Color3.fromRGB(210,210,217)
    end
    connect(RunService.RenderStepped,function()
        if not armed then lastTarget=nil; return end
        if closed or not collapsed or not numbers.Visible or activeTab~="Others" or not gui.Enabled then disarm(); return end
        local other=hovered()
        outline.Adornee=other and other.Character
        outline.Enabled=other~=nil
        if other~=lastTarget or not lastUpdate or os.clock()-lastUpdate>0.3 then
            lastTarget,lastUpdate=other,os.clock()
            if other then
                local cmd,reason=nextTitle(other)
                stripPreview.Text=cmd or reason
            else stripPreview.Text="Passe o mouse sobre um jogador." end
        end
    end)
    connect(input.InputBegan,function(key,processed)
        if not armed then return end
        if key.KeyCode==Enum.KeyCode.Escape then returnToMenu(); return end
        if processed or busy or not collapsed or not gui.Enabled or key.UserInputType~=Enum.UserInputType.MouseButton1 then return end
        local other=hovered()
        if not other or not outline.Enabled or other.Character~=outline.Adornee then return end
        local cmd,n,stage=nextTitle(other)
        if not cmd then stripPreview.Text=n; return end
        local isQueue=mode=="Valor"
        busy=true
        if not multiple then returnToMenu() end
        local ok,notice=ui.sendChatMessage(cmd)
        busy=false
        if ok~=false then
            if stage and other.Parent==Players then completed[other]=stage end
            if isQueue then used[n]=true; assigned[other.UserId]=n; lastIssued=n end
            lastUpdate=nil
        end
        if not closed and ok~=nil then ui.notifyCourse("Título",notice or cmd,ok) end
    end)
    setMode(mode)
    showRange()
    local function show(open)
        if activeList then activeList.Visible=false end
        ui.othersList.Visible=not open
        if open then
            switchPanel(pref.titleSection=="Numeração")
        else
            disarm()
            numbers.Visible=false
            card.Visible=false
        end
    end
    button("Voltar",374,7,76,25,function() show(false) end,false,numbers)
    button("Abrir",143,8,70,28,function() show(true) end,false,row).Name="OpenTitle"
    button("Voltar",374,7,76,25,function() show(false) end,false,card).Name="CloseTitle"
    connect(page:GetPropertyChangedSignal("Visible"),function()
        if page.Visible then
            if armed then disarm() end
        elseif not collapsed and not armed and (card.Visible or numbers.Visible) then
            show(false)
        end
    end)
    local function playersChanged()
        if closed then return end
        if activeList.Visible then listPlayers() end
        refresh()
    end
    connect(Players.PlayerAdded,playersChanged)
    connect(Players.PlayerRemoving,function(other)
        completed[other]=nil
        task.defer(playersChanged)
    end)
    refresh()
end
ui.mountTitle()

-- [JM-DOC] [JM-33] VOLVER'S
-- [JM-DOC] Interface de verificação de comandos e histórico de resultados.
-- [JM-DOC] =============================================================
do
    local page=ui.volversPage
    local C={surface=Color3.fromRGB(36,36,40),line=Color3.fromRGB(65,65,70),text=Color3.fromRGB(235,235,239),bg=Color3.fromRGB(14,14,16),good=Color3.fromRGB(123,245,155),bad=Color3.fromRGB(238,104,114),warning=Color3.fromRGB(255,170,80)}
    local commands={"ESQUERDA VOLVER!","DIREITA VOLVER!","RETAGUARDA VOLVER!","VANGUARDA VOLVER!","CENTRAL FACE!"}
    local exact,patterns={},{}
    -- [JM-DOC] Normaliza o texto para comparação de comandos.
    local function compact(text)
        return (string.upper(text):gsub("0","O"):gsub("1","I"):gsub("3","E"):gsub("4","A"):gsub("5","S"):gsub("7","T"):gsub("[^A-Z]",""))
    end
    for _,command in ipairs(commands) do
        exact[command]=true
        patterns[#patterns+1]=compact(command)
    end
    -- [JM-DOC] Calcula a distância entre sequências de caracteres.
    local function distance(a,b)
        local prev={}
        for j=0,#b do prev[j]=j end
        for i=1,#a do
            local row={[0]=i}
            for j=1,#b do
                row[j]=math.min(prev[j]+1,row[j-1]+1,prev[j-1]+(a:byte(i)==b:byte(j) and 0 or 1))
            end
            prev=row
        end
        return prev[#b]
    end
    -- O prefixo é pessoal. Reconhece o final do primeiro token, inclusive a cor do hint.
    local hintNames={h=true,hint=true}
    for color in ("r red o orange y yellow g green dg darkgreen b blue db darkblue p purple pk pink bk black w white"):gmatch("%S+") do
        hintNames["h"..color]=true
        hintNames["hint"..color]=true
    end
    local function commandText(raw)
        local token,body=raw:match("^%s*(%S+)%s+(.*)$")
        if token then
            token=token:lower()
            for name in pairs(hintNames) do
                if token:sub(-#name)==name then return body,true end
            end
        end
        return raw,false
    end
    -- Remove apenas a marcação visual. Espaços, pontuação e letras do comando continuam na análise.
    local function hintText(text)
        if not text:find("<",1,true) then return text end
        text=text:gsub("<[bB][rR]%s*/?%s*>","\n")
        return (text:gsub("</?([%a]+)([^>]*)>",function(name,attrs)
            name=name:lower()
            if (name=="font" or name=="stroke") and (attrs=="" or attrs:match("^%s")) then return "" end
            if attrs=="" and (name=="b" or name=="i" or name=="u" or name=="s") then return "" end
            return nil
        end))
    end
    local separated=false
    local confusables={
        ["А"]="A",["В"]="B",["С"]="C",["Е"]="E",["Н"]="H",
        ["І"]="I",["Ј"]="J",["К"]="K",["М"]="M",["О"]="O",
        ["Р"]="P",["Ѕ"]="S",["Т"]="T",["Х"]="X",["У"]="Y",
        ["Ѵ"]="V",["Ӏ"]="I",["Ԛ"]="Q",["Ԝ"]="W"
    }
    -- [JM-DOC] Verifica correspondência exata com um comando conhecido.
    local function exactMatch(raw)
        return exact[raw]==true or (separated and raw:sub(-2)==" !" and exact[raw:sub(1,-3).."!"]==true)
    end
    -- [JM-DOC] Normaliza caracteres visualmente semelhantes.
    local function normalizeConfusables(raw)
        if not raw:find("[\128-\255]") then return raw,false end
        local ok,normalized,changed=pcall(function()
            local parts={}
            local replaced=false
            for _,point in utf8.codes(raw) do
                local char=utf8.char(point)
                local mapped=confusables[char]
                if mapped then replaced=true end
                parts[#parts+1]=mapped or char
            end
            return table.concat(parts),replaced
        end)
        if ok then return normalized,changed end
        return raw,false
    end
    -- [JM-DOC] Classifica o comando conforme os critérios do módulo.
    local function classify(raw)
        if type(raw)~="string" or #raw==0 or #raw>160 then return nil end
        if exactMatch(raw) then return true end
        local normalized,changed=normalizeConfusables(raw)
        if changed and exactMatch(normalized) then return "confusable" end
        local text=compact(normalized)
        if #text<7 or #text>27 then return nil end
        for _,pattern in ipairs(patterns) do
            local tolerance=math.max(2,math.floor(#pattern*0.25))
            if math.abs(#text-#pattern)<=tolerance and distance(text,pattern)<=tolerance then return false end
        end
        return nil
    end
    label("Verificar Volver's",14,7,380,25,15,nil,page)
    label("Exclamação separada",14,37,380,25,13,nil,page)
    -- [JM-DOC] Cria o switch do verificador.
    local function makeToggle(name,y)
        local toggle=Instance.new("TextButton",page)
        toggle.Name=name
        toggle.Position=UDim2.fromOffset(408,y)
        toggle.Size=UDim2.fromOffset(42,23)
        toggle.BackgroundColor3=C.surface
        toggle.BorderSizePixel=0
        toggle.Text=""
        toggle.AutoButtonColor=false
        toggle.Modal=false
        Instance.new("UICorner",toggle).CornerRadius=UDim.new(0,12)
        local knob=ui.surface(toggle,3,3,17,17,C.text,9)
        return toggle,knob
    end
    local toggle,knob=makeToggle("VerifyVolvers",9)
    local punctuationToggle,punctuationKnob=makeToggle("SeparatedExclamation",39)
    -- [JM-DOC] Anima a aparência do switch.
    local function paintSwitch(button,handle,value,key)
        ui.tween(button,0.18,{BackgroundColor3=value and C.text or C.surface},key.."Toggle")
        ui.tween(handle,0.18,{Position=UDim2.fromOffset(value and 22 or 3,3),BackgroundColor3=value and C.bg or C.text},key.."Knob")
    end
    local footer=ui.surface(page,14,247,436,30,C.surface,7)
    footer.Name="VerifiedCommandsSummary"
    ui.surface(footer,145,7,1,16,C.line)
    ui.surface(footer,290,7,1,16,C.line)
    local function footerCount(x,title,color)
        ui.surface(footer,x+10,12,6,6,color,3)
        label(title,x+22,0,72,30,12,muted,footer)
        local value=label("0",x+94,0,41,30,12,C.text,footer)
        value.TextXAlignment=Enum.TextXAlignment.Right
        value.Font=Enum.Font.GothamBold
        return value
    end
    local correctCount=footerCount(0,"Corretos",C.good)
    local warningCount=footerCount(145,"Suspeitos",C.warning)
    local incorrectCount=footerCount(290,"Incorretos",C.bad)
    ui.surface(page,14,73,436,1,C.line)
    local logTitle=label("Últimos comandos",14,82,325,18,13,nil,page)
    logTitle.Font=Enum.Font.GothamBold
    local logCount=label("0/30",365,82,85,18,11,muted,page)
    logCount.TextXAlignment=Enum.TextXAlignment.Right
    local list=Instance.new("ScrollingFrame",page)
    list.Name="VerifiedCommandsLog"
    list.Position=UDim2.fromOffset(14,106)
    list.Size=UDim2.fromOffset(436,134)
    list.BackgroundTransparency=1
    list.BorderSizePixel=0
    list.ScrollBarThickness=3
    list.ScrollingDirection=Enum.ScrollingDirection.Y
    list.CanvasSize=UDim2.fromOffset(0,0)
    list.AutomaticCanvasSize=Enum.AutomaticSize.Y
    list.ClipsDescendants=true
    local layout=Instance.new("UIListLayout",list)
    layout.SortOrder=Enum.SortOrder.LayoutOrder
    layout.Padding=UDim.new(0,4)
    local empty=label("Nenhum comando verificado.",0,0,425,28,12,muted,list)
    local enabled=false
    local chatAvailable=false
    local counts={good=0,bad=0,warning=0}
    local history,seen,seenOrder={},{},{}
    local echoes={}
    local HISTORY_LIMIT=30
    local sequence=0
    -- [JM-DOC] Obtém o nome exibido do remetente.
    local function senderName(message)
        local source=message.TextSource
        if not source then return "Sistema" end
        local userId=source.UserId
        local sender=Players:GetPlayerByUserId(userId)
        if sender then return "@"..sender.Name end
        return "Usuário "..tostring(userId)
    end
    -- [JM-DOC] Adiciona uma linha ao histórico de verificação.
    local function appendLog(raw,sender,result,color)
        sequence+=1
        local atTop=list.CanvasPosition.Y<=3
        local row=ui.surface(list,0,0,428,42,Color3.fromRGB(33,33,35),7)
        row.Name="VerifiedCommand"
        row.Size=UDim2.new(1,-8,0,42)
        row.LayoutOrder=-sequence
        row.BackgroundTransparency=0.24
        local name=label(sender,9,3,260,15,11,muted,row)
        name.RichText=false
        local status=label(result:upper(),280,3,137,15,11,color,row)
        status.TextXAlignment=Enum.TextXAlignment.Right
        status.Font=Enum.Font.GothamBold
        local command=label(raw,9,20,408,18,12,C.text,row)
        command.RichText=false
        command.Font=Enum.Font.GothamMedium
        command.TextTruncate=Enum.TextTruncate.AtEnd
        history[#history+1]=row
        if #history>HISTORY_LIMIT then table.remove(history,1):Destroy() end
        empty.Visible=false
        logCount.Text=tostring(#history).."/"..HISTORY_LIMIT
        if atTop then list.CanvasPosition=Vector2.zero end
    end
    -- [JM-DOC] Altera o estado de funcionamento do verificador.
    local function setEnabled(value)
        enabled=value==true
        table.clear(echoes)
        if enabled and not chatAvailable then ui.notifyCourse("Volver's","Verificando apenas hints do HD Admin.",true) end
        paintSwitch(toggle,knob,enabled,"volvers")
    end
    connect(toggle.Activated,function() setEnabled(not enabled) end)
    connect(punctuationToggle.Activated,function()
        separated=not separated
        paintSwitch(punctuationToggle,punctuationKnob,separated,"volversSeparated")
    end)
    -- Um envio pode chegar pelo chat e pelo Hint, em qualquer ordem.
    -- Cada par consome um registro. Repetições pela mesma origem continuam distintas.
    local function isEcho(raw,sender,source)
        local now=os.clock()
        while echoes[1] and now-echoes[1].at>3 do table.remove(echoes,1) end
        for i,item in ipairs(echoes) do
            if item.source~=source and item.sender==sender and item.raw==raw then
                table.remove(echoes,i)
                return true
            end
        end
        if #echoes>=60 then table.remove(echoes,1) end
        echoes[#echoes+1]={at=now,source=source,sender=sender,raw=raw}
        return false
    end
    local function recordCommand(raw,sender,source)
        local valid=classify(raw)
        if valid==nil or (source and isEcho(raw,sender,source)) then return end
        if valid=="confusable" then counts.warning+=1 elseif valid==true then counts.good+=1 else counts.bad+=1 end
        correctCount.Text=tostring(counts.good)
        warningCount.Text=tostring(counts.warning)
        incorrectCount.Text=tostring(counts.bad)
        local result=valid==true and "Correto" or valid=="confusable" and "Suspeito" or "Incorreto"
        local color=valid==true and C.good or valid=="confusable" and C.warning or C.bad
        appendLog(raw,sender,result,color)
        ui.notifyCourse("Volver's | "..result,raw,valid==true,color,valid~=true)
    end
    local chat=game:GetService("TextChatService")
    local chatOk,signal=pcall(function() return chat.MessageReceived end)
    if chatOk and signal then
        chatAvailable=true
        connect(signal,function(message)
            if not enabled or closed or message.Status~=Enum.TextChatMessageStatus.Success then return end
            local channel=message.TextChannel
            if channel and channel.Name:sub(1,11)=="RBXWhisper:" then return end
            local id=message.MessageId
            if id and id~="" then
                if seen[id] then return end
                seen[id]=true
                seenOrder[#seenOrder+1]=id
                if #seenOrder>60 then seen[table.remove(seenOrder,1)]=nil end
            end
            local raw=message.Text
            if not message.TextSource then raw=hintText(raw) end
            local body,wrapped=commandText(raw)
            recordCommand(wrapped and hintText(body) or body,senderName(message),wrapped and "chat")
        end)
    end
    ui.connectHDHint(function(kind,description)
        if not enabled or closed then return end
        if type(kind)=="table" then kind,description=kind[1],kind[2] end
        if kind~="Standard" or type(description)~="string" then return end
        local text=hintText(description)
        local name,body=text:match("^@?([%w_]+): (.*)$")
        recordCommand(body or text,name and "@"..name or "HD Admin","hint")
    end)
    connect(gui.Destroying,function()
        enabled=false
        table.clear(history)
        table.clear(seen)
        table.clear(seenOrder)
        table.clear(echoes)
    end)
end
ui.loading.stage()
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-34] EXERCÍCIOS
-- [JM-DOC] Interface, preferências e estado do módulo de exercícios.
-- [JM-DOC] =============================================================
do
    local UIS = game:GetService("UserInputService")
    local GuiService = game:GetService("GuiService")
    local allowed = game.PlaceId == 73283852203739
    local enabled, alive, focused = false, true, true
    local delayMs, count, generation, sequence = ui.preferences.exerciseDelay, 0, 0, 0
    local exerciseLimit=ui.preferences.exerciseLimit
    local autoActivate,activation=false,nil
    local runningScreen
    local nextStopAt=0
    local actualCount=nil
    local counterReason="Aguardando contador do jogo"
    local backend, held, screen
    local screenConnections, prompts = {}, {}
    local C = {bg=Color3.fromRGB(14,14,16),surface=Color3.fromRGB(36,36,40),line=Color3.fromRGB(65,65,70),text=Color3.fromRGB(235,235,239)}
    -- [JM-DOC] Fábrica local de objetos de interface e propriedades.
    local function create(class,parent,props)
        local obj = Instance.new(class)
        for key,value in pairs(props) do obj[key]=value end
        obj.Parent=parent
        return obj
    end
    -- [JM-DOC] Aplica arredondamento a um componente.
    local function corner(obj,n)
        create("UICorner",obj,{CornerRadius=UDim.new(0,n)})
    end
    ui.surface(exercisePage,0,0,464,174,nil,10,true)
    ui.surface(exercisePage,0,182,464,104,nil,10,true)
    label("Auto Exercício",14,7,320,25,15,nil,exercisePage)
    label("Quantidade",14,188,260,24,13,nil,exercisePage)
    local exerciseProgress=label("",282,188,168,24,12,muted,exercisePage)
    exerciseProgress.Visible=false
    exerciseProgress.TextXAlignment=Enum.TextXAlignment.Right
    local stepper=create("Frame",exercisePage,{
        Position=UDim2.fromOffset(14,216),Size=UDim2.fromOffset(436,42),
        BackgroundColor3=Color3.fromRGB(34,34,34),BackgroundTransparency=0.24,BorderSizePixel=0
    })
    corner(stepper,9)
    local limitBox=create("TextBox",stepper,{
        Position=UDim2.fromOffset(58,3),Size=UDim2.fromOffset(320,36),
        Text=exerciseLimit==0 and "" or tostring(exerciseLimit),PlaceholderText="",ClearTextOnFocus=false,
        BackgroundColor3=Color3.fromRGB(48,48,48),BackgroundTransparency=1,
        TextColor3=C.text,PlaceholderColor3=muted,
        Font=Enum.Font.GothamMedium,TextSize=19,BorderSizePixel=0
    })
    corner(limitBox,7)
    local limitStroke=create("UIStroke",stepper,{Color=Color3.fromRGB(68,68,68),Thickness=1,Transparency=0.65,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    local goalTrack=create("Frame",exercisePage,{
        Position=UDim2.fromOffset(14,270),Size=UDim2.fromOffset(436,4),
        BackgroundColor3=Color3.fromRGB(48,48,48),BackgroundTransparency=0.24,BorderSizePixel=0
    })
    corner(goalTrack,2)
    local goalFill=create("Frame",goalTrack,{Size=UDim2.fromScale(0,1),BackgroundColor3=C.text,BorderSizePixel=0})
    corner(goalFill,2)
    local quantityButtons={}
    local toggle = create("TextButton",exercisePage,{Text="",Position=UDim2.fromOffset(408,9),Size=UDim2.fromOffset(42,23),BackgroundColor3=C.surface,BorderSizePixel=0,AutoButtonColor=false,Modal=false})
    corner(toggle,12)
    local knob=create("Frame",toggle,{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(17,17),BackgroundColor3=C.text,BorderSizePixel=0})
    corner(knob,9)
    toggle.Name="AutoExercise"
    local startLabel=label("Iniciar / parar exercício",14,37,320,25,13,nil,exercisePage)
    local startToggle=create("TextButton",exercisePage,{Name="AutoActivateExercise",Text="",Position=UDim2.fromOffset(408,38),Size=UDim2.fromOffset(42,23),BackgroundColor3=C.surface,BorderSizePixel=0,AutoButtonColor=false,Modal=false})
    corner(startToggle,12)
    local startKnob=create("Frame",startToggle,{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(17,17),BackgroundColor3=C.text,BorderSizePixel=0})
    corner(startKnob,9)
    do
        local names={Polichinelos="Polichinelos",["Flexões"]="Flexão",BarraFixa="Barra fixa"}
        local list=create("Frame",exercisePage,{
            Name="ExerciseTypeList",Position=UDim2.fromOffset(14,94),Size=UDim2.fromOffset(436,78),
            BackgroundColor3=C.surface,BorderSizePixel=0,ZIndex=6,Active=true,Visible=false
        })
        corner(list,7)
        local selector
        local rows={}
        local function show(open)
            local selected=ui.preferences.exerciseType
            list.Visible=open
            selector.Text=names[selected]
            for id,row in pairs(rows) do
                row.Text=names[id]..(id==selected and "  ✓" or "")
            end
        end
        selector=button("",14,66,436,26,function() show(not list.Visible) end,false,exercisePage)
        selector.Name="ExerciseTypeDropdown"
        addDropdownIcon(selector,list)
        for i,id in ipairs(ui.exerciseTypes) do
            local row=button(names[id],3,3+(i-1)*24,430,24,function()
                ui.savePreference("exerciseType",id)
                show(false)
            end,false,list)
            row.ZIndex=7
            rows[id]=row
        end
        show(false)
        connect(exercisePage:GetPropertyChangedSignal("Visible"),function()
            if not exercisePage.Visible then show(false) end
        end)
    end
    label("Tempo de resposta",14,99,176,18,12,muted,exercisePage)
    local delayLabel=label(tostring(delayMs).." ms",362,99,88,18,12,nil,exercisePage)
    delayLabel.TextXAlignment=Enum.TextXAlignment.Right
    local sliderArea=create("Frame",exercisePage,{Position=UDim2.fromOffset(14,117),Size=UDim2.fromOffset(436,26),BackgroundTransparency=1,Active=true})
    local sliderTrack=create("Frame",sliderArea,{Position=UDim2.new(0,6,0.5,-2),Size=UDim2.new(1,-12,0,4),BackgroundColor3=C.surface,BorderSizePixel=0})
    corner(sliderTrack,2)
    local sliderFill=create("Frame",sliderTrack,{Size=UDim2.new(delayMs/2000,0,1,0),BackgroundColor3=C.text,BorderSizePixel=0})
    corner(sliderFill,2)
    local sliderKnob=create("Frame",sliderTrack,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(delayMs/2000,0,0.5,0),Size=UDim2.fromOffset(12,12),BackgroundColor3=C.text,BorderSizePixel=0,ZIndex=3})
    corner(sliderKnob,6)
    create("Frame",exercisePage,{Position=UDim2.fromOffset(14,143),Size=UDim2.fromOffset(436,1),BackgroundColor3=C.line,BorderSizePixel=0})
    local qstatus=label(allowed and "" or "Disponível apenas no mapa EB",14,147,294,22,11,muted,exercisePage)
    -- [JM-DOC] Atualiza o texto de estado da interface de exercícios.
    local function setStatusQTE(text)
        if alive and qstatus.Text~=text then qstatus.Text=text end
    end
    -- [JM-DOC] Sincroniza os controles de exercícios.
    local function refresh()
        local target=enabled and UDim2.fromOffset(22,3) or UDim2.fromOffset(3,3)
        if ui.qteState~=enabled then
            ui.tween(toggle,0.18,{BackgroundColor3=enabled and C.text or C.surface},"qteToggle")
            ui.tween(knob,0.18,{Position=target,BackgroundColor3=enabled and C.bg or C.text},"qteKnob")
        end
        local exerciseOn=autoActivate or runningScreen~=nil
        if ui.qteAutoActivate~=exerciseOn then
            startToggle.Active=allowed
            startToggle.Interactable=allowed
            startToggle.BackgroundTransparency=allowed and 0 or 0.45
            startLabel.TextColor3=allowed and C.text or muted
            startKnob.BackgroundTransparency=allowed and 0 or 0.6
            ui.tween(startToggle,0.18,{BackgroundColor3=exerciseOn and C.text or C.surface},"autoStartToggle")
            ui.tween(startKnob,0.18,{Position=UDim2.fromOffset(exerciseOn and 22 or 3,3),BackgroundColor3=exerciseOn and C.bg or C.text},"autoStartKnob")
            ui.qteAutoActivate=exerciseOn
        end
        ui.qteState=enabled
        delayLabel.Text=tostring(delayMs).." ms"
        sliderFill.Size=UDim2.new(delayMs/2000,0,1,0)
        sliderKnob.Position=UDim2.new(delayMs/2000,0,0.5,0)
        local hasCount=actualCount~=nil
        exerciseProgress.Visible=hasCount
        if hasCount then
            local shown=tostring(actualCount)
            exerciseProgress.Text=exerciseLimit>0 and (shown.." / "..tostring(exerciseLimit))
                or (shown..(actualCount==1 and " feito" or " feitos"))
        else
            exerciseProgress.Text=""
        end
        if not limitBox:IsFocused() then limitBox.Text=exerciseLimit==0 and "" or tostring(exerciseLimit) end
        goalFill.Size=UDim2.fromScale(exerciseLimit>0 and actualCount~=nil and math.clamp(actualCount/exerciseLimit,0,1) or 0,1)
        goalFill.BackgroundColor3=exerciseLimit>0 and actualCount~=nil and actualCount>=exerciseLimit and Color3.fromRGB(130,212,158) or C.text
        for delta,b in pairs(quantityButtons) do
            local available=delta>0 and exerciseLimit<999999 or delta<0 and exerciseLimit>0
            b.Active=available
            b.TextTransparency=available and 0 or 0.55
        end
        ui.art.navText.Exercicios.Text=(enabled or exerciseOn) and "Exercícios •" or "Exercícios"
        toggle.Active=allowed
    end
    -- [JM-DOC] Valida e atualiza o valor do atraso configurado.
    local function setDelay(value)
        if value and value==value then
            delayMs=math.clamp(math.floor(value+0.5),0,2000)
            ui.savePreference("exerciseDelay",delayMs)
        end
        refresh()
    end
    local methods={}
    if allowed then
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
                local item={method=method,key=key}
                held=item
                task.wait(0.025)
                if held==item then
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
    -- Mantém a ativação por clique apenas para as entradas do QTE.
    local function activatePrompt(obj)
        if not obj or not obj:IsA("GuiButton") then return false,"Botão indisponível" end
        if type(firesignal)~="function" then return false,"Ativação direta indisponível" end
        local signal=obj.MouseButton1Click
        if type(getconnections)=="function" then
            local ok,items=pcall(getconnections,signal)
            if ok and type(items)=="table" and #items==0 then return false,"Botão sem ação de clique" end
        end
        local ok,result=pcall(firesignal,signal)
        if not ok or result==false then return false,"Comando não aceito" end
        return true
    end
    local function shown(obj)
        local p=obj
        while p and p~=playerGui do
            if p:IsA("GuiObject") and not p.Visible then return false end
            if p:IsA("ScreenGui") and not p.Enabled then return false end
            p=p.Parent
        end
        return p==playerGui
    end
    local function visible(obj)
        return obj and obj:IsA("GuiObject") and obj.AbsoluteSize.X>0 and obj.AbsoluteSize.Y>0 and shown(obj)
    end
    local function visiblePromptKey(obj)
        local text=obj:FindFirstChild("TextLabel")
        local key=text and text:IsA("TextLabel") and text.Text:match("^%s*([QE])%s*$")
        if key and visible(obj) and visible(text) and text.TextTransparency<1 then return key end
    end
    local function register(obj)
        if obj.Name~="InputTemplate" or not obj:IsA("ImageButton") or prompts[obj] then return end
        sequence=sequence+1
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
    -- Normaliza o nome da modalidade para identificar o contador.
    local function activityKey(text)
        return (text:gsub("<[^>]->",""):gsub("Í","i"):gsub("í","i"):gsub("Ã","a"):gsub("ã","a"):gsub("Õ","o"):gsub("õ","o"):lower():gsub("[^a-z]",""))
    end
    local function isExerciseName(key)
        return key=="polichinelos" or key=="polichinelo" or key=="flexoes" or key=="flexao"
            or key=="barras" or key=="barra" or key=="barrafixa" or key=="barrasfixas"
            or key=="jumpingjacks" or key=="pushups" or key=="pullups"
    end
    local function exerciseEvent()
        local remotes=game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
        local event=remotes and remotes:FindFirstChild("Polichinelos")
        if event and event:IsA("RemoteEvent") then return event end
    end
    -- Auto ativar usa o evento de início da modalidade, sem abrir o painel.
    -- A confirmação continua dependendo de uma entrada visível do QTE.
    local pollExercise
    local function beginActivation()
        local a={step="pending",exerciseType=ui.preferences.exerciseType,deadline=os.clock()+5,scanAt=0}
        activation=a
        task.defer(function()
            if alive and autoActivate and activation==a and a.step=="pending" and gui.Parent then
                pollExercise(true)
            end
        end)
    end
    local function advanceActivation(t)
        local a=activation
        if not a or a.busy then return end
        if a.error then return a.error end
        if a.step=="sent" then
            return t<a.deadline and "Aguardando QTE..." or "QTE não confirmado. Tente novamente."
        end
        if not player.Character or not focused or overlayOpen() then
            a.deadline=t+5
            return player.Character and "Aguardando foco no jogo" or "Aguardando personagem"
        end
        if t>=a.deadline then
            a.error="Evento de exercícios indisponível"
            return a.error
        end
        if t<a.scanAt then return end
        local event=exerciseEvent()
        if not event then
            a.scanAt=t+0.25
            return "Aguardando início..."
        end
        -- Marca o envio antes da chamada para impedir duplicação entre os ciclos.
        a.busy=true
        a.step="sent"
        local ok,err=pcall(function()
            event:FireServer("Start",a.exerciseType)
        end)
        a.busy=false
        if activation~=a then return end
        if not ok then
            warn("[Exercícios] Iniciar: "..tostring(err))
            a.error="Falha ao iniciar o exercício"
            return a.error
        end
        nextStopAt=0
        a.deadline=os.clock()+5
        return "Aguardando QTE..."
    end
    local function counterText(obj)
        if not obj or not obj.Parent then return nil end
        if not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return nil end
        local raw=obj.Text:gsub("<[^>]->",""):match("^%s*(.-)%s*$")
        if #raw>100 then return nil end
        local lower=string.lower(raw)
        local named=isExerciseName(activityKey(raw)) or lower:find("polichinel",1,true) or lower:find("jumping jack",1,true) or lower:find("repeti",1,true)
        local n=raw:match("^(%d+)$")
        if not n then
            n=raw:match("^(%d+)%s*/%s*%d+$")
        end
        if not n and named then
            local first,last=raw:find("%d+")
            if first and not raw:sub(last+1):find("%d") then n=raw:sub(first,last) end
        end
        local value=tonumber(n)
        if value and value>=0 and value<=999999 then return value end
        return nil
    end
    -- O título também pode ser numérico. Só Value, dentro da atividade, conta repetições.
    local function readExerciseCounter()
        local char=player.Character
        if not char then return nil,"Aguardando personagem" end
        local head=char:FindFirstChild("Head")
        local overhead=head and head:FindFirstChild("Overhead")
        local activity=overhead and overhead:FindFirstChild("AtividadeFisica")
        local container=activity and activity:FindFirstChild("Container")
        local field=container and container:FindFirstChild("Value")
        if not field then return nil,"Aguardando contador do exercício" end
        local node=field
        while node and node~=head do
            if (node:IsA("GuiObject") and not node.Visible) or (node:IsA("BillboardGui") and not node.Enabled) then
                return nil,"Aguardando contador visível"
            end
            node=node.Parent
        end
        local value=counterText(field)
        if value==nil then return nil,"Aguardando quantidade em Value" end
        return value,nil,field
    end

    -- O Value pode começar com o total acumulado do jogador.
    local lastScreen,lastCharacter,lastField,baseCount,lastValue
    local function sessionCount()
        local char=player.Character
        if runningScreen~=lastScreen or char~=lastCharacter then
            lastScreen,lastCharacter=runningScreen,char
            lastField,baseCount,lastValue=nil,nil,nil
        end
        if not runningScreen or not char then return nil,"Aguardando exercício..." end
        local value,reason,field=readExerciseCounter()
        if value==nil then return nil,reason end
        if field~=lastField or value<lastValue then
            lastField,baseCount=field,value
        end
        lastValue=value
        return value-baseCount
    end
    -- [JM-DOC] Alterna o estado do módulo de exercícios.
    local function setEnabled(value)
        if value and (not allowed or mode~="idle" or exporting) then
            setStatusQTE(not allowed and "Disponivel apenas no mapa EB" or "Finalize o Parkour primeiro")
            return
        end
        generation=generation+1
        if value and not enabled then
            count=0
            actualCount=nil
        end
        enabled=value
        ui.savePreference("autoExercise",enabled)
        releaseHeld()
        for _,p in pairs(prompts) do p.first=nil end
        if not activation then setStatusQTE(enabled and "Aguardando exercício..." or "") end
        refresh()
    end
    -- Iniciar a atividade e responder às teclas são opções independentes.
    local function setAutoActivate(value)
        if not alive or autoActivate==value then return end
        if value and (not allowed or mode~="idle" or exporting) then
            setStatusQTE(not allowed and "Disponível apenas no mapa EB" or "Finalize o Parkour primeiro")
            return
        end
        autoActivate=value
        ui.savePreference("autoActivateExercise",value)
        activation=nil
        if value then
            beginActivation()
            setStatusQTE("Aguardando início...")
        else
            setStatusQTE(enabled and "Aguardando exercício..." or "")
        end
        refresh()
    end
    -- [JM-DOC] Verifica o limite de exercícios configurado.
    local function checkExerciseLimit()
        if enabled and exerciseLimit>0 and actualCount~=nil and actualCount>=exerciseLimit then
            if activation then setAutoActivate(false) end
            setEnabled(false)
            setStatusQTE("Limite atingido")
            return true
        end
        return false
    end
    -- [JM-DOC] Valida e atualiza o limite selecionado.
    local function setExerciseLimit(value)
        local empty=type(value)=="string" and value:match("^%s*$")~=nil
        local n=empty and 0 or tonumber(value)
        if not n or n~=n or n==math.huge or n==-math.huge or n<0 or n~=math.floor(n) then
            limitBox.Text=exerciseLimit==0 and "" or tostring(exerciseLimit)
            ui.tween(limitStroke,0.10,{Color=Color3.fromRGB(225,104,115),Transparency=0.1},"exerciseLimitStroke")
            task.delay(0.45,function()
                if alive and limitStroke.Parent then ui.tween(limitStroke,0.18,{Color=Color3.fromRGB(68,68,68),Transparency=0.65},"exerciseLimitStroke") end
            end)
            return
        end
        exerciseLimit=math.clamp(n,0,999999)
        ui.savePreference("exerciseLimit",exerciseLimit)
        limitBox.Text=exerciseLimit==0 and "" or tostring(exerciseLimit)
        checkExerciseLimit()
        refresh()
    end
    connect(limitBox.Focused,function()
        if exerciseLimit==0 and limitBox.Text=="0" then
            limitBox.Text=""
        end
        ui.tween(limitStroke,0.15,{Color=Color3.fromRGB(68,68,68),Transparency=0.25},"exerciseLimitStroke")
    end)
    connect(limitBox.FocusLost,function()
        ui.tween(limitStroke,0.15,{Transparency=0.65},"exerciseLimitStroke")
        setExerciseLimit(limitBox.Text)
    end)
    for _,entry in ipairs({{-1,4,"−"},{1,383,"+"}}) do
        local delta=entry[1]
        local b=button(entry[3],entry[2],3,49,36,function()
            if limitBox:IsFocused() then limitBox:ReleaseFocus() end
            setExerciseLimit(math.clamp(exerciseLimit+delta,0,999999))
        end,false,stepper)
        b.TextSize=21
        b.BackgroundColor3=Color3.fromRGB(48,48,48)
        b.BackgroundTransparency=0.24
        b.AutoButtonColor=true
        quantityButtons[delta]=b
    end
    disableQTE=function()
        if autoActivate then setAutoActivate(false) end
        if enabled then setEnabled(false) end
    end
    -- Um exercício aberto pelo jogo também pode ser encerrado pelo switch.
    -- Entre duas teclas, a mesma tela visível continua representando a atividade.
    local function activeExerciseScreen()
        local target=findScreen()
        if not target or not shown(target) or os.clock()<nextStopAt then return nil end
        if target==runningScreen then return target end
        for _,obj in ipairs(target:GetChildren()) do
            if obj.Name=="InputTemplate" and obj:IsA("ImageButton") and visiblePromptKey(obj) then
                return target
            end
        end
    end
    local function syncExerciseSwitch()
        local target=activeExerciseScreen()
        if target==runningScreen then return end
        runningScreen=target
        if not target and autoActivate and not activation then
            setAutoActivate(false)
        else
            refresh()
        end
    end
    -- Só uma ação explícita no switch solicita a parada ao jogo.
    local function stopExercise()
        if not alive or not allowed then return end
        local pendingOnly=activation and activation.step=="pending" and not runningScreen
        disableQTE()
        activation=nil
        releaseHeld()
        disconnectScreen()
        actualCount=nil
        refresh()
        if pendingOnly then
            setStatusQTE("Início cancelado")
            return
        end
        local now=os.clock()
        if now<nextStopAt then return end
        local event=exerciseEvent()
        if not event then
            setStatusQTE("Parada indisponível • Evento ausente")
            return
        end
        local ok,err=pcall(function()
            event:FireServer("Stop")
        end)
        if not ok then
            warn("[Exercícios] Parar: "..tostring(err))
            setStatusQTE("Falha ao solicitar parada")
            return
        end
        nextStopAt=now+0.5
        runningScreen=nil
        lastScreen=nil
        refresh()
        setStatusQTE("Parada solicitada")
    end
    shutdownQTE=function()
        alive=false
        enabled=false
        activation=nil
        generation=generation+1
        releaseHeld()
        disconnectScreen()
    end
    connect(toggle.Activated,function() setEnabled(not enabled) end)
    connect(startToggle.Activated,function()
        if not alive or not allowed then return end
        syncExerciseSwitch()
        if autoActivate or runningScreen then
            stopExercise()
        else
            setAutoActivate(true)
        end
    end)
    local sliderDragging=false
    -- [JM-DOC] Converte a posição do ponteiro em um valor do slider.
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
        if sliderDragging and exercisePage.Visible and input.UserInputType==Enum.UserInputType.MouseMovement then updateSlider(input.Position.X) end
    end)
    connect(UIS.InputEnded,function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 then sliderDragging=false end
    end)
    connect(UIS.WindowFocusReleased,function() focused=false sliderDragging=false refresh() end)
    connect(UIS.WindowFocused,function() focused=true refresh() end)
    refresh()
    ui.applyExercisePreference=function()
        if not alive or not allowed then return end
        if ui.preferences.autoExercise and not enabled then setEnabled(true) end
        if ui.preferences.autoActivateExercise then setAutoActivate(true) end
    end
    pollExercise=function(launchOnly)
        if (enabled or autoActivate) and (mode~="idle" or exporting) then disableQTE() end
        if allowed and (exercisePage.Visible or enabled or autoActivate or runningScreen) then syncExerciseSwitch() end
        -- Uma nova ativação espera a tela da parada anterior sair antes de confirmar o QTE.
        if activation and os.clock()<nextStopAt then return 0.15 end
        if allowed then
            local value,reason=sessionCount()
            counterReason=reason or "Contador identificado"
            if actualCount~=value then
                actualCount=value
                refresh()
            end
            checkExerciseLimit()
        end
        if enabled or activation then
            bindScreen(findScreen())
            local selected,record,selectedKey=nil,nil,nil
            local t=os.clock()
            for obj,p in pairs(prompts) do
                local key=visiblePromptKey(obj)
                if key then
                    if p.key~=key then p.key=key p.first=nil p.done=false p.retryAt=nil p.warned=nil end
                    p.first=p.first or t
                    if not record or p.seq>record.seq then selected,record,selectedKey=obj,p,key end
                else
                    p.first=nil
                end
            end
            if record then
                activation=nil
                if not enabled then
                    setStatusQTE("QTE iniciado • Resposta manual")
                    return
                end
                if launchOnly then return end
                for _,p in pairs(prompts) do
                    if p.seq<record.seq then p.done=true end
                end
            end
            if not record and activation then
                local status=advanceActivation(t)
                if status and autoActivate then setStatusQTE(status) end
            elseif exerciseLimit>0 and actualCount==nil then
                setStatusQTE(counterReason)
            elseif not record then
                setStatusQTE("Aguardando exercício...")
            elseif record.done then
                setStatusQTE("Aguardando proxima rodada...")
            else
                local elapsed=(t-record.first)*1000
                local overlay=overlayOpen()
                setStatusQTE(selectedKey.."  |  "..math.floor(elapsed).." / "..delayMs.." ms")
                if elapsed>=delayMs and visible(selected) then
                    local currentGeneration=generation
                    if not record.retryAt or t>=record.retryAt then
                        local sent,err
                        if overlay then sent,err=activatePrompt(selected) else sent,err=sendKey(selectedKey) end
                        if alive and currentGeneration==generation then
                            if sent then
                                record.done=true
                                count=count+1
                                refresh()
                                setStatusQTE(overlay and "Clique solicitado: "..selectedKey or "Tecla enviada: "..selectedKey)
                            else
                                record.retryAt=t+0.5
                                setStatusQTE(overlay and "Ativo: entrada bloqueada" or "Ativo: entrada indisponivel")
                                if not record.warned then record.warned=true warn("[EB] "..tostring(err)) end
                            end
                        end
                    else
                        setStatusQTE(overlay and "Ativo: entrada bloqueada" or "Ativo: aguardando entrada")
                    end
                end
            end
            if record or (activation and not activation.error and t<activation.deadline) then return 0.03 end
        end
        return 0.15
    end
    task.spawn(function()
        while alive and gui.Parent do
            local interval=pollExercise(false)
            task.wait(interval)
        end
        shutdownQTE()
    end)
end
end
ui.mountCoursePages()

-- Arraste independente do painel de exercícios, com área ampla no cabeçalho.
-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-35] ARRASTE DA JANELA PRINCIPAL
-- [JM-DOC] Entrada de mouse/toque, limites da tela e limpeza do estado de arraste.
-- [JM-DOC] =============================================================
do
    local input=game:GetService("UserInputService")
    local handle=Instance.new("Frame")
    handle.Name="MainWindowDragHandle"
    handle.Position=UDim2.fromOffset(8,3)
    handle.Size=UDim2.fromOffset(ui.full.X-90,49)
    handle.BackgroundTransparency=1
    handle.BorderSizePixel=0
    handle.Active=true
    handle.ZIndex=30
    handle.Parent=panel
    local drag
    local target
    -- [JM-DOC] Mantém o painel dentro dos limites calculados para a tela.
    local function clampPosition(position)
        local viewport=gui.AbsoluteSize
        local size=panel.AbsoluteSize
        local anchor=panel.AnchorPoint
        local x=position.X.Scale*viewport.X+position.X.Offset
        local y=position.Y.Scale*viewport.Y+position.Y.Offset
        local left=math.clamp(x-size.X*anchor.X,0,math.max(0,viewport.X-size.X))
        local top=math.clamp(y-size.Y*anchor.Y,0,math.max(0,viewport.Y-size.Y))
        return UDim2.new(position.X.Scale,left+size.X*anchor.X-position.X.Scale*viewport.X,position.Y.Scale,top+size.Y*anchor.Y-position.Y.Scale*viewport.Y)
    end
    -- [JM-DOC] Verifica se o arraste está disponível no estado atual.
    local function canDrag()
        return not closed and not collapsed and not ui.minimizing and panel.Visible
    end
    -- [JM-DOC] Encerra o estado de arraste.
    local function stop()
        drag=nil
        target=nil
    end
    ui.mainWindowDrag={stop=stop,clamp=clampPosition}
    function ui.keepPanelInside()
        if not ui.expandedPos then return end
        local size=ui.full*ui.scale.Scale
        local screen=gui.AbsoluteSize
        if screen.X<=0 or screen.Y<=0 then return end
        local p=ui.expandedPos
        local dx=math.max(0,(screen.X-size.X)/2)
        local dy=math.max(0,(screen.Y-size.Y)/2)
        local x=math.clamp((p.X.Scale-0.5)*screen.X+p.X.Offset,-dx,dx)
        local y=math.clamp((p.Y.Scale-0.5)*screen.Y+p.Y.Offset,-dy,dy)
        ui.expandedPos=UDim2.new(0.5,x,0.5,y)
        if canDrag() then
            if ui.tweens.panel then ui.tweens.panel:Cancel() end
            panel.Position=ui.expandedPos
            panel.Size=UDim2.fromOffset(ui.full.X,ui.full.Y)
        end
    end
    connect(handle.InputBegan,function(io)
        if not canDrag() or drag then return end
        local kind=io.UserInputType
        if kind~=Enum.UserInputType.MouseButton1 and kind~=Enum.UserInputType.Touch then return end
        if ui.tweens.panel then ui.tweens.panel:Cancel() end
        panel.Size=UDim2.fromOffset(ui.full.X,ui.full.Y)
        drag={input=io,kind=kind,start=Vector2.new(io.Position.X,io.Position.Y),origin=panel.Position}
        target=nil
    end)
    connect(input.InputChanged,function(io)
        if not drag then return end
        if not canDrag() then stop(); return end
        if drag.kind==Enum.UserInputType.Touch then
            if io~=drag.input then return end
        elseif io.UserInputType~=Enum.UserInputType.MouseMovement then return end
        local delta=Vector2.new(io.Position.X,io.Position.Y)-drag.start
        target=drag.origin+UDim2.fromOffset(delta.X,delta.Y)
    end)
    connect(input.InputEnded,function(io)
        if drag and (io==drag.input or (drag.kind==Enum.UserInputType.MouseButton1 and io.UserInputType==Enum.UserInputType.MouseButton1)) then
            drag=nil
        end
    end)
    connect(input.WindowFocusReleased,stop)
    connect(RunService.RenderStepped,function(dt)
        if not target then return end
        if not canDrag() then stop(); return end
        local destination=clampPosition(target)
        local current=panel.Position
        local nextPosition=drag and current:Lerp(destination,0.9) or destination
        local dx=destination.X.Offset-nextPosition.X.Offset
        local dy=destination.Y.Offset-nextPosition.Y.Offset
        if not drag or (math.abs(dx)<1 and math.abs(dy)<1) then
            nextPosition=destination
            target=nil
        end
        if nextPosition~=current then
            panel.Position=nextPosition
            ui.expandedPos=nextPosition
        end
    end)
end

RunService:BindToRenderStep(renderName, Enum.RenderPriority.Character.Value+1, function()
    if ui.cancelRestrainedCourse and ui.cancelRestrainedCourse() then return end
    if ui.tasResume then
        local ok,err=pcall(ui.tickTasResume,now())
        if not ok then warn("[TAS Resume] "..tostring(err)); ui.cancelTasResume("Erro ao retomar | Confira o console") end
        return
    end
    if mode ~= "align" then return end
    local ok, err = pcall(align, now())
    if not ok then warn(err) endAnimations() finishReturn("Erro no retorno",false) end
end)

-- [JM-DOC] =============================================================
-- [JM-DOC] [JM-36] CICLO DE ATUALIZAÇÃO
-- [JM-DOC] Eventos de atualização, estados ativos e finalização da inicialização.
-- [JM-DOC] =============================================================
connect(RunService.PreAnimation,function()
    if ui.resumeAnimation then
        local ok,err=pcall(ui.resumeTracks)
        if not ok then warn("[TAS Fase] "..tostring(err)); ui.stopResumeAnimation() end
    end
    if ui.tasSlow then
        local ok,err=pcall(ui.slowTasAnimations)
        if not ok then warn("[TAS Animação] "..tostring(err)); ui.setTasRate(1) end
    end
end)
connect(RunService.PreSimulation, function(dt)
    if ui.cancelRestrainedCourse and ui.cancelRestrainedCourse() then return end
    ui.observeTasMotion(dt)
    if mode=="record" and ui.tasFirstStep==true and dt>0 and dt<=0.1 then
        ui.tasFirstStep=dt
    end
    if ui.tasSlow then
        local ok,ready=pcall(ui.stepTasSlow,dt)
        if not ok or not ready then
            if mode=="record" and validCharacter() then ui.setTasRate(1) else ui.endTasSlow() end
        end
    end
    -- Mostra a chegada e devolve as articulações ao Animator sem alongar a gravação.
    local exit=ui.tasExitPose
    if exit then
        exit.start=exit.start or now()
        local alpha=math.clamp((now()-exit.start)/0.065,0,1)
        if mode~="idle" or not validCharacter() or root.Parent~=exit.character or alpha>=1 then
            ui.tasExitPose=nil
        else
            for key,pose in pairs(exit.pose) do
                local joint=exit.joints[key]
                if joint and joint.Parent then joint.Transform=cframe(pose):Lerp(joint.Transform,alpha) end
            end
        end
    end
    if ui.resumeJumpGuard then
        local ok,err=pcall(ui.updateResumeJumpGuard)
        if not ok then warn("[TAS Jump Guard] "..tostring(err)); ui.clearResumeJumpGuard() end
    end
    if mode=="align" and ui.updateCourseRunVisual then
        local ok,err=pcall(ui.updateCourseRunVisual,returnData)
        if not ok then
            warn("[Parkour Corrida] "..tostring(err))
            if ui.stopCourseRunVisual then ui.stopCourseRunVisual(returnData) end
        end
    end
    applyJointPose()
    if ui.resumeAnimation then
        local ok,err=pcall(ui.updateResumeAnimation)
        if not ok then warn("[TAS Animation Transition] "..tostring(err)); ui.stopResumeAnimation() end
    end
    if (mode=="paused" or mode=="countdown") and validCharacter() and ui.tasHeldFrame then
        for key,transform in pairs(ui.tasHeldFrame.jointPose or {}) do
            local joint=ui.tasHeldJoints and ui.tasHeldJoints[key]
            if joint and joint.Parent then joint.Transform=cframe(transform) end
        end
    end
end)

local function captureTasStep()
    if ui.tasSlow then ui.finishTasStep(ui.tasSlow) end
    return appendFrame(elapsed())
end
local nextIdleUpdate = 0
local nextMarkerUpdate=0
connect(RunService.Heartbeat, function()
    if ui.cancelRestrainedCourse and ui.cancelRestrainedCourse() then return end
    if ui.markerInfo and now()>=nextMarkerUpdate then
        nextMarkerUpdate=now()+0.10
        ui.updateMarkerInfo()
    end
    if mode == "idle" then
        if now() >= nextIdleUpdate then nextIdleUpdate = now()+0.10 update() end
        return
    end
    if not validCharacter() then
        if mode == "replay" then finishReplay("Personagem alterado", false)
        else stop() end
        return
    end
    if mode=="record" then
        if ui.tasFirstStep then
            -- Depois da contagem ou ao voltar a 1×, inclui o primeiro passo completo.
            if type(ui.tasFirstStep)=="number" then recordStart=now()-ui.tasFirstStep end
            ui.tasFirstStep=nil
        end
        local ok,captured=pcall(captureTasStep)
        if ok and captured and ui.tasSegment.take then
            local matched,err=pcall(ui.tasSegment.check)
            if not matched then ok,captured=false,err end
            if matched and mode~="record" then update(); return end
        end
        if not ok then
            if ui.tasSegment.take then
                warn("[TAS A-B] "..tostring(captured))
                ui.tasSegment.resolve(false)
                ui.notifyCourse("TAS","Falha na tentativa. Trecho original mantido.",false)
                return
            end
            warn("[TAS Record] "..tostring(captured))
            ui.endTasSlow()
            mode="paused"
            ui.clearResumeJumpGuard()
            ui.stopResumeAnimation()
            clock=#frames>0 and frames[#frames].t or clock
            savedElapsed=clock
            ui.tasCursor=#frames
            if ui.tasAdvanced and #frames>0 and ui.showTimelinePreview then
                pcall(ui.showTimelinePreview,#frames)
            elseif validCharacter() then
                freeze()
            end
            setStatus("Falha na captura | Gravação pausada")
            ui.notifyCourse("TAS","Falha na captura. Gravação pausada.",false)
            update()
            return
        end
        if not captured then stop(); setStatus("Limite de frames atingido"); return end
        ui.tasCursor=#frames
    elseif mode == "replay" then
        local t=elapsed()
        local advanced=ui.manualAdvancedReplay
        local previous=replayIndex
        while replayIndex<=#frames and frames[replayIndex].t<=t do replayIndex=replayIndex+1 end
        if previous~=replayIndex or advanced then
            local target=frames[replayIndex-1]
            local following=advanced and frames[replayIndex] or nil
            local alpha=ui.tasBetween(target,following,t)
            local expected=ui.tasRootAt(target,following,alpha)
            if ui.cancelRestrainedCourse and ui.cancelRestrainedCourse() then return end
            root.CFrame=expected
            if advanced then
                local velocity=v3(target.VVelocity)
                local angular=v3(target.angularVelocity)
                if following then
                    velocity=velocity:Lerp(v3(following.VVelocity),alpha)
                    angular=angular:Lerp(v3(following.angularVelocity),alpha)
                end
                local rate=following and ui.tasReplayRate or 1
                root.AssemblyLinearVelocity=velocity*rate
                root.AssemblyAngularVelocity=angular*rate
            else
                root.Velocity=v3(target.VVelocity)
            end
            if ui.courseRunning then
                ui.courseMotionSample={root=root,position=root.Position,time=now(),speed=root.AssemblyLinearVelocity.Magnitude,mode="replay"}
            end
            applyAnimations(target,following,alpha)
            local err = (root.Position-expected.Position).Magnitude
            local tr = currentTrial
            -- O histórico usa apenas o resumo da última tentativa.
            tr.sampleCount=tr.sampleCount+1
            tr.sum = tr.sum + err
            tr.maxError = math.max(tr.maxError, err)
        end
        if replayIndex > #frames then finishReplay("Reproducao concluida", true) return end
    end
    update()
end)
connect(player.CharacterRemoving, function()
    ui.tasStartPending=nil
    if mode ~= "idle" then stop() end
    if ui.cancelCourseSelection then ui.cancelCourseSelection() end
    clearMarker()
    ui.stopGhost(true)
end)
update()
ui.loading.stage()
ui.loading.finish()
if not closed and gui.Parent then
    ui.mountOptimization()
    ui.applyExercisePreference()
    if ui.applyAntiAFKPreference then ui.applyAntiAFKPreference() end
    if ui.applyAutoSelectionPreference then ui.applyAutoSelectionPreference() end
    if ui.applyAutoTimerPreference then ui.applyAutoTimerPreference() end
end
if not closed and gui.Parent then
    local starting=ui.preferences.lastTab
    if ui.preferences.rememberTab and ui.openMotion.nav[starting] then activeTab=starting end
    collapsed=ui.preferences.startMini
    ui.menuReady=true
    refreshTabs()
end
