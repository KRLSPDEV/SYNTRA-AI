-- SYNTRA AI - ultra-simple client
-- Install this as a LocalScript in StarterPlayer > StarterPlayerScripts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "SYNTRA_GUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local button = Instance.new("TextButton")
button.Name = "SYNTRAButton"
button.Size = UDim2.fromOffset(58, 58)
button.Position = UDim2.new(1, -72, 1, -72)
button.BackgroundColor3 = Color3.fromRGB(145, 92, 255)
button.Text = "S"
button.TextColor3 = Color3.new(1, 1, 1)
button.TextSize = 26
button.Font = Enum.Font.GothamBold
button.Parent = gui

local panel = Instance.new("Frame")
panel.Name = "SYNTRAPanel"
panel.Size = UDim2.new(1, -24, 0, 340)
panel.Position = UDim2.new(0, 12, 0.5, -170)
panel.BackgroundColor3 = Color3.fromRGB(18, 20, 32)
panel.Visible = false
panel.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 44)
title.Position = UDim2.fromOffset(12, 4)
title.BackgroundTransparency = 1
title.Text = "SYNTRA AI"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.Parent = panel

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(36, 36)
close.Position = UDim2.new(1, -44, 0, 8)
close.Text = "X"
close.Parent = panel

local replyBox = Instance.new("TextLabel")
replyBox.Size = UDim2.new(1, -24, 1, -112)
replyBox.Position = UDim2.fromOffset(12, 52)
replyBox.BackgroundColor3 = Color3.fromRGB(34, 40, 59)
replyBox.TextColor3 = Color3.new(1, 1, 1)
replyBox.TextWrapped = true
replyBox.TextYAlignment = Enum.TextYAlignment.Top
replyBox.Text = "Hi " .. player.DisplayName .. "! I'm SYNTRA. Type a message below."
replyBox.Font = Enum.Font.Gotham
replyBox.TextSize = 14
replyBox.Parent = panel

local input = Instance.new("TextBox")
input.Size = UDim2.new(1, -88, 0, 40)
input.Position = UDim2.new(0, 12, 1, -50)
input.PlaceholderText = "Type a message..."
input.Text = ""
input.ClearTextOnFocus = false
input.Parent = panel

local send = Instance.new("TextButton")
send.Size = UDim2.fromOffset(64, 40)
send.Position = UDim2.new(1, -76, 1, -50)
send.Text = "Send"
send.BackgroundColor3 = Color3.fromRGB(145, 92, 255)
send.TextColor3 = Color3.new(1, 1, 1)
send.Parent = panel

local remote = ReplicatedStorage:WaitForChild("SYNTRARequest", 15)

button.Activated:Connect(function()
    panel.Visible = not panel.Visible
end)

close.Activated:Connect(function()
    panel.Visible = false
end)

send.Activated:Connect(function()
    if remote and input.Text ~= "" then
        replyBox.Text = "You: " .. input.Text .. "\n\nSYNTRA is thinking..."
        remote:FireServer("SendMessage", input.Text)
        input.Text = ""
    else
        replyBox.Text = "Server connection not found. Check the server Script."
    end
end)

if remote then
    remote.OnClientEvent:Connect(function(action, message)
        if action == "Reply" and typeof(message) == "string" then
            replyBox.Text = message
        end
    end)
end
