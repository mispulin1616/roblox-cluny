--!strict
-- Vlny. Jeden vzorec pro vsechno, co plave: clun na serveru i u hrace, zviratka, boje i pena vidi v jednu chvili stejnou vlnu.
local Config = require(script.Parent.Config)
local Waves = {}

-- smer, delka vlny ve studech, podil na vysce, posun
Waves.LIST = {
	{ x = 0.6, z = 0.8, length = 74, weight = 0.55, shift = 0 },
	{ x = -0.8, z = 0.6, length = 45, weight = 0.3, shift = 1.7 },
	{ x = 0.96, z = -0.28, length = 27, weight = 0.15, shift = 4.1 },
}
local GRAVITY = 30
local steps = {}
for i, w in Waves.LIST do
	local k = math.pi * 2 / w.length
	steps[i] = { kx = w.x * k, kz = w.z * k, k = k, omega = math.sqrt(GRAVITY * k), weight = w.weight, shift = w.shift }
end
Waves.steps = steps

function Waves.now(): number
	return workspace:GetServerTimeNow() % 86400
end

-- Jak velke je vlneni v dane vzdalenosti od ostrova. U mola je klid, s kazdym dalsim morem se vlny zvetsuji.
function Waves.swell(radius: number): number
	local from, last = 200, Config.HOME.swell
	for _, z in Config.ZONES do
		local calm = z.inner + 60
		if radius < calm then
			return last + (z.swell - last) * math.clamp((radius - from) / (calm - from), 0, 1)
		end
		from, last = z.outer - 40, z.swell
		if radius < from then return last end
	end
	return last
end

function Waves.height(x: number, z: number, t: number): number
	local sum = 0
	for _, s in steps do
		sum += math.sin(x * s.kx + z * s.kz - t * s.omega + s.shift) * s.weight
	end
	return sum * Waves.swell(math.sqrt(x * x + z * z))
end

-- Vyska a naklon trupu: porovna vodu pod pridi, zadi a obema boky. Velky clun proto male vlny neciti.
local TILT = 1.9 -- naklon trochu prehnany, aby byl videt i z dalky
function Waves.pose(x: number, z: number, yaw: number, width: number, length: number, t: number): (number, number, number)
	local fx, fz, l, w = -math.sin(yaw), -math.cos(yaw), length * 0.42, width * 0.5
	local bow, stern = Waves.height(x + fx * l, z + fz * l, t), Waves.height(x - fx * l, z - fz * l, t)
	local right, left = Waves.height(x - fz * w, z + fx * w, t), Waves.height(x + fz * w, z - fx * w, t)
	local pitch = math.clamp((bow - stern) / (l * 2) * TILT, -0.2, 0.2)
	local roll = math.clamp((right - left) / (w * 2) * TILT, -0.2, 0.2)
	return (bow + stern + right + left) / 4, pitch, roll
end

return Waves
