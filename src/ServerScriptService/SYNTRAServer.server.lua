-- SYNTRA AI - Server foundation
-- Place this Script in ServerScriptService.
-- The AI provider is intentionally not connected in this milestone.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local REMOTE_NAME = "SYNTRARequest"
local MAX_MESSAGE_LENGTH = 500
local REQUEST_COOLDOWN = 2

local remote = ReplicatedStorage:FindFirstChild(REMOTE_NAME)
if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = REMOTE_NAME
    remote.Parent = ReplicatedStorage
end

local lastRequestAt = {}

local function sendReply(player, message)
    if player and player.Parent == Players then
        remote:FireClient(player, "Reply", message)
    end
end

remote.OnServerEvent:Connect(function(player, action, message)
    if action ~= "SendMessage" or typeof(message) ~= "string" then
        return
    end

    message = message:match("^%s*(.-)%s*$") or ""
    if message == "" then return end

    if #message > MAX_MESSAGE_LENGTH then
        sendReply(player, "That message is too long. Please keep it under 500 characters.")
        return
    end

    local now = os.clock()
    local previous = lastRequestAt[player.UserId] or 0
    if now - previous < REQUEST_COOLDOWN then
        sendReply(player, "Please wait a moment before sending another message.")
        return
    end
    lastRequestAt[player.UserId] = now

    -- Next milestone: forward to a trusted HTTPS backend.
    -- Provider API secrets must never be placed in client-visible Roblox code.
    sendReply(player, "I'm SYNTRA. My AI connection is not configured yet, but my interface is ready!")
end)

Players.PlayerRemoving:Connect(function(player)
    lastRequestAt[player.UserId] = nil
end)
