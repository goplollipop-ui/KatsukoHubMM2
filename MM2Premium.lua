-- ================= CHUNK 1: CORE + AUTH + CONFIG =================
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local LP = Players.LocalPlayer
local ParentGui = (gethui and gethui()) or LP:WaitForChild("PlayerGui")

-- ========== [ НАСТРОЙКА АВТОРИЗАЦИИ ] ==========
-- Меняй ключ и время действия здесь:
local AUTH_CONFIG = {
    KEY = "MM2-PREMIUM-2026",      -- <-- ТВОЙ КЛЮЧ (меняй тут)
    HOURS_PER_DAY = 5,              -- <-- ЧАСОВ В ДЕНЬ
    HWID_LOCK = true,               -- привязка к устройству
    CHECK_INTERVAL = 60,            -- проверка каждые 60 сек
}

-- Хранилище (локальное)
local AUTH_FILE = "mm2_auth_v1.json"
local function LoadAuth()
    local ok, data = pcall(function()
        if isfile and isfile(AUTH_FILE) then
            return HttpService:JSONDecode(readfile(AUTH_FILE))
        end
        return nil
    end)
    return ok and data or nil
end

local function SaveAuth(data)
    pcall(function()
        if writefile then
            writefile(AUTH_FILE, HttpService:JSONEncode(data))
        end
    end)
end

-- Проверка ключа
local function ValidateKey(inputKey)
    if inputKey ~= AUTH_CONFIG.KEY then
        return false, "Неверный ключ"
    end

    local data = LoadAuth()
    local now = os.time()
    local today = os.date("%Y-%m-%d")

    -- Если новый день — сбрасываем счетчик
    if not data or data.lastDate ~= today then
        data = {lastDate = today, usedSeconds = 0, hwid = nil}
    end

    -- HWID проверка
    local myHwid = (gethwid and gethwid()) or "unknown"
    if AUTH_CONFIG.HWID_LOCK and data.hwid and data.hwid ~= myHwid then
        return false, "Ключ привязан к другому устройству"
    end
    if AUTH_CONFIG.HWID_LOCK and not data.hwid then
        data.hwid = myHwid
    end

    -- Проверка лимита часов
    local limit = AUTH_CONFIG.HOURS_PER_DAY * 3600
    if data.usedSeconds >= limit then
        return false, "Лимит на сегодня исчерпан (" .. AUTH_CONFIG.HOURS_PER_DAY .. " ч)"
    end

    SaveAuth(data)
    return true, "OK"
end

-- Тик времени использования
local function TickUsage()
    local data = LoadAuth()
    if not data then return end
    local today = os.date("%Y-%m-%d")
    if data.lastDate ~= today then
        data = {lastDate = today, usedSeconds = 0, hwid = data.hwid}
    end
    data.usedSeconds = (data.usedSeconds or 0) + 1
    SaveAuth(data)
end
-- ================= CHUNK 2: GUI BASE =================
local Hub = {
    Alive = true,
    Theme = {
        Bg = Color3.fromRGB(10, 15, 30),
        Bg2 = Color3.fromRGB(20, 35, 70),
        Accent = Color3.fromRGB(255, 200, 50),
        Accent2 = Color3.fromRGB(55, 160, 255),
        Text = Color3.fromRGB(240, 248, 255),
        Sub = Color3.fromRGB(160, 200, 240),
        Panel = Color3.fromRGB(0, 0, 0),
        PanelTrans = 0.55,
        Stroke = Color3.fromRGB(255, 210, 80),
    }
}

local function New(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    for _, c in ipairs(children or {}) do c.Parent = o end
    return o
end

local ScreenGui = New("ScreenGui", {
    Name = "MM2_Hub",
    Parent = ParentGui,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true
})
Hub.ScreenGui = ScreenGui

-- Кружок
local Orb = New("TextButton", {
    Parent = ScreenGui, Size = UDim2.new(0, 52, 0, 52), Position = UDim2.new(0, 70, 0, 120),
    BackgroundColor3 = Hub.Theme.Bg2, Text = "⚡", TextScaled = true, Font = Enum.Font.GothamBlack,
    TextColor3 = Hub.Theme.Accent, AutoButtonColor = false, Visible = false, ZIndex = 50
})
New("UICorner", {CornerRadius = UDim.new(1, 0), Parent = Orb})
New("UIStroke", {Thickness = 2.5, Color = Hub.Theme.Stroke, Parent = Orb})

-- Окно
local Window = New("Frame", {
    Name = "Window", Parent = ScreenGui, Size = UDim2.new(0, 450, 0, 320),
    Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Hub.Theme.Bg, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 10
})
New("UICorner", {CornerRadius = UDim.new(0, 16), Parent = Window})
New("UIGradient", {Name = "BgGrad", Rotation = 135, Color = ColorSequence.new(Hub.Theme.Bg, Hub.Theme.Bg2), Parent = Window})
New("UIStroke", {Name = "MainStroke", Thickness = 2, Color = Hub.Theme.Stroke, Transparency = 0.15, Parent = Window})

-- Верхняя панель
local TopBar = New("Frame", {Parent = Window, Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, ZIndex = 12})
New("TextLabel", {
    Parent = TopBar, Size = UDim2.new(0, 220, 1, 0), Position = UDim2.new(0, 14, 0, 0),
    BackgroundTransparency = 1, Text = "⚡ MM2 HUB", Font = Enum.Font.GothamBlack,
    TextSize = 14, TextColor3 = Hub.Theme.Accent, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13
})

local MinBtn = New("TextButton", {
    Parent = TopBar, Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -38, 0.5, -14),
    BackgroundColor3 = Color3.fromRGB(255, 70, 90), Text = "—", Font = Enum.Font.GothamBold,
    TextSize = 16, TextColor3 = Color3.fromRGB(255, 255, 255), ZIndex = 14
})
New("UICorner", {CornerRadius = UDim.new(0, 8), Parent = MinBtn})

-- Вкладки
local TabBar = New("Frame", {
    Parent = Window, Size = UDim2.new(1, -20, 0, 34), Position = UDim2.new(0, 10, 0, 44),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.55, ZIndex = 12
})
New("UICorner", {CornerRadius = UDim.new(0, 10), Parent = TabBar})
New("UIListLayout", {
    Parent = TabBar, FillDirection = Enum.FillDirection.Horizontal,
    HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder
})

local Pages = New("Frame", {Parent = Window, Size = UDim2.new(1, -20, 1, -86), Position = UDim2.new(0, 10, 0, 82), BackgroundTransparency = 1, ZIndex = 11})

-- Страницы
local function MakePage(name)
    local p = New("ScrollingFrame", {
        Name = name, Parent = Pages, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 11
    })
    New("UIListLayout", {Parent = p, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})
    New("UIPadding", {Parent = p, PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 4)})
    return p
end

-- Сворачивание
local function SetMinimized(min)
    if min then
        Window.Visible = false
        Orb.Visible = true
        Orb.Size = UDim2.new(0, 16, 0, 16)
        TweenService:Create(Orb, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 52, 0, 52)}):Play()
    else
        Orb.Visible = false
        Window.Visible = true
        Window.Size = UDim2.new(0, 90, 0, 60)
        TweenService:Create(Window, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 450, 0, 320)}):Play()
    end
end
MinBtn.MouseButton1Click:Connect(function() SetMinimized(true) end)
Orb.MouseButton1Click:Connect(function() SetMinimized(false) end)

-- Перетаскивание
local function MakeDraggable(frame, dragArea)
    local dragging, dragStart, startPos = false, nil, nil
    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end
MakeDraggable(Window, TopBar)
MakeDraggable(Orb, Orb)
-- ================= CHUNK 3: UI COMPONENTS =================
local function NextOrder(parent)
    local m = 0
    for _, c in ipairs(parent:GetChildren()) do
        if c:IsA("GuiObject") and c.LayoutOrder > m then m = c.LayoutOrder end
    end
    return m + 1
end

local function MakeSection(parent, title)
    local f = New("Frame", {Parent = parent, Size = UDim2.new(1, -6, 0, 24), BackgroundTransparency = 1, LayoutOrder = NextOrder(parent)})
    New("TextLabel", {
        Parent = f, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = "✦ " .. title, Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = Hub.Theme.Accent, TextXAlignment = Enum.TextXAlignment.Left
    })
    return f
end

local function MakeButton(parent, text, callback)
    local b = New("TextButton", {
        Parent = parent, Size = UDim2.new(1, -6, 0, 34), BackgroundColor3 = Color3.fromRGB(30, 65, 130),
        Text = text, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromRGB(255, 255, 255),
        AutoButtonColor = false, LayoutOrder = NextOrder(parent)
    })
    New("UICorner", {CornerRadius = UDim.new(0, 8), Parent = b})
    New("UIStroke", {Thickness = 1, Color = Hub.Theme.Stroke, Transparency = 0.35, Parent = b})
    b.MouseButton1Click:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.07), {Size = UDim2.new(0.97, -6, 0, 31)}):Play()
        task.delay(0.09, function()
            TweenService:Create(b, TweenInfo.new(0.14), {Size = UDim2.new(1, -6, 0, 34)}):Play()
        end)
        if callback then pcall(callback) end
    end)
    return b
end

local function MakeToggle(parent, text, default, callback)
    local row = New("Frame", {
        Parent = parent, Size = UDim2.new(1, -6, 0, 32), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.55, LayoutOrder = NextOrder(parent)
    })
    New("UICorner", {CornerRadius = UDim.new(0, 8), Parent = row})
    New("UIStroke", {Thickness = 1, Color = Hub.Theme.Stroke, Transparency = 0.75, Parent = row})
    New("TextLabel", {
        Parent = row, Size = UDim2.new(1, -58, 1, 0), Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamMedium, TextSize = 12,
        TextColor3 = Hub.Theme.Text, TextXAlignment = Enum.TextXAlignment.Left
    })
    local sw = New("Frame", {Parent = row, Size = UDim2.new(0, 40, 0, 20), Position = UDim2.new(1, -48, 0.5, -10), BackgroundColor3 = Color3.fromRGB(50, 60, 80)})
    New("UICorner", {CornerRadius = UDim.new(1, 0), Parent = sw})
    local knob = New("Frame", {Parent = sw, Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0, 2, 0.5, -8), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
    New("UICorner", {CornerRadius = UDim.new(1, 0), Parent = knob})

    local state = default or false
    local function update()
        TweenService:Create(sw, TweenInfo.new(0.15), {BackgroundColor3 = state and Hub.Theme.Accent2 or Color3.fromRGB(50, 60, 80)}):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)}):Play()
    end
    local btn = New("TextButton", {Parent = row, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = ""})
    btn.MouseButton1Click:Connect(function()
        state = not state
        update()
        if callback then pcall(callback, state) end
    end)
    update()
    return row
end

local function MakeSlider(parent, text, min, max, default, callback)
    local row = New("Frame", {
        Parent = parent, Size = UDim2.new(1, -6, 0, 44), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.55, LayoutOrder = NextOrder(parent)
    })
    New("UICorner", {CornerRadius = UDim.new(0, 8), Parent = row})
    New("UIStroke", {Thickness = 1, Color = Color3.fromRGB(80, 170, 255), Transparency = 0.75, Parent = row})
    local lbl = New("TextLabel", {
        Parent = row, Size = UDim2.new(1, -20, 0, 18), Position = UDim2.new(0, 10, 0, 3),
        BackgroundTransparency = 1, Text = text .. ": " .. tostring(default), Font = Enum.Font.GothamMedium,
        TextSize = 12, TextColor3 = Hub.Theme.Text, TextXAlignment = Enum.TextXAlignment.Left
    })
    local bar = New("Frame", {Parent = row, Size = UDim2.new(1, -20, 0, 8), Position = UDim2.new(0, 10, 0, 26), BackgroundColor3 = Color3.fromRGB(35, 45, 65), BorderSizePixel = 0})
    New("UICorner", {CornerRadius = UDim.new(1, 0), Parent = bar})
    local fill = New("Frame", {Parent = bar, Size = UDim2.new((default - min) / (max - min), 0, 1, 0), BackgroundColor3 = Hub.Theme.Accent, BorderSizePixel = 0})
    New("UICorner", {CornerRadius = UDim.new(1, 0), Parent = fill})
    New("UIGradient", {Parent = fill, Color = ColorSequence.new(Hub.Theme.Accent2, Hub.Theme.Accent)})

    local val = default
    local function setVal(v, silent)
        v = math.clamp(math.floor(v + 0.5), min, max)
        val = v
        fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
        lbl.Text = text .. ": " .. tostring(v)
        if not silent and callback then pcall(callback, v) end
    end
    local dragging = false
    local function fromX(x)
        local pos = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        setVal(min + (max - min) * pos)
    end
    bar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true; fromX(inp.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            fromX(inp.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    return {Set = setVal, Get = function() return val end}
end-- ================= CHUNK 4: ESP + COMBAT =================
local function GetChar() return LP.Character end
local function GetHum() local c = LP.Character; return c and c:FindFirstChildOfClass("Humanoid") end
local function GetHRP() local c = LP.Character; return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")) end

-- ========== ESP ==========
local ESP = {
    Enabled = false,
    ShowRole = true,
    ShowName = true,
    ShowDistance = true,
    ShowHealth = false,
    TracerEnabled = false,
    Colors = {
        Murderer = Color3.fromRGB(255, 50, 50),
        Sheriff = Color3.fromRGB(50, 150, 255),
        Innocent = Color3.fromRGB(50, 255, 100),
    },
    HighlightTrans = 0.5,
    OutlineThickness = 2,
}

local ESP_CACHE = {}

local function GetRole(player)
    local char = player.Character
    if not char then return "Innocent" end
    local backpack = player:FindFirstChild("Backpack")
    local hasKnife = (backpack and backpack:FindFirstChild("Knife")) or char:FindFirstChild("Knife")
    local hasGun = (backpack and backpack:FindFirstChild("Gun")) or char:FindFirstChild("Gun")
    if hasKnife then return "Murderer" end
    if hasGun then return "Sheriff" end
    return "Innocent"
end

local function CreateESP(player)
    if player == LP then return end
    if ESP_CACHE[player] then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local role = GetRole(player)
    local color = ESP.Colors[role] or ESP.Colors.Innocent

    local hl = New("Highlight", {
        Parent = char, Name = "ESP_HL",
        FillColor = color, OutlineColor = color,
        FillTransparency = ESP.HighlightTrans, OutlineSize = ESP.OutlineThickness,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    })

    local billboard = New("BillboardGui", {
        Parent = hrp, Name = "ESP_BB",
        Size = UDim2.new(0, 160, 0, 60), StudsOffset = Vector3.new(0, 3, 0),
        AlwaysOnTop = true, MaxDistance = 500
    })
    local nameLabel = New("TextLabel", {
        Parent = billboard, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1, Text = player.Name, Font = Enum.Font.GothamBold,
        TextSize = 14, TextColor3 = color, TextStrokeTransparency = 0.5
    })
    local roleLabel = New("TextLabel", {
        Parent = billboard, Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 0, 18),
        BackgroundTransparency = 1, Text = role, Font = Enum.Font.GothamMedium,
        TextSize = 12, TextColor3 = color, TextStrokeTransparency = 0.5
    })
    local distLabel = New("TextLabel", {
        Parent = billboard, Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 0, 34),
        BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamMedium,
        TextSize = 11, TextColor3 = Color3.fromRGB(255, 255, 255), TextStrokeTransparency = 0.5
    })

    ESP_CACHE[player] = {HL = hl, BB = billboard, NameLabel = nameLabel, RoleLabel = roleLabel, DistLabel = distLabel}
end

local function RemoveESP(player)
    local data = ESP_CACHE[player]
    if data then
        pcall(function() if data.HL then data.HL:Destroy() end end)
        pcall(function() if data.BB then data.BB:Destroy() end end)
        ESP_CACHE[player] = nil
    end
end

local function UpdateESP()
    if not ESP.Enabled then
        for plr in pairs(ESP_CACHE) do RemoveESP(plr) end
        return
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            if not ESP_CACHE[plr] then
                CreateESP(plr)
            else
                local data = ESP_CACHE[plr]
                local role = GetRole(plr)
                local color = ESP.Colors[role] or ESP.Colors.Innocent
                data.NameLabel.Visible = ESP.ShowName
                data.RoleLabel.Visible = ESP.ShowRole
                data.DistLabel.Visible = ESP.ShowDistance
                data.RoleLabel.Text = role
                if data.HL then data.HL.FillColor = color; data.HL.OutlineColor = color end
                if ESP.ShowDistance and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                    local d = (LP.Character.HumanoidRootPart.Position - plr.Character.HumanoidRootPart.Position).Magnitude
                    data.DistLabel.Text = math.floor(d) .. " studs"
                end
            end
        end
    end
end

Players.PlayerRemoving:Connect(function(plr) RemoveESP(plr) end)

-- ========== COMBAT (Silent Aim / Aimbot) ==========
local Combat = {
    SilentAim = false,
    Aimbot = false,
    AutoAttack = false,
    FOV = 120,
    Smoothness = 0.25,
    TargetPart = "Head",
    Priority = "Crosshair",
    CheckVisible = true,
}

local function GetClosestTarget()
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local myPos = cam.CFrame.Position
    local mousePos = UserInputService:GetMouseLocation()
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)

    local best, bestScore = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local role = GetRole(plr)
            if role == "Murderer" or role == "Sheriff" then
                local targetPart = plr.Character:FindFirstChild(Combat.TargetPart) or plr.Character:FindFirstChild("HumanoidRootPart")
                if targetPart then
                    local screenPos, onScreen = cam:WorldToViewportPoint(targetPart.Position)
                    if onScreen then
                        local distFromCenter = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        if Combat.Priority == "Crosshair" then
                            bestScore = distFromCenter
                        else
                            bestScore = (targetPart.Position - myPos).Magnitude
                        end
                        if distFromCenter <= Combat.FOV then
                            if Combat.CheckVisible then
                                local ray = Ray.new(myPos, (targetPart.Position - myPos).Unit * 500)
                                local part = Workspace:FindPartOnRay(ray, LP.Character)
                                if part and part:IsDescendantOf(plr.Character) then
                                    if bestScore < bestScore then best = {Player = plr, Part = targetPart} end
                                end
                            else
                                if bestScore < bestScore then best = {Player = plr, Part = targetPart} end
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

local function UpdateCombat()
    if not (Combat.SilentAim or Combat.Aimbot) then return end
    local target = GetClosestTarget()
    if not target then return end

    if Combat.Aimbot then
        local cam = Workspace.CurrentCamera
        if cam then
            local current = cam.CFrame
            local desired = CFrame.new(current.Position, target.Part.Position)
            cam.CFrame = current:Lerp(desired, Combat.Smoothness)
        end
    end

    if Combat.SilentAim then
        -- Silent Aim: перенаправляем выстрел/удар
        local tool = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
        if tool then
            local handle = tool:FindFirstChild("Handle")
            if handle then
                pcall(function()
                    tool:SetAttribute("SilentTarget", target.Part)
                end)
            end
        end
    end
end

-- ========== TELEPORT ==========
local function TeleportToPlayer(targetPlayer)
    if not targetPlayer or not targetPlayer.Character then return end
    local myHRP = GetHRP()
    local targetHRP = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if myHRP and targetHRP then
        myHRP.CFrame = targetHRP.CFrame + Vector3.new(0, 3, 0)
    end
end
-- ================= CHUNK 5: VISUALS + SETTINGS + RUN =================
-- ========== СВЕТ ==========
local origLighting = {
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime
}

local function ApplyLightPreset(name)
    if name == "Default" then
        Lighting.Ambient = origLighting.Ambient
        Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
        Lighting.Brightness = origLighting.Brightness
        Lighting.ClockTime = origLighting.ClockTime
    elseif name == "Neon" then
        Lighting.Ambient = Color3.fromRGB(20, 25, 60)
        Lighting.OutdoorAmbient = Color3.fromRGB(35, 45, 110)
        Lighting.Brightness = 1.2
    elseif name == "Dark" then
        Lighting.Ambient = Color3.fromRGB(5, 5, 10)
        Lighting.OutdoorAmbient = Color3.fromRGB(15, 15, 30)
        Lighting.Brightness = 0.2
    elseif name == "Sunset" then
        Lighting.Ambient = Color3.fromRGB(120, 70, 60)
        Lighting.OutdoorAmbient = Color3.fromRGB(180, 100, 70)
        Lighting.Brightness = 1.4
        Lighting.ClockTime = 17.4
    elseif name == "Bright" then
        Lighting.Ambient = Color3.fromRGB(190, 195, 210)
        Lighting.OutdoorAmbient = Color3.fromRGB(220, 225, 235)
        Lighting.Brightness = 3
    end
end

-- ========== ЧАСТИЦЫ (7 вариантов) ==========
local ParticleVariants = {
    {Name = "Искры", Texture = "rbxassetid://243660364", Rate = 30, Speed = NumberRange.new(5, 12), Size = NumberSequence.new(0.2)},
    {Name = "Дым", Texture = "rbxassetid://243660364", Rate = 15, Speed = NumberRange.new(1, 3), Size = NumberSequence.new(0.5)},
    {Name = "Звёзды", Texture = "rbxassetid://243660364", Rate = 20, Speed = NumberRange.new(2, 6), Size = NumberSequence.new(0.3)},
    {Name = "Огонь", Texture = "rbxassetid://243660364", Rate = 40, Speed = NumberRange.new(3, 8), Size = NumberSequence.new(0.4)},
    {Name = "Молнии", Texture = "rbxassetid://243660364", Rate = 25, Speed = NumberRange.new(8, 15), Size = NumberSequence.new(0.15)},
    {Name = "Лепестки", Texture = "rbxassetid://243660364", Rate = 18, Speed = NumberRange.new(2, 5), Size = NumberSequence.new(0.35)},
    {Name = "Пузыри", Texture = "rbxassetid://243660364", Rate = 12, Speed = NumberRange.new(1, 4), Size = NumberSequence.new(0.6)},
}

local currentParticle = nil
local function SetParticle(index, color)
    if currentParticle then currentParticle:Destroy() end
    local variant = ParticleVariants[index]
    if not variant then return end
    local hrp = GetHRP()
    if not hrp then return end
    local att = New("Attachment", {Parent = hrp, Name = "ParticleAtt"})
    currentParticle = New("ParticleEmitter", {
        Parent = att, Name = "ParticleEmitter",
        Texture = variant.Texture, Rate = variant.Rate,
        Speed = variant.Speed, Size = variant.Size,
        Color = ColorSequence.new(color or Color3.fromRGB(255, 200, 50)),
        LightEmission = 1, Lifetime = NumberRange.new(0.5, 1.5),
        SpreadAngle = Vector2.new(180, 180)
    })
end

-- ========== АУРЫ (3-4 штуки) ==========
local AuraPresets = {
    {Name = "Плазма", Color1 = Color3.fromRGB(255, 50, 200), Color2 = Color3.fromRGB(0, 245, 255)},
    {Name = "Огненная", Color1 = Color3.fromRGB(255, 90, 0), Color2 = Color3.fromRGB(255, 200, 0)},
    {Name = "Ледяная", Color1 = Color3.fromRGB(170, 235, 255), Color2 = Color3.fromRGB(90, 160, 255)},
    {Name = "Теневая", Color1 = Color3.fromRGB(80, 0, 120), Color2 = Color3.fromRGB(20, 0, 40)},
}

local currentAura = nil
local function SetAura(index, color1, color2)
    if currentAura then currentAura:Destroy() end
    local preset = AuraPresets[index]
    if not preset then return end
    local char = GetChar()
    if not char then return end
    local hrp = GetHRP()
    if not hrp then return end

    currentAura = New("Folder", {Parent = char, Name = "AuraFolder"})
    New("Highlight", {
        Parent = currentAura, FillColor = color2 or preset.Color2,
        OutlineColor = color1 or preset.Color1,
        FillTransparency = 0.7, OutlineSize = 2, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    })
    New("PointLight", {
        Parent = hrp, Color = color1 or preset.Color1,
        Range = 18, Brightness = 4, Shadows = false
    })
    local att = New("Attachment", {Parent = hrp, Name = "AuraAtt"})
    New("ParticleEmitter", {
        Parent = att, Texture = "rbxassetid://243660364",
        Rate = 40, Speed = NumberRange.new(3, 9),
        Size = NumberSequence.new(0.4),
        Color = ColorSequence.new(color1 or preset.Color1),
        LightEmission = 1, Lifetime = NumberRange.new(0.5, 1.1),
        SpreadAngle = Vector2.new(180, 180)
    })
end

-- ========== ВКЛАДКИ ==========
local MainPage = MakePage("Main")
local ESPPage = MakePage("ESP")
local CombatPage = MakePage("Combat")
local VisualPage = MakePage("Visuals")
local SettingsPage = MakePage("Settings")

local TabMap = {Main = MainPage, ESP = ESPPage, Combat = CombatPage, Visuals = VisualPage, Settings = SettingsPage}
local TabBtns = {}
local function SelectTab(name)
    for n, page in pairs(TabMap) do page.Visible = (n == name) end
    for n, btn in pairs(TabBtns) do
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = (n == name) and Hub.Theme.Accent or Color3.fromRGB(25, 35, 55),
            TextColor3 = (n == name) and Color3.fromRGB(15, 20, 35) or Color3.fromRGB(220, 235, 255)
        }):Play()
    end
end

for idx, name in ipairs({"Main", "ESP", "Combat", "Visuals", "Settings"}) do
    local b = New("TextButton", {
        Parent = TabBar, Size = UDim2.new(0, 80, 0, 26), BackgroundColor3 = Color3.fromRGB(25, 35, 55),
        Text = name, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromRGB(220, 235, 255),
        AutoButtonColor = false, ZIndex = 13, LayoutOrder = idx
    })
    New("UICorner", {CornerRadius = UDim.new(0, 7), Parent = b})
    b.MouseButton1Click:Connect(function() SelectTab(name) end)
    TabBtns[name] = b
end

-- ========== НАПОЛНЕНИЕ ВКЛАДОК ==========
-- Main
MakeSection(MainPage, "Утилиты")
MakeToggle(MainPage, "Anti-AFK", true, function(v) Hub.AntiAfk = v end)
MakeButton(MainPage, "Teleport к Murderer", function()
    for _, plr in ipairs(Players:GetPlayers()) do
        if GetRole(plr) == "Murderer" then TeleportToPlayer(plr) break end
    end
end)
MakeButton(MainPage, "Teleport к Sheriff", function()
    for _, plr in ipairs(Players:GetPlayers()) do
        if GetRole(plr) == "Sheriff" then TeleportToPlayer(plr) break end
    end
end)
MakeButton(MainPage, "Teleport к случайному игроку", function()
    local plrs = Players:GetPlayers()
    local target = plrs[math.random(1, #plrs)]
    if target and target ~= LP then TeleportToPlayer(target) end
end)

-- ESP
MakeSection(ESPPage, "Основные настройки ESP")
MakeToggle(ESPPage, "Включить ESP", false, function(v) ESP.Enabled = v end)
MakeToggle(ESPPage, "Показывать ник", true, function(v) ESP.ShowName = v end)
MakeToggle(ESPPage, "Показывать роль", true, function(v) ESP.ShowRole = v end)
MakeToggle(ESPPage, "Показывать дистанцию", true, function(v) ESP.ShowDistance = v end)
MakeSlider(ESPPage, "Прозрачность Highlight", 0, 100, 50, function(v) ESP.HighlightTrans = v / 100 end)
MakeSlider(ESPPage, "Толщина обводки", 1, 5, 2, function(v) ESP.OutlineThickness = v end)

-- Combat
MakeSection(CombatPage, "Silent Aim / Aimbot")
MakeToggle(CombatPage, "Silent Aim", false, function(v) Combat.SilentAim = v end)
MakeToggle(CombatPage, "Aimbot", false, function(v) Combat.Aimbot = v end)
MakeToggle(CombatPage, "AutoAttack", false, function(v) Combat.AutoAttack = v end)
MakeSlider(CombatPage, "FOV", 30, 300, 120, function(v) Combat.FOV = v end)
MakeSlider(CombatPage, "Smoothness (плавность)", 1, 100, 25, function(v) Combat.Smoothness = v / 100 end)

-- Visuals
MakeSection(VisualPage, "Свет")
MakeButton(VisualPage, "Свет: Default", function() ApplyLightPreset("Default") end)
MakeButton(VisualPage, "Свет: Neon", function() ApplyLightPreset("Neon") end)
MakeButton(VisualPage, "Свет: Dark", function() ApplyLightPreset("Dark") end)
MakeButton(VisualPage, "Свет: Sunset", function() ApplyLightPreset("Sunset") end)
MakeButton(VisualPage, "Свет: Bright", function() ApplyLightPreset("Bright") end)

MakeSection(VisualPage, "Частицы (7 вариантов)")
for i, v in ipairs(ParticleVariants) do
    MakeButton(VisualPage, "Частицы: " .. v.Name, function() SetParticle(i) end)
end

MakeSection(VisualPage, "Ауры (3-4 варианта)")
for i, a in ipairs(AuraPresets) do
    MakeButton(VisualPage, "Аура: " .. a.Name, function() SetAura(i) end)
end

-- Settings
MakeSection(SettingsPage, "Настройки GUI")
MakeSlider(SettingsPage, "Масштаб окна (%)", 70, 130, 100, function(v)
    Window.Size = UDim2.new(0, 450 * v / 100, 0, 320 * v / 100)
end)
MakeSlider(SettingsPage, "Прозрачность фона (%)", 0, 50, 0, function(v)
    Window.BackgroundTransparency = v / 100
end)
MakeButton(SettingsPage, "Центрировать окно", function()
    Window.Position = UDim2.new(0.5, 0, 0.5, 0)
end)

SelectTab("Main")

-- ========== ГЛАВНЫЙ ЦИКЛ ==========
task.spawn(function()
    local afkTimer, espAcc = 0, 0
    while Hub.Alive and ScreenGui.Parent do
        local dt = task.wait(0.03)
        if not Hub.Alive then break end

        -- ESP
        espAcc += dt
        if espAcc >= 0.15 then
            espAcc = 0
            pcall(UpdateESP)
        end

        -- Combat
        pcall(UpdateCombat)

        -- Anti-AFK
        if Hub.AntiAfk then
            afkTimer += dt
            if afkTimer >= 20 then
                afkTimer = 0
                pcall(function()
                    local vu = game:GetService("VirtualUser")
                    vu:CaptureController()
                    vu:ClickButton1(Vector2.new(0, 0))
                end)
            end
        end
    end
end)

-- ========== ЗАВЕРШЕНИЕ АВТОРИЗАЦИИ ==========
-- Проверка ключа (пример: ключ уже введен)
local ok, msg = ValidateKey(AUTH_CONFIG.KEY)
if not ok then
    Hub.Alive = false
    ScreenGui:Destroy()
    warn("Авторизация не пройдена: " .. msg)
    return
end

-- Тик использования (каждую секунду)
task.spawn(function()
    while Hub.Alive do
        task.wait(1)
        TickUsage()
    end
end)

print("MM2 HUB загружен! Ключ активен.")
