-- SYNTRA AI client - clean rebuild
-- Put this LocalScript in StarterPlayer > StarterPlayerScripts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local purple = Color3.fromRGB(145, 92, 255)
local dark = Color3.fromRGB(18, 20, 32)
local light = Color3.fromRGB(240, 242, 255)

local gui = Instance.new("ScreenGui")
gui.Name = "SYNTRA_GUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local openButton = Instance.new("TextButton")
openButton.Name = "OpenSYNTRA"
openButton.Size = UDim2.fromOffset(56, 56)
openButton.Position = UDim2.new(1, -72, 1, -72)
openButton.BackgroundColor3 = purple
openButton.Text = "S"
openButton.TextColor3 = light
openButton.TextSize = 26
openButton.Font = Enum.Font.GothamBold
openButton.Parent = gui

local openCorner = Instance.new("UICorner")
openCorner.CornerRadius = UDim.new(0, 18)
openCorner.Parent = openButton

local panel = Instance.new("Frame")
panel.Name = "AssistantPanel"
panel.Size = UDim2.new(1, -28, 0, 360)
panel.Position = UDim2.new(0, 14, 0.5, -180)
panel.BackgroundColor3 = dark
panel.Visible = false
panel.Parent = gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 16)
panelCorner.Parent = panel

local heading = Instance.new("TextLabel")
heading.Size = UDim2.new(1, -54, 0, 48)
heading.Position = UDim2.fromOffset(14, 4)
heading.BackgroundTransparency = 1
heading.Text = "SYNTRA AI"
heading.TextColor3 = light
heading.TextSize = 20
heading.Font = Enum.Font.GothamBold
heading.TextXAlignment = Enum.TextXAlignment.Left
heading.Parent = panel

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(36, 36)
closeButton.Position = UDim2.new(1, -44, 0, 8)
closeButton.BackgroundColor3 = purple
closeButton.Text = "X"
closeButton.TextColor3 = light
closeButton.TextSize = 16
closeButton.Parent = panel

local output = Instance.new("TextLabel")
output.Name = "ChatOutput"
output.Size = UDim2.new(1, -24, 1, -118)
output.Position = UDim2.fromOffset(12, 54)
output.BackgroundColor3 = Color3.fromRGB(29, 33, 51)
output.Text = "Hello, " .. player.DisplayName .. "! I'm SYNTRA. Send me a message."
output.TextColor3 = light
output.TextSize = 14
output.TextWrapped = true
output.TextYAlignment = Enum.TextYAlignment.Top
output.Font = Enum.Font.Gotham
output.Parent = panel

local outputCorner = Instance.new("UICorner")
outputCorner.CornerRadius = UDim.new(0, 10)
outputCorner.Parent = output

local input = Instance.new("TextBox")
input.Name = "MessageInput"
input.Size = UDim2.new(1, -88, 0, 42)
input.Position = UDim2.new(0, 12, 1, -54)
input.BackgroundColor3 = Color3.fromRGB(39, 43, 62)
input.PlaceholderText = "Type a message..."
input.Text = ""
input.TextColor3 = light
input.TextSize = 14
input.ClearTextOnFocus = false
input.Font = Enum.Font.Gotham
input.Parent = panel

local sendButton = Instance.new("TextButton")
sendButton.Size = UDim2.fromOffset(64, 42)
sendButton.Position = UDim2.new(1, -76, 1, -54)
sendButton.BackgroundColor3 = purple
sendButton.Text = "Send"
sendButton.TextColor3 = light
sendButton.TextSize = 14
sendButton.Font = Enum.Font.GothamBold
sendButton.Parent = panel

local function togglePanel()
    panel.Visible = not panel.Visible
end

openButton.Activated:Connect(togglePanel)
closeButton.Activated:Connect(function()
    panel.Visible = false
end)

local remote = ReplicatedStorage:WaitForChild("SYNTRARequest", 15)
local waiting = false

local function sendMessage()
    local message = input.Text
    if message == "" or waiting then
        return
    end
    if #message > 500 then
        output.Text = "Please keep your message under 500 characters."
        return
    end
    if not remote then
        output.Text = "Server connection not found. Check the ServerScriptService Script."
        return
    end

    output.Text = "You: " .. message .. "\n\nSYNTRA is thinking..."
    input.Text = ""
    waiting = true
    remote:FireServer("SendMessage", message)
end

sendButton.Activated:Connect(sendMessage)
input.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        sendMessage()
    end
end)

if remote then
    remote.OnClientEvent:Connect(function(action, reply)
        if action == "Reply" and typeof(reply) == "string" then
            output.Text = reply
            waiting = false
        end
    end)
else
    output.Text = "SYNTRA server script was not found. Check ServerScriptService."
end
