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
local Looks = require(script.Parent:WaitForChild("Looks"))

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
local corner = make("Frame", hud, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.4, 0), Size = UDim2.fromOffset(200, 158), BackgroundTransparency = 1 })
local cornerScale = make("UIScale", corner, {})
local function pill(y: number): TextLabel
	local label = text(corner, { Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(200, 46), BackgroundTransparency = 0.1, BackgroundColor3 = NAVY, TextColor3 = Color3.new(1, 1, 1), TextSize = 26 })
	round(label, 23)
	return label
end
local coins, pearls, basket = pill(0), pill(54), pill(108)

local goal = text(hud, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(400, 48), BackgroundTransparency = 0.1, BackgroundColor3 = PANEL, TextSize = 20 })
round(goal, 20)
local goalScale = make("UIScale", goal, {})
local toast = text(gui, { ZIndex = 10, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.2), Size = UDim2.fromOffset(520, 80), TextSize = 30, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0, TextStrokeColor3 = NAVY, Visible = false })
local toastScale = make("UIScale", toast, {})

local side = make("Frame", hud, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.4, 0), Size = UDim2.fromOffset(84, 320), BackgroundTransparency = 1 })
local sideScale = make("UIScale", side, {})
make("UIListLayout", side, { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
local sideButtons: { { button: TextButton, label: string, key: string, pad: string } } = {}
local function sideButton(order: number, label: string, key: string, pad: string, color: Color3, action: () -> ())
	local b = button(side, { LayoutOrder = order, Size = UDim2.fromOffset(84, 74), BackgroundColor3 = color, TextSize = 18, Name = label })
	b.Activated:Connect(action)
	table.insert(sideButtons, { button = b, label = label, key = key, pad = pad })
end
local function call(name: string, argument: any)
	if Hud.call then Hud.call(name, argument) end
end
sideButton(1, "🚤\nBoat", "F", "Y", BLUE, function() call("boat", nil) end)
sideButton(2, "📖\nBook", "B", "▲", Color3.fromRGB(150, 90, 220), function() Hud.toggle("book") end)
sideButton(3, "🐾\nPets", "P", "◀", Color3.fromRGB(60, 175, 110), function() Hud.toggle("pets") end)
sideButton(4, "🏠\nHome", "H", "▼", Color3.fromRGB(240, 130, 60), function() call("home", nil) end)

local window = make("Frame", gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
local shade = make("TextButton", window, { Position = UDim2.fromOffset(0, -100), Size = UDim2.new(1, 0, 1, 200), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.55, Text = "", AutoButtonColor = false, Selectable = false })
local panel = make("Frame", window, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(660, 480), BackgroundColor3 = PANEL, Active = true })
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
-- Tlacitka s cenou se prebarvuji pri kazde zmene penez, okno se kvuli tomu neprekresluje.
local priced: { { button: TextButton, currency: string, price: number } } = {}
local function recolor()
	for _, item in priced do
		item.button.BackgroundColor3 = if state[item.currency] >= item.price then GREEN else GREY
	end
end
local ICON = { coins = "💰", pearls = "🦪" }
local function sell(r: Frame, currency: string, price: number, action: () -> ())
	local b = button(r, { Name = "Buy", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(160, 54), Text = `{ICON[currency]} {Economy.short(price)}` })
	b.Activated:Connect(action)
	table.insert(priced, { button = b, currency = currency, price = price })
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
		elseif tier == state.boat + 1 then sell(r, "coins", Economy.boatPrice(tier, state.rebirths), function() call("buyBoat", tier) end)
		else buy(r, `🔒 {Economy.short(Economy.boatPrice(tier, state.rebirths))}`, false, nil) end
	end
end }
pages.upgrades = { title = "🔧 Upgrades", draw = function()
	for i, key in Config.UPGRADE_ORDER do
		local u, level = Config.UPGRADES[key], state.up[key]
		local r = row(i, 88)
		rowText(r, `{u.icon} {u.name}   {level}/{Config.MAX_LEVEL}`, u.text, 200)
		if level >= Config.MAX_LEVEL then buy(r, "Max", false, nil)
		else
			sell(r, "coins", Economy.upgradePrice(key, level, state.rebirths), function() call("upgrade", key) end)
		end
	end
end }
pages.rebirth = { title = "🌟 Rebirth", draw = function()
	local price = Economy.rebirthPrice(state.rebirths)
	local r = row(1, 200)
	rowText(r, `Rebirths: {state.rebirths}`, "You start again with the Raft, no coins, no pearls and no boat upgrades. New boats and upgrades cost more. You keep all your pets, your pen size and your Discovery Book. You earn 50% more pearls and coins and get a bit more luck forever.", 30)
	local b = row(2, 88)
	rowText(b, if confirmRebirth then "Are you sure?" else "Ready for a rebirth?", if confirmRebirth then "Press the button again to start over." else "Drop off your creatures first.", 200)
	sell(b, "coins", price, function()
		if state.coins < price then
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
pages.eggs = { title = "🥚 Eggs", draw = function()
	local odds = Economy.odds(Economy.luck(state.up.luck, state.rebirths))
	for i, egg in Config.EGGS do
		local r = row(i, 150)
		make("UIStroke", r, { Color = egg.color, Thickness = 3 })
		text(r, { Position = UDim2.fromOffset(16, 6), Size = UDim2.new(1, -200, 0, 32), Text = "🥚 " .. egg.name, TextSize = 23, TextXAlignment = Enum.TextXAlignment.Left })
		for rarity, info in Config.RARITIES do
			local column, line = (rarity - 1) % 2, (rarity - 1) // 2
			local known = (state.pets[Economy.petId(i, rarity)] or 0) > 0
			text(r, { Position = UDim2.fromOffset(16 + column * 222, 42 + line * 34), Size = UDim2.fromOffset(218, 32), TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
				Text = `{string.format("%.1f", odds[rarity])}%  {if known then egg.pets[rarity] else info.name}  +{Economy.short(Economy.petRate(Economy.petId(i, rarity)))}/s`, TextColor3 = info.color:Lerp(NAVY, 0.45) })
		end
		sell(r, "pearls", egg.price, function() call("hatch", i) end)
	end
end }
pages.pets = { title = "🐾 My Pets", draw = function()
	local slots, used = Economy.penSlots(state.up.pen), Economy.total(state.placed)
	local head = row(1, 88)
	rowText(head, `Pen: {used} / {slots}`, `Your pets make {Economy.short(Economy.income(state.placed, state.rebirths))} coins every second.`, 200)
	buy(head, "Place best", next(state.pets) ~= nil, function() call("best", nil) end)
	if next(state.pets) == nil then
		rowText(row(2, 88), "No pets yet", "Buy an egg with pearls at the Eggs stand.", 30)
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
		local info, owned, inside = Config.RARITIES[rarity], state.pets[id], state.placed[id] or 0
		local r = row(i + 2, 88)
		make("UIStroke", r, { Color = info.color, Thickness = 3 })
		rowText(r, `{Config.EGGS[egg].pets[rarity]}  {string.rep("★", rarity)}`, `+{Economy.short(Economy.petRate(id))}/s   In pen: {inside} of {owned}`, 300)
		local function small(offset: number, label: string, color: Color3, enabled: boolean, action: () -> ())
			local b = button(r, { Name = label, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, offset, 0.5, 0), Size = UDim2.fromOffset(84, 54), Text = label, TextSize = 17, BackgroundColor3 = if enabled then color else GREY })
			b.Activated:Connect(action)
		end
		small(-194, "Place", GREEN, inside < owned and used < slots, function() call("place", id) end)
		small(-103, "Take", BLUE, inside > 0, function() call("take", id) end)
		small(-12, `Sell\n🦪 {Economy.short(Economy.petSell(id))}`, Color3.fromRGB(235, 120, 70), inside < owned, function() call("sellPet", id) end)
	end
end }
pages.book = { title = "📖 Discovery Book", draw = function()
	local total, order = 0, 2
	local odds = Economy.odds(Economy.luck(state.up.luck, state.rebirths))
	for _ in state.book do total += 1 end
	local r = row(1, 88)
	rowText(r, `Discovered {total} of {#Config.ZONES * #Config.RARITIES}`, `Each kind gives you 2% more pearls. Now +{total * 2}%.`, 30)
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
	local wanted = selected and selected.Name
	local index = selected and selected:IsDescendantOf(list) and selected.Parent and (selected.Parent :: any).LayoutOrder
	local scroll = list.CanvasPosition
	list:ClearAllChildren()
	table.clear(priced)
	make("UIListLayout", list, { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder })
	make("UIPadding", list, { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8) })
	title.Text = page.title
	page.draw()
	recolor()
	list.CanvasPosition = scroll
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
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
	window.Visible = false
	GuiService.SelectedObject = nil
end
function Hud.isOpen(): boolean
	return openName ~= nil
end
function Hud.open(name: string)
	if not pages[name] or not state then return end
	openName, confirmRebirth = name, false
	window.Visible = true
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

local function showCoins()
	local income = Economy.income(state.placed, state.rebirths)
	coins.Text = `💰 {Economy.short(state.coins)}` .. (if income > 0 then `  +{Economy.short(income)}/s` else "")
end
local function flash(label: TextLabel)
	label.TextColor3 = GOLD
	TweenService:Create(label, TweenInfo.new(0.8), { TextColor3 = Color3.new(1, 1, 1) }):Play()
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
	pearls.Text = `🦪 {Economy.short(s.pearls)}`
	basket.Text = `🧺 {#s.basket} / {capacity}`
	basket.BackgroundColor3 = if #s.basket >= capacity then Color3.fromRGB(225, 95, 55) else NAVY
	if before and s.pearls > before.pearls then flash(pearls) end
	Hud.redraw()
end

-- Vyliknuti vajicka: chvili se klepe, pak se ukaze mazlicek. Tuknutim se zavre.
local hatchId = 0
local stage = make("TextButton", gui, { ZIndex = 5, Position = UDim2.fromOffset(0, -100), Size = UDim2.new(1, 0, 1, 200), BackgroundColor3 = NAVY, BackgroundTransparency = 0.25, Text = "", AutoButtonColor = false, Visible = false, Selectable = false })
local show = make("Frame", stage, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(420, 420), BackgroundTransparency = 1 })
local showScale = make("UIScale", show, {})
local eggLabel = text(show, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(220, 220), Text = "🥚", TextScaled = true })
local view: ViewportFrame = make("ViewportFrame", show, { Size = UDim2.fromOffset(420, 290), BackgroundTransparency = 1, Ambient = Color3.fromRGB(190, 195, 210), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -1, 1) })
local petName = text(show, { Position = UDim2.fromOffset(0, 295), Size = UDim2.fromOffset(420, 110), TextSize = 32, TextColor3 = Color3.new(1, 1, 1) })
stage.Activated:Connect(function()
	hatchId += 1
	stage.Visible = false
end)

function Hud.hatch(id: string)
	local egg, rarity = Economy.parsePet(id)
	if not egg or not rarity then return end
	hatchId += 1
	local mine = hatchId
	view:ClearAllChildren()
	petName.Text, eggLabel.Visible, stage.Visible = "", true, true
	showScale.Scale = panelScale.Scale
	local start = os.clock()
	while os.clock() - start < 1.1 do
		eggLabel.Rotation = math.sin((os.clock() - start) * 28) * 14 * (os.clock() - start)
		task.wait()
		if mine ~= hatchId then return end
	end
	eggLabel.Visible = false
	local info = Config.RARITIES[rarity]
	local model = Looks.make(id, egg, rarity)
	model:PivotTo(CFrame.new())
	model.Parent = view
	local center, size = model:GetBoundingBox()
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.Parent = view
	view.CurrentCamera = camera
	petName.Text = `{Config.EGGS[egg].pets[rarity]}\n{string.rep("★", rarity)} {info.name}\n+{Economy.short(Economy.petRate(id))} coins/s`
	petName.TextColor3 = info.color
	local shown = os.clock()
	while mine == hatchId and os.clock() - shown < 2.8 do
		local angle = math.pi + math.sin((os.clock() - shown) * 1.8) * 0.6
		camera.CFrame = CFrame.lookAt(center.Position + Vector3.new(math.sin(angle), 0.25, math.cos(angle)) * size.Magnitude * 1.5, center.Position)
		task.wait()
	end
	if mine == hatchId then stage.Visible = false end
	view:ClearAllChildren()
end

function Hud.start()
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	close.Activated:Connect(Hud.close)
	shade.Activated:Connect(function(input)
		-- Roblox posle klik i skrz okno, proto se zavira jen pri kliknuti mimo nej
		local at, from, size = input.Position, panel.AbsolutePosition, panel.AbsoluteSize
		if at.X >= from.X and at.X <= from.X + size.X and at.Y >= from.Y and at.Y <= from.Y + size.Y then return end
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
			local hint = if input == Enum.PreferredInput.Gamepad then ` [{b.pad}]` elseif input == Enum.PreferredInput.Touch then "" else ` [{b.key}]`
			b.button.Text = b.label .. hint
		end
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(labels)
	labels()
end

return Hud
