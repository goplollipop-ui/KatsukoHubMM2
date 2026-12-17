--[[
    KATSUKO MM2 v2.0
    Delta Android / Roblox client-side visual UI

    Scope: local interface, local-character aura and local lighting effects.
    No remote calls, role extraction, player ESP, aim automation or anti-cheat bypasses.
    Settings are session-only and reset when the script is re-executed.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    warn("[KATSUKO] LocalPlayer is unavailable.")
    return
end

local GUI_NAME = "KATSUKO_MM2_V2"
local AURA_FOLDER_NAME = "KATSUKO_LocalAura"
local Connections = {}
local function keepConnection(connection)
    table.insert(Connections, connection)
    return connection
end

local SharedEnvironment = _G
if typeof(getgenv) == "function" then
    local ok, environment = pcall(getgenv)
    if ok and type(environment) == "table" then
        SharedEnvironment = environment
    end
end
if type(SharedEnvironment.__KATSUKO_MM2_CLEANUP) == "function" then
    pcall(SharedEnvironment.__KATSUKO_MM2_CLEANUP)
end

local function getGuiParent()
    if typeof(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then
            return result
        end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local GuiParent = getGuiParent()
local previousGui = GuiParent:FindFirstChild(GUI_NAME)
if previousGui then
    previousGui:Destroy()
end

local previousAura = Workspace:FindFirstChild(AURA_FOLDER_NAME)
if previousAura then
    previousAura:Destroy()
end

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

local function round(value, places)
    local power = 10 ^ (places or 0)
    return math.floor(value * power + 0.5) / power
end

local function color(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local Palette = {
    Background = color(10, 11, 17),
    Panel = color(18, 20, 29),
    Panel2 = color(25, 27, 38),
    Row = color(29, 31, 44),
    RowHover = color(37, 39, 55),
    Text = color(241, 242, 250),
    Muted = color(139, 143, 162),
    Accent = color(155, 104, 255),
    Accent2 = color(92, 178, 255),
    Green = color(75, 224, 153),
    Red = color(255, 91, 115),
}

local AccentOptions = {
    {name = "Violet", value = color(155, 104, 255)},
    {name = "Ocean", value = color(78, 163, 255)},
    {name = "Rose", value = color(255, 92, 156)},
    {name = "Emerald", value = color(64, 211, 157)},
    {name = "Amber", value = color(255, 176, 76)},
    {name = "Ice", value = color(103, 226, 241)},
}

local AuraColors = {
    {name = "Violet", value = color(180, 112, 255)},
    {name = "Cyan", value = color(77, 220, 255)},
    {name = "Gold", value = color(255, 207, 93)},
    {name = "Rose", value = color(255, 105, 164)},
    {name = "Lime", value = color(150, 255, 110)},
    {name = "Frost", value = color(205, 239, 255)},
    {name = "White", value = color(245, 245, 255)},
    {name = "Red", value = color(255, 83, 91)},
}

local AuraPresets = {
    {name = "Aurora", rate = 24, speed = 2.2, lifetime = 1.4, size = 0.8, spread = 180, ring = 1.0},
    {name = "Solar", rate = 34, speed = 4.0, lifetime = 0.9, size = 0.65, spread = 120, ring = 1.25},
    {name = "Arcane", rate = 18, speed = 1.1, lifetime = 2.0, size = 1.15, spread = 160, ring = 0.85},
    {name = "Frost", rate = 28, speed = 1.8, lifetime = 2.3, size = 0.7, spread = 150, ring = 0.95},
    {name = "Toxic", rate = 40, speed = 3.2, lifetime = 1.1, size = 0.55, spread = 180, ring = 1.1},
    {name = "Rose", rate = 22, speed = 1.5, lifetime = 1.7, size = 1.0, spread = 140, ring = 1.0},
    {name = "Void", rate = 12, speed = 0.8, lifetime = 2.5, size = 1.25, spread = 100, ring = 0.75},
    {name = "Prism", rate = 36, speed = 2.8, lifetime = 1.3, size = 0.9, spread = 180, ring = 1.35},
}

local AmbientOptions = {
    {name = "Default", value = color(127, 127, 127)},
    {name = "Cool", value = color(107, 139, 184)},
    {name = "Warm", value = color(184, 145, 105)},
    {name = "Night", value = color(58, 65, 103)},
    {name = "Mint", value = color(105, 166, 145)},
}

local TintOptions = {
    {name = "Neutral", value = color(255, 255, 255)},
    {name = "Blue", value = color(190, 218, 255)},
    {name = "Pink", value = color(255, 198, 225)},
    {name = "Gold", value = color(255, 224, 175)},
    {name = "Green", value = color(205, 255, 214)},
}

local Defaults = {
    -- AURA: 20 controls
    auraEnabled = true,
    auraPreset = 1,
    ringEnabled = true,
    ringRadius = 4.5,
    ringHeight = -2.6,
    ringSpeed = 35,
    ringSegments = 24,
    ringTransparency = 0.12,
    particlesEnabled = true,
    particleRate = 24,
    particleSpeed = 2.2,
    particleLifetime = 1.4,
    particleSize = 0.8,
    particleSpread = 180,
    pulseEnabled = true,
    pulseSpeed = 1.2,
    orbitEnabled = true,
    orbitSpeed = 1.4,
    auraColor = 1,
    glowStrength = 1.6,

    -- WORLD: 15 controls
    worldEnabled = true,
    worldBrightness = 2,
    worldClock = 14,
    worldExposure = 0,
    worldFogEnd = 100000,
    ambientPreset = 1,
    worldContrast = 0,
    worldSaturation = 0.1,
    tintPreset = 1,
    bloomEnabled = true,
    bloomIntensity = 0.25,
    bloomSize = 24,
    blurEnabled = false,
    blurSize = 5,
    atmosphereEnabled = false,

    -- INTERFACE: 15 controls
    uiScale = 1,
    uiOpacity = 0.97,
    surfaceTransparency = 0.04,
    cornerRadius = 13,
    animationSpeed = 0.24,
    compactMode = false,
    showWatermark = true,
    showFooter = true,
    allowDrag = true,
    bubbleSize = 54,
    minimizeToBubble = true,
    reduceMotion = false,
    confirmReset = true,
    accentPreset = 1,
}

local State = table.clone(Defaults)

local PresetLookup = {}
for _, item in ipairs(AuraPresets) do PresetLookup[item.name] = item end

local function findOption(options, index)
    return options[clamp(math.floor(index), 1, #options)]
end

local function make(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function addCorner(object, radius)
    local corner = make("UICorner", {
        CornerRadius = UDim.new(0, radius or State.cornerRadius),
    }, object)
    return corner
end

local function addStroke(object, strokeColor, transparency, thickness)
    return make("UIStroke", {
        Color = strokeColor or Palette.Accent,
        Transparency = transparency or 0.7,
        Thickness = thickness or 1,
    }, object)
end

local function tween(object, properties, duration)
    local actualDuration = State.reduceMotion and 0.05 or (duration or State.animationSpeed)
    local info = TweenInfo.new(actualDuration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local animation = TweenService:Create(object, info, properties)
    animation:Play()
    return animation
end

local Screen = make("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 9999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, GuiParent)

local Scale = make("UIScale", {Scale = 0.85}, Screen)
local Camera = Workspace.CurrentCamera
local function updateScale()
    Camera = Workspace.CurrentCamera
    if not Camera then return end
    local viewport = Camera.ViewportSize
    local fit = math.min(viewport.X / 760, viewport.Y / 510, 1)
    Scale.Scale = clamp(fit, 0.62, 1) * State.uiScale
end
updateScale()

local Main = make("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.52),
    Size = UDim2.fromOffset(720, 470),
    BackgroundColor3 = Palette.Background,
    BackgroundTransparency = 1 - State.uiOpacity,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, Screen)
addCorner(Main, State.cornerRadius + 2)
local MainStroke = addStroke(Main, Palette.Accent, 0.55, 1.2)

local Header = make("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 62),
    BackgroundColor3 = color(14, 15, 22),
    BackgroundTransparency = State.surfaceTransparency,
    BorderSizePixel = 0,
}, Main)
addCorner(Header, State.cornerRadius + 2)

local Logo = make("Frame", {
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.fromOffset(16, 14),
    BackgroundColor3 = Palette.Accent,
    BorderSizePixel = 0,
}, Header)
addCorner(Logo, 10)
make("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "K",
    TextColor3 = Palette.Text,
    TextSize = 22,
    Font = Enum.Font.GothamBlack,
}, Logo)

local Brand = make("TextLabel", {
    Size = UDim2.fromOffset(190, 24),
    Position = UDim2.fromOffset(60, 9),
    BackgroundTransparency = 1,
    Text = "KATSUKO HUB",
    TextColor3 = Palette.Text,
    TextSize = 16,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Header)
local SubBrand = make("TextLabel", {
    Size = UDim2.fromOffset(210, 17),
    Position = UDim2.fromOffset(61, 32),
    BackgroundTransparency = 1,
    Text = "MM2  /  VISUAL EDITION  •  v2.0",
    TextColor3 = Palette.Muted,
    TextSize = 9,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

local Search = make("TextBox", {
    Name = "Search",
    Size = UDim2.fromOffset(190, 34),
    Position = UDim2.new(1, -282, 0, 14),
    BackgroundColor3 = Palette.Panel2,
    BackgroundTransparency = 0.08,
    Text = "",
    PlaceholderText = "⌕  Search settings...",
    PlaceholderColor3 = Palette.Muted,
    TextColor3 = Palette.Text,
    TextSize = 11,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
}, Header)
addCorner(Search, 9)

local Minimize = make("TextButton", {
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(1, -78, 0, 15),
    BackgroundColor3 = Palette.Panel2,
    Text = "—",
    TextColor3 = Palette.Text,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
}, Header)
addCorner(Minimize, 9)

local Close = make("TextButton", {
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(1, -39, 0, 15),
    BackgroundColor3 = color(61, 37, 53),
    Text = "×",
    TextColor3 = color(255, 150, 170),
    TextSize = 22,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
}, Header)
addCorner(Close, 9)

local Sidebar = make("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(10, 72),
    Size = UDim2.new(0, 158, 1, -82),
    BackgroundColor3 = Palette.Panel,
    BackgroundTransparency = State.surfaceTransparency,
    BorderSizePixel = 0,
}, Main)
addCorner(Sidebar, State.cornerRadius)

local SidebarTitle = make("TextLabel", {
    Size = UDim2.new(1, -22, 0, 22),
    Position = UDim2.fromOffset(12, 12),
    BackgroundTransparency = 1,
    Text = "SELECT CATEGORY",
    TextColor3 = Palette.Muted,
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Sidebar)

local NavHolder = make("Frame", {
    Size = UDim2.new(1, -12, 0, 166),
    Position = UDim2.fromOffset(6, 42),
    BackgroundTransparency = 1,
}, Sidebar)
make("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, NavHolder)

local SidebarBottom = make("Frame", {
    Size = UDim2.new(1, -18, 0, 62),
    Position = UDim2.new(0, 9, 1, -72),
    BackgroundColor3 = Palette.Panel2,
    BorderSizePixel = 0,
}, Sidebar)
addCorner(SidebarBottom, 10)
local Footer = make("TextLabel", {
    Size = UDim2.new(1, -12, 1, -8),
    Position = UDim2.fromOffset(6, 4),
    BackgroundTransparency = 1,
    Text = "CLIENT VISUAL\nLOCAL EFFECTS ONLY",
    TextColor3 = Palette.Muted,
    TextSize = 9,
    Font = Enum.Font.GothamSemibold,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Center,
}, SidebarBottom)

local Content = make("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(178, 72),
    Size = UDim2.new(1, -188, 1, -82),
    BackgroundColor3 = Palette.Panel,
    BackgroundTransparency = State.surfaceTransparency,
    BorderSizePixel = 0,
}, Main)
addCorner(Content, State.cornerRadius)

local PageHeading = make("TextLabel", {
    Size = UDim2.new(1, -28, 0, 28),
    Position = UDim2.fromOffset(15, 12),
    BackgroundTransparency = 1,
    Text = "AURA STUDIO",
    TextColor3 = Palette.Text,
    TextSize = 17,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Content)
local PageDescription = make("TextLabel", {
    Size = UDim2.new(1, -28, 0, 19),
    Position = UDim2.fromOffset(15, 38),
    BackgroundTransparency = 1,
    Text = "Personalize your local character effects.",
    TextColor3 = Palette.Muted,
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Content)

local Scroll = make("ScrollingFrame", {
    Name = "SettingsScroll",
    Position = UDim2.fromOffset(10, 67),
    Size = UDim2.new(1, -20, 1, -77),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Palette.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
}, Content)
local ListLayout = make("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Scroll)
make("UIPadding", {
    PaddingBottom = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 3),
    PaddingRight = UDim.new(0, 5),
}, Scroll)

local Floating = make("TextButton", {
    Name = "FloatingRestore",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.88, 0, 0.55, 0),
    Size = UDim2.fromOffset(State.bubbleSize, State.bubbleSize),
    BackgroundColor3 = Palette.Accent,
    Text = "K",
    TextColor3 = Palette.Text,
    TextSize = 23,
    Font = Enum.Font.GothamBlack,
    Visible = false,
    AutoButtonColor = false,
}, Screen)
addCorner(Floating, 100)
addStroke(Floating, color(220, 204, 255), 0.45, 1.2)

local Intro = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.38),
    Size = UDim2.fromOffset(320, 55),
    BackgroundTransparency = 1,
    Text = "K A T S U K O",
    TextColor3 = Palette.Accent,
    TextTransparency = 1,
    TextSize = 28,
    Font = Enum.Font.GothamBlack,
    Visible = true,
}, Screen)

-- ORIGINAL LIGHTING VALUES: only properties changed by this script are restored.
local OriginalLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    ExposureCompensation = Lighting.ExposureCompensation,
    FogEnd = Lighting.FogEnd,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
}

local function getOrCreateEffect(className, effectName)
    local existing = Lighting:FindFirstChild(effectName)
    if existing and existing.ClassName == className then
        return existing
    end
    if existing then existing:Destroy() end
    local effect = Instance.new(className)
    effect.Name = effectName
    effect.Parent = Lighting
    return effect
end

local ColorEffect = getOrCreateEffect("ColorCorrectionEffect", "KATSUKO_LocalColor")
local BloomEffect = getOrCreateEffect("BloomEffect", "KATSUKO_LocalBloom")
local BlurEffect = getOrCreateEffect("BlurEffect", "KATSUKO_LocalBlur")
local AtmosphereEffect = getOrCreateEffect("Atmosphere", "KATSUKO_LocalAtmosphere")
ColorEffect.Enabled = false
BloomEffect.Enabled = false
BlurEffect.Enabled = false
AtmosphereEffect.Density = 0
AtmosphereEffect.Haze = 0

local function restoreLighting()
    Lighting.Brightness = OriginalLighting.Brightness
    Lighting.ClockTime = OriginalLighting.ClockTime
    Lighting.ExposureCompensation = OriginalLighting.ExposureCompensation
    Lighting.FogEnd = OriginalLighting.FogEnd
    Lighting.Ambient = OriginalLighting.Ambient
    Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
    ColorEffect.Enabled = false
    BloomEffect.Enabled = false
    BlurEffect.Enabled = false
    AtmosphereEffect.Density = 0
    AtmosphereEffect.Haze = 0
end

local function applyWorld()
    if not State.worldEnabled then
        restoreLighting()
        return
    end

    Lighting.Brightness = State.worldBrightness
    Lighting.ClockTime = State.worldClock
    Lighting.ExposureCompensation = State.worldExposure
    Lighting.FogEnd = State.worldFogEnd

    local ambient = findOption(AmbientOptions, State.ambientPreset).value
    local tint = findOption(TintOptions, State.tintPreset).value
    local ambientBlend = 0.5
    Lighting.Ambient = OriginalLighting.Ambient:Lerp(ambient, ambientBlend)
    Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient:Lerp(ambient, ambientBlend)

    ColorEffect.Enabled = true
    ColorEffect.Contrast = State.worldContrast
    ColorEffect.Saturation = State.worldSaturation
    ColorEffect.TintColor = tint

    BloomEffect.Enabled = State.bloomEnabled
    BloomEffect.Intensity = State.bloomIntensity
    BloomEffect.Size = State.bloomSize

    BlurEffect.Enabled = State.blurEnabled
    BlurEffect.Size = State.blurSize

    AtmosphereEffect.Density = State.atmosphereEnabled and 0.28 or 0
    AtmosphereEffect.Haze = State.atmosphereEnabled and 1.1 or 0
end

-- LOCAL CHARACTER AURA
local AuraFolder
local AuraNodes = {}
local OrbitNodes = {}
local AuraEmitter
local AuraLight
local AuraAttachment
local CharacterConnection
local AuraAngle = 0
local Character = LocalPlayer.Character
local RootPart

local function getCharacterRoot()
    local character = LocalPlayer.Character
    if not character then return nil end
    return character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 3)
end

local function clearAuraObjects()
    if AuraAttachment then AuraAttachment:Destroy() end
    if AuraLight then AuraLight:Destroy() end
    if AuraFolder then AuraFolder:Destroy() end
    AuraFolder = nil
    AuraNodes = {}
    OrbitNodes = {}
    AuraEmitter = nil
    AuraLight = nil
    AuraAttachment = nil
end

local function currentAuraColor()
    return findOption(AuraColors, State.auraColor).value
end

local PresetShapes = {
    Enum.ParticleEmitterShape.Sphere,
    Enum.ParticleEmitterShape.Disc,
    Enum.ParticleEmitterShape.Cylinder,
    Enum.ParticleEmitterShape.Box,
    Enum.ParticleEmitterShape.Cylinder,
    Enum.ParticleEmitterShape.Disc,
    Enum.ParticleEmitterShape.Sphere,
    Enum.ParticleEmitterShape.Box,
}

local function getPreset()
    return findOption(AuraPresets, State.auraPreset)
end

local function buildAura()
    clearAuraObjects()
    RootPart = getCharacterRoot()
    if not RootPart then return end

    AuraFolder = Instance.new("Folder")
    AuraFolder.Name = AURA_FOLDER_NAME
    AuraFolder.Parent = Workspace

    AuraAttachment = Instance.new("Attachment")
    AuraAttachment.Name = "KATSUKO_AuraAttachment"
    AuraAttachment.Parent = RootPart

    AuraEmitter = Instance.new("ParticleEmitter")
    AuraEmitter.Name = "KATSUKO_AuraParticles"
    AuraEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    AuraEmitter.Enabled = State.auraEnabled and State.particlesEnabled
    AuraEmitter.Rate = State.particleRate
    AuraEmitter.Lifetime = NumberRange.new(State.particleLifetime * 0.65, State.particleLifetime)
    AuraEmitter.Speed = NumberRange.new(State.particleSpeed * 0.35, State.particleSpeed)
    AuraEmitter.SpreadAngle = Vector2.new(State.particleSpread, State.particleSpread)
    AuraEmitter.LightEmission = 0.85
    AuraEmitter.Rotation = NumberRange.new(0, 360)
    AuraEmitter.RotSpeed = NumberRange.new(-90, 90)
    AuraEmitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, State.particleSize),
        NumberSequenceKeypoint.new(1, 0),
    })
    AuraEmitter.Color = ColorSequence.new(currentAuraColor())
    AuraEmitter.Shape = PresetShapes[State.auraPreset]
    AuraEmitter.Parent = AuraAttachment

    AuraLight = Instance.new("PointLight")
    AuraLight.Name = "KATSUKO_AuraLight"
    AuraLight.Color = currentAuraColor()
    AuraLight.Brightness = State.glowStrength
    AuraLight.Range = 10
    AuraLight.Enabled = State.auraEnabled
    AuraLight.Parent = RootPart

    local segmentCount = clamp(math.floor(State.ringSegments), 6, 40)
    for index = 1, segmentCount do
        local node = Instance.new("Part")
        node.Name = "AuraRingNode"
        node.Shape = Enum.PartType.Ball
        node.Size = Vector3.new(0.22, 0.16, 0.22)
        node.Material = Enum.Material.Neon
        node.Color = currentAuraColor()
        node.Transparency = State.ringTransparency
        node.Anchored = true
        node.CanCollide = false
        node.CanTouch = false
        node.CanQuery = false
        node.CastShadow = false
        node.Parent = AuraFolder
        table.insert(AuraNodes, node)
    end

    for index = 1, 3 do
        local node = Instance.new("Part")
        node.Name = "AuraOrbitNode"
        node.Shape = Enum.PartType.Ball
        node.Size = Vector3.new(0.28, 0.28, 0.28)
        node.Material = Enum.Material.Neon
        node.Color = currentAuraColor()
        node.Transparency = 0.08
        node.Anchored = true
        node.CanCollide = false
        node.CanTouch = false
        node.CanQuery = false
        node.CastShadow = false
        node.Parent = AuraFolder
        table.insert(OrbitNodes, node)
    end
end

local function refreshAura()
    if not State.auraEnabled then
        if AuraEmitter then AuraEmitter.Enabled = false end
        if AuraLight then AuraLight.Enabled = false end
        for _, node in ipairs(AuraNodes) do node.Transparency = 1 end
        for _, node in ipairs(OrbitNodes) do node.Transparency = 1 end
        return
    end
    if not RootPart or not RootPart.Parent or not AuraFolder then
        buildAura()
    end
    if AuraEmitter then
        AuraEmitter.Enabled = State.particlesEnabled
        AuraEmitter.Rate = State.particleRate
        AuraEmitter.Lifetime = NumberRange.new(State.particleLifetime * 0.65, State.particleLifetime)
        AuraEmitter.Speed = NumberRange.new(State.particleSpeed * 0.35, State.particleSpeed)
        AuraEmitter.SpreadAngle = Vector2.new(State.particleSpread, State.particleSpread)
        AuraEmitter.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, State.particleSize),
            NumberSequenceKeypoint.new(1, 0),
        })
        AuraEmitter.Color = ColorSequence.new(currentAuraColor())
        AuraEmitter.Shape = PresetShapes[State.auraPreset]
    end
    if AuraLight then
        AuraLight.Enabled = true
        AuraLight.Color = currentAuraColor()
        AuraLight.Brightness = State.glowStrength
    end
    for _, node in ipairs(AuraNodes) do
        node.Color = currentAuraColor()
        node.Transparency = State.ringEnabled and State.ringTransparency or 1
    end
    for _, node in ipairs(OrbitNodes) do
        node.Color = currentAuraColor()
        node.Transparency = State.orbitEnabled and 0.08 or 1
    end
end

local function rebuildAura()
    if State.auraEnabled then
        buildAura()
        refreshAura()
    else
        clearAuraObjects()
    end
end

local function applyAuraPreset()
    local preset = getPreset()
    State.particleRate = preset.rate
    State.particleSpeed = preset.speed
    State.particleLifetime = preset.lifetime
    State.particleSize = preset.size
    State.particleSpread = preset.spread
    State.glowStrength = preset.ring
    refreshAura()
end

-- 50 SETTINGS: 20 AURA + 15 WORLD + 15 INTERFACE.
local Definitions = {
    AURA = {
        title = "AURA STUDIO",
        description = "Local character aura, ring and particle customization.",
        settings = {
            {id="auraEnabled", label="Enable aura", desc="Show the effect around your own character.", type="toggle"},
            {id="auraPreset", label="Aura style", desc="Eight different particle and glow presets.", type="select", options=AuraPresets, format="name"},
            {id="ringEnabled", label="Ground ring", desc="Show the segmented neon ring below your character.", type="toggle"},
            {id="ringRadius", label="Ring radius", desc="Width of the ring around your character.", type="slider", min=1.5, max=12, step=0.5, suffix=" studs"},
            {id="ringHeight", label="Ring height", desc="Vertical offset relative to the character root.", type="slider", min=-4, max=1, step=0.1, suffix=" studs"},
            {id="ringSpeed", label="Ring rotation", desc="Rotation speed of the ring points.", type="slider", min=0, max=180, step=5, suffix="°/s"},
            {id="ringSegments", label="Ring segments", desc="Number of glowing points forming the ring.", type="slider", min=6, max=40, step=1, rebuild=true},
            {id="ringTransparency", label="Ring transparency", desc="Opacity of the glowing ring points.", type="slider", min=0, max=0.85, step=0.05},
            {id="particlesEnabled", label="Particles", desc="Enable particles emitted around your character.", type="toggle"},
            {id="particleRate", label="Particle amount", desc="Number of particles emitted per second.", type="slider", min=0, max=100, step=1, suffix=" /s"},
            {id="particleSpeed", label="Particle speed", desc="How quickly particles move away from the character.", type="slider", min=0, max=15, step=0.5},
            {id="particleLifetime", label="Particle lifetime", desc="How long each particle remains visible.", type="slider", min=0.3, max=4, step=0.1, suffix=" s"},
            {id="particleSize", label="Particle size", desc="Starting size of emitted particles.", type="slider", min=0.1, max=2.5, step=0.1},
            {id="particleSpread", label="Particle spread", desc="Emission angle around the character.", type="slider", min=0, max=180, step=5, suffix="°"},
            {id="pulseEnabled", label="Ring pulse", desc="Make the ring gently expand and contract.", type="toggle"},
            {id="pulseSpeed", label="Pulse speed", desc="Speed of the ring breathing animation.", type="slider", min=0.2, max=4, step=0.1, suffix="x"},
            {id="orbitEnabled", label="Orbiting orbs", desc="Add three floating points around the character.", type="toggle"},
            {id="orbitSpeed", label="Orbit speed", desc="Rotation speed of the floating points.", type="slider", min=0, max=5, step=0.1, suffix="x"},
            {id="auraColor", label="Aura color", desc="Choose the main color used by the local aura.", type="select", options=AuraColors, format="name"},
            {id="glowStrength", label="Glow intensity", desc="Brightness of the local point light.", type="slider", min=0, max=5, step=0.1},
        },
    },
    WORLD = {
        title = "WORLD SETTINGS",
        description = "Local lighting and post-processing adjustments.",
        settings = {
            {id="worldEnabled", label="Enable world effects", desc="Master switch for local lighting changes.", type="toggle"},
            {id="worldBrightness", label="Brightness", desc="Adjust the local world brightness.", type="slider", min=0, max=5, step=0.1},
            {id="worldClock", label="Time of day", desc="Change the local lighting clock.", type="slider", min=0, max=24, step=0.5, suffix=":00"},
            {id="worldExposure", label="Exposure", desc="Adjust local exposure compensation.", type="slider", min=-1, max=1, step=0.05},
            {id="worldFogEnd", label="Fog distance", desc="Set how far local fog is rendered.", type="slider", min=100, max=100000, step=100, suffix=" studs"},
            {id="ambientPreset", label="Ambient preset", desc="Choose the local ambient light color.", type="select", options=AmbientOptions, format="name"},
            {id="worldContrast", label="Contrast", desc="Adjust local color correction contrast.", type="slider", min=-1, max=1, step=0.05},
            {id="worldSaturation", label="Saturation", desc="Adjust local color correction saturation.", type="slider", min=-1, max=1, step=0.05},
            {id="tintPreset", label="Color tint", desc="Apply a subtle local color tint.", type="select", options=TintOptions, format="name"},
            {id="bloomEnabled", label="Bloom effect", desc="Enable soft highlights around bright areas.", type="toggle"},
            {id="bloomIntensity", label="Bloom intensity", desc="Strength of the highlight glow.", type="slider", min=0, max=3, step=0.05},
            {id="bloomSize", label="Bloom size", desc="Spread of the highlight glow.", type="slider", min=0, max=56, step=1},
            {id="blurEnabled", label="World blur", desc="Enable a subtle local blur effect.", type="toggle"},
            {id="blurSize", label="Blur amount", desc="Amount of local post-processing blur.", type="slider", min=0, max=24, step=1},
            {id="atmosphereEnabled", label="Atmosphere haze", desc="Add a light local atmospheric haze.", type="toggle"},
        },
    },
    SETTINGS = {
        title = "INTERFACE SETTINGS",
        description = "Customize the KATSUKO menu appearance and behavior.",
        settings = {
            {id="uiScale", label="Interface scale", desc="Resize the whole menu for your screen.", type="slider", min=0.65, max=1.2, step=0.05, suffix="x"},
            {id="uiOpacity", label="Window opacity", desc="Adjust the main window opacity.", type="slider", min=0.65, max=1, step=0.01},
            {id="surfaceTransparency", label="Panel transparency", desc="Adjust the inner panels transparency.", type="slider", min=0, max=0.35, step=0.01},
            {id="cornerRadius", label="Corner roundness", desc="Change the menu corner radius.", type="slider", min=6, max=24, step=1, suffix=" px"},
            {id="animationSpeed", label="Animation speed", desc="Duration of menu transitions.", type="slider", min=0.08, max=0.6, step=0.02, suffix=" s"},
            {id="compactMode", label="Compact layout", desc="Use shorter setting cards to show more options.", type="toggle"},
            {id="showWatermark", label="KATSUKO watermark", desc="Show the small brand label in the header.", type="toggle"},
            {id="showFooter", label="Sidebar footer", desc="Show the local-effects information panel.", type="toggle"},
            {id="allowDrag", label="Move window", desc="Allow dragging the menu by its top bar.", type="toggle"},
            {id="bubbleSize", label="Floating button size", desc="Change the size of the restore bubble.", type="slider", min=40, max=78, step=2, suffix=" px"},
            {id="minimizeToBubble", label="Minimize to bubble", desc="Use a compact restore icon instead of the K bubble.", type="toggle"},
            {id="reduceMotion", label="Reduced motion", desc="Use shorter, less noticeable animations.", type="toggle"},
            {id="confirmReset", label="Confirm reset", desc="Ask before resetting all settings.", type="toggle"},
            {id="accentPreset", label="Accent color", desc="Change the interface highlight color.", type="select", options=AccentOptions, format="name"},
            {id="resetAll", label="Reset all settings", desc="Restore default values and original lighting.", type="button"},
        },
    },
}

local CurrentTab = "AURA"
local renderTab
local NavButtons = {}
local RenderedRows = {}
local CornerTargets = {Main, Header, Sidebar, Content, SidebarBottom, Search, Minimize, Close, Floating, Logo}
local AccentTargets = {MainStroke}

local function applyAccent()
    local selected = findOption(AccentOptions, State.accentPreset).value
    Palette.Accent = selected
    MainStroke.Color = selected
    Logo.BackgroundColor3 = selected
    Floating.BackgroundColor3 = selected
    Scroll.ScrollBarImageColor3 = selected
    for _, target in ipairs(AccentTargets) do
        if target and target.Parent then
            pcall(function() target.Color = selected end)
        end
    end
    for _, row in ipairs(RenderedRows) do
        if row and row.Parent then
            local accent = row:FindFirstChild("AccentBar")
            if accent then accent.BackgroundColor3 = selected end
        end
    end
end

local function applyCornerRadius()
    for _, object in ipairs(CornerTargets) do
        if object and object.Parent then
            local corner = object:FindFirstChildOfClass("UICorner")
            if corner then corner.CornerRadius = UDim.new(0, State.cornerRadius) end
        end
    end
end

local function applyInterface()
    updateScale()
    Main.BackgroundTransparency = 1 - State.uiOpacity
    Header.BackgroundTransparency = State.surfaceTransparency
    Sidebar.BackgroundTransparency = State.surfaceTransparency
    Content.BackgroundTransparency = State.surfaceTransparency
    SidebarBottom.Visible = State.showFooter
    Brand.Visible = State.showWatermark
    SubBrand.Visible = State.showWatermark
    local restoreSize = State.minimizeToBubble and State.bubbleSize or 42
    Floating.Size = UDim2.fromOffset(restoreSize, restoreSize)
    Floating.Text = State.minimizeToBubble and "K" or "↗"
    applyAccent()
    applyCornerRadius()
end

local function formatValue(definition, value)
    if definition.type == "toggle" then
        return value and "ON" or "OFF"
    elseif definition.type == "select" then
        local item = findOption(definition.options, value)
        return item[definition.format or "name"] or tostring(value)
    elseif definition.type == "slider" then
        local decimals = 0
        if definition.step and definition.step < 1 then decimals = 2 end
        local formatted = tostring(round(value, decimals))
        return formatted .. (definition.suffix or "")
    end
    return "RUN"
end

local function clearRows()
    for _, child in ipairs(Scroll:GetChildren()) do
        if child ~= ListLayout and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
    table.clear(RenderedRows)
end

local function applySetting(definition)
    local id = definition.id
    if id == "auraEnabled" then
        if State.auraEnabled then rebuildAura() else refreshAura() end
    elseif id == "auraPreset" then
        applyAuraPreset()
        rebuildAura()
    elseif id == "auraColor" or id == "glowStrength" or id == "ringEnabled"
        or id == "ringTransparency" or id == "particlesEnabled" or id == "particleRate"
        or id == "particleSpeed" or id == "particleLifetime" or id == "particleSize"
        or id == "particleSpread" or id == "orbitEnabled" then
        refreshAura()
    elseif id == "worldEnabled" or id == "worldBrightness" or id == "worldClock"
        or id == "worldExposure" or id == "worldFogEnd" or id == "ambientPreset"
        or id == "worldContrast" or id == "worldSaturation"
        or id == "tintPreset" or id == "bloomEnabled" or id == "bloomIntensity"
        or id == "bloomSize" or id == "blurEnabled" or id == "blurSize"
        or id == "atmosphereEnabled" then
        applyWorld()
    elseif id == "uiScale" or id == "uiOpacity" or id == "surfaceTransparency"
        or id == "showFooter" or id == "showWatermark" or id == "bubbleSize"
        or id == "accentPreset" or id == "cornerRadius" then
        applyInterface()
    elseif id == "compactMode" then
        task.defer(function()
            if renderTab then renderTab(CurrentTab) end
        end)
    end
end

local ActiveSliderUpdate = nil
local ActiveSliderFinalize = nil

local function makeRow(definition, order, query)
    local compact = State.compactMode
    local height = compact and (definition.type == "slider" and 64 or 55)
        or (definition.type == "slider" and 79 or 69)
    local row = make("Frame", {
        Name = "Setting_" .. definition.id,
        Size = UDim2.new(1, -2, 0, height),
        BackgroundColor3 = Palette.Row,
        BackgroundTransparency = 0.02,
        BorderSizePixel = 0,
        LayoutOrder = order,
    }, Scroll)
    addCorner(row, State.cornerRadius)
    table.insert(RenderedRows, row)

    local accentBar = make("Frame", {
        Name = "AccentBar",
        Size = UDim2.new(0, 3, 1, -18),
        Position = UDim2.fromOffset(0, 9),
        BackgroundColor3 = Palette.Accent,
        BorderSizePixel = 0,
    }, row)
    addCorner(accentBar, 4)

    local title = make("TextLabel", {
        Size = UDim2.new(1, -190, 0, 19),
        Position = UDim2.fromOffset(15, compact and 6 or 10),
        BackgroundTransparency = 1,
        Text = definition.label,
        TextColor3 = Palette.Text,
        TextSize = compact and 11 or 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local description = make("TextLabel", {
        Size = UDim2.new(1, -195, 0, compact and 15 or 18),
        Position = UDim2.fromOffset(15, compact and 25 or 32),
        BackgroundTransparency = 1,
        Text = definition.desc,
        TextColor3 = Palette.Muted,
        TextSize = 9,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    local valueLabel = make("TextLabel", {
        Size = UDim2.fromOffset(145, 20),
        Position = UDim2.new(1, -157, 0, compact and 7 or 10),
        BackgroundTransparency = 1,
        Text = formatValue(definition, State[definition.id]),
        TextColor3 = Palette.Accent2,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)

    if definition.type == "toggle" then
        local toggle = make("TextButton", {
            Size = UDim2.fromOffset(47, 25),
            Position = UDim2.new(1, -62, 0.5, -12),
            BackgroundColor3 = State[definition.id] and Palette.Accent or color(58, 61, 76),
            Text = "",
            AutoButtonColor = false,
        }, row)
        addCorner(toggle, 13)
        local knob = make("Frame", {
            Size = UDim2.fromOffset(19, 19),
            Position = State[definition.id] and UDim2.new(1, -22, 0, 3) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = color(248, 248, 255),
            BorderSizePixel = 0,
        }, toggle)
        addCorner(knob, 12)
        toggle.MouseButton1Click:Connect(function()
            State[definition.id] = not State[definition.id]
            valueLabel.Text = formatValue(definition, State[definition.id])
            tween(toggle, {BackgroundColor3 = State[definition.id] and Palette.Accent or color(58, 61, 76)}, 0.16)
            tween(knob, {Position = State[definition.id] and UDim2.new(1, -22, 0, 3) or UDim2.fromOffset(3, 3)}, 0.16)
            applySetting(definition)
        end)

    elseif definition.type == "select" then
        local selectButton = make("TextButton", {
            Size = UDim2.fromOffset(145, 30),
            Position = UDim2.new(1, -157, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = Palette.Panel2,
            Text = "‹   " .. formatValue(definition, State[definition.id]) .. "   ›",
            TextColor3 = Palette.Text,
            TextSize = 10,
            Font = Enum.Font.GothamSemibold,
            AutoButtonColor = false,
        }, row)
        addCorner(selectButton, 8)
        selectButton.MouseButton1Click:Connect(function()
            State[definition.id] = State[definition.id] % #definition.options + 1
            local newText = formatValue(definition, State[definition.id])
            selectButton.Text = "‹   " .. newText .. "   ›"
            valueLabel.Text = newText
            applySetting(definition)
            renderTab(CurrentTab)
        end)

    elseif definition.type == "slider" then
        local track = make("Frame", {
            Size = UDim2.new(1, -28, 0, 5),
            Position = UDim2.new(0, 15, 1, -17),
            BackgroundColor3 = color(55, 58, 75),
            BorderSizePixel = 0,
        }, row)
        addCorner(track, 5)
        local ratio = (State[definition.id] - definition.min) / (definition.max - definition.min)
        ratio = clamp(ratio, 0, 1)
        local fill = make("Frame", {
            Size = UDim2.new(ratio, 0, 1, 0),
            BackgroundColor3 = Palette.Accent,
            BorderSizePixel = 0,
        }, track)
        addCorner(fill, 5)
        local knob = make("Frame", {
            Size = UDim2.fromOffset(13, 13),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(ratio, 0, 0.5, 0),
            BackgroundColor3 = Palette.Text,
            BorderSizePixel = 0,
        }, track)
        addCorner(knob, 10)
        addStroke(knob, Palette.Accent, 0.15, 1)

        local draggingSlider = false
        local function setFromX(x)
            local relative = clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            local raw = definition.min + (definition.max - definition.min) * relative
            local step = definition.step or 1
            local value = definition.min + math.floor((raw - definition.min) / step + 0.5) * step
            value = clamp(round(value, 3), definition.min, definition.max)
            State[definition.id] = value
            local newRatio = (value - definition.min) / (definition.max - definition.min)
            fill.Size = UDim2.new(newRatio, 0, 1, 0)
            knob.Position = UDim2.new(newRatio, 0, 0.5, 0)
            valueLabel.Text = formatValue(definition, value)
            applySetting(definition)
        end
        track.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                draggingSlider = true
                ActiveSliderUpdate = setFromX
                ActiveSliderFinalize = function()
                    if definition.rebuild then rebuildAura() end
                end
                setFromX(input.Position.X)
            end
        end)
        track.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                draggingSlider = false
                if ActiveSliderFinalize then ActiveSliderFinalize() end
                ActiveSliderFinalize = nil
                ActiveSliderUpdate = nil
            end
        end)

    elseif definition.type == "button" then
        local action = make("TextButton", {
            Size = UDim2.fromOffset(145, 30),
            Position = UDim2.new(1, -157, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = color(75, 42, 63),
            Text = "RESET",
            TextColor3 = color(255, 180, 193),
            TextSize = 10,
            Font = Enum.Font.GothamBold,
            AutoButtonColor = false,
        }, row)
        addCorner(action, 8)
        action.MouseButton1Click:Connect(function()
            if State.confirmReset then
                action.Text = action.Text == "CONFIRM?" and "RESET" or "CONFIRM?"
                if action.Text == "CONFIRM?" then
                    task.delay(2.5, function()
                        if action.Parent then action.Text = "RESET" end
                    end)
                    return
                end
            end
            State = table.clone(Defaults)
            restoreLighting()
            applyWorld()
            applyInterface()
            rebuildAura()
            renderTab(CurrentTab)
        end)
    end

    row.MouseEnter:Connect(function()
        tween(row, {BackgroundColor3 = Palette.RowHover}, 0.12)
    end)
    row.MouseLeave:Connect(function()
        tween(row, {BackgroundColor3 = Palette.Row}, 0.12)
    end)

    return row
end

local function filterMatches(definition, query)
    if query == "" then return true end
    local haystack = string.lower(definition.label .. " " .. definition.desc .. " " .. definition.id)
    return string.find(haystack, string.lower(query), 1, true) ~= nil
end

renderTab = function(tab)
    CurrentTab = tab
    local page = Definitions[tab]
    if not page then return end

    PageHeading.Text = page.title
    PageDescription.Text = page.description
    clearRows()

    local query = Search.Text or ""
    local displayed = 0
    for _, definition in ipairs(page.settings) do
        if filterMatches(definition, query) then
            displayed = displayed + 1
            makeRow(definition, displayed, query)
        end
    end

    if displayed == 0 then
        make("TextLabel", {
            Size = UDim2.new(1, -20, 0, 45),
            BackgroundTransparency = 1,
            Text = "No settings found",
            TextColor3 = Palette.Muted,
            TextSize = 12,
            Font = Enum.Font.GothamMedium,
            LayoutOrder = 1,
        }, Scroll)
    end

    Scroll.CanvasPosition = Vector2.new(0, 0)
    for name, button in pairs(NavButtons) do
        local selected = name == tab
        button.BackgroundColor3 = selected and color(49, 39, 70) or Palette.Panel2
        button.TextColor3 = selected and Palette.Text or Palette.Muted
        local bar = button:FindFirstChild("SelectedBar")
        if bar then bar.Visible = selected end
    end
end


keepConnection(UserInputService.InputChanged:Connect(function(input)
    if ActiveSliderUpdate and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        ActiveSliderUpdate(input.Position.X)
    end
end))
keepConnection(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if ActiveSliderFinalize then ActiveSliderFinalize() end
        ActiveSliderFinalize = nil
        ActiveSliderUpdate = nil
    end
end))

local function createNav(tab, label, symbol, order)
    local button = make("TextButton", {
        Name = "Nav_" .. tab,
        Size = UDim2.new(1, 0, 0, 43),
        BackgroundColor3 = Palette.Panel2,
        Text = "",
        LayoutOrder = order,
        AutoButtonColor = false,
    }, NavHolder)
    addCorner(button, 9)
    local selectedBar = make("Frame", {
        Name = "SelectedBar",
        Size = UDim2.new(0, 3, 1, -12),
        Position = UDim2.fromOffset(0, 6),
        BackgroundColor3 = Palette.Accent,
        Visible = false,
        BorderSizePixel = 0,
    }, button)
    addCorner(selectedBar, 3)
    make("TextLabel", {
        Size = UDim2.fromOffset(23, 28),
        Position = UDim2.fromOffset(9, 7),
        BackgroundTransparency = 1,
        Text = symbol,
        TextColor3 = Palette.Accent2,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
    }, button)
    make("TextLabel", {
        Size = UDim2.new(1, -43, 1, 0),
        Position = UDim2.fromOffset(39, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Palette.Muted,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, button)
    button.MouseButton1Click:Connect(function() renderTab(tab) end)
    NavButtons[tab] = button
end

createNav("AURA", "Aura Studio", "✧", 1)
createNav("WORLD", "World", "◉", 2)
createNav("SETTINGS", "Settings", "⚙", 3)

Search:GetPropertyChangedSignal("Text"):Connect(function()
    renderTab(CurrentTab)
end)

-- Re-render the current page when compact mode changes.
local function renderCurrent()
    renderTab(CurrentTab)
end

-- Window drag (mouse and touch).
local draggingWindow = false
local dragStartPosition
local windowStartPosition
Header.InputBegan:Connect(function(input)
    if not State.allowDrag then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingWindow = true
        dragStartPosition = input.Position
        windowStartPosition = Main.Position
    end
end)
keepConnection(UserInputService.InputChanged:Connect(function(input)
    if draggingWindow and State.allowDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStartPosition
        Main.Position = UDim2.new(
            windowStartPosition.X.Scale,
            windowStartPosition.X.Offset + delta.X,
            windowStartPosition.Y.Scale,
            windowStartPosition.Y.Offset + delta.Y
        )
    end
end))
keepConnection(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingWindow = false
    end
end))

local function minimizeWindow()
    tween(Main, {BackgroundTransparency = 1}, 0.16)
    task.wait(State.reduceMotion and 0.05 or 0.17)
    Main.Visible = false
    Floating.Visible = true
    local restoreSize = State.minimizeToBubble and State.bubbleSize or 42
    Floating.Text = State.minimizeToBubble and "K" or "↗"
    Floating.Size = UDim2.fromOffset(4, 4)
    tween(Floating, {Size = UDim2.fromOffset(restoreSize, restoreSize)}, 0.22)
end

local function restoreWindow()
    Floating.Visible = false
    Main.Visible = true
    Main.BackgroundTransparency = 1
    Main.Size = UDim2.fromOffset(680, 440)
    tween(Main, {Size = UDim2.fromOffset(720, 470), BackgroundTransparency = 1 - State.uiOpacity}, 0.22)
end

Minimize.MouseButton1Click:Connect(minimizeWindow)
Close.MouseButton1Click:Connect(minimizeWindow)
Floating.MouseButton1Click:Connect(restoreWindow)

-- Allow the restore bubble to be repositioned on touch screens.
local bubbleDragging = false
local bubbleStart
local bubblePosition
Floating.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        bubbleDragging = true
        bubbleStart = input.Position
        bubblePosition = Floating.Position
    end
end)
keepConnection(UserInputService.InputChanged:Connect(function(input)
    if bubbleDragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - bubbleStart
        Floating.Position = UDim2.new(
            bubblePosition.X.Scale,
            bubblePosition.X.Offset + delta.X,
            bubblePosition.Y.Scale,
            bubblePosition.Y.Offset + delta.Y
        )
    end
end))
keepConnection(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        bubbleDragging = false
    end
end))

-- Aura animation loop.
local auraConnection
local function startAuraLoop()
    if auraConnection then auraConnection:Disconnect() end
    auraConnection = keepConnection(RunService.RenderStepped:Connect(function(deltaTime)
        if not State.auraEnabled or not RootPart or not RootPart.Parent or not AuraFolder then return end
        AuraAngle = AuraAngle + math.rad(State.ringSpeed) * deltaTime
        local now = os.clock()
        local pulse = State.pulseEnabled and (1 + math.sin(now * State.pulseSpeed * math.pi * 2) * 0.12) or 1
        local radius = State.ringRadius * pulse
        local center = RootPart.Position + Vector3.new(0, State.ringHeight, 0)
        local count = #AuraNodes

        for index, node in ipairs(AuraNodes) do
            local angle = ((index - 1) / math.max(count, 1)) * math.pi * 2 + AuraAngle
            local position = center + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
            node.CFrame = CFrame.new(position)
            local nodeScale = getPreset().ring * (State.pulseEnabled and pulse or 1)
            node.Size = Vector3.new(0.17, 0.14, 0.17) * nodeScale
            node.Transparency = State.ringEnabled and State.ringTransparency or 1
        end

        for index, node in ipairs(OrbitNodes) do
            local angle = now * State.orbitSpeed + ((index - 1) * math.pi * 2 / 3)
            local orbitRadius = State.ringRadius * 0.58
            local position = RootPart.Position + Vector3.new(
                math.cos(angle) * orbitRadius,
                1.1 + math.sin(angle * 1.5) * 0.45,
                math.sin(angle) * orbitRadius
            )
            node.CFrame = CFrame.new(position)
            node.Transparency = State.orbitEnabled and 0.08 or 1
        end
    end))
end
startAuraLoop()

keepConnection(LocalPlayer.CharacterAdded:Connect(function(character)
    Character = character
    RootPart = nil
    task.wait(0.8)
    if State.auraEnabled then
        rebuildAura()
    end
end))

-- INTRO + initial states.
renderTab("AURA")
applyInterface()
applyWorld()
if State.auraEnabled then
    rebuildAura()
end

Intro.Visible = State.showWatermark
Intro.TextTransparency = 1
Intro.Size = UDim2.fromOffset(280, 48)
tween(Intro, {TextTransparency = 0, Size = UDim2.fromOffset(330, 58)}, 0.35)
task.delay(1.25, function()
    if Intro and Intro.Parent then
        tween(Intro, {TextTransparency = 1}, 0.35)
        task.wait(0.38)
        if Intro and Intro.Parent then Intro:Destroy() end
    end
end)

Main.Size = UDim2.fromOffset(680, 440)
Main.BackgroundTransparency = 1
tween(Main, {Size = UDim2.fromOffset(720, 470), BackgroundTransparency = 1 - State.uiOpacity}, 0.32)

local function cleanupKatsuko()
    for _, connection in ipairs(Connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(Connections)
    if auraConnection then
        pcall(function() auraConnection:Disconnect() end)
        auraConnection = nil
    end
    restoreLighting()
    clearAuraObjects()
    if Screen and Screen.Parent then Screen:Destroy() end
    local remainingAura = Workspace:FindFirstChild(AURA_FOLDER_NAME)
    if remainingAura then remainingAura:Destroy() end
end
SharedEnvironment.__KATSUKO_MM2_CLEANUP = cleanupKatsuko

print("[KATSUKO] MM2 Visual Edition v2.0 loaded.")
print("[KATSUKO] 50 configurable local visual settings are available.")
