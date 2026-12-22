-- Vymodeluje predlohy zelene (stromy, palmy, kere, trava, kvetiny, kameny) do ServerStorage.PlantKit.
-- build_world.luau je pak jen klonuje, takze telefon kresli hodne kusu najednou.
local M, V, C, A, CF = Enum.Material, Vector3.new, Color3.fromRGB, CFrame.Angles, CFrame.new
local SS, PI = game:GetService("ServerStorage"), math.pi
local old = SS:FindFirstChild("PlantKit") if old then old:Destroy() end
local kit = Instance.new("Folder") kit.Name = "PlantKit"
local work = Instance.new("Folder") work.Name = "PlantWork" work.Parent = workspace
local rng = Random.new(5)
local WHITE = Color3.new(1, 1, 1)
local BARK, BARK2 = C(128, 86, 56), C(104, 68, 46)

local function block(size, cf, color, class)
	local p = Instance.new(class or "Part")
	p.Size, p.CFrame, p.Color, p.Material, p.Anchored = size, cf, color, M.SmoothPlastic, true
	p.Parent = work
	return p
end
local function join(list, angle, material, fidelity)
	local first = table.remove(list, 1)
	local u = if #list > 0 then first:UnionAsync(list, Enum.CollisionFidelity.Box, fidelity or Enum.RenderFidelity.Automatic) else first
	if u ~= first then first:Destroy() for _, p in list do p:Destroy() end end
	if u:IsA("UnionOperation") then u.SmoothingAngle = angle end
	for _, p in { u } do p.Material, p.Anchored, p.CanCollide, p.CanTouch, p.Parent = material or M.SmoothPlastic, true, false, false, work end
	return u
end
-- oblak: prunik natocenych kvadru; vic kvadru = kulatejsi
local function blob(size, cf, color, round)
	local list = {}
	for _, r in if round then { { 0, 0, 0 }, { 0.9, 0.5, 0.2 }, { 0.2, 1, 0.8 }, { 0.6, 0.2, 1.2 }, { 1.2, 0.9, 0.5 } } else { { 0.3, 0.2, 0 }, { 0.3, 1, 0.8 }, { 1, 0.5, 0.3 } } do
		list[#list + 1] = block(V(size.X, size.X, size.X), A(r[1], r[2], r[3]), color)
	end
	local first = table.remove(list, 1)
	local u = first:IntersectAsync(list, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic)
	first:Destroy() for _, x in list do x:Destroy() end
	u.Size *= V(1, size.Y / size.X, size.Z / size.X) u.CFrame = cf * u.CFrame u.Parent = work
	return u
end
local function shade(low, high, t) return low:Lerp(high, math.clamp(t, 0, 1)) end
-- koruna: chomace { x, y, z, prumer }, dole tmavsi, nahore svetlejsi, obrostle spicatymi listy
local function crown(list, low, high, leaves)
	local out, leafs, lo, hi = {}, {}, 1e9, -1e9
	for _, b in list do lo, hi = math.min(lo, b[2] - b[4] / 2), math.max(hi, b[2] + b[4] / 2) end
	for i, b in list do
		local center, r = V(b[1], b[2], b[3]), b[4] / 2
		out[#out + 1] = blob(V(b[4], b[4] * 0.88, b[4]), CF(center) * A(0, i * 1.1, 0), shade(low, high, (b[2] - lo) / (hi - lo)), true)
		local n = leaves or 0
		for k = 1, n do -- listy rovnomerne po kouli, spickou ven a dolu
			local y = 0.97 - (k - 0.5) / n * 1.35
			local ring, a = math.sqrt(math.max(0, 1 - y * y)), k * 2.4 + i
			local dir = V(math.cos(a) * ring, y, math.sin(a) * ring)
			local at = center + dir * V(r, r * 0.88, r) * 1.02
			local hidden = false
			for j, o in list do if j ~= i and (at - V(o[1], o[2], o[3])).Magnitude < o[4] * 0.47 then hidden = true end end
			if not hidden then
				local down = V(0, -1, 0) + dir * dir.Y
				local out2 = (down.Unit + dir * 0.42).Unit -- lezi po povrchu jako taska, spicka odstava
				local s = 0.85 + (k % 3) * 0.15
				local color = shade(low, high, (at.Y - lo) / (hi - lo) + 0.16 + (k % 4) * 0.05)
				local cf = CFrame.lookAt(at, at + out2, dir)
				local size = math.clamp(b[4] * 0.27, 0.6, 1.9) * s
				-- list = jeden sikmy klin, stridave zrcadleny (dva na list byly na telefon moc)
				local q = if k % 2 == 0 then 1 else -1
				leafs[#leafs + 1] = block(V(0.12, size * 1.15, size * 1.6), cf * CF(0, 0, size * -0.3) * A(0, q * 0.3, -q * PI / 2), color, "WedgePart")
			end
		end
	end
	return out, leafs -- zvlast: kdyby se listy zarezavaly do koruny, vzniklo by moc trojuhelniku
end
-- vetev nebo kmen: osmihranne dilky podle bodu { x, y, z, sirka }
local function limb(out, points, color)
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local p, q, w = V(a[1], a[2], a[3]), V(b[1], b[2], b[3]), (a[4] + b[4]) / 2
		for _, roll in { 0, PI / 4 } do out[#out + 1] = block(V(w, w, (q - p).Magnitude + w * 0.35), CFrame.lookAt((p + q) / 2, q) * A(0, 0, roll), color) end
	end
end
local function add(name, parts, solid)
	if parts.crown then parts.Leaves, parts.Tips = join(parts.crown[1], 50), join(parts.crown[2], 20) parts.crown = nil end
	local m = Instance.new("Model") m.Name = name
	for label, u in parts do u.Name = label u.CastShadow = label == "Leaves" and (name:find("Tree") ~= nil or name == "Palm") -- stin jen od korun, ten je videt u.Parent = m end
	if solid then -- jednoduchy neviditelny valec misto slozite kolize
		local c = block(V(solid[2], solid[1], solid[1]), CF(solid[3] or 0, solid[2] / 2 - 0.5, 0) * A(0, 0, PI / 2), BARK) c.Shape, c.Transparency, c.CanCollide, c.CanTouch, c.CastShadow, c.Name, c.Parent = Enum.PartType.Cylinder, 1, true, false, false, "Solid", m
	end
	m.WorldPivot = CFrame.identity m.Parent = kit
	return m
end

local GREEN = { { C(66, 136, 74), C(150, 208, 96) }, { C(58, 128, 84), C(128, 200, 112) }, { C(222, 112, 146), C(255, 196, 212) } }
local function trunk(h, lean)
	local out = {}
	limb(out, { { 0, -0.8, 0, 2.3 }, { 0.1, 1.4, 0, 1.75 }, { lean * 0.4, h * 0.5, 0.2, 1.4 }, { lean, h, 0, 1.15 } }, BARK)
	for k = 0, 4 do local a = k * 2 * PI / 5 + 0.3 limb(out, { { math.cos(a) * 2.2, -0.5, math.sin(a) * 2.2, 0.55 }, { math.cos(a) * 0.5, 1.3, math.sin(a) * 0.5, 0.95 } }, BARK2) end
	limb(out, { { lean * 0.6, h * 0.62, 0, 0.8 }, { lean + 3.2, h * 0.92, 1.4, 0.55 } }, BARK) limb(out, { { lean * 0.5, h * 0.55, 0, 0.8 }, { lean - 3.2, h * 0.88, -1.2, 0.55 } }, BARK)
	return join(out, 45, M.Wood)
end
-- tri stromy: siroky, vyssi s patry, ruzove kvetouci
add("Tree1", { Trunk = trunk(9.5, 0.6), crown = { crown({ { 0.6, 12.4, 0, 8.2 }, { 4.6, 10.4, 1.6, 6.2 }, { -3.8, 10.2, -1.6, 6.4 }, { 1, 10, -4.2, 5.8 }, { -0.8, 10.4, 4, 5.8 }, { 1.6, 15, 0.8, 5.4 }, { -2, 13.8, 1.6, 5 } }, GREEN[1][1], GREEN[1][2], 26) } }, { 2, 10 })
add("Tree2", { Trunk = trunk(8, -0.4), crown = { crown({ { -0.4, 9, 0, 8 }, { 3, 8.2, 2.2, 5 }, { -3.4, 8.4, -2, 5.2 }, { -0.2, 12.4, 0.3, 6.6 }, { 2, 11.6, -1.8, 4.4 }, { -0.6, 15.6, 0, 5 }, { 0.2, 18, 0.2, 3.2 } }, GREEN[2][1], GREEN[2][2], 26) } }, { 2, 9 })
add("Tree3", { Trunk = trunk(7.5, 1), crown = { crown({ { 1, 10, 0, 7 }, { 4.6, 8.8, 1.8, 5.4 }, { -3.2, 8.8, -1.6, 5.8 }, { 0.6, 8.6, 4, 5 }, { 1.2, 8.8, -4, 5.2 }, { 2.2, 12.2, 0.4, 4.8 }, { -1.4, 11.8, 0.4, 4.6 } }, GREEN[3][1], GREEN[3][2], 26) } }, { 2, 8 })

-- palma: ohnuty kmen s prstenci, perovite listy, kokosy
do
	local out, points = {}, {}
	for i = 0, 5 do local t = i / 5 points[i + 1] = { t * t * 3.6, -0.8 + t * 16, 0, 1.75 - t * 0.75 } end
	limb(out, points, C(158, 116, 76))
	for i = 2, 5 do local p, q = points[i], points[i + 1] for _, roll in { PI / 8 } do out[#out + 1] = block(V(p[4] + 0.3, p[4] + 0.3, 0.32), CFrame.lookAt(V(p[1], p[2], p[3]), V(q[1], q[2], q[3])) * A(0, 0, roll), C(124, 86, 56)) end end
	local wood = join(out, 45, M.Wood)
	local top, fr = V(3.7, 15.4, 0), {}
	for k = 0, 6 do
		local turn, droop = CF(top) * A(0, k * PI / 3.5 + (k % 2) * 0.15, 0), 0.9 + (k % 2) * 0.5
		local color = shade(C(66, 148, 74), C(142, 206, 92), (k % 3) / 2 * 0.7 + 0.15)
		local function at(t) return V(0, 1.5 * math.sin(t * 2.4) - t * t * 4.2 * droop, -t * 8.4) end
		for i = 0, 3 do local a, b = at(i / 4), at((i + 1) / 4) fr[#fr + 1] = block(V(0.3 - i * 0.04, 0.22, (b - a).Magnitude + 0.1), turn * CFrame.lookAt((a + b) / 2, b), color:Lerp(C(190, 190, 90), 0.4)) end
		for i = 1, 5 do
			local t = i / 5.4
			local p, q = at(t), at(t + 0.06)
			local len = 2.7 * math.sin(math.clamp(t * 1.05 + 0.25, 0, 1) * PI) + 0.6
			for _, s in { -1, 1 } do
				local frame = turn * CFrame.lookAt(p, q) * A(0, -s * 0.95, 0) * A(-0.35, 0, 0) -- listek sklopeny dolu a dopredu
				fr[#fr + 1] = block(V(0.12, 1.75, len), frame * CF(0, 0, -len / 2) * A(0, 0, s * PI / 2), color:Lerp(WHITE, (i % 2) * 0.05), "WedgePart")
			end
		end
	end
	for k = 0, 2 do local a = k * 2.1 fr[#fr + 1] = blob(V(1.3, 1.4, 1.3), CF(top + V(math.cos(a) * 0.9, -0.8, math.sin(a) * 0.9)), C(120, 78, 50)) end
	add("Palm", { Trunk = wood, Leaves = join(fr, 20) }, { 1.7, 9, 0.5 })
end

-- kere; kvety jsou zvlast, aby sly prebarvit
for i, list in { { { 0, 1, 0, 3.4 }, { 1.9, 0.6, 0.5, 2.5 }, { -1.8, 0.7, -0.4, 2.7 }, { 0.3, 0.6, -1.7, 2.3 }, { 0.2, 2.1, 0.3, 2.1 } }, { { 0.8, 1, 0, 3 }, { -1.3, 0.8, 0.4, 2.9 }, { 2.4, 0.5, -0.5, 2 }, { -0.3, 0.5, 1.6, 2.2 }, { -0.9, 1.9, 0.2, 1.9 }, { -2.9, 0.4, -0.3, 1.7 } } } do
	local mass, tips = crown(list, C(62, 134, 76), C(148, 206, 98), 14)
	local fl = {}
	for k = 1, 9 do
		local b = list[(k - 1) % #list + 1]
		local dir = V(math.cos(k * 2.4), 0.55 + (k % 3) * 0.3, math.sin(k * 2.4)).Unit
		local at = CFrame.lookAt(V(b[1], b[2], b[3]) + dir * b[4] * 0.54, V(b[1], b[2], b[3]) + dir * 9)
		for q = 0, 1 do fl[#fl + 1] = block(V(0.62, 0.62, 0.14), at * A(0, 0, q * PI / 4), WHITE) end
	end
	local flowers = join(fl, 20) if flowers:IsA("UnionOperation") then flowers.UsePartColor = true end
	add("Bush" .. i, { crown = { mass, tips }, Flowers = flowers })
end
-- trsy travy: ohnuta stebla ze dvou dilku
for i = 1, 2 do
	local out = {}
	for k = 1, 9 do
		local a, h, r = k * 2.4 + i, rng:NextNumber(0.9, 1.9), rng:NextNumber(0.05, 0.6)
		local cf = CF(math.cos(a) * r, -0.1, math.sin(a) * r) * A(0, -a + PI / 2, 0) * A(0.12 + r * 0.6, 0, 0)
		local color = shade(C(92, 170, 74), C(176, 222, 104), rng:NextNumber())
		out[#out + 1] = block(V(0.12, h, 0.34), cf * CF(0, h / 2, 0) * A(0, PI / 2, 0), color, "WedgePart")
	end
	add("Tuft" .. i, { Leaves = join(out, 20) })
end
-- lucni kvetiny: stonky a listky, hlavicky zvlast na barveni
do
	local stems, heads = {}, {}
	for k = 1, 5 do
		local a, r, h = k * 2.4, 0.35 + k * 0.17, 1 + (k % 3) * 0.35
		local p = V(math.cos(a) * r, 0, math.sin(a) * r)
		stems[#stems + 1] = block(V(0.12, h, 0.12), CF(p + V(0, h / 2, 0)), C(88, 160, 76))
		stems[#stems + 1] = block(V(0.1, 0.6, 0.35), CF(p + V(0.15, 0.3, 0)) * A(0, a, 0.5), C(112, 186, 84), "WedgePart")
		local at = CF(p + V(0, h, 0)) * A(0.35 * math.cos(a), 0, 0.35 * math.sin(a))
		for q = 0, 1 do heads[#heads + 1] = block(V(0.66, 0.13, 0.66), at * A(0, q * PI / 4, 0), WHITE) end
		stems[#stems + 1] = block(V(0.3, 0.2, 0.3), at * CF(0, 0.07, 0) * A(0, 0.4, 0), C(255, 204, 84))
	end
	local h = join(heads, 20) h.UsePartColor = true
	add("Flowers", { Leaves = join(stems, 20), Flowers = h })
end
-- kameny s mechem
for i, list in { { { 0, 0.5, 0, 3.2 }, { 1.9, 0.2, 0.7, 1.9 }, { -1.3, 0.1, 1.2, 1.5 } }, { { 0, 0.9, 0, 4.4 }, { 2.6, 0.3, -0.6, 2.6 }, { -1.8, 0.4, 1.6, 2.4 }, { 0.6, 2.3, 0.3, 2.4 } } } do
	local out = {}
	for k, b in list do out[#out + 1] = blob(V(b[4], b[4] * 0.8, b[4] * 0.9), CF(b[1], b[2], b[3]) * A(0, k * 1.3, 0.1), shade(C(140, 138, 142), C(178, 174, 170), rng:NextNumber())) end
	out[#out + 1] = blob(V(list[1][4] * 0.75, 0.9, list[1][4] * 0.7), CF(0, list[1][2] + list[1][4] * 0.33, 0), C(128, 182, 92))
	add("Stone" .. i, { Rock = join(out, 15) }, nil)
end
work:Destroy() kit.Parent = SS
return "predlohy: " .. #kit:GetChildren()
