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
for z = 1, #C.ZONES do for r = 1, 6 do local a, b = E.parse(E.id(z, r)) assert(a == z and b == r and C.NAMES[z][r]) end end
assert(E.parse("z9_r1") == nil and E.parse("x") == nil)
for t = 2, #C.BOATS do assert(C.BOATS[t].speed > E.speed(t - 1, E.fitMax(t - 1, "motor")) and C.BOATS[t].basket > E.capacity(t - 1, E.fitMax(t - 1, "basket")), "novy clun musi byt lepsi nez vylepseny stary") assert(C.BOATS[t].price > C.BOATS[t - 1].price and C.BOATS[t].speed > C.BOATS[t - 1].speed) end
local rng = Random.new(3)
for z = 1, #C.ZONES do for _ = 1, 500 do local p = M.randomPoint(z, rng) local r = Vector2.new(p.X, p.Z).Magnitude assert(E.zoneAt(r) == z) assert(r < E.maxRadius(C.ZONES[z].boat, C.ZONES[z].rebirth or 0)) end end
assert(E.maxRadius(5, 0) == C.ZONES[4].outer and E.maxRadius(5, 1) == C.ZONES[5].outer, "lavove more az po rebirthu")
assert(E.bestBoat(0) == 5 and E.bestBoat(1) == 6 and E.bestBoat(2) == 7 and E.maxRadius(7, 2) == C.ZONES[6].outer and E.maxRadius(7, 3) == C.ZONES[7].outer and E.maxRadius(6, 1) == C.ZONES[5].outer and E.maxRadius(6, 2) == C.ZONES[6].outer, "ledoborec po prvnim, led po druhem rebirthu")
for v = 1, 6 do assert(E.scale(v) > E.scale(v - 1) and E.rebirthPrice(v) > E.rebirthPrice(v - 1) and E.voyage(v).boat <= E.bestBoat(v)) end
return "OK\n" .. table.concat(out, "\n")
