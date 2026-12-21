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
T:SetMaterialColor(M.Sand, C(240, 215, 155)) T:SetMaterialColor(M.Grass, C(134, 208, 92)) T:SetMaterialColor(M.Slate, C(142, 138, 168)) T:SetMaterialColor(M.Basalt, C(110, 100, 150)) T:SetMaterialColor(M.LeafyGrass, C(178, 226, 116))
-- more je tak velke, jak daleko saha posledni oblast v Configu
local LAST = #Config.ZONES
local EDGE = math.ceil((Config.ZONES[LAST].outer + 150) / 200) * 200
for x = -EDGE, EDGE - 400, 400 do
	for z = -EDGE, EDGE - 400, 400 do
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

local onlyTerrain = RaycastParams.new() onlyTerrain.FilterType, onlyTerrain.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { T }
local function ground(x, z) -- jen teren, at se veci nestavi jedna na druhou
	local hit = workspace:Raycast(V(x, 80, z), V(0, -120, 0), onlyTerrain)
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
		for _, degrees in PENS do -- svetlejsi trava v ohradach
			local a = math.rad(degrees)
			local dx, dz = x - math.sin(a) * 118, z - math.cos(a) * 118
			if math.abs(dx * math.sin(a) + dz * math.cos(a)) < 20 and math.abs(dx * math.cos(a) - dz * math.sin(a)) < 23 then mat = M.LeafyGrass end
		end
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
		local RED, TEAL, GOLD, BRASS = C(240, 92, 74), C(70, 180, 170), C(255, 201, 60), C(214, 164, 72)
		if s[1] == "boats" then -- kormidlo, vesla, kotva, zachranny kruh
			local wheel = cf * CFrame.new(0, 9.4, 3.5)
			for k = 0, 7 do local a = k * math.pi / 4 part(m, V(2, 0.5, 0.5), wheel * CFrame.new(math.cos(a) * 1.9, math.sin(a) * 1.9, 0) * CFrame.Angles(0, 0, a + math.pi / 2), WOOD, M.Wood) part(m, V(3.2, 0.35, 0.35), wheel * CFrame.Angles(0, 0, a) * CFrame.new(1.4, 0, 0), DARK, M.Wood) end
			part(m, V(0.6, 1.2, 1.2), wheel * CFrame.Angles(0, math.pi / 2, 0), BRASS, M.Metal, CYL)
			for _, k in { -5, -4 } do part(m, V(0.35, 7, 0.35), cf * CFrame.new(k, 4.6, 2.8) * CFrame.Angles(0.1, 0, 0.06), C(222, 170, 110), M.Wood) part(m, V(1.2, 2.2, 0.25), cf * CFrame.new(k - 0.2, 8.6, 3.1), RED, M.Wood) end
			for k = 0, 7 do local a = k * math.pi / 4 part(m, V(1.2, 0.7, 0.7), cf * CFrame.new(4.6 + math.cos(a) * 1.2, 9 + math.sin(a) * 1.2, 3.4) * CFrame.Angles(0, 0, a + math.pi / 2), if k % 2 == 0 then RED else CREAM, M.SmoothPlastic) end
			part(m, V(0.5, 4, 0.5), cf * CFrame.new(-9.5, 2.2, -4), INK, M.Metal) part(m, V(2.4, 0.4, 0.4), cf * CFrame.new(-9.5, 3.6, -4), INK, M.Metal)
			for _, k in { -1, 1 } do part(m, V(2, 0.5, 0.5), cf * CFrame.new(-9.5 + k * 0.8, 0.7, -4) * CFrame.Angles(0, 0, k * 0.6), INK, M.Metal) end
		elseif s[1] == "upgrades" then -- naradi na stene, bedna s naradim, plechovky barev
			for k = -2, 2 do
				local at = cf * CFrame.new(k * 1.9, 9, 3.5) * CFrame.Angles(0, 0, k * 0.1)
				part(m, V(0.4, 2.6, 0.4), at, if k % 2 == 0 then DARK else RED, M.Wood) part(m, V(if k % 2 == 0 then 1.7 else 0.9, 0.8, 0.5), at * CFrame.new(0, 1.5, 0), C(150, 170, 184), M.Metal)
			end
			part(m, V(3, 1.3, 1.6), cf * CFrame.new(-4.6, 5, -3), RED, M.SmoothPlastic) part(m, V(1.6, 0.3, 0.3), cf * CFrame.new(-4.6, 6.1, -3), INK, M.Metal)
			for k = 0, 2 do part(m, V(1.3, 1.2, 1.2), cf * CFrame.new(3.6 + k * 1.3, 5, -2.4 - (k % 2)) * UP, ({ TEAL, GOLD, CREAM })[k + 1], M.SmoothPlastic, CYL) end
			emblem(m, "motor", cf * CFrame.new(-9.6, 3.2, -3) * CFrame.Angles(0, math.pi, 0.3), 2)
		elseif s[1] == "rebirth" then -- musle, hvezdice a svitici krystaly
			for k = 0, 4 do local h = 1.6 + (k % 3) * 0.8 part(m, V(0.8, h, 0.8), cf * CFrame.new(-5 + k * 0.8, 4.3 + h / 2, -3 + (k % 2)) * CFrame.Angles(0.1 * k, k, 0.15), if k % 2 == 0 then C(255, 214, 120) else C(255, 160, 190), M.Neon) end
			for k = 0, 2 do oval(m, V(1.6, 1.2, 1.4), cf * CFrame.new(3.4 + k * 1.3, 4.8, -3.4 + (k % 2) * 1.2) * CFrame.Angles(0, k, 0.3), ({ C(255, 170, 180), CREAM, C(190, 150, 255) })[k + 1]) end
			for k = 0, 11 do local a = k * math.pi / 6 part(m, V(if k % 2 == 0 then 2.4 else 1.4, 0.35, 0.3), cf * CFrame.new(math.cos(a) * 2.3, 9.4 + math.sin(a) * 2.3, 3.4) * CFrame.Angles(0, 0, a), GOLD, M.SmoothPlastic) end
			part(m, V(0.4, 2.8, 2.8), cf * CFrame.new(0, 9.4, 3.4) * CFrame.Angles(0, math.pi / 2, 0), GOLD, M.SmoothPlastic, CYL)
		else -- knihy, mapa a globus
			for row = 0, 1 do for k = 0, 9 do local h = 1.3 + (k * 7 % 4) * 0.2 part(m, V(0.62, h, 1.2), cf * CFrame.new(-5 + k * 0.72 + row * 3, 6.7 + row * 2.4 + h / 2, 3.1), ({ RED, TEAL, GOLD, CREAM, C(112, 82, 178) })[(k + row) % 5 + 1], M.SmoothPlastic) end end
			part(m, V(14, 0.35, 1.8), cf * CFrame.new(0, 8.9, 3.1), DARK, M.Wood)
			part(m, V(2, 2, 2), cf * CFrame.new(-4.8, 5.9, -3), C(80, 170, 210), M.SmoothPlastic, BALL) oval(m, V(1.2, 0.9, 2.04), cf * CFrame.new(-4.8, 6.1, -3), C(128, 206, 104)) part(m, V(0.5, 1.4, 1.4), cf * CFrame.new(-4.8, 4.6, -3) * UP, BRASS, M.Metal, CYL)
			part(m, V(3.2, 0.12, 2.2), cf * CFrame.new(4, 4.42, -3) * CFrame.Angles(0, 0.3, 0), CREAM, M.SmoothPlastic) part(m, V(0.9, 0.14, 0.25), cf * CFrame.new(4, 4.45, -3) * CFrame.Angles(0, 1, 0), RED, M.SmoothPlastic)
		end
		-- vlajecky pod plachtou
		for k = 0, 6 do part(m, V(1.1, 1.1, 0.12), cf * CFrame.new(-6 + k * 2, 10.3 - math.sin(k / 6 * math.pi) * 0.7, 3.2) * CFrame.Angles(0, 0, math.pi / 4), if k % 2 == 0 then s[3] else CREAM, M.SmoothPlastic) end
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
	local floor = part(m, V(46, 0.6, 40), cf * CFrame.new(0, 0.1, 0), C(168, 214, 122):Lerp(color, 0.2), M.Grass, nil, true) floor.Name, floor.Transparency, floor.CastShadow = "Floor", 1, false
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
	-- seno, micek, miska, kvetiny u plotu a stopy k brance
	part(m, V(4.4, 2.6, 2.6), cf * CFrame.new(-18.5, 1.6, 6), C(236, 196, 96), M.Sand, nil, true) part(m, V(3.4, 2.2, 2.4), cf * CFrame.new(-18.8, 4, 6.2) * CFrame.Angles(0, 0.3, 0), C(244, 208, 112), M.Sand)
	for _, k in { -1.1, 1.1 } do part(m, V(0.3, 2.7, 2.7), cf * CFrame.new(-18.5 + k, 1.6, 6), color, M.SmoothPlastic) end
	part(m, V(2.6, 2.6, 2.6), cf * CFrame.new(17, 1.7, -8), color, M.SmoothPlastic, BALL) part(m, V(2.68, 0.5, 2.68), cf * CFrame.new(17, 1.7, -8) * CFrame.Angles(0.4, 0, 0.3), CREAM, M.SmoothPlastic, CYL).Size = V(0.5, 2.68, 2.68)
	part(m, V(0.8, 2.8, 2.8), cf * CFrame.new(-10, 0.8, 16) * UP, C(240, 92, 74), M.SmoothPlastic, CYL) part(m, V(0.82, 2.1, 2.1), cf * CFrame.new(-10, 0.9, 16) * UP, C(150, 98, 60), M.SmoothPlastic, CYL)
	for k = 1, 9 do
		local side = if k % 2 == 0 then 21.4 else -21.4
		local at = cf * CFrame.new(if k > 6 then -2 + (k - 7) * 5 else side, 0, if k > 6 then 18.4 else -16 + k * 3.4)
		part(m, V(0.25, 1.6, 0.25), at * CFrame.new(0, 0.8, 0), C(86, 170, 84), M.SmoothPlastic)
		oval(m, V(1.5, 0.6, 1.5), at * CFrame.new(0, 1.6, 0), if k % 3 == 0 then CREAM else color) oval(m, V(0.6, 0.7, 0.6), at * CFrame.new(0, 1.7, 0), C(255, 201, 60))
	end
	for k = 0, 3 do part(m, V(0.35, 3.2, 2.6), cf * CFrame.new((k % 2) * 2.4 - 1.2, 0.35, -17 + k * 4) * UP, C(212, 204, 188), M.Slate, CYL) end
	m:SetAttribute("Owner", 0) m:SetAttribute("Pets", "{}")
	m.Parent = pens
end
pens.Parent = island

-- ===== Molo a plaz =====
do
	local ROPE, RED = C(228, 204, 156), C(240, 92, 74)
	for z = 220, 320, 20 do for _, k in { -1, 1 } do -- provazy mezi kuly
		if not (z == 220) and not (k == -1 and z >= 240 and z < 260) then
			for i = 0, 3 do
				local t0, t1 = i / 4, (i + 1) / 4
				local from, to = V(k * 7.4, 5 - math.sin(t0 * math.pi) * 1.3, z + t0 * 20), V(k * 7.4, 5 - math.sin(t1 * math.pi) * 1.3, z + t1 * 20)
				part(dock, V(0.3, 0.3, (to - from).Magnitude + 0.1), CFrame.lookAt((from + to) / 2, to), ROPE, M.SmoothPlastic)
			end
		end
	end end
	for _, z in { 238, 280, 322 } do for _, k in { -1, 1 } do -- uvazovaci kolik a smotane lano
		part(dock, V(1.4, 1.2, 1.2), CFrame.new(k * 6, 3.9, z) * UP, INK, M.Metal, CYL) part(dock, V(0.6, 0.6, 2.2), CFrame.new(k * 6, 4.5, z), INK, M.Metal)
		for i = 0, 1 do part(dock, V(0.4, 2.4 - i * 0.7, 2.4 - i * 0.7), CFrame.new(k * 5.4, 3.5 + i * 0.4, z + 3.4) * UP, ROPE, M.SmoothPlastic, CYL) end
	end end
	-- konec mola: lavicka, rybarsky prut, kbelik, vlajka
	part(dock, V(6, 0.5, 1.8), CFrame.new(0, 5, 341), WOOD, M.WoodPlanks, nil, true) for _, k in { -2.4, 2.4 } do part(dock, V(0.6, 1.6, 1.6), CFrame.new(k, 4, 341), DARK, M.Wood) end
	part(dock, V(9, 0.25, 0.25), CFrame.new(4.6, 7, 345) * CFrame.Angles(0, -math.pi / 2, 0.7), C(222, 170, 110), M.Wood, CYL) part(dock, V(0.08, 6.6, 0.08), CFrame.new(4.6, 6.6, 348.4), CREAM, M.SmoothPlastic)
	part(dock, V(0.8, 0.8, 0.8), CFrame.new(4.6, 3.2 - 2.8, 348.4), RED, M.SmoothPlastic, BALL)
	part(dock, V(1.6, 1.8, 1.8), CFrame.new(5.2, 4.1, 339) * UP, C(70, 180, 170), M.SmoothPlastic, CYL) part(dock, V(1.62, 1.4, 1.4), CFrame.new(5.2, 4.2, 339) * UP, C(110, 200, 225), M.SmoothPlastic, CYL)
	part(dock, V(0.5, 13, 0.5), CFrame.new(-6, 9, 344), DARK, M.Wood) for i = 0, 2 do part(dock, V(0.15, 2.8, 1.7), CFrame.new(-6, 14, 342.8 - i * 1.6) * CFrame.Angles(0, i * 0.15, 0), if i % 2 == 0 then RED else CREAM, M.SmoothPlastic) end
	-- stojan s rybami a bedny s ulovkem
	for _, k in { -1.8, 1.8 } do part(dock, V(0.4, 5, 0.4), CFrame.new(5.8, 5.8, 262 + k), DARK, M.Wood) end part(dock, V(0.4, 0.4, 4.6), CFrame.new(5.8, 8.2, 262), DARK, M.Wood)
	for i = -1, 1 do oval(dock, V(0.5, 1.9, 0.9), CFrame.new(5.8, 6.9, 262 + i * 1.2), ({ C(110, 200, 225), C(255, 170, 120), C(190, 150, 255) })[i + 2]) end
	crate(dock, 5.2, 300, 2.4, 0.2, 3.3) barrel(dock, -5.4, 322, 3.3)
	for i = 0, 7 do local a = i * math.pi / 4 for _, z in { 240, 300 } do part(dock, V(0.7, 1.3, 0.7), CFrame.new(-8.6, 3 + math.sin(a) * 1.3, z + math.cos(a) * 1.3) * CFrame.Angles(-a, 0, 0), if i % 2 == 0 then RED else CREAM, M.SmoothPlastic) end end

	local beach = Instance.new("Folder") beach.Name = "Beach"
	local BRIGHT = { RED, C(70, 180, 170), C(255, 201, 60), C(255, 160, 190), C(112, 150, 230) }
	local function shore(degrees, r) local x, z = spot(degrees, r) return x, ground(x, z), z end
	for i, degrees in { 32, 68, 128, 188, 230, 272, 328 } do -- slunecniky s dekou
		local x, y, z = shore(degrees, 179)
		local cf = CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(degrees), 0)
		local color = BRIGHT[i % 5 + 1]
		part(beach, V(8, 0.4, 0.4), cf * CFrame.new(0, 4, 0) * CFrame.Angles(0.12, 0, 0) * UP, CREAM, M.SmoothPlastic, CYL)
		for k = 0, 7 do part(beach, V(3.3, 0.25, 3.9), cf * CFrame.new(0, 7.9, 0.5) * CFrame.Angles(0.12, k * math.pi / 4, 0) * CFrame.new(0, -0.7, -2.1) * CFrame.Angles(-0.36, 0, 0), if k % 2 == 0 then color else CREAM, M.SmoothPlastic) end
		for k = -1, 1 do part(beach, V(1.3, 0.15, 6.6), cf * CFrame.new(4 + k * 1.3, 0.2, 0.5), if k == 0 then CREAM else color, M.SmoothPlastic) end
		oval(beach, V(3, 0.7, 1.2), cf * CFrame.new(4, 0.5, -2), CREAM)
	end
	for i = 1, 34 do -- musle, hvezdice, oblazky
		local a = i * 137.5
		local x, y, z = shore(a % 360, 176 + i * 7 % 9)
		if math.abs(x) > 14 or z < 0 then
			local cf = CFrame.new(x, y + 0.15, z) * CFrame.Angles(0, i, 0)
			if i % 3 == 0 then for k = 0, 4 do oval(beach, V(1.5, 0.35, 0.6), cf * CFrame.Angles(0, k * 1.257, 0) * CFrame.new(0.6, 0, 0), C(255, 130, 96)) end
			elseif i % 3 == 1 then oval(beach, V(1.6, 0.8, 1.3), cf, BRIGHT[i % 5 + 1]:Lerp(CREAM, 0.5)) oval(beach, V(0.7, 0.6, 0.7), cf * CFrame.new(0.7, 0, 0), CREAM)
			else oval(beach, V(2.8, 1.7, 2.2), cf, C(176, 170, 160), M.Slate) oval(beach, V(1.5, 1, 1.3), cf * CFrame.new(1.7, 0, 0.6), C(200, 194, 184), M.Slate) end
		end
	end
	do -- hrad z pisku
		local x, y, z = shore(48, 178)
		local cf, sand = CFrame.new(x, y, z) * CFrame.Angles(0, 0.8, 0), C(238, 208, 146)
		part(beach, V(8, 1.4, 8), cf * CFrame.new(0, 0.5, 0), sand, M.Sand, nil, true)
		for _, k in { -1, 1 } do for _, d in { -1, 1 } do part(beach, V(3.6, 2.2, 2.2), cf * CFrame.new(k * 3.2, 2, d * 3.2) * UP, sand, M.Sand, CYL) oval(beach, V(2, 2.4, 2), cf * CFrame.new(k * 3.2, 4, d * 3.2), C(226, 190, 126), M.Sand) end end
		part(beach, V(4.6, 3.4, 3.4), cf * CFrame.new(0, 3, 0) * UP, sand, M.Sand, CYL) part(beach, V(0.2, 3, 0.2), cf * CFrame.new(0, 6.4, 0), DARK, M.Wood) part(beach, V(1.6, 1, 0.12), cf * CFrame.new(0.8, 7.3, 0), RED, M.SmoothPlastic)
		part(beach, V(1.6, 1.6, 1.6), cf * CFrame.new(6.4, 0.9, 1) * UP, BRIGHT[2], M.SmoothPlastic, CYL) part(beach, V(0.3, 3, 0.3), cf * CFrame.new(6.4, 1.2, -2) * CFrame.Angles(0, 0, 1.2), RED, M.SmoothPlastic)
	end
	do -- vytazena lodka a naplavene drevo
		local x, y, z = shore(208, 180)
		local cf = CFrame.new(x, y + 0.9, z) * CFrame.Angles(0.05, 1.1, 0.16)
		oval(beach, V(5, 3, 13), cf, C(240, 120, 90), M.WoodPlanks) part(beach, V(3.4, 0.4, 9), cf * CFrame.new(0, 1.2, 0), C(222, 170, 110), M.WoodPlanks) for _, k in { -2, 2 } do part(beach, V(3.8, 0.4, 1.2), cf * CFrame.new(0, 1.6, k), WOOD, M.Wood) end
		for _, d in { 84, 160, 300 } do local bx, by, bz = shore(d, 181) part(beach, V(9, 1.2, 1.2), CFrame.new(bx, by + 0.4, bz) * CFrame.Angles(0, d, 0.04), C(196, 172, 140), M.Wood, CYL) part(beach, V(3, 0.6, 0.6), CFrame.new(bx, by + 1.2, bz) * CFrame.Angles(0.3, d + 0.8, 0.5), C(196, 172, 140), M.Wood, CYL) end
		local bx, by, bz = shore(345, 180) part(beach, V(3, 3, 3), CFrame.new(bx, by + 1.4, bz), CREAM, M.SmoothPlastic, BALL) for k = 0, 1 do part(beach, V(0.8, 3.06, 3.06), CFrame.new(bx, by + 1.4, bz) * CFrame.Angles(0.3, k * math.pi / 2, 0.4), BRIGHT[k + 1], M.SmoothPlastic, CYL) end
	end
	beach.Parent = island
end

-- ===== Ostruvky: kazda oblast ma svuj raz a par opravdovych mist =====
local scenery = Instance.new("Folder") scenery.Name = "Scenery" scenery.Parent = workspace
local ROCK = { M.Sandstone, M.Limestone, M.Slate, M.Basalt }
local GOLD, BRASS, RED = C(255, 201, 60), C(214, 164, 72), C(240, 92, 74)
local function on(r, x, z) -- bod na povrchu ostruvku
	local px, pz = r.position.X + x * r.radius, r.position.Z + z * r.radius
	return CFrame.new(px, ground(px, pz) - 0.5, pz)
end
local function chest(m, cf)
	part(m, V(5, 2.4, 3.2), cf * CFrame.new(0, 1.2, 0), WOOD, M.WoodPlanks, nil, true) part(m, V(5, 3.2, 3.2), cf * CFrame.new(0, 2.6, 1.2) * CFrame.Angles(-0.9, 0, 0), DARK, M.WoodPlanks)
	oval(m, V(4.2, 1.8, 2.6), cf * CFrame.new(0, 2.5, 0), GOLD) for _, k in { -1.8, 1.8 } do part(m, V(0.5, 2.6, 3.4), cf * CFrame.new(k, 1.2, 0), BRASS, M.Metal) end
	part(m, V(0.9, 1, 0.4), cf * CFrame.new(0, 1.8, -1.7), BRASS, M.Metal)
end
local function crystal(m, cf, h, color) oval(m, V(h * 0.26, h * 1.25, h * 0.26), cf * CFrame.new(0, h * 0.35, 0), color, M.Neon) for k = 1, 2 do oval(m, V(h * 0.16, h * 0.7, h * 0.16), cf * CFrame.Angles(0, k * 2.6, 0) * CFrame.new(h * 0.18, h * 0.16, 0) * CFrame.Angles(0, 0, -0.4), color:Lerp(C(30, 20, 60), 0.35), M.Neon) end end
local function shroom(m, cf, h, color) part(m, V(h, h * 0.22, h * 0.22), cf * CFrame.new(0, h / 2, 0) * UP, CREAM, M.SmoothPlastic, CYL) oval(m, V(h * 1.05, h * 0.6, h * 1.05), cf * CFrame.new(0, h, 0), color) for k = 0, 3 do part(m, V(h * 0.16, h * 0.16, h * 0.16), cf * CFrame.new(math.cos(k * 1.6) * h * 0.33, h * 1.2, math.sin(k * 1.6) * h * 0.33), CREAM, M.Neon, BALL) end end
local function coral(m, cf, h, color) for k = 0, 4 do part(m, V(h * (0.6 + k % 3 * 0.2), h * 0.14, h * 0.14), cf * CFrame.Angles(0, k * 1.257, 0) * CFrame.Angles(0, 0, -0.42) * CFrame.new(0, h * 0.35, 0) * UP, color, M.SmoothPlastic, CYL) part(m, V(h * 0.22, h * 0.22, h * 0.22), cf * CFrame.Angles(0, k * 1.257, 0) * CFrame.Angles(0, 0, -0.42) * CFrame.new(0, h * (0.66 + k % 3 * 0.1), 0), color:Lerp(CREAM, 0.45), M.SmoothPlastic, BALL) end end
local places = {
	{ -- laguna: palmy, poklad, chatka na kulech, tabor
		function(m, r) chest(m, on(r, 0.3, 0.15) * CFrame.Angles(0, 2, 0)) part(m, V(0.3, 5, 0.3), on(r, 0.05, 0.42) * CFrame.new(0, 2.4, 0), DARK, M.Wood) part(m, V(2.4, 1.6, 0.12), on(r, 0.05, 0.42) * CFrame.new(1.2, 4.2, 0), RED, M.SmoothPlastic) end,
		function(m, r)
			local cf = on(r, 0.28, 0.1) * CFrame.Angles(0, 1, 0)
			part(m, V(8, 5, 7), cf * CFrame.new(0, 3, 0), C(222, 170, 110), M.WoodPlanks, nil, true) for _, k in { -1, 1 } do part(m, V(9.6, 0.6, 6), cf * CFrame.new(0, 7, k * 2.4) * CFrame.Angles(k * 0.6, 0, 0), C(224, 190, 110), M.Sand) end
			part(m, V(2, 3.6, 0.3), cf * CFrame.new(0, 2.4, -3.6), DARK, M.Wood) part(m, V(1.5, 1.5, 0.3), cf * CFrame.new(2.6, 3.4, -3.6), LAMP, M.Neon)
		end,
		function(m, r)
			local cf = on(r, 0.3, 0)
			for _, k in { -1, 1 } do part(m, V(0.3, 6, 7), cf * CFrame.new(k * 1.6, 2.4, 0) * CFrame.Angles(0, 0, k * 0.6), RED:Lerp(CREAM, if k == 1 then 0.6 else 0), M.SmoothPlastic) end
			local f = on(r, -0.05, 0.4) for k = 0, 2 do part(m, V(3, 0.6, 0.6), f * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, k * 1.05, 0.3), DARK, M.Wood, CYL) end part(m, V(1.2, 1.2, 1.2), f * CFrame.new(0, 1, 0), C(255, 150, 60), M.Neon, BALL)
		end,
	},
	{ -- koraly: oblouk, vrak, obri musle s perlou
		function(m, r) local cf = CFrame.new(r.position) for k = 0, 10 do local a = k / 10 * math.pi oval(m, V(6, 5, 6), cf * CFrame.new(math.cos(a) * r.radius * 0.75, 2 + math.sin(a) * r.radius * 1.15, 0), if k % 2 == 0 then C(255, 150, 130) else C(255, 190, 150), M.Limestone) end end,
		function(m, r)
			local cf = on(r, 0, 0) * CFrame.new(0, 2, 0) * CFrame.Angles(0.12, r.radius, 0.35)
			part(m, V(9, 1, 20), cf, C(134, 94, 62), M.WoodPlanks) for k = -3, 3 do for _, q in { -1, 1 } do part(m, V(0.9, 6 - math.abs(k) * 0.6, 1), cf * CFrame.new(q * 4.6, 2.6, k * 2.9) * CFrame.Angles(0, 0, -q * 0.2), DARK, M.Wood) end end
			for _, q in { -1, 1 } do part(m, V(0.5, 2, 15), cf * CFrame.new(q * 5, 2, 1), C(160, 116, 76), M.WoodPlanks) end
			part(m, V(17, 1, 1), cf * CFrame.new(0, 8, 0) * UP, DARK, M.Wood, CYL) part(m, V(8, 0.6, 0.6), cf * CFrame.new(0, 13, 0), DARK, M.Wood) part(m, V(5, 5.4, 0.2), cf * CFrame.new(-1, 10, 0.3) * CFrame.Angles(0.1, 0, 0.1), C(236, 220, 186), M.SmoothPlastic)
		end,
		function(m, r)
			local cf = on(r, 0, 0.1) * CFrame.new(0, -0.8, 0) * CFrame.Angles(0, r.radius, 0)
			oval(m, V(12, 3, 10), cf * CFrame.new(0, 1, 0), C(255, 182, 180)) for k = -3, 3 do part(m, V(1.9, 9, 0.8), cf * CFrame.new(k * 1.6, 5, 3.6) * CFrame.Angles(0.35, 0, -k * 0.13), if k % 2 == 0 then C(255, 170, 172) else C(255, 214, 206), M.SmoothPlastic) end
			part(m, V(4, 4, 4), cf * CFrame.new(0, 3.6, -0.6), C(255, 250, 240), M.SmoothPlastic, BALL)
		end,
	},
	{ -- mlha: houby, stary kamenny oblouk s lucernami, opusteny majak
		function(m, r) for k = 0, 4 do shroom(m, on(r, math.cos(k * 1.26) * 0.42, math.sin(k * 1.26) * 0.42) * CFrame.new(0, -0.5, 0), 5 + k * 1.6, ({ C(150, 110, 235), C(100, 190, 225), C(230, 130, 200) })[k % 3 + 1]) end end,
		function(m, r)
			local cf = on(r, 0, 0) * CFrame.new(0, -1, 0) * CFrame.Angles(0, r.radius, 0)
			for _, k in { -1, 1 } do for q = 0, 3 do part(m, V(3.4, 3.2, 3.2), cf * CFrame.new(k * 6, 1.6 + q * 3.1, 0) * CFrame.Angles(0, q * 0.15, 0), C(142, 140, 160), M.Slate) end lantern(m, cf * CFrame.new(k * 4, 8, 0), false) end
			for k = 0, 4 do local a = k / 4 * math.pi part(m, V(4.4, 3.2, 3.2), cf * CFrame.new(math.cos(a) * 6, 13 + math.sin(a) * 4.4, 0) * CFrame.Angles(0, 0, a + math.pi / 2), C(156, 154, 176), M.Slate) end
		end,
		function(m, r)
			local cf = on(r, 0, 0) * CFrame.new(0, -1, 0)
			for k = 0, 3 do part(m, V(6, 8 - k, 8 - k), cf * CFrame.new(k * 0.35, 3 + k * 6, 0) * CFrame.Angles(0, 0, -0.05) * UP, if k % 2 == 0 then C(190, 186, 204) else C(110, 96, 150), M.Slate, CYL) end
			part(m, V(3, 4.4, 4.4), cf * CFrame.new(1.5, 26, 0) * UP, C(170, 235, 255), M.Neon, CYL) oval(m, V(7, 5, 7), cf * CFrame.new(1.6, 28.4, 0), C(74, 62, 112))
		end,
	},
	{ -- hvezdny ocean: krystaly, hvezdarna, hvezdna brana
		function(m, r) for k = 0, 5 do crystal(m, on(r, math.cos(k * 1.05) * 0.4, math.sin(k * 1.05) * 0.4) * CFrame.Angles(math.cos(k) * 0.3, k, math.sin(k) * 0.3), 9 + k % 3 * 5, ({ C(24, 112, 190), C(186, 44, 134), C(196, 104, 28) })[k % 3 + 1]) end end,
		function(m, r)
			local cf = on(r, 0, 0) * CFrame.new(0, -1, 0) * CFrame.Angles(0, r.radius, 0)
			part(m, V(8, 14, 14), cf * CFrame.new(0, 4, 0) * UP, C(236, 230, 250), M.SmoothPlastic, CYL, true) part(m, V(0.9, 15, 15), cf * CFrame.new(0, 8, 0) * UP, GOLD, M.Metal, CYL) oval(m, V(14, 13, 14), cf * CFrame.new(0, 8.4, 0), C(74, 62, 142))
			part(m, V(12, 3, 3), cf * CFrame.new(0, 14.6, -5) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, 0.7), GOLD, M.Metal, CYL) for k = -1, 1 do part(m, V(1.8, 2.4, 0.4), cf * CFrame.new(k * 3.4, 4, -6.5) * CFrame.Angles(0, -k * 0.4, 0), LAMP, M.Neon) end
		end,
		function(m, r)
			local cf = CFrame.new(r.position + V(0, r.radius + 7, 0)) * CFrame.Angles(0, r.radius, 0)
			for k = 0, 15 do local a = k * math.pi / 8 part(m, V(4.8, 1.8, 2), cf * CFrame.new(math.cos(a) * 11, math.sin(a) * 11, 0) * CFrame.Angles(0, 0, a + math.pi / 2), if k % 4 == 0 then GOLD else C(96, 84, 168), if k % 4 == 0 then M.Neon else M.SmoothPlastic) end
			local veil = part(m, V(0.3, 20, 20), cf * CFrame.Angles(0, math.pi / 2, 0), C(150, 200, 255), M.Neon, CYL) veil.Transparency = 0.72
		end,
	},
}
local order = {}
for _, r in MapData.rocks do
	T:FillBall(r.position + V(0, -4, 0), r.radius, ROCK[r.zone] or M.Slate)
	local m = Instance.new("Model") m.Name = "Rock_" .. r.zone
	if r.zone == 1 then T:FillBall(r.position, r.radius * 0.85, M.Grass) T:FillCylinder(CFrame.new(r.position.X, -2, r.position.Z), 5, r.radius + 5, M.Sand) end
	m.Parent = scenery
	order[r.zone] = (order[r.zone] or -1) + 1
	local n = order[r.zone]
	local kinds = places[r.zone] or {}
	if r.zone > 1 and n % 4 > 0 and n % 4 < 3 and kinds[n % 4 + 1] then -- skalni zaklad, at stavba nevisi ve vzduchu ani pri hrube kresbe terenu
		local wide = math.min(r.radius * 1.3, 24)
		oval(m, V(wide, 11, wide), on(r, 0, 0) * CFrame.new(0, -4.4, 0), ({ C(214, 178, 128), C(104, 102, 122), C(74, 68, 96) })[r.zone - 1] or C(90, 90, 100), if r.zone == 2 then M.Sandstone else M.Slate)
	end
	if kinds[n % 4 + 1] then kinds[n % 4 + 1](m, r) end -- kazdy ctvrty ostruvek je jen priroda
	for k = 1, 3 do -- drobnosti okolo
		local a = k * 2.1 + n
		local cf = on(r, math.cos(a) * 0.62, math.sin(a) * 0.62)
		if r.zone == 1 then bush(m, cf.X, cf.Z, 2.6, if k == 1 then C(255, 150, 170) else nil)
		elseif r.zone == 2 then coral(m, cf, 6 + k * 1.5, ({ C(255, 110, 130), C(255, 165, 80), C(190, 120, 230) })[(k + n) % 3 + 1])
		elseif r.zone == 3 then shroom(m, cf, 2.4 + k * 0.6, C(120, 170, 235))
		else crystal(m, cf * CFrame.Angles(0.2, a, 0.2), 5 + k * 1.5, if k % 2 == 0 then C(196, 104, 28) else C(64, 84, 190)) end
	end
	if r.zone == 1 then
		palm(m, on(r, -0.2, -0.15).Position) if n % 2 == 0 then palm(m, on(r, 0.1, -0.45).Position) end
	elseif r.zone == 4 then
		part(m, V(4, 4, 4), CFrame.new(r.position + V(0, r.radius + 24, 0)), C(255, 235, 130), M.Neon, BALL)
	end
end
task.wait()

-- ===== Drobnosti na hladine =====
do
	local float = Random.new(11)
	for zone = 1, LAST do for i = 1, 14 + zone * 5 do
		local at = MapData.randomPoint(zone, float) * V(1, 0, 1)
		local m = Instance.new("Model") m.Name = "Float_" .. zone
		local cf = CFrame.new(at) * CFrame.Angles(0, i, 0)
		if zone == 1 then -- lekniny
			for k = 0, 2 do local s = 5 - k * 1.1 part(m, V(0.3, s, s), cf * CFrame.new(math.cos(k * 2) * k * 3, 0.45, math.sin(k * 2) * k * 3) * UP, LEAF[k + 1], M.SmoothPlastic, CYL) end
			if i % 2 == 0 then for k = 0, 4 do oval(m, V(1.5, 0.5, 0.8), cf * CFrame.new(0, 1, 0) * CFrame.Angles(0, k * 1.257, 0.5) * CFrame.new(0.7, 0, 0), C(255, 170, 200)) end part(m, V(0.8, 0.8, 0.8), cf * CFrame.new(0, 1.1, 0), GOLD, M.SmoothPlastic, BALL) end
		elseif zone == 2 then -- koraly tesne nad hladinou a naplaveny sud
			if i % 3 == 0 then part(m, V(3.2, 2.4, 2.4), cf * CFrame.new(0, 0.3, 0) * CFrame.Angles(0.2, 0, 0.15), WOOD, M.WoodPlanks, CYL) part(m, V(0.4, 2.5, 2.5), cf * CFrame.new(0, 0.3, 0) * CFrame.Angles(0.2, 0, 0.15), INK, M.Metal, CYL)
			else coral(m, cf * CFrame.new(0, -2.6, 0), 6, if i % 2 == 0 then C(255, 130, 140) else C(255, 180, 100)) end
		elseif zone == 3 then -- plovouci lampiony
			part(m, V(0.4, 4, 4), cf * CFrame.new(0, 0.4, 0) * UP, DARK, M.Wood, CYL) part(m, V(2, 2.6, 2), cf * CFrame.new(0, 1.9, 0), if i % 2 == 0 then C(255, 206, 130) else C(190, 170, 255), M.Neon).Transparency = 0.1
			part(m, V(2.5, 0.3, 2.5), cf * CFrame.new(0, 3.3, 0), INK, M.SmoothPlastic)
		else -- ledove kry a hvezdny prach
			oval(m, V(7, 2, 5), cf * CFrame.new(0, 0.2, 0), C(214, 232, 255)) if i % 2 == 0 then crystal(m, cf * CFrame.new(0.6, 0.6, 0) * CFrame.Angles(0.15, 0, 0.1), 5, C(36, 100, 190)) end
		end
		m.Parent = scenery
	end end
end
for zone = 1, LAST - 1 do
	local radius, n = Config.ZONES[zone].outer + 10, 20 + zone * 10
	local m = Instance.new("Model") m.Name = "Buoys_" .. zone
	for i = 1, n do
		local a = i / n * 6.283
		local at = V(math.cos(a) * radius, 0.6, math.sin(a) * radius)
		part(m, V(4, 4, 4), CFrame.new(at), Config.ZONES[zone + 1].color, M.SmoothPlastic, BALL)
		part(m, V(1.2, 4.2, 4.2), CFrame.new(at) * UP, CREAM, M.SmoothPlastic, CYL)
		part(m, V(5, 1, 1), CFrame.new(at + V(0, 3.5, 0)) * UP, CREAM, M.SmoothPlastic, CYL)
		if i % 3 == 0 then part(m, V(1.6, 1.6, 1.6), CFrame.new(at + V(0, 6.4, 0)), LAMP, M.Neon, BALL) end
	end
	m.Parent = scenery
	task.wait()
end

Lighting.ClockTime, Lighting.Brightness, Lighting.GlobalShadows = 15.8, 2.8, true
Lighting.Ambient, Lighting.OutdoorAmbient = C(112, 118, 134), C(156, 162, 176)
for _, c in Lighting:GetChildren() do if c:IsA("Atmosphere") or c:IsA("Sky") or c:IsA("ColorCorrectionEffect") then c:Destroy() end end
local air = Instance.new("Atmosphere") air.Density, air.Haze, air.Color = 0.28, 1.2, C(200, 225, 245) air.Parent = Lighting
Instance.new("Sky").Parent = Lighting
for _, c in T:GetChildren() do if c:IsA("Clouds") then c:Destroy() end end
local clouds = Instance.new("Clouds") clouds.Cover, clouds.Density, clouds.Color, clouds.Parent = 0.56, 0.45, C(255, 250, 244), T
local warm = Instance.new("ColorCorrectionEffect") warm.TintColor, warm.Saturation, warm.Contrast, warm.Parent = C(255, 246, 228), 0.12, 0.05, Lighting
require(Fresh.Mood).apply(0, 0)
SP.CameraMaxZoomDistance = 70
game:GetService("StarterGui").ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
game:GetService("Players").CharacterAutoLoads = true
local n = 0 for _, d in workspace:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
return "parts " .. n .. " streaming " .. tostring(workspace.StreamingEnabled)
