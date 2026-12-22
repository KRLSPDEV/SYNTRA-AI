-- SYNTRA AI - Client interface
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remote = ReplicatedStorage:WaitForChild("SYNTRARequest")

local C = {
    bg = Color3.fromRGB(13, 15, 25),
    panel = Color3.fromRGB(20, 23, 37),
    panelLight = Color3.fromRGB(29, 33, 51),
    purple = Color3.fromRGB(145, 92, 255),
    cyan = Color3.fromRGB(55, 220, 238),
    text = Color3.fromRGB(240, 242, 255),
    muted = Color3.fromRGB(155, 163, 188),
    user = Color3.fromRGB(75, 54, 130),
    assistant = Color3.fromRGB(34, 40, 59),
    border = Color3.fromRGB(61, 68, 96),
}

local function make(className, props, parent)
    local obj = Instance.new(className)
    for key, value in pairs(props) do obj[key] = value end
    obj.Parent = parent
    return obj
end

local function round(parent, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 12)}, parent)
end

local function outline(parent, color, transparency)
    make("UIStroke", {
        Color = color or C.border,
        Transparency = transparency or 0.35,
        Thickness = 1,
    }, parent)
end

local gui = make("ScreenGui", {
    Name = "SYNTRA_GUI",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local launcher = make("TextButton", {
    Name = "OpenSYNTRA",
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -20, 1, -22),
    Size = UDim2.fromOffset(58, 58),
    BackgroundColor3 = C.purple,
    Text = "S",
    TextColor3 = C.text,
    TextSize = 28,
    Font = Enum.Font.GothamBold,
}, gui)
round(launcher, 20)
outline(launcher, C.cyan, 0.12)

local panel = make("Frame", {
    Name = "AssistantPanel",
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -20, 1, -92),
    Size = UDim2.fromOffset(360, 440),
    BackgroundColor3 = C.bg,
    Visible = false,
}, gui)
round(panel, 18)
outline(panel, C.purple, 0.15)

make("UISizeConstraint", {
    MinSize = Vector2.new(260, 300),
    MaxSize = Vector2.new(440, 560),
}, panel)

local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 64),
    BackgroundColor3 = C.panel,
}, panel)
round(header, 18)

make("Frame", {
    Position = UDim2.new(0, 0, 1, -2),
    Size = UDim2.new(1, 0, 0, 2),
    BackgroundColor3 = C.cyan,
    BorderSizePixel = 0,
}, header)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 8),
    Size = UDim2.new(1, -76, 0, 27),
    Font = Enum.Font.GothamBold,
    Text = "SYNTRA",
    TextColor3 = C.text,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(17, 35),
    Size = UDim2.new(1, -80, 0, 16),
    Font = Enum.Font.Gotham,
    Text = "AI COMPANION  •  FOUNDATION",
    TextColor3 = C.cyan,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local close = make("TextButton", {
    Position = UDim2.new(1, -44, 0, 14),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = C.panelLight,
    Text = "×",
    TextColor3 = C.text,
    TextSize = 22,
    Font = Enum.Font.Gotham,
}, header)
round(close, 9)

local messages = make("ScrollingFrame", {
    Name = "Messages",
    Position = UDim2.fromOffset(12, 76),
    Size = UDim2.new(1, -24, 1, -145),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.purple,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, panel)

local layout = make("UIListLayout", {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, messages)

make("UIPadding", {
    PaddingTop = UDim.new(0, 4),
    PaddingBottom = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 2),
    PaddingRight = UDim.new(0, 5),
}, messages)

local function addMessage(text, fromUser)
    local bubble = make("TextLabel", {
        Name = fromUser and "UserMessage" or "AssistantMessage",
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, fromUser and -42 or -22, 0, 36),
        BackgroundColor3 = fromUser and C.user or C.assistant,
        Text = text,
        TextColor3 = C.text,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, messages)
    round(bubble, 12)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
    }, bubble)

    task.defer(function()
        messages.CanvasPosition = Vector2.new(0, math.max(0, layout.AbsoluteContentSize.Y))
    end)
end

addMessage("Hello, " .. player.DisplayName .. "! I'm SYNTRA. What would you like help with?", false)

local inputBar = make("Frame", {
    Position = UDim2.new(0, 12, 1, -58),
    Size = UDim2.new(1, -24, 0, 46),
    BackgroundColor3 = C.panelLight,
}, panel)
round(inputBar, 13)
outline(inputBar, C.border, 0.55)

local input = make("TextBox", {
    Name = "MessageInput",
    Position = UDim2.fromOffset(12, 0),
    Size = UDim2.new(1, -66, 1, 0),
    BackgroundTransparency = 1,
    ClearTextOnFocus = false,
    PlaceholderText = "Ask SYNTRA something...",
    PlaceholderColor3 = C.muted,
    Text = "",
    TextColor3 = C.text,
    TextSize = 13,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
}, inputBar)

local send = make("TextButton", {
    Position = UDim2.new(1, -42, 0, 5),
    Size = UDim2.fromOffset(34, 36),
    BackgroundColor3 = C.purple,
    Text = "↑",
    TextColor3 = C.text,
    TextSize = 22,
    Font = Enum.Font.GothamBold,
}, inputBar)
round(send, 10)

local sending = false
local function sendMessage()
    local text = input.Text:match("^%s*(.-)%s*$")
    if text == "" or sending then return end
    if #text > 500 then
        addMessage("Please keep messages under 500 characters.", false)
        return
    end

    addMessage(text, true)
    input.Text = ""
    sending = true
    send.Text = "…"
    remote:FireServer("SendMessage", text)
end

send.Activated:Connect(sendMessage)
input.FocusLost:Connect(function(enterPressed)
    if enterPressed then sendMessage() end
end)

remote.OnClientEvent:Connect(function(action, response)
    if action ~= "Reply" or typeof(response) ~= "string" then return end
    addMessage(response, false)
    sending = false
    send.Text = "↑"
end)

local function setOpen(isOpen)
    if isOpen then
        panel.Visible = true
        local target = panel.Size
        panel.Size = UDim2.new(target.X.Scale, target.X.Offset, target.Y.Scale, target.Y.Offset - 18)
        TweenService:Create(panel, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = target,
        }):Play()
    else
        panel.Visible = false
    end
end

launcher.Activated:Connect(function()
    setOpen(not panel.Visible)
end)
close.Activated:Connect(function()
    setOpen(false)
end)

local function updateLayout()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    if viewport.X < 600 then
        panel.AnchorPoint = Vector2.new(0.5, 0.5)
        panel.Position = UDim2.fromScale(0.5, 0.5)
        panel.Size = UDim2.new(1, -24, 1, -100)
        launcher.Position = UDim2.new(1, -16, 1, -16)
    else
        panel.AnchorPoint = Vector2.new(1, 1)
        panel.Position = UDim2.new(1, -20, 1, -92)
        panel.Size = UDim2.fromOffset(360, 440)
        launcher.Position = UDim2.new(1, -20, 1, -22)
    end
end

updateLayout()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout)
end
