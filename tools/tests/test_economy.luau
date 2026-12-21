local S = game.ReplicatedStorage.Shared:Clone()
local E, C, M = require(S.Economy), require(S.Config), require(S.MapData)
local out = {}
for _, luck in { 1, 2, 2.5 } do
	local o, sum = E.odds(luck), 0
	for _, v in o do sum += v end
	assert(math.abs(sum - 100) < 1e-6, "soucet sanci")
	local n, rng = table.create(6, 0), Random.new(1)
	for _ = 1, 200000 do n[E.roll(luck, rng)] += 1 end
	for i = 1, 6 do assert(math.abs(n[i] / 2000 - o[i]) < 0.4, "losovani nesedi") end
	table.insert(out, string.format("luck %.1f: %.2f %.2f %.2f %.2f %.2f %.3f", luck, table.unpack(o)))
end
for z = 1, 4 do for r = 1, 6 do local a, b = E.parse(E.id(z, r)) assert(a == z and b == r and C.NAMES[z][r]) end end
assert(E.parse("z9_r1") == nil and E.parse("x") == nil)
for t = 2, #C.BOATS do assert(C.BOATS[t].speed > E.speed(t - 1, E.fitMax(t - 1, "motor")) and C.BOATS[t].basket > E.capacity(t - 1, E.fitMax(t - 1, "basket")), "novy clun musi byt lepsi nez vylepseny stary") assert(C.BOATS[t].price > C.BOATS[t - 1].price and C.BOATS[t].speed > C.BOATS[t - 1].speed) end
local rng = Random.new(3)
for z = 1, 4 do for _ = 1, 500 do local p = M.randomPoint(z, rng) local r = Vector2.new(p.X, p.Z).Magnitude assert(E.zoneAt(r) == z) assert(r < E.maxRadius(C.ZONES[z].boat)) end end
return "OK\n" .. table.concat(out, "\n")
