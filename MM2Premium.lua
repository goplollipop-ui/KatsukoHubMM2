-- NELY x KATSUKO MM2 HUB v3.1 (Clean & Checked)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

local function GetGuiParent()
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then
        local can = pcall(function()
            local f = Instance.new("Folder")
            f.Parent = cg
            f:Destroy()
        end)
        if can then return cg end
    end
    return LP:WaitForChild("PlayerGui")
end

local parentGui = GetGuiParent()
for _, p in ipairs({parentGui, LP:FindFirstChild("PlayerGui")}) do
    if p then
        for _, v in ipairs(p:GetChildren()) do
            if v.Name == "NelyKatsukoUI" then pcall(function() v:Destroy() end) end
        end
    end
end

H = {}
H.CF = "NelyKatsuko_v31.json"
H.Authed = false
H.SelfTP = false
H.SessionStart = tick()
H.Cfg = {
    Theme = "Crimson Dark",
    ESP = true, ESP_Name = true, ESP_Role = true, ESP_Dist = true, ESP_HP = true, ESP_HPBar = true,
    ESP_Highlight = true, ESP_Tracer = true, ESP_IgnoreFriends = false,
    Aimbot = false, AimSmooth = 0.25, AimFOV = 150, AimPart = "Head", AimMurdererOnly = false, AimCircle = true,
    SilentAim = false, SilentAutoShoot = false,
    Aura = false, AuraStyle = "Speed Gold-Green", AuraRainbow = false, AuraSize = 1.0, AuraSpeed = 1.2, AuraTrans = 0.2,
    WorldParticles = "Off", ParticleRate = 45, ParticleSize = 1.0, ParticleRainbow = false,
    Fullbright = false, Brightness = 2, FogEnd = 100000, Bloom = true,
    Waypoints = {}
}
H.AuthKey = nil
H.KeyExpire = 0

H.Save = function()
    pcall(function()
        if type(writefile) == "function" then
            writefile(H.CF, HttpService:JSONEncode({Cfg = H.Cfg, Key = H.AuthKey, Expire = H.KeyExpire}))
        end
    end)
end

H.Load = function()
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(H.CF) then
            local d = HttpService:JSONDecode(readfile(H.CF))
            if type(d) == "table" then
                if type(d.Cfg) == "table" then
                    for k, v in pairs(d.Cfg) do
                        if H.Cfg[k] ~= nil and type(v) == type(H.Cfg[k]) then H.Cfg[k] = v end
                    end
                end
                H.AuthKey = d.Key
                H.KeyExpire = d.Expire or 0
            end
        end
    end)
end
H.Load()

H.GenKey = function()
    local chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    local function blk()
        local s = ""
        for i = 1, 4 do
            local k = math.random(1, #chars)
            s = s .. chars:sub(k, k)
        end
        return s
    end
    return "KS-" .. blk() .. "-" .. blk()
end

if not H.AuthKey or H.KeyExpire < tick() then
    H.AuthKey = H.GenKey()
    H.KeyExpire = tick() + 86400
    if type(setclipboard) == "function" then pcall(setclipboard, H.AuthKey) end
    if type(toclipboard) == "function" then pcall(toclipboard, H.AuthKey) end
    H.Save()
end

H.Themes = {
    ["Crimson Dark"] = { Accent = Color3.fromRGB(255,58,92), Accent2 = Color3.fromRGB(255,120,150), Bg = Color3.fromRGB(11,11,16), Side = Color3.fromRGB(16,16,23), Card = Color3.fromRGB(21,21,30), Card2 = Color3.fromRGB(29,29,42), Text = Color3.new(1,1,1), Sub = Color3.fromRGB(140,140,160) },
    ["Midnight Purple"] = { Accent = Color3.fromRGB(135,85,255), Accent2 = Color3.fromRGB(185,140,255), Bg = Color3.fromRGB(10,10,17), Side = Color3.fromRGB(15,14,25), Card = Color3.fromRGB(21,20,34), Card2 = Color3.fromRGB(30,28,48), Text = Color3.new(1,1,1), Sub = Color3.fromRGB(150,145,178) },
    ["Cyber Cyan"] = { Accent = Color3.fromRGB(0,210,255), Accent2 = Color3.fromRGB(110,240,255), Bg = Color3.fromRGB(8,13,20), Side = Color3.fromRGB(12,19,29), Card = Color3.fromRGB(18,28,42), Card2 = Color3.fromRGB(26,40,60), Text = Color3.new(1,1,1), Sub = Color3.fromRGB(140,170,195) },
    ["Emerald"] = { Accent = Color3.fromRGB(40,220,130), Accent2 = Color3.fromRGB(110,255,180), Bg = Color3.fromRGB(8,15,12), Side = Color3.fromRGB(12,22,17), Card = Color3.fromRGB(18,32,25), Card2 = Color3.fromRGB(26,46,36), Text = Color3.new(1,1,1), Sub = Color3.fromRGB(145,180,160) },
    ["Gold Lux"] = { Accent = Color3.fromRGB(255,200,60), Accent2 = Color3.fromRGB(255,230,140), Bg = Color3.fromRGB(14,12,8), Side = Color3.fromRGB(21,18,12), Card = Color3.fromRGB(30,26,17), Card2 = Color3.fromRGB(44,37,24), Text = Color3.new(1,1,1), Sub = Color3.fromRGB(185,165,130) }
}
H.ThemeOrder = {"Crimson Dark","Midnight Purple","Cyber Cyan","Emerald","Gold Lux"}
H.Cur = function() return H.Themes[H.Cfg.Theme] or H.Themes["Crimson Dark"] end
H.Reg = {Bg={},Side={},Card={},Card2={},Stroke={},Accent={},Text={},Sub={},Cb={}}
H.Tw = function(o,p,t) if o and o.Parent then TweenService:Create(o,TweenInfo.new(t or 0.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),p):Play() end end

H.ApplyTheme = function(name)
    if not H.Themes[name] then return end
    H.Cfg.Theme = name
    local th = H.Cur()
    for _,o in ipairs(H.Reg.Bg) do if o.Parent then H.Tw(o,{BackgroundColor3=th.Bg}) end end
    for _,o in ipairs(H.Reg.Side) do if o.Parent then H.Tw(o,{BackgroundColor3=th.Side}) end end
    for _,o in ipairs(H.Reg.Card) do if o.Parent then H.Tw(o,{BackgroundColor3=th.Card}) end end
    for _,o in ipairs(H.Reg.Card2) do if o.Parent then H.Tw(o,{BackgroundColor3=th.Card2}) end end
    for _,o in ipairs(H.Reg.Stroke) do if o.Parent then H.Tw(o,{Color=th.Accent}) end end
    for _,o in ipairs(H.Reg.Accent) do
        if o.Parent then
            if o:IsA("TextLabel") or o:IsA("TextBox") then H.Tw(o,{TextColor3=th.Accent})
            elseif o:IsA("Frame") or o:IsA("TextButton") then H.Tw(o,{BackgroundColor3=th.Accent}) end
        end
    end
    for _,o in ipairs(H.Reg.Text) do if o.Parent then H.Tw(o,{TextColor3=th.Text}) end end
    for _,o in ipairs(H.Reg.Sub) do if o.Parent then H.Tw(o,{TextColor3=th.Sub}) end end
    for _,fn in ipairs(H.Reg.Cb) do pcall(fn) end
    H.Save()
end

H.GetHRP = function() local c=LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
H.GetHum = function() local c=LP.Character return c and c:FindFirstChildOfClass("Humanoid") end

H.Gui = Instance.new("ScreenGui")
H.Gui.Name = "NelyKatsukoUI"
H.Gui.ResetOnSpawn = false
H.Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
H.Gui.IgnoreGuiInset = true
H.Gui.Parent = parentGui

H.Sc = Instance.new("UIScale", H.Gui)
H.UpSc = function()
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
    H.Sc.Scale = math.clamp(math.min(vp.X/1000, vp.Y/620), 0.52, 1.05)
end
H.UpSc()
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(H.UpSc) end

-- Окно авторизации
H.AuthFrame = Instance.new("Frame", H.Gui)
H.AuthFrame.Size = UDim2.fromOffset(360, 230)
H.AuthFrame.AnchorPoint = Vector2.new(0.5,0.5)
H.AuthFrame.Position = UDim2.fromScale(0.5,0.5)
H.AuthFrame.BackgroundColor3 = H.Cur().Bg
H.AuthFrame.BorderSizePixel = 0
Instance.new("UICorner", H.AuthFrame).CornerRadius = UDim.new(0,14)
local AS = Instance.new("UIStroke", H.AuthFrame); AS.Color = H.Cur().Accent; AS.Thickness = 1.4

local AT = Instance.new("TextLabel", H.AuthFrame)
AT.Size = UDim2.new(1,-24,0,28); AT.Position = UDim2.fromOffset(12,12)
AT.BackgroundTransparency = 1; AT.Text = "🔐 АВТОРИЗАЦИЯ ПО КЛЮЧУ"
AT.TextColor3 = H.Cur().Accent; AT.Font = Enum.Font.GothamBlack; AT.TextSize = 14

local ASub = Instance.new("TextLabel", H.AuthFrame)
ASub.Size = UDim2.new(1,-24,0,32); ASub.Position = UDim2.fromOffset(12,40)
ASub.BackgroundTransparency = 1; ASub.Text = "Твой ключ (скопирован в буфер):\n" .. H.AuthKey
ASub.TextColor3 = H.Cur().Text; ASub.Font = Enum.Font.Gotham; ASub.TextSize = 10; ASub.TextWrapped = true

local ABox = Instance.new("TextBox", H.AuthFrame)
ABox.Size = UDim2.new(1,-24,0,36); ABox.Position = UDim2.fromOffset(12,82)
ABox.BackgroundColor3 = H.Cur().Card; ABox.PlaceholderText = "Вставь или введи ключ KS-XXXX-XXXX"
ABox.Text = ""; ABox.TextColor3 = H.Cur().Text; ABox.Font = Enum.Font.GothamBold; ABox.TextSize = 12
Instance.new("UICorner", ABox).CornerRadius = UDim.new(0,8)

local ABtn1 = Instance.new("TextButton", H.AuthFrame)
ABtn1.Size = UDim2.new(0.48,-16,0,34); ABtn1.Position = UDim2.new(0,12,0,130)
ABtn1.BackgroundColor3 = H.Cur().Card2; ABtn1.Text = "Вставить ключ"; ABtn1.TextColor3 = H.Cur().Text; ABtn1.Font = Enum.Font.GothamBold; ABtn1.TextSize = 11
ABtn1.AutoButtonColor = false
Instance.new("UICorner", ABtn1).CornerRadius = UDim.new(0,8)

local ABtn2 = Instance.new("TextButton", H.AuthFrame)
ABtn2.Size = UDim2.new(0.48,-16,0,34); ABtn2.Position = UDim2.new(0.52,4,0,130)
ABtn2.BackgroundColor3 = H.Cur().Accent; ABtn2.Text = "Войти"; ABtn2.TextColor3 = Color3.new(1,1,1); ABtn2.Font = Enum.Font.GothamBlack; ABtn2.TextSize = 12
ABtn2.AutoButtonColor = false
Instance.new("UICorner", ABtn2).CornerRadius = UDim.new(0,8)

local AStat = Instance.new("TextLabel", H.AuthFrame)
AStat.Size = UDim2.new(1,-24,0,22); AStat.Position = UDim2.new(0,12,1,-36)
AStat.BackgroundTransparency = 1; AStat.Text = "Ключ действует 24 часа"
AStat.TextColor3 = H.Cur().Sub; AStat.Font = Enum.Font.Gotham; AStat.TextSize = 10
-- Главное окно
H.Main = Instance.new("Frame", H.Gui)
H.Main.Size = UDim2.fromOffset(820, 500)
H.Main.AnchorPoint = Vector2.new(0.5,0.5)
H.Main.Position = UDim2.fromScale(0.5,0.5)
H.Main.BackgroundColor3 = H.Cur().Bg
H.Main.BackgroundTransparency = 0.03
H.Main.BorderSizePixel = 0
H.Main.ClipsDescendants = true
H.Main.Visible = false
Instance.new("UICorner", H.Main).CornerRadius = UDim.new(0,14)
table.insert(H.Reg.Bg, H.Main)
local MSt = Instance.new("UIStroke", H.Main); MSt.Color=H.Cur().Accent; MSt.Thickness=1.3; MSt.Transparency=0.45
table.insert(H.Reg.Stroke, MSt)

-- Topbar
H.Top = Instance.new("Frame", H.Main)
H.Top.Size = UDim2.new(1,0,0,44); H.Top.BackgroundColor3 = H.Cur().Side; H.Top.BorderSizePixel = 0; H.Top.Active = true
table.insert(H.Reg.Side, H.Top)
local TL = Instance.new("Frame", H.Top); TL.Size = UDim2.new(1,0,0,1); TL.Position = UDim2.new(0,0,1,-1); TL.BackgroundColor3 = H.Cur().Accent; TL.BorderSizePixel = 0
table.insert(H.Reg.Accent, TL)

H.Brand = Instance.new("TextLabel", H.Top)
H.Brand.Size = UDim2.fromOffset(150,44); H.Brand.Position = UDim2.fromOffset(16,0)
H.Brand.BackgroundTransparency = 1; H.Brand.Text = "NELY x KATSUKO"
H.Brand.TextColor3 = H.Cur().Text; H.Brand.Font = Enum.Font.GothamBlack; H.Brand.TextSize = 13; H.Brand.TextXAlignment = Enum.TextXAlignment.Left
table.insert(H.Reg.Text, H.Brand)

H.TimerLbl = Instance.new("TextLabel", H.Top)
H.TimerLbl.Size = UDim2.fromOffset(110,26); H.TimerLbl.Position = UDim2.fromOffset(168,9)
H.TimerLbl.BackgroundColor3 = H.Cur().Card; H.TimerLbl.Text = "⏳ 23:59:59"
H.TimerLbl.TextColor3 = H.Cur().Accent; H.TimerLbl.Font = Enum.Font.GothamBold; H.TimerLbl.TextSize = 10
Instance.new("UICorner", H.TimerLbl).CornerRadius = UDim.new(1,0)
table.insert(H.Reg.Card, H.TimerLbl); table.insert(H.Reg.Accent, H.TimerLbl)

H.MinBtn = Instance.new("TextButton", H.Top)
H.MinBtn.Size = UDim2.fromOffset(28,28); H.MinBtn.Position = UDim2.new(1,-68,0,8)
H.MinBtn.BackgroundColor3 = H.Cur().Card; H.MinBtn.Text = "—"; H.MinBtn.TextColor3 = H.Cur().Text
H.MinBtn.Font = Enum.Font.GothamBold; H.MinBtn.TextSize = 13; H.MinBtn.AutoButtonColor = false
Instance.new("UICorner", H.MinBtn).CornerRadius = UDim.new(0,7); table.insert(H.Reg.Card, H.MinBtn)

H.CloseBtn = Instance.new("TextButton", H.Top)
H.CloseBtn.Size = UDim2.fromOffset(28,28); H.CloseBtn.Position = UDim2.new(1,-36,0,8)
H.CloseBtn.BackgroundColor3 = H.Cur().Card; H.CloseBtn.Text = "✕"; H.CloseBtn.TextColor3 = H.Cur().Text
H.CloseBtn.Font = Enum.Font.GothamBold; H.CloseBtn.TextSize = 13; H.CloseBtn.AutoButtonColor = false
Instance.new("UICorner", H.CloseBtn).CornerRadius = UDim.new(0,7); table.insert(H.Reg.Card, H.CloseBtn)

-- Sidebar
H.Side = Instance.new("Frame", H.Main)
H.Side.Size = UDim2.new(0,170,1,-54); H.Side.Position = UDim2.fromOffset(10,48)
H.Side.BackgroundColor3 = H.Cur().Side; H.Side.BorderSizePixel = 0
Instance.new("UICorner", H.Side).CornerRadius = UDim.new(0,11); table.insert(H.Reg.Side, H.Side)
local SLay = Instance.new("UIListLayout", H.Side); SLay.Padding = UDim.new(0,5); SLay.SortOrder = Enum.SortOrder.LayoutOrder
local SPad = Instance.new("UIPadding", H.Side); SPad.PaddingTop = UDim.new(0,10); SPad.PaddingLeft = UDim.new(0,8); SPad.PaddingRight = UDim.new(0,8)

H.PagesHolder = Instance.new("Frame", H.Main)
H.PagesHolder.Size = UDim2.new(1,-192,1,-54); H.PagesHolder.Position = UDim2.fromOffset(184,48)
H.PagesHolder.BackgroundColor3 = H.Cur().Side; H.PagesHolder.BackgroundTransparency = 0.15; H.PagesHolder.BorderSizePixel = 0
Instance.new("UICorner", H.PagesHolder).CornerRadius = UDim.new(0,11); table.insert(H.Reg.Side, H.PagesHolder)

H.TabsDef = {{"ESP","👁"},{"Aimbot","🎯"},{"Teleport","📍"},{"Visuals","✨"},{"Theme","🎨"}}
H.TabBtns, H.Pages = {}, {}

H.ShowTab = function(id)
    H.ActiveTab = id
    local th = H.Cur()
    for n,p in pairs(H.Pages) do
        if p.Visible ~= (n==id) then
            p.Visible = (n==id)
            if n==id then p.Position = UDim2.fromOffset(8,0); H.Tw(p,{Position=UDim2.fromOffset(0,0)},0.16) end
        end
    end
    for n,b in pairs(H.TabBtns) do
        local sel = (n==id)
        H.Tw(b,{BackgroundColor3=sel and th.Accent or th.Card, BackgroundTransparency=sel and 0.05 or 0.45, TextColor3=sel and Color3.fromRGB(12,12,18) or th.Text},0.14)
    end
end

for i,d in ipairs(H.TabsDef) do
    local b = Instance.new("TextButton", H.Side)
    b.Size = UDim2.new(1,0,0,34); b.BackgroundColor3 = H.Cur().Card; b.BackgroundTransparency = 0.45
    b.Text = "  "..d[2].."   "..d[1]; b.TextColor3 = H.Cur().Text; b.Font = Enum.Font.GothamBold
    b.TextSize = 11; b.TextXAlignment = Enum.TextXAlignment.Left; b.AutoButtonColor = false; b.LayoutOrder = i
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,8); table.insert(H.Reg.Card, b)
    H.TabBtns[d[1]] = b
    b.MouseButton1Click:Connect(function() H.ShowTab(d[1]) end)

    local sf = Instance.new("ScrollingFrame", H.PagesHolder)
    sf.Size = UDim2.fromScale(1,1); sf.BackgroundTransparency = 1; sf.BorderSizePixel = 0
    sf.ScrollBarThickness = 2; sf.ScrollBarImageColor3 = H.Cur().Accent
    sf.AutomaticCanvasSize = Enum.AutomaticSize.Y; sf.CanvasSize = UDim2.fromOffset(0,0); sf.Visible = (i==1)
    local lay = Instance.new("UIListLayout", sf); lay.Padding = UDim.new(0,6); lay.SortOrder = Enum.SortOrder.LayoutOrder
    local pad = Instance.new("UIPadding", sf); pad.PaddingTop = UDim.new(0,8); pad.PaddingLeft = UDim.new(0,8); pad.PaddingRight = UDim.new(0,6); pad.PaddingBottom = UDim.new(0,10)
    H.Pages[d[1]] = sf
end

-- Плавающая плашка при сворачивании (перетаскиваемая)
H.MiniBar = Instance.new("TextButton", H.Gui)
H.MiniBar.Size = UDim2.fromOffset(168, 38); H.MiniBar.Position = UDim2.new(0, 16, 0.5, -19)
H.MiniBar.BackgroundColor3 = H.Cur().Side; H.MiniBar.Text = "◈  NELY x KATSUKO"; H.MiniBar.TextColor3 = H.Cur().Accent
H.MiniBar.Font = Enum.Font.GothamBlack; H.MiniBar.TextSize = 11; H.MiniBar.Visible = false
H.MiniBar.AutoButtonColor = false
Instance.new("UICorner", H.MiniBar).CornerRadius = UDim.new(1,0)
local MiniSt = Instance.new("UIStroke", H.MiniBar); MiniSt.Color = H.Cur().Accent; MiniSt.Thickness = 1.4
table.insert(H.Reg.Side, H.MiniBar); table.insert(H.Reg.Stroke, MiniSt)

local miniMoved = false
local mDrag, mStart, mStartPos = false, nil, nil
H.MiniBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        mDrag = true; mStart = i.Position; mStartPos = H.MiniBar.Position; miniMoved = false
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if mDrag and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local d = i.Position - mStart
        if d.Magnitude > 6 then miniMoved = true end
        if miniMoved then
            H.MiniBar.Position = UDim2.new(mStartPos.X.Scale, mStartPos.X.Offset + d.X, mStartPos.Y.Scale, mStartPos.Y.Offset + d.Y)
        end
    end
end)
UserInputService.InputEnded:Connect(function() mDrag = false end)

H.SmoothMinimize = function()
    local t = TweenService:Create(H.Main, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size=UDim2.fromOffset(760,450), BackgroundTransparency=1})
    t:Play(); t.Completed:Once(function()
        H.Main.Visible = false
        if H.Authed then
            H.MiniBar.Visible = true
            H.MiniBar.Size = UDim2.fromOffset(44,38); H.MiniBar.Text = "◈"
            H.Tw(H.MiniBar,{Size=UDim2.fromOffset(168,38), Text="◈  NELY x KATSUKO"},0.22,Enum.EasingStyle.Back)
        end
    end)
end
H.SmoothOpen = function()
    H.MiniBar.Visible = false; H.Main.Visible = true
    H.Main.Size = UDim2.fromOffset(760,450); H.Main.BackgroundTransparency = 1
    H.Tw(H.Main,{Size=UDim2.fromOffset(820,500), BackgroundTransparency=0.03},0.24,Enum.EasingStyle.Back)
end
H.MinBtn.MouseButton1Click:Connect(H.SmoothMinimize)
H.CloseBtn.MouseButton1Click:Connect(H.SmoothMinimize)
H.MiniBar.MouseButton1Click:Connect(function()
    if miniMoved then return end
    H.SmoothOpen()
end)

-- Перетаскивание за Top
local dragging, dragIn, dragStart, startPos = false,nil,nil,nil
H.Top.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=true; dragIn=i; dragStart=i.Position; startPos=H.Main.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and (i==dragIn or i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then
        local d = i.Position - dragStart
        local s = H.Sc.Scale > 0 and H.Sc.Scale or 1
        H.Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X/s, startPos.Y.Scale, startPos.Y.Offset + d.Y/s)
    end
end)
UserInputService.InputEnded:Connect(function() dragging=false; dragIn=nil end)

-- Виджеты
H.Sec = function(parent, txt, order)
    local l = Instance.new("TextLabel", parent)
    l.Size = UDim2.new(1,0,0,18); l.BackgroundTransparency = 1; l.Text = txt
    l.TextColor3 = H.Cur().Accent; l.Font = Enum.Font.GothamBold; l.TextSize = 9
    l.TextXAlignment = Enum.TextXAlignment.Left; l.LayoutOrder = order or 0
    table.insert(H.Reg.Accent, l); return l
end

H.Toggle = function(parent, txt, default, order, cb)
    local st = default
    local row = Instance.new("TextButton", parent)
    row.Size = UDim2.new(1,0,0,32); row.BackgroundColor3 = H.Cur().Card; row.BackgroundTransparency = 0.15
    row.Text = ""; row.AutoButtonColor = false; row.LayoutOrder = order or 0
    Instance.new("UICorner", row).CornerRadius = UDim.new(0,8); table.insert(H.Reg.Card, row)
    local l = Instance.new("TextLabel", row)
    l.Size = UDim2.new(1,-54,1,0); l.Position = UDim2.fromOffset(10,0); l.BackgroundTransparency = 1
    l.Text = txt; l.TextColor3 = H.Cur().Text; l.Font = Enum.Font.GothamSemibold; l.TextSize = 10; l.TextXAlignment = Enum.TextXAlignment.Left
    table.insert(H.Reg.Text, l)
    local pill = Instance.new("Frame", row)
    pill.Size = UDim2.fromOffset(38,18); pill.Position = UDim2.new(1,-46,0.5,-9)
    pill.BackgroundColor3 = st and H.Cur().Accent or Color3.fromRGB(48,50,66); pill.BorderSizePixel = 0
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1,0)
    local knob = Instance.new("Frame", pill)
    knob.Size = UDim2.fromOffset(12,12); knob.Position = st and UDim2.new(1,-15,0.5,-6) or UDim2.fromOffset(3,3)
    knob.BackgroundColor3 = Color3.new(1,1,1); knob.BorderSizePixel = 0
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)
    local function render()
        H.Tw(pill,{BackgroundColor3=st and H.Cur().Accent or Color3.fromRGB(48,50,66)},0.14)
        H.Tw(knob,{Position=st and UDim2.new(1,-15,0.5,-6) or UDim2.fromOffset(3,3)},0.14)
    end
    table.insert(H.Reg.Cb, render)
    row.MouseButton1Click:Connect(function() st=not st; render(); if cb then cb(st) end; H.Save() end)
    return row
end

H.Button = function(parent, txt, order, cb)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(1,0,0,32); b.BackgroundColor3 = H.Cur().Card; b.BackgroundTransparency = 0.15
    b.Text = txt; b.TextColor3 = H.Cur().Text; b.Font = Enum.Font.GothamBold; b.TextSize = 10; b.AutoButtonColor = false
    b.LayoutOrder = order or 0; Instance.new("UICorner", b).CornerRadius = UDim.new(0,8); table.insert(H.Reg.Card, b)
    b.MouseButton1Click:Connect(function()
        H.Tw(b,{BackgroundColor3=H.Cur().Accent},0.08)
        task.delay(0.1,function() if b.Parent then H.Tw(b,{BackgroundColor3=H.Cur().Card},0.14) end end)
        if cb then cb(b) end
    end)
    return b
end

H.Slider = function(parent, txt, min, max, val, order, cb)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1,0,0,36); row.BackgroundColor3 = H.Cur().Card; row.BackgroundTransparency = 0.15
    row.LayoutOrder = order or 0; Instance.new("UICorner", row).CornerRadius = UDim.new(0,8); table.insert(H.Reg.Card, row)
    local l = Instance.new("TextLabel", row)
    l.Size = UDim2.new(1,-14,0,14); l.Position = UDim2.fromOffset(9,3); l.BackgroundTransparency = 1
    l.Text = txt..": "..string.format("%.2f",val); l.TextColor3 = H.Cur().Text; l.Font = Enum.Font.GothamSemibold; l.TextSize = 9; l.TextXAlignment = Enum.TextXAlignment.Left
    table.insert(H.Reg.Text, l)
    local bar = Instance.new("Frame", row)
    bar.Size = UDim2.new(1,-18,0,5); bar.Position = UDim2.new(0,9,1,-10); bar.BackgroundColor3 = Color3.fromRGB(42,44,60); bar.BorderSizePixel = 0
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1,0)
    local fill = Instance.new("Frame", bar)
    local a0 = math.clamp((val-min)/(max-min),0,1); fill.Size = UDim2.new(a0,0,1,0); fill.BackgroundColor3 = H.Cur().Accent; fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1,0); table.insert(H.Reg.Accent, fill)
    local dragS = false
    local function upd(x)
        local al = math.clamp((x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
        local v = math.floor((min+(max-min)*al)*100+0.5)/100
        fill.Size = UDim2.new(al,0,1,0); l.Text = txt..": "..string.format("%.2f",v)
        if cb then cb(v) end; H.Save()
    end
    bar.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dragS=true; upd(i.Position.X) end end)
    UserInputService.InputChanged:Connect(function(i) if dragS and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then upd(i.Position.X) end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dragS=false end end)
end

H.InputBox = function(parent, ph, order, cb)
    local tb = Instance.new("TextBox", parent)
    tb.Size = UDim2.new(1,0,0,30); tb.BackgroundColor3 = H.Cur().Card; tb.BackgroundTransparency = 0.15
    tb.PlaceholderText = ph; tb.Text = ""; tb.TextColor3 = H.Cur().Text; tb.PlaceholderColor3 = H.Cur().Sub
    tb.Font = Enum.Font.Gotham; tb.TextSize = 10; tb.ClearTextOnFocus = false; tb.LayoutOrder = order or 0
    Instance.new("UICorner", tb).CornerRadius = UDim.new(0,8); table.insert(H.Reg.Card, tb); table.insert(H.Reg.Text, tb)
    tb.FocusLost:Connect(function() if cb then cb(tb.Text) end end)
    return tb
end

H.Dropdown = function(parent, title, options, default, order, cb)
    local row = Instance.new("TextButton", parent)
    row.Size = UDim2.new(1,0,0,30); row.BackgroundColor3 = H.Cur().Card; row.BackgroundTransparency = 0.15
    row.Text = ""; row.AutoButtonColor = false; row.LayoutOrder = order or 0
    Instance.new("UICorner", row).CornerRadius = UDim.new(0,8); table.insert(H.Reg.Card, row)
    local cur = default or options[1]
    local l = Instance.new("TextLabel", row)
    l.Size = UDim2.new(1,-34,1,0); l.Position = UDim2.fromOffset(9,0); l.BackgroundTransparency = 1
    l.Text = title..": "..tostring(cur); l.TextColor3 = H.Cur().Text; l.Font = Enum.Font.GothamSemibold; l.TextSize = 9; l.TextXAlignment = Enum.TextXAlignment.Left
    table.insert(H.Reg.Text, l)
    local arr = Instance.new("TextLabel", row)
    arr.Size = UDim2.fromOffset(20,20); arr.Position = UDim2.new(1,-24,0.5,-10); arr.BackgroundTransparency = 1
    arr.Text = "▾"; arr.TextColor3 = H.Cur().Accent; arr.Font = Enum.Font.GothamBold; arr.TextSize = 11
    local popup = nil
    local function closePopup()
        if popup and popup.Parent then popup:Destroy() end
        popup = nil
    end
    row.MouseButton1Click:Connect(function()
        if popup then closePopup() return end
        local abs = row.AbsolutePosition
        local sz = row.AbsoluteSize
        popup = Instance.new("ScrollingFrame", H.Gui)
        popup.Size = UDim2.fromOffset(sz.X, math.min(#options*26+8, 150))
        popup.Position = UDim2.fromOffset(abs.X, abs.Y + sz.Y + 2)
        popup.BackgroundColor3 = H.Cur().Bg; popup.BorderSizePixel = 0
        popup.ZIndex = 50; popup.AutomaticCanvasSize = Enum.AutomaticSize.Y; popup.CanvasSize = UDim2.fromOffset(0,0)
        popup.ScrollBarThickness = 2
        Instance.new("UICorner", popup).CornerRadius = UDim.new(0,8)
        local st = Instance.new("UIStroke", popup); st.Color = H.Cur().Accent; st.Thickness = 1
        local ll = Instance.new("UIListLayout", popup); ll.Padding = UDim.new(0,2)
        for _,opt in ipairs(options) do
            local ob = Instance.new("TextButton", popup)
            ob.Size = UDim2.new(1,-4,0,24); ob.BackgroundTransparency = 1; ob.Text = tostring(opt); ob.TextColor3 = H.Cur().Text
            ob.Font = Enum.Font.Gotham; ob.TextSize = 10; ob.ZIndex = 51
            ob.MouseButton1Click:Connect(function()
                cur = opt; l.Text = title..": "..tostring(opt); closePopup()
                if cb then cb(opt) end; H.Save()
            end)
        end
    end)
    return row, closePopup
end
-- 1. ESP
local P_ESP = H.Pages["ESP"]
H.Sec(P_ESP,"ОСНОВА ESP",1)
H.Toggle(P_ESP,"Включить ESP",H.Cfg.ESP,2,function(v) H.Cfg.ESP=v end)
H.Toggle(P_ESP,"Имена игроков",H.Cfg.ESP_Name,3,function(v) H.Cfg.ESP_Name=v end)
H.Toggle(P_ESP,"Роль (Murderer / Sheriff)",H.Cfg.ESP_Role,4,function(v) H.Cfg.ESP_Role=v end)
H.Toggle(P_ESP,"Дистанция (studs)",H.Cfg.ESP_Dist,5,function(v) H.Cfg.ESP_Dist=v end)
H.Toggle(P_ESP,"Цифры HP",H.Cfg.ESP_HP,6,function(v) H.Cfg.ESP_HP=v end)
H.Toggle(P_ESP,"Полоска HP (бар)",H.Cfg.ESP_HPBar,7,function(v) H.Cfg.ESP_HPBar=v end)
H.Sec(P_ESP,"ВИЗУАЛ И ФИЛЬТРЫ",9)
H.Toggle(P_ESP,"Highlight (подсветка модели)",H.Cfg.ESP_Highlight,10,function(v) H.Cfg.ESP_Highlight=v end)
H.Toggle(P_ESP,"Трейсеры (линии к игрокам)",H.Cfg.ESP_Tracer,11,function(v) H.Cfg.ESP_Tracer=v end)
H.Toggle(P_ESP,"Игнорировать друзей",H.Cfg.ESP_IgnoreFriends,12,function(v) H.Cfg.ESP_IgnoreFriends=v end)

-- 2. Aimbot / Silent Aim
local P_Aim = H.Pages["Aimbot"]
H.Sec(P_Aim,"AIMBOT (КАМЕРА)",1)
H.Toggle(P_Aim,"Включить Aimbot",H.Cfg.Aimbot,2,function(v) H.Cfg.Aimbot=v; if H.UpdateFov then H.UpdateFov() end end)
H.Toggle(P_Aim,"Показывать круг FOV",H.Cfg.AimCircle,3,function(v) H.Cfg.AimCircle=v; if H.UpdateFov then H.UpdateFov() end end)
H.Slider(P_Aim,"Радиус FOV",40,450,H.Cfg.AimFOV,4,function(v) H.Cfg.AimFOV=v; if H.UpdateFov then H.UpdateFov() end end)
H.Slider(P_Aim,"Плавность (меньше = быстрее)",0.05,0.8,H.Cfg.AimSmooth,5,function(v) H.Cfg.AimSmooth=v end)
H.Dropdown(P_Aim,"Точка прицела",{"Head","HumanoidRootPart","UpperTorso","Torso"},H.Cfg.AimPart,6,function(v) H.Cfg.AimPart=v end)
H.Toggle(P_Aim,"Только по Murderer",H.Cfg.AimMurdererOnly,7,function(v) H.Cfg.AimMurdererOnly=v end)
H.Sec(P_Aim,"SILENT AIM (ХУК)",9)
H.Toggle(P_Aim,"Включить Silent Aim",H.Cfg.SilentAim,10,function(v) H.Cfg.SilentAim=v end)
H.Toggle(P_Aim,"Авто-выстрел/удар при цели",H.Cfg.SilentAutoShoot,11,function(v) H.Cfg.SilentAutoShoot=v end)

-- 3. Teleport
local P_TP = H.Pages["Teleport"]
H.Sec(P_TP,"МЕТКИ (WAYPOINTS)",1)
local wpName = ""
H.InputBox(P_TP,"Название метки",2,function(t) wpName=t end)

local wpDropRow, closeWPDrop
H.RefreshWPDropdown = function()
    if closeWPDrop then pcall(closeWPDrop) end
    if wpDropRow then wpDropRow:Destroy() end
    local list = {}
    for k in pairs(H.Cfg.Waypoints) do table.insert(list,k) end
    if #list == 0 then list = {"Нет меток"} end
    wpDropRow, closeWPDrop = H.Dropdown(P_TP,"Метка",list,H.SelWP or list[1],3,function(v) H.SelWP=v end)
end
H.RefreshWPDropdown()

H.Button(P_TP,"📍 Сохранить метку здесь",4,function()
    local hrp = H.GetHRP(); if not hrp then return end
    local n = (wpName and wpName ~= "") and wpName or ("Точка_"..#H.Cfg.Waypoints+1)
    H.Cfg.Waypoints[n] = {x=hrp.Position.X,y=hrp.Position.Y,z=hrp.Position.Z}
    H.Save(); H.RefreshWPDropdown()
end)
H.Button(P_TP,"🚀 ТП к выбранной метке",5,function()
    local wp = H.SelWP and H.Cfg.Waypoints[H.SelWP]
    if wp and H.SafeTP then H.SafeTP(Vector3.new(wp.x,wp.y,wp.z)) end
end)
H.Button(P_TP,"🗑 Очистить все метки",6,function()
    H.Cfg.Waypoints={}; H.Save(); H.RefreshWPDropdown()
end)
H.Sec(P_TP,"БЫСТРЫЕ ТЕЛЕПОРТЫ",8)
H.Button(P_TP,"👤 ТП к ближайшему игроку",9,function()
    local hrp = H.GetHRP(); if not hrp then return end
    local best, bd = nil, math.huge
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and p.Character then
            local ehrp = p.Character:FindFirstChild("HumanoidRootPart")
            if ehrp then
                local d = (hrp.Position-ehrp.Position).Magnitude
                if d<bd then bd=d; best=ehrp end
            end
        end
    end
    if best and H.SafeTP then H.SafeTP(best.Position) end
end)
H.Button(P_TP,"🔪 ТП к ножу / пушке",10,function()
    local hrp = H.GetHRP(); if not hrp then return end
    for _,d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") then
            local nm = d.Name:lower()
            if nm:find("knife") or nm:find("gun") or nm:find("revolver") or nm:find("luger") then
                if H.SafeTP then H.SafeTP(d.Position) end
                break
            end
        end
    end
end)
H.Button(P_TP,"🏠 ТП на спавн",11,function()
    local sp = workspace:FindFirstChildWhichIsA("SpawnLocation",true)
    if sp and H.SafeTP then H.SafeTP(sp.Position) end
end)

-- Хелперы
H.HasTool = function(plr, key)
    local c, bp = plr.Character, plr:FindFirstChild("Backpack")
    for _,cont in ipairs({c,bp}) do
        if cont then
            for _,t in ipairs(cont:GetChildren()) do
                if t:IsA("Tool") and t.Name:lower():find(key,1,true) then return t end
            end
        end
    end
    return nil
end

H.GetRole = function(plr)
    if H.HasTool(plr,"knife") then return "Murderer", Color3.fromRGB(255,65,75) end
    if H.HasTool(plr,"gun") or H.HasTool(plr,"revolver") or H.HasTool(plr,"luger") or H.HasTool(plr,"pistol") then
        return "Sheriff", Color3.fromRGB(70,195,255)
    end
    return "Innocent", Color3.fromRGB(235,235,240)
end

H.SafeTP = function(pos)
    local hrp = H.GetHRP(); if not hrp then return end
    H.SelfTP = true
    local cf = CFrame.new(pos + Vector3.new(0,3,0))
    hrp.AssemblyLinearVelocity = Vector3.zero
    for i=1,4 do hrp.CFrame = cf; RunService.Heartbeat:Wait() end
    H.SelfTP = false
end

H.FindTarget = function()
    local hrp = H.GetHRP(); if not hrp then return nil end
    local cam = workspace.CurrentCamera; if not cam then return nil end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X/2, vp.Y/2)
    local maxPx = (H.Cfg.AimFOV / 500) * vp.Y
    local best, bestScore = nil, math.huge
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            local skip = H.Cfg.ESP_IgnoreFriends and LP:IsFriendsWith(plr.UserId)
            local ehum = plr.Character:FindFirstChildOfClass("Humanoid")
            local ehrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if not skip and ehum and ehum.Health > 0 and ehrp then
                local role = H.GetRole(plr)
                if not H.Cfg.AimMurdererOnly or role == "Murderer" then
                    local part = plr.Character:FindFirstChild(H.Cfg.AimPart) or plr.Character:FindFirstChild("Head") or ehrp
                    local sp, on = cam:WorldToViewportPoint(part.Position)
                    if on then
                        local dCenter = (Vector2.new(sp.X,sp.Y)-center).Magnitude
                        if dCenter <= maxPx then
                            local score = dCenter + (role=="Murderer" and -60 or 0)
                            if score < bestScore then bestScore = score; best = part end
                        end
                    end
                end
            end
        end
    end
    return best
end

-- Хуки Anti-Kick, Anti-TP-Back, Silent Aim
local origNC, origNI
local function InstallHooks()
    local mt = getrawmetatable and getrawmetatable(game)
    if not mt or origNC then return end
    setreadonly(mt,false)
    origNC = mt.__namecall; origNI = mt.__newindex
    mt.__namecall = newcclosure(function(self, ...)
        if checkcaller and checkcaller() then return origNC(self, ...) end
        local m = getnamecallmethod()
        if m == "Kick" then return wait(9e9) end
        if H.Authed and H.Cfg.SilentAim then
            if m == "Raycast" or m == "FindPartOnRay" or m == "FindPartOnRayWithIgnoreList" then
                local tgt = H.FindTarget()
                if tgt then
                    local args = {...}
                    if m == "Raycast" and #args >= 2 and typeof(args[1]) == "Vector3" then
                        args[2] = tgt.Position - args[1]
                        return origNC(self, unpack(args))
                    elseif (m == "FindPartOnRay" or m == "FindPartOnRayWithIgnoreList") and #args >= 1 then
                        local ray = args[1]
                        if typeof(ray) == "Ray" then
                            args[1] = Ray.new(ray.Origin, tgt.Position - ray.Origin)
                            return origNC(self, unpack(args))
                        end
                    end
                end
            end
        end
        return origNC(self, ...)
    end)
    mt.__newindex = newcclosure(function(self, k, v)
        if not H.SelfTP and not (checkcaller and checkcaller()) then
            local c = LP.Character
            if c and (self == c or self == c:FindFirstChild("HumanoidRootPart")) and (k=="CFrame" or k=="Position") then
                if H.Cfg.ESP or H.Cfg.Aimbot then return end
            end
        end
        return origNI(self, k, v)
    end)
    setreadonly(mt,true)
end
pcall(InstallHooks)
-- 4. Visuals
local P_Vis = H.Pages["Visuals"]
H.Sec(P_Vis,"АУРА ИГРОКА (КАК НА СКРИНЕ)",1)
H.Toggle(P_Vis,"Включить ауру",H.Cfg.Aura,2,function(v) H.Cfg.Aura=v; H.RebuildAura() end)
H.Dropdown(P_Vis,"Стиль ауры",{"Speed Gold-Green","Neon Purple","Crimson Fire","Cyan Storm"},H.Cfg.AuraStyle,3,function(v) H.Cfg.AuraStyle=v; H.RebuildAura() end)
H.Toggle(P_Vis,"Радужная аура",H.Cfg.AuraRainbow,4,function(v) H.Cfg.AuraRainbow=v end)
H.Slider(P_Vis,"Размер ауры",0.5,2.2,H.Cfg.AuraSize,5,function(v) H.Cfg.AuraSize=v end)
H.Slider(P_Vis,"Скорость ауры",0.2,3.0,H.Cfg.AuraSpeed,6,function(v) H.Cfg.AuraSpeed=v end)
H.Slider(P_Vis,"Прозрачность ауры",0,0.8,H.Cfg.AuraTrans,7,function(v) H.Cfg.AuraTrans=v end)

H.Sec(P_Vis,"МИРОВЫЕ ЧАСТИЦЫ (8 ТИПОВ)",9)
H.Dropdown(P_Vis,"Режим частиц",{"Off","1. Neon Plasma","2. Hellfire","3. Sakura Petals","4. Frost Snow","5. Cyber Matrix","6. Golden Dust","7. Toxic Bubbles","8. Thunder Sparks"},H.Cfg.WorldParticles,10,function(v) H.Cfg.WorldParticles=v; H.UpdateWorldParticles() end)
H.Slider(P_Vis,"Плотность (Rate)",10,120,H.Cfg.ParticleRate,11,function(v) H.Cfg.ParticleRate=v; H.UpdateWorldParticles() end)
H.Slider(P_Vis,"Размер частиц",0.4,2.2,H.Cfg.ParticleSize,12,function(v) H.Cfg.ParticleSize=v; H.UpdateWorldParticles() end)
H.Toggle(P_Vis,"Радужные частицы",H.Cfg.ParticleRainbow,13,function(v) H.Cfg.ParticleRainbow=v end)

H.Sec(P_Vis,"ОСВЕЩЕНИЕ И ПОГОДА",15)
H.Toggle(P_Vis,"Fullbright (яркая карта)",H.Cfg.Fullbright,16,function(v)
    H.Cfg.Fullbright=v
    if v then Lighting.Brightness=3; Lighting.ClockTime=14; Lighting.GlobalShadows=false; Lighting.FogEnd=100000
    else Lighting.Brightness=H.Cfg.Brightness; Lighting.GlobalShadows=true; Lighting.FogEnd=H.Cfg.FogEnd end
end)
H.Slider(P_Vis,"Яркость карты (Brightness)",0,5,H.Cfg.Brightness,17,function(v) H.Cfg.Brightness=v; if not H.Cfg.Fullbright then Lighting.Brightness=v end end)
H.Slider(P_Vis,"Туман (FogEnd)",100,100000,H.Cfg.FogEnd,18,function(v) H.Cfg.FogEnd=v; if not H.Cfg.Fullbright then Lighting.FogEnd=v end end)
H.Toggle(P_Vis,"Bloom (свечение неона)",H.Cfg.Bloom,19,function(v)
    H.Cfg.Bloom=v
    local b = Lighting:FindFirstChild("KatsukoBloom")
    if v then
        if not b then
            b = Instance.new("BloomEffect", Lighting)
            b.Name="KatsukoBloom"; b.Intensity=0.8; b.Size=28; b.Threshold=0.9
        end
    elseif b then b:Destroy() end
end)

-- 5. Theme Tab
local P_Th = H.Pages["Theme"]
H.Sec(P_Th,"ВЫБОР ОФОРМЛЕНИЯ",1)
for i,tn in ipairs(H.ThemeOrder) do
    local b = H.Button(P_Th,tn,i+1,function() H.ApplyTheme(tn) end)
    local dot = Instance.new("Frame", b)
    dot.Size = UDim2.fromOffset(12,12); dot.Position = UDim2.new(1,-22,0.5,-6)
    dot.BackgroundColor3 = H.Themes[tn].Accent; dot.BorderSizePixel = 0
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1,0)
end

-- FOV Circle
H.FovCircle = Instance.new("Frame", H.Gui)
H.FovCircle.AnchorPoint = Vector2.new(0.5,0.5); H.FovCircle.Position = UDim2.fromScale(0.5,0.5)
H.FovCircle.BackgroundTransparency = 1; H.FovCircle.Visible = false; H.FovCircle.ZIndex = 2
Instance.new("UICorner", H.FovCircle).CornerRadius = UDim.new(1,0)
local FCSt = Instance.new("UIStroke", H.FovCircle); FCSt.Color = H.Cur().Accent; FCSt.Thickness = 1.5; FCSt.Transparency = 0.3
table.insert(H.Reg.Stroke, FCSt)

H.UpdateFov = function()
    if not H.Authed or not H.Cfg.Aimbot or not H.Cfg.AimCircle then
        H.FovCircle.Visible = false
        return
    end
    H.FovCircle.Visible = true
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
    local px = (H.Cfg.AimFOV / 500) * vp.Y
    H.FovCircle.Size = UDim2.fromOffset(px,px)
end

-- Папки
H.espFolder = Instance.new("Folder", H.Gui); H.espFolder.Name = "ESP"
H.auraFolder = Instance.new("Folder", workspace); H.auraFolder.Name = "NelyAuraFolder"

-- ESP Engine
H.ClearESP = function()
    for _,v in ipairs(H.espFolder:GetChildren()) do pcall(function() v:Destroy() end) end
end

H.UpdateESP = function()
    H.ClearESP()
    if not H.Authed or not H.Cfg.ESP then return end
    local hrp = H.GetHRP(); local cam = workspace.CurrentCamera
    if not hrp or not cam then return end
    local vp = cam.ViewportSize

    for _,plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            local skip = H.Cfg.ESP_IgnoreFriends and LP:IsFriendsWith(plr.UserId)
            local ehum = plr.Character:FindFirstChildOfClass("Humanoid")
            local ehrp = plr.Character:FindFirstChild("HumanoidRootPart")
            local ehead = plr.Character:FindFirstChild("Head") or ehrp
            if not skip and ehum and ehum.Health > 0 and ehrp and ehead then
                local role, col = H.GetRole(plr)

                if H.Cfg.ESP_Highlight then
                    local hl = Instance.new("Highlight", H.espFolder)
                    hl.Adornee = plr.Character; hl.FillColor = col; hl.OutlineColor = Color3.new(1,1,1)
                    hl.FillTransparency = 0.55; hl.OutlineSize = 2
                end

                if H.Cfg.ESP_Tracer then
                    local sp, on = cam:WorldToViewportPoint(ehrp.Position)
                    if on then
                        local startP = Vector2.new(vp.X/2, vp.Y)
                        local dx, dy = sp.X - startP.X, sp.Y - startP.Y
                        local len = math.sqrt(dx*dx + dy*dy)
                        local line = Instance.new("Frame", H.espFolder)
                        line.BackgroundColor3 = col; line.BorderSizePixel = 0
                        line.AnchorPoint = Vector2.new(0, 0.5)
                        line.Size = UDim2.fromOffset(len, 1.5)
                        line.Position = UDim2.fromOffset(startP.X, startP.Y)
                        line.Rotation = math.deg(math.atan2(dy, dx))
                    end
                end

                local lines = {}
                if H.Cfg.ESP_Name then table.insert(lines, plr.Name) end
                if H.Cfg.ESP_Role then table.insert(lines, "["..role.."]") end
                if H.Cfg.ESP_Dist then table.insert(lines, math.floor((hrp.Position-ehrp.Position).Magnitude).." studs") end
                if H.Cfg.ESP_HP then table.insert(lines, "HP: "..math.floor(ehum.Health).."/"..math.floor(ehum.MaxHealth)) end

                local bbH = 20 + #lines * 13 + (H.Cfg.ESP_HPBar and 8 or 0)
                if #lines > 0 or H.Cfg.ESP_HPBar then
                    local bb = Instance.new("BillboardGui", H.espFolder)
                    bb.Adornee = ehrp
                    bb.Size = UDim2.fromOffset(150, bbH)
                    bb.StudsOffset = Vector3.new(0, 3.2, 0)
                    bb.AlwaysOnTop = true

                    if #lines > 0 then
                        local lbl = Instance.new("TextLabel", bb)
                        lbl.Size = UDim2.new(1, 0, 0, #lines * 13)
                        lbl.Position = UDim2.fromOffset(0, 0)
                        lbl.BackgroundTransparency = 1
                        lbl.Text = table.concat(lines, "\n")
                        lbl.TextColor3 = col
                        lbl.Font = Enum.Font.GothamBold
                        lbl.TextSize = 11
                        lbl.TextStrokeTransparency = 0.1
                        lbl.TextYAlignment = Enum.TextYAlignment.Top
                    end

                    if H.Cfg.ESP_HPBar then
                        local bg = Instance.new("Frame", bb)
                        bg.Size = UDim2.new(0.8, 0, 0, 6)
                        bg.Position = UDim2.new(0.1, 0, 1, -8)
                        bg.BackgroundColor3 = Color3.fromRGB(20,20,26)
                        bg.BorderSizePixel = 0
                        Instance.new("UICorner", bg).CornerRadius = UDim.new(1,0)

                        local fill = Instance.new("Frame", bg)
                        local pct = math.clamp(ehum.Health / math.max(ehum.MaxHealth, 1), 0, 1)
                        fill.Size = UDim2.new(pct, 0, 1, 0)
                        fill.BackgroundColor3 = Color3.fromRGB(65, 230, 120)
                        fill.BorderSizePixel = 0
                        Instance.new("UICorner", fill).CornerRadius = UDim.new(1,0)
                    end
                end
            end
        end
    end
end

-- Аура (Trail + Sparks + Glow)
H.CleanAura = function()
    if H.AuraConn then H.AuraConn:Disconnect(); H.AuraConn = nil end
    for _,v in ipairs(H.auraFolder:GetChildren()) do pcall(function() v:Destroy() end) end
    local char = LP.Character
    if char then
        for _,n in ipairs({"NelyAtt1","NelyAtt2","NelyAuraParticles","NelyAuraHL","NelyAuraLight"}) do
            local o = char:FindFirstChild(n)
            if o then pcall(function() o:Destroy() end) end
        end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            for _,c in ipairs(hrp:GetChildren()) do
                if c:IsA("Trail") or (c:IsA("ParticleEmitter") and c.Name=="NelyAuraParticles") then
                    pcall(function() c:Destroy() end)
                end
            end
        end
    end
end

H.RebuildAura = function()
    H.CleanAura()
    if not H.Authed or not H.Cfg.Aura then return end
    local hrp = H.GetHRP(); local char = LP.Character
    if not hrp or not char then return end

    local c1, c2 = Color3.fromRGB(255, 235, 60), Color3.fromRGB(110, 255, 90)
    if H.Cfg.AuraStyle == "Neon Purple" then
        c1, c2 = Color3.fromRGB(160, 80, 255), Color3.fromRGB(0, 220, 255)
    elseif H.Cfg.AuraStyle == "Crimson Fire" then
        c1, c2 = Color3.fromRGB(255, 60, 40), Color3.fromRGB(255, 180, 30)
    elseif H.Cfg.AuraStyle == "Cyan Storm" then
        c1, c2 = Color3.fromRGB(0, 240, 255), Color3.fromRGB(180, 255, 255)
    end

    local a1 = Instance.new("Attachment", hrp); a1.Name="NelyAtt1"; a1.Position=Vector3.new(0,1.2,0)
    local a2 = Instance.new("Attachment", hrp); a2.Name="NelyAtt2"; a2.Position=Vector3.new(0,-1.2,0)

    local tr = Instance.new("Trail", hrp)
    tr.Name = "NelyAuraTrail"
    tr.Attachment0 = a1; tr.Attachment1 = a2
    tr.Lifetime = 0.45; tr.MinLength = 0.1; tr.FaceCamera = true
    tr.LightEmission = 1; tr.WidthScale = NumberSequence.new(1)
    tr.Color = ColorSequence.new(c1, c2)
    tr.Transparency = NumberSequence.new(0.1 + H.Cfg.AuraTrans*0.5, 1)

    local pe = Instance.new("ParticleEmitter", hrp)
    pe.Name = "NelyAuraParticles"
    pe.Rate = 45; pe.Lifetime = NumberRange.new(0.4,0.9)
    pe.Speed = NumberRange.new(2,5); pe.SpreadAngle = Vector2.new(180,180)
    pe.Color = ColorSequence.new(c1,c2)
    pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0,0.45*H.Cfg.AuraSize),NumberSequenceKeypoint.new(1,0)})
    pe.LightEmission = 1

    local hl = Instance.new("Highlight", char); hl.Name="NelyAuraHL"
    hl.FillColor = c1; hl.OutlineColor = c2; hl.FillTransparency = 0.65 + H.Cfg.AuraTrans*0.3; hl.OutlineSize = 2

    local lt = Instance.new("PointLight", hrp); lt.Name="NelyAuraLight"
    lt.Range = 12 * H.Cfg.AuraSize; lt.Brightness = 2.2; lt.Color = c1

    H.AuraConn = RunService.RenderStepped:Connect(function()
        local col
        if H.Cfg.AuraRainbow then
            col = Color3.fromHSV((tick()*H.Cfg.AuraSpeed*0.15)%1, 0.75, 1)
        else
            col = c1
        end
        tr.Color = ColorSequence.new(col, c2)
        pe.Color = ColorSequence.new(col, c2)
        hl.FillColor = col; hl.OutlineColor = c2; lt.Color = col
        pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0,0.45*H.Cfg.AuraSize),NumberSequenceKeypoint.new(1,0)})
        lt.Range = 12 * H.Cfg.AuraSize
    end)
end

-- 8 Мировых частиц
H.Presets = {
    ["Off"] = nil,
    ["1. Neon Plasma"] = {c1=Color3.fromRGB(0,240,255),c2=Color3.fromRGB(160,80,255),s1=0.45,s2=0.05,sp1=3,sp2=7,e=0.8},
    ["2. Hellfire"] = {c1=Color3.fromRGB(255,170,30),c2=Color3.fromRGB(255,30,20),s1=0.5,s2=0.08,sp1=4,sp2=10,e=0.9},
    ["3. Sakura Petals"] = {c1=Color3.fromRGB(255,160,200),c2=Color3.fromRGB(255,220,235),s1=0.35,s2=0.15,sp1=2,sp2=5,e=0.2},
    ["4. Frost Snow"] = {c1=Color3.fromRGB(245,250,255),c2=Color3.fromRGB(160,210,255),s1=0.3,s2=0.1,sp1=3,sp2=6,e=0.3},
    ["5. Cyber Matrix"] = {c1=Color3.fromRGB(50,255,130),c2=Color3.fromRGB(0,150,80),s1=0.25,s2=0.12,sp1=6,sp2=12,e=0.6},
    ["6. Golden Dust"] = {c1=Color3.fromRGB(255,215,90),c2=Color3.fromRGB(255,170,30),s1=0.28,s2=0.04,sp1=1.5,sp2=4,e=0.7},
    ["7. Toxic Bubbles"] = {c1=Color3.fromRGB(130,255,50),c2=Color3.fromRGB(50,180,20),s1=0.55,s2=0.2,sp1=1.5,sp2=4.5,e=0.5},
    ["8. Thunder Sparks"] = {c1=Color3.fromRGB(180,220,255),c2=Color3.fromRGB(255,255,255),s1=0.2,s2=0.02,sp1=8,sp2=16,e=0.9}
}

H.UpdateWorldParticles = function()
    local old = H.auraFolder:FindFirstChild("NelyWorldParticles")
    if old then old:Destroy() end
    H.WorldPart = nil; H.WorldEmitter = nil
    if not H.Authed then return end
    local p = H.Presets[H.Cfg.WorldParticles]
    if not p then return end
    local hrp = H.GetHRP(); if not hrp then return end
    local part = Instance.new("Part", H.auraFolder)
    part.Name = "NelyWorldParticles"; part.Size = Vector3.new(1,1,1); part.Anchored = true
    part.CanCollide = false; part.Transparency = 1; part.CFrame = hrp.CFrame
    local em = Instance.new("ParticleEmitter", part)
    em.Color = ColorSequence.new(p.c1, p.c2); em.Rate = H.Cfg.ParticleRate
    em.Lifetime = NumberRange.new(1.6, 3.2); em.Speed = NumberRange.new(p.sp1, p.sp2)
    em.SpreadAngle = Vector2.new(180, 180); em.LightEmission = p.e
    em.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, p.s1 * H.Cfg.ParticleSize),
        NumberSequenceKeypoint.new(1, p.s2 * H.Cfg.ParticleSize)
    })
    em.Enabled = true
    H.WorldEmitter = em; H.WorldPart = part
end

-- Авторизация и запуск
H.StopFunctions = function()
    H.Cfg.Aimbot = false; H.Cfg.SilentAim = false; H.Cfg.ESP = false; H.Cfg.Aura = false
    H.Cfg.WorldParticles = "Off"
    pcall(H.ClearESP)
    pcall(H.CleanAura)
    local old = H.auraFolder:FindFirstChild("NelyWorldParticles")
    if old then old:Destroy() end
    H.WorldPart = nil; H.WorldEmitter = nil
    H.UpdateFov()
end

H.StartHub = function()
    H.Authed = true
    H.AuthFrame.Visible = false
    H.Main.Visible = true
    H.Main.Size = UDim2.fromOffset(760, 450)
    H.Main.BackgroundTransparency = 0.03
    H.Tw(H.Main, {Size=UDim2.fromOffset(820,500)}, 0.24, Enum.EasingStyle.Back)
    if H.Cfg.Aura then H.RebuildAura() end
    if H.Cfg.WorldParticles ~= "Off" then H.UpdateWorldParticles() end
    H.UpdateFov()
end

ABtn1.MouseButton1Click:Connect(function()
    ABox.Text = H.AuthKey
    AStat.Text = "Ключ вставлен, нажми «Войти»"
    AStat.TextColor3 = H.Cur().Sub
end)
ABtn2.MouseButton1Click:Connect(function()
    if ABox.Text == H.AuthKey and H.KeyExpire > tick() then
        H.StartHub()
    else
        AStat.Text = "❌ Неверный ключ или срок истёк"
        AStat.TextColor3 = Color3.fromRGB(255,80,80)
    end
end)

-- Главный цикл
local espAcc = 0
H.Conn = RunService.RenderStepped:Connect(function(dt)
    -- Таймер
    if H.TimerLbl then
        local left = math.max(0, H.KeyExpire - tick())
        local hrs = math.floor(left/3600)
        local mins = math.floor((left%3600)/60)
        local secs = math.floor(left%60)
        H.TimerLbl.Text = string.format("⏳ %02d:%02d:%02d", hrs, mins, secs)
        if left <= 0 and H.Authed then
            H.Authed = false
            H.Main.Visible = false
            H.MiniBar.Visible = false
            H.AuthFrame.Visible = true
            H.StopFunctions()
            AStat.Text = "⏰ Срок ключа истёк"; AStat.TextColor3 = Color3.fromRGB(255,100,100)
        end
    end

    if not H.Authed then return end

    -- Aimbot
    if H.Cfg.Aimbot then
        local tgt = H.FindTarget()
        if tgt then
            local cam = workspace.CurrentCamera
            if cam then
                local goal = CFrame.new(cam.CFrame.Position, tgt.Position)
                cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(H.Cfg.AimSmooth*0.15, 0.02, 0.8))
            end
        end
    end

    -- Silent Auto-Shoot
    if H.Cfg.SilentAim and H.Cfg.SilentAutoShoot then
        local tgt = H.FindTarget()
        if tgt then
            local tool = H.HasTool(LP,"gun") or H.HasTool(LP,"knife") or H.HasTool(LP,"revolver")
            if tool and (not H.ShootCD or tick() - H.ShootCD > 0.35) then
                H.ShootCD = tick()
                pcall(function() tool:Activate() end)
            end
        end
    end

    -- Rainbow частиц
    if H.WorldEmitter and H.Cfg.ParticleRainbow then
        local c = Color3.fromHSV((tick()*0.2)%1, 0.75, 1)
        H.WorldEmitter.Color = ColorSequence.new(c,c)
    end

    -- ESP раз в 0.35с
    espAcc = espAcc + dt
    if espAcc >= 0.35 then
        espAcc = 0
        pcall(H.UpdateESP)
    end
end)

task.spawn(function()
    while true do
        if H.Authed and H.WorldPart and H.GetHRP() then
            H.WorldPart.CFrame = H.GetHRP().CFrame
        end
        task.wait(0.1)
    end
end)

LP.CharacterAdded:Connect(function()
    task.wait(1)
    if H.Authed then
        if H.Cfg.Aura then H.RebuildAura() end
        if H.Cfg.WorldParticles ~= "Off" then H.UpdateWorldParticles() end
    end
end)

H.ApplyTheme(H.Cfg.Theme)
H.ShowTab("ESP")
H.UpdateFov()

if H.Cfg.Bloom then
    local b = Instance.new("BloomEffect", Lighting)
    b.Name = "KatsukoBloom"; b.Intensity = 0.8; b.Size = 28; b.Threshold = 0.9
end

_G.NelyKatsuko_Clean = function()
    pcall(function() H.Conn:Disconnect() end)
    pcall(H.ClearESP)
    pcall(H.CleanAura)
    pcall(function() H.auraFolder:Destroy() end)
    pcall(function() H.Gui:Destroy() end)
end
