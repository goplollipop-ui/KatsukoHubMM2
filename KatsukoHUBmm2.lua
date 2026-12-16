-- KATSKUKO HUB | Murder Mystery 2 | Delta Android
-- Full Custom UI (12 Themes, Animations) + Bypass + ESP + Aimbot + Knife TP + Extras

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer
local PGui = LP:WaitForChild("PlayerGui")

if _G.KatsukoMM2_Clean then pcall(_G.KatsukoMM2_Clean) end
for _, v in ipairs(PGui:GetChildren()) do
	if v.Name == "KatsukoMM2" then pcall(function() v:Destroy() end) end
end

-- ===================== SETTINGS =====================
local S = {
	Theme = "Purple Neon",
	Transparency = 0.08,
	UIScale = 1.0,
	CornerRadius = 12,

	-- Bypass
	AntiKick = true,
	AntiTPBack = true,
	AntiRagdoll = false,
	AntiAFK = true,
	AntiCheatFilter = true,

	-- ESP
	ESP_Players = true,
	ESP_Murderer = true,
	ESP_Sheriff = true,
	ESP_Name = true,

	-- Aimbot / Combat
	Aimbot = false,
	AimSmooth = 0.22,
	FOV = 140,
	FOV_Circle = true,
	TargetMurderer = true,
	IgnoreFriend = false,
	AutoShoot = false,
	KnifeTP = false,
	KillAura = false,
	KillAuraRange = 14,

	-- Player
	WalkSpeed = 16,
	JumpPower = 50,
	InfJump = false,
	Fly = false,
	FlySpeed = 45,
	Noclip = false,

	-- Misc
	Fullbright = false,
	AutoCollect = false,
	FriendAlert = true
}

local Themes = {
	["Purple Neon"]   = { Accent = Color3.fromRGB(155, 85, 255),  Bg = Color3.fromRGB(14, 15, 22),  Card = Color3.fromRGB(25, 27, 38) },
	["Cyber Blue"]    = { Accent = Color3.fromRGB(76, 201, 255),  Bg = Color3.fromRGB(12, 18, 27),  Card = Color3.fromRGB(22, 32, 45) },
	["Crimson Skull"] = { Accent = Color3.fromRGB(255, 59, 78),   Bg = Color3.fromRGB(20, 13, 16),  Card = Color3.fromRGB(34, 22, 27) },
	["Kawaii Pink"]   = { Accent = Color3.fromRGB(255, 115, 190), Bg = Color3.fromRGB(22, 15, 21),  Card = Color3.fromRGB(36, 25, 34) },
	["Matrix Green"]  = { Accent = Color3.fromRGB(60, 230, 115),  Bg = Color3.fromRGB(12, 19, 15),  Card = Color3.fromRGB(20, 33, 26) },
	["Amethyst"]      = { Accent = Color3.fromRGB(181, 92, 255),  Bg = Color3.fromRGB(17, 13, 25),  Card = Color3.fromRGB(29, 23, 41) },
	["Ice Crystal"]   = { Accent = Color3.fromRGB(120, 220, 255), Bg = Color3.fromRGB(13, 19, 26),  Card = Color3.fromRGB(22, 32, 43) },
	["Crystal Violet"]= { Accent = Color3.fromRGB(143, 85, 255),  Bg = Color3.fromRGB(15, 13, 26),  Card = Color3.fromRGB(26, 23, 42) },
	["Monochrome"]    = { Accent = Color3.fromRGB(224, 224, 224), Bg = Color3.fromRGB(15, 15, 15),  Card = Color3.fromRGB(28, 28, 28) },
	["Synthwave"]     = { Accent = Color3.fromRGB(0, 240, 255),   Bg = Color3.fromRGB(18, 10, 26),  Card = Color3.fromRGB(32, 18, 44) },
	["Shadow Castle"] = { Accent = Color3.fromRGB(168, 85, 247),  Bg = Color3.fromRGB(16, 13, 26),  Card = Color3.fromRGB(28, 22, 42) },
	["Royal Gold"]    = { Accent = Color3.fromRGB(255, 209, 92),  Bg = Color3.fromRGB(18, 15, 10),  Card = Color3.fromRGB(32, 26, 18) }
}
local ThemeOrder = {
	"Purple Neon","Cyber Blue","Crimson Skull","Kawaii Pink","Matrix Green","Amethyst",
	"Ice Crystal","Crystal Violet","Monochrome","Synthwave","Shadow Castle","Royal Gold"
}

local Reg = { Bg = {}, Card = {}, Stroke = {}, Accent = {}, Text = {}, Callbacks = {} }

local function Cur() return Themes[S.Theme] or Themes["Purple Neon"] end
local function Tw(o, p, t, st)
	if not o or not o.Parent then return end
	local tw = TweenService:Create(o, TweenInfo.new(t or 0.18, st or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p)
	tw:Play()
	return tw
end

local function ApplyTheme(name)
	if not Themes[name] then return end
	S.Theme = name
	local th = Cur()
	for _, o in ipairs(Reg.Bg) do if o.Parent then Tw(o, {BackgroundColor3 = th.Bg}, 0.2) end end
	for _, o in ipairs(Reg.Card) do if o.Parent then Tw(o, {BackgroundColor3 = th.Card}, 0.2) end end
	for _, o in ipairs(Reg.Stroke) do if o.Parent then Tw(o, {Color = th.Accent}, 0.2) end end
	for _, o in ipairs(Reg.Accent) do
		if o.Parent then
			if o:IsA("Frame") then Tw(o, {BackgroundColor3 = th.Accent}, 0.2)
			elseif o:IsA("TextLabel") or o:IsA("TextButton") then Tw(o, {TextColor3 = th.Accent}, 0.2)
			elseif o:IsA("ScrollingFrame") then Tw(o, {ScrollBarImageColor3 = th.Accent}, 0.2)
			elseif o:IsA("UIStroke") then Tw(o, {Color = th.Accent}, 0.2) end
		end
	end
	for _, o in ipairs(Reg.Text) do if o.Parent then Tw(o, {TextColor3 = Color3.new(1,1,1)}, 0.2) end end
	for _, fn in ipairs(Reg.Callbacks) do pcall(fn, th) end
end

local function GetChar() return LP.Character end
local function GetHRP() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function GetHum() local c = LP.Character return c and c:FindFirstChildOfClass("Humanoid") end

-- ===================== NOTIFY =====================
local NotifyFrame
local function Notify(title, msg, dur)
	if not NotifyFrame or not NotifyFrame.Parent then return end
	local th = Cur()
	local card = Instance.new("Frame", NotifyFrame)
	card.Size = UDim2.new(1, 0, 0, 44)
	card.BackgroundColor3 = th.Bg
	card.BackgroundTransparency = 0.08
	card.BorderSizePixel = 0
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
	local st = Instance.new("UIStroke", card)
	st.Color = th.Accent; st.Thickness = 1.2
	local bar = Instance.new("Frame", card)
	bar.Size = UDim2.new(0, 3, 1, -10); bar.Position = UDim2.fromOffset(5, 5)
	bar.BackgroundColor3 = th.Accent; bar.BorderSizePixel = 0
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
	local t = Instance.new("TextLabel", card)
	t.Size = UDim2.new(1, -18, 0, 16); t.Position = UDim2.fromOffset(13, 4)
	t.BackgroundTransparency = 1; t.Text = title; t.TextColor3 = th.Accent
	t.Font = Enum.Font.GothamBold; t.TextSize = 11; t.TextXAlignment = Enum.TextXAlignment.Left
	local m = Instance.new("TextLabel", card)
	m.Size = UDim2.new(1, -18, 0, 18); m.Position = UDim2.fromOffset(13, 21)
	m.BackgroundTransparency = 1; m.Text = msg or ""; m.TextColor3 = Color3.fromRGB(235,238,248)
	m.Font = Enum.Font.Gotham; m.TextSize = 10; m.TextXAlignment = Enum.TextXAlignment.Left
	m.TextTruncate = Enum.TextTruncate.AtEnd
	task.delay(dur or 3, function()
		if card and card.Parent then
			Tw(card, {BackgroundTransparency = 1}, 0.25)
			Tw(t, {TextTransparency = 1}, 0.25)
			Tw(m, {TextTransparency = 1}, 0.25)
			task.wait(0.26)
			if card.Parent then card:Destroy() end
		end
	end)
end

-- ===================== SAFE TELEPORT / STATE =====================
local SelfTP = false
local function SafeTP(pos, label)
	local hrp, hum = GetHRP(), GetHum()
	if not hrp or not hum then return false end
	SelfTP = true
	local cf = CFrame.new(pos + Vector3.new(0, 3, 0), pos + Vector3.new(0, 3, -10))
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	for i = 1, 5 do
		hrp.CFrame = cf
		RunService.Heartbeat:Wait()
	end
	hrp.AssemblyLinearVelocity = Vector3.zero
	SelfTP = false
	if label then Notify("Teleport", label) end
	return true
end

-- ===================== BYPASS HOOKS =====================
local origNC, origNI
local function InstallBypass()
	local mt = getrawmetatable and getrawmetatable(game)
	if not mt or origNC then return end
	setreadonly(mt, false)
	origNC = mt.__namecall
	origNI = mt.__newindex

	mt.__namecall = newcclosure(function(self, ...)
		if checkcaller and checkcaller() then return origNC(self, ...) end
		local method = getnamecallmethod()
		if S.AntiKick and method == "Kick" then
			warn("[Katsuko] Kick заблокирован")
			return
		end
		if S.AntiCheatFilter and (method == "FireServer" or method == "InvokeServer") then
			local n = tostring(self):lower()
			if n:find("kick") or n:find("ban") or n:find("anticheat") or n:find("exploit") then
				return
			end
		end
		if S.AntiTPBack and not SelfTP then
			if method == "PivotTo" or method == "SetPrimaryPartCFrame" or method == "MoveTo" then
				local c = LP.Character
				if c and (self == c or (self.Parent and self.Parent == c)) then
					if S.Noclip or S.Fly then return end
				end
			end
		end
		return origNC(self, ...)
	end)

	mt.__newindex = newcclosure(function(self, k, v)
		if S.AntiTPBack and not SelfTP and not (checkcaller and checkcaller()) then
			local c = LP.Character
			if c and (self == c or self == c:FindFirstChild("HumanoidRootPart")) then
				if k == "CFrame" or k == "Position" or k == "Velocity" or k == "AssemblyLinearVelocity" then
					if S.Noclip or S.Fly then return end
				end
			end
		end
		return origNI(self, k, v)
	end)
	setreadonly(mt, true)
end
pcall(InstallBypass)

-- ===================== MM2 ROLE DETECTION =====================
local function HasTool(plr, keyword)
	local containers = {plr.Character, plr:FindFirstChild("Backpack")}
	for _, c in ipairs(containers) do
		if c then
			for _, t in ipairs(c:GetChildren()) do
				if t:IsA("Tool") and t.Name:lower():find(keyword, 1, true) then
					return t
				end
			end
		end
	end
	return nil
end

local function GetRole(plr)
	if HasTool(plr, "knife") then return "Murderer", "Knife" end
	if HasTool(plr, "gun") or HasTool(plr, "revolver") or HasTool(plr, "luger") or HasTool(plr, "pistol") then
		return "Sheriff", "Gun"
	end
	local roles = ReplicatedStorage:FindFirstChild("Roles") or ReplicatedStorage:FindFirstChild("Role")
	if roles then
		local r = roles:FindFirstChild(plr.Name)
		if r then
			local v = tostring(r.Value or r.Name or ""):lower()
			if v:find("murder") then return "Murderer" end
			if v:find("sheriff") then return "Sheriff" end
		end
	end
	return "Innocent"
end

local function IsFriend(plr)
	return LP:IsFriendsWith(plr.UserId)
end

-- ===================== UI CONSTRUCTION =====================
local Gui = Instance.new("ScreenGui")
Gui.Name = "KatsukoMM2"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.IgnoreGuiInset = true
Gui.Parent = PGui

local ScaleObj = Instance.new("UIScale", Gui)
ScaleObj.Scale = S.UIScale

local function UpdateScale()
	local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
	local base = math.clamp(math.min(vp.X/850, vp.Y/460), 0.78, 1.15)
	ScaleObj.Scale = base * S.UIScale
end
UpdateScale()

-- FOV Circle
local FovCircle = Instance.new("Frame", Gui)
FovCircle.Name = "FovCircle"
FovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FovCircle.Position = UDim2.fromScale(0.5, 0.5)
FovCircle.BackgroundTransparency = 1
FovCircle.Visible = false
FovCircle.ZIndex = 2
local FovCorner = Instance.new("UICorner", FovCircle)
FovCorner.CornerRadius = UDim.new(1, 0)
local FovStroke = Instance.new("UIStroke", FovCircle)
FovStroke.Color = Cur().Accent
FovStroke.Thickness = 1.6
FovStroke.Transparency = 0.3
table.insert(Reg.Stroke, FovStroke)

local function UpdateFOV()
	if not S.FOV_Circle or not S.Aimbot then
		FovCircle.Visible = false
		return
	end
	FovCircle.Visible = true
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280,720)
	local px = (S.FOV / 500) * vp.Y
	FovCircle.Size = UDim2.fromOffset(px, px)
end

-- Main Window
local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.fromOffset(430, 280)
Main.Position = UDim2.new(0.5, -215, 0.5, -140)
Main.BackgroundColor3 = Cur().Bg
Main.BackgroundTransparency = S.Transparency
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = Cur().Accent
MainStroke.Thickness = 1.6
MainStroke.Transparency = 0.25
table.insert(Reg.Bg, Main)
table.insert(Reg.Stroke, MainStroke)

-- Open animation
Main.Size = UDim2.fromOffset(360, 230)
Tw(Main, {Size = UDim2.fromOffset(430, 280)}, 0.25, Enum.EasingStyle.Back)

-- Header
local Header = Instance.new("Frame", Main)
Header.Size = UDim2.new(1, 0, 0, 44)
Header.BackgroundColor3 = Cur().Card
Header.BackgroundTransparency = 0.18
Header.BorderSizePixel = 0
Header.Active = true
table.insert(Reg.Card, Header)

local HeaderLine = Instance.new("Frame", Header)
HeaderLine.Size = UDim2.new(1, 0, 0, 1.5)
HeaderLine.Position = UDim2.new(0, 0, 1, -1.5)
HeaderLine.BackgroundColor3 = Cur().Accent
HeaderLine.BorderSizePixel = 0
table.insert(Reg.Accent, HeaderLine)

-- Crown Icon
local Crown = Instance.new("TextLabel", Header)
Crown.Size = UDim2.fromOffset(32, 32)
Crown.Position = UDim2.fromOffset(10, 6)
Crown.BackgroundTransparency = 1
Crown.Text = "♛"
Crown.TextColor3 = Cur().Accent
Crown.Font = Enum.Font.GothamBlack
Crown.TextSize = 24
table.insert(Reg.Accent, Crown)

local Title = Instance.new("TextLabel", Header)
Title.Size = UDim2.new(1, -120, 0, 18)
Title.Position = UDim2.fromOffset(46, 5)
Title.BackgroundTransparency = 1
Title.Text = "KATSKUKO HUB"
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
table.insert(Reg.Text, Title)

local Sub = Instance.new("TextLabel", Header)
Sub.Size = UDim2.new(1, -120, 0, 13)
Sub.Position = UDim2.fromOffset(46, 23)
Sub.BackgroundTransparency = 1
Sub.Text = "Murder Mystery 2"
Sub.TextColor3 = Cur().Accent
Sub.Font = Enum.Font.GothamBold
Sub.TextSize = 9
Sub.TextXAlignment = Enum.TextXAlignment.Left
table.insert(Reg.Accent, Sub)

local function TopBtn(txt, x, bg, cb)
	local b = Instance.new("TextButton", Header)
	b.Size = UDim2.fromOffset(26, 26)
	b.Position = UDim2.new(1, x, 0, 9)
	b.BackgroundColor3 = bg
	b.Text = txt; b.TextColor3 = Color3.new(1,1,1)
	b.Font = Enum.Font.GothamBold; b.TextSize = 14; b.AutoButtonColor = false
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	b.MouseButton1Click:Connect(cb)
	return b
end

local Pill
TopBtn("—", -62, Color3.fromRGB(38,41,55), function()
	Main.Visible = false
	if not Pill then
		Pill = Instance.new("TextButton", Gui)
		Pill.Size = UDim2.fromOffset(110, 32)
		Pill.Position = UDim2.new(0, 14, 0.5, -16)
		Pill.BackgroundColor3 = Cur().Bg
		Pill.Text = "♛ KATSKUKO"
		Pill.TextColor3 = Color3.new(1,1,1)
		Pill.Font = Enum.Font.GothamBold; Pill.TextSize = 11
		Instance.new("UICorner", Pill).CornerRadius = UDim.new(1, 0)
		local pst = Instance.new("UIStroke", Pill); pst.Color = Cur().Accent; pst.Thickness = 1.5
		table.insert(Reg.Bg, Pill); table.insert(Reg.Stroke, pst)
		Pill.MouseButton1Click:Connect(function()
			Pill.Visible = false
			Main.Visible = true
			Main.Size = UDim2.fromOffset(380, 245)
			Tw(Main, {Size = UDim2.fromOffset(430, 280)}, 0.22, Enum.EasingStyle.Back)
		end)
	end
	Pill.Visible = true
end)
TopBtn("×", -32, Color3.fromRGB(75,32,42), function() Gui.Visible = false end)

-- Notify Holder
NotifyFrame = Instance.new("Frame", Gui)
NotifyFrame.Size = UDim2.fromOffset(230, 150)
NotifyFrame.Position = UDim2.new(1, -242, 1, -160)
NotifyFrame.BackgroundTransparency = 1
local NF_Lay = Instance.new("UIListLayout", NotifyFrame)
NF_Lay.VerticalAlignment = Enum.VerticalAlignment.Bottom
NF_Lay.Padding = UDim.new(0, 5)

-- Sidebar
local Side = Instance.new("Frame", Main)
Side.Size = UDim2.new(0, 96, 1, -46)
Side.Position = UDim2.fromOffset(6, 46)
Side.BackgroundTransparency = 1
local SideLay = Instance.new("UIListLayout", Side)
SideLay.Padding = UDim.new(0, 5)
SideLay.SortOrder = Enum.SortOrder.LayoutOrder

-- Pages area
local PagesHolder = Instance.new("Frame", Main)
PagesHolder.Size = UDim2.new(1, -108, 1, -54)
PagesHolder.Position = UDim2.fromOffset(102, 48)
PagesHolder.BackgroundTransparency = 1

local TabsDef = {
	{"Home","🏠"}, {"ESP","👁️"}, {"Player","👤"}, {"Tools","🛠️"}, {"Misc","⚙️"}, {"Themes","🎨"}
}
local TabBtns, Pages = {}, {}
local ActiveTab = "Home"

local function ShowTab(name)
	ActiveTab = name
	local th = Cur()
	for n, p in pairs(Pages) do
		p.Visible = (n == name)
		if n == name then
			p.Position = UDim2.fromOffset(10, 0)
			Tw(p, {Position = UDim2.fromOffset(0, 0)}, 0.16)
		end
	end
	for n, b in pairs(TabBtns) do
		local sel = (n == name)
		Tw(b, {
			BackgroundColor3 = sel and th.Accent or th.Card,
			TextColor3 = sel and Color3.fromRGB(14,15,20) or Color3.new(1,1,1)
		}, 0.15)
	end
end

for i, d in ipairs(TabsDef) do
	local name, ic = d[1], d[2]
	local b = Instance.new("TextButton", Side)
	b.Size = UDim2.new(1, 0, 0, 28)
	b.BackgroundColor3 = Cur().Card
	b.BackgroundTransparency = 0.18
	b.Text = " " .. ic .. " " .. name
	b.TextColor3 = Color3.new(1,1,1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 9
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.AutoButtonColor = false
	b.LayoutOrder = i
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	table.insert(Reg.Card, b)
	TabBtns[name] = b

	local page = Instance.new("ScrollingFrame", PagesHolder)
	page.Size = UDim2.fromScale(1, 1)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 2
	page.ScrollBarImageColor3 = Cur().Accent
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.CanvasSize = UDim2.fromOffset(0,0)
	page.Visible = (i == 1)
	table.insert(Reg.Accent, page)
	local lay = Instance.new("UIListLayout", page)
	lay.Padding = UDim.new(0, 5)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	local pad = Instance.new("UIPadding", page)
	pad.PaddingLeft = UDim.new(0, 4)
	pad.PaddingRight = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 8)
	Pages[name] = page
	b.MouseButton1Click:Connect(function() ShowTab(name) end)
end

-- ===================== WIDGET BUILDERS =====================
local function Label(parent, text, order)
	local l = Instance.new("TextLabel", parent)
	l.Size = UDim2.new(1, 0, 0, 18)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = Cur().Accent
	l.Font = Enum.Font.GothamBold
	l.TextSize = 9
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.LayoutOrder = order or 0
	table.insert(Reg.Accent, l)
	return l
end

local function Toggle(parent, text, default, order, cb)
	local st = default
	local row = Instance.new("TextButton", parent)
	row.Size = UDim2.new(1, 0, 0, 28)
	row.BackgroundColor3 = Cur().Card
	row.BackgroundTransparency = 0.12
	row.Text = ""
	row.AutoButtonColor = false
	row.LayoutOrder = order or 0
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
	table.insert(Reg.Card, row)

	local lbl = Instance.new("TextLabel", row)
	lbl.Size = UDim2.new(1, -54, 1, 0)
	lbl.Position = UDim2.fromOffset(9, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.new(1,1,1)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 10
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	table.insert(Reg.Text, lbl)

	local pill = Instance.new("Frame", row)
	pill.Size = UDim2.fromOffset(36, 18)
	pill.Position = UDim2.new(1, -44, 0.5, -9)
	pill.BackgroundColor3 = st and Cur().Accent or Color3.fromRGB(48,52,68)
	pill.BorderSizePixel = 0
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame", pill)
	knob.Size = UDim2.fromOffset(12, 12)
	knob.Position = st and UDim2.new(1, -15, 0.5, -6) or UDim2.fromOffset(3, 3)
	knob.BackgroundColor3 = Color3.new(1,1,1)
	knob.BorderSizePixel = 0
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local function render(instant)
		local c = st and Cur().Accent or Color3.fromRGB(48,52,68)
		local p = st and UDim2.new(1, -15, 0.5, -6) or UDim2.fromOffset(3, 3)
		if instant then pill.BackgroundColor3 = c; knob.Position = p
		else Tw(pill, {BackgroundColor3 = c}, 0.14); Tw(knob, {Position = p}, 0.14) end
	end
	table.insert(Reg.Callbacks, function() render(true) end)

	row.MouseButton1Click:Connect(function()
		st = not st
		render(false)
		if cb then cb(st) end
	end)
	return row
end

local function Button(parent, text, order, cb)
	local b = Instance.new("TextButton", parent)
	b.Size = UDim2.new(1, 0, 0, 28)
	b.BackgroundColor3 = Cur().Card
	b.BackgroundTransparency = 0.12
	b.Text = text
	b.TextColor3 = Color3.new(1,1,1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.AutoButtonColor = false
	b.LayoutOrder = order or 0
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	table.insert(Reg.Card, row)

	local lbl = Instance.new("TextLabel", row)
	lbl.Size = UDim2.new(1, -54, 1, 0)
	lbl.Position = UDim2.fromOffset(9, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.new(1,1,1)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 10
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	table.insert(Reg.Text, lbl)

	local pill = Instance.new("Frame", row)
	pill.Size = UDim2.fromOffset(36, 18)
	pill.Position = UDim2.new(1, -44, 0.5, -9)
	pill.BackgroundColor3 = st and Cur().Accent or Color3.fromRGB(48,52,68)
	pill.BorderSizePixel = 0
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame", pill)
	knob.Size = UDim2.fromOffset(12, 12)
	knob.Position = st and UDim2.new(1, -15, 0.5, -6) or UDim2.fromOffset(3, 3)
	knob.BackgroundColor3 = Color3.new(1,1,1)
	knob.BorderSizePixel = 0
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local function render(instant)
		local c = st and Cur().Accent or Color3.fromRGB(48,52,68)
		local p = st and UDim2.new(1, -15, 0.5, -6) or UDim2.fromOffset(3, 3)
		if instant then pill.BackgroundColor3 = c; knob.Position = p
		else Tw(pill, {BackgroundColor3 = c}, 0.14); Tw(knob, {Position = p}, 0.14) end
	end
	table.insert(Reg.Callbacks, function() render(true) end)

	row.MouseButton1Click:Connect(function()
		st = not st
		render(false)
		if cb then cb(st) end
	end)
	return row
end

local function Button(parent, text, order, cb)
	local b = Instance.new("TextButton", parent)
	b.Size = UDim2.new(1, 0, 0, 28)
	b.BackgroundColor3 = Cur().Card
	b.BackgroundTransparency = 0.12
	b.Text = text
	b.TextColor3 = Color3.new(1,1,1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.AutoButtonColor = false
	b.LayoutOrder = order or 0
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	table.insert(Reg.Card, b)
	local st = Instance.new("UIStroke", b)
	st.Color = Cur().Accent; st.Transparency = 0.6; st.Thickness = 1
	table.insert(Reg.Stroke, st)
	b.MouseButton1Click:Connect(function()
		Tw(b, {BackgroundColor3 = Cur().Accent}, 0.07)
		task.delay(0.1, function() if b.Parent then Tw(b, {BackgroundColor3 = Cur().Card}, 0.14) end end)
		if cb then cb(b) end
	end)
	return b
end

local function Slider(parent, text, min, max, default, order, cb)
	local row = Instance.new("Frame", parent)
	row.Size = UDim2.new(1, 0, 0, 34)
	row.BackgroundColor3 = Cur().Card
	row.BackgroundTransparency = 0.12
	row.LayoutOrder = order or 0
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
	table.insert(Reg.Card, row)

	local lbl = Instance.new("TextLabel", row)
	lbl.Size = UDim2.new(1, -14, 0, 14)
	lbl.Position = UDim2.fromOffset(9, 2)
	lbl.BackgroundTransparency = 1
	lbl.Text = text .. ": " .. tostring(default)
	lbl.TextColor3 = Color3.new(1,1,1)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 9
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	table.insert(Reg.Text, lbl)

	local bar = Instance.new("Frame", row)
	bar.Size = UDim2.new(1, -18, 0, 5)
	bar.Position = UDim2.new(0, 9, 1, -10)
	bar.BackgroundColor3 = Color3.fromRGB(45,48,62)
	bar.BorderSizePixel = 0
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame", bar)
	local a0 = math.clamp((default - min)/(max - min), 0, 1)
	fill.Size = UDim2.new(a0, 0, 1, 0)
	fill.BackgroundColor3 = Cur().Accent
	fill.BorderSizePixel = 0
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	table.insert(Reg.Accent, fill)

	local dragging = false
	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
			local alpha = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
			local val = math.floor((min + (max - min) * alpha) * 10 + 0.5) / 10
			fill.Size = UDim2.new(alpha, 0, 1, 0)
			lbl.Text = text .. ": " .. tostring(val)
			if cb then cb(val) end
		end
	end)
end

local function Dropdown(parent, text, options, default, order, cb)
	local row = Instance.new("Frame", parent)
	row.Size = UDim2.new(1, 0, 0, 28)
	row.BackgroundColor3 = Cur().Card
	row.BackgroundTransparency = 0.12
	row.LayoutOrder = order or 0
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
	table.insert(Reg.Card, row)

	local cur = default or options[1]
	local lbl = Instance.new("TextLabel", row)
	lbl.Size = UDim2.new(1, -40, 1, 0)
	lbl.Position = UDim2.fromOffset(9, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text .. ": " .. tostring(cur)
	lbl.TextColor3 = Color3.new(1,1,1)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 9
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	table.insert(Reg.Text, lbl)

	local btn = Instance.new("TextButton", row)
	btn.Size = UDim2.fromOffset(24, 24)
	btn.Position = UDim2.new(1, -28, 0.5, -12)
	btn.BackgroundTransparency = 1
	btn.Text = "▼"
	btn.TextColor3 = Cur().Accent
	btn.TextSize = 9
	btn.Font = Enum.Font.GothamBold

	local list = Instance.new("ScrollingFrame", parent)
	list.Size = UDim2.new(1, 0, 0, 0)
	list.BackgroundColor3 = Cur().Bg
	list.BorderSizePixel = 0
	list.Visible = false
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.fromOffset(0,0)
	list.ScrollBarThickness = 2
	list.LayoutOrder = (order or 0) + 0.5
	Instance.new("UICorner", list).CornerRadius = UDim.new(0, 7)
	local lLay = Instance.new("UIListLayout", list); lLay.Padding = UDim.new(0, 2)

	for _, opt in ipairs(options) do
		local ob = Instance.new("TextButton", list)
		ob.Size = UDim2.new(1, -4, 0, 24)
		ob.BackgroundTransparency = 1
		ob.Text = tostring(opt)
		ob.TextColor3 = Color3.new(1,1,1)
		ob.Font = Enum.Font.Gotham
		ob.TextSize = 10
		ob.MouseButton1Click:Connect(function()
			cur = opt
			lbl.Text = text .. ": " .. tostring(opt)
			list.Visible = false
			list.Size = UDim2.new(1, 0, 0, 0)
			if cb then cb(opt) end
		end)
	end

	btn.MouseButton1Click:Connect(function()
		list.Visible = not list.Visible
		list.Size = list.Visible and UDim2.new(1, 0, 0, math.min(#options * 26 + 6, 110)) or UDim2.new(1, 0, 0, 0)
	end)
	return row
end

-- ===================== TABS CONTENT =====================
-- 1. HOME (как на скрине: баннер + быстрые тумблеры)
local P_Home = Pages.Home
local Banner = Instance.new("Frame", P_Home)
Banner.Size = UDim2.new(1, 0, 0, 96)
Banner.BackgroundColor3 = Cur().Card
Banner.BackgroundTransparency = 0.12
Banner.LayoutOrder = 1
Instance.new("UICorner", Banner).CornerRadius = UDim.new(0, 10)
table.insert(Reg.Card, Banner)
local BanStroke = Instance.new("UIStroke", Banner); BanStroke.Color = Cur().Accent; BanStroke.Thickness = 1.2; BanStroke.Transparency = 0.3
table.insert(Reg.Stroke, BanStroke)

local BanTitle = Instance.new("TextLabel", Banner)
BanTitle.Size = UDim2.new(1, -16, 0, 22); BanTitle.Position = UDim2.fromOffset(10, 12)
BanTitle.BackgroundTransparency = 1; BanTitle.Text = "KATSKUKO HUB • MM2"
BanTitle.TextColor3 = Color3.new(1,1,1); BanTitle.Font = Enum.Font.GothamBlack; BanTitle.TextSize = 14
BanTitle.TextXAlignment = Enum.TextXAlignment.Left
local BanSub = Instance.new("TextLabel", Banner)
BanSub.Size = UDim2.new(1, -16, 0, 36); BanSub.Position = UDim2.fromOffset(10, 38)
BanSub.BackgroundTransparency = 1; BanSub.Text = "Play smarter. Win easier.\nBypass • ESP • Aimbot • Knife TP"
BanSub.TextColor3 = Cur().Accent; BanSub.Font = Enum.Font.GothamSemibold; BanSub.TextSize = 10
BanSub.TextXAlignment = Enum.TextXAlignment.Left
table.insert(Reg.Accent, BanSub)

Label(P_Home, "QUICK TOGGLES / BYPASS", 2)
Toggle(P_Home, "Anti-Kick (блокировка кика)", S.AntiKick, 3, function(v) S.AntiKick = v; pcall(InstallBypass) end)
Toggle(P_Home, "Anti-Teleport-Back", S.AntiTPBack, 4, function(v) S.AntiTPBack = v end)
Toggle(P_Home, "Anti-Cheat Filter (Fire/Invoke)", S.AntiCheatFilter, 5, function(v) S.AntiCheatFilter = v end)
Toggle(P_Home, "Anti-Ragdoll (не падать)", S.AntiRagdoll, 6, function(v) S.AntiRagdoll = v end)
Toggle(P_Home, "Anti-AFK", S.AntiAFK, 7, function(v) S.AntiAFK = v end)

-- 2. ESP
local P_ESP = Pages.ESP
Label(P_ESP, "ESP PLAYERS & ROLES", 1)
Toggle(P_ESP, "ESP Players", S.ESP_Players, 2, function(v) S.ESP_Players = v end)
Toggle(P_ESP, "ESP Murderer (красный)", S.ESP_Murderer, 3, function(v) S.ESP_Murderer = v end)
Toggle(P_ESP, "ESP Sheriff (голубой)", S.ESP_Sheriff, 4, function(v) S.ESP_Sheriff = v end)
Toggle(P_ESP, "Show Name & Distance", S.ESP_Name, 5, function(v) S.ESP_Name = v end)

Label(P_ESP, "AIMBOT & FOV", 6)
Toggle(P_ESP, "Aimbot (плавное наведение)", S.Aimbot, 7, function(v) S.Aimbot = v; UpdateFOV() end)
Toggle(P_ESP, "Показывать круг FOV", S.FOV_Circle, 8, function(v) S.FOV_Circle = v; UpdateFOV() end)
Slider(P_ESP, "FOV Radius", 40, 400, S.FOV, 9, function(v) S.FOV = v; UpdateFOV() end)
Slider(P_ESP, "Aim Smoothness", 0.05, 0.8, S.AimSmooth, 10, function(v) S.AimSmooth = v end)
Toggle(P_ESP, "Приоритет на Murderer", S.TargetMurderer, 11, function(v) S.TargetMurderer = v end)
Toggle(P_ESP, "Игнорировать друзей", S.IgnoreFriend, 12, function(v) S.IgnoreFriend = v end)
Toggle(P_ESP, "Auto-Shoot (за Sheriff)", S.AutoShoot, 13, function(v) S.AutoShoot = v end)
Toggle(P_ESP, "Knife TP / Auto Kill (за Murderer)", S.KnifeTP, 14, function(v) S.KnifeTP = v end)
Toggle(P_ESP, "Kill Aura (нож рядом)", S.KillAura, 15, function(v) S.KillAura = v end)
Slider(P_ESP, "Kill Aura Range", 6, 30, S.KillAuraRange, 16, function(v) S.KillAuraRange = v end)

-- 3. PLAYER
local P_Player = Pages.Player
Label(P_Player, "MOVEMENT", 1)
Slider(P_Player, "WalkSpeed", 16, 120, S.WalkSpeed, 2, function(v)
	S.WalkSpeed = v
	local h = GetHum(); if h then h.WalkSpeed = v end
end)
Slider(P_Player, "JumpPower", 50, 160, S.JumpPower, 3, function(v)
	S.JumpPower = v
	local h = GetHum(); if h then h.JumpPower = v; h.UseJumpPower = true end
end)
Toggle(P_Player, "Infinite Jump", S.InfJump, 4, function(v) S.InfJump = v end)
Toggle(P_Player, "Fly (полёт по камере)", S.Fly, 5, function(v) S.Fly = v end)
Slider(P_Player, "Fly Speed", 20, 100, S.FlySpeed, 6, function(v) S.FlySpeed = v end)
Toggle(P_Player, "Noclip (сквозь стены)", S.Noclip, 7, function(v)
	S.Noclip = v
	if not v then
		local c = GetChar()
		if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.CollisionGroup = "Default" end end end
	end
end)

Label(P_Player, "TELEPORTS", 8)
local playerList = {}
local function RefreshPlayerDropdown()
	playerList = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then table.insert(playerList, p.Name) end
	end
	if #playerList == 0 then playerList = {"Нет игроков"} end
end
RefreshPlayerDropdown()

Dropdown(P_Player, "Игрок", playerList, playerList[1], 9, function(opt) _G.MM2_Target = opt end)

Button(P_Player, "🚀 Телепорт к выбранному игроку", 10, function()
	local p = Players:FindFirstChild(_G.MM2_Target or "")
	local ehrp = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if ehrp then SafeTP(ehrp.Position, "К " .. p.Name) else Notify("Ошибка", "Игрок не найден") end
end)

Button(P_Player, "🏠 Телепорт в лобби / на спавн", 11, function()
	local sp = Workspace:FindFirstChild("SpawnLocation")
	if sp then SafeTP(sp.Position, "Лобби") else Notify("Ошибка", "Спавн не найден") end
end)

-- 4. TOOLS
local P_Tools = Pages.Tools
Label(P_Tools, "KNIFE / GUN / COINS", 1)

Button(P_Tools, "🔪 Мгновенный удар ножом (если Murderer)", 2, function()
	local knife = HasTool(LP, "knife")
	if knife then
		pcall(function() knife:Activate() end)
		Notify("Knife", "Активирован удар ножом")
	else
		Notify("Knife", "Нож не найден (вы не Murderer или раунд не идёт)")
	end
end)

Button(P_Tools, "🔫 Выстрел (если Sheriff)", 3, function()
	local gun = HasTool(LP, "gun") or HasTool(LP, "revolver") or HasTool(LP, "luger") or HasTool(LP, "pistol")
	if gun then
		pcall(function() gun:Activate() end)
		Notify("Gun", "Выстрел активирован")
	else
		Notify("Gun", "Оружие не найдено")
	end
end)

Toggle(P_Tools, "Auto Collect Coins (лобби)", S.AutoCollect, 4, function(v) S.AutoCollect = v end)
Toggle(P_Tools, "Уведомлять если друг — Murderer", S.FriendAlert, 5, function(v) S.FriendAlert = v end)

Button(P_Tools, "💰 Собрать монеты рядом сейчас", 6, function()
	local hrp = GetHRP()
	if not hrp then return end
	local count = 0
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("BasePart") and (d.Name:lower():find("coin") or d.Name:lower():find("money") or d.Name:lower():find("cash")) then
			if (hrp.Position - d.Position).Magnitude < 150 then
				if firetouchinterest then
					pcall(function()
						firetouchinterest(hrp, d, 0)
						firetouchinterest(hrp, d, 1)
					end)
				else
					pcall(function() d.CFrame = hrp.CFrame end)
				end
				count += 1
				if count >= 15 then break end
			end
		end
	end
	Notify("Coins", count > 0 and ("Обработано монет: " .. count) or "Монеты рядом не найдены")
end)

-- 5. MISC
local P_Misc = Pages.Misc
Label(P_Misc, "VISUALS & MISC", 1)
Toggle(P_Misc, "Fullbright (яркая карта)", S.Fullbright, 2, function(v)
	S.Fullbright = v
	if v then
		Lighting.Brightness = 3
		Lighting.ClockTime = 14
		Lighting.FogEnd = 100000
		Lighting.GlobalShadows = false
	else
		Lighting.Brightness = 2
		Lighting.GlobalShadows = true
	end
end)

Button(P_Misc, "🔄 Переустановить Bypass хуки", 3, function()
	InstallBypass()
	Notify("Bypass", "Хуки обновлены")
end)

Button(P_Misc, "🔊 Проверить уведомление", 4, function()
	Notify("Katsuko MM2", "Тестовое уведомление работает!")
end)

-- 6. THEMES
local P_Themes = Pages.Themes
Label(P_Themes, "UI THEMES (12)", 1)
for i, tName in ipairs(ThemeOrder) do
	local b = Button(P_Themes, tName, i + 1, function()
		ApplyTheme(tName)
		Notify("Theme", "Выбрана тема: " .. tName)
	end)
	local dot = Instance.new("Frame", b)
	dot.Size = UDim2.fromOffset(12, 12)
	dot.Position = UDim2.new(1, -22, 0.5, -6)
	dot.BackgroundColor3 = Themes[tName].Accent
	dot.BorderSizePixel = 0
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
end

Label(P_Themes, "CUSTOMIZATION", 15)
Slider(P_Themes, "Прозрачность меню", 0, 0.35, S.Transparency, 16, function(v)
	S.Transparency = v
	Tw(Main, {BackgroundTransparency = v}, 0.1)
end)
Slider(P_Themes, "Масштаб UI", 0.7, 1.2, S.UIScale, 17, function(v)
	S.UIScale = v
	UpdateScale()
end)

-- ===================== ESP ENGINE =====================
local espObjects = {}
local function ClearESP()
	for _, o in ipairs(espObjects) do pcall(function() if o and o.Parent then o:Destroy() end end) end
	table.clear(espObjects)
end

local function RoleColor(role)
	if role == "Murderer" then return Color3.fromRGB(255, 65, 75) end
	if role == "Sheriff" then return Color3.fromRGB(70, 195, 255) end
	return Color3.fromRGB(235, 235, 235)
end

local function UpdateESP()
	if not (S.ESP_Players or S.ESP_Murderer or S.ESP_Sheriff) then
		if #espObjects > 0 then ClearESP() end
		return
	end
	local hrp = GetHRP()
	if not hrp then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and plr.Character then
			local role = GetRole(plr)
			local char = plr.Character
			local ehrp = char:FindFirstChild("HumanoidRootPart")
			local ehum = char:FindFirstChildOfClass("Humanoid")
			local visible = false
			if ehum and ehum.Health > 0 and ehrp then
				if role == "Murderer" then visible = S.ESP_Murderer
				elseif role == "Sheriff" then visible = S.ESP_Sheriff
				else visible = S.ESP_Players end
			end
			local hl = char:FindFirstChild("KatsukoHL")
			local bb = char:FindFirstChild("KatsukoBB")
			if visible then
				if not hl then
					hl = Instance.new("Highlight", char)
					hl.Name = "KatsukoHL"
					hl.FillTransparency = 0.55
					hl.OutlineSize = 2
					table.insert(espObjects, hl)
				end
				local c = RoleColor(role)
				hl.FillColor = c
				hl.OutlineColor = c
				if S.ESP_Name and ehrp then
					if not bb then
						bb = Instance.new("BillboardGui", char)
						bb.Name = "KatsukoBB"
						bb.Size = UDim2.new(0, 120, 0, 28)
						bb.StudsOffset = Vector3.new(0, 3.2, 0)
						bb.AlwaysOnTop = true
						local lbl = Instance.new("TextLabel", bb)
						lbl.Name = "Lbl"
						lbl.Size = UDim2.fromScale(1, 1)
						lbl.BackgroundTransparency = 1
						lbl.Font = Enum.Font.GothamBold
						lbl.TextSize = 11
						lbl.TextStrokeTransparency = 0.2
						table.insert(espObjects, bb)
					end
					local lbl = bb:FindFirstChild("Lbl")
					if lbl then
						local dist = math.floor((hrp.Position - ehrp.Position).Magnitude)
						lbl.Text = plr.Name .. " [" .. role .. "]\n" .. dist .. " studs"
						lbl.TextColor3 = RoleColor(role)
					end
				elseif bb then
					bb:Destroy()
				end
			else
				if hl then hl:Destroy() end
				if bb then bb:Destroy() end
			end
		end
	end
end

-- ===================== AIMBOT / COMBAT =====================
local function GetTarget()
	local hrp = GetHRP()
	local cam = Workspace.CurrentCamera
	if not hrp or not cam then return nil end
	local vp = cam.ViewportSize
	local center = Vector2.new(vp.X / 2, vp.Y / 2)
	local maxPx = (S.FOV / 500) * vp.Y

	local best, bestScore = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and plr.Character then
			local skip = false
			if S.IgnoreFriend and IsFriend(plr) then skip = true end
			if not skip then
				local ehum = plr.Character:FindFirstChildOfClass("Humanoid")
				local ehrp = plr.Character:FindFirstChild("HumanoidRootPart")
				local ehead = plr.Character:FindFirstChild("Head") or ehrp
				if ehum and ehum.Health > 0 and ehrp and ehead then
					local role = GetRole(plr)
					if S.TargetMurderer and role ~= "Murderer" then
						-- всё равно можем брать, если нет убийцы, но даём штраф
					end
					local dist = (hrp.Position - ehrp.Position).Magnitude
					if dist <= S.FOV * 1.5 then
						local sp, onScreen = cam:WorldToViewportPoint(ehead.Position)
						if onScreen then
							local dCenter = (Vector2.new(sp.X, sp.Y) - center).Magnitude
							if dCenter <= maxPx then
								local score = dCenter + (role == "Murderer" and -80 or 0)
								if score < bestScore then
									bestScore = score
									best = {plr = plr, part = ehead, role = role, dist = dist}
								end
							end
						end
					end
				end
			end
		end
	end
	return best
end

local function DoKnifeTP(target)
	if not target or not target.plr or not target.plr.Character then return end
	local knife = HasTool(LP, "knife")
	if not knife then return end
	local hrp = GetHRP()
	local ehrp = target.plr.Character:FindFirstChild("HumanoidRootPart")
	if not hrp or not ehrp then return end
	SelfTP = true
	hrp.CFrame = ehrp.CFrame * CFrame.new(0, 0, -1.6)
	RunService.Heartbeat:Wait()
	pcall(function() knife:Activate() end)
	SelfTP = false
end

-- ===================== BACKGROUND LOOPS =====================
RunService.RenderStepped:Connect(function()
	-- Aimbot
	if S.Aimbot then
		local t = GetTarget()
		if t then
			local cam = Workspace.CurrentCamera
			if cam then
				local goal = CFrame.new(cam.CFrame.Position, t.part.Position)
				cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(S.AimSmooth, 0.05, 0.9))
			end
			if S.AutoShoot and t.role == "Murderer" then
				local gun = HasTool(LP, "gun") or HasTool(LP, "revolver") or HasTool(LP, "luger") or HasTool(LP, "pistol")
				if gun and not _G.MM2_ShootCD or (os.clock() - (_G.MM2_ShootCD or 0) > 0.35) then
					_G.MM2_ShootCD = os.clock()
					pcall(function() gun:Activate() end)
				end
			end
			if S.KnifeTP and t.role == "Murderer" then
				if not _G.MM2_KnifeCD or (os.clock() - _G.MM2_KnifeCD > 0.5) then
					_G.MM2_KnifeCD = os.clock()
					pcall(DoKnifeTP, t)
				end
			end
		end
	end
end)

-- Fly loop
local flyBV, flyBG
task.spawn(function()
	while true do
		local hrp, hum = GetHRP(), GetHum()
		if hrp and hum then
			if S.Fly then
				hum.PlatformStand = true
				if not flyBV or not flyBV.Parent then
					flyBV = Instance.new("BodyVelocity", hrp)
					flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
					flyBG = Instance.new("BodyGyro", hrp)
					flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
					flyBG.P = 1000
				end
				local cam = Workspace.CurrentCamera
				local move = Vector3.zero
				if hum.MoveDirection.Magnitude > 0 then
					move = cam.CFrame:VectorToWorldSpace(hum.MoveDirection) * S.FlySpeed
				end
				flyBV.Velocity = move
				flyBG.CFrame = cam.CFrame
			else
				if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
				if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
				if hum.PlatformStand then hum.PlatformStand = false end
			end
		end
		task.wait(0.05)
	end
end)

-- Noclip / InfJump / Speed / Kill Aura / AntiRagdoll / Coins / FriendAlert
task.spawn(function()
	local lastCoin = 0
	while true do
		local char, hrp, hum = GetChar(), GetHRP(), GetHum()
		if char and hrp and hum then
			if S.Noclip then
				for _, p in ipairs(char:GetDescendants()) do
					if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
				end
			end
			if S.AntiRagdoll then
				if hum.PlatformStand then hum.PlatformStand = false end
				local st = hum:GetState()
				if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Physics then
					pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
				end
			end
			if S.KillAura then
				local knife = HasTool(LP, "knife")
				if knife then
					for _, plr in ipairs(Players:GetPlayers()) do
						if plr ~= LP and plr.Character then
							local ehrp = plr.Character:FindFirstChild("HumanoidRootPart")
							local ehum = plr.Character:FindFirstChildOfClass("Humanoid")
							if ehrp and ehum and ehum.Health > 0 and (hrp.Position - ehrp.Position).Magnitude <= S.KillAuraRange then
								if not _G.MM2_AuraCD or os.clock() - _G.MM2_AuraCD > 0.45 then
									_G.MM2_AuraCD = os.clock()
									pcall(function() knife:Activate() end)
								end
								break
							end
						end
					end
				end
			end
			if S.AutoCollect and os.clock() - lastCoin > 0.8 then
				lastCoin = os.clock()
				for _, d in ipairs(Workspace:GetDescendants()) do
					if d:IsA("BasePart") and (d.Name:lower():find("coin") or d.Name:lower():find("money")) then
						if (hrp.Position - d.Position).Magnitude < 200 then
							if firetouchinterest then
								pcall(function()
									firetouchinterest(hrp, d, 0)
									firetouchinterest(hrp, d, 1)
								end)
							end
							break
						end
					end
				end
			end
		end
		task.wait(0.08)
	end
end)

-- Infinite Jump
UserInputService.JumpRequest:Connect(function()
	if S.InfJump then
		local h = GetHum()
		if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

-- Anti-AFK
task.spawn(function()
	while true do
		if S.AntiAFK then
			pcall(function()
				local vu = game:GetService("VirtualUser")
				if vu then vu:CaptureController(); vu:ClickButton1(Vector2.new(0, 0)) end
			end)
		end
		task.wait(45)
	end
end)

-- ESP & Friend alert loop
task.spawn(function()
	local alerted = {}
	while true do
		pcall(UpdateESP)
		if S.FriendAlert then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LP and IsFriend(p) then
					local role = GetRole(p)
					if role == "Murderer" and not alerted[p] then
						alerted[p] = true
						Notify("⚠️ Друг — Murderer!", p.DisplayName .. " получил нож!")
					elseif role ~= "Murderer" then
						alerted[p] = nil
					end
				end
			end
		end
		task.wait(0.6)
	end
end)

-- ===================== DRAG WINDOW =====================
local drag, dragIn, dragStart, startPos
Header.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		drag = true; dragIn = i; dragStart = i.Position; startPos = Main.Position
	end
end)
UserInputService.InputChanged:Connect(function(i)
	if drag and (i == dragIn or i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dragStart
		local sc = ScaleObj.Scale > 0 and ScaleObj.Scale or 1
		Main.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + d.X / sc,
			startPos.Y.Scale, startPos.Y.Offset + d.Y / sc
		)
	end
end)
UserInputService.InputEnded:Connect(function()
	drag = false; dragIn = nil
end)

-- Apply initial theme & tab
ApplyTheme(S.Theme)
ShowTab("Home")

task.delay(0.5, function()
	Notify("Katsuko Hub MM2", "Загружено! Вкладки: Home, ESP/Aimbot, Player, Tools, Misc, Themes")
end)

_G.KatsukoMM2_Clean = function()
	pcall(function() Gui:Destroy() end)
end