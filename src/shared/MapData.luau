--!strict
-- Rozmisteni skal je dane pevnym cislem, takze server i stavebni skript znaji stejna mista.
local Config = require(script.Parent.Config)
local MapData = {}
export type Rock = { zone: number, position: Vector3, radius: number }

local rocks: { Rock } = {}
local random = Random.new(2026)
for zone, z in Config.ZONES do
	local count = 5 + zone * 3
	for i = 1, count do
		local angle = (i + random:NextNumber(-0.3, 0.3)) / count * math.pi * 2
		local radius = random:NextNumber(z.inner + 45, z.outer - 45)
		local x, y = math.cos(angle) * radius, math.sin(angle) * radius
		local size = random:NextNumber(14, 24)
		if math.abs(x) > 90 or y < 0 or y > 530 then -- pred molem musi byt volno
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
	for _, rock in rocks do
		local away = Vector2.new(x - rock.position.X, zPos - rock.position.Z)
		local need = rock.radius + 18
		if away.Magnitude < need then
			local unit = if away.Magnitude > 0.1 then away.Unit else Vector2.xAxis
			return rock.position.X + unit.X * need, rock.position.Z + unit.Y * need
		end
	end
	return x, zPos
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
