local S = game.ReplicatedStorage.Shared:Clone()
local E, C = require(S.Economy), require(S.Config)
for e = 1, #C.EGGS do for r = 1, 6 do local id = E.petId(e, r) local a, b = E.parsePet(id) assert(a == e and b == r and C.EGGS[e].pets[r]) assert(E.petRate(id) > 0 and E.petSell(id) < C.EGGS[e].price) end end
assert(E.parsePet("e9_r1") == nil and E.petRate("x") == 0)
local best = E.best({ e1_r1 = 10, e1_r6 = 1, e2_r3 = 2 }, 5)
assert(best.e1_r6 == 1 and best.e2_r3 == 2 and best.e1_r1 == 2 and E.total(best) == 5)
assert(E.total(E.best({}, 5)) == 0)
assert(E.income({ e1_r1 = 2, e2_r1 = 1 }, 0) == 6 and E.income({ e1_r1 = 2, e2_r1 = 1 }, 1) == 9)
assert(E.boatPrice(2, 0) == 400 and E.boatPrice(2, 1) == 400 * E.scale(1))
return "PETS OK"
