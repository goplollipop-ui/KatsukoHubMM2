--[[
    KATSUKO MM2 | TEST UI 0.2
    Mobile-first interface prototype.
    Empty tabs only: Visual, Theme, Settings, Config.
    No gameplay automation, ESP, remote calls, or protection bypasses.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
if not player then return end

local env = _G
if typeof(getgenv) == "function" then
    local ok, value = pcall(getgenv)
    if ok and type(value) == "table" then env = value end
end
if type(env.__KATSUKO_CLEANUP) == "function" then
    pcall(env.__KATSUKO_CLEANUP)
end

local GUI_NAME = "KATSUKO_MM2_TEST"
local function guiParent()
    if typeof(gethui) == "function" then
        local ok, value = pcall(gethui)
        if ok and value then return value end
    end
    return player:WaitForChild("PlayerGui")
end

local parent = guiParent()
local previous = parent:FindFirstChild(GUI_NAME)
if previous then previous:Destroy() end

local palette = {
    bg = Color3.fromRGB(9, 10, 14),
    sidebar = Color3.fromRGB(14, 15, 21),
    surface = Color3.fromRGB(19, 20, 28),
    surface2 = Color3.fromRGB(26, 27, 37),
    white = Color3.fromRGB(245, 245, 250),
    muted = Color3.fromRGB(137, 140, 155),
    purple = Color3.fromRGB(151, 100, 255),
    blue = Color3.fromRGB(75, 160, 255),
    pink = Color3.fromRGB(245, 82, 148)
}

local function new(className, properties, target)
    local object = Instance.new(className)
    for key, value in pairs(properties) do object[key] = value end
    object.Parent = target
    return object
end

local function round(object, radius)
    new("UICorner", {CornerRadius = UDim.new(0, radius)}, object)
end

local function outline(object, color, transparency, thickness)
    return new("UIStroke", {
        Color = color or palette.purple,
        Transparency = transparency or 0.65,
        Thickness = thickness or 1
    }, object)
end

local function addGradient(object, first, last, rotation)
    new("UIGradient", {
        Color = ColorSequence.new(first, last),
        Rotation = rotation or 0
    }, object)
end

local function animate(object, properties, duration, style)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.22, style or Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out),
        properties
    )
    animation:Play()
    return animation
end

local screen = new("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 99999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, parent)

local uiScale = new("UIScale", {Scale = 1}, screen)
local function refreshScale()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    -- Keep comfortable margins on narrow Android screens.
    uiScale.Scale = math.clamp(math.min(viewport.X / 720, viewport.Y / 540), 0.48, 1)
end
refreshScale()
if Workspace.CurrentCamera then
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(refreshScale)
end

-- Intro
local intro = new("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = palette.bg,
    BorderSizePixel = 0,
    ZIndex = 100
}, screen)

local introGlow = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.40),
    Size = UDim2.fromOffset(220, 220),
    BackgroundColor3 = palette.purple,
    BackgroundTransparency = 0.91,
    BorderSizePixel = 0,
    ZIndex = 101
}, intro)
round(introGlow, 200)

local introMark = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.39),
    Size = UDim2.fromOffset(82, 82),
    BackgroundColor3 = palette.surface2,
    BorderSizePixel = 0,
    ZIndex = 102
}, intro)
round(introMark, 23)
outline(introMark, palette.purple, 0.15, 1.5)
addGradient(introMark, Color3.fromRGB(37, 29, 59), Color3.fromRGB(17, 26, 44), 45)

new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "K",
    TextColor3 = palette.white,
    TextSize = 45,
    Font = Enum.Font.GothamBlack,
    ZIndex = 103
}, introMark)

local introName = new("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.fromScale(0.5, 0.555),
    Size = UDim2.fromOffset(340, 42),
    BackgroundTransparency = 1,
    Text = "KATSUKO",
    TextColor3 = palette.white,
    TextTransparency = 1,
    TextSize = 30,
    Font = Enum.Font.GothamBlack,
    ZIndex = 103
}, intro)

local introCaption = new("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.fromScale(0.5, 0.625),
    Size = UDim2.fromOffset(340, 22),
    BackgroundTransparency = 1,
    Text = "A DIFFERENT WAY TO SEE MM2",
    TextColor3 = palette.muted,
    TextTransparency = 1,
    TextSize = 10,
    Font = Enum.Font.GothamMedium,
    ZIndex = 103
}, intro)

local progressBack = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.fromScale(0.5, 0.715),
    Size = UDim2.fromOffset(205, 4),
    BackgroundColor3 = palette.surface2,
    BorderSizePixel = 0,
    ZIndex = 103
}, intro)
round(progressBack, 5)

local progress = new("Frame", {
    Size = UDim2.fromScale(0, 1),
    BackgroundColor3 = palette.purple,
    BorderSizePixel = 0,
    ZIndex = 104
}, progressBack)
round(progress, 5)
addGradient(progress, palette.purple, palette.blue, 0)

local introStatus = new("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.fromScale(0.5, 0.75),
    Size = UDim2.fromOffset(260, 18),
    BackgroundTransparency = 1,
    Text = "PREPARING YOUR WORKSPACE",
    TextColor3 = palette.muted,
    TextTransparency = 1,
    TextSize = 9,
    Font = Enum.Font.GothamMedium,
    ZIndex = 103
}, intro)

for index = 1, 18 do
    local dot = new("Frame", {
        Size = UDim2.fromOffset(3, 3),
        Position = UDim2.fromScale(math.random(), math.random()),
        BackgroundColor3 = index % 2 == 0 and palette.purple or palette.blue,
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        ZIndex = 101
    }, intro)
    round(dot, 5)
end

-- Main window
local main = new("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.53),
    Size = UDim2.fromOffset(680, 500),
    BackgroundColor3 = palette.bg,
    BorderSizePixel = 0,
    Visible = false,
    ClipsDescendants = true
}, screen)
round(main, 15)
outline(main, Color3.fromRGB(75, 69, 100), 0.42, 1)

local mainScale = new("UIScale", {Scale = 0.92}, main)

local top = new("Frame", {
    Size = UDim2.new(1, 0, 0, 62),
    BackgroundColor3 = Color3.fromRGB(12, 13, 18),
    BorderSizePixel = 0
}, main)

local brandIcon = new("Frame", {
    Position = UDim2.fromOffset(15, 12),
    Size = UDim2.fromOffset(38, 38),
    BackgroundColor3 = palette.purple,
    BorderSizePixel = 0
}, top)
round(brandIcon, 11)
addGradient(brandIcon, palette.purple, palette.blue, 35)
new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "K",
    TextColor3 = palette.white,
    TextSize = 22,
    Font = Enum.Font.GothamBlack
}, brandIcon)

new("TextLabel", {
    Position = UDim2.fromOffset(62, 10),
    Size = UDim2.fromOffset(155, 22),
    BackgroundTransparency = 1,
    Text = "KATSUKO",
    TextColor3 = palette.white,
    TextSize = 15,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)
new("TextLabel", {
    Position = UDim2.fromOffset(63, 32),
    Size = UDim2.fromOffset(155, 14),
    BackgroundTransparency = 1,
    Text = "MM2  /  TEST BUILD",
    TextColor3 = palette.muted,
    TextSize = 9,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)

local search = new("TextBox", {
    Position = UDim2.new(1, -155, 0, 15),
    Size = UDim2.fromOffset(92, 32),
    BackgroundColor3 = palette.surface2,
    Text = "",
    PlaceholderText = "⌕ Search",
    PlaceholderColor3 = palette.muted,
    TextColor3 = palette.white,
    TextSize = 10,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
}, top)
round(search, 8)

local minimize = new("TextButton", {
    Position = UDim2.new(1, -55, 0, 15),
    Size = UDim2.fromOffset(23, 32),
    BackgroundColor3 = palette.surface2,
    Text = "—",
    TextColor3 = palette.white,
    TextSize = 14,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, top)
round(minimize, 8)

local close = new("TextButton", {
    Position = UDim2.new(1, -27, 0, 15),
    Size = UDim2.fromOffset(23, 32),
    BackgroundColor3 = Color3.fromRGB(54, 29, 43),
    Text = "×",
    TextColor3 = palette.pink,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, top)
round(close, 8)

-- Sidebar
local sidebar = new("Frame", {
    Position = UDim2.fromOffset(10, 72),
    Size = UDim2.new(0, 150, 1, -82),
    BackgroundColor3 = palette.sidebar,
    BorderSizePixel = 0
}, main)
round(sidebar, 11)

new("TextLabel", {
    Position = UDim2.fromOffset(13, 14),
    Size = UDim2.new(1, -24, 0, 17),
    BackgroundTransparency = 1,
    Text = "MENU",
    TextColor3 = palette.muted,
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, sidebar)

local nav = new("Frame", {
    Position = UDim2.fromOffset(7, 42),
    Size = UDim2.new(1, -14, 0, 190),
    BackgroundTransparency = 1
}, sidebar)
new("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, nav)

new("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -12),
    Size = UDim2.new(1, -18, 0, 25),
    BackgroundTransparency = 1,
    Text = "KATSUKO  •  0.2",
    TextColor3 = palette.muted,
    TextSize = 8,
    Font = Enum.Font.GothamMedium
}, sidebar)

-- Content area
local content = new("Frame", {
    Position = UDim2.fromOffset(170, 72),
    Size = UDim2.new(1, -180, 1, -82),
    BackgroundColor3 = palette.sidebar,
    BorderSizePixel = 0
}, main)
round(content, 11)

local pageTitle = new("TextLabel", {
    Position = UDim2.fromOffset(18, 15),
    Size = UDim2.new(1, -36, 0, 25),
    BackgroundTransparency = 1,
    Text = "VISUAL",
    TextColor3 = palette.white,
    TextSize = 17,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left
}, content)

new("TextLabel", {
    Position = UDim2.fromOffset(18, 39),
    Size = UDim2.new(1, -36, 0, 18),
    BackgroundTransparency = 1,
    Text = "Manage your interface workspace",
    TextColor3 = palette.muted,
    TextSize = 9,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
}, content)

new("Frame", {
    Position = UDim2.fromOffset(18, 65),
    Size = UDim2.new(1, -36, 0, 1),
    BackgroundColor3 = palette.surface2,
    BorderSizePixel = 0
}, content)

local emptyMark = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.49, -19),
    Size = UDim2.fromOffset(64, 64),
    BackgroundColor3 = palette.surface2,
    BorderSizePixel = 0
}, content)
round(emptyMark, 18)
outline(emptyMark, palette.purple, 0.7, 1)
new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "✦",
    TextColor3 = palette.purple,
    TextSize = 27,
    Font = Enum.Font.GothamBold
}, emptyMark)

local emptyTitle = new("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0.49, 22),
    Size = UDim2.new(1, -30, 0, 24),
    BackgroundTransparency = 1,
    Text = "A clean canvas",
    TextColor3 = palette.white,
    TextSize = 13,
    Font = Enum.Font.GothamBold
}, content)

local emptyDescription = new("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0.49, 48),
    Size = UDim2.new(1, -48, 0, 34),
    BackgroundTransparency = 1,
    Text = "This section is intentionally empty in test build 0.2.",
    TextColor3 = palette.muted,
    TextSize = 9,
    Font = Enum.Font.Gotham,
    TextWrapped = true
}, content)

local pages = {
    {name = "Visual", icon = "◈"},
    {name = "Theme", icon = "✧"},
    {name = "Settings", icon = "⚙"},
    {name = "Config", icon = "▤"}
}
local navButtons = {}

local function selectPage(name)
    pageTitle.Text = string.upper(name)
    emptyTitle.Text = name .. " workspace"
    emptyDescription.Text = "This section is intentionally empty in test build 0.2."
    for pageName, button in pairs(navButtons) do
        local selected = pageName == name
        animate(button, {
            BackgroundColor3 = selected and Color3.fromRGB(47, 37, 69) or palette.sidebar,
            TextColor3 = selected and palette.white or palette.muted
        }, 0.16)
        local indicator = button:FindFirstChild("Indicator")
        if indicator then
            animate(indicator, {BackgroundTransparency = selected and 0 or 1}, 0.16)
        end
    end
end

for index, page in ipairs(pages) do
    local button = new("TextButton", {
        Name = page.name,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = palette.sidebar,
        Text = "   " .. page.icon .. "     " .. page.name,
        TextColor3 = palette.muted,
        TextSize = 10,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        LayoutOrder = index
    }, nav)
    round(button, 8)
    local indicator = new("Frame", {
        Name = "Indicator",
        Position = UDim2.fromOffset(0, 7),
        Size = UDim2.fromOffset(3, 24),
        BackgroundColor3 = palette.purple,
        BackgroundTransparency = 1,
        BorderSizePixel = 0
    }, button)
    round(indicator, 4)
    navButtons[page.name] = button
    button.Activated:Connect(function() selectPage(page.name) end)
end
selectPage("Visual")

-- Drag: dedicated title/brand area so search and window buttons remain clickable.
local dragZone = new("TextButton", {
    Name = "DragZone",
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.fromOffset(250, 62),
    BackgroundTransparency = 1,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 20
}, top)

local dragging = false
local dragInput = nil
local dragStart = nil
local startPosition = nil

dragZone.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragInput = input
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    local isMouseMove = input.UserInputType == Enum.UserInputType.MouseMovement
    local isTouchMove = input.UserInputType == Enum.UserInputType.Touch
        and dragInput ~= nil and input == dragInput
    if isMouseMove or isTouchMove then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
        dragInput = nil
    end
end)

-- Floating K button
local bubble = new("TextButton", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.88, 0, 0.55, 0),
    Size = UDim2.fromOffset(50, 50),
    BackgroundColor3 = palette.purple,
    Text = "K",
    TextColor3 = palette.white,
    TextSize = 22,
    Font = Enum.Font.GothamBlack,
    Visible = false,
    AutoButtonColor = false
}, screen)
round(bubble, 30)
addGradient(bubble, palette.purple, palette.blue, 35)
outline(bubble, palette.white, 0.6, 1)

local function minimizeWindow()
    animate(mainScale, {Scale = 0.82}, 0.17)
    task.wait(0.17)
    main.Visible = false
    bubble.Visible = true
    bubble.Size = UDim2.fromOffset(5, 5)
    animate(bubble, {Size = UDim2.fromOffset(50, 50)}, 0.23, Enum.EasingStyle.Back)
end

local function restoreWindow()
    bubble.Visible = false
    main.Visible = true
    mainScale.Scale = 0.82
    animate(mainScale, {Scale = 1}, 0.24, Enum.EasingStyle.Back)
end

minimize.Activated:Connect(minimizeWindow)
close.Activated:Connect(minimizeWindow)
bubble.Activated:Connect(restoreWindow)

local introDone = false
task.spawn(function()
    animate(introMark, {Rotation = 180}, 1.5, Enum.EasingStyle.Quart)
    animate(introGlow, {Size = UDim2.fromOffset(270, 270)}, 1.3, Enum.EasingStyle.Sine)
    animate(introName, {TextTransparency = 0}, 0.55)
    animate(introCaption, {TextTransparency = 0}, 0.75)
    animate(introStatus, {TextTransparency = 0}, 0.85)
    animate(progress, {Size = UDim2.fromScale(1, 1)}, 1.65)
    task.wait(2.0)
    main.Visible = true
    animate(mainScale, {Scale = 1}, 0.3, Enum.EasingStyle.Back)
    animate(intro, {BackgroundTransparency = 1}, 0.35)
    for _, item in ipairs(intro:GetDescendants()) do
        if item:IsA("TextLabel") then
            animate(item, {TextTransparency = 1}, 0.2)
        elseif item:IsA("Frame") then
            animate(item, {BackgroundTransparency = 1}, 0.2)
        end
    end
    task.wait(0.25)
    if intro.Parent then intro:Destroy() end
    introDone = true
end)

local cleaned = false
local function cleanup()
    if cleaned then return end
    cleaned = true
    if screen and screen.Parent then screen:Destroy() end
end
env.__KATSUKO_CLEANUP = cleanup

print("[KATSUKO] MM2 test UI 0.2 loaded")
