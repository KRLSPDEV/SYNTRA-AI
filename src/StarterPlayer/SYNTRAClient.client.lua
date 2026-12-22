-- SYNTRA AI - Client UI
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local COLORS = {
    background = Color3.fromRGB(13, 15, 25),
    panel = Color3.fromRGB(20, 23, 37),
    surface = Color3.fromRGB(29, 33, 51),
    purple = Color3.fromRGB(145, 92, 255),
    cyan = Color3.fromRGB(55, 220, 238),
    text = Color3.fromRGB(240, 242, 255),
    muted = Color3.fromRGB(155, 163, 188),
    userBubble = Color3.fromRGB(75, 54, 130),
    aiBubble = Color3.fromRGB(34, 40, 59),
}

local function create(className, properties, parent)
    local instance = Instance.new(className)
    for property, value in pairs(properties) do
        instance[property] = value
    end
    instance.Parent = parent
    return instance
end

local function addCorner(parent, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end

local gui = create("ScreenGui", {
    Name = "SYNTRA_GUI",
    ResetOnSpawn = false,
    DisplayOrder = 20,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local launcher = create("TextButton", {
    Name = "OpenSYNTRA",
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -18, 1, -18),
    Size = UDim2.fromOffset(58, 58),
    BackgroundColor3 = COLORS.purple,
    Text = "S",
    TextColor3 = COLORS.text,
    TextSize = 28,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true,
}, gui)
addCorner(launcher, 20)
create("UIStroke", {Color = COLORS.cyan, Thickness = 1.5, Transparency = 0.1}, launcher)

local panel = create("Frame", {
    Name = "AssistantPanel",
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -18, 1, -88),
    Size = UDim2.fromOffset(350, 430),
    BackgroundColor3 = COLORS.background,
    Visible = false,
    ClipsDescendants = true,
}, gui)
addCorner(panel, 18)
create("UIStroke", {Color = COLORS.purple, Thickness = 1.5, Transparency = 0.15}, panel)

local header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 62),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, panel)

create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 7),
    Size = UDim2.new(1, -70, 0, 27),
    Font = Enum.Font.GothamBold,
    Text = "SYNTRA",
    TextColor3 = COLORS.text,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(17, 34),
    Size = UDim2.new(1, -70, 0, 16),
    Font = Enum.Font.Gotham,
    Text = "AI ASSISTANT",
    TextColor3 = COLORS.cyan,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local closeButton = create("TextButton", {
    Position = UDim2.new(1, -43, 0, 13),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = COLORS.surface,
    Text = "X",
    TextColor3 = COLORS.text,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
}, header)
addCorner(closeButton, 9)

local messageList = create("ScrollingFrame", {
    Name = "Messages",
    Position = UDim2.fromOffset(12, 72),
    Size = UDim2.new(1, -24, 1, -136),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.purple,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(0, 0, 0, 0),
}, panel)

local listLayout = create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, messageList)

create("UIPadding", {
    PaddingTop = UDim.new(0, 4),
    PaddingBottom = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 2),
    PaddingRight = UDim.new(0, 4),
}, messageList)

local function addMessage(message, fromUser)
    local bubble = create("TextLabel", {
        Name = fromUser and "UserMessage" or "AssistantMessage",
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, fromUser and -35 or -12, 0, 34),
        BackgroundColor3 = fromUser and COLORS.userBubble or COLORS.aiBubble,
        Text = message,
        TextColor3 = COLORS.text,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, messageList)
    addCorner(bubble, 11)
    create("UIPadding", {
        PaddingTop = UDim.new(0, 9),
        PaddingBottom = UDim.new(0, 9),
        PaddingLeft = UDim.new(0, 11),
        PaddingRight = UDim.new(0, 11),
    }, bubble)

    task.defer(function()
        messageList.CanvasPosition = Vector2.new(0, listLayout.AbsoluteContentSize.Y)
    end)
end

addMessage("Hi " .. player.DisplayName .. "! I'm SYNTRA. What can I help you with?", false)

local inputBar = create("Frame", {
    Position = UDim2.new(0, 12, 1, -54),
    Size = UDim2.new(1, -24, 0, 42),
    BackgroundColor3 = COLORS.surface,
    BorderSizePixel = 0,
}, panel)
addCorner(inputBar, 12)

local inputBox = create("TextBox", {
    Name = "MessageInput",
    Position = UDim2.fromOffset(11, 0),
    Size = UDim2.new(1, -58, 1, 0),
    BackgroundTransparency = 1,
    ClearTextOnFocus = false,
    PlaceholderText = "Message SYNTRA...",
    PlaceholderColor3 = COLORS.muted,
    Text = "",
    TextColor3 = COLORS.text,
    TextSize = 13,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
}, inputBar)

local sendButton = create("TextButton", {
    Position = UDim2.new(1, -40, 0, 4),
    Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = COLORS.purple,
    Text = "↑",
    TextColor3 = COLORS.text,
    TextSize = 21,
    Font = Enum.Font.GothamBold,
}, inputBar)
addCorner(sendButton, 9)

local remote = nil
local waitingForReply = false

local function sendMessage()
    local message = inputBox.Text:match("^%s*(.-)%s*$")
    if message == "" or waitingForReply then
        return
    end
    if #message > 500 then
        addMessage("Please keep your message under 500 characters.", false)
        return
    end
    if not remote then
        addMessage("The game server connection is not ready yet. Please try again shortly.", false)
        return
    end

    addMessage(message, true)
    inputBox.Text = ""
    waitingForReply = true
    sendButton.Text = "..."
    remote:FireServer("SendMessage", message)
end

sendButton.Activated:Connect(sendMessage)
inputBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        sendMessage()
    end
end)

launcher.Activated:Connect(function()
    panel.Visible = not panel.Visible
end)

closeButton.Activated:Connect(function()
    panel.Visible = false
end)

local function updateLayout()
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end

    local viewport = camera.ViewportSize
    if viewport.X < 600 then
        panel.AnchorPoint = Vector2.new(0.5, 0.5)
        panel.Position = UDim2.fromScale(0.5, 0.5)
        panel.Size = UDim2.new(1, -24, 1, -100)
        launcher.Position = UDim2.new(1, -16, 1, -16)
    else
        panel.AnchorPoint = Vector2.new(1, 1)
        panel.Position = UDim2.new(1, -18, 1, -88)
        panel.Size = UDim2.fromOffset(350, 430)
        launcher.Position = UDim2.new(1, -18, 1, -18)
    end
end

updateLayout()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout)
end

task.spawn(function()
    remote = ReplicatedStorage:WaitForChild("SYNTRARequest", 15)
    if not remote then
        addMessage("I can't find the SYNTRA server script. Check ServerScriptService.", false)
        return
    end

    remote.OnClientEvent:Connect(function(action, response)
        if action == "Reply" and typeof(response) == "string" then
            addMessage(response, false)
            waitingForReply = false
            sendButton.Text = "↑"
        end
    end)
end)
