-- [JM-DOC] JAMERSON MENU 244 | GUIA DE MANUTENÇÃO (PT-BR)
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
-- [JM-DOC] [JM-25] TAS: CONTROLES RÁPIDOS
-- [JM-DOC] [JM-26] TAS: BIBLIOTECA
-- [JM-DOC] [JM-28] COMBATE: ASSISTÊNCIA PVP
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
    local defaults={profile=4,sceneLevel=4,playerLevel=7,hidePlayers=false,removeClones=false,simplifyClones=false,particles=true,snow=true,wind=true,transparency=true,postFX=true,liteMode=true,autoTimer=false,autoSelection=false,autoSelectionVariant=1,autoExercise=false,autoActivateExercise=false,exerciseDelay=140,exerciseLimit=0,combatAimbot=false,combatNearest=false,combatIgnoreTeam=false,combatNearestKey="",combatIgnoreTeamKey="",combatClearSight=true,combatOverlay=false,combatMode="Hold",combatKey="MouseButton2",combatPart="Head",combatMaxRange=500,combatTrackingTenths=6,combatSwitchDelayTenths=5,combatSelectedUserId="",combatAimToggleKey="",combatOverlayToggleKey="",combatPickKey="",combatHitboxSize=10,combatHitboxPart="HumanoidRootPart",combatHitboxVisuals=true,combatHitboxToggleKey="",combatHitboxPanelKey="KeypadMultiply",
        combatHitboxIndividual=false,combatHitboxIndividualKey="",combatHitboxPlayersKey="",combatHitboxNextKey="",combatHitboxAllKey="",combatHitboxVisualsKey="",combatHitboxPartKey=""}
    ui.hitboxParts={"Head","HumanoidRootPart","UpperTorso","LowerTorso","Torso"}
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
        profile={1,4},sceneLevel={1,14},playerLevel={1,14},autoSelectionVariant={1,4},exerciseDelay={0,2000},exerciseLimit={0,999999},combatMaxRange={50,2000},combatTrackingTenths={1,10},combatSwitchDelayTenths={0,50}}
    local available=type(readfile)=="function" and type(writefile)=="function"
    local dirty=false
    local queued=false
    -- [JM-DOC] Valida o tipo e a faixa de uma preferência antes de aceitá-la.
    local function normalize(key,value)
        local default=defaults[key]
        if type(value)~=type(default) then return default end
        if key=="combatHitboxPart" and not table.find(ui.hitboxParts,value) then return default end
        if type(default)=="number" then
            if value~=value or value==math.huge or value==-math.huge then return default end
            if key=="combatHitboxSize" then
                return value>0 and value<=2048 and value or default
            end
            local range=ranges[key]
            return math.clamp(math.floor(value+0.5),range[1],range[2])
        end
        return value
    end
    if available then
        local ok,data=pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        if ok and type(data)=="table" then
            for key in pairs(defaults) do
                local value=data[key]
                if key=="sceneLevel" and value==nil and type(data.renderLevel)=="number" then
                    value=math.clamp(data.renderLevel,1,11)+3
                end
                values[key]=normalize(key,value)
            end
        end
    end
    ui.preferences=values
    ui.flushPreferences=function()
        if not available or not dirty then return end
        local ok,err=pcall(function() writefile(path,HttpService:JSONEncode(values)) end)
        if ok then dirty=false else warn("[Jamerson] Não foi possível salvar preferências: "..tostring(err)) end
    end
    ui.savePreference=function(key,value)
        if defaults[key]==nil then return end
        local nextValue=normalize(key,value)
        if values[key]==nextValue then return end
        values[key]=nextValue
        dirty=true
        if available and not queued then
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
    local bindings={"combatKey","combatAimToggleKey","combatNearestKey","combatIgnoreTeamKey","combatOverlayToggleKey","combatPickKey","combatHitboxToggleKey","combatHitboxPanelKey",
        "combatHitboxIndividualKey","combatHitboxPlayersKey","combatHitboxNextKey","combatHitboxAllKey","combatHitboxVisualsKey","combatHitboxPartKey"}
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
    local box=Instance.new("Frame",gui)
    box.Name="JamersonLoading"
    box.AnchorPoint=Vector2.new(0.5,0.5)
    box.Position=UDim2.fromScale(0.5,0.5)
    box.Size=UDim2.fromOffset(144,144)
    box.BackgroundColor3=Color3.fromRGB(255,255,255)
    box.BackgroundTransparency=1
    box.BorderSizePixel=0
    box.ClipsDescendants=false
    box.Active=false
    box.ZIndex=80
    local scale=Instance.new("UIScale",box)
    scale.Scale=ui.scale.Scale
    local scaleConnection=ui.scale:GetPropertyChangedSignal("Scale"):Connect(function() scale.Scale=ui.scale.Scale end)
    local ring=Instance.new("Frame",box)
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
    ringStroke.Transparency=1
    local ringGradient=Instance.new("UIGradient",ringStroke)
    ringGradient.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(60,22,95)),
        ColorSequenceKeypoint.new(0.25,Color3.fromRGB(105,43,170)),
        ColorSequenceKeypoint.new(0.5,Color3.fromRGB(174,89,250)),
        ColorSequenceKeypoint.new(0.75,Color3.fromRGB(105,43,170)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(60,22,95))
    })
    local ringScale=Instance.new("UIScale",ring)
    ringScale.Scale=0.92
    local logo=Instance.new("CanvasGroup",box)
    logo.AnchorPoint=Vector2.new(0.5,0.5)
    logo.Position=UDim2.fromScale(0.5,0.5)
    logo.Size=UDim2.fromOffset(112,112)
    logo.BackgroundTransparency=1
    logo.GroupTransparency=1
    logo.ZIndex=81
    Instance.new("UICorner",logo).CornerRadius=UDim.new(0.5,0)
    local logoScale=Instance.new("UIScale",logo)
    logoScale.Scale=0.92
    do
        local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local packed="AfAgAhAiAfAcAlAmAnAoAmAeAlAdAtAtAbAwAxAwAZA0A1A2A3A0AyAwAYAuA9A+A+AeAtAcArApBFBFAjBIBGBKAmA+A6AxA4BQBRA6AYAbAtA8A/BYAlAeBEBLBHBIAiBdAoBEAuAYBlA6BRBoBoBOA7BYAdBXAuBbArBcBhAlBfAhB0BDBEBBBNAbAZB9BpCACABOBtBtBbB4B1BfAcAkB0BBBbA/BUB/AzA5A2AVAXCWCXCYCBA5AyCEBABxCGBLAkB2B4COBtBPA5AeB9AdAbCVCYCuCvCWCVBqAxCdCFCgChCJCMB7B8B/A2BVCrCwCWAWDDDDDBAVAVBpBsC1A9CfBdAjCHAqBWCQC9BoCXDEDXDYDYCwBSBTBADeBwB0B3DQAcBkDUAZDBCxDZDDAUDsDtDsDaCXDIA4AyBUBvBtAVAYCNC3DOD8DRB8AZCtDCDWAXB+AbAWDuATDsASATEMENASDtDXDxBQD0D2AuEAAeAUBVDNApD7B0A8AoBCDkAzCtEHASEPDuAWA0AVAWAXAWELENARARENEzATEnEQEsDHDyEFA7EVAdA0C2AdBzBzBhAfAVAPCLApCrB9AXEKEMEyEwExATEHFQExANFWFWExFZFREzDuAUEsA1AxBlBuDLBADjB0BWB9ErFOAMALALAQALANALAGFzALARAMFzF0ANAQF4F8F9FxAKALAMANATFbASEEB+E7E9DLBxDkA+FmGNBuFpAUATAGADGWGWACAFAKAGABABACAKAMF7GdABAGAQAKADGdGfACGeAJGrGfAGGuAGFxGWAGALFfCTAVAbGKB+CEBxBZBFAYBFB7C9EtASARGcGdAAHKAGAJGoGdGlAQHOABADGbGjACAQABAAACAMGpG1HIHUHIACALAUGHC+G6BlFiAXALAXAeAYAVG9C1BLAvErEtDsGEAMADAAGdGXFtHZHKHUGnHKHaAJAGICABALHZABANIJAGAKARACH6IBHTAMFeE6AzCDAVAOBVFiFkFKBsFJEWA0EuGTEwALH5AAARAWFOH5HJABAJHNICAAGcH6H6IIH6ILH6FzFsH/IJIOHkDHDnAUA3CcHtGKCmAvAwCPDTAZFeDrEzARF6InGXG1HZACIFIyAIIQHJInIJI2IKIMIEARInH/ALE1DCCVEpHmFhIdCPBrBPCYJOJPJRIxAAADALJkH/GtH7GjGWGeALJaAMJaHMG1I4I5AMEJEsCXEAE6E7JJJGFoBtBUA3DHEtDXDtJyAKGrGeGWH4HWGpJ6HiHTGkGoGqJ+HOHMJhHOJ2EyJNCYKMCbKOKPJJDgClA2AXAVADAOJwEIFOANGtADACANFZACLAGpLAGVLAJiGeANGYGwLAImLHF4FtGrGlKsDEESJDC0FjJIBOBUAtClBbB9FLAXAOGGDCDrIkK9LOADANGbGcJWAMF3HPKkFyHTJ/GeGwGdImGjGpFxHPLCEJJNAWAOG3LZG6GRDmE8LaCrLfCrA0CWAZASAHKVEHH2EwLyHTANAIJZGeGCLTHTGoADI6ALAILAJWMmGnGeL8FsH7AQEyEPMEMSMFJDFGE+KVHlMHCrHoLcFiFpLnKWEvK9F7LHMaAIF0MkAFAIAQFXFWAIGaNOAQNRHQF7GCFsLuGgGVAFNLFPEJEPERDzB9AUNeM4BkJtBXM+EkMVFOFaAMGbMuARMkI6F3NJF8GXMmAFAFGXJWAKAIAEHeJ2K+AFFwARAKAJAKNbLCMvNiFeHkC+AZEuE1FeEEHBAmGKFiBBLjLnIkNtFzGDGVLEFyNOHdAEAFKaJWL8HZMiH6L8AGOkL8JWN0MmJWGmGVG1F2FwGDONA1IqE1EnAXBVAmAaIdAbCvGTHHGuGAHSKoPKN4JbIIGpACMnH6PRI9IJGrHaPNIJH7ISADIEPRG1FSDWEmEnDDAZAdAoBrM9BXAYA4AXASANIzJ2GwI0PLICPdIQH/AMH/AXIrHKKHInI2ADAXHIKZH6J9HKL1HPAQIQHiMBEsEQK3DIPAAnFgIcBmA5DTB/FMPwHLFyHKOpIvJjABHcP2ANQfLAMiQAH4P+H+OAL+H6EyI4ACARIGATIsF1EMMVFfIbFiAnAeA2PnBgIeCSDnEuQcIyIPQGI1J/I0J1OrJ1QmJ0GVQfH+ABNwIxGkJ3HaNGJiP+IxG1I5GDKIEEMHAaGNApDUBVAjE+HEElATHRQIARHZRgGkL5PUJ7L2H7GXHNItL6AFANKdGjI2GZAERwIyIJI5HLARASJpJJRmAaRmAcSRBDRDAxCKB3A3FTF2KZGdMYJ9HTJ6MiHTHiPfJ/QNExIEGoGVHTAGN5J2GUGrJ9ACN9IEHPSxHSGkARJCE8STSTPBAcE8GRBlSXAfPsIiAUNwFzR8QzGXR6J2LEAGKBHTIPMiJ/QoLRLAPwSxPPPyTQLON4GnLPMhPPH7AND4AdPCSQBGSQPCDKFKAZAYAiD5AYP8KZJWLQTPN2GYTSADJiHiHcRZOoSsL/KaSBL8FwOmLELAQ2LEUMQoAMD4SPBFTsTsM6A8BmB/AdBIAZPHOyKjMdExHIPzJ2AKF6T2G1PRUpJWLOF4PfPHGjINFxKaUwQ2GeJQLELEAMAWA8UVAuPBPCGNM7UYCSTEAfAZATL7J8ANSxK+NGTVFtFyAENOR/UmF6NRFvAHAUFuOlNbFyFxFtF3SzFtLIHgLKIHHHGpALASHvEiCbKRHnHoAyA0TxTyASFyG0FsVQAJNJAIAKLuHMOlUpN4OlN4UqAHAaMmHaUpRbFzH5OkNHFvALGALxFyFwOfAGFSGIDyJABOKwJuG6AgCIAaV2OHFyFzV+HMNROFVTWBUqWuWLAHAfJjIGGZNOQMNaOcINAMTJF4LuFuOGE1DFKuDxE5CWG6BOCpA5AtVzBuHuF3INGBGCF6AJMbVTStAEWvUqItAgAHI0KbXQVQG1LxLCFWNRFZXjF2INGALWLXCxM3EBAWREA7AHAPDmQREpPCHGEyExGmAFAEX/YAX/WvGePXL8FHAHL8J0YKOrGZTgFYFPELFbO6EAQRCVKUNpKLC+AHAHDmDnDCPnAbFZUmNOYBYAX+UqI0APYIADYbX0AfYtYbQHYLIxPRX/V8AJMuEMPjE4EqE5Y+DoKJKKEBM3DWFeEGJQNRXUYlYmWtP4J1YwYtYqZRAPZUH+YzPTACY2MbOHMAKIDEAUY+Y+E4YVEoERM/EJDCLpAWZIWrZLYBXaJ1ZUZSZRYbZyZyXdZXHKY1OkZbNbOKDEY+DnY/ZiY6JNDvNqNrFSFTNrUmZKZuYCXaZ3ZQYwZ2ZUWzYKGpZaAIY4OJEMMCXuAOAOKLZhDHENKXE0K9FXNcFVZJV7aPaQPRJ1AaZzaTX0ZUBlaWZ5WKYAMbY4NbaeDXKUSLajakaoFUasVXNROJZIAQXUX+aPWvWxZzYsZ1APAYUUAaAYAPaXJ0YEZZVSabbKZ/EsAWE5Y9akalGEFZbHUmOFV+V+NLVWGmaubQWuZ2AHGWa2bWbXUUbabcaYY1a9ZcFPJNDIboZhKVJQNMFaYiV+IvcPIvbvcSXUN9YlXZAfZUYtADbab7bYbZYqa6QMZZcCZ+KID4bEDHDDZiDDNMcLFaaNcQbwWqOFcPWrbPXYYoADYvZSGWb7b8cecgZ5MqcjabZcLCEnbXZiE3blErDDYicMcMVWcOOHbKbyWqcUYkc4UpABWHX0caAPcebYAYYIchcBdFbxMvAVSQXFIkNeQ6dOJQW7bqdRFXbJaqbMWqcVb1cZbWYbc/UUAgUUAPZWZXPRY3NLa/AUb8OPErX6SLEPEmJNXndydzYiFWGCdVbIbzdYc3awACbaX0azdgB2AjAYb/RYeGV9eIOJVrSQHuDrcMO9eRAWFYF6KHFOATSAcKdWdVczdYMbedc4J1TFd9dgAaekAiWIdlW1OGaqE1eLDEHGfOeyFeNRGhNLE0FVdSdUbJVXc2Zuc5Agd9V0fIAhAYeEYLUpa9acMAeKbZKXe7ZdY6EPGhFuY5JPbMc0fcfdffZLdbfDcYYvWxflAhenIGGebgOGa/ASb8AYbqctMAdxMvLxfXRiEwdScxbvf8aOcWaxfDfHWygDflbafocAW1dnOKdrF2fWe1OJNtUlEMd1V+gWGEGmcOXVabOGgabzdZYAYoIyAiADggfIazgGW0gnOGW7DsdJWSfcXSNMWSW7QxXlOFMuFYgvg3g4g5cRg8fBdaPRc6fHWIgEfEglbddmcRW7URAYhYbwf1VQVgbLcKbNIvVXSAg2Wrhag4g6cUfBWuADbWSQX0b8AjeucZYJYLYEY3OHLxAObXhsczbwcSVQXSYiGhhccyc0cPh6XVfNeXb0eeHaYthFaVZ2Hoc/gkgmZ8fNF2AMgMBlVHSAcSdThxcuaNbvNGXTicWDidALBlAUN8gdPUZPYxZUAab6YuBISQWyYKY1NJY4XSALiOAYARLlh3izbvi1gSExhNhZGmYki8WDN4a9iOVacUjCIJYxbUbbbXZyfIaXcjg6XRSAjTjAiacRjZiUNMFsYiVQj3IvWsNJjiGaGBAVVag3edf/ABYqfHbViBZSaVb6IscBcRhwhRHoVNVTfrV+VjGBeXgUgPgydFhZV8kCN4AGZghtcOkJdbjGjHiDdga1ZQbbbeOwNJizAJALAPAVAMfAY2jPg6kckeSAGBX7dRj/OFjifAYkGAcCcTbPWvjGZzjGa1iAb4X0H5UqjjV9buOFIUbOc3lbcRgKj5LxNcJPFubuXAStedlhjjjYjBOCkdlSlXiBlVYxYtUqAEk5ahNtcQHHjiOklKhbcQcRYPlGAOGEFWjdAJTmAKN4ZvUpmClBizb6AOZ1bZl1kxbUZ0deYbZ7GaAUl9kAV9kBN4V7h6e/abhxdQATAOFVV5hRZUF3Zva7WDXqjdAOZUahGwlXdjbVkvZUekAPbfk3INAOALeckDAGARcUmFe/jQNMmvbrmudxWUFtm6APALgdZMmrgvANm7jBAGmaYqa3eiFHB2APaaZbnKYBAIm6AMlAj4h9abgQdzEOTIFsnXk6APAOheYBN0l9a2AON8NOG1bSfGeicYnCnpjhabNOfAfBk6AOXUcRHMbvcQZ+FZYREzASm7VgVQoeAPOtmCX+mQmCAIn8n9l+IEXVb6eBbZazjJBfAVlbg4mBYmAGm6AOg5lwgKhPFaEmeVSLZUAUlEVgnwkaG1nboAo6nhOGibnjnlTFc/d+ekAVi7o4Y2AMahMkj4iTj6SALCmJPjiWARZ2nIFtGApGXVGgAUokY2jSn9pdpqc0njZ1cYhim/fkBIAUhao4pMYAo6nIpfkWXRGCbrPjpCcKiNZykHbuWmGgm7lhnZF3WTmxOFALa2TxiEm/noBfp+oRonN+okm3qEGgANahahVfkeFRjVqKPjaMW7ZyoEibAJnZAPASAJYBn8nxWPk5hwAKaUbarEnlp8Ajo8WsYBGykDOCmPAIpco7qrGWFabqqwrXmKXRoeNtnJAJAMq0rKAGmzoAmrhwjIbZeBnlhDBIARkmoAALWDcUFwNJiuqqqqlXEmnTExrXahqKGEjdS6r2ASlmrNXpZuAFIvVQb6iBAhpTekrwjiq7olsINFSLFxrRnTLlr9rXscAOiuqxO3bvnZVaoQVTY2IEn/X/cCAMaUAfjLZ2rrAjqBZLWrh5rQLtqoExLlqwDtrXNirYmwWSk5sDspOkavoAsIoqoMhiZSfHbXowAgpwYlUlHMmpGgjVs7eRqKFdeRs/mumKXjf1ectHtkZLAJa2jJl0qfAhjLAfd6rvLCoFpttXPjAUYbDstZDutds/plVfh3bNqitlZMfgTgrfkvd+d8fItSYmh8frjQePPjahEKNit3EKE2t1NifafXrdXVpasTtIfBINlcq4nldgileAAbn/uOhcMAs+tcAHAOt6s9aHNiH3f2g2mnp/kDg9mCk/AFGlpqrfl2WHsOggn9naomtInPGgGUAHscs9uYFdFdZfs/e7g2WnfWg8ZbNtZLu7sJAGAIa2TFb4MhGXZ0nIsmYBvLNLmXmvfUtcE2EQZiE5vwgxVgn6vWh1F1szu+Y3Ivu/a3cYHSKqwEJTltmEbwgReyvxvSEocHvTs7r6FVcMLxFvATsSrkrNN4vihFL8N2J7JTHemDhcqIGFt7DucpwoE5dMmXDHMCElr+exXnJQbOtIudmQnvbWoLS4wfMgHOJlG5sQjjh1AQXjbLsbE2blDsErdNwrZgIZAHxKxPMVt8NBtgFakrYlo2oQpSfib4R6xgw9Z8FtmqOGmsr7tbDtuxkGvywuxLDvFdwuwwuRJQbuNvXTlgomi7n8xewDwfw9bPnyc1iUtYwMxqHjxxE5uxwNDtY+DsYsn5l+o9XRcRa9mmV8vhoMZ3T6xfT6ADi8kjj5hxLlwqxuxxwtxsvScHxsb4miqMe/GgWSXRnJNGbOg4ehAgm/sxcYYbWDyfidmUlCXRjVylZhxPDHnlypyNyrxueQsbLtxmqpe6ahitMeoYxdxew6AjYqqhKozBGAv3FWsbzLzMbmakxLzMtcmvV5qpqwwRr2AOpHWSy4oLqfrrZUFyyiv3qIzwyqzlzpzGkGwuv0GEqrzgW7uXvSr5zrV5z0jueB0QAgoEhwgUFYzwuSzFwPzlEopBpljcGggvgUJQJQlFFwmvVfF2LCXRYbtsjGnDGBqHzi0Xykr90YuTZgyNOLEQxPDs0jHGxkiUtCj3mEcQg5hbidmEzYfioMCJjdzDmHcvV5xGXkhySLe5hyzviUGAWnGbnPvguOic1hicozz1fIpeljpqlFNWldizyykWgUqHXoFZ0wh4xmnPIEmF1i16fr1keiy7Ahq6uriacO1313lwpqxFxGnWn70wk42Fib1GkAmkhbkcm6zbzaBfAbWojdoYvL2enPu/kVWlXoYPwVO4WSGmpq2P2rj3kclm1M1LtrrIyzkWh4j+1sbwh8oWf62piVFbOJe6zyV52d2imFdT2ExFODqvzaRmcc1/AYX6FXgU1w3TxkGAzgNRlp1uFvV+MeqIEveObqe50VkWdU3eGAg2lpzBphtYWbAUZyfksxNizUfxeXLCrczC3T36FXqte6uQpCNdPGGCAThPqYNVWSmL1r3Xzg0wlFFRrXZyggUaAkPnAVqKdQcK0kphaqXkwU0j3is/DDNet4HG1Xmwiy0Hhx4N1qhSzVGDlmuxHGt7PmE+B+yOeQqLs6wTpi1Q4YFbX7FSLWGGLXuTELsfPvW7qsNVSANVe74fEMlmjcW7uxF2ePzowPuXYRtYwTcvpjFYF15VfUXBs/MUK3ZpDDmuFMTIFPVfiV3KASr6dy5GExv4qpAWj80ZzG04uW46xXzV1q0w2+S6vSFMZhEAA0ZgFM5q065IqImKrWaMFRr64OANEmLxmut8znv0xyteX6HGjRFwFsqsjzrWKUKVCUKvJCA1JoJCAV4mFQpDmt1z4dTIF1TI4yyLv0EP0DzNOLx050hSththePEM6rblKTE7EACSCsFf4WaFod4Aao5A0jJQFrATAVfaO9DvtdEHv006uWsgFPqurVxUJACzCSKSWaM+6M7c7sqxY6GEmKX7O5qMt1wwvSDr67yMt1tafU6F6HCUFgA7WfCnxsErKt08LovQSMORe44PlGOMaGVrzKdMzHu08K8KwOIWC9G57K8EBnMPbnEAEpwrdNK35E8RaeIk6DSMDIIV0Czlcoak8ybm8CLiEj"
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
            table.insert(ui.art.live,asset)
        else
            if image then image:Destroy() end
            if asset then pcall(function() asset:Destroy() end) end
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
    end
    local started=os.clock()
    local renderConnection
    renderConnection=RunService.RenderStepped:Connect(function()
        if not box.Parent then renderConnection:Disconnect(); return end
        ringGradient.Rotation=((os.clock()-started)*144)%360
    end)
    gui.Destroying:Connect(function()
        renderConnection:Disconnect()
        scaleConnection:Disconnect()
    end)
    ui.tween(logo,0.22,{GroupTransparency=0},"loadingLogo")
    ui.tween(logoScale,0.26,{Scale=1},"loadingLogoScale")
    ui.tween(ringScale,0.26,{Scale=1},"loadingRingScale")
    ui.tween(ringStroke,0.22,{Transparency=0.05},"loadingRing")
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
ui.subtitle=label("3.243",52,28,230,13,9,Color3.fromRGB(144,144,151))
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
ui.combatPage=makePage("Combat")
ui.volversPage=makePage("Volvers")
ui.othersPage=makePage("Others")
ui.surface(ui.combatPage,0,0,464,286,nil,10,true)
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
        cfg.arrow=label("▼",152,0,26,32,11,muted,cfg.profile)
        cfg.arrow.TextXAlignment=Enum.TextXAlignment.Center
        cfg.arrow.ZIndex=7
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
            cfg.arrow.Text=open and "▲" or "▼"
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
    local handle={}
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
                local floating=ui.combatFloatingWindow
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
    function ui.notifyCourse(name,message,success,overrideColor,preview)
        if closed or (ui.preferences.alertsOnly and not preview and (success or overrideColor)) then return end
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
        return math.max(0, savedElapsed + now() - recordStart)
    elseif mode == "replay" then
        return math.min(clock, math.max(0, now() - replayStart))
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
    local velocity = vec(root.AssemblyLinearVelocity)
    local animations = {}
    local animator = hum:FindFirstChildOfClass("Animator")
    if animator then
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            local animation = track.Animation
            if animation then
                animations[#animations+1] = {Name=track.Name, Id=animation.AnimationId, Time=track.TimePosition, Weight=track.WeightCurrent, Speed=track.Speed, Priority=track.Priority.Name, Looped=track.Looped}
            end
        end
    end
    return {
        t=t, time=t, position=vec(root.Position), rotation=pose, CCFrame=pose,
        velocity=velocity, VVelocity=velocity, angularVelocity=vec(root.AssemblyAngularVelocity),
        CCameraCFrame=camera and cf(camera.CFrame) or {}, animations=animations, jointPose=capturePose(),
        speed=hum.WalkSpeed, state=hum:GetState().Name, floor=hum.FloorMaterial.Name,
        grounded=hum.FloorMaterial~=Enum.Material.Air, air=hum.FloorMaterial==Enum.Material.Air,
        jumpPower=hum.JumpPower, jumpHeight=hum.JumpHeight, useJumpPower=hum.UseJumpPower,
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
-- [JM-DOC] Encerra o estado de animação da retomada.
function ui.stopResumeAnimation()
    local transition=ui.resumeAnimation
    if not transition then return end
    ui.resumeAnimation=nil
    for _,item in ipairs(transition.tracks) do
        pcall(function() item.track:Stop(0) end)
        pcall(function() item.track:Destroy() end)
        if item.asset then item.asset:Destroy() end
    end
end
-- [JM-DOC] Prepara os dados de animação para a retomada.
function ui.prepareResumeAnimation(frame)
    ui.stopResumeAnimation()
    if not validCharacter() then return end
    local transition={character=root.Parent,frame=frame,joints=collectJoints(root.Parent),tracks={},started=nil,fadeStarted=false}
    ui.resumeAnimation=transition
    local animator=hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    for _,a in pairs(animationKeys(frame)) do
        local weight=math.clamp(tonumber(a.Weight) or 1,0,1)
        if weight>0.001 then
            local asset=Instance.new("Animation")
            asset.AnimationId=a.Id
            local ok,track=pcall(function() return animator:LoadAnimation(asset) end)
            if ok and track then
                local item={asset=asset,track=track,data=a,weight=weight,ready=false}
                transition.tracks[#transition.tracks+1]=item
                pcall(function()
                    if a.Priority and Enum.AnimationPriority[a.Priority] then track.Priority=Enum.AnimationPriority[a.Priority] end
                    track.Looped=a.Looped==true
                    track:Play(0,weight,0)
                    if track.Length>0 then
                        track.TimePosition=math.clamp(tonumber(a.Time) or 0,0,math.max(0,track.Length-0.0001))
                        item.ready=true
                    end
                end)
            else
                asset:Destroy()
            end
        end
    end
end
-- [JM-DOC] Inicia o estado visual de retomada.
function ui.startResumeAnimation()
    local transition=ui.resumeAnimation
    if not transition then return end
    transition.started=now()
    for _,item in ipairs(transition.tracks) do
        pcall(function()
            local track,a=item.track,item.data
            if track.Length>0 then
                if not track.IsPlaying then track:Play(0,item.weight,0) end
                track.TimePosition=math.clamp(tonumber(a.Time) or 0,0,math.max(0,track.Length-0.0001))
                track:AdjustSpeed(tonumber(a.Speed) or 1)
                item.ready=true
            end
        end)
    end
end
-- [JM-DOC] Atualiza a animação de retomada.
function ui.updateResumeAnimation()
    local transition=ui.resumeAnimation
    if not transition then return end
    if not validCharacter() or root.Parent~=transition.character or (mode~="record" and not (mode=="paused" and ui.tasResume)) then
        ui.stopResumeAnimation()
        return
    end
    if not transition.started then
        for _,item in ipairs(transition.tracks) do
            if not item.ready then
                pcall(function()
                    if item.track.Length>0 then
                        item.track.TimePosition=math.clamp(tonumber(item.data.Time) or 0,0,math.max(0,item.track.Length-0.0001))
                        item.ready=true
                    end
                end)
            end
        end
        return
    end
    local elapsedTime=now()-transition.started
    if elapsedTime>=0.7 then
        ui.stopResumeAnimation()
        return
    end
    for _,item in ipairs(transition.tracks) do
        if not item.ready and elapsedTime<0.25 then
            pcall(function()
                local track,a=item.track,item.data
                if track.Length>0 then
                    if not track.IsPlaying then track:Play(0,item.weight,0) end
                    track.TimePosition=math.clamp((tonumber(a.Time) or 0)+elapsedTime*(tonumber(a.Speed) or 1),0,math.max(0,track.Length-0.0001))
                    track:AdjustSpeed(tonumber(a.Speed) or 1)
                    item.ready=true
                end
            end)
        end
    end
    if elapsedTime>=0.25 and not transition.fadeStarted then
        transition.fadeStarted=true
        for _,item in ipairs(transition.tracks) do
            pcall(function() item.track:Stop(0.35) end)
        end
    end
    if elapsedTime<0.30 then
        local alpha=math.clamp(elapsedTime/0.30,0,1)
        alpha=alpha*alpha*(3-2*alpha)
        for key,transform in pairs(transition.frame.jointPose or {}) do
            local joint=transition.joints[key]
            if joint and joint.Parent then
                joint.Transform=cframe(transform):Lerp(joint.Transform,alpha)
            end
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
local function applyAnimations(f)
    local session = animSession
    if not session then return 0, 0 end
    if session.kind == "joint_pose" then
        session.target = f.jointPose or {}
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
            local ok = pcall(function() joint.Transform = cframe(transform) end)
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
local function endAnimations()
    local session = animSession
    animSession = nil
    if not session then return end
    if session.kind == "joint_pose" then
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
    endAnimations()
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
    if mode=="record" and validCharacter() then appendFrame(elapsed()) end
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
    setStatus("Gravando")
    update()
end
-- [JM-DOC] Pausa a sessão de gravação.
local function pauseRecord()
    if mode ~= "record" or not validCharacter() then return end
    appendFrame(elapsed())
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
        return "Vá até o fantasma em A e toque em Gravar A–B."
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
function ui.nearTasGhost(frame)
    if not frame then return false,"Grave um percurso","empty" end
    local char=player.Character
    local r=char and char:FindFirstChild("HumanoidRootPart")
    local h=char and char:FindFirstChildOfClass("Humanoid")
    if not r or not h or h.Health<=0 then return false,"Personagem indisponível","character" end
    if r.Anchored then return false,"Personagem pausado","anchored" end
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
    local guard={humanoid=hum,root=root,jumpEnabled=hum:GetStateEnabled(Enum.HumanoidStateType.Jumping),started=now(),landedFrames=0}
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
    hum.Jump=false
    local grounded=hum.FloorMaterial~=Enum.Material.Air and (humanoidState==Enum.HumanoidStateType.Landed or humanoidState==Enum.HumanoidStateType.Running or humanoidState==Enum.HumanoidStateType.RunningNoPhysics) and root.AssemblyLinearVelocity.Y<=1
    if grounded and now()-guard.started>=0.08 then
        guard.landedFrames+=1
    else
        guard.landedFrames=0
    end
    if guard.landedFrames>=2 then ui.clearResumeJumpGuard() end
end
function ui.cancelTasResume(reason)
    local state=ui.tasResume
    if not state then return end
    ui.tasResume=nil
    if state.number then state.number:Destroy() end
    if state.humanoid and state.humanoid.Parent then
        state.humanoid.AutoRotate=state.autoRotate
        state.humanoid:Move(Vector3.zero,false)
        state.humanoid.Jump=false
    end
    if state.holding then
        ui.tasHeldFrame=nil
        ui.tasHeldJoints=nil
        if state.committed and not reason and mode=="record" and validCharacter() and root==state.root then
            local velocity=v3(state.frame.velocity or state.frame.VVelocity)
            local angular=v3(state.frame.angularVelocity)
            ui.armResumeJumpGuard(state.frame)
            unfreeze(velocity,angular)
            if ui.resumeJumpGuard then
                hum:ChangeState(Enum.HumanoidStateType.Freefall)
                hum.Jump=false
                root.AssemblyLinearVelocity=velocity
                root.AssemblyAngularVelocity=angular
            end
        else
            unfreeze(Vector3.zero,Vector3.zero)
        end
    end
    if mode~="record" then ui.stopResumeAnimation() end
    if state.replay and mode=="countdown" then
        endAnimations()
        mode="idle"
        if not closed and validCharacter() then showMarker() end
    end
    if reason and not closed then
        if state.holding and mode=="paused" and validCharacter() and frames[state.index]==state.frame and ui.showTimelinePreview then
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
    local ready,reason=ui.nearTasGhost(frame)
    if not ready then setStatus(reason); return end
    local pose=cframe(frame.CCFrame)
    local state={index=index,frame=frame,goal=pose.Position,pose=pose,root=root,humanoid=hum,autoRotate=hum.AutoRotate,replay=replay==true}
    ui.tasResume=state
    if replay then mode="countdown" end
    hum.AutoRotate=false
    hum:Move(Vector3.zero,false)
    hum.Jump=false
    ui.tickTasResume(now())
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
        local remaining=state.ends-t
        if remaining>0 then
            local digit=tostring(math.max(1,math.ceil(remaining)))
            if state.number.Text~=digit then state.number.Text=digit end
            hum.Jump=false
            return
        end
        state.number.Text="PREPARANDO"
        state.number.TextSize=30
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
            setStatus("Gravando")
            update()
        end
        return
    end
    local ready,reason=ui.nearTasGhost(state.frame)
    if not ready then ui.cancelTasResume(reason); return end
    freeze()
    state.holding=true
    applyFrame(state.frame)
    if state.replay then
        beginAnimations()
        applyAnimations(state.frame)
        clearMarker()
    else
        ui.prepareResumeAnimation(state.frame)
    end
    freezeVelocity=Vector3.zero
    freezeAngular=Vector3.zero
    root.AssemblyLinearVelocity=Vector3.zero
    root.AssemblyAngularVelocity=Vector3.zero
    local number=Instance.new("TextLabel",gui)
    number.Name="TASResumeCountdown"
    number.AnchorPoint=Vector2.new(0.5,0.5)
    number.Position=UDim2.fromScale(0.5,0.44)
    number.Size=UDim2.fromOffset(210,170)
    number.BackgroundTransparency=1
    number.Text="3"
    number.TextColor3=Color3.fromRGB(250,250,252)
    number.TextStrokeColor3=Color3.fromRGB(12,12,14)
    number.TextStrokeTransparency=0.25
    number.Font=Enum.Font.GothamBlack
    number.TextSize=132
    number.ZIndex=90
    number.Active=false
    state.number=number
    if ui.stopTimelinePreview then ui.stopTimelinePreview() end
    state.ends=now()+3
    setStatus(state.replay and "Preparando reprodução | 3 segundos" or "Preparando retomada | 3 segundos")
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
            local shift=approach and approach.groundShift(placed)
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
    -- [JM-DOC] Inicia a prévia visual da gravação.
    function ui.startGhost(speed,previewIndex,clipA,clipB)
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
        local item={model=ghost,index=first+1,started=os.clock(),speed=speed,preview=previewIndex~=nil,draw=draw,run=run,playMode=mode}
        local ok,err=pcall(draw,run[previewIndex or first])
        if not ok then ghost:Destroy(); warn("[TAS Ghost] "..tostring(err)); return false,"Falha ao montar a pose." end
        ghost.Parent=ui.worldVisuals
        state=item
        if item.preview then
            return true,"Prévia visual da timeline."
        end
        ui.ghostActive=true
        ui.ghostElapsed=run[first].t
        item.connection=RunService.RenderStepped:Connect(function()
            if closed or state~=item or frames~=run or mode~=item.playMode or ui.tasResume or not ghost.Parent then
                if state==item then ui.stopGhost(true) end
                return
            end
            local t=math.min(run[last].t,run[first].t+(os.clock()-item.started)*item.speed)
            ui.ghostElapsed=t
            local target
            while item.index<=last and run[item.index].t<=t do
                target=run[item.index]
                item.index=item.index+1
            end
            if target then
                local success,problem=pcall(draw,target)
                if not success then
                    warn("[TAS Ghost] "..tostring(problem))
                    ui.stopGhost(true)
                    if item.playMode=="paused" and mode=="paused" and not ui.tasResume then ui.showTimelinePreview(ui.tasCursor or #frames) end
                    ui.notifyCourse("Fantasma","Falha na prévia visual.",false)
                    return
                end
            end
            if item.index>last then
                ui.stopGhost(true)
                if item.playMode=="paused" and mode=="paused" and not ui.tasResume then ui.showTimelinePreview(ui.tasCursor or #frames) end
                ui.notifyCourse("Fantasma","Prévia concluída.",true)
            end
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
    if ui.stopHitbox then ui.stopHitbox() end
    if ui.stopReloadIndicators then ui.stopReloadIndicators() end
    if ui.flushNotes then ui.flushNotes() end
    if ui.flushPreferences then ui.flushPreferences() end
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
    local pages={Home=ui.homePage,Parkour=parkourPage,Parkours=ui.parkourPage,Exercicios=exercisePage,Settings=ui.preferencesPage,Optimization=ui.optimizationPage,Combat=ui.combatPage,Volvers=ui.volversPage,Others=ui.othersPage}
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
    local tabInfo={{ui.homeTab,"Home"},{parkourTab,"Parkour"},{ui.parkoursTab,"Parkours"},{exerciseTab,"Exercicios"},{ui.combatTab,"Combat"},{ui.volversTab,"Volvers"},{ui.optimizationTab,"Optimization"},{ui.othersTab,"Others"},{ui.settingsTab,"Settings"}}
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
ui.combatTab=nav("Combate",198,"Combat")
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
    local row=ui.surface(ui.othersList,0,188,464,44,nil,10,true)
    row.Name="NotesRow"
    label("Bloco de notas",14,7,270,29,13,nil,row).Font=Enum.Font.GothamBold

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
    button("Abrir",366,8,84,28,function()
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
    local page=ui.surface(ui.othersList,0,242,464,44,nil,10,true)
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
    label("Freecam",14,7,260,29,13,nil,page).Font=Enum.Font.GothamBold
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
end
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
do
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
            local ready,reason=ui.nearTasGhost(frames[segment.a])
            return ready and "Gravar A–B troca só o trecho marcado." or ("Vá até A • "..reason)
        end
        if segment.a then return "Avance até uma parte reta e marque B para preservar o final." end
        return "Escolha A e B para trocar um trecho ou grave daqui até o fim."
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
            field.Position=UDim2.fromOffset(14,advancedIdle and 201 or 163)
            save.Position=UDim2.fromOffset(210,advancedIdle and 201 or 163)
            local full=editing and not take and mode=="paused"
            for _,b in ipairs({checkpoint,restore,deleteCheckpoint,undo,redo,tools.markA,tools.markB,tools.clear}) do b.Visible=full end
            for _,b in ipairs(tools.seek) do b.Visible=full end
            timeline.Visible=editing and (not take or take.join~=nil)
            timelineInfo.Visible=timeline.Visible
            auditButton.Visible=showAudit
            local hintY=full and 310 or take and (take.join and 137 or 98) or editing and 171 or advancedIdle and 173 or 135
            hint.Position=UDim2.fromOffset(14,hintY)
            reproduce.Visible=not editing
            ghostButton.Visible=not editing or full
            ghostButton.Position=UDim2.fromOffset(full and 14 or 156,full and 277 or 100)
            local sharedRow=full or showAudit
            orientationButton.Visible=ui.tasAdvanced and not take
            orientationButton.Position=UDim2.fromOffset(sharedRow and 156 or 14,full and 277 or 137)
            orientationButton.Size=UDim2.fromOffset(sharedRow and 136 or 278,29)
            targetSize=UDim2.fromOffset(306,14+(editing and (hintY+33) or advancedIdle and (review and 242 or 204) or review and 204 or 164))
            sizeDock()
            if not minimized and not transitioning then
                dockTween(dock,0.23,{Size=targetSize},"tasDockSize").Completed:Once(function() clampDock() end)
            end
        end
        local t=ui.ghostActive and ui.ghostElapsed or elapsed()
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
        if paused and editing then
            if segment.b then pause.Text="Gravar A–B"
            elseif segment.a then pause.Text="De A ao fim"
            elseif cursor<#frames then pause.Text="Daqui ao fim" end
        end
        if ui.tasResume then pause.Text="Cancelar" end
        finish.Text="Finalizar"
        enable(undo,editReady and #ui.tasHistory.undo>0)
        enable(redo,editReady and #ui.tasHistory.redo>0)
        enable(checkpoint,editReady)
        enable(restore,editReady and #savestates>0)
        enable(deleteCheckpoint,editReady and #savestates>0)
        checkpoint.Text="Marco ("..#savestates..")"
        timeline.Active=editReady and #frames>1
        timelineInfo.Text=string.format("TIMELINE   %.2f / %.2fs",clock,#frames>0 and frames[#frames].t or 0)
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
        enable(pause,canEdit or ((record or paused) and not exporting and not ui.ghostActive))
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
        ghostButton.Text=ui.ghostActive and "Parar prévia" or segment.b and "Ver trecho" or "Fantasma"
        enable(reproduce,not exporting and not ui.ghostActive and ((ownReplay and busy) or (mode=="idle" and #frames>=2 and ready)))
        enable(ghostButton,not exporting and not ui.tasResume and #frames>=2 and (mode=="idle" or (editing and paused)))
        enable(close,not capture and not exporting and not ownReplay)
        enable(save,review and not exporting and not ui.ghostActive)
        save.Text=exporting and "Salvando..." or "Salvar"
        local color=record and Color3.fromRGB(245,94,100) or paused and Color3.fromRGB(240,189,94) or review and Color3.fromRGB(119,221,149) or Color3.fromRGB(139,139,149)
        dot.BackgroundColor3=color
        if ui.tasResume then hint.Text=status.Text
        elseif ui.tasStartPending then hint.Text="Verificando posição inicial..."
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
            local ok,reason=ui.startGhost(1,nil,segment.a,last)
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
        if ui.ghostActive then return end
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
-- [JM-DOC] [JM-28] COMBATE: UNIVERSAL TOOLS INTEGRADO
-- [JM-DOC] Implementação integral das funções Main + Visuals do arquivo fornecido.
-- [JM-DOC] Usa interface Jamerson, sem Modal remota e sem Drawing externo.
-- [JM-DOC] =============================================================
local combatOK,combatErr=xpcall(function()
do
    local page=ui.combatPage
    local UIS=game:GetService("UserInputService")
    local GuiService=game:GetService("GuiService")
    local HttpService=game:GetService("HttpService")
    local renderName="JamersonUniversalCombat_"..HttpService:GenerateGUID(false)
    local S={
        Hitbox=false,
        HitboxIndividual=ui.preferences.combatHitboxIndividual,
        HitboxPlayer=nil, -- A seleção de jogador vale apenas para a sessão atual.
        HitboxSize=ui.preferences.combatHitboxSize,
        HitboxVisuals=ui.preferences.combatHitboxVisuals,
        PlayerOverlay=ui.preferences.combatOverlay,
        Aimbot=ui.preferences.combatAimbot,
        ClearSight=ui.preferences.combatClearSight,
        Nearest=ui.preferences.combatNearest,
        IgnoreTeam=ui.preferences.combatIgnoreTeam,
        AimbotMode=ui.preferences.combatMode=="Toggle" and "Toggle" or "Hold",
        AimbotActive=false,
        AimPart="Head",
        AimKey=Enum.UserInputType.MouseButton2,
        MaxRange=ui.preferences.combatMaxRange,
        TrackingFactor=ui.preferences.combatTrackingTenths/10,
        SwitchDelay=ui.preferences.combatSwitchDelayTenths/10,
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
        if validParts[ui.preferences.combatPart] then
            S.AimPart=ui.preferences.combatPart
        end
        if ui.preferences.combatKey~="MouseButton2" then
            local ok,key=pcall(function() return Enum.KeyCode[ui.preferences.combatKey] end)
            if ok and key and key~=Enum.KeyCode.Unknown then S.AimKey=key end
        end
        -- Restaurar a escolha somente se o jogador ainda estiver nesta sessão.
        for _,other in ipairs(Players:GetPlayers()) do
            if other~=player and tostring(other.UserId)==ui.preferences.combatSelectedUserId then
                S.SelectedPlayer=other
                break
            end
        end
        if not S.SelectedPlayer then ui.savePreference("combatSelectedUserId","") end
    end
    local R={overlay={},connections={},choices={},toggleRows={},sliders={},shortcutRows={}}
    -- Um jogador neutro não pertence ao time, mesmo que a propriedade Team ainda esteja preenchida.
    function R.canTarget(other)
        if not other or other==player or other.Parent~=Players then return false end
        return not S.IgnoreTeam or player.Neutral or other.Neutral or player.Team==nil or player.Team~=other.Team
    end
    local shortcuts={
        {id="Aimbot",title="Ativar / desativar Aimbot",pref="combatAimToggleKey"},
        {id="PlayerOverlay",title="Ativar / desativar Overlay",pref="combatOverlayToggleKey"},
        {id="Pick",title="Escolher Player",pref="combatPickKey"},
        {id="Nearest",title="Jogador mais perto",pref="combatNearestKey"},
        {id="IgnoreTeam",title="Ignorar time",pref="combatIgnoreTeamKey"},
        {id="Hitbox",title="Ativar / desativar Hitbox",pref="combatHitboxToggleKey",hitbox=true},
        {id="HitboxPanel",title="Mostrar / ocultar painel",pref="combatHitboxPanelKey",hitbox=true},
        {id="HitboxIndividual",title="Jogador individual",pref="combatHitboxIndividualKey",hitbox=true},
        {id="HitboxPlayers",title="Abrir / fechar lista de jogadores",pref="combatHitboxPlayersKey",hitbox=true},
        {id="HitboxNext",title="Próximo jogador",pref="combatHitboxNextKey",hitbox=true},
        {id="HitboxAll",title="Selecionar todos",pref="combatHitboxAllKey",hitbox=true},
        {id="HitboxVisuals",title="Ativar / desativar Visuals",pref="combatHitboxVisualsKey",hitbox=true},
        {id="HitboxPart",title="Próxima parte da hitbox",pref="combatHitboxPartKey",hitbox=true}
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
    local combatContent=Instance.new("Frame",page)
    combatContent.Name="CombatSections"
    combatContent.BackgroundTransparency=1
    combatContent.Size=UDim2.fromScale(1,1)
    local mainHeading=ui.surface(combatContent,2,1,0,36,cardBg,9)
    mainHeading.Name="CombatSectionTabs"
    mainHeading.Size=UDim2.new(1,-5,0,36)
    local function combatScroll(name)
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
        scroll.Parent=combatContent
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
    local scroll=combatScroll("UniversalCombatScroll")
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
            if key=="HitboxVisuals" then
                if closed then return end
                S.HitboxVisuals=not S.HitboxVisuals
                ui.savePreference("combatHitboxVisuals",S.HitboxVisuals)
                R.refresh()
                if notify then ui.notifyCourse("Visuals",S.HitboxVisuals and "Ativado" or "Desativado",S.HitboxVisuals) end
                return
            end
            if key=="Nearest" or key=="IgnoreTeam" then
                if closed then return end
                S[key]=not S[key]
                ui.savePreference(key=="Nearest" and "combatNearest" or "combatIgnoreTeam",S[key])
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
                ui.savePreference("combatAimbot",S[key])
                R.aimFollow=nil
                S.AimbotActive=false
            elseif key=="ClearSight" then
                ui.savePreference("combatClearSight",S[key])
            elseif key=="PlayerOverlay" then
                ui.savePreference("combatOverlay",S[key])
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
                local name=key=="Aimbot" and "Aimbot" or key=="ClearSight" and "Wallcheck" or "Overlay"
                local message=enabled and "Ativado" or "Desativado"
                local color=enabled and Color3.fromRGB(123,245,155) or Color3.fromRGB(245,125,135)
                ui.notifyCourse(name,message,enabled,color)
            end
    end
    local function slider(parent,title,key,minVal,maxVal,step,format)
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
            local ratio=(S[key]-minVal)/(maxVal-minVal)
            if editable then ratio=math.log(S[key]/minVal)/math.log(maxVal/minVal) end
            ratio=math.clamp(ratio,0,1)
            fill.Size=UDim2.fromScale(ratio,1)
            knob.Position=UDim2.fromScale(ratio,0.5)
            valueLabel.Text=format(S[key])
        end
        if editable then
            on(valueLabel.FocusLost,function(_,input)
                if input and input.KeyCode==Enum.KeyCode.Escape then draw(); return end
                if valueLabel.Text==format(S[key]) then return end
                local raw=valueLabel.Text:gsub(",",".")
                local n=tonumber(raw)
                if n and n>0 and n<=maxVal then
                    R.setHitboxSize(n)
                else
                    ui.notifyCourse("Hitbox","Use um tamanho maior que 0 e até 2048.",false)
                end
                draw()
            end)
        end
        local function apply(x)
            if track.AbsoluteSize.X<=0 then return end
            local ratio=math.clamp((x-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
            if editable then
                -- A escala logarítmica reserva mais espaço para ajustes em valores pequenos.
                local n=minVal*(maxVal/minVal)^ratio
                local scale=n<20 and 1/step or 1
                R.setHitboxSize(math.clamp(math.round(n*scale)/scale,minVal,maxVal))
                draw()
                return
            end
            local value=minVal+math.floor(((maxVal-minVal)*ratio)/step+0.5)*step
            S[key]=math.clamp(value,minVal,maxVal)
            if key=="MaxRange" then
                ui.savePreference("combatMaxRange",S[key])
            elseif key=="TrackingFactor" then
                ui.savePreference("combatTrackingTenths",math.round(S[key]*10))
            elseif key=="SwitchDelay" then
                ui.savePreference("combatSwitchDelayTenths",math.round(S[key]*10))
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

    -- [JM-DOC] Muka'z Expander. A aba nativa controla a sessão, a parte e o tamanho.
    do
        local session
        local function removeVisual(record)
            if record.box then
                record.box:Destroy()
                record.box=nil
                record.visualSize=nil
            end
        end
        -- A caixa acompanha a posição, a rotação e o tamanho da parte sem alterar a colisão.
        local function updateVisual(record)
            if not S.HitboxVisuals then
                if record.box then removeVisual(record) end
                return
            end
            if not record.box then
                local box=Instance.new("SelectionBox")
                record.box=box
                box.Name="JamersonHitboxVisual"
                box.Adornee=record.root
                box.Color3=Color3.fromRGB(110,225,255)
                box.Transparency=0.08
                box.SurfaceColor3=Color3.fromRGB(55,143,245)
                box.SurfaceTransparency=0.89
                box.Parent=ui.worldVisuals
            end
            if record.visualSize~=S.HitboxSize then
                record.box.LineThickness=math.clamp(S.HitboxSize*0.006,0.008,0.12)
                record.visualSize=S.HitboxSize
            end
        end
        local function restore(record)
            if not record then return end
            removeVisual(record)
            local root=record.root
            local ok,err=pcall(function()
                root.Size=record.size
                root.Transparency=record.alpha
                root.Color=record.color
                root.Material=record.material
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
            local partName=ui.preferences.combatHitboxPart
            for other,record in pairs(s.players) do
                local included=not S.HitboxIndividual or S.HitboxPlayer==other
                local char=included and other.Character or nil
                -- A troca restaura a parte anterior, mesmo se a nova não existir neste personagem.
                local root=char and char:FindFirstChild(partName)
                if root and not root:IsA("BasePart") then root=nil end
                if record and record.root~=root then
                    restore(record)
                    record=false
                    s.players[other]=false
                end
                if root then
                    if not record then
                        record={root=root,size=root.Size,alpha=root.Transparency,
                            color=root.Color,material=root.Material,collide=root.CanCollide}
                        s.players[other]=record
                    end
                    if root.Size~=s.size then root.Size=s.size end
                    if root.Transparency~=1 then root.Transparency=1 end
                    if root.Color~=s.blue then root.Color=s.blue end
                    if root.Material~=Enum.Material.Neon then root.Material=Enum.Material.Neon end
                    if root.CanCollide then root.CanCollide=false end
                    updateVisual(record)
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
            if not (n>0 and n<=2048) then return end
            S.HitboxSize=n
            if session then session.size=Vector3.new(n,n,n) end
            ui.savePreference("combatHitboxSize",n)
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
                local size=S.HitboxSize
                session={players={},size=Vector3.new(size,size,size),blue=BrickColor.new("Really blue").Color}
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
            if not closed and R.refresh then R.refresh() end
            if S.Hitbox and S.HitboxIndividual and not S.HitboxPlayer then
                R.showHitboxPlayers(true)
                ui.notifyCourse("Hitbox","Escolha um jogador para aplicar a hitbox.",false)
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
        ui.savePreference("combatMode",S.AimbotMode)
        R.aimFollow=nil
        S.AimbotActive=false
        R.refresh()
    end)
    on(toggleBtn.MouseButton1Click,function()
        S.AimbotMode="Toggle"
        ui.savePreference("combatMode",S.AimbotMode)
        R.aimFollow=nil
        S.AimbotActive=false
        R.refresh()
    end)

    local selection=card(2,"SELEÇÃO")
    toggle(selection,"Nearest","Jogador mais perto").Name="CombatNearest"
    toggle(selection,"IgnoreTeam","Ignorar time").Name="CombatIgnoreTeam"
    local choosePlayerBtn=button(selection,"Escolher Player")
    choosePlayerBtn.Name="ChoosePlayerInWorld"
    local playerSelectBtn=button(selection,"Selecionar player: Nenhum  ▼")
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
    local aimPartBtn=button(selection,"Parte: Head  ▼")
    on(aimPartBtn.MouseButton1Click,function()
        S.DropdownOpen=not S.DropdownOpen
        R.refresh()
    end)
    local dropdown=Instance.new("Frame",selection)
    dropdown.Size=UDim2.new(1,0,0,0)
    dropdown.BackgroundTransparency=1
    dropdown.Visible=false
    local aimList=Instance.new("UIListLayout",dropdown)
    aimList.Padding=UDim.new(0,4)
    for _,partName in ipairs({"Head","HumanoidRootPart","UpperTorso","LowerTorso","Torso"}) do
        local choice=button(dropdown,partName)
        choice.Size=UDim2.new(1,0,0,27)
        on(choice.MouseButton1Click,function()
            S.AimPart=partName
            ui.savePreference("combatPart",partName)
            S.DropdownOpen=false
            R.refresh()
        end)
        table.insert(R.choices,choice)
    end
    local tracking=card(3,"RASTREAMENTO")
    toggle(tracking,"ClearSight","Wallcheck").Name="CombatClearSight"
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
        local hitboxPage=combatScroll("HitboxSection")
        local options=card(1,"MUKA'Z EXPANDER",nil,hitboxPage)
        options.Name="HitboxOptions"
        local switch=toggle(options,"Hitbox","Ativar Hitbox")
        switch.Name="HitboxSwitch"
        toggle(options,"HitboxVisuals","Visuals").Name="HitboxVisualsSwitch"
        toggle(options,"HitboxIndividual","Jogador individual").Name="HitboxIndividualSwitch"
        -- Seleção independente da mira. Cada linha existe só enquanto o jogador está no servidor.
        do
            local selector=button(options,"Jogador: Todos  ▼")
            selector.Name="HitboxPlayerDropdown"
            local list=Instance.new("ScrollingFrame",options)
            list.Name="HitboxPlayerList"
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
                selector.Text="Jogador: "..caption..(list.Visible and "  ▲" or "  ▼")
                for target,row in pairs(rows) do
                    local active=(not S.HitboxIndividual and target==false) or target==selected
                    row.Text=(active and "✓  " or "")..label(target)
                    row.BackgroundColor3=active and activeBg or rowBg
                    row.TextColor3=active and Color3.fromRGB(110,225,255) or ink
                end
            end
            function R.showHitboxPlayers(open)
                if open and R.showHitboxParts then R.showHitboxParts(false) end
                list.Visible=open
                if open then list.CanvasPosition=Vector2.new(0,0) end
                paint()
            end
            function R.toggleHitboxPlayers(forceOpen)
                R.showHitboxPlayers(forceOpen or not list.Visible)
                if list.Visible then hitboxPage.CanvasPosition=Vector2.new(0,0) end
            end
            function R.setHitboxSelection(individual,other,notify)
                if other and (not rows[other] or other.Parent~=Players) then return end
                S.HitboxIndividual=individual
                S.HitboxPlayer=individual and other or nil
                ui.savePreference("combatHitboxIndividual",individual)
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
                end
                rows[other]:Destroy()
                rows[other]=nil
                reorder()
                if wasSelected then ui.notifyCourse("Hitbox","O jogador selecionado saiu. Hitbox desligada.",false) end
            end)
            on(selector.Activated,function() R.toggleHitboxPlayers(false) end)
            on(hitboxPage:GetPropertyChangedSignal("Visible"),function()
                if not hitboxPage.Visible then R.showHitboxPlayers(false) end
            end)
        end
        slider(options,"Tamanho (studs)","HitboxSize",0.1,2048,0.1,function(value)
            local digits=string.format("%.6f",value):gsub("0+$",""):gsub("%.$","")
            if digits=="0" and value>0 then return "<0,000001" end
            return (digits:gsub("%.",","))
        end)
        do
            local rows={}
            local toggleList=button(options,"")
            toggleList.Name="HitboxDropdown"
            local list=Instance.new("Frame",options)
            list.Name="HitboxDropdownList"
            list.BackgroundTransparency=1
            list.Size=UDim2.new(1,0,0,0)
            list.AutomaticSize=Enum.AutomaticSize.Y
            local layout=Instance.new("UIListLayout",list)
            layout.SortOrder=Enum.SortOrder.LayoutOrder
            layout.Padding=UDim.new(0,4)
            local function showList(open)
                if open then R.showHitboxPlayers(false) end
                list.Visible=open
                local selected=ui.preferences.combatHitboxPart
                toggleList.Text="Parte da hitbox: "..selected..(open and "  ▲" or "  ▼")
                for name,row in pairs(rows) do
                    row.Text=name..(name==selected and "  ✓" or "")
                    row.BackgroundColor3=name==selected and activeBg or rowBg
                end
            end
            R.showHitboxParts=showList
            function R.nextHitboxPart()
                local index=table.find(ui.hitboxParts,ui.preferences.combatHitboxPart) or 0
                local item=ui.hitboxParts[index%#ui.hitboxParts+1]
                ui.savePreference("combatHitboxPart",item)
                showList(false)
                ui.notifyCourse("Hitbox",item,true)
            end
            for i,item in ipairs(ui.hitboxParts) do
                local row=button(list,item)
                rows[item]=row
                row.Size=UDim2.new(1,0,0,27)
                row.LayoutOrder=i
                on(row.Activated,function()
                    ui.savePreference("combatHitboxPart",item)
                    showList(false)
                end)
            end
            showList(false)
            on(toggleList.Activated,function() showList(not list.Visible) end)
            on(hitboxPage:GetPropertyChangedSignal("Visible"),function()
                if not hitboxPage.Visible then showList(false) end
            end)
        end
        local keysCard=card(5,"TECLAS")
        local hitboxKeys=card(2,"TECLAS",nil,hitboxPage)
        hitboxKeys.Name="HitboxKeys"
        local help="Esc cancela • Backspace limpa"
        local aimHint=text(keysCard,help,22,10,dim,false)
        local hitboxHint=text(hitboxKeys,help,22,10,dim,false)
        R.shortcutHints={}
        for _,entry in ipairs(shortcuts) do
            local id=entry.id
            local hint=entry.hitbox and hitboxHint or aimHint
            local row=button(entry.hitbox and hitboxKeys or keysCard,entry.title)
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
            hitboxHint.Text=help
        end
        local aimTab=button(mainHeading,"Aimbot",true)
        local hitboxTab=button(mainHeading,"Hitbox",true)
        aimTab.Name="AimbotTab"
        hitboxTab.Name="HitboxTab"
        aimTab.Position=UDim2.fromOffset(4,4)
        hitboxTab.Position=UDim2.new(0.5,-13,0,4)
        aimTab.Size=UDim2.new(0.5,-21,0,28)
        hitboxTab.Size=aimTab.Size
        local function chooseSection(hitbox)
            cancelBinding()
            R.hitboxPageOpen=hitbox
            scroll.Visible=not hitbox
            hitboxPage.Visible=hitbox
            aimTab.BackgroundColor3=activeBg
            hitboxTab.BackgroundColor3=activeBg
            aimTab.BackgroundTransparency=hitbox and 1 or 0.14
            hitboxTab.BackgroundTransparency=hitbox and 0.14 or 1
            aimTab.TextColor3=hitbox and dim or ink
            hitboxTab.TextColor3=hitbox and ink or dim
            if hitbox then
                S.PlayerDropdownOpen=false
                S.DropdownOpen=false
                if R.cancelPick then R.cancelPick() end
            end
        end
        R.chooseSection=chooseSection
        on(aimTab.Activated,function() chooseSection(false) end)
        on(hitboxTab.Activated,function() chooseSection(true) end)
        chooseSection(false)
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
    ui.combatFloatingWindow=floating
    local floatingScale=Instance.new("UIScale",floating)
    floatingScale.Scale=ui.scale.Scale
    local floatingTitle=label("COMBATE",14,8,390,24,12,ink,floating)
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
        local t=windowTween(floating,duration or 0.32,{Size=size},"combatFloatingSize",Enum.EasingStyle.Quart,direction)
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
        stopResize()
        dragControl.stop()
        if not value then fitExpandedSize() end
        if minimizeFloating then minimizeFloating.Text=value and "+" or "–" end
        if instant then
            motionToken+=1
            transitioning=false
            for _,channel in ipairs({"combatFloatingSize","combatFloatingBody","combatFloatingFade","combatFloatingBorder","combatFloatingTitle"}) do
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
            windowTween(body,0.25,{Position=normalBodyPos+UDim2.fromOffset(0,12)},"combatFloatingBody")
            animateFloating(compactSize,function()
                body.Visible=false
                separator.Visible=false
            end,0.30,Enum.EasingDirection.InOut)
        else
            body.Position=normalBodyPos+UDim2.fromOffset(0,12)
            body.Visible=true
            separator.Visible=true
            animateFloating(expandedSize,nil,0.34)
            windowTween(body,0.34,{Position=normalBodyPos},"combatFloatingBody")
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
                    ui.tween(line,0.13,{BackgroundTransparency=value and 0.15 or 0.74},"combatGrip_"..x.."_"..y.."_"..i)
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
    local layerOffset=53-combatContent.ZIndex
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
    on(combatContent.DescendantAdded,function(obj)
        if detached then raiseLayer(obj) end
    end)
    on(combatContent.DescendantRemoving,restoreLayer)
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
        local visible=R.hitboxPageOpen and ((detached and floating.Visible and not floatingMinimized)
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
    local function moveBack()
        if not detached or transitioning then return end
        dragControl.stop()
        local function finish()
            detached=false
            for obj in pairs(originalLayers) do restoreLayer(obj) end
            combatContent.Parent=page
            floating.Visible=false
            if edgeMotion then edgeMotion:Pause() end
            setFloatingMinimized(false,true)
            placeholder.Visible=false
        end
        windowTween(body,0.24,{Position=normalBodyPos+UDim2.fromOffset(0,14)},"combatFloatingBody")
        windowTween(floating,0.24,{BackgroundTransparency=1},"combatFloatingFade")
        windowTween(floatingStroke,0.24,{Transparency=1},"combatFloatingBorder")
        windowTween(floatingTitle,0.20,{TextTransparency=1},"combatFloatingTitle")
        animateFloating(UDim2.fromOffset(264,0),finish,0.28,Enum.EasingDirection.InOut)
    end
    local function moveOut()
        if closed or detached or transitioning then return end
        detached=true
        setFloatingMinimized(false,true)
        raiseLayer(combatContent)
        for _,obj in ipairs(combatContent:GetDescendants()) do raiseLayer(obj) end
        combatContent.Parent=body
        placeholder.Visible=true
        floating.Size=compactSize
        body.Position=normalBodyPos+UDim2.fromOffset(0,14)
        floating.BackgroundTransparency=1
        floatingStroke.Transparency=1
        floatingTitle.TextTransparency=1
        floating.Visible=true
        if edgeMotion then edgeMotion:Play() end
        animateFloating(expandedSize,nil,0.36)
        windowTween(body,0.36,{Position=normalBodyPos},"combatFloatingBody")
        windowTween(floating,0.25,{BackgroundTransparency=0.17},"combatFloatingFade")
        windowTween(floatingStroke,0.25,{Transparency=0.12},"combatFloatingBorder")
        windowTween(floatingTitle,0.22,{TextTransparency=0},"combatFloatingTitle")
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
    styleWindowButton(closeFloating,"combatCloseHover")
    styleWindowButton(minimizeFloating,"combatMinHover")
    local popout=button(mainHeading,"",true)
    popout.Name="CombatPopout"
    popout.AnchorPoint=Vector2.new(1,0.5)
    popout.Position=UDim2.new(1,-5,0.5,0)
    popout.Size=UDim2.fromOffset(26,26)
    popout.ZIndex=mainHeading.ZIndex+1
    popout.BackgroundColor3=Color3.fromRGB(40,40,43)
    popout.BackgroundTransparency=1
    on(popout.MouseEnter,function() ui.tween(popout,0.13,{BackgroundTransparency=0.3},"combatPopoutHover") end)
    on(popout.MouseLeave,function() ui.tween(popout,0.13,{BackgroundTransparency=1},"combatPopoutHover") end)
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
            playerSelectBtn.Text="Player: "..S.SelectedPlayer.DisplayName.." (@"..S.SelectedPlayer.Name..")  "..
                (S.PlayerDropdownOpen and "▲" or "▼")
        else
            playerSelectBtn.Text="Selecionar player: Nenhum  "..(S.PlayerDropdownOpen and "▲" or "▼")
        end
        if not S.BindingKey then
            keyBtn.Text="Tecla de mira: "..S.AimKey.Name
        end
        aimPartBtn.Text="Parte da mira: "..S.AimPart.."  "..(S.DropdownOpen and "▲" or "▼")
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
            ui.savePreference("combatNearest",false)
        end
        S.SelectedPlayer=other
        R.aimFollow=nil
        S.AimbotActive=false
        S.LastTarget=nil
        S.PlayerDropdownOpen=false
        ui.savePreference("combatSelectedUserId",tostring(other.UserId))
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
        function R.hasClearSight(camera,own,target,direction)
            -- Atualiza os filtros ao trocar de câmera, de personagem ou de alvo.
            if excluded[1]~=own or excluded[2]~=target or excluded[3]~=camera or excluded[4] then
                table.clear(excluded)
                excluded[1],excluded[2],excluded[3]=own,target,camera
                params.FilterDescendantsInstances=excluded
            end
            for pass=1,8 do
                local hit=workspace:Raycast(camera.CFrame.Position,direction,params)
                if not hit then return true end
                local obj=hit.Instance
                -- Ignora volumes invisíveis. Terreno e paredes visíveis bloqueiam a mira.
                if obj==workspace.Terrain or not obj:IsA("BasePart") or obj.Transparency<1 then
                    return false
                end
                if pass==8 then return false end
                excluded[#excluded+1]=obj
                params.FilterDescendantsInstances=excluded
            end
            return false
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
                R.stateLabel.Text="Wallcheck • Mira pausada por obstáculo"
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
            ui.savePreference("combatSelectedUserId","")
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
            ui.savePreference("combatKey",S.AimKey.Name)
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
end
end,function(err)
    return tostring(err).."\n"..debug.traceback()
end)
if not combatOK then
    warn("[Jamerson v"..ui.version.."] Falha na montagem da aba Combate: "..tostring(combatErr))
    ui.combatInitializationError=combatErr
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
function ui.setupAutoTimer(page,onTimerStarted)
    -- Observa somente a contagem exibida ao jogador; não envia comandos administrativos.
    local autoTimer=false
    local timerValue,lastSeen,pendingStart
    local nextTimerCheck=0
    local candidates,newLabels={},{}
    local scanGeneration=0
    local RETRY_WINDOW=1.5
    local DISPLAY_GAP=0.25
    local function normalized(name)
        return string.lower(name):gsub("[^%w]","")
    end
    local function candidate(obj)
        if not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return false end
        -- Nunca examinar os textos do próprio Jamerson.
        if obj:IsDescendantOf(gui) then return false end
        local node=obj
        local admin=false
        local timer=false
        local hint=false
        while node and node~=playerGui do
            local name=normalized(node.Name)
            if name:find("hdadmin",1,true) or name=="hdgui" then admin=true end
            if name:find("countdown",1,true) or name:find("timer",1,true) then timer=true end
            if name:find("hint",1,true) then hint=true end
            node=node.Parent
        end
        if node==playerGui and admin then
            if timer then return 2 end
            if hint then return 1 end
        end
    end
    local function visibleTimer(obj)
        local node=obj
        while node and node~=playerGui do
            if node:IsA("GuiObject") and not node.Visible then return false end
            if node:IsA("ScreenGui") and not node.Enabled then return false end
            node=node.Parent
        end
        return node==playerGui and obj.AbsoluteSize.X>0 and obj.AbsoluteSize.Y>0
    end
    local function seconds(obj)
        if not visibleTimer(obj) then return nil end
        local t=obj.Text:gsub("<[^>]+>",""):gsub("\194\160"," "):lower():match("^%s*(.-)%s*$")
        local prefix,body=t:match("^([^%d]+)(%d.*)$")
        if prefix and (prefix:find("countdown",1,true) or prefix:find("timer",1,true) or prefix:find("contagem",1,true)) then
            local number=body:match("^(%d+)%s*[%a%s%.!]*$")
            if number then return tonumber(number) end
            t=body
        end
        t=t:gsub("[%.!]+$",""):gsub("%s+$","")
        local m,n=t:match("^(%d+)%s*:%s*(%d%d)$")
        if m and tonumber(n)<60 then return tonumber(m)*60+tonumber(n) end
        local v=t:match("^(%d+)$") or t:match("^(%d+)%s*s$") or t:match("^(%d+)%s*seconds?$") or t:match("^(%d+)%s*segundos?$")
        return v and tonumber(v) or nil
    end
    local function sampleTimer()
        -- O HD Admin pode recriar o texto a cada segundo. Compare a contagem,
        -- não a identidade do TextLabel. Um contador explícito precede um Hint.
        local value,baseline,priority=nil,nil,0
        local sawZero=false
        for obj,info in pairs(candidates) do
            if not obj:IsDescendantOf(playerGui) then
                candidates[obj]=nil
            else
                local v=seconds(obj)
                if v==0 then
                    sawZero=true
                elseif v and (info.priority>priority or info.priority==priority and v>value) then
                    value,baseline,priority=v,info.baseline,info.priority
                end
                info.baseline=nil
            end
        end
        if not value and sawZero then return 0 end
        return value,baseline
    end
    label("Auto Timer",14,246,120,23,12,muted,page)
    local timerStatus=label("",140,246,255,23,10,muted,page)
    -- Indexação inicial única, fatiada em pequenas parcelas para evitar
    -- picos de CPU. DescendantAdded/Removing mantêm o cache depois disso.
    local function seedCandidates(token)
        task.spawn(function()
            local pending=playerGui:GetChildren()
            local cursor=1
            local sliceStart=os.clock()
            local count=0
            while cursor<=#pending do
                if not autoTimer or token~=scanGeneration or closed or not gui.Parent then return end
                local obj=pending[cursor]
                cursor+=1
                if obj~=gui and obj:IsDescendantOf(playerGui) and not obj:IsDescendantOf(gui) then
                    -- Só uma contagem já visível ao indexar é antiga. Textos
                    -- adicionados após ligar o controle são tratados no Heartbeat.
                    if not candidates[obj] and not newLabels[obj] then
                        local priority=candidate(obj)
                        if priority then candidates[obj]={priority=priority,baseline=seconds(obj)} end
                    end
                    for _,child in ipairs(obj:GetChildren()) do pending[#pending+1]=child end
                end
                count+=1
                if count>=96 or os.clock()-sliceStart>=0.001 then
                    RunService.Heartbeat:Wait()
                    count=0
                    sliceStart=os.clock()
                end
            end
        end)
    end
    local setTimerEnabled=ui.parkourSwitch(page,"AutoTimer",246,function(value)
        ui.savePreference("autoTimer",value)
        scanGeneration+=1
        autoTimer=value
        ui.autoTimerEnabled=value
        pendingStart=nil
        timerStatus.Text=value and "Aguardando timer..." or ""
        nextTimerCheck=0
        table.clear(candidates)
        table.clear(newLabels)
        timerValue,lastSeen=nil,nil
        if autoTimer then seedCandidates(scanGeneration) end
    end)
    connect(playerGui.DescendantAdded,function(obj)
        if autoTimer and (obj:IsA("TextLabel") or obj:IsA("TextButton")) and not obj:IsDescendantOf(gui) then
            -- O nome e os pais podem ser configurados depois de Parent.
            newLabels[obj]=0
        end
    end)
    connect(playerGui.DescendantRemoving,function(obj)
        candidates[obj],newLabels[obj]=nil,nil
    end)
    local function checkTimer()
        if not autoTimer or closed or not gui.Parent then return end
        local now=os.clock()
        if now<nextTimerCheck then return end
        nextTimerCheck=now+0.05
        for obj,due in pairs(newLabels) do
            if now>=due then
                local priority=candidate(obj)
                if priority then candidates[obj]={priority=priority} end
                newLabels[obj]=not priority and due==0 and now+0.3 or nil
            end
        end
        local value,baseline=sampleTimer()
        if not value or value<=0 then
            -- Uma troca breve de interface não rearma uma contagem em curso.
            -- O zero explícito, por outro lado, encerra o ciclo imediatamente.
            if not value and lastSeen and now-lastSeen<DISPLAY_GAP then return end
            if timerValue then timerStatus.Text="Aguardando novo timer..." end
            timerValue,lastSeen,pendingStart=nil,nil,nil
            return
        end
        local started=(not timerValue or value>timerValue) and (not baseline or value>baseline)
        timerValue,lastSeen=value,now
        if started then
            pendingStart={deadline=now+RETRY_WINDOW,nextTry=now,character=player.Character}
        end
        local attempt=pendingStart
        if not attempt then return end
        if not attempt.character or player.Character~=attempt.character then
            pendingStart=nil
            timerStatus.Text="Timer cancelado • Personagem alterado"
            return
        end
        if now>attempt.deadline then
            pendingStart=nil
            timerStatus.Text="Não iniciou • "..(attempt.reason or "Não iniciou")
            return
        end
        if ui.tasPrompt or ui.hasDraft() or ui.tasResume then
            pendingStart=nil
            timerStatus.Text="Timer pausado • confira o TAS"
            return
        end
        if now<attempt.nextTry then return end
        -- Consome antes de iniciar. Só falhas transitórias podem rearmar o pedido.
        pendingStart=nil
        local token=scanGeneration
        local ok,reason,retry=onTimerStarted(value,attempt)
        if token~=scanGeneration or closed or not gui.Parent then return end
        if not ok and retry then
            attempt.reason=reason
            attempt.nextTry=now+0.10
            pendingStart=attempt
        end
        timerStatus.Text="Timer "..tostring(value).."s | "..(ok and "Iniciado" or reason or "Não iniciou")
    end
    connect(RunService.Heartbeat,checkTimer)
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
    connect(RunService.Heartbeat,function()
        if not enabled or closed or os.clock()<nextCheck then return end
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
        if slot==lastSlot and id==lastId and os.clock()<retryAt then return end
        lastSlot,lastId=slot,id
        retryAt=os.clock()+1.5
        selectNearest(slot,id)
    end)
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
    local function activateCourse(automatic)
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
        local ok,problem=pcall(play)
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
        -- O timer pode chegar antes do próximo ciclo da Auto Seleção.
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
        -- O último frame marca a duração real do TAS, inclusive as frações de segundo.
        if frames[#frames].t>=timerSeconds+2 then
            return false,"Tempo insuficiente"
        end
        syncSelectedCourse()
        if actionState~="ready" then return false,"Fora do início",actionState=="waiting" end
        activateCourse(true)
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
        if closed or not selected or adjustment.writing then return end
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
    local function updateOrientation()
        if closed or not selected then return end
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
    -- [JM-DOC] Extrai o texto usado na análise do comando.
    local function commandText(raw)
        if type(raw)~="string" then return raw end
        local body=raw:match("^;[hH][A-Za-z]* (.*)$")
        return body or raw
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
    label("Exclamação separada",14,38,380,25,15,nil,page)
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
    local correctCount=label("Corretos: 0",14,68,140,18,12,muted,page)
    local warningCount=label("Suspeitos: 0",160,68,140,18,12,C.warning,page)
    local incorrectCount=label("Incorretos: 0",310,68,140,18,12,muted,page)
    ui.surface(page,14,93,436,1,C.line)
    local logTitle=label("Últimos comandos",14,99,325,20,13,nil,page)
    logTitle.Font=Enum.Font.GothamBold
    local logCount=label("0/30",365,99,85,20,10,muted,page)
    logCount.TextXAlignment=Enum.TextXAlignment.Right
    local list=Instance.new("ScrollingFrame",page)
    list.Name="VerifiedCommandsLog"
    list.Position=UDim2.fromOffset(14,125)
    list.Size=UDim2.fromOffset(436,147)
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
    local empty=label("Nenhum comando verificado.",0,0,425,28,11,muted,list)
    local enabled=false
    local chatAvailable=false
    local counts={good=0,bad=0,warning=0}
    local history,seen,seenOrder={},{},{}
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
    local function appendLog(raw,sender,valid)
        sequence+=1
        local atTop=list.CanvasPosition.Y<=3
        local row=ui.surface(list,0,0,428,48,Color3.fromRGB(33,33,35),7)
        row.Name="VerifiedCommand"
        row.Size=UDim2.new(1,-8,0,48)
        row.LayoutOrder=-sequence
        row.BackgroundTransparency=0.24
        local name=label(sender,9,3,260,18,11,muted,row)
        name.RichText=false
        local status=label(valid=="confusable" and "SUSPEITO" or valid==false and "INCORRETO" or "CORRETO",280,3,137,18,10,valid=="confusable" and C.warning or valid==true and C.good or C.bad,row)
        status.TextXAlignment=Enum.TextXAlignment.Right
        status.Font=Enum.Font.GothamBold
        local command=label(raw,9,23,408,20,12,C.text,row)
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
        if enabled and not chatAvailable then ui.notifyCourse("Volver's","Chat indisponível",false) end
        paintSwitch(toggle,knob,enabled,"volvers")
    end
    connect(toggle.Activated,function() setEnabled(not enabled) end)
    connect(punctuationToggle.Activated,function()
        separated=not separated
        paintSwitch(punctuationToggle,punctuationKnob,separated,"volversSeparated")
    end)
    local chat=game:GetService("TextChatService")
    local chatOk,signal=pcall(function() return chat.MessageReceived end)
    if chatOk and signal then
        chatAvailable=true
        connect(signal,function(message)
            if not enabled or closed or message.Status~=Enum.TextChatMessageStatus.Success then return end
            local channel=message.TextChannel
            if channel and channel.Name:sub(1,11)=="RBXWhisper:" then return end
            local raw=commandText(message.Text)
            local valid=classify(raw)
            if valid==nil then return end
            local id=message.MessageId
            if id and id~="" then
                if seen[id] then return end
                seen[id]=true
                seenOrder[#seenOrder+1]=id
                if #seenOrder>60 then seen[table.remove(seenOrder,1)]=nil end
            end
            if valid=="confusable" then counts.warning+=1 elseif valid==true then counts.good+=1 else counts.bad+=1 end
            correctCount.Text="Corretos: "..counts.good
            warningCount.Text="Suspeitos: "..counts.warning
            incorrectCount.Text="Incorretos: "..counts.bad
            appendLog(raw,senderName(message),valid)
            ui.notifyCourse(valid=="confusable" and "Volver's | Suspeito" or valid==false and "Volver's | Incorreto" or "Volver's | Correto",raw,valid==true,valid=="confusable" and C.warning or nil)
        end)
    end
    connect(gui.Destroying,function()
        enabled=false
        table.clear(history)
        table.clear(seen)
        table.clear(seenOrder)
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
    local nextStopAt=0
    local actualCount=nil
    local counterSource=nil
    local counterCharacter=nil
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
    local startLabel=label("Auto ativar",14,37,320,25,13,nil,exercisePage)
    local startToggle=create("TextButton",exercisePage,{Name="AutoActivateExercise",Text="",Position=UDim2.fromOffset(408,38),Size=UDim2.fromOffset(42,23),BackgroundColor3=C.surface,BorderSizePixel=0,AutoButtonColor=false,Modal=false})
    corner(startToggle,12)
    local startKnob=create("Frame",startToggle,{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(17,17),BackgroundColor3=C.text,BorderSizePixel=0})
    corner(startKnob,9)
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
    local countLabel=label("",310,147,140,22,11,muted,exercisePage)
    countLabel.Visible=false
    countLabel.TextXAlignment=Enum.TextXAlignment.Right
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
        if ui.qteState~=enabled or ui.qteAutoActivate~=autoActivate then
            startToggle.Active=allowed
            startToggle.Interactable=allowed
            startToggle.BackgroundTransparency=allowed and 0 or 0.45
            startLabel.TextColor3=allowed and C.text or muted
            startKnob.BackgroundTransparency=allowed and 0 or 0.6
            ui.tween(startToggle,0.18,{BackgroundColor3=autoActivate and C.text or C.surface},"autoStartToggle")
            ui.tween(startKnob,0.18,{Position=UDim2.fromOffset(autoActivate and 22 or 3,3),BackgroundColor3=autoActivate and C.bg or C.text},"autoStartKnob")
            ui.qteAutoActivate=autoActivate
        end
        ui.qteState=enabled
        delayLabel.Text=tostring(delayMs).." ms"
        sliderFill.Size=UDim2.new(delayMs/2000,0,1,0)
        sliderKnob.Position=UDim2.new(delayMs/2000,0,0.5,0)
        local hasCount=actualCount~=nil and actualCount>0
        countLabel.Visible=hasCount
        exerciseProgress.Visible=hasCount
        if hasCount then
            local shown=tostring(actualCount)
            countLabel.Text=shown.." feitos"
            exerciseProgress.Text=exerciseLimit==0 and (shown.." feitos") or (shown.." / "..tostring(exerciseLimit))
        else
            countLabel.Text=""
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
        ui.art.navText.Exercicios.Text=(enabled or autoActivate) and "Exercícios •" or "Exercícios"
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
            or key=="barras" or key=="barra" or key=="jumpingjacks" or key=="pushups" or key=="pullups"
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
        local a={step="pending",deadline=os.clock()+5,scanAt=0}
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
            event:FireServer("Start","Polichinelos")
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
        if value and value>=0 and value<=999999 then return value,named~=nil end
        return nil
    end
    local function ownBillboard(bill,char)
        if not bill:IsA("BillboardGui") or not bill.Enabled then return false end
        local adornee=bill.Adornee
        if adornee then
            return adornee:IsDescendantOf(char)
        end
        return bill:IsDescendantOf(char)
    end
    local function visibleCounter(obj,bill)
        local p=obj
        while p and p~=bill do
            if p:IsA("GuiObject") and not p.Visible then return false end
            p=p.Parent
        end
        return p==bill and bill.Enabled
    end
    local function namedCounter(obj,bill)
        local p=obj
        while p do
            local name=string.lower(p.Name)
            if isExerciseName(activityKey(name)) or name:find("polichinel",1,true) or name:find("jumpingjack",1,true) or name:find("jumping_jack",1,true) or name:find("exercise",1,true) or name:find("repeti",1,true) or name:find("atividadefisica",1,true) then return true end
            if p==bill then break end
            p=p.Parent
        end
        return false
    end
    local nextCounterSearch=0
    local function readExerciseCounter()
        local char=player.Character
        if char~=counterCharacter then
            counterCharacter=char
            counterSource=nil
            actualCount=nil
            nextCounterSearch=0
        end
        if not char then return nil,"Aguardando personagem" end
        if counterSource then
            local obj,bill=counterSource.obj,counterSource.bill
            if obj.Parent and bill.Parent and ownBillboard(bill,char) and visibleCounter(obj,bill) then
                local value=counterText(obj)
                if value~=nil then return value end
            end
            counterSource=nil
            nextCounterSearch=0
        end
        if os.clock()<nextCounterSearch then return nil,counterReason end
        nextCounterSearch=os.clock()+0.35
        local explicit,plain={},{}
        local seen={}
        local function inspect(bill)
            if seen[bill] or not ownBillboard(bill,char) then return end
            seen[bill]=true
            local caption=false
            local descendants=bill:GetDescendants()
            for _,obj in ipairs(descendants) do
                if obj:IsA("TextLabel") and visibleCounter(obj,bill) and isExerciseName(activityKey(obj.Text)) then
                    caption=true
                    break
                end
            end
            for _,obj in ipairs(descendants) do
                if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and visibleCounter(obj,bill) then
                    local value,tag=counterText(obj)
                    if value~=nil then
                        local entry={obj=obj,bill=bill,value=value}
                        if tag or caption or namedCounter(obj,bill) then explicit[#explicit+1]=entry
                        else plain[#plain+1]=entry end
                    end
                end
            end
        end
        for _,obj in ipairs(char:GetDescendants()) do
            if obj:IsA("BillboardGui") then inspect(obj) end
        end
        for _,obj in ipairs(playerGui:GetDescendants()) do
            if obj:IsA("BillboardGui") then inspect(obj) end
        end
        if #explicit==1 then
            counterSource=explicit[1]
            return counterSource.value
        end
        if #explicit>1 or #plain>1 then return nil,"Mais de um contador possível" end
        if #plain==1 then return nil,"Contador numérico não identificado" end
        return nil,"Aguardando contador do jogo"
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
            counterSource=nil
            actualCount=nil
            nextCounterSearch=0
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
    -- Desativar também funciona para uma atividade iniciada pelo próprio jogo.
    -- Só o botão explícito pede a parada ao servidor.
    local function stopExercise()
        if not alive or not allowed then return end
        disableQTE()
        activation=nil
        releaseHeld()
        disconnectScreen()
        counterSource=nil
        actualCount=nil
        nextCounterSearch=0
        refresh()
        local now=os.clock()
        if now<nextStopAt then return end
        local event=exerciseEvent()
        if not event then
            setStatusQTE("Parada indisponível • Evento ausente")
            return
        end
        nextStopAt=now+0.5
        local ok,err=pcall(function()
            event:FireServer("Stop")
        end)
        if not ok then
            warn("[Exercícios] Parar: "..tostring(err))
            setStatusQTE("Falha ao solicitar parada")
            return
        end
        setStatusQTE("Parada solicitada")
    end
    local stopButton=button("Desativar",14,67,436,27,stopExercise,false,exercisePage)
    stopButton.Name="StopExercise"
    stopButton.Active=allowed
    stopButton.Interactable=allowed
    stopButton.TextColor3=allowed and Color3.fromRGB(255,175,175) or muted
    stopButton.BackgroundColor3=Color3.fromRGB(65,39,42)
    shutdownQTE=function()
        alive=false
        enabled=false
        activation=nil
        generation=generation+1
        releaseHeld()
        disconnectScreen()
    end
    connect(toggle.Activated,function() setEnabled(not enabled) end)
    connect(startToggle.Activated,function() setAutoActivate(not autoActivate) end)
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
        if enabled then
            local value,reason=readExerciseCounter()
            actualCount=value
            counterReason=reason or "Contador identificado"
            refresh()
            checkExerciseLimit()
        end
        if enabled or activation then
            bindScreen(findScreen())
            local selected,record,selectedKey=nil,nil,nil
            local t=os.clock()
            for obj,p in pairs(prompts) do
                local text=obj:FindFirstChild("TextLabel")
                local key=text and text:IsA("TextLabel") and text.Text:match("^%s*([QE])%s*$") or nil
                if key and visible(obj) and visible(text) and text.TextTransparency<1 then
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
connect(RunService.PreSimulation, function(dt)
    if ui.cancelRestrainedCourse and ui.cancelRestrainedCourse() then return end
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
        local ok,captured=pcall(appendFrame,elapsed())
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
        local t = math.min(clock, now()-replayStart)
        local target
        while replayIndex <= #frames and frames[replayIndex].t <= t do
            target = frames[replayIndex]
            replayIndex = replayIndex + 1
        end
        if target then
            local expected = cframe(target.CCFrame)
            if ui.cancelRestrainedCourse and ui.cancelRestrainedCourse() then return end
            root.CFrame = expected
            root.Velocity = v3(target.VVelocity)
            if ui.courseRunning then
                ui.courseMotionSample={root=root,position=root.Position,time=now(),speed=root.AssemblyLinearVelocity.Magnitude,mode="replay"}
            end
            applyAnimations(target)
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
