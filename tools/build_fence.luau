-- Plot kolem ohrad. Vymodeluje par dilu (prkna, sloupek, lano, vratka) a naklonuje je, aby to telefon zvladl.
-- Spousti se po build_world.luau, da se poustet opakovane: stary plot nahradi.
local M, V, C, A = Enum.Material, Vector3.new, Color3.fromRGB, CFrame.Angles
local pens = workspace.Island.Pens
local DARK, ROPE, STONE, IRON = C(112, 70, 44), C(232, 208, 160), C(168, 160, 158), C(74, 58, 52)
local PLANKS = { C(226, 176, 118), C(214, 160, 102), C(234, 188, 132), C(220, 168, 112) }
local PI = math.pi
local work = Instance.new("Folder") work.Name = "FenceWork" work.Parent = workspace

local function block(size, cf, color, class)
	local p = Instance.new(class or "Part")
	p.Size, p.CFrame, p.Color, p.Material, p.Anchored = size, cf, color or DARK, M.Wood, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = work
	return p
end
local function finish(u, angle, material)
	u.Material, u.SmoothingAngle, u.Anchored = material or M.Wood, angle or 40, true
	u.Parent = work
	return u
end
local function cut(base, tools)
	for _, k in tools do k.Color = base.Color:Lerp(Color3.new(1, 0.95, 0.85), 0.22) end -- odrena svetlejsi hrana
	local u = base:SubtractAsync(tools, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic)
	base:Destroy() for _, t in tools do t:Destroy() end
	return finish(u)
end
local function join(list, angle, material)
	local first = table.remove(list, 1)
	local u = first:UnionAsync(list, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic)
	first:Destroy() for _, t in list do t:Destroy() end
	return finish(u, angle, material)
end
-- rez rovinou: vse za bodem at ve smeru normal zmizi
local function plane(at, normal) return block(V(8, 8, 2), CFrame.lookAt(at + normal * 1, at + normal * 2), DARK) end

-- prkno se zakulacenou spickou a zkosenymi hranami, pata v 0
local W, H, D = 1.36, 4.1, 0.38
local function plank(color, h)
	h = h or H
	local tools, r, top = {}, W / 2, V(0, h - W / 2, 0)
	for _, s in { -1, 1 } do
		for _, deg in { 30, 60 } do local n = V(s * math.sin(math.rad(deg)), math.cos(math.rad(deg)), 0) table.insert(tools, plane(top + n * r, n)) end
		table.insert(tools, plane(V(s * (r - 0.13), h / 2, -D / 2), V(s, 0, -1).Unit))
	end
	return cut(block(V(W, h, D), CFrame.new(0, h / 2, 0), color), tools)
end
-- osmihranny hranol se zkosenymi hranami
local function octagon(w, h, y, color, c)
	local tools = {}
	for _, x in { -1, 1 } do for _, z in { -1, 1 } do local n = V(x, 0, z).Unit table.insert(tools, plane(V(x * (w / 2 - c), y, z * w / 2), n)) end end
	return cut(block(V(w, h, w), CFrame.new(0, y, 0), color), tools)
end

local function panel(heights, tilts)
	local list = {}
	for i = 1, 4 do
		local p = plank(PLANKS[(i + #tilts + (heights[1] > 0 and 1 or 0)) % 4 + 1])
		p:PivotTo(CFrame.new((i - 2.5) * 1.68, H / 2 - 0.25 + heights[i], 0) * A(0, 0, math.rad(tilts[i])))
		table.insert(list, p)
	end
	for _, y in { 1.15, 2.75 } do
		table.insert(list, block(V(8, 0.56, 0.42), CFrame.new(0, y, 0.38), C(168, 114, 70)))
		for i = 1, 4 do table.insert(list, block(V(0.2, 0.2, 0.1), CFrame.new((i - 2.5) * 1.68, y, -0.21) * A(0, 0, PI / 4), IRON)) end
	end
	return join(list, 35)
end
local function gateLeaf()
	local list = {}
	for i = 1, 3 do local p = plank(PLANKS[i], 3.9 + i * 0.35) p:PivotTo(CFrame.new(i * 1.5 - 0.6, (3.9 + i * 0.35) / 2 + 0.35, 0)) table.insert(list, p) end
	for _, y in { 1.2, 3.2 } do table.insert(list, block(V(4.7, 0.56, 0.42), CFrame.new(2.4, y, 0.38), C(168, 114, 70))) table.insert(list, block(V(2.6, 0.26, 0.1), CFrame.new(1.3, y, -0.23), IRON)) end
	table.insert(list, block(V(4.6, 0.5, 0.36), CFrame.new(2.4, 2.2, 0.4) * A(0, 0, 0.42), C(168, 114, 70)))
	return join(list, 35)
end
local function post(w, h) return finish(octagon(w, h, h / 2 - 0.4, DARK, w * 0.2), 50) end
local function wrap(w) -- lano omotane kolem sloupku: ctyri oble zavity
	local list = {}
	table.insert(list, octagon(w + 0.14, 1.06, 0.4, C(204, 172, 118), w * 0.26)) -- jadro
	for k = 0, 2 do table.insert(list, octagon(w + 0.36, 0.24, k * 0.38 + 0.02, C(238, 214, 166), w * 0.27)) end
	return join(list, 50, M.SmoothPlastic)
end
local function cap(w) -- strecha sloupku: rimsa a sikma spicka
	local tools = {}
	for k = 0, 3 do local n = A(0, k * PI / 2, 0):VectorToWorldSpace(V(1, 1.5, 0).Unit) table.insert(tools, plane(V(0, 1.02, 0) + n * 0.12 + V(0, 0, 0), n)) end
	local top = cut(block(V(w, 1.1, w), CFrame.new(0, 0.55, 0)), tools)
	local u = join({ top, octagon(w + 0.3, 0.26, 0.05, DARK, 0.3) }, 30, M.SmoothPlastic)
	u.UsePartColor = true
	return u
end
local function rope(length, sag)
	local list, n, last = {}, 6, nil
	for i = 0, n do
		local t = i / n
		local at = V((t - 0.5) * length, -sag * 4 * t * (1 - t), 0)
		if last then table.insert(list, block(V(0.26, 0.26, (at - last).Magnitude + 0.1), CFrame.lookAt((at + last) / 2, at) * A(0, 0, PI / 4), ROPE)) end
		last = at
	end
	return join(list, 60, M.SmoothPlastic)
end
local function tuft()
	local list = {}
	for i, b in { { -0.45, 1.1, 0.4 }, { -0.1, 1.5, -0.12 }, { 0.3, 1.2, -0.42 }, { 0.62, 0.8, -0.65 } } do
		table.insert(list, block(V(0.16, b[2], 0.4), CFrame.new(b[1], b[2] / 2 - 0.1, (i % 2) * 0.25) * A(0, i * 1.3, b[3] * 0.6), C(96 + i * 8, 176 + i * 6, 74), "WedgePart"))
	end
	return join(list, 20, M.SmoothPlastic)
end

local kit = {
	panelA = panel({ 0, 0.14, 0.1, -0.06 }, { 0.8, -0.6, 0.4, -1 }),
	panelB = panel({ -0.05, 0.06, 0.16, 0.02 }, { -0.7, 0.9, -0.5, 0.6 }),
	leaf = gateLeaf(), post = post(1.4, 5.2), tall = post(1.75, 14.4), wrap = wrap(1.4), tallWrap = wrap(1.75),
	foot = nil, cap = cap(1.62), rope = rope(7.4, 0.5), tuft = tuft(),
}
kit.foot = octagon(2.7, 1.3, 0.35, STONE, 0.55) kit.foot.Material = M.Slate
local pivots = {} -- pocatek dilu = stred paty, stred kvadru si Studio posouva samo
for name, u in kit do u.RenderFidelity = Enum.RenderFidelity.Automatic pivots[name] = u.CFrame:Inverse() u.CanTouch = false u.Parent = nil end

local old = { "0.60,0.50,46.00", "0.50,0.60,40.00", "0.50,0.60,16.00", "1.20,1.20,4.60", "1.60,1.60,1.60", "1.30,1.30,13.00", "0.60,3.00,20.00" }
local remove = {}
for _, k in old do local t = k:split(",") table.sort(t) remove[table.concat(t, ",")] = true end
local tris = 0
for number = 1, #pens:GetChildren() do
	local pen = pens["Pen" .. number]
	local base = pen.Floor.CFrame * CFrame.new(0, -0.1, 0)
	local color = pen:GetAttribute("Color")
	for _, d in pen:GetChildren() do
		if d.Name == "Fence" then d:Destroy()
		elseif d.Name == "Part" and d:IsA("Part") then
			local t = { string.format("%.2f", d.Size.X), string.format("%.2f", d.Size.Y), string.format("%.2f", d.Size.Z) } table.sort(t)
			if remove[table.concat(t, ",")] then
				if t[3] == "20.00" or t[2] == "20.00" then color = d.Color end
				d:Destroy()
			end
		end
	end
	pen:SetAttribute("Color", color)
	local f = Instance.new("Model") f.Name = "Fence"
	local function put(name, cf, collide)
		local u = kit[name]:Clone()
		u.Name, u.CFrame, u.CanCollide, u.CastShadow = name, base * cf * pivots[name]:Inverse(), collide == true, name ~= "rope" and name ~= "post" and name ~= "cap" and name ~= "foot" and name ~= "leaf" and name ~= "tuft" and name ~= "wrap" and name ~= "tallWrap"
		u.Parent = f
		return u
	end
	local count = 0
	local function pole(x, z, pearl)
		put("post", CFrame.new(x, 0, z), true)
		put("cap", CFrame.new(x, 4.8, z)).Color = color:Lerp(Color3.new(), 0.14)
		put("wrap", CFrame.new(x, 3.6, z))
		if pearl then
			local b = block(V(1.15, 1.15, 1.15), base * CFrame.new(x, 6.15, z), C(255, 246, 236)) b.Shape, b.Material, b.Reflectance = Enum.PartType.Ball, M.SmoothPlastic, 0.12
			b.CanCollide, b.CanTouch, b.CastShadow, b.Name, b.Parent = false, false, false, "Pearl", f
		end
		count += 1
		if count % 2 == 0 then put("tuft", CFrame.new(x, 0, z) * A(0, count, 0) * CFrame.new(1, 0, 0.3)) end
	end
	local function run(x1, z1, x2, z2, outward, n)
		for i = 1, n do
			local a, b = V(x1, 0, z1):Lerp(V(x2, 0, z2), (i - 1) / n), V(x1, 0, z1):Lerp(V(x2, 0, z2), i / n)
			local mid = (a + b) / 2
			local cf = CFrame.lookAt(mid, mid + outward)
			local p = put(if (i + number) % 2 == 0 then "panelA" else "panelB", cf, true)
			p.Size = V((b - a).Magnitude, p.Size.Y, p.Size.Z)
			put("rope", cf * CFrame.new(0, 4.62, 0))
		end
	end
	run(-23, 20, 23, 20, V(0, 0, 1), 6)
	run(-23, -20, -23, 20, V(-1, 0, 0), 5) run(23, -20, 23, 20, V(1, 0, 0), 5)
	run(-23, -20, -7, -20, V(0, 0, -1), 2) run(7, -20, 23, -20, V(0, 0, -1), 2)
	for i = 0, 6 do pole(-23 + i * 46 / 6, 20, i == 0 or i == 6) end
	for i = 0, 4 do for _, x in { -23, 23 } do pole(x, -20 + i * 8, i == 0) end end
	pole(-15, -20) pole(15, -20)
	-- brana: silne sloupy na kamenech, vzpery, taskova striska a otevrena vratka
	for _, s in { -1, 1 } do
		put("tall", CFrame.new(s * 7, 0, -20), true) put("foot", CFrame.new(s * 7, 0, -20), true)
		for _, y in { 4.2, 10.4 } do put("tallWrap", CFrame.new(s * 7, y, -20)) end
		local brace = block(V(0.6, 3.4, 0.6), base * CFrame.new(s * 5.4, 10.2, -20) * A(0, 0, s * PI / 4), DARK) brace.CanCollide, brace.Parent = false, f
		put("leaf", CFrame.new(s * 6.1, 0, -19) * A(0, if s < 0 then -PI * 0.56 else -PI * 0.44, 0))
		for k = 0, 2 do
			local tile = block(V(20.4 - (k % 2) * 0.5, 0.34, 1.5), base * CFrame.new(0, 16.55 - k * 0.62, -20 + s * (0.62 + k * 1.02)) * A(s * 0.52, 0, 0), color:Lerp(Color3.new(1, 1, 1), if k == 1 then 0.28 else 0))
			tile.Material, tile.CanCollide, tile.Parent = M.WoodPlanks, false, f
		end
	end
	local ridge = block(V(21, 0.55, 0.7), base * CFrame.new(0, 16.95, -20), DARK) ridge.CanCollide, ridge.Parent = false, f
	f.Parent = pen
	task.wait()
end
work:Destroy()
local n = 0 for _, d in pens:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
return "plot hotovy, dilu v ohradach " .. n .. ", panel " .. tostring(kit.panelA.Size)
