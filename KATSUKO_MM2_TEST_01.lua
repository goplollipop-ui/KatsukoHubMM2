--[[
    KATSUKO MM2 | TEST UI BUILD 0.1
    Delta Android / Roblox client GUI only.
    Empty pages: Visual, Theme, Settings, Config.
    No gameplay functions, remotes, ESP, aim automation or bypasses.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
if not Player then return end

local ENV = _G
if typeof(getgenv) == "function" then
    local ok, env = pcall(getgenv)
    if ok and type(env) == "table" then ENV = env end
end
if type(ENV.__KATSUKO_MM2_CLEANUP) == "function" then
    pcall(ENV.__KATSUKO_MM2_CLEANUP)
end

local GUI_NAME = "KATSUKO_MM2_TEST"
local function getParent()
    if typeof(gethui) == "function" then
        local ok, gui = pcall(gethui)
        if ok and gui then return gui end
    end
    return Player:WaitForChild("PlayerGui")
end

local Parent = getParent()
local old = Parent:FindFirstChild(GUI_NAME)
if old then old:Destroy() end

local C = {
    bg = Color3.fromRGB(9, 10, 15),
    panel = Color3.fromRGB(16, 18, 26),
    panel2 = Color3.fromRGB(22, 24, 34),
    card = Color3.fromRGB(25, 27, 38),
    text = Color3.fromRGB(244, 245, 252),
    muted = Color3.fromRGB(139, 143, 160),
    purple = Color3.fromRGB(154, 104, 255),
    blue = Color3.fromRGB(73, 167, 255),
    pink = Color3.fromRGB(255, 91, 166),
    green = Color3.fromRGB(91, 225, 169)
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius)}, obj)
end

local function stroke(obj, color, transparency, thickness)
    return make("UIStroke", {
        Color = color or C.purple,
        Transparency = transparency or 0.65,
        Thickness = thickness or 1
    }, obj)
end

local function gradient(obj, a, b, rotation)
    make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, a),
            ColorSequenceKeypoint.new(1, b)
        }),
        Rotation = rotation or 0
    }, obj)
end

local function tween(obj, props, duration, style)
    local t = TweenService:Create(
        obj,
        TweenInfo.new(duration or 0.3, style or Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out),
        props
    )
    t:Play()
    return t
end

local Screen = make("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 99999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, Parent)

local Scale = make("UIScale", {Scale = 1}, Screen)
local function updateScale()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local v = camera.ViewportSize
    Scale.Scale = math.clamp(math.min(v.X / 760, v.Y / 500, 1), 0.58, 1)
end
updateScale()

-- Cinematic intro overlay
local Intro = make("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = C.bg,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    ZIndex = 50
}, Screen)

local IntroGlow = make("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.43),
    Size = UDim2.fromOffset(260, 260),
    BackgroundColor3 = C.purple,
    BackgroundTransparency = 0.88,
    BorderSizePixel = 0,
    ZIndex = 51
}, Intro)
corner(IntroGlow, 200)
make("UIAspectRatioConstraint", {AspectRatio = 1}, IntroGlow)

local IntroRing = make("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.39),
    Size = UDim2.fromOffset(86, 86),
    BackgroundTransparency = 1,
    ZIndex = 52
}, Intro)
corner(IntroRing, 100)
local ringStroke = stroke(IntroRing, C.purple, 0.05, 2)
gradient(IntroRing, C.purple, C.blue, 35)

local Logo = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.39),
    Size = UDim2.fromOffset(68, 68),
    BackgroundColor3 = C.panel2,
    Text = "K",
    TextColor3 = C.text,
    TextSize = 42,
    Font = Enum.Font.GothamBlack,
    ZIndex = 53
}, Intro)
corner(Logo, 20)
stroke(Logo, C.purple, 0.25, 1.4)

local IntroTitle = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.fromScale(0.5, 0.56),
    Size = UDim2.fromOffset(360, 42),
    BackgroundTransparency = 1,
    Text = "KATSUKO",
    TextColor3 = C.text,
    TextTransparency = 1,
    TextSize = 30,
    Font = Enum.Font.GothamBlack,
    ZIndex = 53
}, Intro)

local IntroSub = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.fromScale(0.5, 0.64),
    Size = UDim2.fromOffset(360, 22),
    BackgroundTransparency = 1,
    Text = "MM2  /  VISUAL INTERFACE",
    TextColor3 = C.muted,
    TextTransparency = 1,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    ZIndex = 53
}, Intro)

local ProgressBack = make("Frame", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.fromScale(0.5, 0.73),
    Size = UDim2.fromOffset(210, 4),
    BackgroundColor3 = C.panel2,
    BorderSizePixel = 0,
    ZIndex = 53
}, Intro)
corner(ProgressBack, 5)

local Progress = make("Frame", {
    Size = UDim2.fromScale(0, 1),
    BackgroundColor3 = C.purple,
    BorderSizePixel = 0,
    ZIndex = 54
}, ProgressBack)
corner(Progress, 5)
gradient(Progress, C.purple, C.blue, 0)

local Loading = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.fromScale(0.5, 0.765),
    Size = UDim2.fromOffset(260, 18),
    BackgroundTransparency = 1,
    Text = "INITIALIZING INTERFACE",
    TextColor3 = C.muted,
    TextTransparency = 1,
    TextSize = 9,
    Font = Enum.Font.GothamMedium,
    ZIndex = 53
}, Intro)

-- subtle floating particles in the intro
for i = 1, 22 do
    local dot = make("Frame", {
        Size = UDim2.fromOffset(math.random(2, 4), math.random(2, 4)),
        Position = UDim2.fromScale(math.random(), math.random()),
        BackgroundColor3 = (i % 2 == 0) and C.purple or C.blue,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 51
    }, Intro)
    corner(dot, 10)
    task.spawn(function()
        while dot.Parent do
            local x, y = math.random(), math.random()
            tween(dot, {Position = UDim2.fromScale(x, y),
                BackgroundTransparency = 0.75}, math.random(12, 22) / 10,
                Enum.EasingStyle.Sine)
            task.wait(2.2)
            if dot.Parent then dot.BackgroundTransparency = 0.35 end
        end
    end)
end

task.spawn(function()
    tween(IntroRing, {Rotation = 180}, 1.5, Enum.EasingStyle.Quart)
    tween(Logo, {Size = UDim2.fromOffset(76, 76)}, 0.55, Enum.EasingStyle.Back)
    tween(IntroTitle, {TextTransparency = 0}, 0.65)
    tween(IntroSub, {TextTransparency = 0}, 0.8)
    tween(Loading, {TextTransparency = 0}, 0.9)
    tween(Progress, {Size = UDim2.fromScale(1, 1)}, 1.8)
    task.wait(2.15)
    tween(Intro, {BackgroundTransparency = 1}, 0.45)
    for _, child in ipairs(Intro:GetDescendants()) do
        if child:IsA("GuiObject") then
            local props = {}
            if child:IsA("TextLabel") then props.TextTransparency = 1 end
            if child:IsA("Frame") then props.BackgroundTransparency = 1 end
            if next(props) then tween(child, props, 0.3) end
        end
    end
    task.wait(0.5)
    Intro:Destroy()
end)

-- Main window
local Main = make("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.53),
    Size = UDim2.fromOffset(700, 440),
    BackgroundColor3 = C.bg,
    BackgroundTransparency = 0.03,
    BorderSizePixel = 0,
    Visible = false,
    ClipsDescendants = true
}, Screen)
corner(Main, 15)
stroke(Main, C.purple, 0.55, 1.2)

local MainScale = make("UIScale", {Scale = 0.94}, Main)
local Header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = Color3.fromRGB(12, 13, 19),
    BorderSizePixel = 0
}, Main)
corner(Header, 15)

local LogoSmall = make("Frame", {
    Position = UDim2.fromOffset(15, 11),
    Size = UDim2.fromOffset(36, 36),
    BackgroundColor3 = C.purple,
    BorderSizePixel = 0
}, Header)
corner(LogoSmall, 11)
gradient(LogoSmall, C.purple, C.blue, 35)
make("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "K",
    TextColor3 = C.text,
    TextSize = 22,
    Font = Enum.Font.GothamBlack
}, LogoSmall)

make("TextLabel", {
    Position = UDim2.fromOffset(61, 8),
    Size = UDim2.fromOffset(180, 23),
    BackgroundTransparency = 1,
    Text = "KATSUKO HUB",
    TextColor3 = C.text,
    TextSize = 15,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)
make("TextLabel", {
    Position = UDim2.fromOffset(62, 30),
    Size = UDim2.fromOffset(190, 15),
    BackgroundTransparency = 1,
    Text = "MM2  •  TEST BUILD 0.1",
    TextColor3 = C.muted,
    TextSize = 9,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Search = make("TextBox", {
    Position = UDim2.new(1, -190, 0, 12),
    Size = UDim2.fromOffset(112, 33),
    BackgroundColor3 = C.panel2,
    Text = "",
    PlaceholderText = "⌕  Search",
    PlaceholderColor3 = C.muted,
    TextColor3 = C.text,
    TextSize = 10,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
}, Header)
corner(Search, 9)

local Minimize = make("TextButton", {
    Position = UDim2.new(1, -70, 0, 12),
    Size = UDim2.fromOffset(27, 33),
    BackgroundColor3 = C.panel2,
    Text = "—",
    TextColor3 = C.text,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)
corner(Minimize, 8)

local Close = make("TextButton", {
    Position = UDim2.new(1, -37, 0, 12),
    Size = UDim2.fromOffset(27, 33),
    BackgroundColor3 = Color3.fromRGB(55, 31, 45),
    Text = "×",
    TextColor3 = C.pink,
    TextSize = 19,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)
corner(Close, 8)

local Sidebar = make("Frame", {
    Position = UDim2.fromOffset(10, 68),
    Size = UDim2.new(0, 155, 1, -78),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0
}, Main)
corner(Sidebar, 12)

make("TextLabel", {
    Position = UDim2.fromOffset(13, 13),
    Size = UDim2.new(1, -24, 0, 18),
    BackgroundTransparency = 1,
    Text = "WORKSPACE",
    TextColor3 = C.muted,
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Sidebar)

local Nav = make("Frame", {
    Position = UDim2.fromOffset(7, 40),
    Size = UDim2.new(1, -14, 0, 190),
    BackgroundTransparency = 1
}, Sidebar)
make("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Nav)

local SideFoot = make("TextLabel", {
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0.5, 0, 1, -12),
    Size = UDim2.new(1, -20, 0, 32),
    BackgroundTransparency = 1,
    Text = "KATSUKO  /  PRIVATE UI",
    TextColor3 = C.muted,
    TextSize = 8,
    Font = Enum.Font.GothamMedium
}, Sidebar)

local Content = make("Frame", {
    Position = UDim2.fromOffset(175, 68),
    Size = UDim2.new(1, -185, 1, -78),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0
}, Main)
corner(Content, 12)

local PageTitle = make("TextLabel", {
    Position = UDim2.fromOffset(18, 16),
    Size = UDim2.new(1, -36, 0, 25),
    BackgroundTransparency = 1,
    Text = "VISUAL",
    TextColor3 = C.text,
    TextSize = 18,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

local PageLine = make("Frame", {
    Position = UDim2.fromOffset(18, 49),
    Size = UDim2.new(1, -36, 0, 1),
    BackgroundColor3 = C.card,
    BorderSizePixel = 0
}, Content)

local EmptyIcon = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.48, -12),
    Size = UDim2.fromOffset(70, 65),
    BackgroundColor3 = C.panel2,
    Text = "✦",
    TextColor3 = C.purple,
    TextSize = 30,
    Font = Enum.Font.GothamBold
}, Content)
corner(EmptyIcon, 20)
stroke(EmptyIcon, C.purple, 0.75, 1)

local EmptyTitle = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0.48, 34),
    Size = UDim2.new(1, -30, 0, 25),
    BackgroundTransparency = 1,
    Text = "Nothing here yet",
    TextColor3 = C.text,
    TextSize = 14,
    Font = Enum.Font.GothamBold
}, Content)

local EmptySub = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0.48, 61),
    Size = UDim2.new(1, -50, 0, 34),
    BackgroundTransparency = 1,
    Text = "This page is intentionally empty in the test build.",
    TextColor3 = C.muted,
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextWrapped = true
}, Content)

local pages = {
    {name = "Visual", icon = "◈"},
    {name = "Theme", icon = "✧"},
    {name = "Settings", icon = "⚙"},
    {name = "Config", icon = "▤"}
}
local active = nil
local navButtons = {}

local function selectPage(name)
    active = name
    PageTitle.Text = string.upper(name)
    EmptyTitle.Text = name .. " is empty"
    EmptySub.Text = "No controls have been added to this page yet."
    for pageName, button in pairs(navButtons) do
        local selected = pageName == name
        tween(button, {
            BackgroundColor3 = selected and Color3.fromRGB(48, 39, 72) or C.panel,
            TextColor3 = selected and C.text or C.muted
        }, 0.18)
        local bar = button:FindFirstChild("ActiveBar")
        if bar then tween(bar, {BackgroundTransparency = selected and 0 or 1}, 0.18) end
    end
end

for i, page in ipairs(pages) do
    local button = make("TextButton", {
        Name = page.name,
        Size = UDim2.new(1, 0, 0, 39),
        BackgroundColor3 = C.panel,
        Text = "   " .. page.icon .. "     " .. page.name,
        TextColor3 = C.muted,
        TextSize = 11,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        LayoutOrder = i
    }, Nav)
    corner(button, 9)
    local bar = make("Frame", {
        Name = "ActiveBar",
        Position = UDim2.fromOffset(0, 7),
        Size = UDim2.fromOffset(3, 25),
        BackgroundColor3 = C.purple,
        BackgroundTransparency = 1,
        BorderSizePixel = 0
    }, button)
    corner(bar, 5)
    navButtons[page.name] = button
    button.Activated:Connect(function() selectPage(page.name) end)
end
selectPage("Visual")

-- Search is intentionally inert because all four pages are empty.
Search:GetPropertyChangedSignal("Text"):Connect(function()
    -- Reserved for the later settings search implementation.
end)

-- Touch/mouse drag support
local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Floating restore bubble
local Bubble = make("TextButton", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.88, 0, 0.55, 0),
    Size = UDim2.fromOffset(52, 52),
    BackgroundColor3 = C.purple,
    Text = "K",
    TextColor3 = C.text,
    TextSize = 23,
    Font = Enum.Font.GothamBlack,
    Visible = false,
    AutoButtonColor = false
}, Screen)
corner(Bubble, 30)
gradient(Bubble, C.purple, C.blue, 35)
stroke(Bubble, C.text, 0.55, 1)

local function hideMain()
    tween(MainScale, {Scale = 0.82}, 0.18)
    tween(Main, {BackgroundTransparency = 1}, 0.18)
    task.wait(0.19)
    Main.Visible = false
    Bubble.Visible = true
    Bubble.Size = UDim2.fromOffset(8, 8)
    tween(Bubble, {Size = UDim2.fromOffset(52, 52)}, 0.25, Enum.EasingStyle.Back)
end

local function showMain()
    Bubble.Visible = false
    Main.Visible = true
    Main.BackgroundTransparency = 0.03
    MainScale.Scale = 0.82
    tween(MainScale, {Scale = 1}, 0.25, Enum.EasingStyle.Back)
end

Minimize.Activated:Connect(hideMain)
Close.Activated:Connect(hideMain)
Bubble.Activated:Connect(showMain)

-- Reveal main window after intro
task.delay(2.75, function()
    if not Screen.Parent then return end
    Main.Visible = true
    MainScale.Scale = 0.9
    tween(MainScale, {Scale = 1}, 0.35, Enum.EasingStyle.Back)
end)

local cleaned = false
local function cleanup()
    if cleaned then return end
    cleaned = true
    if Screen and Screen.Parent then Screen:Destroy() end
end
ENV.__KATSUKO_MM2_CLEANUP = cleanup

print("[KATSUKO] Test UI 0.1 loaded.")
