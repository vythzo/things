-- Jamerson Chat | Instalar como Script em ServerScriptService da sua própria experiência.
-- Requer TextChatService e PlatformIntegratedChat habilitado no Studio.
-- A comunicação e a moderação são realizadas pelo Roblox, nunca pelo RemoteEvent.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local channels = TextChatService:WaitForChild("TextChannels", 15)
if not channels then
    channels = Instance.new("Folder")
    channels.Name = "TextChannels"
    channels.Parent = TextChatService
end

if channels:FindFirstChild("Jamerson") or ReplicatedStorage:FindFirstChild("JamersonChatMembership") then
    warn("Jamerson Chat: já existe um canal ou evento com o mesmo nome.")
    return
end

local channel = Instance.new("TextChannel")
channel.Name = "Jamerson"
channel.Parent = channels
local membership = Instance.new("RemoteEvent")
membership.Name = "JamersonChatMembership"
membership.Parent = ReplicatedStorage

local lastRequest = {}
local pending = {}

local function sourceFor(player)
    for _, source in ipairs(channel:GetChildren()) do
        if source:IsA("TextSource") and source.UserId == player.UserId then
            return source
        end
    end
end

membership.OnServerEvent:Connect(function(player, action)
    if action ~= "join" and action ~= "leave" then return end
    local now = os.clock()
    if pending[player] or (lastRequest[player] and now - lastRequest[player] < 2) then return end
    lastRequest[player] = now

    if action == "leave" then
        local source = sourceFor(player)
        if source then source:Destroy() end
        return
    end
    if sourceFor(player) then return end

    pending[player] = true
    local ok, allowed = pcall(function()
        return TextChatService:CanUserChatAsync(player.UserId)
    end)
    if ok and allowed and player.Parent == Players then
        pcall(function()
            channel:AddUserAsync(player.UserId)
        end)
        if player.Parent ~= Players then
            local source = sourceFor(player)
            if source then source:Destroy() end
        end
    end
    pending[player] = nil
end)

Players.PlayerRemoving:Connect(function(player)
    lastRequest[player] = nil
    pending[player] = nil
    local source = sourceFor(player)
    if source then source:Destroy() end
end)
