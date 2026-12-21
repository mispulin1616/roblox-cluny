-- Postavi ostrov, more a okoli. Spousti se jen v rezimu uprav, stary svet nahradi.
local RS, Lighting, SP = game:GetService("ReplicatedStorage"), game:GetService("Lighting"), game:GetService("StarterPlayer")
local Fresh = RS.Shared:Clone() -- kopie, jinak by Studio vratilo starou verzi z pameti
local Config, MapData = require(Fresh.Config), require(Fresh.MapData)
local Icons = require(Fresh.Icons)
for _, n in { "Island", "Scenery" } do local o = workspace:FindFirstChild(n) if o then o:Destroy() end end
for _, n in { "Remotes", "Inputs" } do local o = RS:FindFirstChild(n) if o then o:Destroy() end end
if not RS:FindFirstChild("CreatureModels") then local f = Instance.new("Folder") f.Name = "CreatureModels" f.Parent = RS end
local M, V, C = Enum.Material, Vector3.new, Color3.fromRGB

local remotes = Instance.new("Folder") remotes.Name = "Remotes"
for n, c in { State = "RemoteEvent", Spawns = "RemoteEvent", Notice = "RemoteEvent", Action = "RemoteFunction" } do local r = Instance.new(c) r.Name = n r.Parent = remotes end
remotes.Parent = RS
local inputs = Instance.new("Folder") inputs.Name = "Inputs"
local context = Instance.new("InputContext") context.Name = "Play" context.Parent = inputs
for n, keys in { Boat = { "F", "ButtonY" }, Book = { "B", "DPadUp" }, Home = { "H", "DPadDown" }, Pets = { "P", "DPadLeft" }, Turbo = { "R", "ButtonR1" }, Close = { "Q", "ButtonB" }, Stick = { "Thumbstick1" } } do
	local a = Instance.new("InputAction") a.Name = n
	a.Type = if n == "Stick" then Enum.InputActionType.Direction2D else Enum.InputActionType.Bool
	for _, k in keys do local b = Instance.new("InputBinding") b.Name = k b.KeyCode = Enum.KeyCode[k] b.Parent = a end
	a.Parent = context
end
inputs.Parent = RS

local T = workspace.Terrain
T:Clear()
T.WaterColor, T.WaterTransparency, T.WaterReflectance, T.WaterWaveSize, T.WaterWaveSpeed = C(25, 145, 185), 0.35, 0.15, 0.12, 9
T:SetMaterialColor(M.Sand, C(240, 215, 155)) T:SetMaterialColor(M.Grass, C(105, 185, 85))
for x = -1800, 1400, 400 do
	for z = -1800, 1400, 400 do
		T:FillBlock(CFrame.new(x + 200, -18, z + 200), V(400, 4, 400), M.Sand)
		T:FillBlock(CFrame.new(x + 200, -8, z + 200), V(400, 16, 400), M.Water)
	end
	task.wait()
end
T:FillCylinder(CFrame.new(0, -8, 0), 20, 194, M.Sand)
T:FillCylinder(CFrame.new(0, -4, 0), 16, 186, M.Sand)
T:FillCylinder(CFrame.new(0, 2, 0), 8, 170, M.Grass)

local function part(parent, size, cf, color, mat, shape, collide)
	local p = Instance.new("Part")
	p.Size, p.CFrame, p.Color, p.Material, p.Anchored = size, cf, color, mat or M.SmoothPlastic, true
	if shape then p.Shape = shape end
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CanCollide, p.CanTouch, p.CastShadow = collide == true, false, collide == true
	p.Parent = parent
	return p
end
local BALL, CYL, UP = Enum.PartType.Ball, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.pi / 2)
local rng = Random.new(7)
local function palm(parent, at)
	local m = Instance.new("Model") m.Name = "Palm"
	local cf = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber() * 6.28, 0)
	for i = 0, 3 do part(m, V(4.4, 1.9 - i * 0.2, 1.9 - i * 0.2), cf * CFrame.new(i * i * 0.35, 2 + i * 4, 0) * CFrame.Angles(0, 0, -i * 0.09) * UP, C(150, 105, 65), M.Wood, CYL, i == 0) end
	for i = 1, 6 do part(m, V(1.8, 0.35, 8.5), cf * CFrame.new(3.4, 15.8, 0) * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.new(0, -0.9, -3.8) * CFrame.Angles(-0.38, 0, 0), C(70, 170 + i * 4, 75), M.Grass) end
	m.Parent = parent
end

local function ground(x, z)
	local hit = workspace:Raycast(V(x, 80, z), V(0, -120, 0))
	return if hit then hit.Position.Y else 0
end
local island = Instance.new("Folder") island.Name = "Island" island.Parent = workspace
-- cesticky a namesti primo v terenu, nestoji zadne dilky
local TOP = ground(60, 0)
T:SetMaterialColor(M.Cobblestone, C(214, 194, 162)) T:SetMaterialColor(M.Ground, C(226, 190, 134))
local PENS = { 145, 215, 100, 260, 55, 305 }
-- prebarvi travu na povrchu, vyska terenu se nezmeni
do
	local region = Region3.new(V(-200, 0, -200), V(200, 16, 200))
	local materials, amounts = T:ReadVoxels(region, 4)
	local size = materials.Size
	local function near(x, z, x1, z1, x2, z2)
		local d = Vector2.new(x2 - x1, z2 - z1)
		local t = math.clamp(Vector2.new(x - x1, z - z1):Dot(d) / d:Dot(d), 0, 1)
		return (Vector2.new(x - x1, z - z1) - d * t).Magnitude
	end
	for i = 1, size.X do for k = 1, size.Z do
		local x, z = -200 + (i - 0.5) * 4, -200 + (k - 0.5) * 4
		local mat = nil
		if near(x, z, 0, 20, 0, 188) < 7.5 or near(x, z, 0, 0, 0, -104) < 5 then mat = M.Ground end
		for _, degrees in PENS do
			local a = math.rad(degrees)
			if near(x, z, 0, 8, math.sin(a) * 98, math.cos(a) * 98) < 5 then mat = M.Ground end
		end
		if V(x, 0, z - 12).Magnitude < 35 then mat = M.Cobblestone end
		if mat then for j = 1, size.Y do if materials[i][j][k] == M.Grass or materials[i][j][k] == M.Sand then materials[i][j][k] = mat end end end
	end end
	T:WriteVoxels(region, 4, materials, amounts)
end
-- nizke kopecky za ohradami, at ostrov neni placka
for _, degrees in { 122, 238, 77, 283, 160, 200 } do
	local a = math.rad(degrees)
	T:FillBall(V(math.sin(a) * 160, TOP - 18, math.cos(a) * 160), 24, M.Grass)
end
local spawnPad = Instance.new("SpawnLocation")
spawnPad.Name, spawnPad.Size, spawnPad.CFrame, spawnPad.Anchored = "Spawn", V(12, 0.6, 12), CFrame.new(0, TOP + 0.1, 20), true
spawnPad.Color, spawnPad.Material, spawnPad.Neutral, spawnPad.Duration, spawnPad.Transparency = C(190, 135, 85), M.WoodPlanks, true, 0, 1
spawnPad.CanCollide = false
spawnPad.Parent = island
local dock = Instance.new("Model") dock.Name = "Dock"
local ramp = part(dock, V(14, 1, 34), CFrame.new(0, 4.35, 198) * CFrame.Angles(math.rad(5.2), 0, 0), C(185, 130, 80), M.WoodPlanks, nil, true) ramp.Name = "Ramp"
part(dock, V(14, 1, 152), CFrame.new(0, 2.8, 270), C(175, 120, 72), M.WoodPlanks, nil, true)
for z = 200, 340, 20 do for _, s in { -1, 1 } do
	part(dock, V(18, 1.6, 1.6), CFrame.new(s * 7.4, -4, z) * UP, C(110, 75, 48), M.Wood, CYL)
	if z % 40 == 0 then part(dock, V(1.8, 1.8, 1.8), CFrame.new(s * 7.4, 6.2, z), C(255, 214, 120), M.Neon, BALL) end
end end
-- schudky z vody
for _, s in { -1, 1 } do for i = 0, 3 do part(dock, V(3, 0.8, 8), CFrame.new(s * (8 + i * 2.2), 2.4 - i * 1.1, 220), C(150, 100, 62), M.WoodPlanks, nil, true) end end
local ring = part(dock, V(0.3, 26, 26), CFrame.new(Config.DOCK.X, 3.4, Config.DOCK.Z) * UP, C(255, 215, 70), M.Neon, CYL) ring.Transparency = 0.5 ring.Size = V(0.3, 12, 12)
dock.Parent = island

local WOOD, DARK, CREAM, INK, LAMP = C(184, 122, 68), C(116, 72, 42), C(255, 243, 214), C(27, 48, 66), C(255, 214, 120)
-- elipsoid
local function oval(parent, size, cf, color, mat)
	local p = part(parent, size, cf, color, mat)
	local mesh = Instance.new("SpecialMesh") mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, p
	return p
end
-- drevena cedule s vyrezavanym napisem (z obou stran)
local function board(parent, size, cf, label, color, both)
	local b = part(parent, size, cf, WOOD, M.WoodPlanks)
	part(parent, V(size.X + 0.5, 0.35, size.Z + 0.3), cf * CFrame.new(0, size.Y / 2, 0), DARK, M.Wood)
	part(parent, V(size.X + 0.5, 0.35, size.Z + 0.3), cf * CFrame.new(0, -size.Y / 2, 0), DARK, M.Wood)
	for _, face in if both then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Front } do
		local g = Instance.new("SurfaceGui") g.Face, g.CanvasSize, g.LightInfluence, g.MaxDistance = face, Vector2.new(size.X * 40, size.Y * 40), 0.2, 260
		local t = Instance.new("TextLabel") t.Name, t.Position, t.Size, t.BackgroundTransparency, t.TextScaled, t.Font, t.Text, t.TextColor3 = "SignText", UDim2.fromScale(0.05, 0.14), UDim2.fromScale(0.9, 0.78), 1, true, Enum.Font.LuckiestGuy, label, color or CREAM
		local k = Instance.new("UIStroke") k.Color, k.Thickness, k.Parent = INK, 3.5, t
		t.Parent = g g.Parent = b
	end
	return b
end
local function lantern(parent, cf, glow) -- glow = opravdove svetlo, jen na par mistech
	part(parent, V(1.1, 0.25, 1.1), cf * CFrame.new(0, 0.85, 0), INK, M.Metal)
	local lamp = part(parent, V(0.8, 1.3, 0.8), cf, LAMP, M.Neon)
	part(parent, V(1.1, 0.25, 1.1), cf * CFrame.new(0, -0.75, 0), INK, M.Metal)
	if glow then local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Parent = LAMP, 22, 1.1, lamp end
end
local function post(parent, x, z, turn, glow)
	local cf = CFrame.new(x, ground(x, z), z) * CFrame.Angles(0, turn, 0)
	part(parent, V(0.8, 10, 0.8), cf * CFrame.new(0, 5, 0), DARK, M.Wood, nil, true)
	part(parent, V(0.5, 0.5, 3.4), cf * CFrame.new(0, 9.4, -1.4), DARK, M.Wood)
	lantern(parent, cf * CFrame.new(0, 8, -2.6), glow)
end
local LEAF = { C(128, 206, 104), C(158, 222, 112), C(104, 186, 110) }
local function bush(parent, x, z, big, flower)
	local y = ground(x, z)
	for i = 1, 3 do
		local s = big * rng:NextNumber(0.75, 1.1)
		oval(parent, V(s * 1.3, s, s * 1.2), CFrame.new(x + rng:NextNumber(-0.5, 0.5) * big, y + s * 0.25, z + rng:NextNumber(-0.5, 0.5) * big), LEAF[i], M.Grass)
	end
	if flower then for i = 1, 4 do
		local a = i * 1.6 + rng:NextNumber()
		part(parent, V(0.7, 0.7, 0.7), CFrame.new(x + math.cos(a) * big * 0.6, y + big * 0.55, z + math.sin(a) * big * 0.6), flower, M.SmoothPlastic, BALL)
	end end
end
local function tree(parent, x, z, tall)
	local y = ground(x, z)
	part(parent, V(tall, 1.8, 1.8), CFrame.new(x, y + tall / 2 - 0.5, z) * UP, C(132, 88, 54), M.Wood, CYL, true)
	for i, o in { { 0, 0.15, 0, 11 }, { 3.6, -0.6, 1.5, 7.5 }, { -3.4, -0.4, -1.8, 8 } } do
		oval(parent, V(o[4], o[4] * 0.8, o[4]), CFrame.new(x + o[1], y + tall + o[2], z + o[3]), LEAF[i], M.Grass).CastShadow = true
	end
end
local function bench(parent, x, z, turn)
	local cf = CFrame.new(x, ground(x, z), z) * CFrame.Angles(0, turn, 0)
	part(parent, V(6, 0.5, 1.9), cf * CFrame.new(0, 1.7, 0), WOOD, M.WoodPlanks, nil, true)
	part(parent, V(6, 1.7, 0.4), cf * CFrame.new(0, 3.1, 0.95) * CFrame.Angles(0.15, 0, 0), WOOD, M.WoodPlanks)
	for _, s in { -2.4, 2.4 } do part(parent, V(0.5, 1.6, 1.7), cf * CFrame.new(s, 0.8, 0), DARK, M.Wood) end
end
local function barrel(parent, x, z, y)
	local cf = CFrame.new(x, (y or ground(x, z)) + 1.6, z) * UP
	part(parent, V(3.2, 2.5, 2.5), cf, WOOD, M.WoodPlanks, CYL, true)
	for _, h in { -0.9, 0.9 } do part(parent, V(0.3, 2.65, 2.65), cf * CFrame.new(h, 0, 0), INK, M.Metal, CYL) end
end
local function crate(parent, x, z, s, turn, y)
	local cf = CFrame.new(x, (y or ground(x, z)) + s / 2, z) * CFrame.Angles(0, turn, 0)
	part(parent, V(s, s, s), cf, C(206, 150, 92), M.WoodPlanks, nil, true)
	for _, h in { -1, 1 } do part(parent, V(s + 0.2, 0.4, s + 0.2), cf * CFrame.new(0, h * (s / 2 - 0.2), 0), DARK, M.Wood) end
end
-- ikona z menu jako velky model ve svete, at vsechno patri k sobe
local function emblem(parent, name, cf, scale)
	local m = Icons.model(name) m.Name = "Emblem" m:ScaleTo(scale) m:PivotTo(cf) m.Parent = parent
	return m
end

board(dock, V(12, 3, 0.5), CFrame.new(0, 13.5, 206), "HARBOUR", nil, true)
for _, s in { -6.4, 6.4 } do part(dock, V(0.9, 12, 0.9), CFrame.new(s, 9, 206), DARK, M.Wood, nil, true) lantern(dock, CFrame.new(s, 11.4, 205), true) end
emblem(dock, "basket", CFrame.new(Config.DOCK.X - 9.4, 5.2, Config.DOCK.Z) * CFrame.Angles(0, math.pi / 2, 0), 2)
part(dock, V(4, 1, 4), CFrame.new(Config.DOCK.X - 9.4, 2.8, Config.DOCK.Z), WOOD, M.WoodPlanks, nil, true)
board(dock, V(8, 2, 0.4), CFrame.new(Config.DOCK.X - 9.4, 9.4, Config.DOCK.Z) * CFrame.Angles(0, -math.pi / 2, 0), "DROP OFF", C(255, 220, 110), true)
part(dock, V(0.6, 7, 0.6), CFrame.new(Config.DOCK.X - 10.6, 6, Config.DOCK.Z + 3.6), DARK, M.Wood)
barrel(dock, 5.6, 226, 3.3) crate(dock, -5.4, 292, 2.6, 0.3, 3.3) crate(dock, -5.2, 295.4, 2, 0.8, 3.3)

local stands = { { "boats", "BOAT YARD", C(62, 150, 190), "boat" }, { "upgrades", "WORKSHOP", C(98, 172, 110), "motor" }, { "eggs", "EGG MACHINE", C(240, 92, 74), "eggs" }, { "rebirth", "REBIRTH", C(255, 196, 70), "rebirth" }, { "book", "DISCOVERIES", C(70, 180, 170), "book" } }
for i, s in stands do
	local angle = math.rad(({ 218, 142, 180, 256, 104 })[i])
	local x, z = math.sin(angle) * 42, math.cos(angle) * 42 + 12
	local y = ground(x, z)
	local cf = CFrame.lookAt(V(x, y, z), V(0, y, 20))
	local m = Instance.new("Model") m.Name = "Stand_" .. s[1]
	local counter
	if s[1] == "eggs" then
		-- automat: podstavec, sklenena koule plna vajicek, paka a tabulka sanci
		counter = part(m, V(5, 10, 10), cf * CFrame.new(0, 2.5, 0) * UP, C(214, 82, 66), M.SmoothPlastic, CYL, true)
		part(m, V(0.8, 11.4, 11.4), cf * CFrame.new(0, 0.4, 0) * UP, DARK, M.Wood, CYL, true)
		part(m, V(0.9, 11, 11), cf * CFrame.new(0, 5.2, 0) * UP, C(214, 164, 72), M.Metal, CYL)
		local drum = Instance.new("Model") drum.Name = "Drum"
		for k = 1, 16 do
			local a, h = k * 2.4, 6.9 + (k % 4) * 1.35
			local r = 3 - math.abs(h - 9) * 0.35
			oval(drum, V(1.9, 2.4, 1.9), cf * CFrame.new(math.cos(a) * r, h, math.sin(a) * r) * CFrame.Angles(k, k * 2, 0), Config.RARITIES[(k - 1) % 6 + 1].color)
		end
		drum.WorldPivot = cf * CFrame.new(0, 9, 0) drum.Parent = m
		local glass = part(m, V(9.6, 9.6, 9.6), cf * CFrame.new(0, 9.4, 0), C(205, 240, 250), M.Glass, BALL) glass.Transparency = 0.72
		part(m, V(1, 5.4, 5.4), cf * CFrame.new(0, 14, 0) * UP, C(214, 164, 72), M.Metal, CYL)
		oval(m, V(4.4, 3, 4.4), cf * CFrame.new(0, 14.6, 0), C(214, 82, 66))
		part(m, V(3, 2.6, 0.5), cf * CFrame.new(0, 2.6, -4.9), INK, M.SmoothPlastic) -- vydejni otvor
		part(m, V(1.6, 0.8, 0.8), cf * CFrame.new(5.6, 4, 0), C(214, 164, 72), M.Metal, CYL)
		part(m, V(4.4, 0.6, 0.6), cf * CFrame.new(6.4, 6, 0) * UP, C(214, 164, 72), M.Metal, CYL)
		part(m, V(1.6, 1.6, 1.6), cf * CFrame.new(6.4, 8.4, 0), C(255, 201, 60), M.SmoothPlastic, BALL)
		board(m, V(13, 2.8, 0.6), cf * CFrame.new(0, 17.8, -1.5), s[2], nil)
		for _, k in { -5.6, 5.6 } do part(m, V(0.6, 18, 0.6), cf * CFrame.new(k * 1.06, 9, 2), DARK, M.Wood) end
		local odds = part(m, V(7, 7.4, 0.5), cf * CFrame.new(-11, 4.6, -1) * CFrame.Angles(0, -0.35, 0), CREAM, M.SmoothPlastic, nil, true)
		part(m, V(7.8, 8.2, 0.4), cf * CFrame.new(-11, 4.6, -0.8) * CFrame.Angles(0, -0.35, 0), WOOD, M.WoodPlanks)
		local g = Instance.new("SurfaceGui") g.Face, g.CanvasSize, g.LightInfluence, g.MaxDistance = Enum.NormalId.Front, Vector2.new(420, 444), 0.2, 160
		local function line(row, text, color, size)
			local t = Instance.new("TextLabel") t.Position, t.Size, t.BackgroundTransparency, t.TextScaled, t.Font, t.Text, t.TextColor3, t.TextXAlignment = UDim2.new(0.06, 0, 0, row), UDim2.new(0.88, 0, 0, size), 1, true, if row < 20 then Enum.Font.LuckiestGuy else Enum.Font.FredokaOne, text, color, Enum.TextXAlignment.Left t.Parent = g
			return t
		end
		line(12, "CHANCES", INK, 62).TextXAlignment = Enum.TextXAlignment.Center
		for r, info in Config.RARITIES do
			line(28 + r * 56, info.name, info.color:Lerp(INK, 0.35), 48).Size = UDim2.new(0.6, 0, 0, 48)
			line(28 + r * 56, info.weight .. "%", INK, 48).TextXAlignment = Enum.TextXAlignment.Right
		end
		g.Parent = odds
	else
		counter = part(m, V(14, 4, 4), cf * CFrame.new(0, 2, -3), WOOD, M.WoodPlanks, nil, true)
		part(m, V(15, 0.5, 5), cf * CFrame.new(0, 4.1, -3), DARK, M.Wood)
		part(m, V(14, 8, 0.5), cf * CFrame.new(0, 4, 4), C(212, 160, 104), M.WoodPlanks, nil, true)
		part(m, V(14, 0.4, 2), cf * CFrame.new(0, 6.4, 3), DARK, M.Wood)
		for _, k in { -6.5, 6.5 } do for _, d in { -4, 4 } do part(m, V(0.8, 12, 0.8), cf * CFrame.new(k, 6, d), DARK, M.Wood, nil, true) end end
		for k = 0, 6 do -- plachta s vlnitym okrajem
			local color = if k % 2 == 0 then s[3] else CREAM
			local at = cf * CFrame.new(-6.9 + k * 2.3, 12.3, -0.4) * CFrame.Angles(-0.2, 0, 0)
			part(m, V(2.3, 0.4, 12.4), at, color, M.SmoothPlastic).CastShadow = true
			part(m, V(0.4, 2.3, 2.3), at * CFrame.new(0, -0.2, -6.1) * CFrame.Angles(0, math.pi / 2, 0), color, M.SmoothPlastic, CYL)
		end
		board(m, V(12.6, 2.7, 0.6), cf * CFrame.new(0, 14.6, -4.2), s[2], nil)
		emblem(m, s[4], cf * CFrame.new(0, 6.7, -3) * CFrame.Angles(0, math.pi, 0), 2.1)
		lantern(m, cf * CFrame.new(-5.4, 9.4, -5.4), i % 2 == 0) lantern(m, cf * CFrame.new(5.4, 9.4, -5.4), false)
		for k = -1, 1 do part(m, V(1.1, 1.5, 1.1), cf * CFrame.new(k * 3.4 + 0.6, 7.3, 3), ({ C(240, 92, 74), C(70, 180, 170), C(255, 201, 60) })[k + 2], M.SmoothPlastic) end
		if i < 3 then barrel(m, (cf * V(9.4, 0, -2)).X, (cf * V(9.4, 0, -2)).Z) else bush(m, (cf * V(9.6, 0, -2)).X, (cf * V(9.6, 0, -2)).Z, 3, C(255, 150, 170)) end
	end
	local p = Instance.new("ProximityPrompt") p.ActionText, p.ObjectText, p.HoldDuration, p.MaxActivationDistance, p.RequiresLineOfSight = if s[1] == "eggs" then "Play" else "Open", ({ boats = "Boat Yard", upgrades = "Workshop", eggs = "Egg Machine", rebirth = "Rebirth", book = "Discovery Book" })[s[1]], 0, 13, false
	p.KeyboardKeyCode, p.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	p:SetAttribute("Panel", s[1]) p.Parent = counter
	m.Parent = island
end

-- utulne kouty mezi ohradami
local cosy = Instance.new("Folder") cosy.Name = "Cosy"
local function spot(degrees, r) local a = math.rad(degrees) return math.sin(a) * r, math.cos(a) * r end
do -- majak s domkem spravce
	local x, z = 14, -120
	local y = ground(x, z)
	local cf = CFrame.new(x, y, z)
	part(cosy, V(4, 17, 17), cf * CFrame.new(0, 1, 0) * UP, C(150, 146, 140), M.Cobblestone, CYL, true)
	for k = 0, 4 do part(cosy, V(8, 13 - k * 1.3, 13 - k * 1.3), cf * CFrame.new(0, 7 + k * 8, 0) * UP, if k % 2 == 0 then CREAM else C(232, 88, 72), M.SmoothPlastic, CYL, true) end
	part(cosy, V(1, 12, 12), cf * CFrame.new(0, 43.5, 0) * UP, INK, M.Metal, CYL)
	part(cosy, V(5.4, 6, 6), cf * CFrame.new(0, 46.6, 0) * UP, C(255, 226, 140), M.Neon, CYL)
	oval(cosy, V(9.4, 7, 9.4), cf * CFrame.new(0, 49.4, 0), C(232, 88, 72)) part(cosy, V(1.4, 1.4, 1.4), cf * CFrame.new(0, 53.4, 0), C(214, 164, 72), M.Metal, BALL)
	part(cosy, V(3.4, 6, 0.6), cf * CFrame.new(0, 6, 6.7), DARK, M.Wood) for k = 1, 3 do part(cosy, V(2, 2.6, 0.5), cf * CFrame.new(0, 8 + k * 9, 6.4 - k * 0.7), LAMP, M.Neon) end
	local home = CFrame.new(-10, ground(-10, -122), -122)
	part(cosy, V(20, 11, 14), home * CFrame.new(0, 5.5, 0), C(250, 236, 206), M.SmoothPlastic, nil, true)
	for _, k in { -9.8, 9.8 } do for _, d in { -6.8, 6.8 } do part(cosy, V(1, 11.4, 1), home * CFrame.new(k, 5.7, d), DARK, M.Wood) end end
	for _, k in { -1, 1 } do part(cosy, V(23, 0.8, 11), home * CFrame.new(0, 13.4, k * 4.1) * CFrame.Angles(k * 0.72, 0, 0), C(64, 142, 158), M.WoodPlanks).CastShadow = true end
	for _, k in { -9.9, 9.9 } do part(cosy, V(0.3, 9.6, 9.6), home * CFrame.new(k, 11, 0) * CFrame.Angles(math.pi / 4, 0, 0), C(250, 236, 206), M.SmoothPlastic) end
	part(cosy, V(3.6, 7, 0.5), home * CFrame.new(0, 3.5, 7.1), C(232, 88, 72), M.WoodPlanks) part(cosy, V(0.5, 0.5, 0.5), home * CFrame.new(1.2, 3.6, 7.5), C(255, 201, 60), M.Metal, BALL)
	for _, k in { -6, 6 } do
		part(cosy, V(3.8, 3.8, 0.4), home * CFrame.new(k, 6, 7.1), DARK, M.Wood) part(cosy, V(3, 3, 0.5), home * CFrame.new(k, 6, 7.15), LAMP, M.Neon)
		part(cosy, V(4.4, 1, 1.4), home * CFrame.new(k, 3.6, 7.8), WOOD, M.WoodPlanks) for q = -1, 1 do part(cosy, V(1.1, 1.1, 1.1), home * CFrame.new(k + q * 1.3, 4.5, 7.9), ({ C(255, 130, 150), C(255, 205, 90), C(250, 245, 255) })[q + 2], M.SmoothPlastic, BALL) end
	end
	part(cosy, V(2.6, 7, 2.6), home * CFrame.new(-6, 16.4, -3), C(168, 110, 90), M.Brick)
	bench(cosy, -22, -106, 2.6) barrel(cosy, 3, -112)
end
do -- ohniste s kladami
	local x, z = spot(77, 108)
	local y = ground(x, z)
	for i = 1, 8 do local a = i * 0.785 part(cosy, V(1.8, 1.4, 1.8), CFrame.new(x + math.cos(a) * 3, y + 0.4, z + math.sin(a) * 3) * CFrame.Angles(0, a, 0), C(150, 146, 140), M.Slate) end
	for i = 1, 3 do part(cosy, V(5, 0.9, 0.9), CFrame.new(x, y + 1, z) * CFrame.Angles(0, i * 1.05, 0.4), DARK, M.Wood, CYL) end
	local ember = part(cosy, V(1.8, 1.8, 1.8), CFrame.new(x, y + 1, z), C(255, 150, 60), M.Neon, BALL)
	local fire = Instance.new("Fire") fire.Size, fire.Heat, fire.Color, fire.SecondaryColor, fire.Parent = 6, 7, C(255, 160, 70), C(230, 80, 50), ember
	local light = Instance.new("PointLight") light.Color, light.Range, light.Brightness, light.Parent = C(255, 170, 90), 30, 1.6, ember
	for i = 0, 3 do local a = i * 1.57 + 0.6 part(cosy, V(6.4, 1.9, 1.9), CFrame.new(x + math.cos(a) * 8.6, y + 0.9, z + math.sin(a) * 8.6) * CFrame.Angles(0, math.pi / 2 - a, 0), C(150, 105, 65), M.Wood, CYL, true) end
end
do -- piknik pod stromem
	local x, z = spot(238, 112)
	local y = ground(x, z)
	tree(cosy, x - 7, z - 5, 15)
	for i = 0, 3 do part(cosy, V(2.6, 0.2, 10), CFrame.new(x - 3.9 + i * 2.6 + 4, y + 0.15, z + 4), if i % 2 == 0 then C(240, 92, 74) else CREAM, M.SmoothPlastic) end
	emblem(cosy, "basket", CFrame.new(x + 4, y + 1.8, z + 3) * CFrame.Angles(0, 0.8, 0), 1.5)
	bench(cosy, x + 10, z - 6, -0.9)
end
do -- houpacka na velkem strome
	local x, z = spot(122, 114)
	local y = ground(x, z)
	tree(cosy, x, z, 17)
	part(cosy, V(0.8, 0.8, 11), CFrame.new(x, y + 11.5, z + 5), C(132, 88, 54), M.Wood)
	for _, k in { -1.4, 1.4 } do part(cosy, V(0.2, 8.4, 0.2), CFrame.new(x, y + 7.2, z + 7.5 + k), C(226, 200, 150), M.SmoothPlastic) end
	part(cosy, V(1.8, 0.4, 3.8), CFrame.new(x, y + 2.9, z + 7.5), WOOD, M.WoodPlanks, nil, true)
	bench(cosy, x - 9, z + 6, 1.2)
end
do -- dilna: obracena lodka, bedny, site
	local x, z = spot(283, 110)
	local y = ground(x, z)
	local cf = CFrame.new(x, y, z) * CFrame.Angles(0, 0.5, 0)
	oval(cosy, V(6.4, 5, 15), cf * CFrame.new(0, 1.4, 0), C(70, 180, 170), M.WoodPlanks) part(cosy, V(0.6, 0.8, 14), cf * CFrame.new(0, 3.8, 0), CREAM, M.Wood)
	for _, k in { -4.4, 4.4 } do part(cosy, V(8, 1, 1), cf * CFrame.new(0, 0.6, k), DARK, M.Wood) end
	crate(cosy, x + 9, z + 3, 3.4, 0.4) crate(cosy, x + 9.4, z + 7, 2.6, 0.9) crate(cosy, x + 9, z + 3, 2.4, 1.1, y + 3.4) barrel(cosy, x + 11, z - 2)
	emblem(cosy, "net", CFrame.new(x + 7.2, y + 2.6, z + 7.6) * CFrame.Angles(0, -1, 0), 2.2)
end
-- rozcestnik u mola
do
	local x, z = 11, 150
	local y = ground(x, z)
	part(cosy, V(0.9, 12, 0.9), CFrame.new(x, y + 6, z), DARK, M.Wood, nil, true)
	board(cosy, V(7, 1.8, 0.4), CFrame.new(x + 0.4, y + 10.4, z) * CFrame.Angles(0, 0.25, 0.04), "SEA", nil, true)
	board(cosy, V(7, 1.8, 0.4), CFrame.new(x - 0.4, y + 7.8, z) * CFrame.Angles(0, -0.25, -0.05), "MARKET", nil, true)
	barrel(cosy, -12, 178) barrel(cosy, -15, 176) crate(cosy, 13, 178, 3, 0.4) bench(cosy, -13, 134, -math.pi / 2) bench(cosy, 13, 110, math.pi / 2)
end
-- lampy podel cest
for _, z in { 62, 96, 130, 164 } do post(cosy, 9.6, z, math.pi / 2, z == 96) post(cosy, -9.6, z, -math.pi / 2, z == 164) end
for i, degrees in PENS do local x, z = spot(degrees - 7, 70) post(cosy, x, z, math.rad(degrees) - math.pi / 2, i % 2 == 0) end
-- zarovky nad namestim
do
	local poles = {}
	for i = 0, 7 do
		local a = math.rad(22.5 + i * 45)
		local x, z = math.sin(a) * 33, math.cos(a) * 33 + 12
		if i ~= 3 and i ~= 4 then part(cosy, V(0.7, 17, 0.7), CFrame.new(x, ground(x, z) + 8.5, z), DARK, M.Wood, nil, true) end
		poles[i] = V(x, TOP + (if i == 3 or i == 4 then 19 else 16.8), z)
	end
	for i = 0, 7 do
		local from, to = poles[i], poles[(i + 1) % 8]
		local last = from
		for k = 1, 6 do
			local t = k / 6
			local at = from:Lerp(to, t) - V(0, math.sin(t * math.pi) * 3, 0)
			part(cosy, V(0.12, 0.12, (at - last).Magnitude), CFrame.lookAt((at + last) / 2, at), INK, M.SmoothPlastic)
			if k < 6 then part(cosy, V(0.9, 0.9, 0.9), CFrame.new(at - V(0, 0.5, 0)), ({ LAMP, C(255, 170, 120), C(190, 235, 220) })[k % 3 + 1], M.Neon, BALL) end
			last = at
		end
	end
end
-- kompas uprostred namesti = misto, kde se zacina
do
	local at = CFrame.new(0, TOP + 0.12, 20) * UP
	part(cosy, V(0.3, 15, 15), at, DARK, M.WoodPlanks, CYL) part(cosy, V(0.4, 13.6, 13.6), at, C(206, 156, 100), M.WoodPlanks, CYL)
	for i = 0, 3 do
		local turn = CFrame.new(0, TOP + 0.36, 20) * CFrame.Angles(0, i * math.pi / 2, 0)
		part(cosy, V(2.2, 0.1, 2.2), turn * CFrame.new(0, 0, -3.4) * CFrame.Angles(0, math.pi / 4, 0), if i == 0 then C(240, 92, 74) else CREAM, M.SmoothPlastic)
	end
	part(cosy, V(0.5, 3, 3), at * CFrame.new(0.04, 0, 0), C(255, 201, 60), M.SmoothPlastic, CYL)
end
-- zelen: jen mimo cesty, ohrady a stanky
do
	local FLOWERS = { C(255, 140, 160), C(255, 210, 90), C(250, 245, 255), C(190, 150, 255) }
	local made = 0
	for _ = 1, 400 do
		if made >= 34 then break end
		local a, r = rng:NextNumber() * 6.283, rng:NextNumber(56, 164)
		local x, z = math.sin(a) * r, math.cos(a) * r
		local ok = math.abs(x) > 15 or z < 0
		for _, degrees in PENS do
			local sx, sz = spot(degrees, 118)
			if V(x - sx, 0, z - sz).Magnitude < 38 then ok = false end
			local b = math.rad(degrees)
			local along, off = x * math.sin(b) + z * math.cos(b), math.abs(x * math.cos(b) - z * math.sin(b))
			if along > 0 and along < 100 and off < 9 then ok = false end
		end
		for _, other in { { 0, -120, 34 }, { 0, -70, 12 } } do if V(x - other[1], 0, z - other[2]).Magnitude < other[3] then ok = false end end
		for _, degrees in { 77, 122, 238, 283 } do local sx, sz = spot(degrees, 111) if V(x - sx, 0, z - sz).Magnitude < 16 then ok = false end end
		if ok then
			made += 1
			if made % 6 == 0 then tree(island, x, z, rng:NextNumber(11, 15)) else bush(island, x, z, rng:NextNumber(3, 5), if made % 2 == 0 then FLOWERS[made % 4 + 1] else nil) end
		end
	end
end
cosy.Parent = island
for i = 1, 20 do
	local a = i / 20 * 6.283
	if math.cos(a) < 0.9 then palm(island, V(math.sin(a) * 177, ground(math.sin(a) * 177, math.cos(a) * 177) - 0.5, math.cos(a) * 177)) end
end

-- sest ohrad kolem namesti, brankou dovnitr
local pens = Instance.new("Folder") pens.Name = "Pens"
for i, degrees in PENS do
	local a = math.rad(degrees)
	local x, z = math.sin(a) * 118, math.cos(a) * 118
	local y = ground(x, z)
	local cf = CFrame.lookAt(V(x, y, z), V(0, y, 0))
	local color = ({ C(255, 170, 170), C(170, 215, 255), C(185, 235, 170), C(255, 220, 150), C(215, 185, 255), C(255, 195, 230) })[i]
	local m = Instance.new("Model") m.Name = "Pen" .. i
	local floor = part(m, V(46, 0.6, 40), cf * CFrame.new(0, 0.1, 0), C(168, 214, 122):Lerp(color, 0.2), M.Grass, nil, true) floor.Name = "Floor"
	m.PrimaryPart = floor
	local white = C(226, 180, 124)
	local function rail(size, at) for _, h in { 1.6, 3.2 } do part(m, size, cf * CFrame.new(at + V(0, h, 0)), white, M.Wood, nil, true) end end
	rail(V(46, 0.6, 0.5), V(0, 0, 20)) rail(V(0.5, 0.6, 40), V(-23, 0, 0)) rail(V(0.5, 0.6, 40), V(23, 0, 0))
	rail(V(16, 0.6, 0.5), V(-15, 0, -20)) rail(V(16, 0.6, 0.5), V(15, 0, -20))
	for _, p in { { -23, 20 }, { 0, 20 }, { 23, 20 }, { -23, 0 }, { 23, 0 }, { -23, -20 }, { 23, -20 } } do part(m, V(1.2, 4.6, 1.2), cf * CFrame.new(p[1], 2.3, p[2]), DARK, M.Wood, nil, true) part(m, V(1.6, 1.6, 1.6), cf * CFrame.new(p[1], 5, p[2]), color, M.SmoothPlastic, BALL) end
	for _, s in { -7, 7 } do part(m, V(1.3, 13, 1.3), cf * CFrame.new(s, 6.5, -20), DARK, M.Wood, nil, true) lantern(m, cf * CFrame.new(s, 8.6, -21.4), false) end
	part(m, V(20, 0.6, 3), cf * CFrame.new(0, 15.6, -20), color, M.SmoothPlastic)
	local name = board(m, V(17, 3.6, 0.7), cf * CFrame.new(0, 13, -20), "FREE PEN", nil) name.Name = "Board"
	-- bouda, korytko a kvetiny
	part(m, V(8, 6, 7), cf * CFrame.new(16, 3.2, 14), C(212, 160, 104), M.WoodPlanks, nil, true) part(m, V(3.4, 4, 0.3), cf * CFrame.new(16, 2.4, 10.4), INK, M.SmoothPlastic)
	for _, k in { -1, 1 } do part(m, V(6, 0.5, 8.6), cf * CFrame.new(16 + k * 2.4, 7.6, 14) * CFrame.Angles(0, 0, -k * 0.7), color, M.WoodPlanks) end
	part(m, V(7, 1.4, 2.4), cf * CFrame.new(-15, 1, 15), WOOD, M.WoodPlanks) part(m, V(6.2, 0.3, 1.7), cf * CFrame.new(-15, 1.65, 15), C(110, 200, 225), M.SmoothPlastic)
	local post = part(m, V(2.4, 3.4, 2.4), cf * CFrame.new(10, 1.7, -23), WOOD, M.WoodPlanks, nil, true)
	emblem(m, "paw", cf * CFrame.new(10, 4.7, -23) * CFrame.Angles(0, math.pi, 0), 1.1)
	local p = Instance.new("ProximityPrompt") p.ActionText, p.ObjectText, p.MaxActivationDistance, p.RequiresLineOfSight = "Open", "My Pets", 11, false
	p.KeyboardKeyCode, p.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	p:SetAttribute("Panel", "pets") p.Parent = post
	m:SetAttribute("Owner", 0) m:SetAttribute("Pets", "{}")
	m.Parent = pens
end
pens.Parent = island

local scenery = Instance.new("Folder") scenery.Name = "Scenery" scenery.Parent = workspace
local ROCK = { M.Sandstone, M.Limestone, M.Slate, M.Basalt }
for _, r in MapData.rocks do
	T:FillBall(r.position + V(0, -4, 0), r.radius, ROCK[r.zone])
	local top = r.position + V(0, r.radius - 6, 0)
	local m = Instance.new("Model") m.Name = "Rock_" .. r.zone
	if r.zone == 1 then
		T:FillBall(r.position + V(0, 0, 0), r.radius * 0.85, M.Grass)
		m.Parent = scenery palm(m, top + V(0, 0, 0))
	elseif r.zone == 2 then
		for i = 1, 6 do local h = rng:NextNumber(8, 18) part(m, V(h, 2.2, 2.2), CFrame.new(top) * CFrame.Angles(0, i * 1.05, 0) * CFrame.new(3, h / 2 - 3, 0) * CFrame.Angles(0, 0, -0.35) * UP, i % 2 == 0 and C(255, 110, 130) or C(255, 165, 80), M.SmoothPlastic, CYL) end
	elseif r.zone == 3 then
		for i = 1, 5 do local h = rng:NextNumber(9, 24) part(m, V(3, h, 3), CFrame.new(top) * CFrame.Angles(0, i * 1.26, 0) * CFrame.new(3, h / 2 - 4, 0) * CFrame.Angles(0.15, 0.6, -0.25), i % 2 == 0 and C(150, 110, 255) or C(110, 200, 255), M.Neon).Transparency = 0.15 end
	else
		part(m, V(6, 6, 6), CFrame.new(top + V(0, 14, 0)), C(255, 235, 130), M.Neon, BALL)
		local halo = part(m, V(0.5, 16, 16), CFrame.new(top + V(0, 14, 0)) * CFrame.Angles(0.5, 0, 1.2), C(255, 190, 90), M.Neon, CYL) halo.Transparency = 0.6
	end
	if m.Parent == nil then m.Parent = scenery end
end
for zone = 1, 3 do
	local radius, n = Config.ZONES[zone].outer + 10, 20 + zone * 10
	local m = Instance.new("Model") m.Name = "Buoys_" .. zone
	for i = 1, n do
		local a = i / n * 6.283
		local at = V(math.cos(a) * radius, 0.6, math.sin(a) * radius)
		part(m, V(4, 4, 4), CFrame.new(at), Config.ZONES[zone + 1].color, M.SmoothPlastic, BALL)
		part(m, V(5, 1, 1), CFrame.new(at + V(0, 3.5, 0)) * UP, C(255, 255, 255), M.SmoothPlastic, CYL)
	end
	m.Parent = scenery
	task.wait()
end

Lighting.ClockTime, Lighting.Brightness, Lighting.GlobalShadows = 16.7, 2.6, true
Lighting.Ambient, Lighting.OutdoorAmbient = C(95, 105, 125), C(135, 145, 165)
for _, c in Lighting:GetChildren() do if c:IsA("Atmosphere") or c:IsA("Sky") or c:IsA("ColorCorrectionEffect") then c:Destroy() end end
local air = Instance.new("Atmosphere") air.Density, air.Haze, air.Color = 0.28, 1.2, C(200, 225, 245) air.Parent = Lighting
Instance.new("Sky").Parent = Lighting
local warm = Instance.new("ColorCorrectionEffect") warm.TintColor, warm.Saturation, warm.Contrast, warm.Parent = C(255, 246, 228), 0.12, 0.05, Lighting
SP.CameraMaxZoomDistance = 70
game:GetService("StarterGui").ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
game:GetService("Players").CharacterAutoLoads = true
local n = 0 for _, d in workspace:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
return "parts " .. n .. " streaming " .. tostring(workspace.StreamingEnabled)
