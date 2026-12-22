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
T.WaterColor, T.WaterTransparency, T.WaterReflectance, T.WaterWaveSize, T.WaterWaveSpeed = C(25, 145, 185), 0.85, 0.75, 0.7, 14
T:SetMaterialColor(M.Sand, C(240, 215, 155)) T:SetMaterialColor(M.Grass, C(134, 208, 92)) T:SetMaterialColor(M.Slate, C(142, 138, 168)) T:SetMaterialColor(M.Basalt, C(110, 100, 150)) T:SetMaterialColor(M.LeafyGrass, C(178, 226, 116))
-- more je tak velke, jak daleko saha posledni oblast v Configu
local LAST = #Config.ZONES
local EDGE = math.ceil((Config.ZONES[LAST].outer + 150) / 200) * 200
for x = -EDGE, EDGE - 400, 400 do
	for z = -EDGE, EDGE - 400, 400 do
		T:FillBlock(CFrame.new(x + 200, -24, z + 200), V(400, 16, 400), M.Sand) -- tluste dno, tenke pri hrube kresbe terenu mizelo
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
-- zelen se klonuje z predloh, ktere vymodeloval tools/build_plants.luau
local Kit = game:GetService("ServerStorage").PlantKit
local function plant(parent, name, at, scale, turn, flower)
	local m = Kit[name]:Clone()
	if scale ~= 1 then m:ScaleTo(scale) end
	m:PivotTo(CFrame.new(at) * CFrame.Angles(0, turn or rng:NextNumber() * 6.283, 0))
	local f = m:FindFirstChild("Flowers")
	if f then if flower then f.Color = flower else f:Destroy() end end
	m.Parent = parent
	return m
end
local function palm(parent, at) return plant(parent, "Palm", at, rng:NextNumber(0.88, 1.15)) end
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
-- kopecky za ohradami: vic oblych vrsku ruzne vysky, at nevypadaji jako pulky koule
local HILLS = { { 122, 150, 1 }, { 238, 150, 1.05 }, { 77, 149, 0.95 }, { 283, 150, 1 }, { 160, 150, 0.62 }, { 200, 150, 0.66 } }
for i, h in HILLS do
	local a = math.rad(h[1])
	local cf = CFrame.new(math.sin(a) * h[2], TOP, math.cos(a) * h[2]) * CFrame.Angles(0, a + (i % 2) * 0.5, 0)
	for _, b in { { 0, 0, 34, 25.5 }, { 9, 2, 26, 20.5 }, { -9, -3, 24, 20 }, { 3, -8, 20, 17 } } do
		T:FillBall((cf * CFrame.new(b[1] * h[3], -b[4] * h[3], b[2] * h[3])).Position, b[3] * h[3], M.Grass)
	end
end
-- prebarvi travu na povrchu, vyska terenu se nezmeni
do
	local region = Region3.new(V(-200, 0, -200), V(200, 24, 200))
	local materials, amounts = T:ReadVoxels(region, 4)
	local size = materials.Size
	local function near(x, z, x1, z1, x2, z2)
		local d = Vector2.new(x2 - x1, z2 - z1)
		local t = math.clamp(Vector2.new(x - x1, z - z1):Dot(d) / d:Dot(d), 0, 1)
		return (Vector2.new(x - x1, z - z1) - d * t).Magnitude
	end
	for i = 1, size.X do for k = 1, size.Z do
		local x, z = -200 + (i - 0.5) * 4, -200 + (k - 0.5) * 4
		local mat = if math.noise(x / 24, z / 24, 3.3) > 0.12 then M.LeafyGrass else nil -- svetlejsi flicky v trave
		local edge = math.noise(x / 9, z / 9, 7.7) * 2 -- cesty nemaji okraj podle pravitka
		if near(x, z, 0, 20, 0, 188) + edge < 7.5 or near(x, z, 0, 0, 0, -104) + edge < 5 then mat = M.Ground end
		for _, degrees in PENS do
			local a = math.rad(degrees)
			if near(x, z, 0, 8, math.sin(a) * 98, math.cos(a) * 98) + edge < 5 then mat = M.Ground end
		end
		if V(x, 0, z - 12).Magnitude + edge * 0.7 < 35 then mat = M.Cobblestone end
		for _, degrees in PENS do -- svetlejsi trava v ohradach
			local a = math.rad(degrees)
			local dx, dz = x - math.sin(a) * 118, z - math.cos(a) * 118
			if math.abs(dx * math.sin(a) + dz * math.cos(a)) < 20 and math.abs(dx * math.cos(a) - dz * math.sin(a)) < 23 then mat = M.LeafyGrass end
		end
		if mat then for j = 1, size.Y do if materials[i][j][k] == M.Grass or (materials[i][j][k] == M.Sand and mat ~= M.LeafyGrass) then materials[i][j][k] = mat end end end
	end end
	T:WriteVoxels(region, 4, materials, amounts)
end
local spawnPad = Instance.new("SpawnLocation")
spawnPad.Name, spawnPad.Size, spawnPad.CFrame, spawnPad.Anchored = "Spawn", V(12, 0.6, 12), CFrame.new(0, TOP + 0.1, 20), true
spawnPad.Color, spawnPad.Material, spawnPad.Neutral, spawnPad.Duration, spawnPad.Transparency = C(190, 135, 85), M.WoodPlanks, true, 0, 1
spawnPad.CanCollide = false
spawnPad.Parent = island
-- molo stavi tools/build_pier.luau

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
local function bush(parent, x, z, big, flower) plant(parent, "Bush" .. rng:NextInteger(1, 2), V(x, ground(x, z) - 0.2, z), big / 3.6, nil, flower) end
local trees = 0
local function tree(parent, x, z, tall)
	trees += 1
	plant(parent, "Tree" .. ({ 1, 3, 2, 1, 2 })[trees % 5 + 1], V(x, ground(x, z) - 0.2, z), tall / 13)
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

-- stanky stavi tools/build_stands.luau, plot tools/build_fence.luau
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
		local a = math.rad(({ 22.5, 67.5, 123, 157.5, 202.5, 237, 292.5, 337.5 })[i + 1]) -- sloupy mezi stanky, ne pred cedulemi
		local x, z = math.sin(a) * 33, math.cos(a) * 33 + 12
		if i ~= 3 and i ~= 4 then part(cosy, V(0.8, 21, 0.8), CFrame.new(x, ground(x, z) + 10.5, z), DARK, M.Wood, nil, true) end
		poles[i] = V(x, TOP + 20.6, z)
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
		if made >= 44 then break end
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
			if made % 3 == 0 then tree(island, x, z, rng:NextNumber(11, 15)) else bush(island, x, z, rng:NextNumber(3, 5), if made % 2 == 0 then FLOWERS[made % 4 + 1] else nil) end
		end
	end
end
-- trsy travy, kytky a kameny; ptame se terenu, jestli je tam opravdu trava
do
	local green = Instance.new("Folder") green.Name = "Green"
	local r2 = Random.new(21)
	local FLOWERS = { C(255, 140, 160), C(255, 208, 92), C(250, 246, 255), C(196, 156, 255), C(255, 168, 110) }
	local left = { Tuft = 170, Flowers = 44, Stone = 16 }
	for _ = 1, 2500 do
		local a, r = r2:NextNumber() * 6.283, 46 + 124 * math.sqrt(r2:NextNumber())
		local x, z = math.sin(a) * r, math.cos(a) * r
		local free = V(x - 5, 0, z + 121).Magnitude > 22 and V(x, 0, z - 12).Magnitude > 54
		for _, degrees in PENS do
			local b = math.rad(degrees)
			local along, off = x * math.sin(b) + z * math.cos(b) - 118, x * math.cos(b) - z * math.sin(b)
			if math.abs(along) < 22 and math.abs(off) < 25 then free = false end
		end
		for _, degrees in { 77, 122, 238, 283 } do local sx, sz = spot(degrees, 111) if V(x - sx, 0, z - sz).Magnitude < 13 then free = false end end
		local hit = free and workspace:Raycast(V(x, 80, z), V(0, -120, 0), onlyTerrain)
		if hit and (hit.Material == M.Grass or hit.Material == M.LeafyGrass) then
			local kind = if left.Stone > 0 and r2:NextNumber() < 0.08 then "Stone" elseif left.Flowers > 0 and r2:NextNumber() < 0.24 then "Flowers" else "Tuft"
			if left[kind] > 0 then
				left[kind] -= 1
				if kind == "Tuft" then -- vzdy maly hloucek
					for k = 1, 2 do local at = hit.Position + V((k - 1) * 1.6, 0, r2:NextNumber(-1, 1)) plant(green, "Tuft" .. k, V(at.X, ground(at.X, at.Z), at.Z), r2:NextNumber(0.8, 1.35)) end left.Tuft -= 1
				elseif kind == "Flowers" then plant(green, "Flowers", hit.Position, r2:NextNumber(0.85, 1.25), nil, FLOWERS[r2:NextInteger(1, 5)])
				else plant(green, "Stone" .. r2:NextInteger(1, 2), hit.Position - V(0, 0.2, 0), r2:NextNumber(0.7, 1.25)) end
			end
		end
	end
	for i, h in HILLS do -- na kazdem kopecku skalka, strom a kytky
		local a = math.rad(h[1])
		local x, z = math.sin(a) * h[2], math.cos(a) * h[2]
		plant(green, "Stone2", V(x + 5, ground(x + 5, z - 5) - 0.4, z - 5), 1.3 * h[3])
		if i < 5 then plant(green, "Tree" .. ({ 3, 2, 1, 3 })[i], V(x - 3, ground(x - 3, z + 2) - 0.3, z + 2), 0.95) end
		for k = 1, 3 do local q = k * 2.1 + i local fx, fz = x + math.cos(q) * 8 * h[3], z + math.sin(q) * 8 * h[3] plant(green, "Flowers", V(fx, ground(fx, fz), fz), 1.1, nil, FLOWERS[(i + k) % 5 + 1]) end
	end
	for _, d in green:GetDescendants() do if d:IsA("BasePart") and d.Size.Magnitude < 4 then d.CastShadow = false end end
	green.Parent = island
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
	m:SetAttribute("Color", color) -- plot a branu stavi tools/build_fence.luau
	for _, s in { -7, 7 } do lantern(m, cf * CFrame.new(s, 8.6, -21.4), false) end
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

-- ===== Plaz =====
do
	local RED = C(240, 92, 74)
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
local ROCK = { M.Sandstone, M.Limestone, M.Slate, M.Basalt, M.Asphalt, M.Glacier, M.Concrete }
T:SetMaterialColor(M.Concrete, C(116, 90, 172))
T:SetMaterialColor(M.Glacier, C(126, 188, 226)) T:SetMaterialColor(M.Snow, C(236, 243, 255))
T:SetMaterialColor(M.Asphalt, C(78, 66, 72))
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
local function high(x, z) local hit = workspace:Raycast(V(x, 260, z), V(0, -300, 0), onlyTerrain) return if hit then hit.Position.Y else 0 end
local HOT, LAVA, CRUST = C(255, 122, 32), C(255, 98, 24), C(58, 50, 56)
-- sestiboky cedicovy sloup, jeden dil na mnoho mist
local column
do
	local list = {}
	for k = 0, 2 do local p = Instance.new("Part") p.Size, p.CFrame, p.Material, p.Color = V(4, 10, 4 * 0.57735), CFrame.Angles(0, k * math.pi / 3, 0), M.Slate, C(92, 84, 96) p.Parent = workspace list[k + 1] = p end
	column = list[1]:UnionAsync({ list[2], list[3] }, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic)
	for _, p in list do p:Destroy() end
	column.Anchored, column.CanTouch, column.CastShadow, column.UsePartColor, column.Name = true, false, true, true, "Column"
end
local function columns(m, cf, n, wide, tall, seed)
	local order = Random.new(seed)
	for q = -n, n do for s = -n, n do
		local far = math.max(math.abs(q), math.abs(s), math.abs(q + s))
		if far > n or order:NextNumber() < 0.12 * far then continue end
		local c = column:Clone()
		local h = tall * (1 - far / (n + 1) * 0.75) * order:NextNumber(0.8, 1.15) + 5
		c.Size = V(wide * column.Size.X / 4 * 0.98, h, wide * column.Size.Z / 4 * 0.98)
		local at = cf * CFrame.new((q + s / 2) * wide, 0, s * wide * 0.866)
		c.CFrame = at * CFrame.new(0, high(at.X, at.Z) * 0.8 + h / 2 - 5, 0) * CFrame.Angles(0, math.pi / 6, 0)
		c.Color = C(126, 112, 122):Lerp(C(80, 70, 84), order:NextNumber())
		c.Parent = m
	end end
end
local function fire(m, cf, smoke, size) -- jiskry a kour
	local p = part(m, V(size, 1, size), cf, LAVA, M.Neon) p.Transparency = 1
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture, sparks.Rate, sparks.Lifetime, sparks.Speed, sparks.SpreadAngle = "rbxasset://textures/particles/sparkles_main.dds", 7, NumberRange.new(2, 4), NumberRange.new(size * 0.5, size * 1.2), Vector2.new(30, 30)
	sparks.Size, sparks.LightEmission, sparks.Color, sparks.Acceleration = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5 + size * 0.04), NumberSequenceKeypoint.new(1, 0) }), 1, ColorSequence.new(HOT, LAVA), V(1.5, -1, 0)
	sparks.Parent = p
	if smoke then
		local s = Instance.new("ParticleEmitter")
		s.Texture, s.Rate, s.Lifetime, s.Speed, s.SpreadAngle, s.RotSpeed, s.Rotation = "rbxasset://textures/particles/smoke_main.dds", 2.2, NumberRange.new(7, 10), NumberRange.new(size * 0.45, size * 0.6), Vector2.new(12, 12), NumberRange.new(-12, 12), NumberRange.new(0, 360)
		s.Size, s.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, size * 0.8), NumberSequenceKeypoint.new(1, size * 2.6) }), NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.45), NumberSequenceKeypoint.new(1, 1) })
		s.Color, s.LightInfluence, s.Acceleration = ColorSequence.new(C(255, 150, 100), C(110, 88, 100)), 0.3, V(2, 0, 0)
		s.Parent = p
	end
	return p
end
-- sopka z terenu: kuzel, krater s lavou a potoky lavy az do more
local function volcano(m, r, tall, streams)
	local x, z, wide = r.position.X, r.position.Z, r.radius
	local mouth = wide * 0.2
	for h = -8, tall, 3 do
		local t = math.clamp(h / tall, 0, 1)
		T:FillCylinder(CFrame.new(x, h, z), 6, mouth + (wide - mouth) * (1 - t) ^ 1.7, M.Asphalt)
	end
	for k = 0, 10 do -- hrebeny od krateru k mori, at to neni kuzel ze soustruhu
		local a = k * 0.571 + wide
		for q = 0, 22 do
			local t = q / 25
			a += math.noise(q * 0.35, k * 3.7, wide) * 0.05
			local d = mouth + (wide - mouth) * (1 - t) ^ 1.7
			T:FillBall(V(x + math.cos(a) * d * 0.97, tall * t - 1, z + math.sin(a) * d * 0.97), math.max(wide * (0.1 - t * 0.05), 2.2), M.Asphalt)
		end
	end
	T:FillBall(V(x, tall + mouth * 0.35, z), mouth * 0.95, M.Air)
	local pool = part(m, V(1, mouth * 2, mouth * 2), CFrame.new(x, tall - mouth * 0.22, z) * UP, LAVA, M.Neon, CYL)
	local light = Instance.new("PointLight") light.Color, light.Range, light.Brightness, light.Parent = LAVA, 60, 2, pool
	fire(m, CFrame.new(x, tall + 1, z), true, mouth * 1.1)
	local wander = Random.new(math.floor(wide * 100))
	for s = 1, streams do
		local a, last = s / streams * 6.283 + wander:NextNumber(-0.4, 0.4), nil
		local list, path = {}, {}
		local bend = wander:NextNumber(0, 50)
		for i = 0, 90 do
			local q = i / 90
			local d = mouth * 0.8 + (wide * 1.12 - mouth * 0.8) * q
			local turn = a + math.noise(q * 3.2, bend, 1.7) * 0.5 * q
			local px, pz = x + math.cos(turn) * d, z + math.sin(turn) * d
			local w = wide * (0.05 + 0.045 * q) + 0.5
			path[#path + 1] = { px, pz, w }
			if i % 3 == 0 then T:FillBall(V(px, math.max(high(px, pz), 0) - w * 0.7, pz), w * (1.15 - 0.35 * q), M.CrackedLava) end -- chladnouci kraje
		end
		task.wait(0.15) -- teren se musi prepocitat, jinak lava zustane pod nim
		for i, s in path do -- zhava lava navrchu
			local at, w = V(s[1], math.max(high(s[1], s[2]), 0), s[2]), s[3]
			if not last then last = at
			elseif (at - last).Magnitude > w * 1.1 or i == #path then
				local long = (at - last).Magnitude
				list[#list + 1] = part(m, V(long + w * 0.6, w, w), CFrame.lookAt((last + at) / 2 - V(0, w * 0.1, 0), at) * CFrame.Angles(0, math.pi / 2, 0), LAVA, M.Neon, CYL)
				last = at
			end
		end
		local first = table.remove(list, 1)
		local river = first:UnionAsync(list, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic)
		first:Destroy() for _, p in list do p:Destroy() end
		river.Name, river.Anchored, river.CanCollide, river.CanTouch, river.CastShadow, river.Parent = "Lava", true, false, false, false, m
	end
end
-- ledove kry a ledovce: kvadr orezany rovinami (hranaty led) a stejny tvar se snehovou cepici
local ICE, SNOW = C(120, 190, 230), C(244, 249, 255)
local bergs, floe, spike = {}, nil, nil
do
	local function carve(size, planes) -- { normala, vzdalenost }
		local base = Instance.new("Part") base.Size, base.CFrame, base.Material, base.Color, base.Parent = size, CFrame.new(0, -500, 0), M.SmoothPlastic, ICE, workspace
		local cut = {}
		for _, q in planes do
			local p = Instance.new("Part") p.Size, p.Color = V(60, 60, 60), ICE
			p.CFrame = CFrame.new(0, -500, 0) * CFrame.lookAt(q[1] * (q[2] + 30), q[1] * 100, if math.abs(q[1].Y) > 0.95 then V(1, 0, 0) else V(0, 1, 0)) p.Parent = workspace
			cut[#cut + 1] = p
		end
		local u = base:SubtractAsync(cut, Enum.CollisionFidelity.Hull, Enum.RenderFidelity.Automatic)
		base:Destroy() for _, p in cut do p:Destroy() end
		u.Anchored, u.CanTouch, u.UsePartColor, u.SmoothingAngle, u.Parent = true, false, true, 0, nil
		return u, u.CFrame:PointToObjectSpace(V(0, -500, 0)) * -1
	end
	local r = Random.new(77)
	for kind = 1, 4 do
		local planes = {}
		for ring, q in { { 0.1, 4.7, 7 }, { 0.42, 4.5, 6 }, { 0.8 + kind * 0.08, 4.9, 5 } } do
			for k = 1, q[3] do
				local a, up = (k + r:NextNumber(-0.25, 0.25) + ring * 0.4) / q[3] * 6.283, q[1] + r:NextNumber(-0.08, 0.1)
				planes[#planes + 1] = { V(math.cos(a) * math.cos(up), math.sin(up), math.sin(a) * math.cos(up)), q[2] + r:NextNumber(-0.7, 0.3) }
			end
		end
		local body, shift = carve(V(12, 12, 12), planes)
		local tilt = r:NextNumber(0, 6.283)
		planes[#planes + 1] = { V(math.cos(tilt) * 0.28, -1, math.sin(tilt) * 0.28).Unit, -1.1 - kind * 0.15 }
		planes[#planes + 1] = { V(math.cos(tilt + 2.2) * 0.4, -1, math.sin(tilt + 2.2) * 0.4).Unit, -0.9 - kind * 0.15 }
		for _, q in planes do if q[1].Y > 0 then q[2] += 0.09 end end
		local cap, capShift = carve(V(12.2, 12.2, 12.2), planes)
		bergs[kind] = { body = body, at = shift, cap = cap, capAt = capShift }
	end
	local thorn = {} -- vysoky krystal: hranol, nahore spicka
	for ring, q in { { 0.05, 4.4, 6 }, { 0.36, 4.3, 6 }, { 0.62, 6.6, 5 } } do
		for k = 1, q[3] do local a, up = (k + ring * 0.37 + r:NextNumber(-0.16, 0.16)) / q[3] * 6.283, q[1] + r:NextNumber(-0.04, 0.05) thorn[#thorn + 1] = { V(math.cos(a) * math.cos(up), math.sin(up), math.sin(a) * math.cos(up)), q[2] + r:NextNumber(-0.4, 0.2) } end
	end
	local tower, towerAt = carve(V(12, 26, 12), thorn)
	spike = { body = tower, at = towerAt, tall = tower.Size.Y, wide = tower.Size.X }
	local flat = {}
	for k = 1, 8 do local a = (k + r:NextNumber(-0.3, 0.3)) / 8 * 6.283 flat[k] = { V(math.cos(a), 0.12, math.sin(a)).Unit, r:NextNumber(3.6, 4.8) } end
	local plate, at = carve(V(12, 2, 12), flat)
	floe = { body = plate, at = at }
end
-- cf = misto na hladine, size = sirka, vyska, hloubka; ctvrtina je pod vodou
local function berg(m, cf, size, kind, tint)
	local b, k = bergs[(kind - 1) % 4 + 1], size / 9.4
	local mid = cf * CFrame.new(0, size.Y * 0.28, 0)
	for _, q in { { b.body, b.at, (tint or ICE), M.Glass }, { b.cap, b.capAt, SNOW, M.SmoothPlastic } } do
		local c = q[1]:Clone() c.Size, c.CFrame, c.Color, c.Material, c.Name, c.Parent = q[1].Size * k, mid * CFrame.new(q[2] * k), q[3], M.SmoothPlastic, "Ice", m
		if q[1] == b.cap then c.CanCollide, c.CastShadow = false, false end
	end
end
local function plate(m, cf, wide)
	local k = wide / 8.4
	for n, q in { { 1, 0.7, C(110, 196, 232) }, { 0.93, 0.35, SNOW } } do
		local c = floe.body:Clone() c.Size, c.CFrame, c.Color, c.Name, c.CanCollide, c.CastShadow, c.Parent = floe.body.Size * V(k * q[1], q[2], k * q[1]), cf * CFrame.new(floe.at * V(k, 0, k)) * CFrame.new(0, n * 0.5 - 0.35, 0), q[3], "Ice", false, false, m
	end
end
local function icicle(m, cf, h) oval(m, V(h * 0.3, h * 1.5, h * 0.3), cf * CFrame.new(0, -h * 0.35, 0), C(206, 236, 255)) end
local function fir(m, cf, h) -- zasnezena jedlicka
	part(m, V(h * 0.3, h * 0.13, h * 0.13), cf * CFrame.new(0, h * 0.1, 0) * UP, DARK, M.Wood, CYL)
	for k = 0, 2 do
		local w = h * (0.6 - k * 0.16)
		oval(m, V(w, h * 0.36, w), cf * CFrame.new(0, h * (0.34 + k * 0.23), 0), C(46, 112, 112):Lerp(C(84, 150, 140), k / 2))
		oval(m, V(w * 0.86, h * 0.2, w * 0.86), cf * CFrame.new(0, h * (0.43 + k * 0.23), 0), SNOW)
	end
end
local function iceArch(m, cf, wide, tall, thick) -- oblouk z hranatych kusu, na nem snih a rampouchy
	for k = 0, 12 do
		local a = k / 12 * math.pi
		local at = cf * CFrame.new(math.cos(a) * wide, math.sin(a) * tall - 2, 0) * CFrame.Angles(0, 0, a + math.pi / 2)
		local fat = thick * (1.25 - math.sin(a) * 0.4)
		local b = bergs[k % 4 + 1]
		local c = b.body:Clone() c.Size, c.CFrame, c.Color, c.Name, c.Parent = V(fat * 1.5, fat, fat), at * CFrame.Angles(k * 1.3, 0, 0), ICE:Lerp(C(176, 222, 246), k % 3 / 3), "Ice", m
		if k > 1 and k < 11 then
			local over = cf * CFrame.new(math.cos(a) * (wide + fat * 0.12), math.sin(a) * (tall + fat * 0.12) - 1.6 + fat * 0.22, 0) * CFrame.Angles(0, 0, a + math.pi / 2)
			oval(m, V(fat * 1.7, fat * 0.72, fat * 0.95), over, SNOW)
			if k % 2 == 0 or k == 5 or k == 7 then icicle(m, cf * CFrame.new(math.cos(a) * (wide - fat * 0.3), math.sin(a) * (tall - fat * 0.38) - 2, (k % 3 - 1) * fat * 0.2), fat * (0.7 + k % 3 * 0.25)) end
		end
	end
end
local function fjord(m, r) -- velky ledovy ostrov: hora, mensi stity a brana smerem k domovu
	local home = CFrame.lookAt(r.position, V(0, 0, 0))
	T:FillCylinder(CFrame.new(r.position.X, -4, r.position.Z), 12, r.radius, M.Glacier)
	T:FillCylinder(CFrame.new(r.position.X, 2.5, r.position.Z), 4, r.radius * 0.92, M.Snow)
	for k = 0, 9 do local a = k * 0.628 T:FillBall(r.position + V(math.cos(a) * r.radius * 0.8, 0, math.sin(a) * r.radius * 0.8), 9 + k % 3 * 3, M.Snow) end
	task.wait(0.15)
	for _, q in { { 0, 16, 62, 108, 1 }, { -30, 14, 44, 70, 2 }, { 31, 18, 46, 78, 3 }, { -14, -10, 34, 44, 4 }, { 18, -8, 30, 36, 2 }, { -46, -6, 26, 32, 1 }, { 47, -4, 26, 38, 4 }, { 4, 42, 50, 56, 3 } } do
		berg(m, home * CFrame.new(q[1], 0, q[2]) * CFrame.Angles(0, q[5] * 1.9 + q[1], 0), V(q[3], q[4], q[3] * 0.9), q[5], ICE:Lerp(C(96, 160, 214), q[5] % 3 / 3))
	end
	iceArch(m, home * CFrame.new(0, 2, -r.radius * 0.86), 24, 30, 10)
	for k = 0, 8 do local a = -0.9 + k * 0.225 local at = (home * CFrame.new(math.sin(a) * r.radius * 0.84, 0, -math.cos(a) * r.radius * 0.84)).Position if math.abs(a) > 0.3 then fir(m, CFrame.new(at.X, high(at.X, at.Z) - 0.4, at.Z), 9 + k % 3 * 3) end end
	for k = -1, 1, 2 do lantern(m, CFrame.new((home * CFrame.new(k * 9, 0, -r.radius * 0.74)).Position + V(0, 4.6, 0)) * home.Rotation, true) end
end
-- bourkove utesy: fialove krystalove veze, barevne krystaly, obrovske mraky
local GEMS = { C(255, 150, 226), C(150, 228, 255), C(255, 208, 104) }
local function spire(m, cf, wide, tall, color, solid) -- cf = pata, cast je pod ni
	local c = spike.body:Clone()
	c.Size = V(wide * spike.body.Size.X / spike.wide, tall * 1.2, wide * spike.body.Size.Z / spike.wide)
	c.CFrame, c.Color, c.Name, c.CanCollide, c.CastShadow, c.Parent = cf * CFrame.new(0, tall * 0.4, 0), color, "Crystal", solid == true, solid == true, m
	return c
end
local function gems(m, cf, h, n) -- trs barevnych krystalu
	local color = GEMS[n % 3 + 1]
	for k = 0, 4 do
		local tall = h * (if k == 0 then 1 else 0.42 + k % 3 * 0.14)
		local c = spire(m, cf * CFrame.Angles(0, k * 1.57 + n, 0) * (if k == 0 then CFrame.new() else CFrame.new(h * 0.16, 0, 0) * CFrame.Angles(0, 0, -0.6)), tall * 0.34, tall, color:Lerp(C(255, 255, 255), k % 2 * 0.25))
		c.Material, c.Reflectance = M.SmoothPlastic, 0.12
	end
	local glow = part(m, V(1, 1, 1), cf * CFrame.new(0, h * 0.5, 0), color, M.SmoothPlastic) glow.Transparency = 1
	local light = Instance.new("PointLight") light.Color, light.Range, light.Brightness, light.Parent = color, h * 2, 0.7, glow
end
local function cloud(m, cf, wide, color) -- nadychany mrak
	for k = 0, 6 do local a = k * 0.9 local d = if k == 0 then 0 else wide * 0.3 local s = wide * (if k == 0 then 0.62 else 0.34 + k % 3 * 0.07) oval(m, V(s, s * 0.62, s * 0.86), cf * CFrame.new(math.cos(a) * d, math.sin(k * 2.3) * wide * 0.05, math.sin(a) * d * 0.6), color:Lerp(C(196, 176, 240), k % 3 * 0.16)) end
end
local function zigzag(m, cf, h, color) -- klikaty blesk jako znak
	local points = { { 0.16, 0.5 }, { -0.17, 0 }, { 0.17, 0.08 }, { -0.14, -0.5 } }
	for k = 1, 3 do
		local a, b = V(points[k][1], points[k][2], 0) * h, V(points[k + 1][1], points[k + 1][2], 0) * h
		part(m, V((b - a).Magnitude + h * 0.06, h * (if k == 2 then 0.13 else 0.15), h * 0.1), cf * CFrame.new((a + b) / 2) * CFrame.Angles(0, 0, math.atan2(b.Y - a.Y, b.X - a.X)), color, M.Neon)
	end
end
local STORM = C(108, 84, 168)
local function reef(m, r) -- velky ostrov: krystalove hory, vir mraku a blesk na nejvyssi z nich
	local home = CFrame.lookAt(r.position, V(0, 0, 0))
	T:FillCylinder(CFrame.new(r.position.X, -4, r.position.Z), 14, r.radius * 0.96, M.Concrete)
	for k = 0, 10 do local a = k * 0.571 T:FillBall(r.position + V(math.cos(a) * r.radius * 0.78, 0, math.sin(a) * r.radius * 0.78), 10 + k % 3 * 4, M.Concrete) end
	task.wait(0.15)
	local dark, pale = C(92, 66, 158), C(150, 118, 214)
	for k, q in { { 0, 12, 44, 128, 0, 0 }, { -27, 8, 32, 88, 0.12, 0 }, { 28, 14, 34, 98, -0.1, 0.05 }, { -14, 34, 30, 74, 0.05, 0.12 }, { 20, 38, 26, 62, -0.12, 0.1 }, { -44, -4, 22, 52, 0.2, -0.05 }, { 46, -2, 24, 56, -0.2, -0.05 }, { -8, -20, 20, 40, 0.1, -0.16 }, { 15, -18, 18, 34, -0.16, -0.14 } } do
		spire(m, home * CFrame.new(q[1], 0, q[2]) * CFrame.Angles(q[6], k * 1.3, q[5]), q[3], q[4], dark:Lerp(pale, k % 4 / 3), true)
	end
	for k = 0, 9 do local a = k * 0.628 + 0.2 local x, z = r.position.X + math.cos(a) * r.radius * 0.86, r.position.Z + math.sin(a) * r.radius * 0.86 gems(m, CFrame.new(x, high(x, z) - 0.5, z) * CFrame.Angles(math.sin(a) * 0.25, 0, -math.cos(a) * 0.25), 11 + k % 3 * 5, k) end
	for k = 0, 6 do local a = k * 0.898 cloud(m, CFrame.new(r.position + V(math.cos(a) * 58, 112 + k % 3 * 11, math.sin(a) * 58)) * CFrame.Angles(0, -a, 0), 62 + k % 2 * 16, STORM) end
	zigzag(m, home * CFrame.new(0, 46, -r.radius * 0.36), 30, C(255, 226, 110))
end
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
	{ -- lava: male sopky, cedicove schody, oblouk s lavopadem
		function(m, r) volcano(m, r, r.radius * 1.15, 3) end,
		function(m, r) columns(m, CFrame.new(r.position) * CFrame.Angles(0, r.radius, 0), 3, 5.2, r.radius * 1.1, r.radius) fire(m, on(r, 0.7, 0.5), false, 3) end,
		function(m, r)
			-- brana ze sloupu, pres kterou preteka lava; celem k domacimu ostrovu
			local cf = CFrame.lookAt(r.position, V(0, 0, 0))
			local h, wide = r.radius * 1.5, r.radius * 0.62
			local function pillar(at, tall, w, k)
				local c = column:Clone() c.Size, c.CFrame, c.Color, c.Parent = V(w, tall, w * 0.866), at, C(126, 112, 122):Lerp(C(80, 70, 84), k % 3 / 2), m
			end
			for _, side in { -1, 1 } do for k = 0, 5 do
				local tall = h * ({ 1.12, 0.9, 1, 0.62, 0.72, 0.45 })[k + 1] + 4
				pillar(cf * CFrame.new(side * (wide + ({ 0, 4.4, 0.4, 5.4, 2.6, 8 })[k + 1]), tall / 2 - 3, ({ 0, 1.6, 4.6, -3.2, -4.6, 0.6 })[k + 1]) * CFrame.Angles(0, k, side * -0.04), tall, 5.4, k)
			end end
			for k = 0, 2 do pillar(cf * CFrame.new(0, h * 0.86 + (if k == 1 then 3.6 else 0), k * 4.2 - 3.2) * CFrame.Angles(0, 0, math.pi / 2 + (k - 1) * 0.05), wide * 2 + 7, 4.8, k) end
			for k = -1, 1 do local fall = part(m, V(2.6, h * 0.92 - math.abs(k) * 3, 0.8), cf * CFrame.new(k * 2.3, h * 0.48 - math.abs(k) * 1.5, -6 - 0.15 * k), if k == 0 then HOT else LAVA, M.Neon) fall.Transparency = 0.05 end
			local spot = cf * CFrame.new(0, 0, -9) local pool = cf * CFrame.new(0, high(spot.X, spot.Z) - 0.6, -7) oval(m, V(15, 3.4, 12), pool * CFrame.new(0, 0.2, 0), CRUST, M.Slate) oval(m, V(12, 2.8, 9), pool * CFrame.new(0, 1.2, 0), LAVA, M.Neon)
			fire(m, on(r, 0, 0) * CFrame.new(0, 3, 0), false, 6)
		end,
	},
	{ -- led: shluk ledovcu, iglu, ledovy oblouk, snehulak v lesiku
		function(m, r) for k = 0, 3 do local a = k * 1.75 + r.radius local d = if k == 0 then 0 else r.radius * 0.72 local w = r.radius * (if k == 0 then 1.25 else 0.8) berg(m, CFrame.new(r.position + V(math.cos(a) * d, 0, math.sin(a) * d)) * CFrame.Angles(0, a, 0), V(w, w * (if k == 0 then 1.7 else 0.9 + k * 0.15), w * 0.92), k + 1, nil) end end,
		function(m, r)
			local cf = CFrame.new(r.position.X, high(r.position.X, r.position.Z) - 0.6, r.position.Z) * (CFrame.lookAt(r.position, V(0, 0, 0))).Rotation
			for row = 0, 4 do -- iglu z rad snehovych kostek
				local up = row * 0.3 local n = math.floor(12 * math.cos(up)) + 1
				for k = 1, n do
					local a = (k + row % 2 * 0.5) / n * 6.283
					if row < 2 and math.cos(a - 4.712) > 0.86 then continue end
					part(m, V(41 / n * math.cos(up) + 0.35, 2.3, 1.7), cf * CFrame.Angles(0, -a, 0) * CFrame.new(math.cos(up) * 6.4, 0.9 + math.sin(up) * 6.6, 0) * CFrame.Angles(0, 0, up) * CFrame.Angles(0, math.pi / 2, 0), C(226, 236, 250):Lerp(C(150, 190, 230), (k * 7 + row * 5) % 4 / 4), M.SmoothPlastic)
				end
			end
			oval(m, V(6.4, 2.6, 6.4), cf * CFrame.new(0, 7.2, 0), SNOW) oval(m, V(11.4, 12, 11.4), cf * CFrame.new(0, 0.6, 0), C(170, 200, 232))
			for k = -1, 1, 2 do part(m, V(1.6, 3.4, 4.6), cf * CFrame.new(k * 2.3, 1.6, -7.6), C(196, 220, 246), M.SmoothPlastic) end part(m, V(6.2, 1.5, 4.6), cf * CFrame.new(0, 3.9, -7.6), C(176, 206, 238), M.SmoothPlastic) oval(m, V(6, 2.2, 4.4), cf * CFrame.new(0, 4.6, -7.6), SNOW)
			part(m, V(3.2, 3.2, 0.4), cf * CFrame.new(0, 1.6, -6.4), LAMP, M.Neon) lantern(m, cf * CFrame.new(5, 4.4, -9), false)
			part(m, V(0.35, 7, 0.35), cf * CFrame.new(3, 9, 2), DARK, M.Wood) part(m, V(3, 1.8, 0.15), cf * CFrame.new(4.6, 11.4, 2), RED, M.SmoothPlastic)
			for k = -1, 1, 2 do part(m, V(0.4, 0.4, 6), cf * CFrame.new(-7 + k * 1.1, 0.8, -7), RED, M.Wood) end part(m, V(3, 0.35, 4.8), cf * CFrame.new(-7, 1.6, -7), WOOD, M.WoodPlanks) -- sanky
			fir(m, on(r, 0.5, 0.45), 10) fir(m, on(r, -0.55, 0.4), 13)
		end,
		function(m, r) iceArch(m, CFrame.lookAt(r.position, V(0, 0, 0)), r.radius * 0.72, r.radius * 1.15, 6.4) end,
		function(m, r)
			local cf = on(r, 0, -0.1) * (CFrame.lookAt(r.position, V(0, 0, 0))).Rotation
			for k, s in { 6, 4.4, 3.2 } do part(m, V(s, s, s), cf * CFrame.new(0, ({ 2.6, 6.6, 9.6 })[k], 0), SNOW, M.SmoothPlastic, BALL) end
			for k = -1, 1, 2 do part(m, V(0.5, 0.5, 0.5), cf * CFrame.new(k * 0.65, 10, -1.4), INK, M.SmoothPlastic, BALL) part(m, V(3.4, 0.3, 0.3), cf * CFrame.new(k * 3.2, 7.4, 0) * CFrame.Angles(0, 0, k * 0.5), DARK, M.Wood) end
			oval(m, V(0.6, 0.6, 2), cf * CFrame.new(0, 9.5, -2), C(255, 150, 60)) part(m, V(0.9, 3.4, 3.4), cf * CFrame.new(0, 8.2, 0) * UP, RED, M.Fabric, CYL) part(m, V(0.8, 2.6, 0.5), cf * CFrame.new(1, 7.1, -1.9), RED, M.Fabric)
			part(m, V(0.4, 3.8, 3.8), cf * CFrame.new(0, 11, 0) * UP, INK, M.SmoothPlastic, CYL) part(m, V(2, 2.5, 2.5), cf * CFrame.new(0, 12, 0) * UP, INK, M.SmoothPlastic, CYL) part(m, V(0.5, 2.6, 2.6), cf * CFrame.new(0, 11.4, 0) * UP, RED, M.SmoothPlastic, CYL)
			for k = 0, 4 do local a = k * 1.256 + 0.6 fir(m, on(r, math.cos(a) * 0.58, math.sin(a) * 0.58), 10 + k % 3 * 3) end
		end,
	},
	{ -- bourka: krystalove veze, stanice s hromosvodem, brana s mrakem, socha mraku
		function(m, r) for k = 0, 3 do local a = k * 1.8 + r.radius local d = if k == 0 then 0 else r.radius * 0.5 spire(m, CFrame.new(r.position + V(math.cos(a) * d, 2, math.sin(a) * d)) * CFrame.Angles(math.sin(a) * 0.14 * k, k, -math.cos(a) * 0.14 * k), r.radius * (if k == 0 then 0.72 else 0.46), r.radius * (if k == 0 then 2.5 else 1.1 + k * 0.2), C(92, 66, 158):Lerp(C(158, 126, 220), k / 3), true) end end,
		function(m, r)
			local cf = CFrame.new(r.position.X, high(r.position.X, r.position.Z) - 0.4, r.position.Z) * (CFrame.lookAt(r.position, V(0, 0, 0))).Rotation
			part(m, V(12, 0.8, 11), cf * CFrame.new(0, 0.4, 0), DARK, M.WoodPlanks, nil, true)
			part(m, V(9, 6, 7), cf * CFrame.new(0, 3.6, 1), C(214, 160, 104), M.WoodPlanks, nil, true)
			for k = -1, 1, 2 do part(m, V(11, 0.7, 5.4), cf * CFrame.new(0, 7.9, 1 + k * 2) * CFrame.Angles(k * 0.62, 0, 0), C(70, 120, 150), M.WoodPlanks) part(m, V(1.8, 1.8, 0.3), cf * CFrame.new(k * 2.9, 4.2, -2.6), LAMP, M.Neon) part(m, V(2.2, 0.3, 0.5), cf * CFrame.new(k * 2.9, 3.1, -2.7), DARK, M.Wood) end
			part(m, V(2.2, 4, 0.3), cf * CFrame.new(0, 2.8, -2.6), C(70, 120, 150), M.WoodPlanks) part(m, V(0.4, 0.4, 0.4), cf * CFrame.new(0.7, 2.8, -2.9), BRASS, M.Metal, BALL)
			part(m, V(15, 0.6, 0.6), cf * CFrame.new(0, 13.5, 2) * UP, BRASS, M.Metal, CYL) for k = 0, 2 do part(m, V(0.5, 3 - k * 0.6, 3 - k * 0.6), cf * CFrame.new(0, 12 + k * 2.4, 2) * UP, C(236, 128, 90), M.Metal, CYL) end
			part(m, V(2.2, 2.2, 2.2), cf * CFrame.new(0, 21.6, 2), GEMS[2], M.Neon, BALL)
			lantern(m, cf * CFrame.new(5, 4.6, -4.6), false) barrel(m, (cf * CFrame.new(-4.6, 0, -3.6)).X, (cf * CFrame.new(-4.6, 0, -3.6)).Z, (cf * CFrame.new(0, 0.8, 0)).Y)
			local flag = cf * CFrame.new(-4.4, 12, 3) part(m, V(9, 0.4, 0.4), flag * CFrame.new(0, -3, 0) * UP, DARK, M.Wood, CYL) for k = 0, 2 do part(m, V(1.7, 2 - k * 0.5, 2 - k * 0.5), flag * CFrame.new(-0.9 - k * 1.6, 1 - k * 0.2, 0) * CFrame.Angles(0, 0, 0.12), if k == 1 then CREAM else RED, M.SmoothPlastic, CYL) end -- vetrny rukav
		end,
		function(m, r)
			local cf = CFrame.lookAt(r.position, V(0, 0, 0))
			for k = -1, 1, 2 do spire(m, cf * CFrame.new(k * r.radius * 0.72, 0, 0) * CFrame.Angles(0, k, 0) * CFrame.Angles(0, -k, k * 0.2), r.radius * 0.5, r.radius * 2, C(112, 84, 182), true) spire(m, cf * CFrame.new(k * r.radius * 0.95, 0, 4) * CFrame.Angles(0, 0, k * -0.25), r.radius * 0.36, r.radius * 1.1, C(150, 118, 214), true) end
			cloud(m, cf * CFrame.new(0, r.radius * 1.55, 0), r.radius * 1.5, C(214, 200, 250)) zigzag(m, cf * CFrame.new(0, r.radius * 0.86, -1), r.radius * 0.8, C(255, 226, 110))
		end,
		function(m, r)
			local cf = on(r, 0, 0) * (CFrame.lookAt(r.position, V(0, 0, 0))).Rotation
			for k = 0, 2 do part(m, V(2.4, 13 - k * 3, 13 - k * 3), cf * CFrame.new(0, 0.8 + k * 2.2, 0) * UP, C(150, 134, 190):Lerp(C(110, 92, 160), k / 2), M.Slate, CYL, true) end
			spire(m, cf * CFrame.new(0, 5.6, 0), 5, 13, GEMS[2]) for k = 0, 5 do local a = k * 1.047 part(m, V(1.6, 5, 1.6), cf * CFrame.new(math.cos(a) * 8.4, 2, math.sin(a) * 8.4) * CFrame.Angles(0, -a, 0.1), C(126, 108, 176), M.Slate) part(m, V(1, 1, 1), cf * CFrame.new(math.cos(a) * 8.4, 5.4, math.sin(a) * 8.4), GEMS[k % 3 + 1], M.Neon, BALL) end
			for k = 0, 2 do local a = k * 2.09 cloud(m, cf * CFrame.new(math.cos(a) * 9, 17 + k * 2, math.sin(a) * 9), 9, C(214, 200, 250)) end
		end,
	},
}
local ROCK_BASE = { C(214, 178, 128), C(104, 102, 122), C(74, 68, 96), C(58, 50, 56) }
local function shard(m, cf, h) -- trs obsidianu, u paty zhne
	oval(m, V(h * 0.9, h * 0.16, h * 0.8), cf, LAVA, M.Neon)
	for k = 0, 3 do
		local tall = h * (if k == 0 then 1.15 else 0.45 + k * 0.12)
		local c = column:Clone()
		c.Size, c.Material, c.Color, c.Reflectance = V(h * 0.26, tall, h * 0.24), M.Glass, C(52, 42, 58), 0.08
		c.CFrame = cf * (if k == 0 then CFrame.Angles(0.12, 0, 0.1) else CFrame.Angles(0, k * 2.09, 0) * CFrame.new(h * 0.16, 0, 0) * CFrame.Angles(0, 0, -0.45)) * CFrame.new(0, tall * 0.42, 0)
		c.Parent = m
	end
end
-- ===== Calm Lagoon: hraz, brany, kanon, jeskyne, vrak, truhly =====
T:SetMaterialColor(M.Limestone, C(226, 202, 164))
local function cliff(m, r, i) -- skala ve dvou stupnich, nahore trava
	local x, z, tall = r.position.X, r.position.Z, r.tall
	local a = i * 2.4
	local low = tall * (0.45 + i % 3 * 0.09)
	T:FillCylinder(CFrame.new(x, -4, z), 6, r.radius + 4, M.Sand)
	T:FillCylinder(CFrame.new(x, (low - 14) / 2, z), low + 14, r.radius, M.Limestone)
	T:FillCylinder(CFrame.new(x, low - 1, z), 5, r.radius + 1, M.Grass)
	local tx, tz = x + math.cos(a) * r.radius * 0.2, z + math.sin(a) * r.radius * 0.2
	T:FillCylinder(CFrame.new(tx, tall / 2, tz), tall, r.radius * 0.68, M.Limestone)
	T:FillCylinder(CFrame.new(tx, tall, tz), 6, r.radius * 0.72, M.Grass)
	return function() -- zelen az po dokresleni terenu
		if i % 3 == 0 then palm(m, V(tx, high(tx, tz) - 0.5, tz)) end
		local b = a + math.pi local bx, bz = x + math.cos(b) * r.radius * 0.62, z + math.sin(b) * r.radius * 0.62
		if i % 2 == 0 then plant(m, "Bush" .. i % 4 // 2 + 1, V(bx, high(bx, bz) - 0.4, bz), 0.8 + i % 3 * 0.15, nil, if i % 4 == 0 then C(255, 160, 180) else C(255, 222, 120)) end
	end
end
local function stoneArch(at, side, half, foot, rise, thick) -- prirodni kamenny oblouk
	for k = 0, 22 do
		local a = k / 22 * math.pi
		local p = at + side * math.cos(a) * half + V(0, foot + math.sin(a) * rise, 0)
		T:FillBall(p, thick * (1.1 + math.sin(k * 1.9) * 0.12), M.Limestone)
		if math.sin(a) > 0.55 then T:FillBall(p + V(0, thick * 0.55, 0), thick * 0.82, M.Grass) end
	end
end
local function treasure(m, spot, index)
	local hit = workspace:Raycast(spot.position + V(0, 14, 0), V(0, -30, 0), onlyTerrain) -- zdola, jedna truhla je v jeskyni
	local at = V(spot.position.X, if hit then hit.Position.Y else 1, spot.position.Z)
	local cf = CFrame.lookAt(at, V(spot.look.X, at.Y, spot.look.Z))
	local box = Instance.new("Model") box.Name = "Treasure"
	local base = part(box, V(8, 3.8, 5), cf * CFrame.new(0, 1.7, 0), WOOD, M.WoodPlanks, nil, true) base.Name = "Base"
	for _, k in { -3.4, 0, 3.4 } do part(box, V(0.8, 4, 5.3), cf * CFrame.new(k, 1.7, 0), BRASS, M.Metal) end
	part(box, V(8.3, 0.5, 5.3), cf * CFrame.new(0, 3.5, 0), BRASS, M.Metal)
	local gold = oval(box, V(7, 2.4, 4.2), cf * CFrame.new(0, 3.5, 0), GOLD, M.Metal) gold.Name = "Gold"
	local lid = Instance.new("Model") lid.Name = "Lid"
	local hinge = cf * CFrame.new(0, 3.8, 2.5)
	part(lid, V(7.9, 5, 5), cf * CFrame.new(0, 3.9, 0), WOOD, M.WoodPlanks, CYL)
	for _, k in { -3.4, 0, 3.4 } do part(lid, V(0.8, 5.3, 5.3), cf * CFrame.new(k, 3.9, 0), BRASS, M.Metal, CYL) end
	part(lid, V(1.6, 2, 0.6), cf * CFrame.new(0, 3.9, -2.7), GOLD, M.Metal) part(lid, V(0.5, 0.8, 0.7), cf * CFrame.new(0, 3.7, -2.75), INK, M.SmoothPlastic)
	lid.WorldPivot = hinge lid.Parent = box
	box:SetAttribute("Index", index) box:SetAttribute("Hinge", base.CFrame:ToObjectSpace(hinge))
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText, prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = "Open", "Treasure Chest", 0.5, 36, false
	prompt.KeyboardKeyCode, prompt.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	prompt:SetAttribute("Chest", index) prompt.Parent = base
	local light = Instance.new("PointLight") light.Color, light.Range, light.Brightness, light.Parent = C(255, 214, 110), 22, 1.4, base
	for name, rate in { Shine = 5, Burst = 0 } do
		local e = Instance.new("ParticleEmitter") e.Name, e.Rate, e.Texture, e.LightEmission = name, rate, "rbxasset://textures/particles/sparkles_main.dds", 0.8
		e.Color, e.Lifetime, e.Speed, e.SpreadAngle = ColorSequence.new(C(255, 220, 110)), NumberRange.new(1, 1.8), if rate == 0 then NumberRange.new(10, 18) else NumberRange.new(2, 4), Vector2.new(40, 40)
		e.Size, e.Acceleration = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0) }), if rate == 0 then V(0, -16, 0) else V(0, 0, 0)
		e.Parent = base
	end
	box.ModelStreamingMode = Enum.ModelStreamingMode.Atomic box:AddTag("Treasure") box.Parent = m
end
local function wreck(m, spot) -- rozlomena lod naklonena na utesu: zebra, prkna s dirami, zlomeny stezen
	local cf = CFrame.lookAt(spot.position + V(0, 1.6, 0), V(spot.look.X, 1.6, spot.look.Z)) * CFrame.Angles(0, 1.25, 0) * CFrame.Angles(0.1, 0, 0.3)
	local old, pale, moss = C(122, 92, 68), C(158, 124, 92), C(96, 132, 84)
	local function half(i) return 7.6 * (1 - (math.abs(i) / 7.4) ^ 2.4) + 0.5 end
	part(m, V(1.4, 1.6, 50), cf * CFrame.new(0, -1, 0), DARK, M.Wood)
	for i = -6, 6 do for _, s in { -1, 1 } do -- zebra
		local w = half(i)
		part(m, V(0.9, 11 - i % 3, 0.9), cf * CFrame.new(s * (w * 0.62 + 1), 4.2, i * 3.9) * CFrame.Angles(0, 0, -s * 0.34), DARK, M.Wood)
	end end
	for i = -6, 5 do for _, s in { -1, 1 } do for row = 0, 4 do -- prkna, nektera chybi
		if (i * 7 + row * 5 + s) % 6 == 0 or (s == 1 and i >= 0 and i <= 2 and row < 4) or (i > 2 and row == 4) then continue end
		local function edge(j) return V(s * (half(j) * (0.5 + row * 0.13) + 0.6 + row * 0.3), 0.6 + row * 2, j * 3.9) end
		local a, b = edge(i), edge(i + 1)
		part(m, V(0.5, 2.1, (b - a).Magnitude + 0.4), cf * CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, 0, s * -0.3), if (i * 3 + row) % 13 == 0 then moss else old:Lerp(pale, (row * 2 + i // 3) % 4 / 3), M.WoodPlanks, nil, true)
	end end end
	for i = -5, 0 do part(m, V(half(i) * 1.8, 0.5, 3.6), cf * CFrame.new(0, 7.6, i * 3.9), if i % 2 == 0 then pale else old, M.WoodPlanks) end
	for k = 0, 3 do part(m, V(half(4) * (1.2 + k * 0.16), 1.8, 0.5), cf * CFrame.new(0, 2 + k * 2, 21 - k * 0.4), old, M.WoodPlanks) end
	-- pahyl stezne, zlomena pulka visi pres bok, roztrzena plachta
	part(m, V(15, 1.7, 1.7), cf * CFrame.new(0, 13, -5) * UP, DARK, M.Wood, CYL)
	local top = cf * CFrame.new(5.4, 20, -5) * CFrame.Angles(0, 0, -1.05)
	part(m, V(17, 1.4, 1.4), top * CFrame.new(0, 3, 0) * UP, DARK, M.Wood, CYL) part(m, V(1, 14, 1), top * CFrame.new(0, 5, 0) * CFrame.Angles(math.pi / 2, 0, 0), DARK, M.Wood)
	for k = -2, 2 do part(m, V(0.2, 9 - math.abs(k) * 1.6 - k % 2 * 2, 2.7), top * CFrame.new(0.7, 0.8 + math.abs(k) * 0.7, k * 2.7) * CFrame.Angles(0, 0, 0.12), if k % 2 == 0 then C(236, 222, 192) else C(214, 196, 164), M.Fabric) end
	part(m, V(10, 0.8, 0.8), cf * CFrame.new(0, 9, -27) * CFrame.Angles(-1.2, 0, 0) * UP, DARK, M.Wood, CYL) -- celen
	lantern(m, cf * CFrame.new(-6, 11, -14), true) lantern(m, cf * CFrame.new(3, 10, 17), false)
	for k, q in { { -13, 9 }, { 12, -10 }, { 15, 6 } } do local at = spot.position + V(q[1], 0, q[2]) if k == 2 then crate(m, at.X, at.Z, 2.8, k, high(at.X, at.Z) - 0.4) else barrel(m, at.X, at.Z, high(at.X, at.Z) - 0.8) end end
end
local function gateway(m, degrees, first) -- kamenny oblouk s cedulemi: dovnitr nazev dalsiho more, ven nazev laguny
	local a = math.rad(degrees)
	local at = V(math.cos(a), 0, math.sin(a)) * (Config.ZONES[1].outer + 10)
	local face = CFrame.lookAt(at, V(0, 0, 0))
	stoneArch(at, face.RightVector, MapData.gateHalf - 1, 16, 38, 8)
	-- pismo ma strop 100 bodu, mensi platno = vetsi napis
	local names = { Config.ZONES[2].name:upper(), Config.ZONES[1].name:upper() }
	for k = 0, 1 do
		local cf = face * CFrame.Angles(0, k * math.pi, 0)
		local b = board(m, V(48, 10, 1), cf * CFrame.new(0, 36, -0.7), names[k + 1])
		for _, g in b:GetChildren() do if g:IsA("SurfaceGui") then g.MaxDistance, g.CanvasSize = 520, Vector2.new(480, 100) end end
	end
	for _, s in { -1, 1 } do
		part(m, V(6, 0.6, 0.6), face * CFrame.new(s * 15, 42.4, 0) * UP, INK, M.Metal, CYL)
		part(m, V(0.5, 11, 0.5), face * CFrame.new(s * 30, 33.6, 0), INK, M.Metal) lantern(m, face * CFrame.new(s * 30, 27.4, 0), true)
		local mark = part(m, V(1.6, 7, 7), face * CFrame.new(s * (MapData.gateHalf - 4), 16, -14.5) * CFrame.Angles(0, math.pi / 2, 0), RED, M.SmoothPlastic, CYL) part(m, V(1.7, 4.4, 4.4), mark.CFrame, CREAM, M.SmoothPlastic, CYL) -- zachranne kruhy na skalach
	end
end
do
	local m = Instance.new("Model") m.Name = "Lagoon" m.Parent = scenery
	local green = {}
	for i, r in MapData.rocks do
		if r.kind == "wall" then green[#green + 1] = cliff(m, r, i)
		elseif r.kind == "beach" then T:FillCylinder(CFrame.new(r.position.X, -6, r.position.Z), 16, r.radius, M.Sand) T:FillCylinder(CFrame.new(r.position.X, -4, r.position.Z), 7, r.radius + 5, M.Sand) end
		if i % 12 == 0 then task.wait() end
	end
	-- kanon: kamenne mosty nad vodou
	local c = MapData.canyon
	for _, degrees in c.arches do local a = math.rad(degrees) local out = V(math.cos(a), 0, math.sin(a)) stoneArch(out * c.middle, out, (c.outer - c.inner) / 2, 16, 26, 6.5) end
	-- jeskyne: kopec, do nej vyhloubeny tunel, nahore dira na svetlo
	local g = MapData.grotto
	local a = math.rad(g.angle) local out, side = V(math.cos(a), 0, math.sin(a)), V(-math.sin(a), 0, math.cos(a))
	local mid, long = out * (g.from + g.to) / 2, g.to - g.from
	for k = -2, 2 do for s = -2, 2 do
		local big = 34 - math.abs(s) * 3 - math.abs(k) * 2
		local p = mid + out * k * 19 + side * s * 21
		T:FillBall(p + V(0, 30 - math.abs(s) * 9 + math.sin(k * 2 + s) * 3, 0), big, M.Limestone)
		T:FillBall(p + V(0, 37 - math.abs(s) * 9 + math.sin(k * 2 + s) * 3, 0), big - 3.4, M.Grass)
	end end
	local tunnel = CFrame.fromMatrix(mid, side, out, side:Cross(out)) -- osa valce lezi podel tunelu
	for _, y in { 3, 24 } do T:FillCylinder(tunnel + V(0, y, 0), long - 14, g.half + 8, M.Limestone) end
	for _, y in { 3, 24 } do T:FillCylinder(tunnel + V(0, y, 0), long + 60, g.half + (if y > 3 then -1 else 1), M.Air) end -- vysoko, at se nad velky clun vejde i kamera
	T:FillBall(mid + side * 31 + V(0, 10, 0), 19, M.Air)
	T:FillCylinder(CFrame.new(mid + V(0, 60, 0)), 80, 12, M.Air)
	T:FillBlock(CFrame.fromMatrix(mid + V(0, -8, 0), side, V(0, 1, 0)) , V(g.half * 2 + 8, 16, long + 60), M.Water)
	T:FillCylinder(CFrame.new(mid + side * 34 + V(0, -6, 0)), 16, 12, M.Sand)
	task.wait(0.3)
	for _, f in green do f() end
	for k = 0, 7 do -- krystaly a lucerny uvnitr, zelen venku
		local s = if k % 2 == 0 then 1 else -1
		local p = mid + out * (k - 3.5) * 13 + side * s * (g.half - 1.5)
		if k ~= 4 then gems(m, CFrame.new(p) * CFrame.Angles(0, k, 0), 8 + k % 3 * 2.5, k) end end
	for _, d in m:GetDescendants() do if d:IsA("PointLight") and d.Brightness > 0.6 and (d.Parent.Position - mid).Magnitude < 70 then d.Brightness, d.Range = 0.35, 16 end
	end
	for _, k in { -30, 6, 34 } do local glow = part(m, V(1, 1, 1), CFrame.new(mid + out * k + V(0, 12, 0)), CREAM, M.SmoothPlastic) glow.Transparency = 1 local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Parent = C(150, 220, 240), 34, 0.3, glow end
	for k = 0, 2 do local ray = part(m, V(66, 13 - k * 4, 13 - k * 4), CFrame.new(mid + V(k * 2 - 3, 31, k * 1.4 - 2)) * CFrame.Angles(0, 0, 0.12) * UP, C(255, 246, 206), M.Neon, CYL) ray.Transparency = 0.975 end
	for k = 0, 8 do local t = k * 0.7 local p = mid + out * math.cos(t) * 34 + side * math.sin(t) * 40 if (p - mid).Magnitude > 16 then if k % 2 == 0 then palm(m, V(p.X, high(p.X, p.Z) - 0.5, p.Z)) else plant(m, "Bush1", V(p.X, high(p.X, p.Z) - 0.4, p.Z), 1.1, nil, C(255, 160, 180)) end end end
	for _, s in { -1, 1 } do lantern(m, CFrame.new(mid - out * (long / 2 + 4) + side * s * (g.half + 3) + V(0, 13, 0)), true) end
	for k, degrees in MapData.gates do gateway(m, degrees, k == 1) end
	wreck(m, MapData.wreck)
	task.wait(0.3)
	for k, spot in MapData.chests do
		treasure(m, spot, k)
		if k ~= 2 and k ~= 5 then local p = spot.position + (spot.position - spot.look).Unit * 5 palm(m, V(p.X + 4, high(p.X + 4, p.Z) - 0.5, p.Z)) end
	end
end
local order = {}
for _, r in MapData.rocks do
	if r.kind then continue end
	local m = Instance.new("Model") m.Name = "Rock_" .. r.zone
	if r.radius > 40 then -- velky ostrov
		m.Parent = scenery
		if r.zone == 6 then fjord(m, r) continue end
		if r.zone == 7 then reef(m, r) continue end
		volcano(m, r, r.radius * 1.5, 6)
		for k = 0, 5 do local a = k * 1.047 + 0.45 columns(m, CFrame.new(r.position + V(math.cos(a), 0, math.sin(a)) * r.radius * 0.98) * CFrame.Angles(0, a, 0), 2, 5.4, 12 + k % 3 * 6, k + 1) end
		continue
	end
	if r.zone ~= 6 then T:FillBall(r.position + V(0, -4, 0), r.radius, ROCK[r.zone] or M.Slate) end
	if r.zone == 1 then T:FillBall(r.position, r.radius * 0.85, M.Grass) T:FillCylinder(CFrame.new(r.position.X, -2, r.position.Z), 5, r.radius + 5, M.Sand) end
	if r.zone == 6 then T:FillCylinder(CFrame.new(r.position.X, -1, r.position.Z), 5, r.radius * 1.05, M.Glacier) if ((order[6] or -1) + 1) % 4 ~= 2 then T:FillBall(r.position + V(0, -r.radius * 0.45, 0), r.radius * 1.12, M.Snow) else T:FillCylinder(CFrame.new(r.position.X, 1.5, r.position.Z), 3, r.radius, M.Snow) end task.wait(0.05) end
	m.Parent = scenery
	order[r.zone] = (order[r.zone] or -1) + 1
	local n = order[r.zone]
	local kinds = places[r.zone] or {}
	if r.zone > 1 and r.zone < 5 and n % 4 > 0 and n % 4 < 3 and kinds[n % 4 + 1] then -- skalni zaklad, at stavba nevisi ve vzduchu ani pri hrube kresbe terenu
		local wide = math.min(r.radius * 1.3, 24)
		oval(m, V(wide, 11, wide), on(r, 0, 0) * CFrame.new(0, -4.4, 0), ROCK_BASE[r.zone - 1] or C(90, 90, 100), if r.zone == 2 then M.Sandstone else M.Slate)
	end
	if r.zone == 5 and not kinds[n % 4 + 1] then -- holy ostruvek popraskany zarem
		for k = 0, 4 do for q = 1, 7 do local a = k * 1.257 + math.noise(q * 0.4, k * 5.1, n) * 0.9 local at = on(r, math.cos(a) * q * 0.14, math.sin(a) * q * 0.14).Position T:FillBall(at - V(0, 1.6, 0), 2.6, M.CrackedLava) end end
	end
	if kinds[n % 4 + 1] then kinds[n % 4 + 1](m, r) end -- kazdy ctvrty ostruvek je jen priroda
	for k = 1, 3 do -- drobnosti okolo
		local a = k * 2.1 + n
		local cf = on(r, math.cos(a) * 0.62, math.sin(a) * 0.62)
		if r.zone == 1 then bush(m, cf.X, cf.Z, 2.6, if k == 1 then C(255, 150, 170) else nil)
		elseif r.zone == 2 then coral(m, cf, 6 + k * 1.5, ({ C(255, 110, 130), C(255, 165, 80), C(190, 120, 230) })[(k + n) % 3 + 1])
		elseif r.zone == 3 then shroom(m, cf, 2.4 + k * 0.6, C(120, 170, 235))
		elseif r.zone == 5 then if n % 4 ~= 2 then shard(m, cf * CFrame.Angles(math.cos(a) * 0.35, a, math.sin(a) * 0.35), 6 + k * 2) end
		elseif r.zone == 7 then gems(m, cf * CFrame.new(0, 0.2, 0) * CFrame.Angles(math.sin(a) * 0.25, 0, -math.cos(a) * 0.25), 5 + k * 2, k + n)
		elseif r.zone == 6 then if n % 4 == 2 then berg(m, CFrame.new(cf.X, 0, cf.Z) * CFrame.Angles(0, a, 0), V(9, 9 + k * 2, 8), k, nil) end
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
		elseif zone == 5 then -- plovouci kusy chladnouci lavy
			local s = 5 + i % 3 * 1.5
			oval(m, V(s * 1.04, 1.1, s * 0.84), cf * CFrame.new(0, 0.25, 0), LAVA, M.Neon)
			for k = 0, 3 do oval(m, V(s * 0.5, 1.5, s * 0.42), cf * CFrame.Angles(0, k * 1.57 + i, 0) * CFrame.new(s * 0.25, 0.5, 0), C(62, 54, 60), M.Slate) end
		elseif zone == 6 then -- ledove kry, na nekterych maly ledovec nebo jedlicka
			local wide = 8 + i % 4 * 2.5
			plate(m, cf, wide)
			if i % 3 == 0 then berg(m, cf * CFrame.new(wide * 0.12, 0, 0), V(5, 6, 4.4) * (0.8 + i % 2 * 0.3), i, nil) elseif i % 7 == 1 then fir(m, cf * CFrame.new(0, 0.5, 0), 7) end
		elseif zone == 7 then -- plovouci kamen s krystaly, nebo mracek tesne nad vodou
			if i % 3 == 0 then cloud(m, cf * CFrame.new(0, 5, 0), 10, C(206, 190, 246)) zigzag(m, cf * CFrame.new(0, 1.8, 0), 3.4, C(255, 226, 110))
			else oval(m, V(6.4, 2.6, 5), cf * CFrame.new(0, 0.1, 0), C(100, 80, 150), M.Slate) for k = 0, 2 do spire(m, cf * CFrame.Angles(0, k * 2.09, 0) * CFrame.new(0.9, 0.9, 0) * CFrame.Angles(0, 0, -0.35), 1.5, 4.5 - k * 0.8, GEMS[(i + k) % 3 + 1]) end end
		else -- ledove kry a hvezdny prach
			oval(m, V(7, 2, 5), cf * CFrame.new(0, 0.2, 0), C(214, 232, 255)) if i % 2 == 0 then crystal(m, cf * CFrame.new(0.6, 0.6, 0) * CFrame.Angles(0.15, 0, 0.1), 5, C(36, 100, 190)) end
		end
		m.WorldPivot = cf
		if zone ~= 2 or i % 3 == 0 then m:AddTag("Float") m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic end -- koraly drzi na dne, ostatni se houpe na vlnach
		m.Parent = scenery
	end end
end
for zone = 2, LAST - 1 do -- mezi prvnim a druhym morem je misto boji skalni hraz
	local radius, n = Config.ZONES[zone].outer + 10, 20 + zone * 10
	local group = Instance.new("Model") group.Name = "Buoys_" .. zone
	for i = 1, n do
		local m = Instance.new("Model") m.Name = "Buoy"
		local a = i / n * 6.283
		local at = V(math.cos(a) * radius, 0.6, math.sin(a) * radius)
		part(m, V(4, 4, 4), CFrame.new(at), Config.ZONES[zone + 1].color, M.SmoothPlastic, BALL)
		part(m, V(1.2, 4.2, 4.2), CFrame.new(at) * UP, CREAM, M.SmoothPlastic, CYL)
		part(m, V(5, 1, 1), CFrame.new(at + V(0, 3.5, 0)) * UP, CREAM, M.SmoothPlastic, CYL)
		if i % 3 == 0 then part(m, V(1.6, 1.6, 1.6), CFrame.new(at + V(0, 6.4, 0)), LAMP, M.Neon, BALL) end
		m.WorldPivot = CFrame.new(at.X, 0, at.Z)
		m:AddTag("Float")
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		m.Parent = group
	end
	group.Parent = scenery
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
