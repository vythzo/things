local Players=game:GetService("Players")
local Storage=game:GetService("ReplicatedStorage")
local First=game:GetService("ReplicatedFirst")
local Input=game:GetService("UserInputService")
local Http=game:GetService("HttpService")
local player=Players.LocalPlayer
assert(player,"Execute no cliente do jogo")
local pg=player:WaitForChild("PlayerGui")
local old=pg:FindFirstChild("JamersonCombatAnalyzer")
if old then old:Destroy() end
local gui=Instance.new("ScreenGui")
gui.Name="JamersonCombatAnalyzer"
gui.ResetOnSpawn=false
gui.DisplayOrder=120
gui.Parent=pg
local alive,busy=true,false
local captures={}
local keywords={"combat","camera","crosshair","reticle","hud","weapon","gun","aim","hit","damage","mira","combate","arma"}
local function relevant(name)
    name=string.lower(name)
    for _,word in ipairs(keywords) do
        if string.find(name,word,1,true) then return true end
    end
    return false
end
local function safe(fn)
    local ok,value=pcall(fn)
    if ok then return value end
end
local function vec(v)
    return {x=v.X,y=v.Y}
end
local function inventory()
    local result={scripts={},interfaces={},containers={},tools={},counts={},truncated=false}
    local roots={Storage,First,pg}
    local ps=player:FindFirstChild("PlayerScripts")
    local bp=player:FindFirstChildOfClass("Backpack")
    if ps then roots[#roots+1]=ps end
    if bp then roots[#roots+1]=bp end
    if player.Character then roots[#roots+1]=player.Character end
    local seen={}
    local function append(list,entry)
        if #list<600 then list[#list+1]=entry else result.truncated=true end
    end
    for _,root in ipairs(roots) do
        for i,obj in ipairs(root:GetDescendants()) do
            if not alive then error("Análise encerrada") end
            if not seen[obj] and not obj:IsDescendantOf(gui) then
                seen[obj]=true
                local class=obj.ClassName
                result.counts[class]=(result.counts[class] or 0)+1
                local path=obj:GetFullName()
                if obj:IsA("Tool") then
                    append(result.tools,{name=obj.Name,equipped=obj.Parent==player.Character})
                elseif obj:IsA("LocalScript") or obj:IsA("ModuleScript") or obj:IsA("Script") then
                    if relevant(path) then
                        append(result.scripts,{path=path,class=class,enabled=safe(function() return obj.Enabled end)})
                    end
                elseif obj:IsA("GuiObject") and relevant(obj.Name) then
                    append(result.interfaces,{path=path,class=class,visible=obj.Visible,position=vec(obj.AbsolutePosition),size=vec(obj.AbsoluteSize)})
                elseif (obj:IsA("ScreenGui") or obj:IsA("Folder")) and relevant(obj.Name) then
                    append(result.containers,{path=path,class=class,enabled=safe(function() return obj.Enabled end)})
                end
            end
            if i%200==0 then task.wait() end
        end
    end
    return result
end
local function cameraState()
    local camera=workspace.CurrentCamera
    return {cameraType=camera and tostring(camera.CameraType),fieldOfView=camera and camera.FieldOfView,viewport=camera and vec(camera.ViewportSize),cameraMode=tostring(player.CameraMode),mouseBehavior=tostring(Input.MouseBehavior),mouseIconEnabled=Input.MouseIconEnabled,touchEnabled=Input.TouchEnabled,keyboardEnabled=Input.KeyboardEnabled}
end
local panel=Instance.new("Frame",gui)
panel.AnchorPoint=Vector2.new(0.5,0.5)
panel.Position=UDim2.fromScale(0.5,0.5)
panel.Size=UDim2.fromOffset(390,260)
panel.BackgroundColor3=Color3.fromRGB(20,20,23)
panel.BorderSizePixel=0
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,10)
local function label(text,x,y,w,h,size)
    local o=Instance.new("TextLabel",panel)
    o.Position=UDim2.fromOffset(x,y)
    o.Size=UDim2.fromOffset(w,h)
    o.BackgroundTransparency=1
    o.Text=text
    o.TextSize=size or 13
    o.TextColor3=Color3.fromRGB(230,230,234)
    o.Font=Enum.Font.Gotham
    o.TextWrapped=true
    o.TextXAlignment=Enum.TextXAlignment.Left
    return o
end
local function button(text,x,y,w,h,fn)
    local o=Instance.new("TextButton",panel)
    o.Position=UDim2.fromOffset(x,y)
    o.Size=UDim2.fromOffset(w,h)
    o.BackgroundColor3=Color3.fromRGB(42,42,46)
    o.BorderSizePixel=0
    o.Text=text
    o.TextSize=13
    o.Font=Enum.Font.GothamMedium
    o.TextColor3=Color3.fromRGB(240,240,240)
    Instance.new("UICorner",o).CornerRadius=UDim.new(0,6)
    o.Activated:Connect(fn)
    return o
end
label("Jamerson Combat Analyzer",14,8,330,28,17)
label("Diagnóstico visual do cliente | V1.0",14,35,350,22,12)
local status=label("Faça uma captura normal e outra com a ferramenta equipada.",14,60,362,46,12)
local output=Instance.new("TextBox",panel)
output.Position=UDim2.fromOffset(14,186)
output.Size=UDim2.fromOffset(362,58)
output.BackgroundColor3=Color3.fromRGB(32,32,36)
output.TextColor3=Color3.fromRGB(215,215,220)
output.Font=Enum.Font.Code
output.TextSize=11
output.ClearTextOnFocus=false
output.MultiLine=true
output.TextWrapped=false
output.TextXAlignment=Enum.TextXAlignment.Left
output.TextYAlignment=Enum.TextYAlignment.Top
output.Text=""
Instance.new("UICorner",output).CornerRadius=UDim.new(0,5)
local function capture(mode)
    if busy or not alive then return end
    busy=true
    status.Text="Coletando dados: "..mode
    local initial=cameraState()
    task.spawn(function()
        local ok,data=pcall(inventory)
        if not alive then return end
        busy=false
        if ok then
            captures[#captures+1]={mode=mode,camera=initial,cameraAfter=cameraState(),inventory=data}
            if #captures>6 then table.remove(captures,1) end
            status.Text="Capturas: "..#captures.." | Scripts: "..#data.scripts.." | Interfaces: "..#data.interfaces
        else
            status.Text="Falha: "..tostring(data)
        end
    end)
end
button("Captura normal",14,110,176,30,function() capture("normal") end)
button("Captura equipada",200,110,176,30,function() capture("equipada") end)
button("Exportar JSON",14,148,362,30,function()
    if busy then return end
    if #captures==0 then status.Text="Faça uma captura primeiro."; return end
    local ok,raw=pcall(function()
        return Http:JSONEncode({schema="JamersonCombatVisualReport1",placeId=game.PlaceId,placeVersion=game.PlaceVersion,captures=captures,limitations={"Client-visible metadata only","No script source","No interception of network traffic","No target or shot tracking"}})
    end)
    if not ok then status.Text="Falha ao gerar JSON: "..tostring(raw); return end
    output.Text=raw
    status.Text="JSON gerado. Selecione o texto e copie para um arquivo."
end)
button("X",350,8,26,25,function() alive=false; gui:Destroy() end)
gui.Destroying:Connect(function() alive=false end)
