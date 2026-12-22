--!strict
-- Cela obrazovka hry. Jeden styl: drevene cedule, lodni platno, mosazna okenka a vlastni 3D ikony.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage.Shared
local BoatModels = require(Shared.BoatModels)
local Config = require(Shared.Config)
local Economy = require(Shared.Economy)
local Icons = require(Shared.Icons)
local Sounds = require(script.Parent:WaitForChild("Sounds"))
local Looks = require(script.Parent:WaitForChild("Looks"))

local Hud = {}
Hud.call = nil :: ((string, any) -> ())?
local INK, CREAM, WOOD, DARK, GOLD, CORAL, FOAM, BRASS = Icons.INK, Icons.CREAM, Icons.WOOD, Icons.DARK, Icons.GOLD, Icons.CORAL, Icons.FOAM, Icons.BRASS
local PAPER, LINE, SAND, SOFT, DEEP = Color3.fromRGB(255, 251, 238), Color3.fromRGB(219, 190, 138), Color3.fromRGB(205, 192, 164), Color3.fromRGB(110, 98, 80), Color3.fromRGB(24, 84, 108)
local HEAD, BODY = Enum.Font.LuckiestGuy, Enum.Font.FredokaOne
local state: any = nil
local openName: string? = nil
local confirmRebirth = false

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.ZIndexBehavior = "Hud", false, Enum.ZIndexBehavior.Sibling

local function make(class: string, parent: Instance?, props: { [string]: any }): any
	local item = Instance.new(class)
	for key, value in props do (item :: any)[key] = value end
	item.Parent = parent
	return item
end
local function round(parent: Instance, radius: number)
	make("UICorner", parent, { CornerRadius = UDim.new(0, radius) })
end
local function circle(parent: Instance)
	make("UICorner", parent, { CornerRadius = UDim.new(0.5, 0) })
end
local function edge(parent: Instance, color: Color3, thickness: number): UIStroke
	return make("UIStroke", parent, { Color = color, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function text(parent: Instance, props: { [string]: any }): TextLabel
	local label = make("TextLabel", parent, { BackgroundTransparency = 1, Font = BODY, TextColor3 = INK, TextSize = 19, TextWrapped = true })
	for key, value in props do label[key] = value end
	return label
end
-- Nadpisy: velke pismo s tmavym obrysem
local function heading(parent: Instance, props: { [string]: any }): TextLabel
	local label = text(parent, { Font = HEAD, TextColor3 = CREAM, TextSize = 28 })
	for key, value in props do (label :: any)[key] = value end
	make("UIStroke", label, { Color = INK, Thickness = 2.5 })
	return label
end
-- Drevena cedule s letokruhy a hrebiky
local function plank(parent: Instance, props: { [string]: any }): Frame
	local board = make("Frame", parent, { BackgroundColor3 = WOOD })
	for key, value in props do board[key] = value end
	round(board, 9)
	edge(board, INK, 3)
	for i, y in { 0.3, 0.68 } do
		make("Frame", board, { Position = UDim2.new(if i == 1 then 0.12 else 0.3, 0, y, 0), Size = UDim2.new(0.55, 0, 0, 2), BackgroundColor3 = DARK, BackgroundTransparency = 0.55, BorderSizePixel = 0 })
	end
	local lip = make("Frame", board, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = DARK })
	round(lip, 9)
	return board
end
-- Tlacitko s tlustou spodni hranou. 
local function button(parent: Instance, label: string, color: Color3, props: { [string]: any }): (TextButton, TextLabel)
	local b = make("TextButton", parent, { Text = "", BackgroundColor3 = color, AutoButtonColor = true })
	for key, value in props do b[key] = value end
	round(b, 12)
	edge(b, INK, 3)
	local lip = make("Frame", b, { Name = "Lip", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 9), BackgroundColor3 = Color3.fromRGB(70, 40, 20), BackgroundTransparency = 0.68 })
	round(lip, 9)
	local caption = text(b, { Name = "Caption", Position = UDim2.fromScale(0.04, 0), Size = UDim2.new(0.92, 0, 1, -8), Text = label, TextSize = 21 })
	return b, caption
end
-- Kulate mosazne okenko
local function porthole(parent: Instance, size: number, props: { [string]: any }): Frame
	local rim = make("Frame", parent, { Size = UDim2.fromOffset(size, size), BackgroundColor3 = BRASS })
	for key, value in props do rim[key] = value end
	circle(rim)
	edge(rim, INK, 3)
	local glass = make("Frame", rim, { Name = "Glass", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -12, 1, -12), BackgroundColor3 = DEEP })
	circle(glass)
	edge(glass, INK, 2)
	return rim
end
local FULL = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.92, 0.92) }
local function creatureView(parent: Instance, model: Model, props: { [string]: any }): ViewportFrame
	return Icons.show(parent, model, Vector3.new(-0.45, 0.3, -1), props)
end
local function call(name: string, argument: any)
	if Hud.call then Hud.call(name, argument) end
end

-- ===== Obrazovka pri hre =====
local hud = make("Frame", gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
local corner = make("Frame", hud, { Size = UDim2.fromOffset(200, 162), BackgroundTransparency = 1 })
local cornerScale = make("UIScale", corner, {})
for _, y in { 40, 98 } do for _, x in { 60, 160 } do
	make("Frame", corner, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(5, 22), BackgroundColor3 = LINE, BorderSizePixel = 0 })
end end
local function tag(y: number, icon: string): TextLabel
	local board = plank(corner, { Position = UDim2.fromOffset(16, y), Size = UDim2.fromOffset(184, 44) })
	Icons.view(board, icon, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 8, 0.5, -1), Size = UDim2.fromOffset(60, 60) })
	return heading(board, { Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -50, 1, -2), TextSize = 25, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })
end
local coins, pearls, basket = tag(0, "coin"), tag(58, "pearl"), tag(116, "basket")
local income = text(coins, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromScale(0.5, 1), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = GOLD, TextSize = 17 })
make("UIStroke", income, { Color = INK, Thickness = 2 })

local side = make("Frame", hud, { Size = UDim2.fromOffset(200, 206), BackgroundTransparency = 1 })
local sideScale = make("UIScale", side, {})
make("UIGridLayout", side, { CellSize = UDim2.fromOffset(92, 98), CellPadding = UDim2.fromOffset(10, 10), FillDirectionMaxCells = 2, SortOrder = Enum.SortOrder.LayoutOrder })
local sideButtons: { { label: TextLabel, name: string, key: string, pad: string } } = {}
local function sideButton(order: number, name: string, icon: string, key: string, pad: string, action: () -> ())
	local b = make("TextButton", side, { Name = name, LayoutOrder = order, Text = "", BackgroundTransparency = 1 })
	local rim = porthole(b, 82, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0) })
	Icons.view(rim, icon, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.44), Size = UDim2.fromOffset(64, 64) })
	local board = plank(b, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromOffset(90, 28) })
	local label = heading(board, { Size = UDim2.fromScale(1, 0.95), TextSize = 17 })
	b.Activated:Connect(action)
	b.MouseButton1Down:Connect(function() rim.BackgroundColor3 = GOLD end)
	b.InputEnded:Connect(function() rim.BackgroundColor3 = BRASS end)
	table.insert(sideButtons, { label = label, name = name, key = key, pad = pad })
end
sideButton(1, "Boat", "boat", "F", "Y", function() call("boat", nil) end)
sideButton(2, "Home", "home", "H", "▼", function() call("home", nil) end)
sideButton(3, "Pets", "paw", "P", "◀", function() Hud.toggle("pets") end)
sideButton(4, "Book", "book", "B", "▲", function() Hud.toggle("book") end)

-- Turbo se ukaze jen na clunu, ktery ho ma
local turbo = make("TextButton", hud, { Name = "Turbo", Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(104, 112), Visible = false })
local turboScale = make("UIScale", turbo, {})
local turboRim = porthole(turbo, 94, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0) })
Icons.view(turboRim, "turbo", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromOffset(76, 76) })
local turboWait = heading(turboRim, { Size = UDim2.fromScale(1, 0.92), TextSize = 40, ZIndex = 3 })
local turboSign = plank(turbo, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromOffset(102, 30) })
table.insert(sideButtons, { label = heading(turboSign, { Size = UDim2.fromScale(1, 0.95), TextSize = 18 }), name = "Turbo", key = "R", pad = "R1" })
Hud.boost = nil :: (() -> ())?
turbo.Activated:Connect(function() if Hud.boost then Hud.boost() end end)
function Hud.setTurbo(show: boolean, on: boolean, wait: number)
	if turbo.Visible ~= show then turbo.Visible = show end
	if not show then return end
	turboRim.BackgroundColor3 = if on then CORAL elseif wait > 0 then SAND else GOLD
	local label = if on or wait <= 0 then "" else tostring(math.ceil(wait))
	if turboWait.Text ~= label then turboWait.Text = label end
end

local goal = make("Frame", hud, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.fromOffset(410, 50), BackgroundColor3 = CREAM })
round(goal, 9)
edge(goal, INK, 3)
for _, x in { 0, 1 } do -- drevene tycky, na kterych platno visi
	local rod = make("Frame", goal, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, 0.5), Size = UDim2.new(0, 12, 1, 14), BackgroundColor3 = WOOD })
	round(rod, 6)
	edge(rod, INK, 3)
end
local goalText = text(goal, { Position = UDim2.fromOffset(58, 2), Size = UDim2.new(1, -72, 1, -4), TextSize = 18 })
local goalIcon: ViewportFrame? = nil
local goalScale = make("UIScale", goal, {})

local toast = heading(gui, { ZIndex = 10, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.2), Size = UDim2.fromOffset(620, 84), TextSize = 32, Visible = false })
local toastStroke = toast:FindFirstChildOfClass("UIStroke") :: UIStroke
toastStroke.Thickness = 3
toast.TextScaled = true -- delsi zprava se zmensi, misto aby se uriznula
make("UITextSizeConstraint", toast, { MaxTextSize = 32, MinTextSize = 16 })
local toastScale = make("UIScale", toast, {})

-- Varovani pred bossem
local danger = make("Frame", hud, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.fromOffset(430, 62), BackgroundColor3 = CORAL, Visible = false, ZIndex = 4 })
round(danger, 9)
edge(danger, INK, 3)
Icons.view(danger, "alert", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.fromOffset(74, 74) })
local dangerText = heading(danger, { Position = UDim2.fromOffset(54, 2), Size = UDim2.new(1, -66, 1, -4), TextSize = 23 })
local dangerScale = make("UIScale", danger, {})
local red = make("Frame", hud, { Position = UDim2.fromOffset(0, -80), Size = UDim2.new(1, 0, 1, 80), BackgroundTransparency = 1, Visible = false })
local redEdge = make("UIStroke", red, { Color = CORAL, Thickness = 14, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
redEdge.BorderStrokePosition = Enum.BorderStrokePosition.Inner

-- ===== Okno =====
local window = make("Frame", gui, { Name = "Window", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 2 })
local shade = make("TextButton", window, { Position = UDim2.fromOffset(0, -100), Size = UDim2.new(1, 0, 1, 200), BackgroundColor3 = Color3.fromRGB(8, 32, 46), BackgroundTransparency = 0.45, Text = "", AutoButtonColor = false, Selectable = false })
local panel = make("Frame", window, { Name = "Panel", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WOOD, Active = true })
round(panel, 20)
edge(panel, INK, 4)
local panelScale = make("UIScale", panel, {})
local canvas = make("Frame", panel, { Position = UDim2.fromOffset(13, 13), Size = UDim2.new(1, -26, 1, -26), BackgroundColor3 = CREAM })
round(canvas, 10)
edge(canvas, INK, 3)
for _, at in { UDim2.new(0, 7, 0, 7), UDim2.new(1, -7, 0, 7), UDim2.new(0, 7, 1, -7), UDim2.new(1, -7, 1, -7) } do -- mosazne cvocky
	local bolt = make("Frame", panel, { AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(16, 16), BackgroundColor3 = BRASS, ZIndex = 2 })
	circle(bolt)
	edge(bolt, INK, 2)
end
local sign = plank(panel, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(380, 60), ZIndex = 3 })
local title = heading(sign, { Size = UDim2.new(1, 0, 1, -2), Position = UDim2.fromOffset(14, 2), TextSize = 34 })
local titleIcon: ViewportFrame? = nil
-- Zavirani: zachranny kruh
local close = make("TextButton", panel, { Name = "Close", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -16, 0, 14), Size = UDim2.fromOffset(66, 66), BackgroundColor3 = CORAL, Text = "", ZIndex = 4 })
circle(close)
edge(close, INK, 3)
for i = 0, 1 do
	make("Frame", close, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = if i == 0 then UDim2.new(1, -2, 0, 16) else UDim2.new(0, 16, 1, -2), BackgroundColor3 = PAPER, BorderSizePixel = 0 })
end
local hole = make("Frame", close, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = CREAM })
circle(hole)
edge(hole, INK, 3)
for _, turn in { 45, -45 } do
	local bar = make("Frame", hole, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(24, 6), Rotation = turn, BackgroundColor3 = INK, BorderSizePixel = 0 })
	round(bar, 3)
end
local list: ScrollingFrame = make("ScrollingFrame", panel, { Position = UDim2.fromOffset(24, 46), Size = UDim2.new(1, -44, 1, -66), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 9, ScrollBarImageColor3 = WOOD, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 2 })
local machine = make("Frame", panel, { Name = "Machine", Position = UDim2.fromOffset(26, 44), Size = UDim2.new(1, -52, 1, -64), BackgroundTransparency = 1, Visible = false, ZIndex = 2 })

local function resize()
	local camera = workspace.CurrentCamera
	if not camera then return end
	local v = camera.ViewportSize
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local base = math.clamp(math.min(v.X / 1050, v.Y / 640), if touch then 0.68 else 0.6, 1.5)
	for _, scale in { cornerScale, sideScale, goalScale, toastScale, dangerScale, turboScale } do scale.Scale = base end
	local chat = game:GetService("TextChatService"):FindFirstChildOfClass("ChatWindowConfiguration")
	if chat then -- na dotyku by chat zakryl penize, proto je dole uprostred
		chat.HorizontalAlignment = if touch then Enum.HorizontalAlignment.Center else Enum.HorizontalAlignment.Left
		chat.VerticalAlignment = if touch then Enum.VerticalAlignment.Bottom else Enum.VerticalAlignment.Top
		chat.HeightScale, chat.WidthScale = if touch then 0.55 else 1, if touch then 0.8 else 1
	end
	if touch then
		turbo.AnchorPoint, turbo.Position = Vector2.new(1, 0.5), UDim2.new(1, -16, 0.5, 14)
		-- vlevo dole je packa a vpravo dole skok, proto vsechno nahore
		corner.AnchorPoint, corner.Position = Vector2.zero, UDim2.new(0, 14, 0, 12)
		side.AnchorPoint, side.Position = Vector2.new(1, 0), UDim2.new(1, -10, 0, 8)
	else
		turbo.AnchorPoint, turbo.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -16)
		-- na pocitaci je vlevo nahore chat a vpravo nahore seznam hracu
		corner.AnchorPoint, corner.Position = Vector2.new(0, 0.5), UDim2.new(0, 14, 0.5, -40 * base)
		side.AnchorPoint, side.Position = Vector2.zero, UDim2.new(0, 14, 0.5, 62 * base)
	end
	local high, wide = v.Y - 58 - 14, v.X - 40
	local s = math.clamp(math.min(high / 550, wide / 720), 0.7, 1.5)
	local h, w = math.min(high / s - 42, 500), math.min(wide / s, 720)
	panelScale.Scale = s
	panel.Size = UDim2.fromOffset(w, h)
	panel.Position = UDim2.new(0.5, 0, 0.5, 16 * s)
end

local function row(order: number, height: number): Frame
	local r = make("Frame", list, { LayoutOrder = order, Size = UDim2.new(1, -20, 0, height), BackgroundColor3 = PAPER })
	round(r, 10)
	edge(r, LINE, 2)
	return r
end
local function well(r: Frame): Frame
	return porthole(r, 72, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0) })
end
local function rowText(r: Frame, main: string, small: string, left: number, right: number)
	text(r, { Position = UDim2.fromOffset(left, 9), Size = UDim2.new(1, -left - right, 0, 28), Text = main, TextSize = 24, TextXAlignment = Enum.TextXAlignment.Left })
	text(r, { Position = UDim2.fromOffset(left, 38), Size = UDim2.new(1, -left - right, 1, -44), Text = small, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = SOFT })
end
local function ribbon(parent: Instance, rarity: number, props: { [string]: any })
	local info = Config.RARITIES[rarity]
	local band = make("Frame", parent, { Size = UDim2.fromOffset(112, 24), BackgroundColor3 = info.color })
	for key, value in props do band[key] = value end
	round(band, 6)
	edge(band, INK, 2)
	local label = text(band, { Size = UDim2.fromScale(1, 1), Text = info.name, TextSize = 16, TextColor3 = Color3.new(1, 1, 1) })
	make("UIStroke", label, { Color = INK, Thickness = 1.8 })
end
-- Tlacitka s cenou se prebarvuji pri kazde zmene penez, okno se kvuli tomu neprekresluje.
local priced: { { button: TextButton, currency: string, price: number } } = {}
local PRICE = { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(150, 56) }
local function recolor()
	for _, item in priced do
		item.button.BackgroundColor3 = if state[item.currency] >= item.price then GOLD else SAND
	end
end
local function sell(r: Frame, currency: string, price: number, action: () -> ())
	local b, caption = button(r, Economy.short(price), GOLD, PRICE)
	b.Name = "Buy"
	Icons.view(b, if currency == "coins" then "coin" else "pearl", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.44, 0), Size = UDim2.fromOffset(42, 42) })
	b.Activated:Connect(action)
	table.insert(priced, { button = b, currency = currency, price = price })
end
local function stamp(r: Frame, label: string, color: Color3) -- jen napis, ne tlacitko
	local mark = make("Frame", r, { AnchorPoint = PRICE.AnchorPoint, Position = PRICE.Position, Size = UDim2.fromOffset(150, 40), BackgroundTransparency = 1, Rotation = -4 })
	round(mark, 8)
	edge(mark, color, 3)
	text(mark, { Size = UDim2.fromScale(1, 1), Text = label, TextColor3 = color, TextSize = 20 })
end

local pages: { [string]: { title: string, icon: string, draw: () -> () } } = {}
local function boatModel(tier: number, fit: { [string]: number }): Model
	local model = BoatModels.build(tier, Economy.fits(tier, fit))
	local root = model.PrimaryPart
	model.PrimaryPart = nil
	if root then root:Destroy() end
	return model
end
local function reaches(tier: number): string
	local zone = 1
	for i in Config.ZONES do if Economy.open(i, tier, state.rebirths) then zone = i end end
	return Config.ZONES[zone].name
end
pages.boats = { title = "Boat Yard", icon = "boat", draw = function()
	for tier, info in Config.BOATS do
		local r = row(tier, 104)
		local fit = state.fit[tier] or {}
		creatureView(porthole(r, 88, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0) }).Glass, boatModel(tier, fit), FULL)
		rowText(r, info.name, `Speed {math.floor(Economy.speed(tier, fit.motor or 0))}   Holds {Economy.capacity(tier, fit.basket or 0)}` .. (if info.friends > 0 then `   Friends {info.friends}` else "") .. `\n{if tier > Economy.bestBoat(state.rebirths) then `Comes after a rebirth` else `Sails to {reaches(tier)}`}`, 110, 176)
		if tier == state.boat then stamp(r, "Sailing", Color3.fromRGB(35, 140, 125))
		elseif tier <= state.owned then
			local b = button(r, "Use", FOAM, PRICE)
			b.Name = "Buy"
			b.Activated:Connect(function() call("useBoat", tier) end)
		elseif tier == state.owned + 1 and tier <= Economy.bestBoat(state.rebirths) then sell(r, "coins", Economy.boatPrice(tier, state.rebirths), function() call("buyBoat", tier) end)
		else
			Icons.view(r, "lock", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -108, 0.5, 0), Size = UDim2.fromOffset(52, 52) })
			text(r, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(92, 40), Text = Economy.short(Economy.boatPrice(tier, state.rebirths)), TextSize = 22, TextColor3 = SOFT })
		end
	end
end }
local function levels(r: Frame, level: number, max: number) -- kolicky ukazuji uroven
	for n = 1, max do
		local pip = make("Frame", r, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 96 + (n - 1) * 22, 1, -10), Size = UDim2.fromOffset(17, 12), BackgroundColor3 = if n <= level then FOAM else CREAM })
		round(pip, 4)
		edge(pip, if n <= level then INK else LINE, 2)
	end
end
local fitting: number? = nil -- ktery clun je prave v dilne
pages.upgrades = { title = "Workshop", icon = "motor", draw = function()
	local tier = math.min(fitting or state.boat, state.owned)
	local info, fit = Config.BOATS[tier], state.fit[tier]
	local bay = row(1, 176)
	bay.BackgroundColor3 = DEEP
	creatureView(bay, boatModel(tier, fit), { Position = UDim2.fromOffset(6, 4), Size = UDim2.new(0.5, 0, 1, -8) })
	heading(bay, { Position = UDim2.new(0.5, 6, 0, 10), Size = UDim2.new(0.5, -16, 0, 34), Text = info.name, TextSize = 28, TextXAlignment = Enum.TextXAlignment.Left })
	text(bay, { Position = UDim2.new(0.5, 6, 0, 46), Size = UDim2.new(0.5, -16, 0, 48), Text = `Speed {math.floor(Economy.speed(tier, fit.motor or 0))}   Holds {Economy.capacity(tier, fit.basket or 0)}\nThese upgrades stay on this boat.`, TextColor3 = CREAM, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left })
	for i = 1, state.owned do
		local b = make("TextButton", bay, { Name = "Pick" .. i, Text = "", BackgroundTransparency = 1, Position = UDim2.new(0.5, 4 + (i - 1) * 62, 1, -72), Size = UDim2.fromOffset(60, 62) })
		local rim = porthole(b, 58, { BackgroundColor3 = if i == tier then CORAL else BRASS })
		creatureView(rim.Glass, boatModel(i, {}), FULL)
		b.Activated:Connect(function()
			fitting = i
			Hud.redraw()
		end)
	end
	local order = 2
	for _, key in Config.FIT_ORDER do
		local max = Economy.fitMax(tier, key)
		if max == 0 then continue end
		local u, level = (Config.FIT :: any)[key], Economy.fitLevel(tier, key, fit[key])
		local price = Economy.fitPrice(tier, key, fit[key] or 0, state.rebirths)
		local r = row(order, 112)
		order += 1
		Icons.view(well(r).Glass, key, FULL)
		rowText(r, u.name, u.text .. (if u.steps then `\n{if price then "Next: " else "Now: "}{u.steps[if price then level + 1 else level]}` else ""), 96, 176)
		levels(r, level, max)
		if not price then stamp(r, "Max", Color3.fromRGB(35, 140, 125))
		else sell(r, "coins", price, function() call("fit", { boat = tier, key = key }) end) end
	end
	local bar = make("Frame", list, { LayoutOrder = order, Size = UDim2.new(1, -20, 0, 38), BackgroundColor3 = WOOD })
	round(bar, 8)
	edge(bar, INK, 2)
	heading(bar, { Size = UDim2.fromScale(1, 1), Text = "For the whole island", TextSize = 22 })
	for i, key in Config.UPGRADE_ORDER do
		local u, level = Config.UPGRADES[key], state.up[key]
		local r = row(order + i, 100)
		Icons.view(well(r).Glass, key, FULL)
		rowText(r, u.name, u.text, 96, 176)
		levels(r, level, Config.MAX_LEVEL)
		if level >= Config.MAX_LEVEL then stamp(r, "Max", Color3.fromRGB(35, 140, 125))
		else sell(r, "coins", Economy.upgradePrice(key, level, state.rebirths), function() call("upgrade", key) end) end
	end
end }
pages.rebirth = { title = "Rebirth", icon = "rebirth", draw = function()
	local price = Economy.rebirthPrice(state.rebirths)
	local opens: string? = nil
	for _, z in Config.ZONES do if z.rebirth == state.rebirths + 1 then opens = `And a new sea opens: {z.name}! You get there with the {Config.BOATS[z.boat].name}.` end end
	local lose = row(1, 92)
	Icons.view(well(lose).Glass, "boat", FULL)
	rowText(lose, `Start again with the {Config.BOATS[Economy.voyage(state.rebirths + 1).boat].name}`, "Coins, pearls and boat upgrades go back to zero. New boats and upgrades cost more.", 96, 16)
	local keep = row(2, 92)
	Icons.view(well(keep).Glass, "paw", FULL)
	rowText(keep, "Keep your friends", if Economy.penSlots(0, state.rebirths + 1) > Economy.penSlots(0, state.rebirths) then "All pets, your pen and your Discovery Book stay. The pen gets 1 more place." else "All pets, your pen size and your Discovery Book stay with you.", 96, 16)
	local gain = row(3, 92)
	Icons.view(well(gain).Glass, "luck", FULL)
	rowText(gain, "Earn 50% more forever", opens or `More pearls, more coins and a bit more luck. Rebirths so far: {state.rebirths}`, 96, 16)
	local b = row(4, 92)
	Icons.view(well(b).Glass, "rebirth", FULL)
	rowText(b, if confirmRebirth then "Are you sure?" else "Ready for a new voyage?", if confirmRebirth then "Press the button again to start over." else "Drop off your creatures first.", 96, 176)
	sell(b, "coins", price, function()
		local best = Economy.bestBoat(state.rebirths)
		if state.owned < best then
			Hud.toast(`Get the {Config.BOATS[best].name} first.`, nil)
		elseif state.coins < price then
			Hud.toast("You don't have enough coins yet.", nil)
		elseif confirmRebirth then
			confirmRebirth = false
			call("rebirth", state.rebirths)
		else
			confirmRebirth = true
			Hud.redraw()
		end
	end)
end }
pages.pets = { title = "My Pets", icon = "paw", draw = function()
	local slots, used = Economy.penSlots(state.up.pen, state.rebirths), Economy.total(state.placed)
	local head = row(1, 92)
	Icons.view(well(head).Glass, "pen", FULL)
	rowText(head, `Pen {used} / {slots}`, `Your pets make {Economy.short(Economy.income(state.placed, state.rebirths))} coins every second.`, 96, 176)
	if next(state.pets) == nil then
		local r = row(2, 92)
		Icons.view(well(r).Glass, "eggs", FULL)
		rowText(r, "No pets yet", "Spin the Egg Machine on the island. It takes pearls.", 96, 16)
	else
		local b = button(head, "Place best", FOAM, PRICE)
		b.Name = "Buy"
		b.Activated:Connect(function() call("best", nil) end)
	end
	local ids = {}
	for id in state.pets do table.insert(ids, id) end
	table.sort(ids, function(a, b)
		local x, y = Economy.petRate(a), Economy.petRate(b)
		return if x == y then a < b else x > y
	end)
	for i, id in ids do
		local egg, rarity = Economy.parsePet(id)
		if not egg or not rarity then continue end
		local owned, inside = state.pets[id], state.placed[id] or 0
		local r = row(i + 2, 92)
		local rim = well(r)
		rim.BackgroundColor3 = Config.RARITIES[rarity].color
		creatureView(rim.Glass, Looks.make(id, egg, rarity), FULL)
		text(r, { Position = UDim2.fromOffset(96, 6), Size = UDim2.new(1, -396, 0, 28), Text = Config.EGGS[egg].pets[rarity], TextSize = 21, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
		ribbon(r, rarity, { Position = UDim2.fromOffset(96, 35) })
		text(r, { Position = UDim2.fromOffset(96, 63), Size = UDim2.new(1, -396, 0, 22), Text = `+{Economy.short(Economy.petRate(id))}/s   In pen {inside} of {owned}`, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = SOFT })
		local function small(offset: number, name: string, color: Color3, enabled: boolean, action: () -> ()): (TextButton, TextLabel)
			local b, caption = button(r, name, if enabled then color else SAND, { Name = name, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, offset, 0.5, 0), Size = UDim2.fromOffset(86, 56) })
			caption.TextSize = 18
			b.Activated:Connect(action)
			return b, caption
		end
		small(-206, "Place", FOAM, inside < owned and used < slots, function() call("place", id) end)
		small(-110, "Take", GOLD, inside > 0, function() call("take", id) end)
		local b, caption = small(-14, "Sell", Color3.fromRGB(255, 176, 150), inside < owned, function() call("sellPet", id) end)
		caption.Size = UDim2.fromScale(0.92, 0.45)
		text(b, { Position = UDim2.fromOffset(34, 22), Size = UDim2.new(1, -38, 0, 24), Text = Economy.short(Economy.petSell(id)), TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left })
		Icons.view(b, "pearl", { Position = UDim2.fromOffset(8, 22), Size = UDim2.fromOffset(24, 24) })
	end
end }
pages.book = { title = "Discovery Book", icon = "book", draw = function()
	local total, order = 0, 2
	local odds = Economy.odds(Economy.luck(state.up.luck, state.rebirths))
	for _ in state.book do total += 1 end
	local r = row(1, 92)
	Icons.view(well(r).Glass, "book", FULL)
	rowText(r, `Found {total} of {#Config.ZONES * #Config.RARITIES}`, `Each new kind gives you 2% more pearls. Now +{total * 2}%.`, 96, 16)
	for zone, z in Config.ZONES do
		local bar = make("Frame", list, { LayoutOrder = order, Size = UDim2.new(1, -20, 0, 40), BackgroundColor3 = DEEP })
		round(bar, 8)
		edge(bar, INK, 2)
		heading(bar, { Size = UDim2.fromScale(1, 1), Text = z.name, TextSize = 24, TextColor3 = z.color:Lerp(Color3.new(1, 1, 1), 0.35) })
		local grid = make("Frame", list, { LayoutOrder = order + 1, Size = UDim2.new(1, -20, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
		make("UIGridLayout", grid, { CellSize = UDim2.new(1 / 3, -8, 0, 172), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder })
		for rarity, info in Config.RARITIES do
			local id = Economy.id(zone, rarity)
			local n = state.book[id]
			-- TextButton, aby se dalo listovat i ovladacem
			local card = make("TextButton", grid, { LayoutOrder = rarity, Text = "", BackgroundColor3 = PAPER, AutoButtonColor = false })
			round(card, 10)
			edge(card, LINE, 2)
			local rim = porthole(card, 82, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), BackgroundColor3 = if n then info.color else SAND })
			local view = creatureView(rim.Glass, Looks.make(id, zone, rarity), FULL)
			if not n then view.ImageColor3, view.ImageTransparency = Color3.new(), 0.45 end -- neobjevene je jen stin
			text(card, { Position = UDim2.fromOffset(4, 92), Size = UDim2.new(1, -8, 0, 24), Text = if n then (Config.NAMES :: any)[zone][rarity] else "Not found yet", TextSize = 18, TextColor3 = if n then INK else SOFT })
			ribbon(card, rarity, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 118) })
			text(card, { Position = UDim2.fromOffset(4, 145), Size = UDim2.new(1, -8, 0, 22), Text = `{string.format("%.1f", odds[rarity])}% chance` .. (if n then `   {n}x` else ""), TextSize = 15, TextColor3 = SOFT })
		end
		order += 2
	end
end }
pages.eggs = { title = Config.EGGS[1].name, icon = "eggs", draw = function() end }

-- ===== Tocici automat =====
local chosen, spinning = 1, false
local tabs: { { b: TextButton, stroke: UIStroke } } = {}
local oddsRows: { { name: TextLabel, chance: TextLabel, rate: TextLabel } } = {}
for i, egg in Config.EGGS do
	local b = button(machine, "", PAPER, { Name = "Tab", LayoutOrder = i, Position = UDim2.new((i - 1) / #Config.EGGS, 2, 0, 0), Size = UDim2.new(1 / #Config.EGGS, -8, 0, 62) })
	Icons.show(b, Icons.egg(egg.color), Vector3.new(0.2, 0.2, 1), { Position = UDim2.fromOffset(1, 6), Size = UDim2.fromOffset(42, 42) })
	Icons.view(b, "pearl", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 20, 0, 3), Size = UDim2.fromOffset(26, 26) })
	text(b, { Position = UDim2.fromOffset(38, 28), Size = UDim2.new(1, -38, 0, 24), Text = Economy.short(egg.price), TextSize = 17 })
	b.Activated:Connect(function()
		if spinning then return end
		chosen = i
		pages.eggs.title = egg.name
		Hud.redraw()
	end)
	tabs[i] = { b = b, stroke = b:FindFirstChildOfClass("UIStroke") :: UIStroke }
end
local drum = make("Frame", machine, { Position = UDim2.fromOffset(2, 74), Size = UDim2.new(1, -8, 0.36, 0), BackgroundColor3 = BRASS })
round(drum, 14)
edge(drum, INK, 3)
local reel: ViewportFrame = make("ViewportFrame", drum, { Position = UDim2.fromOffset(9, 9), Size = UDim2.new(1, -18, 1, -18), BackgroundColor3 = DEEP, Ambient = Color3.fromRGB(175, 175, 185), LightColor = Color3.fromRGB(255, 250, 235), LightDirection = Vector3.new(-0.5, -1, -1) })
round(reel, 8)
edge(reel, INK, 3)
for i = 0, 1 do -- sipky ukazuji na vyhru
	local arrow = make("Frame", drum, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, i, if i == 0 then 6 else -6), Size = UDim2.fromOffset(24, 24), Rotation = 45, BackgroundColor3 = CORAL, ZIndex = 3 })
	round(arrow, 4)
	edge(arrow, INK, 3)
end
local reelCamera = Instance.new("Camera")
reelCamera.FieldOfView = 20
reelCamera.Parent, reel.CurrentCamera = reel, reelCamera
local STEP, WIN = 2.5, 30
local eggs: { Model } = {}
local function aim(x: number)
	reelCamera.CFrame = CFrame.lookAt(Vector3.new(x, 0.35, 7.2), Vector3.new(x, 0.02, 0))
end
local known: { [string]: number }? = nil
local function fill(win: number?)
	for _, egg in eggs do egg:Destroy() end
	table.clear(eggs)
	local random = Random.new()
	local odds = Economy.odds(1)
	for i = 0, WIN + 6 do
		-- michame poctive podle sanci, jen vyherni misto je dane serverem
		local pick, rarity = random:NextNumber() * 100, 1
		for r, chance in odds do
			pick -= chance
			if pick < 0 then rarity = r break end
		end
		if win and i == WIN then rarity = win end
		if not win and i <= 6 then rarity = i % 6 + 1 end
		local model = Icons.egg(Config.RARITIES[rarity].color)
		model:PivotTo(CFrame.new(i * STEP, 0, 0) * CFrame.Angles(0, 0, if i % 2 == 0 then 0.12 else -0.12))
		model.Parent = reel
		eggs[i + 1] = model
	end
end
local oddsBox = make("Frame", machine, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 2, 1, 0), Size = UDim2.new(1, -190, 0.64, -90), BackgroundTransparency = 1 })
make("UIGridLayout", oddsBox, { CellSize = UDim2.new(1 / 3, -7, 0.5, -4), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder })
for rarity, info in Config.RARITIES do
	local card = make("Frame", oddsBox, { LayoutOrder = rarity, BackgroundColor3 = PAPER })
	round(card, 8)
	edge(card, INK, 2)
	local stripe = make("Frame", card, { Size = UDim2.new(0, 14, 1, 0), BackgroundColor3 = info.color })
	round(stripe, 7)
	oddsRows[rarity] = {
		name = text(card, { Position = UDim2.new(0, 20, 0.04, 0), Size = UDim2.new(1, -24, 0.3, 0), TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = info.color:Lerp(INK, 0.5) }),
		chance = text(card, { Position = UDim2.new(0, 20, 0.34, 0), Size = UDim2.new(1, -24, 0.34, 0), TextSize = 22, TextXAlignment = Enum.TextXAlignment.Left }),
		rate = text(card, { Position = UDim2.new(0, 20, 0.68, 0), Size = UDim2.new(1, -24, 0.28, 0), TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = SOFT }),
	}
end
local spin, spinText = button(machine, "", GOLD, { Name = "Spin", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -6, 1, 0), Size = UDim2.new(0, 168, 0.64, -90) })
spinText.Visible = false
heading(spin, { Position = UDim2.fromScale(0, 0.06), Size = UDim2.fromScale(1, 0.45), Text = "SPIN!", TextSize = 40, TextColor3 = Color3.new(1, 1, 1) })
Icons.view(spin, "pearl", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.42, 0, 0.66, 0), Size = UDim2.fromOffset(40, 40) })
local spinPrice = text(spin, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.45, 0, 0.66, 0), Size = UDim2.fromScale(0.5, 0.3), TextSize = 25, TextXAlignment = Enum.TextXAlignment.Left })
spin.Activated:Connect(function()
	if spinning or not state then return end
	if state.pearls < Config.EGGS[chosen].price then
		Hud.toast("You need more pearls.\nCatch creatures at sea!", nil)
		return
	end
	known = table.clone(state.pets) -- vyhru neprozradit driv, nez se automat zastavi
	call("hatch", chosen)
end)
function Hud.hatchFailed()
	known = nil
end
local function drawMachine()
	local mine = known or state.pets
	local egg = Config.EGGS[chosen]
	local odds = Economy.odds(Economy.luck(state.up.luck, state.rebirths))
	for i, item in tabs do
		item.b.BackgroundColor3 = if i == chosen then Config.EGGS[i].color:Lerp(Color3.new(1, 1, 1), 0.35) else PAPER
		item.stroke.Thickness = if i == chosen then 5 else 2
	end
	for rarity, item in oddsRows do
		local id = Economy.petId(chosen, rarity)
		item.name.Text = if (mine[id] or 0) > 0 then egg.pets[rarity] else Config.RARITIES[rarity].name
		item.chance.Text = string.format("%.1f%%", odds[rarity])
		item.rate.Text = `+{Economy.short(Economy.petRate(id))} {if Economy.petRate(id) == 1 then "coin" else "coins"}/s`
	end
	spinPrice.Text = Economy.short(egg.price)
	spin.BackgroundColor3 = if state.pearls >= egg.price and not spinning then GOLD else SAND
end

function Hud.redraw()
	local page = openName and pages[openName]
	if not page or not state then return end
	local onMachine = openName == "eggs"
	list.Visible, machine.Visible = not onMachine, onMachine
	if title.Text ~= page.title then
		title.Text = page.title
		if titleIcon then titleIcon:Destroy() end
		titleIcon = Icons.view(sign, page.icon, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 14, 0.5, -4), Size = UDim2.fromOffset(84, 84) })
	end
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	if onMachine then
		drawMachine()
		if pad and not GuiService.SelectedObject then GuiService.SelectedObject = spin end
		return
	end
	local selected = GuiService.SelectedObject
	local wanted = selected and selected.Name
	local index = selected and selected:IsDescendantOf(list) and selected.Parent and (selected.Parent :: any).LayoutOrder
	local scroll = list.CanvasPosition
	list:ClearAllChildren()
	table.clear(priced)
	make("UIListLayout", list, { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder })
	make("UIPadding", list, { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8) })
	page.draw()
	recolor()
	list.CanvasPosition = scroll
	if pad then
		local pick: GuiObject = close
		for _, child in list:GetDescendants() do
			if child:IsA("GuiButton") and (not index or (child.Parent :: any).LayoutOrder == index) then
				if pick == close or child.Name == wanted then pick = child end
				if not index then break end
			end
		end
		GuiService.SelectedObject = pick
	end
end

function Hud.close()
	openName, confirmRebirth = nil, false
	window.Visible, hud.Visible = false, true
	list:ClearAllChildren() -- zavrene okno nic nekresli
	GuiService.SelectedObject = nil
end
function Hud.isOpen(): boolean
	return openName ~= nil
end
function Hud.open(name: string)
	if not pages[name] or not state then return end
	openName, confirmRebirth, fitting = name, false, nil
	window.Visible, hud.Visible = true, false
	list.CanvasPosition = Vector2.zero
	GuiService.SelectedObject = nil
	if name == "eggs" and not spinning then
		if #eggs == 0 then fill(nil) end
		aim(3 * STEP)
	end
	Hud.redraw()
end
function Hud.toggle(name: string)
	if openName == name then Hud.close() else Hud.open(name) end
end

local toastId = 0
local fades: { Tween } = {}
function Hud.toast(message: string, color: Color3?)
	toastId += 1
	local id = toastId
	for _, fade in fades do fade:Cancel() end
	table.clear(fades)
	toast.Text, toast.TextColor3 = message, color or CREAM
	toast.TextTransparency, toastStroke.Transparency, toast.Visible = 0, 0, true
	task.delay(2.6, function()
		if id ~= toastId then return end
		fades = { TweenService:Create(toast, TweenInfo.new(0.4), { TextTransparency = 1 }), TweenService:Create(toastStroke, TweenInfo.new(0.4), { Transparency = 1 }) }
		for _, fade in fades do fade:Play() end
	end)
end

local shownIcon = ""
function Hud.setGoal(message: string, icon: string?)
	goalText.Text = message
	local want = icon or "boat"
	if want ~= shownIcon then
		shownIcon = want
		if goalIcon then goalIcon:Destroy() end
		goalIcon = Icons.view(goal, want, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 34, 0.5, 0), Size = UDim2.fromOffset(46, 46) })
	end
end

function Hud.setDanger(message: string?)
	danger.Visible, red.Visible, goal.Visible = message ~= nil, message ~= nil, message == nil
	if message then
		dangerText.Text = message
		redEdge.Transparency = 0.45 + math.sin(os.clock() * 7) * 0.25
	end
end

local function showCoins()
	local perSecond = Economy.income(state.placed, state.rebirths)
	coins.Text = Economy.short(state.coins)
	income.Text = if perSecond > 0 then `+{Economy.short(perSecond)}/s` else ""
end
local function flash(label: TextLabel)
	label.TextColor3 = GOLD
	TweenService:Create(label, TweenInfo.new(0.8), { TextColor3 = CREAM }):Play()
end
function Hud.setCoins(amount: number)
	if not state then return end
	state.coins = amount
	showCoins()
	recolor()
end
function Hud.setState(s: any)
	local before = state
	state = s
	local capacity = Economy.capacity(s.boat, s.up.basket)
	showCoins()
	pearls.Text = Economy.short(s.pearls)
	basket.Text = `{#s.basket} / {capacity}`
	;(basket.Parent :: Frame).BackgroundColor3 = if #s.basket >= capacity then CORAL else WOOD
	if before and s.pearls > before.pearls then flash(pearls) end
	Hud.redraw()
end

-- Vyliknuti: vajicko se klepe, pak se ukaze mazlicek. Tuknutim se zavre.
local hatchId = 0
local stage = make("TextButton", gui, { Name = "Stage", ZIndex = 5, Position = UDim2.fromOffset(0, -100), Size = UDim2.new(1, 0, 1, 200), BackgroundColor3 = Color3.fromRGB(8, 32, 46), BackgroundTransparency = 0.15, Text = "", AutoButtonColor = false, Visible = false, Selectable = false })
local show = make("Frame", stage, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(420, 430), BackgroundTransparency = 1 })
local showScale = make("UIScale", show, {})
local frame = porthole(show, 270, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0) })
local petBoard = plank(show, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 288), Size = UDim2.fromOffset(400, 58) })
local petName = heading(petBoard, { Size = UDim2.new(1, 0, 1, -2), TextSize = 32 })
local petInfo = heading(show, { Position = UDim2.fromOffset(0, 352), Size = UDim2.new(1, 0, 0, 64), TextSize = 25 })
stage.Activated:Connect(function()
	hatchId += 1
	stage.Visible = false
end)

local function reveal(id: string, egg: number, rarity: number)
	hatchId += 1
	local mine = hatchId
	local info = Config.RARITIES[rarity]
	local glass = frame:FindFirstChild("Glass") :: Frame
	for _, old in glass:GetChildren() do if old:IsA("ViewportFrame") then old:Destroy() end end
	petBoard.Visible, petInfo.Text, frame.BackgroundColor3, stage.Visible = false, "", BRASS, true
	showScale.Scale = panelScale.Scale
	local shell = Icons.show(glass, Icons.egg(info.color), Vector3.new(0.1, 0.1, 1), FULL)
	local start = os.clock()
	while os.clock() - start < 0.8 do
		shell.Rotation = math.sin((os.clock() - start) * 32) * 16 * (os.clock() - start)
		task.wait()
		if mine ~= hatchId then return end
	end
	shell:Destroy()
	local model = Looks.make(id, egg, rarity)
	local view = creatureView(glass, model, FULL)
	local center = model:GetBoundingBox()
	local camera = view.CurrentCamera :: Camera
	local reach = (camera.CFrame.Position - center.Position).Magnitude
	frame.BackgroundColor3 = info.color
	Sounds.play("chime")
	if rarity >= 4 then Sounds.play("great") end
	petBoard.Visible, petName.Text = true, Config.EGGS[egg].pets[rarity]
	petInfo.Text, petInfo.TextColor3 = `{info.name}\n+{Economy.short(Economy.petRate(id))} {if Economy.petRate(id) == 1 then "coin" else "coins"} every second`, info.color:Lerp(Color3.new(1, 1, 1), 0.25)
	local shown = os.clock()
	while mine == hatchId and os.clock() - shown < 2.8 do
		local angle = math.pi + math.sin((os.clock() - shown) * 1.8) * 0.6
		camera.CFrame = CFrame.lookAt(center.Position + Vector3.new(math.sin(angle), 0.25, math.cos(angle)).Unit * reach, center.Position)
		task.wait()
	end
	if mine == hatchId then stage.Visible = false end
	view:Destroy()
end

-- Server uz rozhodl, valec jen dojede na spravne vajicko.
function Hud.hatch(id: string)
	local egg, rarity = Economy.parsePet(id)
	if not egg or not rarity or spinning then return end
	spinning = true
	if openName == "eggs" then
		Hud.redraw()
		fill(rarity)
		local start, last, passed = os.clock(), 3 * STEP, 3
		while os.clock() - start < 2.6 and openName == "eggs" do
			local t = (os.clock() - start) / 2.6
			local x = last + (WIN * STEP - last) * (1 - (1 - t) ^ 3.2)
			aim(x)
			if math.floor(x / STEP + 0.5) ~= passed then
				passed = math.floor(x / STEP + 0.5)
				Sounds.play("tick", 1.2)
			end
			RunService.RenderStepped:Wait()
		end
		aim(WIN * STEP)
		task.wait(0.35)
	end
	reveal(id, egg, rarity)
	spinning, known = false, nil
	Hud.redraw()
end

local function clicks(item: Instance)
	if item:IsA("GuiButton") and item ~= stage and item ~= shade then
		item.Activated:Connect(function() Sounds.play("click") end)
	end
end
function Hud.start()
	for _, item in gui:GetDescendants() do clicks(item) end
	gui.DescendantAdded:Connect(clicks)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	close.Activated:Connect(Hud.close)
	shade.Activated:Connect(function(input)
		-- Roblox posle klik i skrz okno, proto se zavira jen pri kliknuti mimo nej
		local at, from, size = input.Position, panel.AbsolutePosition, panel.AbsoluteSize
		if at.X >= from.X and at.X <= from.X + size.X and at.Y >= from.Y - 30 and at.Y <= from.Y + size.Y then return end
		Hud.close()
	end)
	local function watch()
		local camera = workspace.CurrentCamera
		if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) end
		resize()
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watch)
	watch()
	local function labels()
		local input = UserInputService.PreferredInput
		for _, b in sideButtons do
			local hint = if input == Enum.PreferredInput.Gamepad then ` {b.pad}` elseif input == Enum.PreferredInput.Touch then "" else ` [{b.key}]`
			b.label.Text = b.name .. hint
		end
		resize()
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(labels)
	labels()
end

return Hud
