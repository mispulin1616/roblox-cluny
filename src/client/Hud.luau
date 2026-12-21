--!strict
-- Cela obrazovka hry: mince, kosik, ukol, tlacitka a okna obchodu.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Economy = require(Shared.Economy)

local Hud = {}
Hud.call = nil :: ((string, any) -> ())?
local NAVY, PANEL, CARD = Color3.fromRGB(22, 45, 80), Color3.fromRGB(235, 248, 255), Color3.new(1, 1, 1)
local GREEN, GREY, GOLD, BLUE = Color3.fromRGB(60, 190, 95), Color3.fromRGB(150, 160, 175), Color3.fromRGB(255, 200, 60), Color3.fromRGB(45, 140, 230)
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
local function text(parent: Instance, props: { [string]: any }): TextLabel
	local label = make("TextLabel", parent, { BackgroundTransparency = 1, Font = Enum.Font.BuilderSansExtraBold, TextColor3 = NAVY, TextSize = 20, TextWrapped = true })
	for key, value in props do label[key] = value end
	return label
end
local function button(parent: Instance, props: { [string]: any }): TextButton
	local b = make("TextButton", parent, { Font = Enum.Font.BuilderSansExtraBold, TextColor3 = Color3.new(1, 1, 1), TextSize = 20, BackgroundColor3 = GREEN, AutoButtonColor = true, TextWrapped = true })
	for key, value in props do b[key] = value end
	round(b, 14)
	return b
end

local hud = make("Frame", gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
local corner = make("Frame", hud, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.4, 0), Size = UDim2.fromOffset(200, 104), BackgroundTransparency = 1 })
local cornerScale = make("UIScale", corner, {})
local function pill(y: number): TextLabel
	local label = text(corner, { Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(200, 46), BackgroundTransparency = 0.1, BackgroundColor3 = NAVY, TextColor3 = Color3.new(1, 1, 1), TextSize = 26 })
	round(label, 23)
	return label
end
local coins, basket = pill(0), pill(54)

local goal = text(hud, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(400, 48), BackgroundTransparency = 0.1, BackgroundColor3 = PANEL, TextSize = 20 })
round(goal, 20)
local goalScale = make("UIScale", goal, {})
local toast = text(gui, { ZIndex = 10, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.2), Size = UDim2.fromOffset(520, 80), TextSize = 30, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0, TextStrokeColor3 = NAVY, Visible = false })
local toastScale = make("UIScale", toast, {})

local side = make("Frame", hud, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.4, 0), Size = UDim2.fromOffset(84, 270), BackgroundTransparency = 1 })
local sideScale = make("UIScale", side, {})
make("UIListLayout", side, { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
local sideButtons: { { button: TextButton, label: string, key: string, pad: string } } = {}
local function sideButton(order: number, label: string, key: string, pad: string, color: Color3, action: () -> ())
	local b = button(side, { LayoutOrder = order, Size = UDim2.fromOffset(84, 82), BackgroundColor3 = color, TextSize = 19, Name = label })
	b.Activated:Connect(action)
	table.insert(sideButtons, { button = b, label = label, key = key, pad = pad })
end
local function call(name: string, argument: any)
	if Hud.call then Hud.call(name, argument) end
end
sideButton(1, "🚤\nBoat", "F", "Y", BLUE, function() call("boat", nil) end)
sideButton(2, "📖\nBook", "B", "▲", Color3.fromRGB(150, 90, 220), function() Hud.toggle("book") end)
sideButton(3, "🏠\nHome", "H", "▼", Color3.fromRGB(240, 130, 60), function() call("home", nil) end)

local shade = make("TextButton", gui, { Position = UDim2.fromOffset(0, -100), Size = UDim2.new(1, 0, 1, 200), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.55, Text = "", AutoButtonColor = false, Visible = false, Selectable = false })
local panel = make("Frame", shade, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(660, 480), BackgroundColor3 = PANEL, Active = true })
round(panel, 24)
local panelScale = make("UIScale", panel, {})
local title = text(panel, { Position = UDim2.fromOffset(24, 10), Size = UDim2.new(1, -110, 0, 50), TextSize = 32, TextXAlignment = Enum.TextXAlignment.Left })
local close = button(panel, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 12), Size = UDim2.fromOffset(52, 48), Text = "X", TextSize = 28, BackgroundColor3 = Color3.fromRGB(235, 80, 80) })
local list: ScrollingFrame = make("ScrollingFrame", panel, { Position = UDim2.fromOffset(18, 68), Size = UDim2.new(1, -36, 1, -84), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 10, ScrollBarImageColor3 = NAVY, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y })

local function resize()
	local camera = workspace.CurrentCamera
	if not camera then return end
	local v = camera.ViewportSize
	local base = math.clamp(math.min(v.X / 1050, v.Y / 640), 0.62, 1.5)
	cornerScale.Scale, sideScale.Scale, goalScale.Scale, toastScale.Scale = base, base, base, base
	panelScale.Scale = math.clamp(math.min((v.X - 20) / 660, (v.Y - 70) / 480), 0.45, 1.5)
end

local function row(order: number, height: number): Frame
	local r = make("Frame", list, { LayoutOrder = order, Size = UDim2.new(1, -14, 0, height), BackgroundColor3 = CARD })
	round(r, 16)
	return r
end
local function rowText(r: Frame, main: string, small: string, width: number)
	text(r, { Position = UDim2.fromOffset(16, 6), Size = UDim2.new(1, -width, 0, 32), Text = main, TextSize = 23, TextXAlignment = Enum.TextXAlignment.Left })
	text(r, { Position = UDim2.fromOffset(16, 38), Size = UDim2.new(1, -width, 1, -42), Text = small, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = Color3.fromRGB(75, 95, 125) })
end
local function buy(r: Frame, label: string, enabled: boolean, action: (() -> ())?)
	local b = button(r, { Name = "Buy", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(160, 54), Text = label, BackgroundColor3 = if enabled then GREEN else GREY })
	if action then b.Activated:Connect(action) end
end

local pages: { [string]: { title: string, draw: () -> () } } = {}
pages.boats = { title = "🚤 Boats", draw = function()
	for tier, info in Config.BOATS do
		local r = row(tier, 88)
		local zone = 1
		for i, z in Config.ZONES do if tier >= z.boat then zone = i end end
		rowText(r, info.name, `Speed {info.speed}   Basket {info.basket}   Reaches: {Config.ZONES[zone].name}`, 200)
		if tier < state.boat then buy(r, "Owned", false, nil)
		elseif tier == state.boat then buy(r, "Your boat", false, nil)
		elseif tier == state.boat + 1 then buy(r, `💰 {Economy.short(info.price)}`, state.coins >= info.price, function() call("buyBoat", tier) end)
		else buy(r, `🔒 {Economy.short(info.price)}`, false, nil) end
	end
end }
pages.upgrades = { title = "🔧 Upgrades", draw = function()
	for i, key in Config.UPGRADE_ORDER do
		local u, level = Config.UPGRADES[key], state.up[key]
		local r = row(i, 88)
		rowText(r, `{u.icon} {u.name}   {level}/{Config.MAX_LEVEL}`, u.text, 200)
		if level >= Config.MAX_LEVEL then buy(r, "Max", false, nil)
		else
			local price = Economy.upgradePrice(key, level)
			buy(r, `💰 {Economy.short(price)}`, state.coins >= price, function() call("upgrade", key) end)
		end
	end
end }
pages.rebirth = { title = "🌟 Rebirth", draw = function()
	local price = Economy.rebirthPrice(state.rebirths)
	local r = row(1, 150)
	rowText(r, `Rebirths: {state.rebirths}`, "You start again with the Raft, no coins and no upgrades. You keep your Discovery Book. You get 50% more coins and a bit more luck forever.", 30)
	local b = row(2, 88)
	rowText(b, `Price: 💰 {Economy.short(price)}`, `You have {Economy.short(state.coins)} coins`, 200)
	local enough = state.coins >= price
	buy(b, if confirmRebirth and enough then "Are you sure?" else "Rebirth", enough, function()
		if not enough then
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
pages.book = { title = "📖 Discovery Book", draw = function()
	local total, order = 0, 2
	local odds = Economy.odds(Economy.luck(state.up.luck, state.rebirths))
	for _ in state.book do total += 1 end
	local r = row(1, 88)
	rowText(r, `Discovered {total} of {#Config.ZONES * #Config.RARITIES}`, `Each kind gives you 2% more coins. Now +{total * 2}%.`, 30)
	for zone, z in Config.ZONES do
		text(list, { LayoutOrder = order, Size = UDim2.new(1, -14, 0, 34), Text = z.name, TextSize = 24, TextXAlignment = Enum.TextXAlignment.Left })
		local grid = make("Frame", list, { LayoutOrder = order + 1, Size = UDim2.new(1, -14, 0, 216), BackgroundTransparency = 1 })
		make("UIGridLayout", grid, { CellSize = UDim2.fromOffset(194, 102), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder })
		for rarity, info in Config.RARITIES do
			local n = state.book[Economy.id(zone, rarity)]
			-- TextButton, aby se dalo listovat i ovladacem
			local card = button(grid, { LayoutOrder = rarity, Text = "", BackgroundColor3 = if n then CARD else Color3.fromRGB(205, 215, 228), AutoButtonColor = false })
			make("UIStroke", card, { Color = info.color, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
			text(card, { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 38), Text = if n then (Config.NAMES :: any)[zone][rarity] else "???", TextSize = 18 })
			text(card, { Position = UDim2.fromOffset(4, 42), Size = UDim2.new(1, -8, 0, 24), Text = `{string.rep("★", rarity)} {info.name}`, TextSize = 15 })
			text(card, { Position = UDim2.fromOffset(4, 68), Size = UDim2.new(1, -8, 0, 26), Text = `Chance {string.format("%.1f", odds[rarity])}%` .. (if n then `   {n}x` else ""), TextSize = 15, TextColor3 = Color3.fromRGB(75, 95, 125) })
		end
		order += 2
	end
end }

function Hud.redraw()
	local page = openName and pages[openName]
	if not page or not state then return end
	local selected = GuiService.SelectedObject
	local index = selected and selected:IsDescendantOf(list) and selected.Parent and (selected.Parent :: any).LayoutOrder
	local scroll = list.CanvasPosition
	list:ClearAllChildren()
	make("UIListLayout", list, { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder })
	make("UIPadding", list, { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8) })
	title.Text = page.title
	page.draw()
	list.CanvasPosition = scroll
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		local pick: GuiObject = close
		for _, child in list:GetDescendants() do
			if child:IsA("GuiButton") and (not index or (child.Parent :: any).LayoutOrder == index) then
				pick = child
				break
			end
		end
		GuiService.SelectedObject = pick
	end
end

function Hud.close()
	openName, confirmRebirth = nil, false
	shade.Visible = false
	GuiService.SelectedObject = nil
end
function Hud.isOpen(): boolean
	return openName ~= nil
end
function Hud.open(name: string)
	if not pages[name] or not state then return end
	openName, confirmRebirth = name, false
	shade.Visible = true
	list.CanvasPosition = Vector2.zero
	GuiService.SelectedObject = nil
	Hud.redraw()
end
function Hud.toggle(name: string)
	if openName == name then Hud.close() else Hud.open(name) end
end

local toastId = 0
local fade: Tween? = nil
function Hud.toast(message: string, color: Color3?)
	toastId += 1
	local id = toastId
	if fade then fade:Cancel() end
	toast.Text, toast.TextColor3 = message, color or Color3.new(1, 1, 1)
	toast.TextTransparency, toast.TextStrokeTransparency, toast.Visible = 0, 0, true
	task.delay(2.6, function()
		if id ~= toastId then return end
		fade = TweenService:Create(toast, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 })
		;(fade :: Tween):Play()
	end)
end

function Hud.setGoal(message: string)
	goal.Text = message
end

function Hud.setState(s: any)
	local before = state
	state = s
	local capacity = Economy.capacity(s.boat, s.up.basket)
	coins.Text = `💰 {Economy.short(s.coins)}`
	basket.Text = `🧺 {#s.basket} / {capacity}`
	basket.BackgroundColor3 = if #s.basket >= capacity then Color3.fromRGB(225, 95, 55) else NAVY
	if before and s.coins > before.coins then
		coins.TextColor3 = GOLD
		TweenService:Create(coins, TweenInfo.new(0.8), { TextColor3 = Color3.new(1, 1, 1) }):Play()
	end
	Hud.redraw()
end

function Hud.start()
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	close.Activated:Connect(Hud.close)
	shade.Activated:Connect(Hud.close)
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
			local hint = if input == Enum.PreferredInput.Gamepad then ` [{b.pad}]` elseif input == Enum.PreferredInput.Touch then "" else ` [{b.key}]`
			b.button.Text = b.label .. hint
		end
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(labels)
	labels()
end

return Hud
