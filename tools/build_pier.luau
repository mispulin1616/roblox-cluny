-- Molo: prohnuta rampa, zaoblena prkna, kulata plosina na vykladani a na konci kulata vyhlidka s plachtou.
-- Spousti se po build_world.luau, da se poustet opakovane. Chodi se po neviditelnych dilech "Walk", zbytek je jen na koukani.
-- Pozor na misto pro cluny: kotvi u x = 24 a siroke lode sahaji az k x = 16, molo proto nikde nesmi pres x = 14.
local Fresh = game:GetService("ReplicatedStorage").Shared:Clone()
local Config, Icons = require(Fresh.Config), require(Fresh.Icons)
local M, V, C, A, CF, PI = Enum.Material, Vector3.new, Color3.fromRGB, CFrame.Angles, CFrame.new, math.pi
local CYL, UP, SIDE = Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.pi / 2), CFrame.Angles(0, math.pi / 2, 0)
local PLANKS = { C(192, 150, 108), C(178, 134, 94), C(204, 162, 118), C(166, 124, 88), C(186, 144, 104) }
local BEAM, DARK, ROPE, INK = C(150, 98, 60), C(116, 74, 46), C(234, 208, 158), C(44, 54, 66)
local CREAM, RED, LAMP, BRASS, TEAL = C(255, 243, 214), C(232, 88, 72), C(255, 214, 120), C(206, 154, 72), C(64, 170, 164)
local DECK, MAIN, FROM, TO = 3.3, 6.5, 180, 338
local DROP, DROP_R, END, END_R = Config.DOCK, 12, V(0, 0, TO), 13
local island = workspace.Island
local old = island:FindFirstChild("Dock") if old then old:Destroy() end
local dock = Instance.new("Model") dock.Name = "Dock" dock.Parent = island
local work = Instance.new("Folder") work.Name = "PierWork" work.Parent = workspace
local rng = Random.new(5)

local function block(size, cf, color, shape, class)
	local p = Instance.new(class or "Part")
	p.Size, p.CFrame, p.Color, p.Material, p.Anchored = size, cf, color or BEAM, M.Wood, true
	if shape then p.Shape = shape end
	p.CanCollide, p.CanTouch, p.CastShadow = false, false, false
	if p:IsA("Part") then p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth end
	p.Parent = work
	return p
end
local function disc(r, h, at, color) return block(V(h, r * 2, r * 2), CF(at) * UP, color, CYL) end -- lezici valec
local function stick(a, b, d, color) -- tyc; tenke jsou hranate na spicku, kulate by stalo desetkrat vic trojuhelniku
	if d <= 0.36 then return block(V(d * 0.8, d * 0.8, (b - a).Magnitude + d * 0.3), CFrame.lookAt((a + b) / 2, b) * A(0, 0, PI / 4), color) end
	return block(V((b - a).Magnitude + d * 0.3, d, d), CFrame.lookAt((a + b) / 2, b) * SIDE, color, CYL)
end
local function sag(list, a, b, dip, d, color) -- prohnute lano
	local last
	for i = 0, 8 do local k = i / 8 local at = a:Lerp(b, k) - V(0, dip * 4 * k * (1 - k), 0) if last then list[#list + 1] = stick(last, at, d, color) end last = at end
end
local function tri(list, a, b, c, color, thick)
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then a, c = c, a elseif ac:Dot(ac) > bc:Dot(bc) and ac:Dot(ac) > ab:Dot(ab) then a, b = b, a end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up, back = bc:Cross(right).Unit, bc.Unit
	local h = math.abs(ab:Dot(up))
	list[#list + 1] = block(V(thick, h, math.abs(ab:Dot(back))), CFrame.fromMatrix((a + b) / 2, right, up, back), color, nil, "WedgePart")
	list[#list + 1] = block(V(thick, h, math.abs(ac:Dot(back))), CFrame.fromMatrix((a + c) / 2, -right, up, -back), color, nil, "WedgePart")
end
local function finish(u, name, material, angle, shadow)
	u.Name, u.Material, u.SmoothingAngle, u.Anchored = name, material or M.Wood, angle or 40, true
	u.CanCollide, u.CanTouch, u.CastShadow, u.Parent = false, false, shadow == true, dock
	return u
end
local BOX, AUTO = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic
local function bake(name, list, material, angle, shadow)
	local first = table.remove(list, 1)
	local u = first:UnionAsync(list, BOX, AUTO)
	first:Destroy() for _, p in list do p:Destroy() end
	return finish(u, name, material, angle, shadow)
end
local function carve(base, tools)
	for _, t in tools do t.Color = base.Color end
	local u = base:SubtractAsync(tools, BOX, AUTO)
	base:Destroy() for _, t in tools do t:Destroy() end
	u.Parent = work
	return u
end
-- hotovy dil rozdat na vic mist; dil je vymodelovany kolem nuly
local function stamp(u, places)
	local home = u.CFrame
	for i, cf in places do
		local p = if i == #places then u else u:Clone()
		p.CFrame = cf * home p.Parent = dock
	end
end
local function solo(size, cf, color, material, shape, collide)
	local p = block(size, cf, color, shape) p.Material, p.CanCollide, p.Parent = material or M.Wood, collide == true, dock
	return p
end
local function walk(size, cf, shape)
	local p = solo(size, cf, nil, M.WoodPlanks, shape, true) p.Name, p.Transparency = "Walk", 1
	return p
end
-- vyska paluby: od brehu se plynule svazuje k vode
local function height(z) local t = math.clamp((z - FROM) / 36, 0, 1) return DECK + 3.15 * (1 + math.cos(PI * t)) / 2 end
local function half(z)
	local w = if z <= TO then MAIN + math.clamp((198 - z) / 18, 0, 1) ^ 2 * 2.5 else 0 -- u brehu se molo rozsiruje
	for _, c in { { DROP.Z, DROP_R }, { TO, END_R } } do local d = c[2] ^ 2 - (z - c[1]) ^ 2 if d > 0 then w = math.max(w, math.sqrt(d)) end end
	return w
end

-- ===== Paluba =====
do
	local tools = {}
	for _, s in { -1, 1 } do table.insert(tools, block(V(12, 0.5, 0.5), CF(0, 0.27, s * 0.72) * A(PI / 4, 0, 0))) end
	local plank = carve(block(V(10, 0.5, 1.44), CF(), PLANKS[1]), tools)
	plank.UsePartColor = true
	local list, n = {}, 0
	local function add(x0, x1, z, y, tilt, color)
		local p = plank:Clone()
		p.Size, p.Color = V(x1 - x0, p.Size.Y, p.Size.Z), color
		p.CFrame = CF((x0 + x1) / 2, y - 0.25, z) * A(tilt, rng:NextNumber(-0.006, 0.006), 0) p.Parent = work
		list[#list + 1] = p
		for _, x in { x0 + 0.6, x1 - 0.6 } do list[#list + 1] = block(V(0.2, 0.05, 0.2), CF(x, y + 0.005, z) * A(tilt, 0, 0) * CFrame.Angles(0, PI / 4, 0), DARK) end
	end
	local z = FROM + 0.7
	while z < TO + END_R - 0.5 do
		n += 1
		local inner = math.min(half(z - 0.7), half(z + 0.7)) -- cele prkno se musi vejit do kulateho okraje
		local round = inner > MAIN + 0.1 and z > 230 or z > TO
		local w = if round then math.max(inner, MAIN) else half(z) + 0.25
		if z > TO then w = inner end
		local a, b = -w - (if round then 0 else rng:NextNumber(0, 0.4)), w + (if round then 0 else rng:NextNumber(0, 0.4))
		local y, tilt = height(z) + rng:NextNumber(-0.03, 0.03), math.atan2(height(z - 0.5) - height(z + 0.5), 1)
		local color = PLANKS[rng:NextInteger(1, #PLANKS)]
		if n % 3 == 0 then
			local cut = rng:NextNumber(-3.5, 3.5)
			add(a, cut - 0.05, z, y, tilt, color) add(cut + 0.05, b, z, y, tilt, PLANKS[rng:NextInteger(1, #PLANKS)])
		else add(a, b, z, y, tilt, color) end
		if #list > 26 then bake("Deck", list, M.Wood, 30, true) list = {} end
		z += 1.55
	end
	if #list > 0 then bake("Deck", list, M.Wood, 30, true) end
	plank:Destroy()
	-- po cem se chodi
	for k = 0, 8 do
		local z0, z1 = FROM + k * 4, FROM + k * 4 + 4
		local a, b = V(0, height(z0), z0), V(0, height(z1), z1)
		walk(V((half((z0 + z1) / 2)) * 2 + 0.6, 1, 4.3), CFrame.lookAt((a + b) / 2, b) * CF(0, -0.5, 0))
	end
	local under = {}
	for k = 0, 8 do
		local z0, z1 = FROM + 0.3 + k * 4, math.min(FROM + 4.4 + k * 4, 217)
		local w, a, b = half((z0 + z1) / 2) - 0.05, V(0, height(z0) - 0.45, z0), V(0, height(z1) - 0.45, z1)
		under[#under + 1] = block(V(w * 2 - 0.3, 0.16, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), C(86, 56, 38))
		if k > 1 then for _, s in { -1, 1 } do under[#under + 1] = block(V(0.5, 1, (b - a).Magnitude + 0.1), CFrame.lookAt((a + b) / 2, b) * CF(s * (w - 0.35), -0.5, 0), BEAM) end end
	end
	under[#under + 1] = block(V(MAIN * 2 - 0.2, 0.16, TO - 216), CF(0, DECK - 0.45, (TO + 216) / 2), C(86, 56, 38))
	under[#under + 1] = disc(DROP_R - 0.2, 0.16, V(0, DECK - 0.46, DROP.Z), C(86, 56, 38)) under[#under + 1] = disc(END_R - 0.2, 0.16, V(0, DECK - 0.46, TO), C(86, 56, 38))
	bake("Under", under, M.Wood, 30)
	walk(V(MAIN * 2 + 0.6, 1, TO - 215), CF(0, DECK - 0.5, (TO + 215) / 2))
	walk(V(1, DROP_R * 2 + 0.6, DROP_R * 2 + 0.6), CF(0, DECK - 0.5, DROP.Z) * UP, CYL)
	walk(V(1, END_R * 2 + 0.6, END_R * 2 + 0.6), CF(0, DECK - 0.5, TO) * UP, CYL)
end
-- prstenec: kulata obruba, zabradli, lavicka. keep = kusy, ktere se maji odriznout
local function ring(name, r1, r2, h, at, color, cuts, material)
	local tools = { disc(r1, h + 1, at) }
	for _, c in cuts or {} do tools[#tools + 1] = block(c[1], CF(at) * CF(c[2])) end
	return finish(carve(disc(r2, h, at, color), tools), name, material, 45)
end
for _, c in { { DROP, DROP_R }, { END, END_R } } do
	local at = V(0, DECK - 0.45, c[1].Z)
	ring("Rim", c[2] - 0.12, c[2] + 0.42, 1, at, BEAM, if c[1] == END then { { V(MAIN * 2, 4, 30), V(0, 0, -15) } } else { { V(MAIN * 2, 4, 60), V() } })
	ring("RimLow", c[2] - 1.2, c[2] - 0.5, 0.8, at - V(0, 0.9, 0), DARK, if c[1] == END then { { V(MAIN * 2, 4, 30), V(0, 0, -15) } } else { { V(MAIN * 2, 4, 60), V() } })
end

-- ===== Kuly, oblouky, lana =====
local SPAN, X = 11, MAIN + 0.85
local starts, piles = { 217, 228, 261, 272, 283, 294, 305, 316 }, {}
for _, z in { 217, 228, 239, 261, 272, 283, 294, 305, 316, 327 } do for _, s in { -1, 1 } do piles[#piles + 1] = V(s * X, 0, z) end end
for _, deg in { 62, 90, 118 } do for _, s in { -1, 1 } do local a = math.rad(deg) piles[#piles + 1] = V(s * math.sin(a) * (DROP_R + 0.9), 0, DROP.Z + math.cos(a) * (DROP_R + 0.9)) end end
for _, deg in { 22, 56, 90, 122 } do for _, s in { -1, 1 } do local a = math.rad(deg) piles[#piles + 1] = V(s * math.sin(a) * (END_R + 0.9), 0, TO + math.cos(a) * (END_R + 0.9)) end end
do
	local list = { block(V(18, 1.5, 1.5), CF(0, -3.8, 0) * UP, DARK, CYL), disc(0.6, 0.22, V(0, 5.29, 0), BEAM), disc(0.36, 0.16, V(0, 5.46, 0), PLANKS[2]) }
	for k = 0, 2 do list[#list + 1] = disc(0.86, 0.22, V(0, 4.25 + k * 0.27, 0), ROPE) end
	list[#list + 1] = disc(0.8, 1.6, V(0, 0.2, 0), C(74, 92, 58)) -- rasa
	for _, z in { 195, 206 } do for _, s in { -1, 1 } do piles[#piles + 1] = V(s * (half(z) + 0.85), height(z) - DECK, z) end end
	local places = {}
	for i, at in piles do places[i] = CF(at + V(0, rng:NextNumber(-0.25, 0.25), 0)) * A(rng:NextNumber(-0.02, 0.02), rng:NextNumber(0, 6), rng:NextNumber(-0.02, 0.02)) end
	stamp(bake("Pile", list, M.Wood, 50), places)
	-- oblouk pod palubou
	local arch = carve(block(V(0.5, 2.3, SPAN - 1.2), CF(0, 1.75, 0), BEAM), { block(V(3, 11.4, 11.4), CF(0, -3.7, 0), nil, CYL) })
	finish(arch, "Arch", M.Wood, 45)
	local list2 = {}
	for _, z in starts do for _, s in { -1, 1 } do list2[#list2 + 1] = CF(s * (MAIN + 0.35), 0, z + SPAN / 2) end end
	stamp(arch, list2)
	-- nosniky napric
	local beam = bake("Beam", { block(V(X * 2, 0.8, 0.8), CF(0, 2.2, 0), DARK, CYL), block(V(X * 2 - 2, 0.6, 0.6), CF(0, 2.2, 1.1), DARK, CYL) }, M.Wood, 50)
	local list3 = {} for i = 1, 20, 2 do list3[#list3 + 1] = CF(0, 0, piles[i].Z) end
	stamp(beam, list3)
	-- prohnute lano s uzly
	local rope = {} sag(rope, V(0, 4.62, -SPAN / 2), V(0, 4.62, SPAN / 2), 1.25, 0.32, ROPE)
	local list4 = {}
	for i, z in starts do for _, s in { -1, 1 } do if z ~= 217 and i % 3 ~= (if s == 1 then 0 else 1) then list4[#list4 + 1] = CF(s * X, 0, z + SPAN / 2) end end end
	stamp(bake("Rope", rope, M.SmoothPlastic, 60), list4)
	local side = {} for _, s in { -1, 1 } do
		local function top(z) return V(s * (half(z) + 0.85), height(z) + 1.3, z) end
		sag(side, V(s * 8.7, height(186) + 1.6, 186.4), top(195), 0.9, 0.32, ROPE) sag(side, top(195), top(206), 1.1, 0.32, ROPE) sag(side, top(206), top(217), 1.1, 0.32, ROPE)
	end
	bake("RampRope", side, M.SmoothPlastic, 60)
end

-- ===== Schody z vody =====
for _, s in { -1, 1 } do
	local list = {}
	for i = 0, 3 do
		local x, y = s * (MAIN + 1.5 + i * 2.1), DECK - 0.35 - (i + 0.4) * 0.95
		list[#list + 1] = block(V(1.9, 0.5, 7.6), CF(x, y, 222.5), PLANKS[i % 5 + 1])
		list[#list + 1] = block(V(7.6, 0.5, 0.5), CF(x + s * 0.95, y, 222.5) * SIDE, PLANKS[i % 5 + 1], CYL) -- kulata hrana
	end
	for _, k in { { 6.4, 3.3, 14.8, -0.45 }, { 14.6, -0.35, 16.2, -4 } } do -- po sikmine se da vyplavat z vody
		local a, b = V(s * k[1], k[2], 222.5), V(s * k[3], k[4], 222.5)
		walk(V(7.6, 0.5, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b) * CF(0, -0.25, 0))
	end
	for _, k in { -3.5, 3.5 } do list[#list + 1] = stick(V(s * MAIN, 2.4, 222.5 + k), V(s * (MAIN + 8.6), -1.4, 222.5 + k), 0.6, DARK) end
	bake("Steps", list, M.Wood, 45)
	local rail = {}
	for _, k in { -3.9, 3.9 } do
		local a, b = V(s * (MAIN + 1.4), 5.4, 222.5 + k), V(s * (MAIN + 7.4), 2.6, 222.5 + k)
		for _, p in { a, b } do rail[#rail + 1] = stick(p - V(0, 3.6, 0), p, 0.42, DARK) rail[#rail + 1] = disc(0.32, 0.16, p + V(0, 0.08, 0), BEAM) end
		sag(rail, a - V(0, 0.3, 0), b - V(0, 0.3, 0), 0.7, 0.26, ROPE)
	end
	bake("StepRail", rail, M.Wood, 55)
end

-- ===== Lampy s ohnutym krkem =====
do
	local list, last = { disc(0.4, 0.3, V(0, 5.6, 0), INK), stick(V(0, 5.5, 0), V(0, 10.4, 0), 0.32, INK), disc(0.28, 0.25, V(0, 8, 0), INK) }, V(0, 10.4, 0)
	for i = 1, 7 do local a = i / 7 * PI local at = V(0, 10.4 + math.sin(a) * 1.3, -1.3 + math.cos(a) * 1.3) list[#list + 1] = stick(last, at, 0.28, INK) last = at end
	for k, r in { 0.2, 0.45, 0.72, 0.86 } do list[#list + 1] = disc(r, 0.18, V(0, 10.4 - k * 0.16, -2.6), INK) end
	list[#list + 1] = disc(0.62, 0.2, V(0, 8.3, -2.6), INK) list[#list + 1] = disc(0.3, 0.2, V(0, 8.14, -2.6), INK)
	for k = 0, 3 do local a = k * PI / 2 + PI / 4 list[#list + 1] = stick(V(math.sin(a) * 0.6, 8.3, -2.6 + math.cos(a) * 0.6), V(math.sin(a) * 0.72, 9.8, -2.6 + math.cos(a) * 0.72), 0.1, INK) end
	local iron = bake("Lamp", list, M.SmoothPlastic, 50)
	local places = {}
	for i, at in { V(X, 0, 228), V(-X, 0, 239), V(X, 0, 272), V(-X, 0, 294), V(X, 0, 316) } do
		places[i] = CFrame.lookAt(at, V(0, 0, at.Z))
		local glass = solo(V(1.4, 1.1, 1.1), places[i] * CF(0, 9.05, -2.6) * UP, LAMP, M.Neon, CYL) glass.Name = "Glass"
		local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Parent = LAMP, 20, 0.9, glass
	end
	stamp(iron, places)
end

-- ===== Kruh a napisy =====
local function sign(size, cf, label, color)
	local list = { block(V(size.X, size.Y, size.Z), cf, PLANKS[1]) }
	for _, s in { -1, 1 } do list[#list + 1] = block(V(size.Z, size.Y, size.Y), cf * CF(s * size.X / 2, 0, 0) * SIDE, PLANKS[1], CYL) end -- kulate konce
	for _, s in { -1, 1 } do list[#list + 1] = block(V(size.X + 0.2, 0.34, size.Z + 0.24), cf * CF(0, s * (size.Y / 2 - 0.1), 0), BEAM) end
	bake("Sign", list, M.Wood, 45)
	local b = solo(V(size.X, size.Y, size.Z + 0.1), cf, nil, M.Wood) b.Transparency, b.Name = 1, "SignFace"
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local g = Instance.new("SurfaceGui") g.Face, g.CanvasSize, g.LightInfluence, g.MaxDistance = face, Vector2.new(size.X * 40, size.Y * 40), 0.2, 260
		local t = Instance.new("TextLabel") t.Name, t.Position, t.Size, t.BackgroundTransparency, t.TextScaled, t.Font, t.Text, t.TextColor3 = "SignText", UDim2.fromScale(0.02, 0.14), UDim2.fromScale(0.96, 0.76), 1, true, Enum.Font.LuckiestGuy, label, color or CREAM
		local k = Instance.new("UIStroke") k.Color, k.Thickness, k.Parent = C(27, 48, 66), 3.5, t
		t.Parent = g g.Parent = b
	end
end
do
	local y = DECK + 0.06
	local glow = ring("Ring", 6.1, 6.6, 0.12, V(0, y, DROP.Z), C(255, 222, 110), nil, M.Neon) glow.Transparency = 0.15
	local rose = {}
	for i = 0, 7 do -- vetrna ruzice slozena ze dreva
		local a, long = i * PI / 4, if i % 2 == 0 then 5.4 else 3.4
		local tip = V(math.sin(a) * long, y, DROP.Z + math.cos(a) * long)
		for _, s in { -1, 1 } do
			local b = a + s * PI / 8
			tri(rose, V(0, y, DROP.Z), tip, V(math.sin(b) * 1.7, y, DROP.Z + math.cos(b) * 1.7), if s == 1 then C(255, 232, 186) else C(44, 116, 128), 0.12)
		end
	end
	bake("Compass", rose, M.Wood, 20)
	-- cedule s kosikem na kraji plosiny
	local at = CF(-9.2, 0, DROP.Z) * A(0, -PI / 2, 0)
	local list = {}
	for _, s in { -4.6, 4.6 } do list[#list + 1] = stick((at * CF(s, 2.4, 0.6)).Position, (at * CF(s, 11.4, 0.6)).Position, 0.75, DARK) list[#list + 1] = disc(0.52, 0.3, (at * CF(s, 11.6, 0.6)).Position, BEAM) list[#list + 1] = disc(0.46, 0.5, (at * CF(s, 8, 0.6)).Position, ROPE) end
	local last
	for i = 0, 8 do local t = i / 8 * 2 - 1 local p = (at * CF(t * 4.6, 11 + 1.3 * (1 - t * t), 0.6)).Position if last then list[#list + 1] = stick(last, p, 0.6, BEAM) end last = p end
	bake("DropFrame", list, M.Wood, 50, true)
	sign(V(7.4, 2, 0.5), at * CF(0, 9.7, 0.4), "DROP OFF", C(255, 220, 110))
	local stand = { disc(2.3, 0.5, V(-9.2, DECK + 0.25, DROP.Z), BEAM), disc(1.9, 0.4, V(-9.2, DECK + 0.65, DROP.Z), PLANKS[3]) }
	bake("BasketStand", stand, M.Wood, 45)
	local m = Icons.model("basket") m.Name = "Emblem" m:ScaleTo(2) m:PivotTo(CF(-9.2, 6, DROP.Z) * A(0, PI / 2, 0)) m.Parent = dock
end
do -- vstupni brana s ohnutym tramem
	local z, y = 186, 6
	local list = {}
	for _, s in { -1, 1 } do
		local x = s * 8.9
		list[#list + 1] = stick(V(x, y - 5, z), V(x, 13.9, z), 1.5, DARK)
		list[#list + 1] = disc(1.15, 1, V(x, y + 0.3, z), C(150, 146, 140)) list[#list + 1] = disc(0.95, 0.5, V(x, y + 1, z), C(170, 166, 160))
		for k = 0, 3 do list[#list + 1] = disc(0.86, 0.22, V(x, 11.4 + k * 0.28, z), ROPE) end
		local last
		for i = 0, 4 do local a = i / 4 * PI / 2 local p = V(x - s * (2.6 - math.cos(a) * 2.6), 10 + math.sin(a) * 3.8, z) if last then list[#list + 1] = stick(last, p, 0.55, BEAM) end last = p end -- ohnuta vzpera
	end
	bake("GatePosts", list, M.Wood, 50, true)
	local R, top = 11.6, 18.2
	local arc = carve(block(V(1.5, R * 2, R * 2), CF(0, top - R, z) * SIDE, BEAM, CYL), { block(V(4, R * 2 - 2, R * 2 - 2), CF(0, top - R, z) * SIDE, nil, CYL), block(V(30, 30, 6), CF(0, 13.4 - 15, z)) })
	finish(arc, "GateArc", M.Wood, 45, true)
	sign(V(10.4, 2.7, 0.6), CF(0, 13.3, z), "HARBOUR")
	local chain = {}
	for _, s in { -4.2, 4.2 } do chain[#chain + 1] = stick(V(s, 14.5, z), V(s, 16.3, z), 0.16, INK) end
	bake("Chain", chain, M.SmoothPlastic, 50)
	-- lodni kormidlo nahore
	local wheel, c = {}, V(0, 18.7, z)
	for i = 0, 11 do local a, b = i * PI / 6, (i + 1) * PI / 6 wheel[#wheel + 1] = stick(c + V(math.sin(a), math.cos(a), 0) * 1.7, c + V(math.sin(b), math.cos(b), 0) * 1.7, 0.42, PLANKS[2]) end
	for i = 0, 3 do local a = i * PI / 4 local d = V(math.sin(a), math.cos(a), 0) * 2.6 wheel[#wheel + 1] = stick(c - d, c + d, 0.26, DARK) end
	wheel[#wheel + 1] = block(V(0.7, 0.9, 0.9), CF(c) * SIDE, BRASS, CYL)
	bake("Wheel", wheel, M.Wood, 50)
	for _, s in { -1, 1 } do
		local x = s * 7.6
		local iron = { stick(V(s * 8.9, 11, z - 0.5), V(x, 11, z - 0.9), 0.2, INK), disc(0.2, 0.3, V(x, 10.9, z - 0.9), INK), disc(0.75, 0.2, V(x, 10.7, z - 0.9), INK), disc(0.6, 0.2, V(x, 9.2, z - 0.9), INK) }
		bake("GateLamp", iron, M.SmoothPlastic, 50)
		local glass = solo(V(1.3, 1, 1), CF(x, 9.95, z - 0.9) * UP, LAMP, M.Neon, CYL)
		local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Parent = LAMP, 20, 1, glass
	end
end

-- ===== Vyhlidka na konci: plachta, kulata lavicka, zabradli =====
do
	local c = V(0, 0, TO)
	local function around(deg, r, y) local a = math.rad(deg) return c + V(math.sin(a) * r, y, math.cos(a) * r) end
	local list = {}
	for k = 0, 5 do
		local deg = 30 + k * 60
		list[#list + 1] = stick(around(deg, 8.8, DECK - 0.5), around(deg, 8.8, 12.2), 0.8, DARK)
		list[#list + 1] = disc(0.62, 0.6, around(deg, 8.8, DECK + 0.3), BEAM) list[#list + 1] = disc(0.5, 0.6, around(deg, 8.8, 9.6), ROPE)
		for _, s in { -1, 1 } do -- ohnute vzpery pod strechu
			local last
			for i = 0, 3 do local t = i / 3 local p = around(deg + s * t * 13, 8.8 - t * 0.2, 9.9 + math.sin(t * PI / 2) * 1.9) if last then list[#list + 1] = stick(last, p, 0.36, BEAM) end last = p end
		end
	end
	bake("Pavilion", list, M.Wood, 50)
	ring("RoofRing", 8.5, 9.1, 0.5, c + V(0, 12, 0), BEAM)
	local stripes, frill = { {}, {} }, { {}, {} }
	local rows = { { 11, 11.6 }, { 7.4, 13.1 }, { 3.8, 15.4 }, { 0.5, 18.6 } } -- plachta je prohnuta jako cirkusovy stan
	for k = 0, 15 do
		local part, d0, d1 = stripes[k % 2 + 1], k * 22.5, (k + 1) * 22.5
		local color = if k % 2 == 0 then RED else CREAM
		for i = 1, 3 do
			local a, b, e, f = around(d0, rows[i][1], rows[i][2]), around(d1, rows[i][1], rows[i][2]), around(d1, rows[i + 1][1], rows[i + 1][2]), around(d0, rows[i + 1][1], rows[i + 1][2])
			tri(part, a, b, e, color, 0.2) tri(part, a, e, f, color, 0.2)
		end
		local mid = around(d0 + 11.25, 10.95 * math.cos(math.rad(11.25)), 12.35) -- kulaty volanek, horni pulka se odrizne
		frill[k % 2 + 1][#frill[k % 2 + 1] + 1] = block(V(0.16, 4.6, 4.6), CFrame.lookAt(mid, V(c.X, 12.35, c.Z)) * SIDE, color, CYL)
	end
	for i = 1, 2 do
		bake("Canvas", stripes[i], M.SmoothPlastic, 50, true)
		finish(carve(bake("Frill", frill[i], M.SmoothPlastic, 40), { block(V(30, 6, 30), CF(c + V(0, 14.66, 0))) }), "Frill", M.SmoothPlastic, 40)
	end
	local top = { disc(0.8, 0.5, c + V(0, 18.6, 0), BRASS), disc(0.45, 0.6, c + V(0, 19, 0), BRASS), stick(c + V(0, 18.6, 0), c + V(0, 23.4, 0), 0.24, BRASS) }
	bake("Finial", top, M.SmoothPlastic, 50)
	local flag, last = {}, nil
	for i = 0, 5 do local p = V(0.1 + i * 0.75, math.sin(i * 1.1) * 0.12, math.sin(i * 1.3) * 0.35) if last then local h = 2 - i * 0.16
		local mid = (last + p) / 2 flag[#flag + 1] = block(V((p - last).Magnitude + 0.06, h, 0.12), CF(c + V(0, 22.2, 0)) * CFrame.lookAt(mid, p) * SIDE, if i % 2 == 0 then CREAM else TEAL) end last = p end
	bake("Flag", flag, M.SmoothPlastic, 60)
	-- lavicka do pulkruhu a zabradli
	local away = { { V(40, 6, 30), V(0, 0, -11.5) } }
	ring("Bench", 9.7, 11.5, 0.34, c + V(0, DECK + 1.75, 0), PLANKS[3], away)
	ring("BenchBand", 11.45, 11.75, 0.7, c + V(0, DECK + 1.7, 0), BEAM, away)
	ring("Handrail", 12.35, 12.8, 0.4, c + V(0, DECK + 3.5, 0), PLANKS[2], { { V(40, 6, 30), V(0, 0, -17.6) } })
	local rail = {}
	for deg = -98, 98, 14 do
		rail[#rail + 1] = stick(around(deg, 12.57, DECK), around(deg, 12.57, DECK + 3.4), 0.36, BEAM)
		rail[#rail + 1] = disc(0.32, 0.5, around(deg, 12.57, DECK + 1.9), PLANKS[2]) -- soustruzeny sloupek
	end
	for deg = -66, 66, 33 do rail[#rail + 1] = stick(around(deg, 10.6, DECK), around(deg, 10.6, DECK + 1.6), 0.7, DARK) end
	bake("Balusters", rail, M.Wood, 50)
	for deg = -60, 60, 24 do walk(V(4.6, 1.95, 1.8), CFrame.lookAt(around(deg, 10.6, DECK + 0.97), c + V(0, DECK + 0.97, 0))) end -- na lavicku se da vylezt
	-- dalekohled
	local t = around(0, 7.4, 0)
	local scope = { stick(t + V(0, DECK, 0), t + V(0, DECK + 3.3, 0), 0.4, INK), disc(0.9, 0.3, t + V(0, DECK + 0.15, 0), INK), stick(t + V(0, DECK + 3.4, -1.1), t + V(0, DECK + 3.8, 0.9), 0.7, BRASS), stick(t + V(0, DECK + 3.8, 0.9), t + V(0, DECK + 4.05, 2.1), 0.95, BRASS), stick(t + V(0, DECK + 4.03, 2), t + V(0, DECK + 4.1, 2.3), 1.1, INK) }
	bake("Telescope", scope, M.SmoothPlastic, 50)
	local lamp = solo(V(1.2, 1, 1), CF(c + V(0, 11.2, 0)) * UP, LAMP, M.Neon, CYL)
	local cap = { disc(0.8, 0.2, c + V(0, 11.9, 0), INK), disc(0.5, 0.2, c + V(0, 12.1, 0), INK), stick(c + V(0, 12, 0), c + V(0, 17.6, 0), 0.12, INK), disc(0.6, 0.2, c + V(0, 10.5, 0), INK) }
	bake("LampCap", cap, M.SmoothPlastic, 50)
	local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Parent = LAMP, 26, 1.1, lamp
end

-- ===== Drobnosti =====
do
	local list = {}
	for i, r in { 0.98, 1.16, 1.24, 1.16, 0.98 } do list[#list + 1] = disc(r, 0.64, V(0, 0.32 + (i - 1) * 0.6, 0), PLANKS[2]) end
	for _, h in { { 0.45, 1.13 }, { 1.05, 1.24 }, { 2, 1.24 }, { 2.6, 1.13 } } do list[#list + 1] = disc(h[2], 0.2, V(0, h[1], 0), INK) end
	list[#list + 1] = disc(0.84, 0.1, V(0, 3.06, 0), DARK)
	stamp(bake("Barrel", list, M.Wood, 50), { CF(5, DECK, 233.6), CF(3, DECK, 235.3) * A(0, 1, 0), CF(-4.9, DECK, 306), CF(-4.6, DECK + 1.2, 309.4) * A(0, 0.3, 0) * A(PI / 2, 0, 0) * CF(0, -1.5, 0) })
	for _, p in { V(5, 0, 233.6), V(3, 0, 235.3), V(-4.9, 0, 306) } do walk(V(2.2, 3.1, 2.2), CF(p + V(0, DECK + 1.5, 0))) end
	list = {}
	for k = 0, 3 do for _, a in { 0, PI / 2 } do for _, s in { -1, 1 } do list[#list + 1] = block(V(2.2, 0.48, 0.16), A(0, a, 0) * CF(0, 0.34 + k * 0.56, s * 1.04), PLANKS[(k + (if a == 0 then 0 else 2)) % 5 + 1]) end end end
	for _, x in { -1, 1 } do for _, z in { -1, 1 } do list[#list + 1] = block(V(2.35, 0.36, 0.36), CF(x * 1.08, 1.17, z * 1.08) * UP, BEAM, CYL) end end
	for k = -1, 1 do list[#list + 1] = block(V(2.3, 0.18, 0.7), CF(0, 2.36, k * 0.76), PLANKS[k + 3]) end
	list[#list + 1] = block(V(2, 2.1, 2), CF(0, 1.15, 0), DARK)
	stamp(bake("Crate", list, M.Wood, 40), { CF(-5, DECK, 284) * A(0, 0.25, 0), CF(-4.8, DECK, 287) * A(0, -0.3, 0), CF(-4.9, DECK + 2.45, 285.4) * A(0, 0.7, 0), CF(5, DECK, 300) * A(0, 0.4, 0) })
	walk(V(2.6, 2.4, 5.6), CF(-4.9, DECK + 1.2, 285.5)) walk(V(2.6, 2.4, 2.6), CF(5, DECK + 1.2, 300))
	-- smotana lana a uvazovaci rohatinky
	list = {}
	for k = 0, 2 do local r = 1.35 - k * 0.12 list[#list + 1] = carve(disc(r, 0.26, V(0, 0.13 + k * 0.27, 0), if k % 2 == 0 then ROPE else C(212, 184, 132)), { disc(r - 0.42, 1, V(0, 0.13 + k * 0.27, 0)) }) end
	stamp(bake("Coil", list, M.SmoothPlastic, 60), { CF(4.6, DECK, 279), CF(-4.7, DECK, 322), CF(-4.6, DECK, 231) })
	list = { disc(0.5, 0.2, V(0, 0.1, 0), INK), stick(V(0, 0, 0.35), V(0, 0.75, 0.35), 0.3, INK), stick(V(0, 0, -0.35), V(0, 0.75, -0.35), 0.3, INK), stick(V(0, 0.75, -1.1), V(0, 0.75, 1.1), 0.36, INK) }
	local cleats = {} for _, z in { 233.5, 277.5, 299.5, 321.5 } do for _, s in { -1, 1 } do cleats[#cleats + 1] = CF(s * 6.1, DECK, z) end end
	stamp(bake("Cleat", list, M.SmoothPlastic, 50), cleats)
	-- zachranne kruhy na kulech
	local reds, creams = {}, {}
	for i = 0, 15 do local a, b = i * PI / 8, (i + 1) * PI / 8 local into = if i // 2 % 2 == 0 then reds else creams into[#into + 1] = stick(V(0.95, math.sin(a) * 1.15, math.cos(a) * 1.15), V(0.95, math.sin(b) * 1.15, math.cos(b) * 1.15), 0.55, if into == reds then RED else CREAM) end
	for _, p in creams do reds[#reds + 1] = p end
	stamp(bake("Buoy", reds, M.SmoothPlastic, 60), { CF(X, 3.2, 261), CF(-X, 3.2, 316) * A(0, PI, 0), CF(X, 3.2, 294) })
	-- susak na sit s plovaky
	local net = {}
	for _, z in { 263.5, 270.5 } do net[#net + 1] = stick(V(5.4, DECK, z), V(5.4, DECK + 5, z), 0.4, DARK) net[#net + 1] = disc(0.3, 0.2, V(5.4, DECK + 5.05, z), BEAM) end
	for r = 0, 4 do local last for i = 0, 7 do local t = i / 7 local p = V(5.4 + math.sin(t * 9 + r) * 0.08, DECK + 4.6 - r * 0.72 - math.sin(t * PI) * (0.35 + r * 0.1), 263.6 + t * 6.8) if last then net[#net + 1] = block(V(0.09, 0.09, (p - last).Magnitude + 0.05), CFrame.lookAt((p + last) / 2, p), ROPE) end last = p end end
	for i = 1, 8 do local t = i / 9 local dip = math.sin(t * PI) net[#net + 1] = block(V(0.09, 2.88 + dip * 0.4, 0.09), CF(5.4, DECK + 4.6 - 1.44 - dip * 0.55, 263.6 + t * 6.8), ROPE) end
	for i = 0, 3 do net[#net + 1] = disc(0.34, 0.5, V(5.4, DECK + 4.55 - math.sin((i + 0.5) / 4 * PI) * 0.35, 263.6 + (i + 0.5) / 4 * 6.8), if i % 2 == 0 then RED else TEAL) end
	bake("Net", net, M.SmoothPlastic, 40)
	-- rackove na kulech
	local function oval(size, cf, color) local p = solo(size, cf, color, M.SmoothPlastic) local m = Instance.new("SpecialMesh") m.MeshType, m.Parent = Enum.MeshType.Sphere, p end
	for i, at in { V(-X, 5.7, 283), V(X, 5.7, 305), V(-X, 5.7, 217) } do
		local cf = CF(at) * A(0, i * 2.1, 0)
		oval(V(0.95, 0.9, 1.7), cf * CF(0, 0.75, 0) * A(0.2, 0, 0), CREAM) oval(V(0.7, 0.7, 0.75), cf * CF(0, 1.45, -0.6), CREAM)
		for _, s in { -1, 1 } do oval(V(0.25, 0.6, 1.5), cf * CF(s * 0.45, 0.82, 0.25) * A(0.25, 0, 0), C(150, 166, 184)) oval(V(0.13, 0.16, 0.13), cf * CF(s * 0.28, 1.55, -0.83), INK) solo(V(0.09, 0.4, 0.09), cf * CF(s * 0.2, 0.2, 0), C(250, 170, 60), M.SmoothPlastic) end
		oval(V(0.2, 0.18, 0.55), cf * CF(0, 1.4, -1.05), C(250, 170, 60))
	end
	-- udice a kbelik
	list = { stick(V(8.2, DECK + 0.2, 343), V(12.4, DECK + 5, 347), 0.24, BEAM), stick(V(12.4, DECK + 5, 347), V(15, DECK + 6.6, 349.4), 0.14, BEAM), stick(V(15, DECK + 6.6, 349.4), V(15, 0.2, 349.4), 0.06, CREAM), block(V(0.3, 0.7, 0.7), CF(9.3, DECK + 1.3, 344) * A(0, 0.8, 0), INK, CYL), disc(0.36, 0.7, V(15, 0.2, 349.4), RED) }
	bake("Rod", list, M.SmoothPlastic, 50)
	list = { disc(0.8, 1.3, V(8.6, DECK + 0.65, 341), TEAL), disc(0.88, 0.2, V(8.6, DECK + 1.3, 341), CREAM), disc(0.72, 0.1, V(8.6, DECK + 1.42, 341), C(110, 200, 225)) }
	bake("Bucket", list, M.SmoothPlastic, 50)
end
work:Destroy() Fresh:Destroy()
local n, tris = 0, 0 for _, p in dock:GetDescendants() do if p:IsA("BasePart") then n += 1 if p:IsA("PartOperation") then tris += p.TriangleCount end end end
return "molo hotove, dilu " .. n .. ", trojuhelniku " .. tris
