--!strict
-- Rozmisteni skal je dane pevnym cislem, takze server i stavebni skript znaji stejna mista.
local Config = require(script.Parent.Config)
local MapData = {}
-- kind: nic = ostruvek, wall = skala z hraze nebo pruplavu (tall = vyska), beach = plochy ostruvek pod truhlou
export type Rock = { zone: number, position: Vector3, radius: number, kind: string?, tall: number? }

local rocks: { Rock } = {}
local random = Random.new(2026)
for zone, z in Config.ZONES do
	local count = 5 + zone * 3
	for i = 1, count do
		local angle = (i + random:NextNumber(-0.3, 0.3)) / count * math.pi * 2
		local radius = random:NextNumber(z.inner + 45, z.outer - 45)
		local x, y = math.cos(angle) * radius, math.sin(angle) * radius
		local size = random:NextNumber(14, 24)
		-- prvni more je rozvrzene rucne niz; pred molem a v proudu za branou musi byt volno
		if zone > 1 and (math.abs(x) > 90 or y < 0 or y > 760) then
			table.insert(rocks, { zone = zone, position = Vector3.new(x, 0, y), radius = size })
		end
	end
	if z.island then -- velky ostrov, ktery je videt uz z dalky
		local angle, radius = math.rad(z.island.angle), (z.inner + z.outer) / 2
		local at = Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
		for i = #rocks, 1, -1 do
			if rocks[i].zone == zone and (rocks[i].position - at).Magnitude < z.island.size + rocks[i].radius + 30 then table.remove(rocks, i) end
		end
		table.insert(rocks, { zone = zone, position = at, radius = z.island.size })
	end
end

-- ===== Calm Lagoon: brany, kanon, jeskyne, vrak a zatoky =====
-- Uhly ve stupnich: 90 = rovne od mola. Kazda skala je kruh, takze o ni vi boss, zviratka, pena i clun.
local lay = Random.new(77)
local function at(degrees: number, radius: number): Vector3
	local a = math.rad(degrees)
	return Vector3.new(math.cos(a) * radius, 0, math.sin(a) * radius)
end
local function rock(position: Vector3, radius: number, kind: string?, tall: number?)
	table.insert(rocks, { zone = 1, position = position, radius = radius, kind = kind, tall = tall })
end
local function wall(position: Vector3, radius: number, tall: number)
	rock(position + Vector3.new(lay:NextNumber(-3, 3), 0, lay:NextNumber(-3, 3)), radius + lay:NextNumber(-1.5, 2), "wall", tall * lay:NextNumber(0.7, 1.3))
end
export type Spot = { position: Vector3, look: Vector3 }
MapData.gates = { 90, 205, 325 }
MapData.gateHalf = 54 -- od stredu brany ke skale
MapData.chests = {} :: { Spot }
MapData.coves = {} :: { Vector3 } -- tady byvaji vzacnejsi zviratka
MapData.wreck = { position = at(290, 440), look = at(284, 300) }
MapData.canyon = { from = 130, to = 176, inner = 398, outer = 482, middle = 440, arches = { 138, 168 } }
MapData.grotto = { angle = 205, from = 388, to = 496, half = 27 }

-- hraz mezi prvnim a druhym morem
local RING = Config.ZONES[1].outer + 10
local steps = 146
for i = 1, steps do
	local degrees = i / steps * 360
	local free = true
	for _, gate in MapData.gates do
		local off = math.abs((degrees - gate + 180) % 360 - 180)
		if math.rad(off) * RING < MapData.gateHalf + 14 then free = false end
	end
	if free then wall(at(degrees, RING + math.sin(i * 0.7) * 7), 16.5, 15 + math.sin(i * 0.45) * 8 + i % 5 * 1.6) end
end
for _, gate in MapData.gates do
	for _, side in { -1, 1 } do rock(at(gate + side * math.deg(MapData.gateHalf / RING), RING), 14, "wall", 24) end
end
-- kanon: dve rady skal, v pulce vnejsi rady zatocka s truhlou
do
	local c, nook = MapData.canyon, 153
	for degrees = c.from + 2, c.to - 2, 3.6 do wall(at(degrees, c.inner), 14, 22) end
	for degrees = c.from, c.to, 3 do
		if math.abs(degrees - nook) > 4 then wall(at(degrees, c.outer), 14.5, 26) end
	end
	for k = -1, 1 do wall(at(nook + k * 3, c.outer + 44 - math.abs(k) * 12), 15, 24) end
	rock(at(nook, c.outer + 16), 9, "beach")
	table.insert(MapData.chests, { position = at(nook, c.outer + 14), look = at(nook, c.middle) })
end
-- jeskyne pred druhou branou: dve rady kruhu, strop k nim pristavi build_world
do
	local g = MapData.grotto
	local side = Vector3.new(-math.sin(math.rad(g.angle)), 0, math.cos(math.rad(g.angle)))
	for _, s in { -1, 1 } do
		for radius = g.from + 10, g.to - 10, 22 do rock(at(g.angle, radius) + side * s * (g.half + 22), 22, "cave") end
	end
	local middle = at(g.angle, (g.from + g.to) / 2)
	table.insert(MapData.chests, { position = middle + side * 32, look = middle })
	table.insert(MapData.coves, at(g.angle, g.from - 26))
end
-- zatoky ve tvaru podkovy, vjezd je z boku, takze od mola neni videt
for _, c in { { 38, 442, 1 }, { 247, 448, -1 } } do
	local middle = at(c[1], c[2])
	local open = math.rad(c[1]) + c[3] * math.pi / 2
	for k = -4, 4 do
		local a = open + math.pi + k * 0.51
		wall(middle + Vector3.new(math.cos(a), 0, math.sin(a)) * 58, 15, 20)
	end
	local back = Vector3.new(math.cos(open), 0, math.sin(open)) * -34
	rock(middle + back, 9, "beach")
	table.insert(MapData.chests, { position = middle + back * 0.96, look = middle })
	table.insert(MapData.coves, middle)
end
-- vrak na utesu
rock(MapData.wreck.position, 17, "beach")
rock(at(287.6, 424), 9, "beach") rock(at(296, 462), 14, "wall", 16) rock(at(286, 470), 13, "wall", 11)
table.insert(MapData.chests, { position = at(287.6, 424), look = at(287, 300) })
-- jehly pred treti branou
for _, q in { { 317, 500, 26 }, { 333, 500, 30 }, { 318, 532, 18 }, { 332, 532, 20 } } do wall(at(q[1], q[2]), 13, q[3]) end
-- ostruvky, kazdy s necim jinym
for _, q in { { 62, 372, 17 }, { 113, 505, 19 }, { 18, 500, 18 }, { 352, 385, 20 }, { 226, 355, 16 }, { 266, 372, 19 }, { 308, 372, 17 }, { 68, 515, 18 }, { 188, 500, 16 }, { 272, 530, 18 } } do rock(at(q[1], q[2]), q[3]) end

-- ===== Proudy: pruhy rychle vody =====
MapData.currents = { { at(90, 392), at(90, 700) }, { at(205, 366), at(205, 690) }, { at(325, 450), at(325, 690) }, {} } :: { { Vector3 } }
for degrees = MapData.canyon.from - 4, MapData.canyon.to + 4, 6 do table.insert(MapData.currents[4], at(degrees, MapData.canyon.middle)) end
MapData.currentWidth = 20 -- polovina sirky pruhu

-- Smer proudu v danem miste, nil = tady zadny neni.
function MapData.current(x: number, zPos: number): Vector3?
	local here = Vector3.new(x, 0, zPos)
	if here.Magnitude > 720 then return nil end
	for _, lane in MapData.currents do
		for i = 1, #lane - 1 do
			local along = lane[i + 1] - lane[i]
			local k = math.clamp((here - lane[i]):Dot(along) / along:Dot(along), 0, 1)
			if (lane[i] + along * k - here).Magnitude < MapData.currentWidth then return along.Unit end
		end
	end
	return nil
end
MapData.rocks = rocks

function MapData.isFree(x: number, zPos: number): boolean
	if math.abs(x) < 60 and zPos > 0 and zPos < 375 then
		return false -- molo a kotviste
	end
	for _, rock in rocks do
		if (Vector2.new(x, zPos) - Vector2.new(rock.position.X, rock.position.Z)).Magnitude < rock.radius + 16 then
			return false
		end
	end
	return true
end

-- Posune bod pryc od skaly, aby se clun neobjevil uvnitr.
function MapData.pushOut(x: number, zPos: number): (number, number)
	for _ = 1, 4 do -- vedle sebe muze byt vic skal, po odsunuti od jedne se zkontroluje dalsi
		local moved = false
		for _, rock in rocks do
			local away = Vector2.new(x - rock.position.X, zPos - rock.position.Z)
			local need = rock.radius + (if rock.kind then 13 else 18)
			if away.Magnitude < need - 0.05 then
				local unit = if away.Magnitude > 0.1 then away.Unit else Vector2.xAxis
				x, zPos, moved = rock.position.X + unit.X * need, rock.position.Z + unit.Y * need, true
			end
		end
		if not moved then break end
	end
	return x, zPos
end

-- Da se z mista na misto doplout rovne, bez skaly v ceste?
function MapData.clear(from: Vector3, to: Vector3): boolean
	local a, b = Vector3.new(from.X, 0, from.Z), Vector3.new(to.X, 0, to.Z)
	local way = b - a
	for _, rock in rocks do
		local k = math.clamp((rock.position - a):Dot(way) / math.max(way:Dot(way), 1), 0, 1)
		if (a + way * k - rock.position).Magnitude < rock.radius + 6 then return false end
	end
	return true
end

function MapData.randomPoint(zone: number, rng: Random): Vector3
	local z = Config.ZONES[zone]
	local x, y = 0, 0
	for _ = 1, 20 do
		local angle = rng:NextNumber() * math.pi * 2
		local radius = math.sqrt(rng:NextNumber((z.inner + 15) ^ 2, (z.outer - 15) ^ 2))
		x, y = math.cos(angle) * radius, math.sin(angle) * radius
		if MapData.isFree(x, y) then
			break
		end
	end
	return Vector3.new(x, Config.WATER_Y + 1.5, y)
end

return MapData
