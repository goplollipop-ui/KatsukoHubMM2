--[[
    KATSUKO MM2 | TEST BUILD 0.3
    Delta Android / Roblox client GUI prototype.

    UI:
      - Compact dark two-column card layout inspired by the supplied reference.
      - ASCII-only navigation labels (avoids missing-glyph square symbols).
      - Touch/mouse draggable main window and floating K button.
      - Empty Theme, Settings and Config pages.

    Visual:
      - 20 client-side aura presets for the local character only.
      - Each preset changes the orbit ring, glow, light and particle behavior.
      - Optional translucent sphere around the local character.
      - All visual objects are cleaned up on disable, respawn or script reload.

    No player tracking, ESP, aim automation, remote calls or anti-cheat bypasses.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
if not Player then
    warn("[KATSUKO] LocalPlayer unavailable.")
    return
end

local ENV = _G
if typeof(getgenv) == "function" then
    local ok, result = pcall(getgenv)
    if ok and type(result) == "table" then
        ENV = result
    end
end

if type(ENV.__KATSUKO_MM2_CLEANUP) == "function" then
    pcall(ENV.__KATSUKO_MM2_CLEANUP)
end

local GUI_NAME = "KATSUKO_MM2_TEST_03"

local function getGuiParent()
    if typeof(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then
            return result
        end
    end
    return Player:WaitForChild("PlayerGui")
end

local GuiParent = getGuiParent()
local OldGui = GuiParent:FindFirstChild(GUI_NAME)
if OldGui then
    OldGui:Destroy()
end

local Palette = {
    Background = Color3.fromRGB(9, 10, 14),
    Header = Color3.fromRGB(12, 13, 18),
    Sidebar = Color3.fromRGB(14, 15, 21),
    Panel = Color3.fromRGB(19, 20, 28),
    Panel2 = Color3.fromRGB(26, 27, 37),
    Card = Color3.fromRGB(24, 25, 34),
    White = Color3.fromRGB(245, 245, 250),
    Muted = Color3.fromRGB(137, 140, 155),
    Purple = Color3.fromRGB(151, 100, 255),
    Blue = Color3.fromRGB(75, 160, 255),
    Pink = Color3.fromRGB(245, 82, 148),
    Green = Color3.fromRGB(80, 220, 160),
    Red = Color3.fromRGB(240, 85, 105)
}

local function New(ClassName, Properties, Parent)
    local Object = Instance.new(ClassName)
    for Key, Value in pairs(Properties) do
        Object[Key] = Value
    end
    Object.Parent = Parent
    return Object
end

local function Round(Object, Radius)
    New("UICorner", {
        CornerRadius = UDim.new(0, Radius)
    }, Object)
end

local function Outline(Object, Color, Transparency, Thickness)
    return New("UIStroke", {
        Color = Color or Palette.Purple,
        Transparency = Transparency == nil and 0.65 or Transparency,
        Thickness = Thickness or 1
    }, Object)
end

local function Gradient(Object, ColorA, ColorB, Rotation)
    New("UIGradient", {
        Color = ColorSequence.new(ColorA, ColorB),
        Rotation = Rotation or 0
    }, Object)
end

local function Animate(Object, Properties, Duration, Style)
    local Animation = TweenService:Create(
        Object,
        TweenInfo.new(
            Duration or 0.22,
            Style or Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out
        ),
        Properties
    )
    Animation:Play()
    return Animation
end

local function AddText(Parent, Text, Position, Size, TextSize, Color, Font, Align)
    return New("TextLabel", {
        Position = Position,
        Size = Size,
        BackgroundTransparency = 1,
        Text = Text,
        TextColor3 = Color or Palette.White,
        TextSize = TextSize or 12,
        Font = Font or Enum.Font.Gotham,
        TextXAlignment = Align or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    }, Parent)
end

local Screen = New("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 99999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, GuiParent)

local RootScale = New("UIScale", {
    Scale = 1
}, Screen)

local function UpdateScale()
    local Camera = Workspace.CurrentCamera
    if not Camera then return end
    local Viewport = Camera.ViewportSize
    RootScale.Scale = math.clamp(
        math.min(Viewport.X / 720, Viewport.Y / 540),
        0.48,
        1
    )
end

UpdateScale()
if Workspace.CurrentCamera then
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
end

-- =========================================================
-- AURA ENGINE: local character visuals only
-- =========================================================

local AuraPresets = {
    {Name="Violet Pulse",   A=Color3.fromRGB(163,85,255),  B=Color3.fromRGB(75,125,255),  Radius=3.0, Height=0.15, Rate=24, Speed=2.2, Size=0.42, Light=2.0, Wave=0.18, Sphere=0.78},
    {Name="Crimson Flare",  A=Color3.fromRGB(255,66,85),   B=Color3.fromRGB(255,155,75),  Radius=3.2, Height=0.10, Rate=28, Speed=3.0, Size=0.48, Light=2.4, Wave=0.26, Sphere=0.82},
    {Name="Ocean Drive",    A=Color3.fromRGB(50,175,255),  B=Color3.fromRGB(45,95,235),   Radius=3.1, Height=0.30, Rate=22, Speed=1.8, Size=0.38, Light=1.8, Wave=0.14, Sphere=0.82},
    {Name="Emerald",        A=Color3.fromRGB(55,255,170),  B=Color3.fromRGB(35,170,115),  Radius=2.8, Height=0.00, Rate=20, Speed=1.7, Size=0.40, Light=2.0, Wave=0.12, Sphere=0.80},
    {Name="Golden Hour",    A=Color3.fromRGB(255,205,70),  B=Color3.fromRGB(255,115,35),  Radius=3.3, Height=0.20, Rate=25, Speed=2.6, Size=0.46, Light=2.2, Wave=0.20, Sphere=0.82},
    {Name="Arctic",         A=Color3.fromRGB(185,245,255), B=Color3.fromRGB(90,170,255),  Radius=3.0, Height=0.35, Rate=18, Speed=1.5, Size=0.34, Light=1.8, Wave=0.10, Sphere=0.84},
    {Name="Rose",           A=Color3.fromRGB(255,105,185), B=Color3.fromRGB(175,85,255),  Radius=2.9, Height=0.10, Rate=25, Speed=2.0, Size=0.42, Light=2.0, Wave=0.17, Sphere=0.80},
    {Name="Toxic",          A=Color3.fromRGB(195,255,45),  B=Color3.fromRGB(65,210,80),   Radius=3.4, Height=0.25, Rate=30, Speed=2.8, Size=0.43, Light=2.2, Wave=0.28, Sphere=0.82},
    {Name="Phantom",        A=Color3.fromRGB(95,85,180),   B=Color3.fromRGB(205,195,255), Radius=3.0, Height=0.4, Rate=15, Speed=1.3, Size=0.52, Light=1.5, Wave=0.10, Sphere=0.88},
    {Name="Solar",          A=Color3.fromRGB(255,245,135), B=Color3.fromRGB(255,135,40),  Radius=3.5, Height=0.15, Rate=32, Speed=3.2, Size=0.38, Light=2.8, Wave=0.25, Sphere=0.78},
    {Name="Cyber",          A=Color3.fromRGB(0,255,225),   B=Color3.fromRGB(0,115,255),   Radius=3.1, Height=0.0, Rate=26, Speed=2.4, Size=0.32, Light=2.5, Wave=0.16, Sphere=0.78},
    {Name="Inferno",        A=Color3.fromRGB(255,105,35),  B=Color3.fromRGB(255,35,65),   Radius=3.3, Height=0.1, Rate=35, Speed=3.8, Size=0.48, Light=2.7, Wave=0.30, Sphere=0.84},
    {Name="Amethyst",       A=Color3.fromRGB(205,125,255), B=Color3.fromRGB(105,60,205),  Radius=2.8, Height=0.3, Rate=19, Speed=1.6, Size=0.48, Light=1.8, Wave=0.12, Sphere=0.80},
    {Name="Lime",           A=Color3.fromRGB(220,255,80),  B=Color3.fromRGB(120,215,35),  Radius=3.0, Height=0.05, Rate=24, Speed=2.5, Size=0.35, Light=2.0, Wave=0.18, Sphere=0.82},
    {Name="Glacier",        A=Color3.fromRGB(120,255,250), B=Color3.fromRGB(145,190,255), Radius=3.5, Height=0.4, Rate=17, Speed=1.4, Size=0.55, Light=1.9, Wave=0.10, Sphere=0.86},
    {Name="Cotton Candy",   A=Color3.fromRGB(255,145,220), B=Color3.fromRGB(130,170,255), Radius=2.9, Height=0.2, Rate=23, Speed=2.0, Size=0.45, Light=1.8, Wave=0.15, Sphere=0.82},
    {Name="White Nova",     A=Color3.fromRGB(255,255,255), B=Color3.fromRGB(170,205,255), Radius=3.2, Height=0.25, Rate=20, Speed=2.1, Size=0.42, Light=2.6, Wave=0.14, Sphere=0.78},
    {Name="Dark Matter",    A=Color3.fromRGB(105,75,155),  B=Color3.fromRGB(45,35,80),    Radius=3.4, Height=0.0, Rate=16, Speed=1.7, Size=0.50, Light=1.2, Wave=0.22, Sphere=0.90},
    {Name="Prism",          A=Color3.fromRGB(255,90,160),  B=Color3.fromRGB(70,210,255),  Radius=3.1, Height=0.3, Rate=29, Speed=2.7, Size=0.40, Light=2.5, Wave=0.22, Sphere=0.80},
    {Name="Neon Mint",      A=Color3.fromRGB(110,255,205), B=Color3.fromRGB(45,210,235),  Radius=2.7, Height=0.1, Rate=22, Speed=1.9, Size=0.36, Light=2.1, Wave=0.13, Sphere=0.79}
}

local AuraEnabled = false
local SphereEnabled = false
local SelectedAura = 1
local AuraObjects = {}
local AuraConnection = nil
local CharacterConnection = nil

local function ClearAuraObjects()
    if AuraConnection then
        AuraConnection:Disconnect()
        AuraConnection = nil
    end
    for _, Object in ipairs(AuraObjects) do
        if Object and Object.Parent then
            Object:Destroy()
        end
    end
    table.clear(AuraObjects)
end

local function CreateAuraObjects()
    ClearAuraObjects()
    if not AuraEnabled then return end

    local Character = Player.Character
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")
    if not Root then return end

    local Preset = AuraPresets[SelectedAura]
    local Attachment = New("Attachment", {
        Name = "KatsukoAuraAttachment"
    }, Root)
    table.insert(AuraObjects, Attachment)

    local Light = New("PointLight", {
        Name = "KatsukoAuraLight",
        Color = Preset.A,
        Brightness = Preset.Light,
        Range = 12,
        Shadows = false
    }, Attachment)
    table.insert(AuraObjects, Light)

    local Emitter = New("ParticleEmitter", {
        Name = "KatsukoAuraParticles",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(Preset.A, Preset.B),
        LightEmission = 0.85,
        LightInfluence = 0,
        Rate = Preset.Rate,
        Lifetime = NumberRange.new(0.65, 1.35),
        Speed = NumberRange.new(Preset.Speed * 0.45, Preset.Speed),
        SpreadAngle = Vector2.new(180, 180),
        Rotation = NumberRange.new(0, 360),
        RotSpeed = NumberRange.new(-100, 100),
        Drag = 1,
        EmissionDirection = Enum.NormalId.Top,
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, Preset.Size),
            NumberSequenceKeypoint.new(0.55, Preset.Size * 0.65),
            NumberSequenceKeypoint.new(1, 0)
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.08),
            NumberSequenceKeypoint.new(1, 1)
        })
    }, Attachment)
    table.insert(AuraObjects, Emitter)

    local Highlight = New("Highlight", {
        Name = "KatsukoAuraHighlight",
        Adornee = Character,
        FillColor = Preset.A,
        OutlineColor = Preset.B,
        FillTransparency = 0.88,
        OutlineTransparency = 0.35,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    }, Character)
    table.insert(AuraObjects, Highlight)

    local RingNodes = {}
    local NodeCount = 28
    for Index = 1, NodeCount do
        local Node = New("Part", {
            Name = "KatsukoAuraRingNode",
            Shape = Enum.PartType.Ball,
            Size = Vector3.new(0.16, 0.16, 0.16),
            Material = Enum.Material.Neon,
            Color = (Index % 2 == 0) and Preset.A or Preset.B,
            Transparency = 0.08,
            Anchored = true,
            CanCollide = false,
            CanTouch = false,
            CanQuery = false,
            CastShadow = false
        }, Workspace)
        table.insert(AuraObjects, Node)
        table.insert(RingNodes, Node)
    end

    local Sphere = nil
    if SphereEnabled then
        Sphere = New("Part", {
            Name = "KatsukoAuraSphere",
            Shape = Enum.PartType.Ball,
            Size = Vector3.new(Preset.Radius * 2.45, Preset.Radius * 2.45, Preset.Radius * 2.45),
            Material = Enum.Material.ForceField,
            Color = Preset.A,
            Transparency = Preset.Sphere,
            Anchored = true,
            CanCollide = false,
            CanTouch = false,
            CanQuery = false,
            CastShadow = false
        }, Workspace)
        table.insert(AuraObjects, Sphere)
    end

    local Started = os.clock()
    AuraConnection = RunService.Heartbeat:Connect(function()
        if not Root.Parent then
            ClearAuraObjects()
            return
        end

        local Now = os.clock() - Started
        local Center = Root.Position + Vector3.new(0, -2.25 + Preset.Height, 0)
        local Radius = Preset.Radius + math.sin(Now * 2.2) * Preset.Wave

        for Index, Node in ipairs(RingNodes) do
            if Node.Parent then
                local Angle = (Index / NodeCount) * math.pi * 2 + Now * 0.9
                local Bob = math.sin(Now * 2.5 + Index * 0.35) * 0.09
                local Position = Center + Vector3.new(
                    math.cos(Angle) * Radius,
                    Bob,
                    math.sin(Angle) * Radius
                )
                Node.CFrame = CFrame.new(Position)
            end
        end

        if Sphere and Sphere.Parent then
            local SphereSize = Preset.Radius * 2.45 + math.sin(Now * 1.8) * 0.12
            Sphere.Size = Vector3.new(SphereSize, SphereSize, SphereSize)
            Sphere.CFrame = CFrame.new(Root.Position + Vector3.new(0, 0.25, 0))
        end
    end)
end

local function SetAuraEnabled(Value)
    AuraEnabled = Value
    if AuraEnabled then
        CreateAuraObjects()
    else
        ClearAuraObjects()
    end
end

local function SetSelectedAura(Index)
    SelectedAura = math.clamp(Index, 1, #AuraPresets)
    if AuraEnabled then
        CreateAuraObjects()
    end
end

local function SetSphereEnabled(Value)
    SphereEnabled = Value
    if AuraEnabled then
        CreateAuraObjects()
    end
end

local function OnCharacterAdded()
    task.wait(1)
    if AuraEnabled then
        CreateAuraObjects()
    end
end

CharacterConnection = Player.CharacterAdded:Connect(OnCharacterAdded)

-- =========================================================
-- INTRO
-- =========================================================

local Intro = New("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Palette.Background,
    BorderSizePixel = 0,
    ZIndex = 100
}, Screen)

local IntroGlow = New("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.39),
    Size = UDim2.fromOffset(230, 230),
    BackgroundColor3 = Palette.Purple,
    BackgroundTransparency = 0.92,
    BorderSizePixel = 0,
    ZIndex = 101
}, Intro)
Round(IntroGlow, 200)

local IntroLogo = New("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.39),
    Size = UDim2.fromOffset(84, 84),
    BackgroundColor3 = Palette.Panel2,
    BorderSizePixel = 0,
    ZIndex = 102
}, Intro)
Round(IntroLogo, 22)
Outline(IntroLogo, Palette.Purple, 0.18, 1.4)
Gradient(IntroLogo, Color3.fromRGB(39, 29, 62), Color3.fromRGB(17, 26, 43), 45)

New("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "K",
    TextColor3 = Palette.White,
    TextSize = 45,
    Font = Enum.Font.GothamBlack,
    ZIndex = 103
}, IntroLogo)

local IntroTitle = AddText(
    Intro, "KATSUKO",
    UDim2.new(0.5, -170, 0.56, 0),
    UDim2.fromOffset(340, 42), 30, Palette.White,
    Enum.Font.GothamBlack, Enum.TextXAlignment.Center
)
IntroTitle.TextTransparency = 1
IntroTitle.ZIndex = 103

local IntroSubtitle = AddText(
    Intro, "MM2  /  VISUAL INTERFACE",
    UDim2.new(0.5, -170, 0.63, 0),
    UDim2.fromOffset(340, 22), 10, Palette.Muted,
    Enum.Font.GothamMedium, Enum.TextXAlignment.Center
)
IntroSubtitle.TextTransparency = 1
IntroSubtitle.ZIndex = 103

local ProgressBack = New("Frame", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.fromScale(0.5, 0.715),
    Size = UDim2.fromOffset(205, 4),
    BackgroundColor3 = Palette.Panel2,
    BorderSizePixel = 0,
    ZIndex = 103
}, Intro)
Round(ProgressBack, 5)

local Progress = New("Frame", {
    Size = UDim2.fromScale(0, 1),
    BackgroundColor3 = Palette.Purple,
    BorderSizePixel = 0,
    ZIndex = 104
}, ProgressBack)
Round(Progress, 5)
Gradient(Progress, Palette.Purple, Palette.Blue, 0)

local LoadingText = AddText(
    Intro, "LOADING WORKSPACE",
    UDim2.new(0.5, -130, 0.75, 0),
    UDim2.fromOffset(260, 18), 9, Palette.Muted,
    Enum.Font.GothamMedium, Enum.TextXAlignment.Center
)
LoadingText.TextTransparency = 1
LoadingText.ZIndex = 103

for Index = 1, 18 do
    local Dot = New("Frame", {
        Size = UDim2.fromOffset(3, 3),
        Position = UDim2.fromScale(math.random(), math.random()),
        BackgroundColor3 = Index % 2 == 0 and Palette.Purple or Palette.Blue,
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        ZIndex = 101
    }, Intro)
    Round(Dot, 5)
end

-- =========================================================
-- MAIN UI
-- =========================================================

local Main = New("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.53),
    Size = UDim2.fromOffset(720, 510),
    BackgroundColor3 = Palette.Background,
    BorderSizePixel = 0,
    Visible = false,
    ClipsDescendants = true
}, Screen)
Round(Main, 14)
Outline(Main, Color3.fromRGB(74, 68, 96), 0.43, 1)

local MainScale = New("UIScale", {
    Scale = 0.91
}, Main)

local Header = New("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = Palette.Header,
    BorderSizePixel = 0
}, Main)

local BrandIcon = New("Frame", {
    Position = UDim2.fromOffset(14, 10),
    Size = UDim2.fromOffset(37, 37),
    BackgroundColor3 = Palette.Purple,
    BorderSizePixel = 0
}, Header)
Round(BrandIcon, 10)
Gradient(BrandIcon, Palette.Purple, Palette.Blue, 35)

New("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "K",
    TextColor3 = Palette.White,
    TextSize = 22,
    Font = Enum.Font.GothamBlack
}, BrandIcon)

AddText(
    Header, "KATSUKO",
    UDim2.fromOffset(60, 7),
    UDim2.fromOffset(140, 22), 14, Palette.White,
    Enum.Font.GothamBlack
)

AddText(
    Header, "MM2  /  TEST BUILD 0.3",
    UDim2.fromOffset(61, 29),
    UDim2.fromOffset(160, 15), 8, Palette.Muted,
    Enum.Font.GothamMedium
)

local Search = New("TextBox", {
    Position = UDim2.new(1, -151, 0, 12),
    Size = UDim2.fromOffset(91, 33),
    BackgroundColor3 = Palette.Panel2,
    Text = "",
    PlaceholderText = "Search",
    PlaceholderColor3 = Palette.Muted,
    TextColor3 = Palette.White,
    TextSize = 10,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
}, Header)
Round(Search, 8)

local Minimize = New("TextButton", {
    Position = UDim2.new(1, -53, 0, 12),
    Size = UDim2.fromOffset(22, 33),
    BackgroundColor3 = Palette.Panel2,
    Text = "-",
    TextColor3 = Palette.White,
    TextSize = 15,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)
Round(Minimize, 7)

local Close = New("TextButton", {
    Position = UDim2.new(1, -26, 0, 12),
    Size = UDim2.fromOffset(22, 33),
    BackgroundColor3 = Color3.fromRGB(54, 29, 43),
    Text = "X",
    TextColor3 = Palette.Pink,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)
Round(Close, 7)

local Sidebar = New("Frame", {
    Position = UDim2.fromOffset(9, 67),
    Size = UDim2.new(0, 148, 1, -76),
    BackgroundColor3 = Palette.Sidebar,
    BorderSizePixel = 0
}, Main)
Round(Sidebar, 10)

AddText(
    Sidebar, "SELECT PAGE",
    UDim2.fromOffset(13, 12),
    UDim2.new(1, -24, 0, 19), 9, Palette.Muted,
    Enum.Font.GothamBold
)

local Nav = New("Frame", {
    Position = UDim2.fromOffset(7, 39),
    Size = UDim2.new(1, -14, 0, 190),
    BackgroundTransparency = 1
}, Sidebar)

New("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Nav)

AddText(
    Sidebar, "KATSUKO  /  0.3",
    UDim2.new(0, 10, 1, -32),
    UDim2.new(1, -20, 0, 18), 8, Palette.Muted,
    Enum.Font.GothamMedium, Enum.TextXAlignment.Center
)

local Content = New("Frame", {
    Position = UDim2.fromOffset(166, 67),
    Size = UDim2.new(1, -175, 1, -76),
    BackgroundColor3 = Palette.Sidebar,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, Main)
Round(Content, 10)

local PageTitle = AddText(
    Content, "VISUAL",
    UDim2.fromOffset(16, 10),
    UDim2.new(1, -32, 0, 24), 16, Palette.White,
    Enum.Font.GothamBlack
)

local PageSubtitle = AddText(
    Content, "Visual effects and local appearance",
    UDim2.fromOffset(17, 34),
    UDim2.new(1, -34, 0, 18), 9, Palette.Muted,
    Enum.Font.Gotham
)

New("Frame", {
    Position = UDim2.fromOffset(16, 58),
    Size = UDim2.new(1, -32, 0, 1),
    BackgroundColor3 = Palette.Panel2,
    BorderSizePixel = 0
}, Content)

local Pages = {
    {Name = "Visual", Code = "V"},
    {Name = "Theme", Code = "T"},
    {Name = "Settings", Code = "S"},
    {Name = "Config", Code = "C"}
}

local NavButtons = {}
local CurrentPage = "Visual"
local AuraPage
local EmptyPage

local function ClearContentPages()
    if AuraPage then
        AuraPage:Destroy()
        AuraPage = nil
    end
    if EmptyPage then
        EmptyPage:Destroy()
        EmptyPage = nil
    end
end

local function BuildEmptyPage(Name)
    EmptyPage = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 60),
        Size = UDim2.new(1, 0, 1, -60)
    }, Content)

    local Mark = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.46, -10),
        Size = UDim2.fromOffset(60, 60),
        BackgroundColor3 = Palette.Panel2,
        BorderSizePixel = 0
    }, EmptyPage)
    Round(Mark, 16)
    Outline(Mark, Palette.Purple, 0.72, 1)

    AddText(
        Mark, "K",
        UDim2.fromScale(0, 0),
        UDim2.fromScale(1, 1), 25, Palette.Purple,
        Enum.Font.GothamBlack, Enum.TextXAlignment.Center
    )

    local Title = AddText(
        EmptyPage, Name .. " page",
        UDim2.new(0.5, -130, 0.46, 28),
        UDim2.fromOffset(260, 24), 13, Palette.White,
        Enum.Font.GothamBold, Enum.TextXAlignment.Center
    )

    local Desc = AddText(
        EmptyPage, "This section is empty in the test build.",
        UDim2.new(0.5, -170, 0.46, 53),
        UDim2.fromOffset(340, 28), 9, Palette.Muted,
        Enum.Font.Gotham, Enum.TextXAlignment.Center
    )
    Desc.TextWrapped = true
end

local function BuildAuraPage()
    AuraPage = New("Frame", {
        Name = "AuraPage",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 60),
        Size = UDim2.new(1, 0, 1, -60)
    }, Content)

    local ControlBar = New("Frame", {
        Position = UDim2.fromOffset(13, 7),
        Size = UDim2.new(1, -26, 0, 48),
        BackgroundColor3 = Palette.Panel,
        BorderSizePixel = 0
    }, AuraPage)
    Round(ControlBar, 8)
    Outline(ControlBar, Palette.Panel2, 0.2, 1)

    AddText(
        ControlBar, "AURA STUDIO",
        UDim2.fromOffset(11, 5),
        UDim2.fromOffset(120, 17), 10, Palette.White,
        Enum.Font.GothamBold
    )

    local AuraStatus = AddText(
        ControlBar, AuraEnabled and "ENABLED" or "DISABLED",
        UDim2.fromOffset(11, 24),
        UDim2.fromOffset(120, 14), 8,
        AuraEnabled and Palette.Green or Palette.Muted,
        Enum.Font.GothamMedium
    )

    local AuraToggle = New("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -9, 0.5, 0),
        Size = UDim2.fromOffset(84, 29),
        BackgroundColor3 = AuraEnabled and Color3.fromRGB(48, 80, 67) or Palette.Panel2,
        Text = AuraEnabled and "ON" or "OFF",
        TextColor3 = Palette.White,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, ControlBar)
    Round(AuraToggle, 7)

    AuraToggle.Activated:Connect(function()
        SetAuraEnabled(not AuraEnabled)
        AuraStatus.Text = AuraEnabled and "ENABLED" or "DISABLED"
        AuraStatus.TextColor3 = AuraEnabled and Palette.Green or Palette.Muted
        AuraToggle.Text = AuraEnabled and "ON" or "OFF"
        Animate(AuraToggle, {
            BackgroundColor3 = AuraEnabled and Color3.fromRGB(48, 80, 67) or Palette.Panel2
        }, 0.18)
    end)

    local SphereCard = New("Frame", {
        Position = UDim2.fromOffset(13, 62),
        Size = UDim2.new(1, -26, 0, 43),
        BackgroundColor3 = Palette.Panel,
        BorderSizePixel = 0
    }, AuraPage)
    Round(SphereCard, 8)

    AddText(
        SphereCard, "Sphere effect",
        UDim2.fromOffset(10, 4),
        UDim2.new(1, -100, 0, 17), 10, Palette.White,
        Enum.Font.GothamSemibold
    )
    AddText(
        SphereCard, "Translucent animated shell around your character",
        UDim2.fromOffset(10, 21),
        UDim2.new(1, -105, 0, 14), 8, Palette.Muted,
        Enum.Font.Gotham
    )

    local SphereToggle = New("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -9, 0.5, 0),
        Size = UDim2.fromOffset(66, 26),
        BackgroundColor3 = SphereEnabled and Color3.fromRGB(48, 80, 67) or Palette.Panel2,
        Text = SphereEnabled and "ON" or "OFF",
        TextColor3 = Palette.White,
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, SphereCard)
    Round(SphereToggle, 7)

    SphereToggle.Activated:Connect(function()
        SetSphereEnabled(not SphereEnabled)
        SphereToggle.Text = SphereEnabled and "ON" or "OFF"
        Animate(SphereToggle, {
            BackgroundColor3 = SphereEnabled and Color3.fromRGB(48, 80, 67) or Palette.Panel2
        }, 0.18)
    end)

    local PresetTitle = AddText(
        AuraPage, "AURA PRESETS",
        UDim2.fromOffset(14, 113),
        UDim2.new(1, -28, 0, 20), 9, Palette.Muted,
        Enum.Font.GothamBold
    )

    local SelectedLabel = AddText(
        AuraPage, "SELECTED: " .. AuraPresets[SelectedAura].Name,
        UDim2.new(1, -190, 0, 113),
        UDim2.fromOffset(176, 20), 8, Palette.Purple,
        Enum.Font.GothamBold, Enum.TextXAlignment.Right
    )

    local Scroll = New("ScrollingFrame", {
        Position = UDim2.fromOffset(12, 138),
        Size = UDim2.new(1, -24, 1, -146),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Palette.Purple,
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y
    }, AuraPage)

    local Grid = New("UIGridLayout", {
        CellPadding = UDim2.fromOffset(8, 8),
        CellSize = UDim2.new(0.5, -5, 0, 51),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, Scroll)

    local PresetButtons = {}

    local function RefreshPresetButtons()
        SelectedLabel.Text = "SELECTED: " .. AuraPresets[SelectedAura].Name
        for Index, Button in ipairs(PresetButtons) do
            local Selected = Index == SelectedAura
            local Preset = AuraPresets[Index]
            local Edge = Button:FindFirstChild("PresetStroke")
            Animate(Button, {
                BackgroundColor3 = Selected and Color3.fromRGB(46, 35, 67) or Palette.Card
            }, 0.15)
            if Edge then
                Edge.Color = Selected and Preset.A or Palette.Panel2
                Edge.Transparency = Selected and 0.15 or 0.3
            end
            local Dot = Button:FindFirstChild("ColorDot")
            if Dot then
                Dot.BackgroundColor3 = Preset.A
            end
            local Check = Button:FindFirstChild("CheckMark")
            if Check then
                Check.Visible = Selected
            end
        end
    end

    for Index, Preset in ipairs(AuraPresets) do
        local Button = New("TextButton", {
            Name = "Preset_" .. tostring(Index),
            BackgroundColor3 = Palette.Card,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = Index
        }, Scroll)
        Round(Button, 8)

        local Edge = Outline(Button, Palette.Panel2, 0.3, 1)
        Edge.Name = "PresetStroke"

        local Dot = New("Frame", {
            Name = "ColorDot",
            Position = UDim2.fromOffset(9, 15),
            Size = UDim2.fromOffset(20, 20),
            BackgroundColor3 = Preset.A,
            BorderSizePixel = 0
        }, Button)
        Round(Dot, 20)
        Outline(Dot, Preset.B, 0.15, 1)
        Gradient(Dot, Preset.A, Preset.B, 45)

        AddText(
            Button, Preset.Name,
            UDim2.fromOffset(36, 7),
            UDim2.new(1, -63, 0, 18), 9, Palette.White,
            Enum.Font.GothamSemibold
        )

        AddText(
            Button, "RING + GLOW + PARTICLES",
            UDim2.fromOffset(36, 25),
            UDim2.new(1, -43, 0, 13), 6, Palette.Muted,
            Enum.Font.GothamMedium
        )

        local Check = AddText(
            Button, "OK",
            UDim2.new(1, -28, 0, 7),
            UDim2.fromOffset(21, 15), 7, Palette.Green,
            Enum.Font.GothamBold, Enum.TextXAlignment.Center
        )
        Check.Name = "CheckMark"
        Check.Visible = Index == SelectedAura

        table.insert(PresetButtons, Button)

        Button.Activated:Connect(function()
            SetSelectedAura(Index)
            RefreshPresetButtons()
        end)
    end

    Grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Scroll.CanvasSize = UDim2.fromOffset(0, Grid.AbsoluteContentSize.Y + 8)
    end)

    RefreshPresetButtons()
end

local function SelectPage(Name)
    CurrentPage = Name
    PageTitle.Text = string.upper(Name)
    PageSubtitle.Text = Name == "Visual"
        and "Visual effects and local appearance"
        or "Workspace options"

    ClearContentPages()

    if Name == "Visual" then
        BuildAuraPage()
    else
        BuildEmptyPage(Name)
    end

    for PageName, Button in pairs(NavButtons) do
        local Selected = PageName == Name
        Animate(Button, {
            BackgroundColor3 = Selected and Color3.fromRGB(47, 37, 69) or Palette.Sidebar,
            TextColor3 = Selected and Palette.White or Palette.Muted
        }, 0.16)

        local Indicator = Button:FindFirstChild("ActiveIndicator")
        if Indicator then
            Animate(Indicator, {
                BackgroundTransparency = Selected and 0 or 1
            }, 0.16)
        end
    end
end

for Index, Page in ipairs(Pages) do
    local Button = New("TextButton", {
        Name = Page.Name,
        Size = UDim2.new(1, 0, 0, 37),
        BackgroundColor3 = Palette.Sidebar,
        Text = "      " .. Page.Code .. "      " .. Page.Name,
        TextColor3 = Palette.Muted,
        TextSize = 10,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        LayoutOrder = Index
    }, Nav)
    Round(Button, 8)

    local Indicator = New("Frame", {
        Name = "ActiveIndicator",
        Position = UDim2.fromOffset(0, 6),
        Size = UDim2.fromOffset(3, 25),
        BackgroundColor3 = Palette.Purple,
        BackgroundTransparency = 1,
        BorderSizePixel = 0
    }, Button)
    Round(Indicator, 4)

    NavButtons[Page.Name] = Button
    Button.Activated:Connect(function()
        SelectPage(Page.Name)
    end)
end

SelectPage("Visual")

-- Search field filters navigation only; it does not pretend to search hidden features.
Search:GetPropertyChangedSignal("Text"):Connect(function()
    local Query = string.lower(Search.Text)
    for Name, Button in pairs(NavButtons) do
        Button.Visible = Query == "" or string.find(string.lower(Name), Query, 1, true) ~= nil
    end
end)

-- =========================================================
-- DRAGGABLE WINDOW AND FLOATING BUTTON
-- =========================================================

local DragZone = New("TextButton", {
    Name = "WindowDragZone",
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.fromOffset(220, 58),
    BackgroundTransparency = 1,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 20
}, Header)

local WindowDragging = false
local WindowDragInput = nil
local WindowDragStart = nil
local WindowStartPosition = nil

DragZone.InputBegan:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.Touch
        or Input.UserInputType == Enum.UserInputType.MouseButton1 then
        WindowDragging = true
        WindowDragInput = Input
        WindowDragStart = Input.Position
        WindowStartPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(Input)
    if not WindowDragging then return end

    local IsMouse = Input.UserInputType == Enum.UserInputType.MouseMovement
    local IsTouch = Input.UserInputType == Enum.UserInputType.Touch
    if IsMouse or IsTouch then
        local Delta = Input.Position - WindowDragStart
        Main.Position = UDim2.new(
            WindowStartPosition.X.Scale,
            WindowStartPosition.X.Offset + Delta.X,
            WindowStartPosition.Y.Scale,
            WindowStartPosition.Y.Offset + Delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(Input)
    if Input == WindowDragInput
        or Input.UserInputType == Enum.UserInputType.MouseButton1 then
        WindowDragging = false
        WindowDragInput = nil
    end
end)

local Bubble = New("TextButton", {
    Name = "KatsukoFloatingButton",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.88, 0, 0.56, 0),
    Size = UDim2.fromOffset(52, 52),
    BackgroundColor3 = Palette.Purple,
    Text = "K",
    TextColor3 = Palette.White,
    TextSize = 23,
    Font = Enum.Font.GothamBlack,
    Visible = false,
    AutoButtonColor = false,
    Active = true
}, Screen)
Round(Bubble, 30)
Gradient(Bubble, Palette.Purple, Palette.Blue, 35)
Outline(Bubble, Palette.White, 0.55, 1)

local function HideWindow()
    Animate(MainScale, {Scale = 0.82}, 0.17)
    task.wait(0.17)
    Main.Visible = false
    Bubble.Visible = true
    Bubble.Size = UDim2.fromOffset(4, 4)
    Animate(Bubble, {Size = UDim2.fromOffset(52, 52)}, 0.24, Enum.EasingStyle.Back)
end

local function ShowWindow()
    Bubble.Visible = false
    Main.Visible = true
    MainScale.Scale = 0.82
    Animate(MainScale, {Scale = 1}, 0.25, Enum.EasingStyle.Back)
end

Minimize.Activated:Connect(HideWindow)
Close.Activated:Connect(HideWindow)

-- A tap restores the menu; a drag moves the bubble without opening the menu.
local BubbleDragging = false
local BubbleMoved = false
local BubbleStartInput = nil
local BubbleStartPosition = nil
local BubbleLastInput = nil
local BubbleWasVisible = false

Bubble.InputBegan:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.Touch
        or Input.UserInputType == Enum.UserInputType.MouseButton1 then
        BubbleDragging = true
        BubbleMoved = false
        BubbleStartInput = Input.Position
        BubbleStartPosition = Bubble.Position
        BubbleLastInput = Input
        BubbleWasVisible = Bubble.Visible
    end
end)

UserInputService.InputChanged:Connect(function(Input)
    if not BubbleDragging then return end

    local IsMouse = Input.UserInputType == Enum.UserInputType.MouseMovement
    local IsTouch = Input.UserInputType == Enum.UserInputType.Touch
    if IsMouse or IsTouch then
        local Delta = Input.Position - BubbleStartInput
        if math.abs(Delta.X) + math.abs(Delta.Y) > 6 then
            BubbleMoved = true
        end
        Bubble.Position = UDim2.new(
            BubbleStartPosition.X.Scale,
            BubbleStartPosition.X.Offset + Delta.X,
            BubbleStartPosition.Y.Scale,
            BubbleStartPosition.Y.Offset + Delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(Input)
    if not BubbleDragging then return end

    local IsMouseRelease = Input.UserInputType == Enum.UserInputType.MouseButton1
    local IsTouchRelease = Input.UserInputType == Enum.UserInputType.Touch
    if IsMouseRelease or IsTouchRelease then
        BubbleDragging = false
        if not BubbleMoved and BubbleWasVisible then
            ShowWindow()
        end
        BubbleStartInput = nil
        BubbleStartPosition = nil
        BubbleLastInput = nil
    end
end)

-- =========================================================
-- STARTUP AND CLEANUP
-- =========================================================

task.spawn(function()
    Animate(IntroLogo, {Rotation = 180}, 1.45, Enum.EasingStyle.Quart)
    Animate(IntroGlow, {Size = UDim2.fromOffset(265, 265)}, 1.2, Enum.EasingStyle.Sine)
    Animate(IntroTitle, {TextTransparency = 0}, 0.55)
    Animate(IntroSubtitle, {TextTransparency = 0}, 0.72)
    Animate(LoadingText, {TextTransparency = 0}, 0.82)
    Animate(Progress, {Size = UDim2.fromScale(1, 1)}, 1.55)
    task.wait(1.95)

    Main.Visible = true
    Animate(MainScale, {Scale = 1}, 0.32, Enum.EasingStyle.Back)
    Animate(Intro, {BackgroundTransparency = 1}, 0.35)

    for _, Item in ipairs(Intro:GetDescendants()) do
        if Item:IsA("TextLabel") then
            Animate(Item, {TextTransparency = 1}, 0.2)
        elseif Item:IsA("Frame") then
            Animate(Item, {BackgroundTransparency = 1}, 0.2)
        end
    end

    task.wait(0.28)
    if Intro.Parent then
        Intro:Destroy()
    end
end)

local Cleaned = false
local function Cleanup()
    if Cleaned then return end
    Cleaned = true

    AuraEnabled = false
    ClearAuraObjects()

    if CharacterConnection then
        CharacterConnection:Disconnect()
        CharacterConnection = nil
    end

    if Screen and Screen.Parent then
        Screen:Destroy()
    end

    if ENV.__KATSUKO_MM2_CLEANUP == Cleanup then
        ENV.__KATSUKO_MM2_CLEANUP = nil
    end
end

ENV.__KATSUKO_MM2_CLEANUP = Cleanup

print("[KATSUKO] MM2 test build 0.3 loaded")
