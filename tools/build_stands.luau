-- Pet stanku na namesti. Kazdy ma vlastni strechu a vybaveni, spolecnou kostru, sloupy a platenou markyzu.
-- Dily se slepuji do par velkych kusu, aby to telefon zvladl. Da se poustet opakovane.
local Fresh = game:GetService("ReplicatedStorage").Shared:Clone()
local Config, Icons = require(Fresh.Config), require(Fresh.Icons)
local M, V, C, A, CF = Enum.Material, Vector3.new, Color3.fromRGB, CFrame.Angles, CFrame.new
local BALL, CYL, UP, PI = Enum.PartType.Ball, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.pi / 2), math.pi
local WOOD, DARK, CREAM, INK, LAMP = C(196, 136, 82), C(112, 70, 44), C(255, 243, 214), C(38, 50, 62), C(255, 208, 112)
local LIGHT, ROPE, STONE = C(222, 170, 112), C(234, 208, 158), C(168, 160, 158)
local RED, TEAL, GOLD, BRASS, PINK = C(232, 88, 72), C(64, 170, 164), C(250, 192, 62), C(206, 154, 72), C(250, 158, 178)
local WHITE = Color3.new(1, 1, 1)
local island = workspace.Island
local work = Instance.new("Folder") work.Name = "StandWork" work.Parent = workspace
local rng = Random.new(11)
local params = RaycastParams.new() params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }

local function block(size, cf, color, class, shape)
	local p = Instance.new(class or "Part")
	p.Size, p.CFrame, p.Color, p.Material, p.Anchored = size, cf, color, M.SmoothPlastic, true
	if shape then p.Shape = shape end
	p.CanCollide, p.CanTouch, p.CastShadow = false, false, false
	if p:IsA("Part") then p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth end
	p.Parent = work
	return p
end
-- trojuhelnik ze dvou klinu, z nich jsou plachty a lodni trup
local function tri(list, a, b, c, color, thick)
	local ab, ac, bc = b - a, c - a, c - b
	if ab.Magnitude > ac.Magnitude and ab.Magnitude > bc.Magnitude then a, b, c = b, c, a
	elseif ac.Magnitude > bc.Magnitude and ac.Magnitude > ab.Magnitude then a, b, c = c, a, b end
	-- ted je bc nejdelsi... srovnat podle nejdelsi hrany
	ab, ac, bc = b - a, c - a, c - b
	if bc.Magnitude < ab.Magnitude or bc.Magnitude < ac.Magnitude then a, b, c = b, c, a ab, ac, bc = b - a, c - a, c - b end
	local right = ac:Cross(ab) if right.Magnitude < 0.01 then return end
	right = right.Unit
	local up, back = bc:Cross(right).Unit, bc.Unit
	local h = math.abs(ab:Dot(up))
	if h < 0.06 then return end
	local d1, d2 = math.abs(ab:Dot(back)), math.abs(ac:Dot(back))
	if d1 > 0.06 then list[#list + 1] = block(V(thick, h, d1), CFrame.fromMatrix((a + b) / 2, right, up, back), color, "WedgePart") end
	if d2 > 0.06 then list[#list + 1] = block(V(thick, h, d2), CFrame.fromMatrix((a + c) / 2, -right, up, -back), color, "WedgePart") end
end
local function quad(list, a, b, c, d, color, thick) tri(list, a, b, c, color, thick) tri(list, a, c, d, color, thick) end
-- slepi seznam dilu do jednoho kusu; kdyz to nejde, necha je volne
local model, base
local function bake(name, list, material, angle, collide, shadow)
	for _, p in list do p.Material = material end
	local first = table.remove(list, 1)
	local ok, u = pcall(first.UnionAsync, first, list, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic)
	if not ok or not u then
		warn("neslepeno " .. name)
		table.insert(list, first)
		for _, p in list do p.CFrame = base * p.CFrame p.CastShadow, p.CanCollide, p.Name, p.Parent = shadow == true, collide == true, name, model end
		return nil
	end
	first:Destroy() for _, p in list do p:Destroy() end
	u.Name, u.Material, u.SmoothingAngle, u.Anchored, u.CanCollide, u.CanTouch, u.CastShadow = name, material, angle or 35, true, collide == true, false, shadow == true
	u.CFrame = base * u.CFrame u.Parent = model
	return u
end
local function solo(size, cf, color, material, shape, collide)
	local p = block(size, base * cf, color, nil, shape) p.Material, p.CanCollide, p.CastShadow, p.Parent = material or M.SmoothPlastic, collide == true, collide == true, model
	return p
end
local function oval(size, cf, color, material, parent)
	local p = solo(size, cf, color, material) local mesh = Instance.new("SpecialMesh") mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, p
	if parent then p.Parent = parent end
	return p
end
local function vary(color, amount) return color:Lerp(if rng:NextNumber() > 0.5 then WHITE else DARK, rng:NextNumber() * (amount or 0.14)) end
-- kruh z rovnych dilku (kormidlo, zachranny kruh, obruc)
local function ring(list, cf, r, thick, n, colors, wide)
	for k = 0, n - 1 do local a = k * 2 * PI / n list[#list + 1] = block(V(2 * r * math.tan(PI / n) + thick * 0.4, thick, wide or thick), cf * A(0, 0, a) * CF(0, r, 0), colors[k % #colors + 1]) end
end
-- osmihranny sloup ze ctyr otocenych desek
local function pole(list, x, z, y1, y2, w, color)
	for turn = 0, 3 do list[#list + 1] = block(V(w, y2 - y1, w * 0.4142), CF(x, (y1 + y2) / 2, z) * A(0, turn * PI / 4, 0), color) end
end
local function text(parent, face, size, label, color)
	local g = Instance.new("SurfaceGui") g.Face, g.CanvasSize, g.LightInfluence, g.MaxDistance = face, Vector2.new(size.X * 40, size.Y * 40), 0.2, 260
	local t = Instance.new("TextLabel") t.Name, t.Position, t.Size, t.BackgroundTransparency, t.TextScaled, t.Font, t.Text, t.TextColor3 = "SignText", UDim2.fromScale(0.05, 0.12), UDim2.fromScale(0.9, 0.8), 1, true, Enum.Font.LuckiestGuy, label, color or CREAM
	local k = Instance.new("UIStroke") k.Color, k.Thickness, k.Parent = INK, 3.5, t
	t.Parent = g g.Parent = parent
end
-- cedule: ram v barve stanku, prkna uvnitr, zlate rohy
local function sign(label, color, y, z, w)
	local b = solo(V(w, 2.6, 0.5), CF(0, y, z), C(150, 94, 56), M.WoodPlanks) b.Name = "Sign" text(b, Enum.NormalId.Front, b.Size, label)
	local f, edge = {}, color:Lerp(INK, 0.18)
	for _, k in { -1, 1 } do
		f[#f + 1] = block(V(w + 0.9, 0.5, 0.95), CF(0, y + k * 1.5, z), edge)
		f[#f + 1] = block(V(0.5, 3, 0.95), CF(k * (w / 2 + 0.2), y, z), edge)
		for _, q in { -1, 1 } do f[#f + 1] = block(V(0.8, 0.8, 1.1), CF(k * (w / 2 + 0.2), y + q * 1.5, z) * A(0, 0, PI / 4), GOLD) end
	end
	bake("SignFrame", f, M.SmoothPlastic, 20, false, true)
end
local function lantern(cf, glow)
	local f = { block(V(1.3, 0.2, 1.3), cf * CF(0, 0.8, 0), INK), block(V(0.8, 0.3, 0.8), cf * CF(0, 1.02, 0), INK), block(V(1.2, 0.25, 1.2), cf * CF(0, -0.75, 0), INK), block(V(0.16, 0.7, 0.16), cf * CF(0, 1.4, 0), INK), block(V(0.16, 0.16, 1.5), cf * CF(0, 1.75, 0.6), INK) }
	for _, x in { -0.48, 0.48 } do for _, z in { -0.48, 0.48 } do f[#f + 1] = block(V(0.13, 1.5, 0.13), cf * CF(x, 0, z), INK) end end
	bake("Lantern", f, M.Metal, 20)
	local lamp = solo(V(0.72, 1.3, 0.72), cf, LAMP, M.Neon) lamp.Name = "Lamp"
	if glow then local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Parent = LAMP, 22, 1, lamp end
end
local function emblem(name, cf, scale) local m = Icons.model(name) m.Name = "Emblem" m:ScaleTo(scale) m:PivotTo(base * cf) m.Parent = model return m end
local function barrel(x, z, fill)
	local w, f = {}, {}
	for k = 0, 9 do local a = k * PI / 5 w[#w + 1] = block(V(0.86, 3.1, 0.4), CF(x, 1.55, z) * A(0, a, 0) * CF(0, 0, 1.18), vary(WOOD, 0.2)) end
	w[#w + 1] = block(V(0.3, 2.3, 2.3), CF(x, 2.7, z) * UP, if fill then DARK else LIGHT, nil, CYL)
	bake("Barrel", w, M.Wood, 40, true, true)
	for _, y in { 0.7, 2.35 } do f[#f + 1] = block(V(0.28, 2.95, 2.95), CF(x, y, z) * UP, INK, nil, CYL) end
	for _, p in f do p.CFrame, p.Material, p.Parent = base * p.CFrame, M.Metal, model end
	for _, q in fill or {} do oval(V(1, 1, 1), CF(x + q[1], 3.1, z + q[2]), q[3]) end
end

-- spolecna kostra stanku
local function shell(color)
	local deck = {}
	for k = 0, 7 do deck[#deck + 1] = block(V(1.98, 0.4, 11.6 + (k * 3 % 2) * 0.3), CF(-7 + k * 2, 0.35, -0.2), vary(LIGHT, 0.22)) end
	for _, z in { -5, 0, 5 } do deck[#deck + 1] = block(V(15.6, 0.5, 0.6), CF(0, 0, z), DARK) end
	bake("Deck", deck, M.Wood, 20, true)
	-- zadni stena z natrenych prken, dole obklad
	local wall, tint = {}, color:Lerp(CREAM, 0.5)
	for k = 0, 8 do local h = 11.6 wall[#wall + 1] = block(V(1.46, h, 0.3 + (k % 2) * 0.1), CF(-5.9 + k * 1.475, h / 2 + 0.4, 4.6), vary(tint, 0.1)) end
	for _, y in { 0.9, 4.4, 11.6 } do wall[#wall + 1] = block(V(13.4, 0.5, 0.65), CF(0, y, 4.5), DARK) end
	bake("Wall", wall, M.Wood, 20, true, true)
	-- pult: ram, svisla prkna, konzolky a silna deska s hranou
	local front = {}
	for k = 0, 9 do front[#front + 1] = block(V(1.24, 3.3, 0.3 + (k % 2) * 0.12), CF(-5.85 + k * 1.3, 2.2, -4.5), vary(WOOD, 0.16)) end
	for _, y in { 0.75, 3.7 } do front[#front + 1] = block(V(13.6, 0.5, 0.65), CF(0, y, -4.55), DARK) end
	for _, x in { -6.6, 6.6 } do front[#front + 1] = block(V(0.4, 3.4, 3), CF(x, 2.2, -3), WOOD) end
	for _, x in { -4.3, 0, 4.3 } do front[#front + 1] = block(V(0.5, 3.4, 0.75), CF(x, 2.2, -4.55), DARK) front[#front + 1] = block(V(0.5, 0.9, 0.9), CF(x, 3.7, -5) * A(PI / 4, 0, 0), DARK) end
	local counter = bake("Counter", front, M.Wood, 20, true, true)
	local top = { block(V(15.4, 0.34, 4.6), CF(0, 4.32, -3.3), LIGHT), block(V(15, 0.3, 4.2), CF(0, 4.05, -3.3), DARK) }
	for k = -1, 1 do top[#top + 1] = block(V(15.4, 0.04, 0.06), CF(0, 4.49, -3.3 + k * 1.15), DARK) end
	bake("Top", top, M.Wood, 20, true, true)
	-- barevny ubrus s obloucky pres pult
	local cloth = { block(V(5.6, 0.1, 4.75), CF(0, 4.53, -3.3), color), block(V(5.6, 0.7, 0.1), CF(0, 4.2, -5.68), color) }
	for k = 0, 3 do cloth[#cloth + 1] = block(V(0.1, 1.4, 1.4), CF(-2.1 + k * 1.4, 3.86, -5.68) * A(0, PI / 2, 0), if k % 2 == 0 then color else CREAM, nil, CYL) end
	bake("Cloth", cloth, M.SmoothPlastic, 30)
	-- sloupy, kamenne patky, lana a vzpery
	local posts, feet, ropes = {}, {}, {}
	for _, x in { -6.9, 6.9 } do
		pole(posts, x, -4.2, 0.4, 16.4, 0.95, DARK) pole(posts, x, 4.4, 0.4, 12.6, 0.95, DARK)
		for _, z in { -4.2, 4.4 } do pole(feet, x, z, -0.6, 1, 1.75, STONE) end
		for _, y in { 5.6, 12.1 } do for k = 0, 2 do pole(ropes, x, -4.2, y + k * 0.36, y + k * 0.36 + 0.26, 1.22, ROPE) end end
		posts[#posts + 1] = block(V(0.45, 2.6, 0.45), CF(x - math.sign(x) * 0.95, 10.9, -4.2) * A(0, 0, math.sign(x) * PI / 4), DARK)
		posts[#posts + 1] = block(V(0.6, 0.6, 9), CF(x, 12.3, 0.1), DARK)
		solo(V(1.35, 1.35, 1.35), CF(x, 16.9, -4.2), C(255, 246, 236), M.SmoothPlastic, BALL).Reflectance = 0.1
	end
	for _, z in { -4.2, 4.4 } do posts[#posts + 1] = block(V(14.4, 0.6, 0.6), CF(0, 12.3, z), DARK) end
	bake("Posts", posts, M.Wood, 50, true, true) bake("Feet", feet, M.Slate, 30) bake("Ropes", ropes, M.SmoothPlastic, 30)
	return counter
end
-- prohnuta platena markyza se zakulacenym okrajem
local function awning(color, n, half, y0, z0, y1, z1)
	local list, w = {}, half * 2 / n
	for k = 0, n - 1 do
		local col, x, last = if k % 2 == 0 then color else CREAM, -half + (k + 0.5) * w, nil
		for i = 0, 3 do
			local t = i / 3
			local at = V(x, y0 + (y1 - y0) * t - math.sin(t * PI) * 0.45, z0 + (z1 - z0) * t)
			if last then local mid = (last + at) / 2 list[#list + 1] = block(V(w + 0.02, 0.18, (at - last).Magnitude + 0.12), CFrame.lookAt(mid, at), col) end
			last = at
		end
		list[#list + 1] = block(V(w + 0.02, 0.75, 0.16), CF(x, y1 - 0.3, z1), col)
		list[#list + 1] = block(V(0.16, w * 0.96, w * 0.96), CF(x, y1 - 0.66, z1) * A(0, PI / 2, 0), col, nil, CYL)
	end
	bake("Awning", list, M.SmoothPlastic, 45, false, true)
	local rod = solo(V(half * 2 + 0.8, 0.3, 0.3), CF(0, y1 + 0.05, z1 + 0.1), DARK, M.Wood, CYL) rod.Name = "Rod"
end
local function flat(color) -- rovny strop pod ozdobnou strechou
	local l = {} for k = 0, 7 do l[#l + 1] = block(V(1.98, 0.3, 10), CF(-7 + k * 2, 12.75, 0.1), vary(color, 0.12)) end
	bake("Roof", l, M.Wood, 20, false, true)
end

local kinds = {}
function kinds.boats(color)
	awning(color, 9, 7.6, 12.5, -4.2, 10.6, -8)
	-- strecha = prevraceny drevity clun
	local xs, half = { -9.4, -7.2, -3.6, 0, 3.6, 7.2, 9.4 }, { 0, 2.9, 4.5, 4.9, 4.5, 2.9, 0 }
	local prof = { { 1, 0 }, { 0.95, 1.7 }, { 0.68, 3.2 }, { 0, 4.4 } }
	local cols = { CREAM, color, color:Lerp(INK, 0.15) }
	local function at(i, j, s) local e = math.abs(i - 4) return V(xs[i] - (if e == 3 then math.sign(i - 4) * j * 0.25 else 0), 12.7 + prof[j][2] * (1 - (if e == 3 then 0.12 else 0)) , 0.3 + s * half[i] * prof[j][1]) end
	for j = 1, 3 do
		local list = {}
		for i = 1, 6 do for _, s in { -1, 1 } do quad(list, at(i, j, s), at(i + 1, j, s), at(i + 1, j + 1, s), at(i, j + 1, s), cols[j], 0.24) end end
		bake("Hull", list, M.WoodPlanks, 50, false, true)
	end
	local keel = { block(V(17.6, 0.7, 0.5), CF(0, 17.2, 0.3), DARK) }
	for _, s in { -1, 1 } do keel[#keel + 1] = block(V(0.5, 4.8, 0.5), CF(s * 9.1, 14.9, 0.3) * A(0, 0, s * 0.18), DARK) end
	bake("Keel", keel, M.Wood, 20)
	-- kormidlo na stene
	local wheel, at0 = {}, CF(0, 8.4, 4)
	ring(wheel, at0, 1.9, 0.45, 12, { WOOD }) ring(wheel, at0, 0.6, 0.4, 8, { DARK })
	for k = 0, 3 do wheel[#wheel + 1] = block(V(5.6, 0.3, 0.3), at0 * A(0, 0, k * PI / 4), DARK) end
	bake("Wheel", wheel, M.Wood, 30) solo(V(0.6, 1, 1), at0 * A(0, PI / 2, 0), BRASS, M.Metal, CYL)
	-- zkrizena vesla, zachranny kruh, stoceny provaz
	for _, s in { -1, 1 } do
		local oar = CF(-4.6, 8, 3.9 - s * 0.12) * A(0, 0, s * 0.42)
		bake("Oar", { block(V(0.28, 6.4, 0.28), oar, LIGHT), block(V(1, 1.9, 0.18), oar * CF(0, 3, 0), RED), block(V(1, 0.4, 0.2), oar * CF(0, 2.5, 0), CREAM), block(V(0.8, 0.28, 0.28), oar * CF(0, -3.1, 0), DARK) }, M.SmoothPlastic, 20)
	end
	local buoy = {} ring(buoy, CF(4.7, 8.6, 4), 1.25, 0.75, 16, { RED, RED, CREAM, CREAM }, 0.6) bake("Buoy", buoy, M.SmoothPlastic, 50)
	local coil = {} for k = 0, 2 do ring(coil, CF(4.8, 4.75 + k * 0.28, -3.2) * A(PI / 2, 0, 0), 0.85 - k * 0.06, 0.3, 10, { ROPE, C(214, 184, 130) }) end bake("Coil", coil, M.SmoothPlastic, 40)
	emblem("boat", CF(0, 6.9, -3.2) * A(0, PI, 0), 2)
	-- plan clunu na pultu
	local plan = { block(V(3.2, 0.06, 2.1), CF(-4.6, 4.54, -3.3) * A(0, 0.2, 0), C(70, 128, 178)), block(V(2, 0.08, 0.1), CF(-4.6, 4.55, -3) * A(0, 0.2, 0), CREAM), block(V(1.4, 0.08, 0.1), CF(-4.6, 4.55, -3.6) * A(0, 0.2, 0), CREAM), block(V(0.1, 0.08, 1), CF(-4.6, 4.55, -3.3) * A(0, 0.2, 0), CREAM), block(V(0.35, 0.35, 2.2), CF(-6.1, 4.68, -3) * A(0, 0.2, PI / 4), C(96, 154, 200)) }
	bake("Plan", plan, M.SmoothPlastic, 20)
	-- velka kotva oprena vedle stanku
	local a0 = CF(-9.7, 0.3, -3.4) * A(0.16, 0.5, 0.1)
	local anchor = { block(V(0.55, 5, 0.5), a0 * CF(0, 2.7, 0), INK), block(V(2.8, 0.5, 0.5), a0 * CF(0, 4.4, 0), INK) }
	for k = -3, 3 do local q = k * 0.36 anchor[#anchor + 1] = block(V(0.95, 0.55, 0.5), a0 * CF(math.sin(q) * 2.2, 2.6 - math.cos(q) * 2.2, 0) * A(0, 0, q), INK) end
	for _, s in { -1, 1 } do anchor[#anchor + 1] = block(V(1, 1, 0.45), a0 * CF(s * 2, 1.7, 0) * A(0, 0, PI / 4), INK) end
	ring(anchor, a0 * CF(0, 5.6, 0), 0.5, 0.24, 8, { INK })
	bake("Anchor", anchor, M.Metal, 30, false, true)
	barrel(9.6, -2.6) barrel(10.2, 0.8, { { 0, 0.4, RED }, { 0.6, -0.3, GOLD }, { -0.6, -0.3, RED } })
end
function kinds.upgrades(color)
	awning(color, 9, 7.6, 12.5, -4.2, 10.6, -8)
	-- sedlova strecha ze sindelu a kominek
	for _, s in { -1, 1 } do
		local l = {}
		for row = 0, 3 do for k = 0, 8 do
			local x = -8 + k * 2 - (row % 2) * 0.6
			l[#l + 1] = block(V(1.92, 0.3, 2.1), CF(x + 0.3, 13 + row * 1.15, 0.2 + s * (5.4 - row * 1.4)) * A(s * 0.62, 0, 0), vary(color:Lerp(INK, 0.12), 0.24))
		end end
		bake("Shingles", l, M.Wood, 20, false, true)
	end
	local gab = { block(V(17.4, 0.5, 0.7), CF(0, 17.3, 0.2), DARK) }
	for _, s in { -1, 1 } do tri(gab, V(s * 7, 12.5, -4.4), V(s * 7, 12.5, 4.8), V(s * 7, 16.8, 0.2), LIGHT, 0.3) end
	bake("Gable", gab, M.Wood, 20)
	bake("Chimney", { block(V(5, 1.1, 1.1), CF(5.2, 17, 2) * UP, INK, nil, CYL), block(V(0.35, 1.7, 1.7), CF(5.2, 19.4, 2) * UP, INK, nil, CYL), block(V(0.3, 1.5, 1.5), CF(5.2, 18, 2) * UP, BRASS, nil, CYL) }, M.Metal, 40)
	-- ozubene kolo na hrebeni
	local gear, g0 = {}, CF(-3.6, 19.4, -0.6)
	ring(gear, g0, 1.25, 0.75, 12, { BRASS }, 0.5)
	for k = 0, 7 do gear[#gear + 1] = block(V(0.65, 0.7, 0.5), g0 * A(0, 0, k * PI / 4) * CF(0, 1.9, 0), BRASS) end
	for k = 0, 1 do gear[#gear + 1] = block(V(2.6, 0.4, 0.4), g0 * A(0, 0, k * PI / 2 + 0.4), BRASS) end
	bake("Gear", gear, M.Metal, 30)
	-- naradi na desce
	local peg = { block(V(11.4, 4.6, 0.2), CF(0, 8.6, 4.2), DARK) } bake("Pegboard", { peg[1], block(V(10.9, 4.1, 0.2), CF(0, 8.6, 4.14), C(232, 196, 146)) }, M.Wood, 20)
	local steel = C(158, 174, 188)
	local h = CF(-4.2, 8.4, 3.9) * A(0, 0, 0.12) bake("Hammer", { block(V(0.34, 2.8, 0.3), h, LIGHT), block(V(1.7, 0.7, 0.5), h * CF(0, 1.4, 0), steel), block(V(0.42, 0.9, 0.36), h * CF(0, -1.1, 0), RED) }, M.SmoothPlastic, 20)
	local w = CF(-1.9, 8.5, 3.9) * A(0, 0, -0.1) local wr = { block(V(0.42, 2.4, 0.28), w, steel) } for _, s in { -1, 1 } do for _, q in { -1, 1 } do wr[#wr + 1] = block(V(0.36, 0.95, 0.3), w * CF(q * 0.36, s * 1.6, 0) * A(0, 0, -s * q * 0.25), steel) end end bake("Wrench", wr, M.Metal, 20)
	local sw = CF(1.4, 8.5, 3.9) * A(0, 0, 0.25) local saw = { block(V(2.7, 0.75, 0.12), sw, steel), block(V(0.85, 1.3, 0.35), sw * CF(1.7, 0, 0), RED) } for k = 0, 7 do saw[#saw + 1] = block(V(0.24, 0.24, 0.1), sw * CF(-1.2 + k * 0.33, -0.38, 0) * A(0, 0, PI / 4), steel) end bake("Saw", saw, M.SmoothPlastic, 20)
	local br = CF(4.4, 8.4, 3.9) bake("Brush", { block(V(0.35, 1.9, 0.28), br, GOLD), block(V(1.1, 0.4, 0.4), br * CF(0, 1.1, 0), steel), block(V(1, 0.9, 0.34), br * CF(0, 1.7, 0), TEAL) }, M.SmoothPlastic, 20)
	-- bedna s naradim, plechovky s vytekajici barvou, sverak
	bake("Toolbox", { block(V(2.9, 1.1, 1.5), CF(-4.7, 5.05, -3.4), RED), block(V(3.05, 0.22, 1.65), CF(-4.7, 5.62, -3.4), INK), block(V(2.6, 0.45, 1.2), CF(-4.7, 5.9, -3.4), RED), block(V(1.5, 0.2, 0.25), CF(-4.7, 6.7, -3.4), INK), block(V(0.2, 0.6, 0.25), CF(-5.35, 6.4, -3.4), INK), block(V(0.2, 0.6, 0.25), CF(-4.05, 6.4, -3.4), INK), block(V(0.5, 0.4, 0.15), CF(-4.7, 5.5, -4.2), GOLD) }, M.SmoothPlastic, 20)
	for k = 0, 2 do
		local c, x, y, z = ({ TEAL, GOLD, PINK })[k + 1], ({ 3.8, 5.4, 4.6 })[k + 1], if k == 2 then 5.75 else 4.5, -3.2
		bake("Can", { block(V(1.2, 1.25, 1.25), CF(x, y + 0.62, z) * UP, C(214, 220, 226), nil, CYL), block(V(0.14, 1.36, 1.36), CF(x, y + 1.18, z) * UP, steel, nil, CYL), block(V(0.16, 1.1, 1.1), CF(x, y + 1.22, z) * UP, c, nil, CYL), block(V(0.75, 0.75, 0.12), CF(x, y + 0.6, z - 0.62), c), block(V(0.22, 0.6, 0.14), CF(x + 0.2, y + 0.2, z - 0.63), c) }, M.SmoothPlastic, 30)
	end
	emblem("motor", CF(0, 6.7, -3.2) * A(0, PI, 0), 1.8)
	-- lodni motor na stojanu a kola
	local mo = CF(-10, 0.3, -2.6) * A(0, 0.35, 0)
	bake("MotorStand", { block(V(0.4, 3.8, 0.4), mo * CF(-0.8, 1.9, 0.5) * A(0.2, 0, 0), DARK), block(V(0.4, 3.8, 0.4), mo * CF(0.8, 1.9, 0.5) * A(0.2, 0, 0), DARK), block(V(2.6, 0.6, 0.5), mo * CF(0, 3.4, 0.2), DARK), block(V(2.6, 0.4, 0.4), mo * CF(0, 1, 0.7), DARK) }, M.Wood, 20)
	bake("Motor", { block(V(1.7, 1.5, 2.4), mo * CF(0, 4.6, -0.3), RED), block(V(1.5, 0.4, 2.1), mo * CF(0, 5.5, -0.3), RED), block(V(1.75, 0.3, 2.45), mo * CF(0, 4.4, -0.3), CREAM), block(V(0.6, 3, 0.8), mo * CF(0, 2.4, -0.6), steel), block(V(0.5, 0.5, 2), mo * CF(0, 1.2, -0.7), steel), block(V(2, 0.5, 0.14), mo * CF(0, 1.2, -1.8) * A(0.3, 0, 0.5), GOLD), block(V(2, 0.5, 0.14), mo * CF(0, 1.2, -1.8) * A(-0.3, 0, 2.07), GOLD) }, M.SmoothPlastic, 20, false, true)
	barrel(9.7, -2)
end
function kinds.rebirth(color)
	awning(color, 9, 7.6, 12.5, -4.2, 10.6, -8) flat(color:Lerp(CREAM, 0.4))
	-- obri musle s perlou nad ceduli
	for k = -4, 4 do
		local a = k * 0.33
		oval(V(3, 9.6 - math.abs(k) * 0.35, 1.7), CF(0, 13.9, 0) * A(0.1, 0, -a) * CF(0, 4.4, 0), if k % 2 == 0 then C(255, 176, 178) else C(255, 214, 196)).CastShadow = true
	end
	oval(V(7, 2.2, 2.6), CF(0, 13.2, 0.2), C(255, 214, 196))
	-- slunce na stene
	local sun, s0 = {}, CF(0, 8.6, 4)
	for k = 0, 15 do local len = if k % 2 == 0 then 1.7 else 1 sun[#sun + 1] = block(V(0.42, len, 0.25), s0 * A(0, 0, k * PI / 8) * CF(0, 1.5 + len / 2, 0), if k % 2 == 0 then GOLD else C(255, 158, 84)) end
	sun[#sun + 1] = block(V(0.35, 3.2, 3.2), s0 * A(0, PI / 2, 0), GOLD, nil, CYL) sun[#sun + 1] = block(V(0.45, 2.3, 2.3), s0 * A(0, PI / 2, 0), C(255, 224, 128), nil, CYL)
	bake("Sun", sun, M.SmoothPlastic, 30)
	-- krystaly: sestihranne tyce se spickou
	local cr = {}
	for i, c in { { -5.4, 2.4, 0.2, C(190, 150, 250) }, { -4.5, 3.2, -0.05, C(150, 190, 255) }, { -3.7, 2, -0.3, C(250, 160, 214) }, { -5, 1.4, 0.45, C(150, 230, 240) }, { -4, 1.2, -0.6, C(190, 150, 250) } } do
		local at = CF(c[1], 4.4, -3.2 + (i % 3) * 0.5 - 0.5) * A(0.12 * (i % 2), i, c[3])
		for _, t in { 0, PI / 3, 2 * PI / 3 } do cr[#cr + 1] = block(V(0.44, c[2], 0.76), at * CF(0, c[2] / 2, 0) * A(0, t, 0), c[4]) end
		cr[#cr + 1] = block(V(0.54, 0.54, 0.54), at * CF(0, c[2], 0) * A(PI / 4, 0, PI / 4), c[4]:Lerp(WHITE, 0.4))
	end
	bake("Crystals", cr, M.SmoothPlastic, 15)
	-- otevrena musle s perlou a svicky
	local m0 = CF(4.6, 4.6, -3.4)
	for k = -2, 2 do oval(V(0.75, 2.3, 0.5), m0 * CF(0, 0.2, 0.6) * A(-0.25, 0, -k * 0.38) * CF(0, 1, 0), if k % 2 == 0 then PINK else CREAM) end
	oval(V(2.6, 0.8, 1.9), m0 * CF(0, 0.15, -0.2), PINK) solo(V(1, 1, 1), m0 * CF(0, 0.75, -0.3), C(255, 250, 244), M.SmoothPlastic, BALL).Reflectance = 0.15
	local can = {} for i, c in { { 2.7, 1.1, -2.4 }, { 6.5, 1.5, -2.2 }, { 6.6, 0.8, -4 } } do can[#can + 1] = block(V(c[2], 0.6, 0.6), CF(c[1], 4.5 + c[2] / 2, c[3]) * UP, CREAM, nil, CYL) oval(V(0.24, 0.5, 0.24), CF(c[1], 4.75 + c[2], c[3]), C(255, 176, 72), M.Neon) end bake("Candles", can, M.SmoothPlastic, 40)
	emblem("rebirth", CF(0, 6.9, -3.2) * A(0, PI, 0), 2)
	-- korálove trsy po stranach
	for _, s in { -1, 1 } do
		local list, col = {}, if s < 0 then C(240, 120, 130) else C(250, 160, 96)
		local function branch(cf, len, w, deep) list[#list + 1] = block(V(w, len, w), cf * CF(0, len / 2, 0), col:Lerp(WHITE, (3 - deep) * 0.12)) if deep > 1 then for _, q in { -1, 1 } do branch(cf * CF(0, len * 0.86, 0) * A(q * 0.2, 1.1, q * 0.62), len * 0.72, w * 0.74, deep - 1) end end end
		for k = 0, 2 do branch(CF(s * (9.4 + k * 0.4), -0.2, -3 + k * 1.3) * A((k - 1) * 0.25, k * 2, s * (0.3 - k * 0.3)), 1.7, 0.62, 3) end
		bake("Coral", list, M.SmoothPlastic, 25, false, true)
	end
end
function kinds.book(color)
	awning(color, 9, 7.6, 12.5, -4.2, 10.6, -8)
	-- pruhovana stanova strecha s praporkem
	local tip, l = V(0, 21.6, 0.4), {}
	local c = { V(-8.2, 12.9, -4.1), V(8.2, 12.9, -4.1), V(8.2, 12.6, 5.4), V(-8.2, 12.6, 5.4) }
	for side = 1, 4 do
		local a, b, n = c[side], c[side % 4 + 1], if side % 2 == 1 then 8 else 6
		for k = 0, n - 1 do
			local p, q = a:Lerp(b, k / n), a:Lerp(b, (k + 1) / n)
			local pm, qm = p:Lerp(tip, 0.5) - V(0, 0.5, 0), q:Lerp(tip, 0.5) - V(0, 0.5, 0)
			local col = if k % 2 == 0 then color else CREAM
			quad(l, p, q, qm, pm, col, 0.16) tri(l, pm, qm, tip, col, 0.16)
		end
	end
	bake("Tent", l, M.SmoothPlastic, 30, false, true)
	bake("Flag", { block(V(0.25, 3, 0.25), CF(0, 22.6, 0.4), DARK), block(V(2, 1.1, 0.12), CF(1.1, 23.4, 0.4), RED), block(V(0.8, 0.8, 0.12), CF(2.1, 23.4, 0.4) * A(0, 0, PI / 4), RED) }, M.SmoothPlastic, 20)
	-- knihovna: police a ruzne vysoke knihy
	local sh = {} for _, y in { 5.2, 7.5, 9.8 } do sh[#sh + 1] = block(V(12.4, 0.35, 1.5), CF(0, y, 3.8), DARK) end for _, x in { -6.1, -2.1, 2.1, 6.1 } do sh[#sh + 1] = block(V(0.3, 6.4, 1.4), CF(x, 8.2, 3.85), DARK) end
	bake("Shelves", sh, M.Wood, 20)
	local bk, tones = {}, { RED, TEAL, GOLD, CREAM, C(112, 86, 170), C(74, 122, 178), C(196, 110, 74) }
	for _, y in { 5.38, 7.68 } do for _, x0 in { -5.8, -1.8, 2.4 } do
		local x = x0
		while x < x0 + 3.1 do
			local w, h = rng:NextNumber(0.34, 0.6), rng:NextNumber(1.3, 1.85)
			local col = tones[rng:NextInteger(1, 7)]
			local lean = if x > x0 + 2.7 then 0.14 else 0
			bk[#bk + 1] = block(V(w, h, 1), CF(x + w / 2 + lean, y + h / 2, 3.7) * A(0, 0, lean), col)
			bk[#bk + 1] = block(V(w + 0.02, 0.12, 1.04), CF(x + w / 2 + lean, y + h * 0.75, 3.7) * A(0, 0, lean), col:Lerp(GOLD, 0.7))
			x += w + 0.04
		end
	end end
	for k = 0, 4 do bk[#bk + 1] = block(V(0.4, 0.4, 1.4), CF(-5.2 + (k % 3) * 0.5, 10.2 + math.floor(k / 3) * 0.4, 3.6), CREAM) end
	bake("Books", bk, M.SmoothPlastic, 15)
	-- mapa pokladu, globus v obruci, lupa
	bake("Map", { block(V(3.4, 0.06, 2.3), CF(4.6, 4.54, -3.4) * A(0, -0.2, 0), C(244, 224, 176)), block(V(0.3, 0.3, 2.4), CF(6.2, 4.66, -3.7) * A(0, -0.2, PI / 4), C(230, 204, 150)), block(V(1.1, 0.08, 0.8), CF(4.1, 4.55, -3.1) * A(0, 0.5, 0), C(150, 196, 120)), block(V(0.7, 0.09, 0.14), CF(5.2, 4.56, -3.8) * A(0, 0.8, 0), RED), block(V(0.7, 0.09, 0.14), CF(5.2, 4.56, -3.8) * A(0, -0.8, 0), RED) }, M.SmoothPlastic, 20)
	local g0 = CF(-4.7, 6.35, -3.3) * A(0, 0, 0.35)
	solo(V(2.3, 2.3, 2.3), g0, C(84, 168, 208), M.SmoothPlastic, BALL)
	for _, q in { { 0.4, 0.3, -0.62, 1.2, 0.9, 1 }, { -0.5, -0.3, -0.6, 0.9, 1, 0.9 }, { 0.2, 0.55, 0.5, 1.3, 0.8, 1 } } do oval(V(q[4], q[5], q[6]), g0 * CF(q[1], q[2], q[3]), C(136, 200, 110)) end
	local gl = {} ring(gl, g0 * A(0, 0.5, 0), 1.35, 0.16, 16, { BRASS }) gl[#gl + 1] = block(V(0.25, 1.5, 1.5), CF(-4.7, 4.62, -3.3) * UP, DARK, nil, CYL) gl[#gl + 1] = block(V(0.6, 0.3, 0.3), CF(-4.7, 4.95, -3.3) * UP, BRASS, nil, CYL) bake("GlobeStand", gl, M.SmoothPlastic, 40)
	emblem("book", CF(0, 6.8, -3.2) * A(0, PI, 0), 1.9)
	-- dalekohled na trojnozce vedle stanku
	local t0 = CF(-10, 5, -3) * A(0, 0.3, 0)
	local legs = {} for k = 0, 2 do local a = k * 2 * PI / 3 legs[#legs + 1] = block(V(0.3, 5.3, 0.3), t0 * A(0, a, 0) * CF(0, -2.4, 0.95) * A(-0.38, 0, 0), DARK) end bake("Tripod", legs, M.Wood, 20)
	local tube = t0 * CF(0, 0.3, 0) * A(0.42, 0, 0) * A(0, PI / 2, 0)
	bake("Telescope", { block(V(2.6, 1.3, 1.3), tube * CF(1.2, 0, 0), TEAL, nil, CYL), block(V(1.8, 1, 1), tube * CF(-0.8, 0, 0), BRASS, nil, CYL), block(V(1.2, 0.7, 0.7), tube * CF(-2.1, 0, 0), INK, nil, CYL), block(V(0.35, 1.55, 1.55), tube * CF(2.5, 0, 0), BRASS, nil, CYL), block(V(0.3, 1.4, 1.4), tube * CF(0.1, 0, 0), BRASS, nil, CYL) }, M.SmoothPlastic, 40, false, true)
	barrel(9.7, -2.2, { { 0, 0.5, CREAM }, { 0.5, -0.4, C(230, 204, 150) }, { -0.6, -0.2, CREAM } })
end

local function eggs(color)
	-- kamenny schod, prouzkovany buben, mosazne obruce se svetylky
	solo(V(0.7, 13, 13), CF(0, 0.1, 0) * UP, STONE, M.Cobblestone, CYL, true)
	local body = {} for k = 0, 15 do body[#body + 1] = block(V(2.06, 4.6, 1.2), CF(0, 2.7, 0) * A(0, k * PI / 8, 0) * CF(0, 0, 4.45), if k % 2 == 0 then color else CREAM) end
	local counter = bake("Body", body, M.SmoothPlastic, 30, true, true)
	local brass = {} for _, r in { { 0.7, 5.35, 0.7 }, { 4.95, 5.4, 0.7 }, { 5.35, 4.9, 0.4 } } do ring(brass, CF(0, r[1], 0) * A(PI / 2, 0, 0), r[2] - 0.35, 0.9, 16, { BRASS }, r[3]) end
	bake("Rings", brass, M.Metal, 30)
	for k = 0, 11 do local a = (k + 0.5) * PI / 6 solo(V(0.5, 0.5, 0.5), CF(math.sin(a) * 5.45, 4.95, math.cos(a) * 5.45), if k % 2 == 0 then LAMP else C(255, 246, 224), M.Neon, BALL) end
	solo(V(0.5, 9, 9), CF(0, 5.2, 0) * UP, C(150, 60, 52), M.SmoothPlastic, CYL)
	local drum = Instance.new("Model") drum.Name = "Drum"
	for k = 1, 18 do
		local a, h = k * 2.4, 6.7 + (k % 4) * 1.3
		local r = 3 - math.abs(h - 8.8) * 0.4
		local egg = oval(V(1.9, 2.4, 1.9), CF(math.cos(a) * r, h, math.sin(a) * r) * A(k, k * 2, 0), Config.RARITIES[(k - 1) % 6 + 1].color, nil, drum)
		if k % 2 == 0 then local band = oval(V(1.97, 0.5, 1.97), CFrame.identity, egg.Color:Lerp(WHITE, 0.55), nil, drum) band.CFrame = egg.CFrame end
	end
	drum.WorldPivot = base * CF(0, 9, 0) drum.Parent = model
	local glass = solo(V(9.6, 9.6, 9.6), CF(0, 9.4, 0), C(205, 240, 250), M.Glass, BALL) glass.Transparency = 0.78
	-- vicko s korunkou a zlatym vajickem
	local lid = {} ring(lid, CF(0, 13.7, 0) * A(PI / 2, 0, 0), 2.2, 0.8, 12, { BRASS }, 0.7) for k = 0, 11 do lid[#lid + 1] = block(V(0.8, 0.8, 0.35), CF(0, 14.15, 0) * A(0, k * PI / 6, 0) * CF(0, 0, 2.35) * A(0, 0, PI / 4), BRASS) end bake("Lid", lid, M.Metal, 30)
	oval(V(4.2, 2.6, 4.2), CF(0, 14, 0), color)
	-- vydejni otvor s ramem, tackem a vajickem
	bake("Chute", { block(V(3.8, 0.45, 0.8), CF(0, 4.1, -5.1), BRASS), block(V(3.8, 0.45, 0.8), CF(0, 1.3, -5.1), BRASS), block(V(0.45, 3.2, 0.8), CF(-1.75, 2.7, -5.1), BRASS), block(V(0.45, 3.2, 0.8), CF(1.75, 2.7, -5.1), BRASS), block(V(3, 0.3, 1.7), CF(0, 1.35, -5.8), BRASS), block(V(0.25, 0.7, 1.7), CF(-1.6, 1.6, -5.8), BRASS), block(V(0.25, 0.7, 1.7), CF(1.6, 1.6, -5.8), BRASS) }, M.Metal, 20)
	solo(V(3.1, 2.5, 0.3), CF(0, 2.7, -5), INK) oval(V(1.2, 1.5, 1.2), CF(0, 2.2, -5.8) * A(0, 0, 0.3), GOLD)
	-- klika s kolem
	local crank, k0 = {}, CF(6.1, 3.2, 0) * A(0, PI / 2, 0)
	ring(crank, k0, 1.3, 0.35, 12, { BRASS }) for k = 0, 1 do crank[#crank + 1] = block(V(2.6, 0.28, 0.28), k0 * A(0, 0, k * PI / 2), BRASS) end crank[#crank + 1] = block(V(1.6, 0.6, 0.6), CF(5.4, 3.2, 0), BRASS, nil, CYL) crank[#crank + 1] = block(V(1.2, 0.35, 0.35), CF(6.7, 4.5, 0), BRASS, nil, CYL)
	bake("Crank", crank, M.Metal, 40) solo(V(1, 1, 1), CF(7.4, 4.5, 0), RED, M.SmoothPlastic, BALL)
	-- slavobrana s ceduli, pruhovanou striskou a lany
	local posts, ropes, feet = {}, {}, {}
	for _, x in { -7.4, 7.4 } do pole(posts, x, 2.4, -0.4, 19.6, 0.95, DARK) pole(feet, x, 2.4, -0.6, 1, 1.8, STONE) for _, y in { 5, 14.4 } do for k = 0, 2 do pole(ropes, x, 2.4, y + k * 0.36, y + k * 0.36 + 0.26, 1.22, ROPE) end end posts[#posts + 1] = block(V(0.5, 0.5, 4.6), CF(x, 16.6, 0.4), DARK) solo(V(1.35, 1.35, 1.35), CF(x, 20.1, 2.4), C(255, 246, 236), M.SmoothPlastic, BALL).Reflectance = 0.1 end
	for _, y in { 16.2, 19 } do posts[#posts + 1] = block(V(15.4, 0.6, 0.6), CF(0, y, 2.4), DARK) end
	bake("Posts", posts, M.Wood, 50, true, true) bake("Feet", feet, M.Slate, 30) bake("Ropes", ropes, M.SmoothPlastic, 30)
	awning(color, 9, 8, 20.4, 2.4, 19.2, -3.4)
	sign("EGG MACHINE", color, 17, -2, 13)
	-- tabulka sanci na stojanu
	local o = CF(-11.4, 4.8, -1) * A(0, -0.35, 0)
	local odds = solo(V(7, 7.4, 0.4), o, CREAM, M.SmoothPlastic, nil, true)
	local fr = {} for _, s in { -1, 1 } do fr[#fr + 1] = block(V(8, 0.5, 0.8), o * CF(0, s * 3.8, 0), DARK) fr[#fr + 1] = block(V(0.5, 8, 0.8), o * CF(s * 3.7, 0, 0), DARK) fr[#fr + 1] = block(V(0.5, 9.4, 0.5), o * CF(s * 2.8, -0.4, 0.75) * A(0.12, 0, 0), DARK) fr[#fr + 1] = block(V(4.7, 0.35, 1.7), o * CF(s * 2.1, 4.75, 0) * A(0, 0, -s * 0.32), color) end
	bake("OddsFrame", fr, M.Wood, 20, false, true)
	local g = Instance.new("SurfaceGui") g.Face, g.CanvasSize, g.LightInfluence, g.MaxDistance = Enum.NormalId.Front, Vector2.new(420, 444), 0.2, 160
	local function line(row, label, col, size)
		local t = Instance.new("TextLabel") t.Position, t.Size, t.BackgroundTransparency, t.TextScaled, t.Font, t.Text, t.TextColor3, t.TextXAlignment = UDim2.new(0.06, 0, 0, row), UDim2.new(0.88, 0, 0, size), 1, true, if row < 20 then Enum.Font.LuckiestGuy else Enum.Font.FredokaOne, label, col, Enum.TextXAlignment.Left t.Parent = g
		return t
	end
	line(12, "CHANCES", INK, 62).TextXAlignment = Enum.TextXAlignment.Center
	for r, info in Config.RARITIES do
		line(28 + r * 56, info.name, info.color:Lerp(INK, 0.35), 48).Size = UDim2.new(0.6, 0, 0, 48)
		line(28 + r * 56, info.weight .. "%", INK, 48).TextXAlignment = Enum.TextXAlignment.Right
	end
	g.Parent = odds
	return counter
end

local stands = { { "boats", "BOAT YARD", C(62, 150, 190), 218, "Boat Yard" }, { "upgrades", "WORKSHOP", C(98, 172, 110), 142, "Workshop" }, { "eggs", "EGG MACHINE", C(232, 88, 72), 180, "Egg Machine" }, { "rebirth", "REBIRTH", C(246, 176, 64), 256, "Rebirth" }, { "book", "DISCOVERIES", C(64, 170, 164), 104, "Discovery Book" } }
local out = {}
for i, s in stands do
	local old = island:FindFirstChild("Stand_" .. s[1]) if old then old:Destroy() end
	local a = math.rad(s[4])
	local x, z = math.sin(a) * 42, math.cos(a) * 42 + 12
	local hit = workspace:Raycast(V(x, 80, z), V(0, -120, 0), params)
	local y = if hit then hit.Position.Y else 0
	base = CFrame.lookAt(V(x, y, z), V(0, y, 20))
	model = Instance.new("Model") model.Name = "Stand_" .. s[1]
	local counter
	if s[1] == "eggs" then counter = eggs(s[3]) else
		counter = shell(s[3]) kinds[s[1]](s[3]) sign(s[2], s[3], 14.7, -4.5, 12.4)
		lantern(CF(-6.9, 8.9, -6.2), i % 2 == 0) lantern(CF(6.9, 8.9, -6.2), false)
	end
	local p = Instance.new("ProximityPrompt") p.ActionText, p.ObjectText, p.HoldDuration, p.MaxActivationDistance, p.RequiresLineOfSight = if s[1] == "eggs" then "Play" else "Open", s[5], 0, 13, false
	p.KeyboardKeyCode, p.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	p:SetAttribute("Panel", s[1]) p.Parent = counter
	model.WorldPivot = base * CF(0, 7, -1) model.Parent = island
	local n = 0 for _, d in model:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	out[#out + 1] = s[1] .. " " .. n
	task.wait()
end
work:Destroy()
return "stanky hotove, dilu: " .. table.concat(out, ", ")
