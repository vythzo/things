local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Stats=game:GetService("Stats")
local HttpService=game:GetService("HttpService")
local Lighting=game:GetService("Lighting")
local player=Players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
local old=playerGui:FindFirstChild("JamersonOptimizationAnalyzer")
if old then old:Destroy() end
local gui=Instance.new("ScreenGui")
gui.Name="JamersonOptimizationAnalyzer"
gui.ResetOnSpawn=false
gui.DisplayOrder=110
gui.Parent=playerGui
local alive,busy=true,false
gui.Destroying:Connect(function() alive=false end)
local fileName="Jamerson_Optimization_Report_"..tostring(os.time())..".json"
local report={schema="JamersonOptimizationReport1",version=1,placeId=game.PlaceId,placeVersion=game.PlaceVersion,createdAt=os.time(),captures={},notes={"Client-visible instances only","Native settings labels are selected manually","Frame timing measured before inventory scan","Object counts are indicators, not measured GPU costs"}}
local function get(fn)
    local ok,value=pcall(fn)
    if ok then return value end
    return nil
end
local function rounded(n)
    if type(n)=="number" and n==n and math.abs(n)<math.huge then return math.floor(n*1000+0.5)/1000 end
end
local function incr(t,key,n)
    t[key]=(t[key] or 0)+(n or 1)
end
local function addAsset(set,value)
    if type(value)=="string" and value~="" then set[value]=true end
end
local function sizeOf(t)
    local n=0
    for _ in pairs(t) do n+=1 end
    return n
end
local function memory()
    local result={totalMB=rounded(get(function() return Stats:GetTotalMemoryUsageMb() end)),luaKB=rounded(get(function() return gcinfo() end))}
    local enabled=get(function() return Stats.MemoryTrackingEnabled end)
    result.categoryTracking=enabled
    if enabled~=false then
        result.categoriesMB={}
        for _,tag in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do
            local mb=rounded(get(function() return Stats:GetMemoryUsageMbForTag(tag) end))
            if mb~=nil then result.categoriesMB[tag.Name]=mb end
        end
    end
    return result
end
local function engine()
    local t={}
    for _,key in ipairs({"InstanceCount","PrimitivesCount","MovingPrimitivesCount","ContactsCount","PhysicsStepTime","RenderCPUFrameTime","RenderGPUFrameTime","FrameTime","HeartbeatTime","DataReceiveKbps","DataSendKbps"}) do
        local v=rounded(get(function() return Stats[key] end))
        if v~=nil then t[key]=v end
    end
    t.pingMS=rounded(get(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end))
    return t
end
local function sample()
    local times,elapsed={},0
    local before=memory()
    local clock=os.clock()
    while alive and elapsed<8 and os.clock()-clock<20 do
        local dt=RunService.RenderStepped:Wait()
        if dt>0 and dt<10 then
            elapsed+=dt
            times[#times+1]=dt*1000
        end
    end
    if not alive or #times==0 then error("Amostra interrompida") end
    table.sort(times)
    local function percentile(p)
        return rounded(times[math.clamp(math.ceil(#times*p),1,#times)])
    end
    local slow=0
    for _,ms in ipairs(times) do if ms>33.333 then slow+=1 end end
    local p99=percentile(0.99)
    return {seconds=rounded(elapsed),frames=#times,averageFPS=rounded(#times/elapsed),medianFrameMS=percentile(0.5),p95FrameMS=percentile(0.95),p99FrameMS=p99,p99EquivalentFPS=p99 and p99>0 and rounded(1000/p99) or nil,framesOver33MS=slow,memoryBefore=before,memoryAfter=memory(),engine=engine()}
end
local function inventory()
    local out={roots={},visual={},materials={},nearby={},geometry={},interfaces={},audio={},lighting={},scripts={},assetCounts={},streaming={},scanErrors=0}
    local assets={textures={},meshes={},images={},sounds={}}
    local cam=workspace.CurrentCamera
    local origin=cam and cam.CFrame.Position
    local function scan(root,rootName)
        local summary={total=0,classes={}}
        out.roots[rootName]=summary
        local list=root:GetDescendants()
        for i,obj in ipairs(list) do
            if not alive then error("Analise interrompida") end
            if not obj:IsDescendantOf(gui) and obj~=gui then
                local ok=pcall(function()
                    local class=obj.ClassName
                    summary.total+=1
                    incr(summary.classes,class)
                    if obj:IsA("BasePart") then
                        incr(out.geometry,"parts")
                        if obj.Anchored then incr(out.geometry,"anchored") else incr(out.geometry,"unanchored") end
                        if obj.CastShadow then incr(out.geometry,"castShadow") end
                        if obj.Transparency>=1 or obj.LocalTransparencyModifier>=1 then incr(out.geometry,"fullyTransparent") end
                        if obj.Reflectance>0 then incr(out.geometry,"reflective") end
                        incr(out.materials,obj.Material.Name)
                        if origin and (obj.Position-origin).Magnitude<=150 then
                            incr(out.nearby,"partsWithin150Studs")
                            if obj.Transparency<1 and obj.LocalTransparencyModifier<1 then incr(out.nearby,"nonTransparentParts") end
                        end
                        if obj:IsA("MeshPart") then
                            incr(out.geometry,"meshParts")
                            addAsset(assets.meshes,obj.MeshId)
                            addAsset(assets.textures,obj.TextureID)
                            incr(out.geometry,"meshFidelity_"..obj.RenderFidelity.Name)
                        end
                    elseif obj:IsA("SpecialMesh") then
                        incr(out.geometry,"specialMeshes")
                        addAsset(assets.meshes,obj.MeshId)
                        addAsset(assets.textures,obj.TextureId)
                    elseif obj:IsA("Decal") or obj:IsA("Texture") then
                        incr(out.visual,class)
                        if obj.Transparency<1 then incr(out.visual,class.."_notTransparent") end
                        addAsset(assets.textures,obj.Texture)
                    elseif obj:IsA("SurfaceAppearance") then
                        incr(out.visual,class)
                        for _,key in ipairs({"ColorMap","NormalMap","MetalnessMap","RoughnessMap"}) do
                            addAsset(assets.textures,get(function() return obj[key] end))
                        end
                    elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("Light") or obj:IsA("PostEffect") or obj:IsA("Highlight") then
                        incr(out.visual,class)
                        if obj.Enabled then
                            incr(out.visual,class.."_enabled")
                            if obj:IsA("ParticleEmitter") then incr(out.visual,"enabledParticleRate",obj.Rate) end
                            if obj:IsA("Light") and obj.Shadows then incr(out.visual,"lightsWithShadows") end
                            if origin then
                                local parent=obj.Parent
                                local p=parent and (parent:IsA("Attachment") and parent.WorldPosition or parent:IsA("BasePart") and parent.Position)
                                if typeof(p)=="Vector3" and (p-origin).Magnitude<=150 then incr(out.nearby,class.."_enabled") end
                            end
                        end
                        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then addAsset(assets.textures,obj.Texture) end
                    elseif obj:IsA("Atmosphere") or obj:IsA("Clouds") or obj:IsA("Sky") then
                        incr(out.visual,class)
                        if obj:IsA("Clouds") and obj.Enabled then incr(out.visual,"Clouds_enabled") end
                    elseif obj:IsA("GuiObject") then
                        incr(out.interfaces,class)
                        if obj.Visible then incr(out.interfaces,"visiblePropertyTrue") end
                        if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then addAsset(assets.images,obj.Image) end
                    elseif obj:IsA("LayerCollector") then
                        incr(out.interfaces,class)
                        if obj.Enabled then incr(out.interfaces,class.."_enabled") end
                    elseif obj:IsA("Sound") then
                        incr(out.audio,"sounds")
                        if obj.IsPlaying then incr(out.audio,"playing") end
                        addAsset(assets.sounds,obj.SoundId)
                    elseif obj:IsA("LocalScript") or obj:IsA("Script") or obj:IsA("ModuleScript") then
                        incr(out.scripts,class)
                    end
                end)
                if not ok then out.scanErrors+=1 end
            end
            if i%300==0 then task.wait() end
        end
    end
    scan(workspace,"Workspace")
    scan(Lighting,"Lighting")
    scan(playerGui,"PlayerGui")
    scan(game:GetService("ReplicatedStorage"),"ReplicatedStorage")
    scan(game:GetService("SoundService"),"SoundService")
    local ps=player:FindFirstChild("PlayerScripts")
    if ps then scan(ps,"PlayerScripts") end
    for key,set in pairs(assets) do out.assetCounts[key]=sizeOf(set) end
    for _,key in ipairs({"GlobalShadows","Brightness","EnvironmentDiffuseScale","EnvironmentSpecularScale","FogEnd","FogStart","ShadowSoftness"}) do
        local v=get(function() return Lighting[key] end)
        if type(v)=="number" then out.lighting[key]=rounded(v) elseif type(v)=="boolean" then out.lighting[key]=v end
    end
    for _,key in ipairs({"StreamingEnabled","StreamingMinRadius","StreamingTargetRadius"}) do
        local v=get(function() return workspace[key] end)
        if type(v)=="number" or type(v)=="boolean" then out.streaming[key]=v end
    end
    local quality=get(function() return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Name end)
    out.savedGraphicsQuality=quality
    if cam then out.viewport={width=cam.ViewportSize.X,height=cam.ViewportSize.Y} end
    return out
end
local function roundFrame(parent,x,y,w,h,color)
    local f=Instance.new("Frame",parent)
    f.Position=UDim2.fromOffset(x,y)
    f.Size=UDim2.fromOffset(w,h)
    f.BackgroundColor3=color
    f.BorderSizePixel=0
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,8)
    return f
end
local panel=roundFrame(gui,0,0,350,356,Color3.fromRGB(23,23,23))
panel.AnchorPoint=Vector2.new(1,0.5)
panel.Position=UDim2.new(1,-18,0.5,0)
local stroke=Instance.new("UIStroke",panel)
stroke.Color=Color3.fromRGB(75,75,75)
local scale=Instance.new("UIScale",panel)
local function fit()
    local camera=workspace.CurrentCamera
    if camera then scale.Scale=math.min(1,math.max(0.35,math.min((camera.ViewportSize.X-36)/350,(camera.ViewportSize.Y-40)/356))) end
end
fit()
local function label(text,x,y,w,h,size,color)
    local l=Instance.new("TextLabel",panel)
    l.Position=UDim2.fromOffset(x,y)
    l.Size=UDim2.fromOffset(w,h)
    l.BackgroundTransparency=1
    l.Text=text
    l.Font=Enum.Font.GothamMedium
    l.TextSize=size
    l.TextColor3=color or Color3.fromRGB(235,235,235)
    l.TextXAlignment=Enum.TextXAlignment.Left
    l.TextWrapped=true
    return l
end
local function button(text,x,y,w,h,fn)
    local b=Instance.new("TextButton",panel)
    b.Position=UDim2.fromOffset(x,y)
    b.Size=UDim2.fromOffset(w,h)
    b.BackgroundColor3=Color3.fromRGB(46,46,46)
    b.BorderSizePixel=0
    b.Text=text
    b.Font=Enum.Font.GothamBold
    b.TextSize=12
    b.TextColor3=Color3.fromRGB(235,235,235)
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,7)
    b.Activated:Connect(fn)
    return b
end
label("ANALISADOR DE OTIMIZACAO",14,8,290,24,15).Font=Enum.Font.GothamBold
button("X",310,9,26,24,function() gui:Destroy() end)
label("Ajuste as opcoes nativas antes de cada captura. Fique no mesmo local e mantenha a camera parada.",14,40,322,50,12,Color3.fromRGB(167,167,167))
local status=label("Pronto | 0 capturas",14,279,322,63,11,Color3.fromRGB(180,180,180))
local function save()
    if not alive then return false end
    local raw=HttpService:JSONEncode(report)
    if type(writefile)=="function" then
        local ok,err=pcall(writefile,fileName,raw)
        if ok then return true end
        warn("Falha ao salvar relatorio: "..tostring(err))
    end
    print("JAMERSON_OPTIMIZATION_REPORT "..raw)
    return false
end
local function capture(mode)
    if busy or not alive then return end
    busy=true
    status.Text="Preparando captura..."
    task.spawn(function()
        local ok,result=pcall(function()
            gui.Enabled=false
            task.wait(4)
            if not alive then error("Cancelado") end
            local performance=sample()
            local objects=inventory()
            return {mode=mode,timestamp=os.time(),players=#Players:GetPlayers(),performance=performance,inventory=objects}
        end)
        if not alive then return end
        gui.Enabled=true
        if ok then
            report.captures[#report.captures+1]=result
            local saved=save()
            status.Text=string.format("%d capturas | %.1f FPS\n%s",#report.captures,result.performance.averageFPS,saved and fileName or "JSON enviado ao console")
        else
            status.Text="Falha na captura. Consulte o console."
            warn(tostring(result))
        end
        busy=false
    end)
end
for i,item in ipairs({{"Tudo ligado","all_on"},{"Texturas desligadas","textures_off"},{"Iluminacao desligada","lighting_off"},{"Decoracoes desligadas","decorations_off"},{"Tudo desligado","all_off"}}) do
    local mode=item[2]
    button(item[1],14,96+(i-1)*34,322,29,function() capture(mode) end)
end
button("Salvar relatorio",14,268,322,25,function()
    if busy then return end
    if #report.captures==0 then status.Text="Realize pelo menos uma captura."; return end
    local saved=save()
    status.Text=saved and ("Salvo: "..fileName) or "JSON enviado ao console"
end)
status.Position=UDim2.fromOffset(14,297)
status.Size=UDim2.fromOffset(322,52)
