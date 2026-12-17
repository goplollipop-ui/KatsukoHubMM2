--[[
    KATSUKO VISUAL | TEST BUILD 0.5
    Delta Android / Roblox client-side visual prototype.

    Main UI:
      * Compact dark dashboard layout with left navigation and cards.
      * Animated KATSUKO VISUAL intro.
      * Close button shrinks the window into a draggable floating icon.
      * Only two pages: Visual and Settings.
      * Settings: accent theme, window opacity, UI scale and icon shape.

    Visual:
      * 10 distinct aura compositions.
      * Aurora ribbons emitted behind the local character while moving.
      * Layered particle effects, foot rings, a floating orb, 3D halo rings,
        and orbiting shards.
      * Everything is local to the current player's character.
      * No sphere toggle: the floating orb is part of the aura presets.

    This is a test build. Executor/game runtime compatibility is not verified.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
if not Player then
    warn("[KATSUKO] LocalPlayer was not found.")
    return
end

local ENV = _G
if typeof(getgenv) == "function" then
    local ok, value = pcall(getgenv)
    if ok and type(value) == "table" then
        ENV = value
    end
end

if type(ENV.__KATSUKO_VISUAL_CLEANUP) == "function" then
    pcall(ENV.__KATSUKO_VISUAL_CLEANUP)
end

local GUI_NAME = "KATSUKO_VISUAL_TEST_05"

local function getGuiParent()
    if typeof(gethui) == "function" then
        local ok, value = pcall(gethui)
        if ok and value then
            return value
        end
    end
    return Player:WaitForChild("PlayerGui")
end

local GuiParent = getGuiParent()
local PreviousGui = GuiParent:FindFirstChild(GUI_NAME)
if PreviousGui then
    PreviousGui:Destroy()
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
    Accent = Color3.fromRGB(151, 100, 255),
    Accent2 = Color3.fromRGB(75, 160, 255),
    Pink = Color3.fromRGB(245, 82, 148),
    Green = Color3.fromRGB(80, 220, 160)
}

local Connections = {}
local function Connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(Connections, connection)
    return connection
end

local function New(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function Round(object, radius)
    New("UICorner", {CornerRadius = UDim.new(0, radius)}, object)
end

local function Stroke(object, color, transparency, thickness)
    return New("UIStroke", {
        Color = color or Palette.Accent,
        Transparency = transparency == nil and 0.6 or transparency,
        Thickness = thickness or 1
    }, object)
end

local function Gradient(object, colorA, colorB, rotation)
    New("UIGradient", {
        Color = ColorSequence.new(colorA, colorB),
        Rotation = rotation or 0
    }, object)
end

local function Animate(object, properties, duration, style)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(
            duration or 0.22,
            style or Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out
        ),
        properties
    )
    animation:Play()
    return animation
end

local function Text(parent, value, position, size, textSize, color, font, align)
    return New("TextLabel", {
        Position = position,
        Size = size,
        BackgroundTransparency = 1,
        Text = value,
        TextColor3 = color or Palette.White,
        TextSize = textSize or 11,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = align or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    }, parent)
end

local Screen = New("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 99999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, GuiParent)

local RootScale = New("UIScale", {Scale = 1}, Screen)

local function UpdateScale()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    RootScale.Scale = math.clamp(
        math.min(viewport.X / 720, viewport.Y / 540),
        0.48,
        1
    )
end

UpdateScale()
if Workspace.CurrentCamera then
    Connect(
        Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"),
        UpdateScale
    )
end

-- =========================================================
-- AURA PRESETS
-- All 10 presets use different colors, motion, orb scale,
-- halo tilt, ring layout, particle density and ribbon shape.
-- =========================================================

local AuraPresets = {
    {
        Name = "Aurora Borealis",
        Subtitle = "Polar light waves",
        A = Color3.fromRGB(75, 255, 190),
        B = Color3.fromRGB(65, 155, 255),
        C = Color3.fromRGB(185, 105, 255),
        Radius = 2.8, RingY = -2.45, RingCount = 26,
        OrbSize = 1.65, OrbHeight = 2.65, OrbAlpha = 0.47,
        HaloRadius = 1.42, HaloHeight = 3.05, HaloTilt = 0.35,
        Shards = 5, Rate = 26, ParticleSpeed = 2.0,
        ParticleSize = 0.40, Glow = 2.3, RibbonWidth = 0.72,
        RibbonLife = 1.10, RibbonWave = 0.80, RibbonRate = 0.105,
        Motion = 1.10, Pattern = "Wave"
    },
    {
        Name = "Solar Flare",
        Subtitle = "Burning gold corona",
        A = Color3.fromRGB(255, 190, 65),
        B = Color3.fromRGB(255, 72, 55),
        C = Color3.fromRGB(255, 235, 145),
        Radius = 3.15, RingY = -2.38, RingCount = 22,
        OrbSize = 1.95, OrbHeight = 2.85, OrbAlpha = 0.30,
        HaloRadius = 1.55, HaloHeight = 3.15, HaloTilt = 0.90,
        Shards = 6, Rate = 34, ParticleSpeed = 3.6,
        ParticleSize = 0.55, Glow = 3.0, RibbonWidth = 0.60,
        RibbonLife = 0.82, RibbonWave = 0.48, RibbonRate = 0.085,
        Motion = 1.55, Pattern = "Flare"
    },
    {
        Name = "Celestial",
        Subtitle = "Violet star sanctuary",
        A = Color3.fromRGB(170, 120, 255),
        B = Color3.fromRGB(85, 110, 255),
        C = Color3.fromRGB(245, 205, 255),
        Radius = 2.65, RingY = -2.52, RingCount = 30,
        OrbSize = 1.45, OrbHeight = 2.95, OrbAlpha = 0.38,
        HaloRadius = 1.28, HaloHeight = 3.22, HaloTilt = 0.15,
        Shards = 8, Rate = 20, ParticleSpeed = 1.55,
        ParticleSize = 0.30, Glow = 2.2, RibbonWidth = 0.48,
        RibbonLife = 1.25, RibbonWave = 0.95, RibbonRate = 0.13,
        Motion = 0.82, Pattern = "Star"
    },
    {
        Name = "Ocean Spirit",
        Subtitle = "Deep blue tidal veil",
        A = Color3.fromRGB(50, 205, 255),
        B = Color3.fromRGB(40, 100, 235),
        C = Color3.fromRGB(95, 255, 230),
        Radius = 3.35, RingY = -2.35, RingCount = 24,
        OrbSize = 1.75, OrbHeight = 2.55, OrbAlpha = 0.40,
        HaloRadius = 1.60, HaloHeight = 2.95, HaloTilt = 0.62,
        Shards = 4, Rate = 29, ParticleSpeed = 2.4,
        ParticleSize = 0.48, Glow = 2.4, RibbonWidth = 0.88,
        RibbonLife = 1.28, RibbonWave = 1.0, RibbonRate = 0.095,
        Motion = 1.30, Pattern = "Tide"
    },
    {
        Name = "Sakura Dream",
        Subtitle = "Petal pink bloom",
        A = Color3.fromRGB(255, 130, 195),
        B = Color3.fromRGB(190, 105, 255),
        C = Color3.fromRGB(255, 220, 240),
        Radius = 2.90, RingY = -2.42, RingCount = 28,
        OrbSize = 1.55, OrbHeight = 2.75, OrbAlpha = 0.43,
        HaloRadius = 1.35, HaloHeight = 3.08, HaloTilt = 1.10,
        Shards = 7, Rate = 25, ParticleSpeed = 1.8,
        ParticleSize = 0.62, Glow = 2.0, RibbonWidth = 0.56,
        RibbonLife = 1.15, RibbonWave = 0.78, RibbonRate = 0.11,
        Motion = 0.96, Pattern = "Petal"
    },
    {
        Name = "Emerald Dragon",
        Subtitle = "Ancient green energy",
        A = Color3.fromRGB(75, 255, 130),
        B = Color3.fromRGB(20, 165, 100),
        C = Color3.fromRGB(200, 255, 100),
        Radius = 3.20, RingY = -2.33, RingCount = 20,
        OrbSize = 1.90, OrbHeight = 2.70, OrbAlpha = 0.35,
        HaloRadius = 1.52, HaloHeight = 3.12, HaloTilt = 0.78,
        Shards = 9, Rate = 31, ParticleSpeed = 2.8,
        ParticleSize = 0.42, Glow = 2.7, RibbonWidth = 0.74,
        RibbonLife = 0.95, RibbonWave = 0.56, RibbonRate = 0.075,
        Motion = 1.65, Pattern = "Coil"
    },
    {
        Name = "Frost Crown",
        Subtitle = "Crystal winter halo",
        A = Color3.fromRGB(205, 250, 255),
        B = Color3.fromRGB(90, 175, 255),
        C = Color3.fromRGB(255, 255, 255),
        Radius = 3.00, RingY = -2.48, RingCount = 32,
        OrbSize = 1.42, OrbHeight = 3.00, OrbAlpha = 0.36,
        HaloRadius = 1.72, HaloHeight = 3.18, HaloTilt = 0.08,
        Shards = 10, Rate = 36, ParticleSpeed = 1.3,
        ParticleSize = 0.36, Glow = 2.5, RibbonWidth = 0.45,
        RibbonLife = 1.35, RibbonWave = 1.10, RibbonRate = 0.14,
        Motion = 0.75, Pattern = "Frost"
    },
    {
        Name = "Void Prism",
        Subtitle = "Dark violet refraction",
        A = Color3.fromRGB(135, 80, 255),
        B = Color3.fromRGB(65, 40, 135),
        C = Color3.fromRGB(255, 80, 210),
        Radius = 2.72, RingY = -2.40, RingCount = 24,
        OrbSize = 2.05, OrbHeight = 2.80, OrbAlpha = 0.25,
        HaloRadius = 1.30, HaloHeight = 3.08, HaloTilt = 1.28,
        Shards = 6, Rate = 18, ParticleSpeed = 2.6,
        ParticleSize = 0.52, Glow = 2.9, RibbonWidth = 0.78,
        RibbonLife = 1.02, RibbonWave = 0.62, RibbonRate = 0.09,
        Motion = 1.25, Pattern = "Prism"
    },
    {
        Name = "Heavenly Gold",
        Subtitle = "Radiant golden rings",
        A = Color3.fromRGB(255, 225, 125),
        B = Color3.fromRGB(255, 165, 65),
        C = Color3.fromRGB(255, 255, 215),
        Radius = 3.10, RingY = -2.44, RingCount = 28,
        OrbSize = 1.72, OrbHeight = 3.10, OrbAlpha = 0.34,
        HaloRadius = 1.86, HaloHeight = 3.30, HaloTilt = 0.48,
        Shards = 8, Rate = 23, ParticleSpeed = 2.0,
        ParticleSize = 0.40, Glow = 2.8, RibbonWidth = 0.52,
        RibbonLife = 1.18, RibbonWave = 0.85, RibbonRate = 0.12,
        Motion = 1.0, Pattern = "Orbit"
    },
    {
        Name = "Dreamwave",
        Subtitle = "Pink cyan flowing light",
        A = Color3.fromRGB(255, 105, 190),
        B = Color3.fromRGB(70, 220, 255),
        C = Color3.fromRGB(180, 125, 255),
        Radius = 3.40, RingY = -2.34, RingCount = 26,
        OrbSize = 1.82, OrbHeight = 2.66, OrbAlpha = 0.32,
        HaloRadius = 1.56, HaloHeight = 3.13, HaloTilt = 0.95,
        Shards = 7, Rate = 32, ParticleSpeed = 2.5,
        ParticleSize = 0.48, Glow = 2.6, RibbonWidth = 0.92,
        RibbonLife = 1.42, RibbonWave = 1.18, RibbonRate = 0.08,
        Motion = 1.45, Pattern = "Wave"
    }
}

local AuraEnabled = false
local SelectedAura = 1
local AuraObjects = {}
local ActiveRibbons = {}
local AuraHeartbeat = nil
local CharacterAddedConnection = nil
local LastRibbonTime = 0
local AuraStarted = 0
local CurrentAuraCharacter = nil

local function TrackAuraObject(object)
    table.insert(AuraObjects, object)
    return object
end

local function MakeVisualPart(name, shape, size, color, material, transparency)
    local part = New("Part", {
        Name = name,
        Shape = shape or Enum.PartType.Ball,
        Size = size,
        Color = color,
        Material = material or Enum.Material.Neon,
        Transparency = transparency or 0,
        Anchored = true,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
        Massless = true
    }, Workspace)
    TrackAuraObject(part)
    return part
end

local function ClearRibbons()
    for index = #ActiveRibbons, 1, -1 do
        local item = ActiveRibbons[index]
        if item.partA then item.partA:Destroy() end
        if item.partB then item.partB:Destroy() end
        table.remove(ActiveRibbons, index)
    end
end

local function ClearAura()
    if AuraHeartbeat then
        AuraHeartbeat:Disconnect()
        AuraHeartbeat = nil
    end
    ClearRibbons()
    for index = #AuraObjects, 1, -1 do
        local object = AuraObjects[index]
        if object and object.Parent then
            object:Destroy()
        end
        AuraObjects[index] = nil
    end
    CurrentAuraCharacter = nil
end

local function CreateAuroraRibbon(root, preset, direction, side, elapsed)
    local center = root.Position - direction * 0.85 + Vector3.new(0, 0.45, 0)
    local width = preset.RibbonWidth
    local pointA = center - side * width
    local pointB = center + side * width

    local partA = New("Part", {
        Name = "KatsukoAuroraAnchor",
        Size = Vector3.new(0.08, 0.08, 0.08),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false
    }, Workspace)

    local partB = New("Part", {
        Name = "KatsukoAuroraAnchor",
        Size = Vector3.new(0.08, 0.08, 0.08),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false
    }, Workspace)

    partA.Position = pointA
    partB.Position = pointB

    local attachmentA = New("Attachment", {}, partA)
    local attachmentB = New("Attachment", {}, partB)

    local beam = New("Beam", {
        Name = "KatsukoAuroraRibbon",
        Attachment0 = attachmentA,
        Attachment1 = attachmentB,
        FaceCamera = true,
        Segments = 12,
        Width0 = preset.RibbonWidth,
        Width1 = 0.025,
        CurveSize0 = preset.RibbonWave,
        CurveSize1 = -preset.RibbonWave,
        Color = ColorSequence.new(preset.A, preset.B),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.13),
            NumberSequenceKeypoint.new(0.45, 0.27),
            NumberSequenceKeypoint.new(1, 0.88)
        }),
        LightEmission = 1,
        LightInfluence = 0
    }, partA)

    table.insert(ActiveRibbons, {
        partA = partA,
        partB = partB,
        beam = beam,
        startA = pointA,
        startB = pointB,
        direction = direction,
        side = side,
        age = 0,
        life = preset.RibbonLife,
        phase = elapsed * 2.7 + math.random(),
        width = width,
        wave = preset.RibbonWave
    })

    -- Strict cap for mobile performance.
    while #ActiveRibbons > 14 do
        local oldest = table.remove(ActiveRibbons, 1)
        if oldest.partA then oldest.partA:Destroy() end
        if oldest.partB then oldest.partB:Destroy() end
    end
end

local function CreateAura()
    ClearAura()
    if not AuraEnabled then return end

    local character = Player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local head = character and character:FindFirstChild("Head")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not root or not head or not humanoid then
        return
    end

    CurrentAuraCharacter = character
    local preset = AuraPresets[SelectedAura]
    AuraStarted = os.clock()
    LastRibbonTime = 0

    -- Body glow and local particle emitter.
    local glow = TrackAuraObject(New("Highlight", {
        Name = "KatsukoAuroraGlow",
        Adornee = character,
        FillColor = preset.A,
        OutlineColor = preset.C,
        FillTransparency = 0.91,
        OutlineTransparency = 0.20,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    }, character))

    local particleAttachment = TrackAuraObject(New("Attachment", {
        Name = "KatsukoAuraParticlePoint",
        Position = Vector3.new(0, 0.15, 0)
    }, root))

    local particles = TrackAuraObject(New("ParticleEmitter", {
        Name = "KatsukoAuraParticles",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(preset.A, preset.C),
        LightEmission = 0.9,
        LightInfluence = 0,
        Rate = preset.Rate,
        Lifetime = NumberRange.new(0.75, 1.65),
        Speed = NumberRange.new(preset.ParticleSpeed * 0.35, preset.ParticleSpeed),
        SpreadAngle = Vector2.new(180, 180),
        Rotation = NumberRange.new(0, 360),
        RotSpeed = NumberRange.new(-95, 95),
        Drag = 1.2,
        Acceleration = Vector3.new(0, 0.35, 0),
        EmissionDirection = Enum.NormalId.Top,
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, preset.ParticleSize),
            NumberSequenceKeypoint.new(0.5, preset.ParticleSize * 0.72),
            NumberSequenceKeypoint.new(1, 0)
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.08),
            NumberSequenceKeypoint.new(0.7, 0.28),
            NumberSequenceKeypoint.new(1, 1)
        })
    }, particleAttachment))

    local pointLight = TrackAuraObject(New("PointLight", {
        Name = "KatsukoAuraLight",
        Color = preset.A,
        Brightness = preset.Glow,
        Range = 13,
        Shadows = false
    }, particleAttachment))

    -- Foot ring: small neon beads moving in a clean circular formation.
    local footNodes = {}
    for index = 1, preset.RingCount do
        local node = MakeVisualPart(
            "KatsukoFootRing",
            Enum.PartType.Ball,
            Vector3.new(0.12, 0.12, 0.12),
            index % 2 == 0 and preset.A or preset.B,
            Enum.Material.Neon,
            0.04
        )
        table.insert(footNodes, node)
    end

    -- Floating orb above the avatar's head.
    local orb = MakeVisualPart(
        "KatsukoFloatingOrb",
        Enum.PartType.Ball,
        Vector3.new(preset.OrbSize, preset.OrbSize, preset.OrbSize),
        preset.A,
        Enum.Material.ForceField,
        preset.OrbAlpha
    )

    local orbLight = TrackAuraObject(New("PointLight", {
        Name = "KatsukoOrbLight",
        Color = preset.C,
        Brightness = preset.Glow * 0.8,
        Range = 10,
        Shadows = false
    }, orb))

    -- The 3D halo is made from spatially positioned neon segments,
    -- not a flat screen image.
    local haloNodes = {}
    local haloCount = 28
    for index = 1, haloCount do
        local size = (index % 4 == 0) and 0.20 or 0.13
        local node = MakeVisualPart(
            "Katsuko3DHalo",
            Enum.PartType.Ball,
            Vector3.new(size, size, size),
            index % 3 == 0 and preset.C or preset.B,
            Enum.Material.Neon,
            0.02
        )
        table.insert(haloNodes, node)
    end

    -- Orbiting crystal fragments for extra depth around the orb and halo.
    local shards = {}
    for index = 1, preset.Shards do
        local shard = MakeVisualPart(
            "KatsukoOrbitShard",
            Enum.PartType.Block,
            Vector3.new(0.16, 0.42, 0.16),
            index % 2 == 0 and preset.B or preset.C,
            Enum.Material.Neon,
            0.08
        )
        table.insert(shards, shard)
    end

    -- Three differently weighted Trails supplement the aurora ribbons.
    local trails = {}
    for index = 1, 3 do
        local left = TrackAuraObject(New("Attachment", {
            Name = "KatsukoAuroraTrailA" .. tostring(index),
            Position = Vector3.new(-0.45 + index * 0.30, -0.15 + index * 0.08, 0.55 + index * 0.10)
        }, root))
        local right = TrackAuraObject(New("Attachment", {
            Name = "KatsukoAuroraTrailB" .. tostring(index),
            Position = Vector3.new(-0.45 + index * 0.30, 0.30 + index * 0.08, 0.95 + index * 0.10)
        }, root))

        local trail = TrackAuraObject(New("Trail", {
            Name = "KatsukoAuroraTrail",
            Attachment0 = left,
            Attachment1 = right,
            Lifetime = preset.RibbonLife * (0.65 + index * 0.10),
            MinLength = 0.08,
            FaceCamera = true,
            LightEmission = 1,
            LightInfluence = 0,
            Color = ColorSequence.new(
                index == 2 and preset.C or preset.A,
                preset.B
            ),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.08),
                NumberSequenceKeypoint.new(0.55, 0.28),
                NumberSequenceKeypoint.new(1, 1)
            }),
            WidthScale = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.85),
                NumberSequenceKeypoint.new(0.45, 0.52),
                NumberSequenceKeypoint.new(1, 0)
            })
        }, root))
        table.insert(trails, trail)
    end

    local lastPosition = root.Position

    AuraHeartbeat = RunService.Heartbeat:Connect(function(deltaTime)
        if not AuraEnabled or not root.Parent or not head.Parent then
            ClearAura()
            return
        end

        local elapsed = os.clock() - AuraStarted
        local movement = humanoid.MoveDirection
        local velocity = root.AssemblyLinearVelocity
        local flatVelocity = Vector3.new(velocity.X, 0, velocity.Z)
        local direction = flatVelocity.Magnitude > 0.5
            and flatVelocity.Unit
            or Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit

        if direction.Magnitude < 0.01 then
            direction = Vector3.new(0, 0, -1)
        end
        local side = Vector3.new(-direction.Z, 0, direction.X)

        -- Foot ring pulses and rotates below the avatar.
        local footCenter = root.Position + Vector3.new(0, preset.RingY, 0)
        local pulse = 1 + math.sin(elapsed * 2.4 * preset.Motion) * 0.045
        for index, node in ipairs(footNodes) do
            if node.Parent then
                local angle = (index / #footNodes) * math.pi * 2
                    + elapsed * 0.72 * preset.Motion
                local radius = preset.Radius * pulse
                local bob = math.sin(elapsed * 2.1 + index * 0.35) * 0.035
                node.Position = footCenter + Vector3.new(
                    math.cos(angle) * radius,
                    bob,
                    math.sin(angle) * radius
                )
            end
        end

        -- Orb floats over the head with a soft scale pulse.
        local orbCenter = head.Position + Vector3.new(
            0,
            preset.OrbHeight + math.sin(elapsed * 1.65 * preset.Motion) * 0.16,
            0
        )
        local orbPulse = 1 + math.sin(elapsed * 2.1) * 0.055
        local orbSize = preset.OrbSize * orbPulse
        orb.Size = Vector3.new(orbSize, orbSize, orbSize)
        orb.CFrame = CFrame.new(orbCenter)
            * CFrame.Angles(elapsed * 0.45, elapsed * 0.85, elapsed * 0.3)

        -- 3D tilted halo rotates around the floating orb.
        for index, node in ipairs(haloNodes) do
            if node.Parent then
                local angle = (index / #haloNodes) * math.pi * 2
                    + elapsed * 0.95 * preset.Motion
                local x = math.cos(angle) * preset.HaloRadius
                local z = math.sin(angle) * preset.HaloRadius
                local y = math.sin(angle * 2 + elapsed * 0.7) * 0.13

                local localPoint = Vector3.new(x, y, z)
                local rotation = CFrame.Angles(
                    preset.HaloTilt,
                    elapsed * 0.38,
                    math.sin(elapsed * 0.5) * 0.16
                )
                node.Position = orbCenter
                    + rotation:VectorToWorldSpace(localPoint)
                    + Vector3.new(0, preset.HaloHeight - preset.OrbHeight, 0)
            end
        end

        -- Orbiting shards create an additional animated energy crown.
        for index, shard in ipairs(shards) do
            if shard.Parent then
                local angle = elapsed * (0.72 + index * 0.035) * preset.Motion
                    + (index / #shards) * math.pi * 2
                local radius = preset.HaloRadius + 0.42
                local center = orbCenter + Vector3.new(0, 0.15, 0)
                local position = center + Vector3.new(
                    math.cos(angle) * radius,
                    math.sin(angle * 1.7) * 0.42,
                    math.sin(angle) * radius
                )
                shard.CFrame = CFrame.new(position)
                    * CFrame.Angles(angle * 1.2, angle, angle * 0.7)
            end
        end

        -- Spawn aurora ribbon pulses only while the character is moving.
        local moved = (root.Position - lastPosition).Magnitude
        if movement.Magnitude > 0.12 and moved > 0.015
            and elapsed - LastRibbonTime >= preset.RibbonRate then
            LastRibbonTime = elapsed
            CreateAuroraRibbon(root, preset, direction, side, elapsed)
        end
        lastPosition = root.Position

        -- Animate and retire world-space ribbon pulses.
        for index = #ActiveRibbons, 1, -1 do
            local ribbon = ActiveRibbons[index]
            ribbon.age = ribbon.age + deltaTime
            local lifeAlpha = math.clamp(ribbon.age / ribbon.life, 0, 1)

            if lifeAlpha >= 1 then
                if ribbon.partA then ribbon.partA:Destroy() end
                if ribbon.partB then ribbon.partB:Destroy() end
                table.remove(ActiveRibbons, index)
            else
                local age = ribbon.age
                local phase = age * 5 + ribbon.phase
                local pattern = preset.Pattern
                local drift = ribbon.direction * (age * 2.5)
                local lift = Vector3.new(0, age * 0.5, 0)
                local swayAmount = math.sin(phase) * ribbon.wave * 0.35

                if pattern == "Flare" then
                    swayAmount = math.sin(phase * 1.4) * ribbon.wave * (0.25 + age)
                    lift = lift + Vector3.new(0, math.sin(phase) * 0.25, 0)
                elseif pattern == "Star" then
                    swayAmount = math.sin(phase * 2.1) * ribbon.wave * 0.42
                    lift = lift + Vector3.new(0, math.cos(phase) * 0.35, 0)
                elseif pattern == "Tide" then
                    swayAmount = math.sin(phase * 0.75) * ribbon.wave * 0.62
                    lift = lift + Vector3.new(0, math.sin(phase * 0.7) * 0.18, 0)
                elseif pattern == "Petal" then
                    swayAmount = math.sin(phase * 0.8) * ribbon.wave * 0.75
                    drift = drift + ribbon.side * (age * 0.42)
                elseif pattern == "Coil" then
                    swayAmount = math.sin(phase * 1.8) * ribbon.wave * 0.32
                    lift = lift + Vector3.new(0, age * 0.7, 0)
                elseif pattern == "Frost" then
                    swayAmount = math.sin(phase * 3.2) * ribbon.wave * 0.18
                    lift = lift + Vector3.new(0, math.sin(phase * 2) * 0.12, 0)
                elseif pattern == "Prism" then
                    swayAmount = math.sin(phase * 1.6) * ribbon.wave * 0.55
                    drift = drift + ribbon.side * math.cos(phase) * 0.12
                elseif pattern == "Orbit" then
                    swayAmount = math.sin(phase) * ribbon.wave * 0.28
                    lift = lift + Vector3.new(0, math.cos(phase * 0.65) * 0.3, 0)
                end

                local sway = ribbon.side * swayAmount
                ribbon.partA.Position = ribbon.startA - drift + lift + sway
                ribbon.partB.Position = ribbon.startB - drift - lift - sway

                local fade = 0.10 + lifeAlpha * 0.82
                ribbon.beam.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, fade),
                    NumberSequenceKeypoint.new(0.55, math.min(0.98, fade + 0.12)),
                    NumberSequenceKeypoint.new(1, 1)
                })
                ribbon.beam.Width0 = ribbon.width * (1 - lifeAlpha * 0.6)
                ribbon.beam.Width1 = 0.015
            end
        end
    end)
end

local function SetAuraEnabled(value)
    AuraEnabled = value
    if AuraEnabled then
        CreateAura()
    else
        ClearAura()
    end
end

local function SelectAura(index)
    SelectedAura = math.clamp(index, 1, #AuraPresets)
    if AuraEnabled then
        CreateAura()
    end
end

Connect(Player.CharacterAdded, function()
    task.wait(1.0)
    if AuraEnabled then
        CreateAura()
    end
end)


-- =========================================================
-- INTRO: KATSUKO VISUAL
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
    Size = UDim2.fromOffset(250, 250),
    BackgroundColor3 = Palette.Accent,
    BackgroundTransparency = 0.93,
    BorderSizePixel = 0,
    ZIndex = 101
}, Intro)
Round(IntroGlow, 200)

local IntroRing = New("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.39),
    Size = UDim2.fromOffset(110, 110),
    BackgroundTransparency = 1,
    ZIndex = 102
}, Intro)
Round(IntroRing, 100)
local IntroRingStroke = Stroke(IntroRing, Palette.Accent, 0.06, 2)

local IntroLogo = New("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.39),
    Size = UDim2.fromOffset(78, 78),
    BackgroundColor3 = Palette.Panel2,
    BorderSizePixel = 0,
    ZIndex = 103
}, Intro)
Round(IntroLogo, 22)
Stroke(IntroLogo, Palette.Accent, 0.12, 1.4)
Gradient(IntroLogo, Color3.fromRGB(41, 30, 65), Color3.fromRGB(16, 28, 47), 45)

Text(
    IntroLogo, "K",
    UDim2.fromScale(0, 0),
    UDim2.fromScale(1, 1),
    43, Palette.White,
    Enum.Font.GothamBlack, Enum.TextXAlignment.Center
).ZIndex = 104

local IntroTitle = Text(
    Intro, "KATSUKO VISUAL",
    UDim2.new(0.5, -190, 0.56, 0),
    UDim2.fromOffset(380, 42),
    29, Palette.White,
    Enum.Font.GothamBlack, Enum.TextXAlignment.Center
)
IntroTitle.TextTransparency = 1
IntroTitle.ZIndex = 103

local IntroCaption = Text(
    Intro, "A NEW ATMOSPHERE",
    UDim2.new(0.5, -170, 0.625, 0),
    UDim2.fromOffset(340, 22),
    10, Palette.Muted,
    Enum.Font.GothamMedium, Enum.TextXAlignment.Center
)
IntroCaption.TextTransparency = 1
IntroCaption.ZIndex = 103

local ProgressBack = New("Frame", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.fromScale(0.5, 0.715),
    Size = UDim2.fromOffset(210, 4),
    BackgroundColor3 = Palette.Panel2,
    BorderSizePixel = 0,
    ZIndex = 103
}, Intro)
Round(ProgressBack, 5)

local Progress = New("Frame", {
    Size = UDim2.fromScale(0, 1),
    BackgroundColor3 = Palette.Accent,
    BorderSizePixel = 0,
    ZIndex = 104
}, ProgressBack)
Round(Progress, 5)
Gradient(Progress, Palette.Accent, Palette.Accent2, 0)

local LoadingText = Text(
    Intro, "INITIALIZING VISUAL ENGINE",
    UDim2.new(0.5, -140, 0.75, 0),
    UDim2.fromOffset(280, 18),
    9, Palette.Muted,
    Enum.Font.GothamMedium, Enum.TextXAlignment.Center
)
LoadingText.TextTransparency = 1
LoadingText.ZIndex = 103

for index = 1, 24 do
    local dot = New("Frame", {
        Size = UDim2.fromOffset(math.random(2, 4), math.random(2, 4)),
        Position = UDim2.fromScale(math.random(), math.random()),
        BackgroundColor3 = index % 2 == 0 and Palette.Accent or Palette.Accent2,
        BackgroundTransparency = 0.38,
        BorderSizePixel = 0,
        ZIndex = 101
    }, Intro)
    Round(dot, 5)
end

-- =========================================================
-- MAIN WINDOW SHELL
-- =========================================================

local Main = New("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.53),
    Size = UDim2.fromOffset(720, 510),
    BackgroundColor3 = Palette.Background,
    BackgroundTransparency = 0.035,
    BorderSizePixel = 0,
    Visible = false,
    ClipsDescendants = true
}, Screen)
Round(Main, 14)
local MainStroke = Stroke(Main, Palette.Accent, 0.52, 1)
local MainScale = New("UIScale", {Scale = 0.91}, Main)

local Header = New("Frame", {
    Size = UDim2.new(1, 0, 0, 59),
    BackgroundColor3 = Palette.Header,
    BorderSizePixel = 0
}, Main)

local BrandIcon = New("Frame", {
    Position = UDim2.fromOffset(14, 10),
    Size = UDim2.fromOffset(38, 38),
    BackgroundColor3 = Palette.Accent,
    BorderSizePixel = 0
}, Header)
Round(BrandIcon, 10)
Gradient(BrandIcon, Palette.Accent, Palette.Accent2, 35)

Text(
    BrandIcon, "K",
    UDim2.fromScale(0, 0),
    UDim2.fromScale(1, 1),
    22, Palette.White,
    Enum.Font.GothamBlack, Enum.TextXAlignment.Center
)

Text(
    Header, "KATSUKO VISUAL",
    UDim2.fromOffset(61, 8),
    UDim2.fromOffset(190, 23),
    14, Palette.White,
    Enum.Font.GothamBlack
)

Text(
    Header, "MM2  /  VISUAL EDITION",
    UDim2.fromOffset(62, 31),
    UDim2.fromOffset(190, 14),
    8, Palette.Muted,
    Enum.Font.GothamMedium
)

local Search = New("TextBox", {
    Position = UDim2.new(1, -152, 0, 13),
    Size = UDim2.fromOffset(92, 33),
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
    Position = UDim2.new(1, -53, 0, 13),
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
    Position = UDim2.new(1, -26, 0, 13),
    Size = UDim2.fromOffset(22, 33),
    BackgroundColor3 = Color3.fromRGB(54, 29, 43),
    Text = "X",
    TextColor3 = Palette.Pink,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)
Round(Close, 7)

local Sidebar = New("Frame", {
    Position = UDim2.fromOffset(9, 68),
    Size = UDim2.new(0, 148, 1, -77),
    BackgroundColor3 = Palette.Sidebar,
    BorderSizePixel = 0
}, Main)
Round(Sidebar, 10)

Text(
    Sidebar, "SELECT PAGE",
    UDim2.fromOffset(13, 12),
    UDim2.new(1, -24, 0, 18),
    9, Palette.Muted, Enum.Font.GothamBold
)

local Nav = New("Frame", {
    Position = UDim2.fromOffset(7, 39),
    Size = UDim2.new(1, -14, 0, 110),
    BackgroundTransparency = 1
}, Sidebar)
New("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Nav)

Text(
    Sidebar, "KATSUKO  /  0.5",
    UDim2.new(0, 10, 1, -31),
    UDim2.new(1, -20, 0, 18),
    8, Palette.Muted,
    Enum.Font.GothamMedium, Enum.TextXAlignment.Center
)

local Content = New("Frame", {
    Position = UDim2.fromOffset(166, 68),
    Size = UDim2.new(1, -175, 1, -77),
    BackgroundColor3 = Palette.Sidebar,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, Main)
Round(Content, 10)

local PageTitle = Text(
    Content, "VISUAL",
    UDim2.fromOffset(16, 10),
    UDim2.new(1, -32, 0, 24),
    16, Palette.White, Enum.Font.GothamBlack
)

local PageSubtitle = Text(
    Content, "Atmosphere and character effects",
    UDim2.fromOffset(17, 34),
    UDim2.new(1, -34, 0, 18),
    9, Palette.Muted, Enum.Font.Gotham
)

New("Frame", {
    Position = UDim2.fromOffset(16, 58),
    Size = UDim2.new(1, -32, 0, 1),
    BackgroundColor3 = Palette.Panel2,
    BorderSizePixel = 0
}, Content)

-- Forward declarations needed by Settings callbacks.
local Bubble = nil
local BubbleCorner = nil

local Pages = {
    {Name = "Visual", Code = "01"},
    {Name = "Settings", Code = "02"}
}

local NavButtons = {}
local VisualPage = nil
local SettingsPage = nil
local CurrentPage = "Visual"
local AuraStatusLabel = nil
local AuraToggleButton = nil
local SelectedAuraLabel = nil
local AuraStyleButtons = {}

local function ClearPage()
    if VisualPage then
        VisualPage:Destroy()
        VisualPage = nil
    end
    if SettingsPage then
        SettingsPage:Destroy()
        SettingsPage = nil
    end
end

local function MakeCard(parent, title, subtitle, position, size)
    local card = New("Frame", {
        Position = position,
        Size = size,
        BackgroundColor3 = Palette.Card,
        BorderSizePixel = 0
    }, parent)
    Round(card, 9)
    Stroke(card, Palette.Panel2, 0.22, 1)
    Text(
        card, title,
        UDim2.fromOffset(11, 7),
        UDim2.new(1, -22, 0, 18),
        10, Palette.White, Enum.Font.GothamBold
    )
    if subtitle then
        Text(
            card, subtitle,
            UDim2.fromOffset(11, 25),
            UDim2.new(1, -22, 0, 14),
            7, Palette.Muted, Enum.Font.Gotham
        )
    end
    return card
end

local function RefreshAuraCard()
    if AuraStatusLabel then
        AuraStatusLabel.Text = AuraEnabled and "ACTIVE" or "INACTIVE"
        AuraStatusLabel.TextColor3 = AuraEnabled and Palette.Green or Palette.Muted
    end
    if AuraToggleButton then
        AuraToggleButton.Text = AuraEnabled and "ON" or "OFF"
        AuraToggleButton.BackgroundColor3 = AuraEnabled
            and Color3.fromRGB(42, 75, 62)
            or Palette.Panel2
    end
    if SelectedAuraLabel then
        SelectedAuraLabel.Text = "SELECTED: " .. AuraPresets[SelectedAura].Name
    end

    for index, button in ipairs(AuraStyleButtons) do
        local selected = index == SelectedAura
        local preset = AuraPresets[index]
        local edge = button:FindFirstChild("StyleEdge")
        local mark = button:FindFirstChild("SelectedMark")
        local swatch = button:FindFirstChild("Swatch")
        if edge then
            edge.Color = selected and preset.A or Palette.Panel2
            edge.Transparency = selected and 0.08 or 0.35
        end
        if mark then mark.Visible = selected end
        if swatch then swatch.BackgroundColor3 = preset.A end
        Animate(button, {
            BackgroundColor3 = selected
                and Color3.fromRGB(43, 34, 62)
                or Palette.Card
        }, 0.14)
    end
end

local function BuildVisualPage()
    VisualPage = New("Frame", {
        Name = "VisualPage",
        Position = UDim2.fromOffset(0, 60),
        Size = UDim2.new(1, 0, 1, -60),
        BackgroundTransparency = 1
    }, Content)

    local AuraCard = MakeCard(
        VisualPage,
        "AURA STUDIO",
        "Aurora ribbons, floating orb, 3D halo and particles",
        UDim2.fromOffset(13, 7),
        UDim2.new(1, -26, 0, 55)
    )

    AuraStatusLabel = Text(
        AuraCard,
        AuraEnabled and "ACTIVE" or "INACTIVE",
        UDim2.new(1, -178, 0, 8),
        UDim2.fromOffset(92, 16),
        8,
        AuraEnabled and Palette.Green or Palette.Muted,
        Enum.Font.GothamBold,
        Enum.TextXAlignment.Right
    )

    AuraToggleButton = New("TextButton", {
        Position = UDim2.new(1, -69, 0, 13),
        Size = UDim2.fromOffset(56, 29),
        BackgroundColor3 = AuraEnabled
            and Color3.fromRGB(42, 75, 62)
            or Palette.Panel2,
        Text = AuraEnabled and "ON" or "OFF",
        TextColor3 = Palette.White,
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, AuraCard)
    Round(AuraToggleButton, 7)

    AuraToggleButton.Activated:Connect(function()
        SetAuraEnabled(not AuraEnabled)
        RefreshAuraCard()
    end)

    Text(
        VisualPage, "AURA STYLES",
        UDim2.fromOffset(14, 70),
        UDim2.new(1, -28, 0, 18),
        9, Palette.Muted, Enum.Font.GothamBold
    )

    SelectedAuraLabel = Text(
        VisualPage,
        "SELECTED: " .. AuraPresets[SelectedAura].Name,
        UDim2.new(1, -225, 0, 70),
        UDim2.fromOffset(210, 18),
        7, Palette.Accent, Enum.Font.GothamBold,
        Enum.TextXAlignment.Right
    )

    local Scroll = New("ScrollingFrame", {
        Position = UDim2.fromOffset(12, 94),
        Size = UDim2.new(1, -24, 1, -101),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Palette.Accent,
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y
    }, VisualPage)

    local Grid = New("UIGridLayout", {
        CellPadding = UDim2.fromOffset(8, 8),
        CellSize = UDim2.new(0.5, -5, 0, 56),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, Scroll)

    table.clear(AuraStyleButtons)
    for index, preset in ipairs(AuraPresets) do
        local Button = New("TextButton", {
            Name = "AuraStyle" .. tostring(index),
            BackgroundColor3 = Palette.Card,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = index
        }, Scroll)
        Round(Button, 8)

        local Edge = Stroke(Button, Palette.Panel2, 0.35, 1)
        Edge.Name = "StyleEdge"

        local Swatch = New("Frame", {
            Name = "Swatch",
            Position = UDim2.fromOffset(9, 16),
            Size = UDim2.fromOffset(23, 23),
            BackgroundColor3 = preset.A,
            BorderSizePixel = 0
        }, Button)
        Round(Swatch, 20)
        Stroke(Swatch, preset.B, 0.12, 1)
        Gradient(Swatch, preset.A, preset.B, 40)

        Text(
            Button, preset.Name,
            UDim2.fromOffset(40, 8),
            UDim2.new(1, -68, 0, 18),
            9, Palette.White, Enum.Font.GothamSemibold
        )

        Text(
            Button, preset.Subtitle,
            UDim2.fromOffset(40, 27),
            UDim2.new(1, -46, 0, 14),
            7, Palette.Muted, Enum.Font.Gotham
        )

        local Mark = Text(
            Button, "OK",
            UDim2.new(1, -26, 0, 8),
            UDim2.fromOffset(20, 14),
            7, Palette.Green, Enum.Font.GothamBold,
            Enum.TextXAlignment.Center
        )
        Mark.Name = "SelectedMark"
        Mark.Visible = index == SelectedAura

        table.insert(AuraStyleButtons, Button)
        Button.Activated:Connect(function()
            SelectAura(index)
            RefreshAuraCard()
        end)
    end

    Grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Scroll.CanvasSize = UDim2.fromOffset(0, Grid.AbsoluteContentSize.Y + 8)
    end)

    RefreshAuraCard()
end

local function ApplyAccent(colorA, colorB)
    Palette.Accent = colorA
    Palette.Accent2 = colorB
    MainStroke.Color = colorA
    BrandIcon.BackgroundColor3 = colorA
    Bubble.BackgroundColor3 = colorA

    local brandGradient = BrandIcon:FindFirstChildOfClass("UIGradient")
    if brandGradient then
        brandGradient.Color = ColorSequence.new(colorA, colorB)
    end

    local bubbleGradient = Bubble:FindFirstChildOfClass("UIGradient")
    if bubbleGradient then
        bubbleGradient.Color = ColorSequence.new(colorA, colorB)
    end

    for _, button in pairs(NavButtons) do
        local indicator = button:FindFirstChild("ActiveIndicator")
        if indicator then
            indicator.BackgroundColor3 = colorA
        end
    end
end

local function BuildSettingsPage()
    SettingsPage = New("Frame", {
        Name = "SettingsPage",
        Position = UDim2.fromOffset(0, 60),
        Size = UDim2.new(1, 0, 1, -60),
        BackgroundTransparency = 1
    }, Content)

    local ThemeCard = MakeCard(
        SettingsPage, "ACCENT COLOR", "Customize the interface color",
        UDim2.fromOffset(13, 8), UDim2.new(1, -26, 0, 82)
    )

    local colors = {
        {Name = "Violet", A = Color3.fromRGB(151,100,255), B = Color3.fromRGB(75,160,255)},
        {Name = "Ice", A = Color3.fromRGB(65,205,255), B = Color3.fromRGB(90,130,255)},
        {Name = "Rose", A = Color3.fromRGB(255,90,175), B = Color3.fromRGB(155,95,255)},
        {Name = "Gold", A = Color3.fromRGB(255,190,75), B = Color3.fromRGB(255,105,75)}
    }

    for index, option in ipairs(colors) do
        local Chip = New("TextButton", {
            Position = UDim2.fromOffset(12 + (index - 1) * 76, 43),
            Size = UDim2.fromOffset(68, 25),
            BackgroundColor3 = option.A,
            Text = option.Name,
            TextColor3 = Palette.White,
            TextSize = 8,
            Font = Enum.Font.GothamBold,
            AutoButtonColor = false
        }, ThemeCard)
        Round(Chip, 7)
        Gradient(Chip, option.A, option.B, 0)
        Chip.Activated:Connect(function()
            ApplyAccent(option.A, option.B)
        end)
    end

    local OpacityCard = MakeCard(
        SettingsPage, "WINDOW OPACITY", "Adjust panel transparency",
        UDim2.fromOffset(13, 99), UDim2.new(1, -26, 0, 79)
    )

    local Opacity = 96
    local OpacityText = Text(
        OpacityCard, "96%",
        UDim2.new(1, -65, 0, 7),
        UDim2.fromOffset(50, 17),
        9, Palette.Accent, Enum.Font.GothamBold,
        Enum.TextXAlignment.Right
    )

    local Slider = New("Frame", {
        Position = UDim2.fromOffset(12, 47),
        Size = UDim2.new(1, -24, 0, 5),
        BackgroundColor3 = Palette.Panel2,
        BorderSizePixel = 0,
        Active = true
    }, OpacityCard)
    Round(Slider, 5)

    local Fill = New("Frame", {
        Size = UDim2.new(0.96, 0, 1, 0),
        BackgroundColor3 = Palette.Accent,
        BorderSizePixel = 0
    }, Slider)
    Round(Fill, 5)

    local Knob = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.96, 0, 0.5, 0),
        Size = UDim2.fromOffset(13, 13),
        BackgroundColor3 = Palette.White,
        BorderSizePixel = 0
    }, Slider)
    Round(Knob, 10)
    Stroke(Knob, Palette.Accent, 0.1, 1)

    local SliderDragging = false
    local function UpdateOpacity(x)
        local width = math.max(1, Slider.AbsoluteSize.X)
        local value = math.clamp((x - Slider.AbsolutePosition.X) / width, 0.65, 1)
        Opacity = math.floor(value * 100 + 0.5)
        value = Opacity / 100
        Fill.Size = UDim2.new(value, 0, 1, 0)
        Knob.Position = UDim2.new(value, 0, 0.5, 0)
        OpacityText.Text = tostring(Opacity) .. "%"
        Main.BackgroundTransparency = 1 - value
    end

    Connect(Slider.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            SliderDragging = true
            UpdateOpacity(input.Position.X)
        end
    end)
    Connect(UserInputService.InputChanged, function(input)
        if SliderDragging and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            UpdateOpacity(input.Position.X)
        end
    end)
    Connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            SliderDragging = false
        end
    end)

    local IconCard = MakeCard(
        SettingsPage, "FLOATING ICON SHAPE", "Change the K icon shape",
        UDim2.fromOffset(13, 190), UDim2.new(1, -26, 0, 82)
    )

    local function SetIconShape(shape)
        if shape == "Circle" then
            Bubble.Rotation = 0
            BubbleCorner.CornerRadius = UDim.new(0, 40)
        elseif shape == "Square" then
            Bubble.Rotation = 0
            BubbleCorner.CornerRadius = UDim.new(0, 8)
        elseif shape == "Diamond" then
            Bubble.Rotation = 45
            BubbleCorner.CornerRadius = UDim.new(0, 8)
        end
    end

    for index, shape in ipairs({"Circle", "Square", "Diamond"}) do
        local Button = New("TextButton", {
            Position = UDim2.fromOffset(12 + (index - 1) * 92, 43),
            Size = UDim2.fromOffset(84, 25),
            BackgroundColor3 = Palette.Panel2,
            Text = shape,
            TextColor3 = Palette.White,
            TextSize = 8,
            Font = Enum.Font.GothamBold,
            AutoButtonColor = false
        }, IconCard)
        Round(Button, 7)
        Button.Activated:Connect(function()
            SetIconShape(shape)
        end)
    end

    local ScaleCard = MakeCard(
        SettingsPage, "INTERFACE SCALE", "Resize the menu",
        UDim2.fromOffset(13, 281), UDim2.new(1, -26, 0, 72)
    )

    local ScaleText = Text(
        ScaleCard, tostring(math.floor(RootScale.Scale * 100)) .. "%",
        UDim2.new(1, -65, 0, 7),
        UDim2.fromOffset(50, 17),
        9, Palette.Accent, Enum.Font.GothamBold,
        Enum.TextXAlignment.Right
    )

    local function ScaleButton(label, x, delta)
        local Button = New("TextButton", {
            Position = UDim2.fromOffset(x, 38),
            Size = UDim2.fromOffset(42, 24),
            BackgroundColor3 = Palette.Panel2,
            Text = label,
            TextColor3 = Palette.White,
            TextSize = 12,
            Font = Enum.Font.GothamBold,
            AutoButtonColor = false
        }, ScaleCard)
        Round(Button, 7)
        Button.Activated:Connect(function()
            RootScale.Scale = math.clamp(RootScale.Scale + delta, 0.48, 1.15)
            ScaleText.Text = tostring(math.floor(RootScale.Scale * 100)) .. "%"
        end)
    end

    ScaleButton("-", 12, -0.05)
    ScaleButton("+", 60, 0.05)

    local Reset = New("TextButton", {
        Position = UDim2.new(1, -96, 0, 38),
        Size = UDim2.fromOffset(84, 24),
        BackgroundColor3 = Color3.fromRGB(47, 37, 69),
        Text = "RESET",
        TextColor3 = Palette.White,
        TextSize = 8,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, ScaleCard)
    Round(Reset, 7)
    Reset.Activated:Connect(function()
        UpdateScale()
        ScaleText.Text = tostring(math.floor(RootScale.Scale * 100)) .. "%"
    end)
end

local function RenderPage(name)
    CurrentPage = name
    PageTitle.Text = string.upper(name)
    PageSubtitle.Text = name == "Visual"
        and "Atmosphere and character effects"
        or "Customize the interface"

    ClearPage()
    if name == "Visual" then
        BuildVisualPage()
    else
        BuildSettingsPage()
    end

    for pageName, button in pairs(NavButtons) do
        local selected = pageName == name
        Animate(button, {
            BackgroundColor3 = selected
                and Color3.fromRGB(47, 37, 69)
                or Palette.Sidebar,
            TextColor3 = selected and Palette.White or Palette.Muted
        }, 0.16)

        local indicator = button:FindFirstChild("ActiveIndicator")
        if indicator then
            Animate(indicator, {
                BackgroundTransparency = selected and 0 or 1
            }, 0.16)
        end
    end
end

for index, page in ipairs(Pages) do
    local Button = New("TextButton", {
        Name = page.Name,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Palette.Sidebar,
        Text = "     " .. page.Code .. "     " .. page.Name,
        TextColor3 = Palette.Muted,
        TextSize = 10,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        LayoutOrder = index
    }, Nav)
    Round(Button, 8)

    local Indicator = New("Frame", {
        Name = "ActiveIndicator",
        Position = UDim2.fromOffset(0, 6),
        Size = UDim2.fromOffset(3, 26),
        BackgroundColor3 = Palette.Accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0
    }, Button)
    Round(Indicator, 4)

    NavButtons[page.Name] = Button
    Button.Activated:Connect(function()
        RenderPage(page.Name)
    end)
end

-- The floating icon exists before Settings callbacks can use it.
Bubble = New("TextButton", {
    Name = "KatsukoFloatingIcon",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.88, 0, 0.56, 0),
    Size = UDim2.fromOffset(52, 52),
    BackgroundColor3 = Palette.Accent,
    Text = "K",
    TextColor3 = Palette.White,
    TextSize = 23,
    Font = Enum.Font.GothamBlack,
    Visible = false,
    AutoButtonColor = false,
    Active = true
}, Screen)
Round(Bubble, 30)
BubbleCorner = Bubble:FindFirstChildOfClass("UICorner")
Gradient(Bubble, Palette.Accent, Palette.Accent2, 35)
Stroke(Bubble, Palette.White, 0.55, 1)

-- Search is limited to the two requested tabs.
Search:GetPropertyChangedSignal("Text"):Connect(function()
    local query = string.lower(Search.Text)
    for name, button in pairs(NavButtons) do
        button.Visible = query == ""
            or string.find(string.lower(name), query, 1, true) ~= nil
    end
end)

-- =========================================================
-- DRAG SUPPORT
-- =========================================================

local WindowDragZone = New("TextButton", {
    Name = "WindowDragZone",
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.fromOffset(225, 59),
    BackgroundTransparency = 1,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 20
}, Header)

local function MakeDraggable(handle, target)
    local dragging = false
    local dragStart = nil
    local startPosition = nil
    local moved = false

    Connect(handle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            moved = false
            dragStart = input.Position
            startPosition = target.Position
        end
    end)

    Connect(UserInputService.InputChanged, function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            if math.abs(delta.X) + math.abs(delta.Y) > 4 then
                moved = true
            end
            target.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    Connect(UserInputService.InputEnded, function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1
        ) then
            dragging = false
        end
    end)
end

MakeDraggable(WindowDragZone, Main)

local function HideWindow()
    Animate(MainScale, {Scale = 0.78}, 0.18)
    Animate(Main, {BackgroundTransparency = 1}, 0.18)
    task.wait(0.19)
    Main.Visible = false
    Main.BackgroundTransparency = 0.035
    Bubble.Visible = true
    Bubble.Size = UDim2.fromOffset(5, 5)
    Animate(Bubble, {Size = UDim2.fromOffset(52, 52)}, 0.25, Enum.EasingStyle.Back)
end

local function ShowWindow()
    Bubble.Visible = false
    Main.Visible = true
    MainScale.Scale = 0.78
    Animate(MainScale, {Scale = 1}, 0.25, Enum.EasingStyle.Back)
end

Minimize.Activated:Connect(HideWindow)
Close.Activated:Connect(HideWindow)

-- Tap the floating icon to restore; drag it to move it.
local BubbleDragging = false
local BubbleMoved = false
local BubbleStart = nil
local BubbleOrigin = nil

Connect(Bubble.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        BubbleDragging = true
        BubbleMoved = false
        BubbleStart = input.Position
        BubbleOrigin = Bubble.Position
    end
end)

Connect(UserInputService.InputChanged, function(input)
    if not BubbleDragging then return end
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - BubbleStart
        if math.abs(delta.X) + math.abs(delta.Y) > 6 then
            BubbleMoved = true
        end
        Bubble.Position = UDim2.new(
            BubbleOrigin.X.Scale,
            BubbleOrigin.X.Offset + delta.X,
            BubbleOrigin.Y.Scale,
            BubbleOrigin.Y.Offset + delta.Y
        )
    end
end)

Connect(UserInputService.InputEnded, function(input)
    if BubbleDragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1
    ) then
        BubbleDragging = false
        if not BubbleMoved then
            ShowWindow()
        end
        BubbleStart = nil
        BubbleOrigin = nil
    end
end)

-- =========================================================
-- STARTUP AND CLEANUP
-- =========================================================

RenderPage("Visual")

task.spawn(function()
    Animate(IntroRing, {Rotation = 180}, 1.4, Enum.EasingStyle.Quart)
    Animate(IntroLogo, {Rotation = 180}, 1.5, Enum.EasingStyle.Quart)
    Animate(IntroGlow, {Size = UDim2.fromOffset(285, 285)}, 1.2, Enum.EasingStyle.Sine)
    Animate(IntroTitle, {TextTransparency = 0}, 0.55)
    Animate(IntroCaption, {TextTransparency = 0}, 0.72)
    Animate(LoadingText, {TextTransparency = 0}, 0.82)
    Animate(Progress, {Size = UDim2.fromScale(1, 1)}, 1.55)
    task.wait(1.95)

    Main.Visible = true
    Animate(MainScale, {Scale = 1}, 0.32, Enum.EasingStyle.Back)
    Animate(Intro, {BackgroundTransparency = 1}, 0.35)

    for _, item in ipairs(Intro:GetDescendants()) do
        if item:IsA("TextLabel") then
            Animate(item, {TextTransparency = 1}, 0.2)
        elseif item:IsA("Frame") then
            Animate(item, {BackgroundTransparency = 1}, 0.2)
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
    ClearAura()

    for _, connection in ipairs(Connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(Connections)

    if Screen and Screen.Parent then
        Screen:Destroy()
    end

    if ENV.__KATSUKO_VISUAL_CLEANUP == Cleanup then
        ENV.__KATSUKO_VISUAL_CLEANUP = nil
    end
end

ENV.__KATSUKO_VISUAL_CLEANUP = Cleanup
print("[KATSUKO] VISUAL TEST BUILD 0.5 loaded")
