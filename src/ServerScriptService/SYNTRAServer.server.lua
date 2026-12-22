-- SYNTRA AI - Secure server gateway
-- Place this Script in ServerScriptService.
-- Enable Game Settings > Security > Allow HTTP Requests.
-- Add a Roblox Secret named SYNTRA_BACKEND_TOKEN containing the same
-- gateway token configured on your backend. Never hardcode provider keys here.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")

local REMOTE_NAME = "SYNTRARequest"
local MAX_MESSAGE_LENGTH = 500
local REQUEST_COOLDOWN = 2
local BACKEND_URL = "https://YOUR-BACKEND-HOST/chat" -- Replace with your deployed HTTPS URL.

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

local function filterForPlayer(player, text)
    local ok, filtered = pcall(function()
        local result = TextService:FilterStringAsync(text, player.UserId)
        return result:GetNonChatStringForUserAsync(player.UserId)
    end)
    if ok and typeof(filtered) == "string" and filtered ~= "" then
        return filtered
    end
    return nil
end

local function askBackend(player, message)
    local ok, result = pcall(function()
        local gatewayToken = HttpService:GetSecret("SYNTRA_BACKEND_TOKEN")
        return HttpService:RequestAsync({
            Url = BACKEND_URL,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json",
                ["x-syntra-token"] = gatewayToken,
            },
            Body = HttpService:JSONEncode({
                userId = player.UserId,
                message = message,
            }),
        })
    end)

    if not ok then
        warn("SYNTRA backend request failed. Check HTTPS URL, HTTP setting, and Roblox Secret.")
        return "SYNTRA could not connect right now. Please try again later."
    end

    if not result.Success then
        warn("SYNTRA backend returned HTTP status:", result.StatusCode)
        return "SYNTRA is temporarily unavailable. Please try again later."
    end

    local decodedOk, data = pcall(function()
        return HttpService:JSONDecode(result.Body)
    end)
    if not decodedOk or typeof(data) ~= "table" then
        return "SYNTRA received an invalid response. Please try again."
    end

    if typeof(data.reply) == "string" and data.reply ~= "" then
        return data.reply
    end
    if typeof(data.error) == "string" then
        return data.error
    end
    return "SYNTRA couldn't create a reply. Please try again."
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

    task.spawn(function()
        local rawReply = askBackend(player, message)
        if player.Parent ~= Players then return end

        -- Filter assistant output for the receiving player before displaying it.
        local safeReply = filterForPlayer(player, rawReply)
        if safeReply then
            sendReply(player, safeReply)
        else
            sendReply(player, "SYNTRA couldn't safely display that response. Please try again.")
        end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    lastRequestAt[player.UserId] = nil
end)
