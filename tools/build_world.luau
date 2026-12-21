-- Postavi ostrov, more a okoli. Spousti se jen v rezimu uprav, stary svet nahradi.
local RS, Lighting, SP = game:GetService("ReplicatedStorage"), game:GetService("Lighting"), game:GetService("StarterPlayer")
local Fresh = RS.Shared:Clone() -- kopie, jinak by Studio vratilo starou verzi z pameti
local Config, MapData = require(Fresh.Config), require(Fresh.MapData)
for _, n in { "Island", "Scenery" } do local o = workspace:FindFirstChild(n) if o then o:Destroy() end end
for _, n in { "Remotes", "Inputs" } do local o = RS:FindFirstChild(n) if o then o:Destroy() end end
if not RS:FindFirstChild("CreatureModels") then local f = Instance.new("Folder") f.Name = "CreatureModels" f.Parent = RS end
local M, V, C = Enum.Material, Vector3.new, Color3.fromRGB

local remotes = Instance.new("Folder") remotes.Name = "Remotes"
for n, c in { State = "RemoteEvent", Spawns = "RemoteEvent", Notice = "RemoteEvent", Action = "RemoteFunction" } do local r = Instance.new(c) r.Name = n r.Parent = remotes end
remotes.Parent = RS
local inputs = Instance.new("Folder") inputs.Name = "Inputs"
local context = Instance.new("InputContext") context.Name = "Play" context.Parent = inputs
for n, keys in { Boat = { "F", "ButtonY" }, Book = { "B", "DPadUp" }, Home = { "H", "DPadDown" }, Pets = { "P", "DPadLeft" }, Close = { "Q", "ButtonB" }, Stick = { "Thumbstick1" } } do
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
local spawnPad = Instance.new("SpawnLocation")
spawnPad.Name, spawnPad.Size, spawnPad.CFrame, spawnPad.Anchored = "Spawn", V(14, 0.6, 14), CFrame.new(0, ground(0, 20) + 0.1, 20), true
spawnPad.Color, spawnPad.Material, spawnPad.Neutral, spawnPad.Duration = C(255, 235, 160), M.SmoothPlastic, true, 0
spawnPad.Parent = island
local dock = Instance.new("Model") dock.Name = "Dock"
local ramp = part(dock, V(14, 1, 34), CFrame.new(0, 4.35, 198) * CFrame.Angles(math.rad(5.2), 0, 0), C(185, 130, 80), M.WoodPlanks, nil, true) ramp.Name = "Ramp"
part(dock, V(14, 1, 152), CFrame.new(0, 2.8, 270), C(175, 120, 72), M.WoodPlanks, nil, true)
for z = 200, 340, 20 do for _, s in { -1, 1 } do
	part(dock, V(18, 1.6, 1.6), CFrame.new(s * 7.4, -4, z) * UP, C(110, 75, 48), M.Wood, CYL)
	if z % 40 == 0 then part(dock, V(1.8, 1.8, 1.8), CFrame.new(s * 7.4, 6.2, z), C(255, 225, 130), M.Neon, BALL) end
end end
-- schudky z vody
for _, s in { -1, 1 } do for i = 0, 3 do part(dock, V(3, 0.8, 8), CFrame.new(s * (8 + i * 2.2), 2.4 - i * 1.1, 220), C(150, 100, 62), M.WoodPlanks, nil, true) end end
local ring = part(dock, V(0.3, 26, 26), CFrame.new(Config.DOCK.X, 3.4, Config.DOCK.Z) * UP, C(255, 215, 70), M.Neon, CYL) ring.Transparency = 0.5 ring.Size = V(0.3, 12, 12)
dock.Parent = island

local function sign(parent, at, label, color)
	local g = Instance.new("BillboardGui") g.Size, g.StudsOffset, g.MaxDistance, g.LightInfluence, g.Adornee = UDim2.fromScale(15, 3.6), V(0, 4, 0), 220, 0, at
	local t = Instance.new("TextLabel") t.Size, t.BackgroundTransparency, t.TextScaled, t.Font, t.Text, t.TextColor3 = UDim2.fromScale(1, 1), 1, true, Enum.Font.BuilderSansExtraBold, label, color
	t.TextStrokeTransparency, t.TextStrokeColor3 = 0, C(22, 45, 80) t.Parent = g g.Parent = parent
end
sign(ring, ring, "Drop off creatures here", C(255, 230, 120))
for i, s in { { "boats", "Boats", C(45, 140, 230) }, { "upgrades", "Upgrades", C(60, 190, 95) }, { "eggs", "Eggs", C(255, 120, 170) }, { "rebirth", "Rebirth", C(255, 185, 50) }, { "book", "Discovery Book", C(150, 90, 220) } } do
	local angle = math.rad(({ 218, 142, 180, 256, 104 })[i])
	local x, z = math.sin(angle) * 42, math.cos(angle) * 42 + 12
	local y = ground(x, z)
	local cf = CFrame.lookAt(V(x, y, z), V(0, y, 20))
	local m = Instance.new("Model") m.Name = "Stand_" .. s[1]
	local counter = part(m, V(14, 4, 4), cf * CFrame.new(0, 2, -3), C(190, 135, 85), M.WoodPlanks, nil, true)
	for _, x in { -6.5, 6.5 } do for _, z in { -4, 4 } do part(m, V(0.8, 12, 0.8), cf * CFrame.new(x, 6, z), C(120, 82, 52), M.Wood, nil, true) end end
	for k = 0, 5 do part(m, V(2.6, 0.5, 12), cf * CFrame.new(-6.5 + k * 2.6, 12.4, 0) * CFrame.Angles(-0.16, 0, 0), if k % 2 == 0 then s[3] else C(255, 250, 240), M.Fabric) end
	local orb = part(m, V(2.6, 2.6, 2.6), cf * CFrame.new(0, 5.6, -3), s[3], M.Neon, BALL)
	sign(orb, orb, s[2], C(255, 255, 255)) orb.BillboardGui.StudsOffset = V(0, 10.5, 0)
	local p = Instance.new("ProximityPrompt") p.ActionText, p.ObjectText, p.HoldDuration, p.MaxActivationDistance, p.RequiresLineOfSight = "Open", s[2], 0, 13, false
	p.KeyboardKeyCode, p.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	p:SetAttribute("Panel", s[1]) p.Parent = counter
	m.Parent = island
end
for i = 1, 20 do
	local a = i / 20 * 6.283
	if math.cos(a) < 0.9 then palm(island, V(math.sin(a) * 177, ground(math.sin(a) * 177, math.cos(a) * 177) - 0.5, math.cos(a) * 177)) end
end

-- sest ohrad kolem namesti, brankou dovnitr
local pens = Instance.new("Folder") pens.Name = "Pens"
for i, degrees in { 145, 215, 100, 260, 55, 305 } do
	local a = math.rad(degrees)
	local x, z = math.sin(a) * 118, math.cos(a) * 118
	local y = ground(x, z)
	local cf = CFrame.lookAt(V(x, y, z), V(0, y, 0))
	local color = ({ C(255, 170, 170), C(170, 215, 255), C(185, 235, 170), C(255, 220, 150), C(215, 185, 255), C(255, 195, 230) })[i]
	local m = Instance.new("Model") m.Name = "Pen" .. i
	local floor = part(m, V(46, 0.6, 40), cf * CFrame.new(0, 0.1, 0), color:Lerp(C(120, 190, 100), 0.45), M.SmoothPlastic, nil, true) floor.Name = "Floor"
	m.PrimaryPart = floor
	local white = C(255, 250, 240)
	local function rail(size, at) for _, h in { 1.6, 3.2 } do part(m, size, cf * CFrame.new(at + V(0, h, 0)), white, M.SmoothPlastic, nil, true) end end
	rail(V(46, 0.6, 0.5), V(0, 0, 20)) rail(V(0.5, 0.6, 40), V(-23, 0, 0)) rail(V(0.5, 0.6, 40), V(23, 0, 0))
	rail(V(16, 0.6, 0.5), V(-15, 0, -20)) rail(V(16, 0.6, 0.5), V(15, 0, -20))
	for _, p in { { -23, 20 }, { 0, 20 }, { 23, 20 }, { -23, 0 }, { 23, 0 }, { -23, -20 }, { 23, -20 } } do part(m, V(1.2, 4.6, 1.2), cf * CFrame.new(p[1], 2.3, p[2]), color, M.SmoothPlastic, nil, true) end
	for _, s in { -7, 7 } do part(m, V(1.4, 12, 1.4), cf * CFrame.new(s, 6, -20), color, M.SmoothPlastic, nil, true) end
	local board = part(m, V(18, 4.4, 0.8), cf * CFrame.new(0, 13, -20), color, M.SmoothPlastic) board.Name = "Board"
	local g = Instance.new("SurfaceGui") g.Face, g.CanvasSize, g.LightInfluence = Enum.NormalId.Front, Vector2.new(720, 176), 0
	local t = Instance.new("TextLabel") t.Name, t.Size, t.BackgroundTransparency, t.TextScaled, t.Font, t.Text, t.TextColor3 = "SignText", UDim2.fromScale(1, 1), 1, true, Enum.Font.BuilderSansExtraBold, "Free Pen", C(22, 45, 80)
	t.Parent = g g.Parent = board
	local post = part(m, V(2.4, 3.4, 2.4), cf * CFrame.new(10, 1.7, -23), white, M.SmoothPlastic, nil, true)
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

Lighting.ClockTime, Lighting.Brightness, Lighting.GlobalShadows = 14, 2.4, true
Lighting.Ambient, Lighting.OutdoorAmbient = C(95, 105, 125), C(135, 145, 165)
for _, c in Lighting:GetChildren() do if c:IsA("Atmosphere") or c:IsA("Sky") then c:Destroy() end end
local air = Instance.new("Atmosphere") air.Density, air.Haze, air.Color = 0.28, 1.2, C(200, 225, 245) air.Parent = Lighting
Instance.new("Sky").Parent = Lighting
SP.CameraMaxZoomDistance = 70
game:GetService("StarterGui").ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
game:GetService("Players").CharacterAutoLoads = true
local n = 0 for _, d in workspace:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
return "parts " .. n .. " streaming " .. tostring(workspace.StreamingEnabled)
