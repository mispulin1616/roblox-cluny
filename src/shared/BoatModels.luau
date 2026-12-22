--!strict
-- Podoba vsech clunu. Server z ni stavi skutecny clun, obchod jeho nahled.
-- Prid miri k -Z. fit = urovne vylepseni, kazde je na clunu videt.
local Config = require(script.Parent.Config)
local BoatModels = {}
local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
local WOOD, DARK, PALE, CREAM, INK = C(190, 128, 72), C(112, 70, 42), C(222, 170, 110), C(255, 243, 214), C(27, 48, 66)
local GOLD, BRASS, CORAL, FOAM, LAMP, ROPE = C(255, 201, 60), C(214, 164, 72), C(240, 92, 74), C(70, 190, 175), C(255, 220, 130), C(228, 204, 156)
local UP = CFrame.Angles(0, 0, math.pi / 2)
local FORE = CFrame.Angles(0, math.pi / 2, 0)

local function add(model: Model, root: BasePart, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material?, class: string?): BasePart
	local part = Instance.new(if class == "Wedge" then "WedgePart" else "Part") :: BasePart
	if class == "Cylinder" or class == "Ball" then (part :: Part).Shape = Enum.PartType[class] end
	part.Size, part.Color, part.Material = size, color, material or M.SmoothPlastic
	part.CFrame = root.CFrame * offset
	part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = false, false, false, true
	part.CastShadow = false
	if part:IsA("Part") then
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	end
	if class == "Oval" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, part
	end
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = root, part, part
	part.Parent = model
	return part
end

-- Trup: dno, boky se spickou, lem nahore a pruh na boku
local function hull(model: Model, root: BasePart, s: Vector3, high: number, main: Color3, trim: Color3, deck: Color3, material: Enum.Material)
	local bow = s.Z * 0.3
	local body = s.Z - bow
	local mid = high / 2 - 0.9
	add(model, root, V(s.X - 0.4, 0.8, body - 0.1), CFrame.new(0, -0.9, bow / 2), deck, M.WoodPlanks)
	for _, side in { -1, 1 } do
		add(model, root, V(0.7, high, body), CFrame.new(side * (s.X / 2 - 0.35), mid, bow / 2), main, material)
		add(model, root, V(0.95, 0.45, body + 0.2), CFrame.new(side * (s.X / 2 - 0.35), mid + high / 2, bow / 2), trim, material)
		add(model, root, V(0.2, 0.5, body), CFrame.new(side * (s.X / 2 + 0.02), mid + high * 0.12, bow / 2), trim, material)
		local tip = CFrame.fromMatrix(Vector3.zero, V(0, side, 0), V(0, 0, -1), V(-side, 0, 0))
		add(model, root, V(high, bow, s.X / 2), CFrame.new(side * s.X / 4, mid, -s.Z / 2 + bow / 2) * tip, main, material, "Wedge")
		add(model, root, V(0.45, bow + 0.3, s.X / 2 + 0.15), CFrame.new(side * (s.X / 4 + 0.03), mid + high / 2, -s.Z / 2 + bow / 2) * tip, trim, material, "Wedge")
	end
	add(model, root, V(s.X - 1.2, high, 0.7), CFrame.new(0, mid, s.Z / 2 - 0.35), main, material)
	add(model, root, V(s.X - 1, 0.45, 0.95), CFrame.new(0, mid + high / 2, s.Z / 2 - 0.35), trim, material)
end
-- Nafouknuta plachta ze tri pruhu
local function sail(model: Model, root: BasePart, at: CFrame, wide: number, high: number, a: Color3, b: Color3)
	for i = -1, 1 do
		add(model, root, V(wide / 3 + 0.05, high, 0.25), at * CFrame.new(i * wide / 3, 0, math.abs(i) * wide * 0.05) * CFrame.Angles(0, i * -0.3, 0), if i == 0 then b else a, M.SmoothPlastic)
	end
	add(model, root, V(wide + 0.8, 0.45, 0.45), at * CFrame.new(0, high / 2, 0.3), DARK, M.Wood, "Cylinder")
	add(model, root, V(wide + 0.4, 0.35, 0.35), at * CFrame.new(0, -high / 2, 0.3), DARK, M.Wood, "Cylinder")
end
local function lantern(model: Model, root: BasePart, x: number, y: number, z: number)
	add(model, root, V(0.6, 0.9, 0.6), CFrame.new(x, y, z), LAMP, M.Neon)
	add(model, root, V(0.9, 0.2, 0.9), CFrame.new(x, y + 0.5, z), INK, M.Metal)
	add(model, root, V(0.9, 0.2, 0.9), CFrame.new(x, y - 0.5, z), INK, M.Metal)
end
local function ring(model: Model, root: BasePart, at: CFrame, size: number, color: Color3)
	add(model, root, V(0.5, size, size), at, color, nil, "Cylinder")
	add(model, root, V(0.54, size * 0.5, size * 0.5), at, INK, nil, "Cylinder")
	add(model, root, V(0.52, size * 0.98, size * 0.2), at, CREAM)
end

local looks: { (Model, BasePart, Vector3) -> () } = {}
looks[1] = function(model, root, s) -- vor z klad
	for i = -2, 2 do
		local long = s.Z - math.abs(i) * 0.9
		add(model, root, V(long, 1.8, 1.8), CFrame.new(i * 1.75, -0.5, 0) * FORE, if i % 2 == 0 then WOOD else C(160, 104, 60), M.Wood, "Cylinder")
		add(model, root, V(long + 0.1, 1.2, 1.2), CFrame.new(i * 1.75, -0.5, 0) * FORE, PALE, M.Wood, "Cylinder")
	end
	for _, z in { -4.2, 5 } do
		add(model, root, V(s.X, 0.5, 1.1), CFrame.new(0, 0.55, z), DARK, M.Wood)
		for i = -2, 2 do add(model, root, V(0.5, 2, 1.5), CFrame.new(i * 1.75, 0.05, z), ROPE, M.SmoothPlastic) end
	end
	add(model, root, V(9.4, 0.5, 0.5), CFrame.new(-3.4, 5, -2.6) * UP, DARK, M.Wood, "Cylinder")
	sail(model, root, CFrame.new(-3.4, 6.6, -3), 4.8, 4.4, CREAM, C(255, 228, 176))
	add(model, root, V(1.1, 1, 0.3), CFrame.new(-2.2, 5.8, -3.05) * CFrame.Angles(0, 0, 0.2), CORAL, M.SmoothPlastic) -- zaplata
	add(model, root, V(1.6, 0.9, 0.12), CFrame.new(-2.6, 10, -2.6), CORAL, M.SmoothPlastic)
	add(model, root, V(2, 1.7, 1.7), CFrame.new(3, 1.4, -3) * UP, WOOD, M.WoodPlanks, "Cylinder")
	add(model, root, V(0.3, 1.8, 1.8), CFrame.new(3, 1.4, -3) * UP, INK, M.Metal, "Cylinder")
end
looks[2] = function(model, root, s) -- veslice
	hull(model, root, s, 2.6, C(66, 152, 160), CREAM, PALE, M.WoodPlanks)
	for _, z in { -3.4, 6.6 } do add(model, root, V(s.X - 1.2, 0.4, 1.6), CFrame.new(0, 0.5, z), WOOD, M.WoodPlanks) end
	for _, side in { -1, 1 } do
		add(model, root, V(9, 0.35, 0.35), CFrame.new(side * 7, 1.6, 0) * CFrame.Angles(0, side * 0.3, side * -0.25), PALE, M.Wood, "Cylinder")
		add(model, root, V(2.6, 0.2, 1.1), CFrame.new(side * 11.6, 0.4, -1.4) * CFrame.Angles(0, side * 0.3, side * -0.25), CORAL, M.Wood)
		add(model, root, V(0.6, 0.8, 0.8), CFrame.new(side * (s.X / 2 - 0.3), 1.9, 0.6), BRASS, M.Metal)
	end
	add(model, root, V(3.6, 0.3, 0.3), CFrame.new(0, 2.6, -s.Z / 2 + 2) * UP, DARK, M.Wood, "Cylinder")
	lantern(model, root, 0, 4.6, -s.Z / 2 + 2)
	add(model, root, V(0.5, 2, 2), CFrame.new(2.4, -0.2, -5) * UP, ROPE, M.SmoothPlastic, "Cylinder")
end
looks[3] = function(model, root, s) -- motorovy clun s kabinkou
	hull(model, root, s, 3, C(250, 246, 236), CORAL, PALE, M.SmoothPlastic)
	add(model, root, V(s.X - 2.4, 1.8, 2.6), CFrame.new(0, 0.6, -3.4), CORAL)
	add(model, root, V(s.X - 2.6, 2.6, 0.3), CFrame.new(0, 2.7, -3.6) * CFrame.Angles(-0.4, 0, 0), C(170, 226, 245), M.Glass).Transparency = 0.45
	for _, side in { -1, 1 } do
		add(model, root, V(6, 0.4, 0.4), CFrame.new(side * (s.X / 2 - 1), 4, -2.4) * UP, CREAM, M.SmoothPlastic, "Cylinder")
		add(model, root, V(6, 0.4, 0.4), CFrame.new(side * (s.X / 2 - 1), 4, 6) * UP, CREAM, M.SmoothPlastic, "Cylinder")
		add(model, root, V(3, 0.7, 2.4), CFrame.new(side * 3, 0, 8), CORAL, M.SmoothPlastic)
		ring(model, root, CFrame.new(side * (s.X / 2 + 0.2), 0.7, 3), 2.2, CORAL)
	end
	for i = -2, 2 do add(model, root, V((s.X - 1) / 5, 0.4, 10), CFrame.new(i * (s.X - 1) / 5, 7.2 - math.abs(i) * 0.12, 1.8), if i % 2 == 0 then CORAL else CREAM, M.SmoothPlastic) end
	add(model, root, V(2.6, 3.2, 2.2), CFrame.new(0, 1.6, s.Z / 2 + 0.6), INK, M.Metal)
	add(model, root, V(2.7, 0.6, 2.3), CFrame.new(0, 2.6, s.Z / 2 + 0.6), GOLD, M.Metal)
	lantern(model, root, 0, 2.6, -s.Z / 2 + 2.4)
end
looks[4] = function(model, root, s) -- zavodni clun
	hull(model, root, s, 3.2, C(24, 62, 96), GOLD, C(44, 92, 124), M.SmoothPlastic)
	add(model, root, V(s.X - 2, 1.4, 7), CFrame.new(0, 1, -6.4), C(24, 62, 96))
	add(model, root, V(1.8, 0.2, 7.2), CFrame.new(0, 1.75, -6.4), GOLD)
	add(model, root, V(s.X - 2.2, 2.6, 0.3), CFrame.new(0, 2.8, -2.6) * CFrame.Angles(-0.85, 0, 0), C(130, 230, 245), M.Glass).Transparency = 0.4
	for _, side in { -1, 1 } do
		add(model, root, V(0.25, 0.4, s.Z * 0.66), CFrame.new(side * (s.X / 2 + 0.12), -0.3, 3.8), C(80, 235, 245), M.Neon)
		add(model, root, V(0.5, 4.4, 1.8), CFrame.new(side * 4.2, 3.2, s.Z / 2 - 2) * CFrame.Angles(0.25, 0, 0), C(24, 62, 96))
		add(model, root, V(4, 2.2, 2.2), CFrame.new(side * 2.8, 0.7, s.Z / 2 + 1.2) * FORE, C(70, 84, 100), M.Metal, "Cylinder")
		add(model, root, V(0.6, 2.5, 2.5), CFrame.new(side * 2.8, 0.7, s.Z / 2 + 2.6) * FORE, GOLD, M.Metal, "Cylinder")
		add(model, root, V(2.8, 2, 0.7), CFrame.new(side * 3.2, 0.7, 8.6) * CFrame.Angles(0.2, 0, 0), CREAM, M.SmoothPlastic)
		add(model, root, V(2.8, 0.6, 2.4), CFrame.new(side * 3.2, -0.1, 7.4), CREAM, M.SmoothPlastic)
		add(model, root, V(0.8, 0.8, 0.4), CFrame.new(side * 2.4, 1.2, -s.Z / 2 + 4.4), LAMP, M.Neon)
	end
	add(model, root, V(s.X + 1.6, 0.4, 2.6), CFrame.new(0, 5.4, s.Z / 2 - 1.6), GOLD)
end
looks[5] = function(model, root, s) -- hvezdna plachetnice
	local plum, violet, sky = C(74, 52, 132), C(112, 82, 178), C(214, 196, 255)
	hull(model, root, s, 4.6, plum, GOLD, C(196, 150, 104), M.WoodPlanks)
	-- zadni kajuta s okenky
	add(model, root, V(s.X - 1.6, 4.4, 8), CFrame.new(0, 2.8, s.Z / 2 - 4.6), violet, M.WoodPlanks)
	add(model, root, V(s.X - 0.6, 0.6, 9), CFrame.new(0, 5.2, s.Z / 2 - 4.6), GOLD)
	for i = -1, 1 do add(model, root, V(2, 2, 0.3), CFrame.new(i * 3.8, 3, s.Z / 2 - 0.5), LAMP, M.Neon) end
	for _, side in { -1, 1 } do
		for i = 0, 2 do add(model, root, V(0.3, 1.5, 1.5), CFrame.new(side * (s.X / 2 + 0.05), 0.2, -2 + i * 5), LAMP, M.Neon, "Cylinder") end
		add(model, root, V(0.5, 2, 8.6), CFrame.new(side * (s.X / 2 - 0.8), 6.4, s.Z / 2 - 4.6), plum, M.WoodPlanks)
		lantern(model, root, side * (s.X / 2 - 1), 8.2, s.Z / 2 - 0.8)
	end
	for i, mast in { { -8, 17, 13 }, { 5, 14, 11 } } do
		local z, high, wide = mast[1], mast[2], mast[3]
		if i == 2 then z = s.Z / 2 - 6 end
		local base = if i == 1 then -0.5 else 5.4
		add(model, root, V(high, 0.8, 0.8), CFrame.new(0, base + high / 2, z) * UP, DARK, M.Wood, "Cylinder")
		sail(model, root, CFrame.new(0, base + high * 0.56, z - 0.9), wide, high * 0.42, sky, CREAM)
		sail(model, root, CFrame.new(0, base + high * 0.86, z - 0.8), wide * 0.68, high * 0.2, CREAM, sky)
		add(model, root, V(2.8, 1.2, 0.15), CFrame.new(1.4, base + high + 0.4, z), GOLD, M.SmoothPlastic)
	end
	add(model, root, V(1.8, 1.8, 0.35), CFrame.new(0, 9.1, -9.15) * CFrame.Angles(0, 0, math.pi / 4), GOLD, M.Neon) -- hvezda na plachte
	add(model, root, V(1.8, 1.8, 0.36), CFrame.new(0, 9.1, -9.15), GOLD, M.Neon)
	add(model, root, V(7, 0.7, 0.7), CFrame.new(0, 3, -s.Z / 2 - 1.4) * CFrame.Angles(0.3, 0, 0) * FORE, DARK, M.Wood, "Cylinder")
	add(model, root, V(2.2, 2.2, 2.2), CFrame.new(0, 1.9, -s.Z / 2 - 0.6), C(255, 240, 150), M.Neon, "Ball")
end

looks[6] = function(model, root, s) -- ledoborec
	local red, white, snow, ice = C(198, 58, 54), C(250, 244, 230), C(246, 250, 255), C(130, 226, 255)
	hull(model, root, s, 5, red, CREAM, PALE, M.SmoothPlastic)
	add(model, root, V(1.3, 5.6, 7), CFrame.new(0, 1.2, -s.Z / 2 + 1.4) * CFrame.Angles(0.42, 0, 0), C(120, 136, 152), M.Metal) -- ocelova prid na led
	add(model, root, V(1.5, 0.5, 7.2), CFrame.new(0, 3.9, -s.Z / 2 + 2.6) * CFrame.Angles(0.42, 0, 0), BRASS, M.Metal)
	-- kajuta a mustek
	add(model, root, V(13, 5.6, 9), CFrame.new(0, 2.6, 13), white, M.WoodPlanks)
	add(model, root, V(13.8, 0.5, 9.8), CFrame.new(0, 5.6, 13), red)
	add(model, root, V(11, 3.8, 7), CFrame.new(0, 7.7, 13), white, M.WoodPlanks)
	for i = -1, 1 do
		add(model, root, V(3, 1.9, 0.3), CFrame.new(i * 3.4, 8, 9.45), LAMP, M.Neon)
		add(model, root, V(2.4, 1.9, 0.3), CFrame.new(i * 3.4, 8, 16.5), LAMP, M.Neon)
		add(model, root, V(0.3, 1.9, 1.6), CFrame.new(5.5, 8, 13 + i * 2.2), LAMP, M.Neon)
		add(model, root, V(0.3, 1.9, 1.6), CFrame.new(-5.5, 8, 13 + i * 2.2), LAMP, M.Neon)
	end
	add(model, root, V(2.4, 4, 0.3), CFrame.new(0, 1.8, 8.45), DARK, M.WoodPlanks)
	add(model, root, V(0.3, 0.5, 0.5), CFrame.new(0.7, 1.8, 8.25) * FORE, BRASS, M.Metal, "Cylinder")
	add(model, root, V(12.6, 0.5, 8.8), CFrame.new(0, 9.8, 12.8), red)
	for i, at in { { -3.4, 11.4, 6, 5 }, { 2.6, 14, 7, 5.4 }, { 3.6, 10.8, 4.4, 3.4 }, { -3, 15, 5, 3.4 } } do -- snih na strese
		add(model, root, V(at[3], 1 + i % 2 * 0.3, at[4]), CFrame.new(at[1], 10.1, at[2]), snow, nil, "Oval")
	end
	add(model, root, V(5, 3, 3), CFrame.new(0, 12, 14.8) * UP, C(34, 62, 92), M.Metal, "Cylinder")
	add(model, root, V(1, 3.1, 3.1), CFrame.new(0, 12.8, 14.8) * UP, GOLD, M.Metal, "Cylinder")
	add(model, root, V(0.5, 3.3, 3.3), CFrame.new(0, 14.4, 14.8) * UP, INK, M.Metal, "Cylinder")
	add(model, root, V(8, 0.5, 0.5), CFrame.new(0, 13.6, 10.2) * UP, DARK, M.Wood, "Cylinder")
	add(model, root, V(4.4, 0.35, 0.35), CFrame.new(0, 15.4, 10.2), DARK, M.Wood, "Cylinder")
	add(model, root, V(3, 1.7, 0.15), CFrame.new(1.7, 16.7, 10.2), ice, M.SmoothPlastic)
	lantern(model, root, -1.9, 14.6, 10.2)
	for _, side in { -1, 1 } do
		ring(model, root, CFrame.new(side * 6.6, 3.4, 13), 2.6, CORAL)
		add(model, root, V(0.25, 0.45, 25), CFrame.new(side * (s.X / 2 + 0.12), 0.1, 5.6), ice, M.Neon)
		for i = 0, 3 do
			add(model, root, V(0.3, 1.7, 1.7), CFrame.new(side * (s.X / 2 + 0.04), 1.4, -3 + i * 5), BRASS, M.Metal, "Cylinder")
			add(model, root, V(0.36, 1.2, 1.2), CFrame.new(side * (s.X / 2 + 0.06), 1.4, -3 + i * 5), LAMP, M.Neon, "Cylinder")
		end
		add(model, root, V(24, 0.3, 0.3), CFrame.new(side * (s.X / 2 - 0.4), 5.7, 6) * FORE, CREAM, M.SmoothPlastic, "Cylinder")
		for i = 0, 4 do add(model, root, V(1.7, 0.3, 0.3), CFrame.new(side * (s.X / 2 - 0.4), 4.9, -6 + i * 6) * UP, CREAM, M.SmoothPlastic, "Cylinder") end
		add(model, root, V(1.8, 1.5, 1.5), CFrame.new(side * 3.6, 11, 9.4) * FORE, BRASS, M.Metal, "Cylinder") -- svetlomety
		add(model, root, V(0.3, 1.3, 1.3), CFrame.new(side * 3.6, 11, 8.4) * FORE, C(255, 246, 214), M.Neon, "Cylinder")
	end
	add(model, root, V(3.4, 1.6, 1.6), CFrame.new(0, 0.6, -10.5), ROPE, M.Fabric, "Cylinder") -- navijak kotvy
	for _, side in { -1, 1 } do add(model, root, V(0.4, 2.2, 2.2), CFrame.new(side * 1.9, 0.6, -10.5), INK, M.Metal, "Cylinder") end
end

looks[7] = function(model, root, s) -- lovec bouri: tyrkysovy trup, zlate ploutve, prid z krystalu
	local teal, deep, violet, warm = C(28, 116, 128), C(18, 66, 86), C(132, 92, 206), C(255, 226, 158)
	local gem = { C(255, 158, 226), C(150, 226, 255), C(255, 214, 110) }
	local back = s.Z / 2
	hull(model, root, s, 4.8, teal, GOLD, PALE, M.WoodPlanks)
	for i = -1, 1 do -- krystaly na pridi
		add(model, root, V(1.9 - math.abs(i) * 0.5, 1.9 - math.abs(i) * 0.5, 6.5 - math.abs(i) * 2), CFrame.new(i * 1.5, 2.6 - math.abs(i) * 0.7, -back - 0.6 + math.abs(i) * 1.6) * CFrame.Angles(0.35, i * -0.3, math.pi / 4), gem[i + 2], M.SmoothPlastic).Reflectance = 0.15
	end
	add(model, root, V(4.4, 2.2, 3), CFrame.new(0, 1.6, -back + 2.4), GOLD, M.Metal)
	-- zadni kajuta se zaoblenou strechou
	add(model, root, V(14, 5, 9), CFrame.new(0, 2.6, back - 5.4), deep, M.WoodPlanks)
	add(model, root, V(15, 0.6, 10), CFrame.new(0, 5.3, back - 5.4), GOLD)
	add(model, root, V(9, 9.4, 9.4), CFrame.new(0, 6, back - 5.4) * FORE, violet, M.SmoothPlastic, "Cylinder")
	add(model, root, V(0.6, 9.9, 9.9), CFrame.new(0, 6, back - 9.6) * FORE, GOLD, nil, "Cylinder")
	add(model, root, V(0.6, 9.9, 9.9), CFrame.new(0, 6, back - 1.2) * FORE, GOLD, nil, "Cylinder")
	add(model, root, V(0.5, 4.6, 4.6), CFrame.new(0, 7, back - 9.8) * FORE, LAMP, M.Neon, "Cylinder")
	for i = -1, 1 do add(model, root, V(2.4, 2, 0.3), CFrame.new(i * 4, 3.2, back - 0.75), LAMP, M.Neon) end
	for i = 0, 1 do add(model, root, V(0.3, 4.8, 0.3), CFrame.new(0, 7, back - 10.1) * CFrame.Angles(0, 0, i * math.pi / 2), GOLD) end
	for _, side in { -1, 1 } do
		for i = 0, 2 do -- ploutve po stranach
			add(model, root, V(0.4, 2.4 - i * 0.4, 7 - i * 1.4), CFrame.new(side * (s.X / 2 + 1.1 + i * 0.5), 1 + i * 1.3, 5 + i * 2.6) * CFrame.Angles(0.3, side * 0.2, side * -0.7), if i == 1 then violet else GOLD, M.SmoothPlastic)
		end
		add(model, root, V(0.25, 0.45, 24), CFrame.new(side * (s.X / 2 + 0.12), 0, 6), gem[2], M.Neon)
		for i = 0, 2 do
			add(model, root, V(0.3, 1.8, 1.8), CFrame.new(side * (s.X / 2 + 0.04), 1.2, -5 + i * 4), BRASS, M.Metal, "Cylinder")
			add(model, root, V(0.36, 1.2, 1.2), CFrame.new(side * (s.X / 2 + 0.06), 1.2, -5 + i * 4), LAMP, M.Neon, "Cylinder")
		end
		lantern(model, root, side * (s.X / 2 - 1), 7, back - 0.8)
	end
	-- stezen s velkou plachtou, na ni blesk
	add(model, root, V(21, 0.9, 0.9), CFrame.new(0, 10, -6) * UP, DARK, M.Wood, "Cylinder")
	sail(model, root, CFrame.new(0, 10, -7), 15, 8.4, warm, CREAM)
	sail(model, root, CFrame.new(0, 17, -6.9), 9.6, 4, violet, C(170, 132, 236))
	local bolt = { V(1.1, 13.4, 0), V(-1.2, 10, 0), V(1.2, 10.5, 0), V(-1, 6.8, 0) }
	for i = 1, 3 do
		local a, b = bolt[i], bolt[i + 1]
		add(model, root, V((b - a).Magnitude + 0.4, 1, 0.35), CFrame.new((a + b) / 2 + V(0, 0, -7.2)) * CFrame.Angles(0, 0, math.atan2(b.Y - a.Y, b.X - a.X)), violet, M.SmoothPlastic)
	end
	add(model, root, V(3.4, 1.4, 0.15), CFrame.new(1.7, 20, -6), gem[3], M.SmoothPlastic)
	add(model, root, V(3, 0.3, 0.3), CFrame.new(0, 21.8, -6) * UP, BRASS, M.Metal, "Cylinder") -- hromosvod
	add(model, root, V(1.1, 1.1, 1.1), CFrame.new(0, 23.4, -6), gem[3], M.Neon, "Ball")
end

-- Vylepseni videt na clunu
local function gear(model: Model, root: BasePart, tier: number, s: Vector3, fit: { [string]: number })
	local back, edge, top = s.Z / 2, s.X / 2, ({ 0.8, 1.6, 2, 2.2, 3.6, 4, 3.9 })[tier] or 2
	for i = 1, fit.motor or 0 do -- mosazne vyfuky na zadi
		local x = (i - ((fit.motor or 0) + 1) / 2) * 1.35
		add(model, root, V(2.4, 0.8, 0.8), CFrame.new(x, -0.2, back + 0.8) * FORE, BRASS, M.Metal, "Cylinder")
		add(model, root, V(0.3, 1, 1), CFrame.new(x, -0.2, back + 2) * FORE, CORAL, M.Neon, "Cylinder")
	end
	for i = 1, math.min(fit.basket or 0, 6) do -- bedny na palube
		local side = if i % 2 == 0 then 1 else -1
		local size = 1.7 + tier * 0.12
		local layer = (i - 1) // 4
		local at = CFrame.new(side * (edge - 1.7), -0.4 + size / 2 + layer * size, -1.2 - ((i - 1) // 2 % 2) * (size + 0.2)) * CFrame.Angles(0, i * 0.25, 0)
		add(model, root, V(size, size, size), at, PALE, M.WoodPlanks)
		add(model, root, V(size + 0.1, 0.3, size + 0.1), at, FOAM, M.SmoothPlastic)
	end
	local net = fit.net or 0
	if net > 0 then -- sitka na tyci, s urovni roste
		local hoop = 1.8 + net * 0.25
		local at = CFrame.new(edge + 0.4, top + 2.4, back - 3) * CFrame.Angles(0, 0, -0.35)
		add(model, root, V(6, 0.3, 0.3), at * UP, DARK, M.Wood, "Cylinder")
		add(model, root, V(0.35, hoop, hoop), at * CFrame.new(0, 3 + hoop / 2, 0) * FORE, CORAL, nil, "Cylinder")
		add(model, root, V(0.45, hoop * 0.76, hoop * 0.76), at * CFrame.new(0, 3 + hoop / 2, 0) * FORE, C(225, 245, 245), nil, "Cylinder")
	end
	local twin = fit.twin or 0
	if twin > 0 then -- druha sitka na druhe strane, vetsi
		local hoop = 2.4 + twin * 0.35
		local at = CFrame.new(-edge - 0.4, top + 2.4, back - 3) * CFrame.Angles(0, 0, 0.35)
		add(model, root, V(6, 0.3, 0.3), at * UP, DARK, M.Wood, "Cylinder")
		add(model, root, V(0.35, hoop, hoop), at * CFrame.new(0, 3 + hoop / 2, 0) * FORE, FOAM, nil, "Cylinder")
		add(model, root, V(0.45, hoop * 0.76, hoop * 0.76), at * CFrame.new(0, 3 + hoop / 2, 0) * FORE, C(225, 245, 245), nil, "Cylinder")
	end
	local radar = fit.radar or 0
	if radar > 0 then
		local at = CFrame.new(-edge + 0.8, top + 1, -s.Z * 0.12)
		add(model, root, V(2.6, 0.4, 0.4), at * UP, DARK, M.Wood, "Cylinder")
		add(model, root, V(1.8 + radar * 0.3, 0.9, 0.9), at * CFrame.new(0, 1.5, -0.4) * CFrame.Angles(0.2, 0, 0) * FORE, BRASS, M.Metal, "Cylinder")
		add(model, root, V(0.5, 1.2, 1.2), at * CFrame.new(0, 1.7, -1.2 - radar * 0.15) * CFrame.Angles(0.2, 0, 0) * FORE, CORAL, nil, "Cylinder")
	end
	local turbo = fit.turbo or 0
	if turbo > 0 then for _, side in { -1, 1 } do -- raketky na zadi
		local long = 2.6 + turbo * 0.7
		local at = CFrame.new(side * (edge - 1.6), top + 0.4, back - long / 2 + 0.6)
		add(model, root, V(long, 1.5, 1.5), at * FORE, CREAM, nil, "Cylinder")
		add(model, root, V(1.5, 1.5, 1.8), at * CFrame.new(0, 0, -long / 2), CORAL, nil, "Oval")
		local nozzle = add(model, root, V(0.5, 1.8, 1.8), at * CFrame.new(0, 0, long / 2) * FORE, INK, M.Metal, "Cylinder")
		if side == 1 then
			local fire = Instance.new("ParticleEmitter")
			fire.Name, fire.Enabled, fire.Rate, fire.Lifetime, fire.Speed = "Flame", false, 40, NumberRange.new(0.25, 0.45), NumberRange.new(12, 18)
			fire.EmissionDirection, fire.SpreadAngle, fire.LightEmission = Enum.NormalId.Left, Vector2.new(12, 12), 0.8
			fire.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 0.3) })
			fire.Color = ColorSequence.new(C(255, 230, 120), C(255, 90, 50))
			fire.Parent = nozzle
		end
	end end
	local shield = fit.shield or 0
	if shield > 0 then -- svitici koule v mosaznych obrucich
		local big = 1.7 + shield * 0.35
		add(model, root, V(3, 1.5, 1.5), CFrame.new(0, 0.9, -7) * UP, BRASS, M.Metal, "Cylinder")
		add(model, root, V(big, big, big), CFrame.new(0, 2.5 + big / 2, -7), C(130, 226, 255), M.Neon, "Ball")
		for i = 0, 2 do add(model, root, V(0.3, big + 0.6, big + 0.6), CFrame.new(0, 2.5 + big / 2, -7) * CFrame.Angles(0, i * math.pi / 3, 0), BRASS, M.Metal, "Cylinder").Transparency = 0.6 end
	end
	local magnet = fit.magnet or 0
	if magnet > 0 then -- podkova na pridi
		local k = 0.9 + magnet * 0.25
		local at = CFrame.new(0, top + 2.2 * k, -s.Z / 2 + s.Z * 0.12)
		add(model, root, V(2.4, 0.4, 0.4), at * CFrame.new(0, -1.8 * k, 0) * UP, DARK, M.Wood, "Cylinder")
		add(model, root, V(3 * k, 0.9 * k, 0.9 * k), at * CFrame.new(0, -0.8 * k, 0), CORAL)
		for _, side in { -1, 1 } do
			add(model, root, V(0.9 * k, 1.8 * k, 0.9 * k), at * CFrame.new(side * 1.05 * k, 0.2 * k, 0), CORAL)
			add(model, root, V(0.94 * k, 0.7 * k, 0.94 * k), at * CFrame.new(side * 1.05 * k, 1.3 * k, 0), CREAM)
		end
	end
end

function BoatModels.build(tier: number, fit: { [string]: number }?): (Model, BasePart, VehicleSeat)
	local info = Config.BOATS[tier]
	local s = info.size
	local model = Instance.new("Model")
	model.Name = "Boat"
	local root = Instance.new("Part")
	root.Name, root.Size, root.Transparency = "Root", s, 1
	root.CustomPhysicalProperties = PhysicalProperties.new(0.5, 0.05, 0, 100, 1)
	root.Anchored = true
	root.Parent = model
	model.PrimaryPart = root
	looks[math.min(tier, #looks)](model, root, s)
	gear(model, root, tier, s, fit or {})

	local function chair(class: string, at: CFrame): any
		local seat = Instance.new(class) :: any
		seat.Size, seat.Color, seat.Material = V(2.6, 0.6, 2.6), DARK, M.WoodPlanks
		seat.CFrame = root.CFrame * at
		seat.Massless, seat.CanCollide, seat.CanTouch = true, false, class == "Seat"
		seat.TopSurface = Enum.SurfaceType.Smooth
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = root, seat, seat
		seat.Parent = model
		return seat
	end
	local seat: VehicleSeat = chair("VehicleSeat", CFrame.new(0, 0.5, 2.5))
	seat.Name = "Seat"
	seat.HeadsUpDisplay, seat.MaxSpeed, seat.Torque = false, 0, 0
	for i = 1, info.friends do -- kamaradi si sednou dotykem
		local side = if info.friends == 1 then 0 elseif i % 2 == 0 then 1 else -1
		local z = if info.friends == 1 then -3.4 else 6.4 - ((i - 1) // 2) * (s.Z * 0.2)
		if i == info.friends and i % 2 == 1 and i > 1 then side, z = 0, -s.Z * 0.2 end
		local extra = chair("Seat", CFrame.new(side * (s.X / 2 - 2.6), 0.5, z))
		extra.Name = "Friend"
	end

	local attachment = Instance.new("Attachment")
	attachment.Name = "Drive"
	attachment.Parent = root
	local move = Instance.new("LinearVelocity")
	move.Name, move.Attachment0, move.RelativeTo = "Move", attachment, Enum.ActuatorRelativeTo.World
	move.VectorVelocity = Vector3.zero
	move.Parent = root
	local turn = Instance.new("AlignOrientation")
	turn.Name, turn.Mode, turn.Attachment0 = "Turn", Enum.OrientationAlignmentMode.OneAttachment, attachment
	turn.MaxTorque, turn.Responsiveness = math.huge, 25
	turn.Parent = root
	return model, root, seat
end

return BoatModels
