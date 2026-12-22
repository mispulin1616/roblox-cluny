--!strict
-- Ciste vypocty bez vedlejsich ucinku. Pouziva je server i obrazovky, takze ukazana cisla vzdy sedi.
local Config = require(script.Parent.Config)
local Economy = {}

function Economy.id(zone: number, rarity: number): string
	return `z{zone}_r{rarity}`
end

function Economy.parse(id: string): (number?, number?)
	local z, r = string.match(id, "^z(%d+)_r(%d+)$")
	local zone, rarity = tonumber(z), tonumber(r)
	if zone and rarity and Config.ZONES[zone] and Config.RARITIES[rarity] then
		return zone, rarity
	end
	return nil, nil
end

function Economy.luck(level: number, rebirths: number): number
	return 1 + 0.1 * level + Config.REBIRTH_LUCK * math.min(rebirths, Config.REBIRTH_LUCK_CAP)
end

-- Skutecne sance v procentech, soucet je vzdy 100.
function Economy.odds(luck: number): { number }
	local out, total = {}, 0
	for i, r in Config.RARITIES do
		out[i] = r.weight * (1 + (luck - 1) * r.luck)
		total += out[i]
	end
	for i in out do
		out[i] = out[i] / total * 100
	end
	return out
end

function Economy.roll(luck: number, random: Random): number
	local pick = random:NextNumber() * 100
	local odds = Economy.odds(luck)
	for i, chance in odds do
		pick -= chance
		if pick < 0 then
			return i
		end
	end
	return 1
end

function Economy.multiplier(rebirths: number, discovered: number): number
	return (1 + Config.REBIRTH_COINS * rebirths) * (1 + Config.DISCOVERY_COINS * discovered)
end

function Economy.value(zone: number, rarity: number, multiplier: number): number
	return math.floor(Config.RARITIES[rarity].value * Config.ZONES[zone].mult * multiplier + 0.5)
end

-- Ceny v coinech rostou s kazdym rebirthem.
-- Radek z Config.VOYAGES a o kolik rebirthu uz je hrac za poslednim z nich.
function Economy.voyage(rebirths: number): (typeof(Config.VOYAGES[1]), number)
	local n = math.min(rebirths + 1, #Config.VOYAGES)
	return Config.VOYAGES[n], rebirths + 1 - n
end

function Economy.scale(rebirths: number): number
	local voyage, extra = Economy.voyage(rebirths)
	return math.floor(voyage.scale * Config.VOYAGE_GROWTH ^ extra + 0.5)
end

function Economy.boatPrice(tier: number, rebirths: number): number
	return Config.BOATS[tier].price * Economy.scale(rebirths)
end

-- Nejlepsi clun, ktery se v teto plavbe prodava. Je potreba k dalsimu rebirthu.
function Economy.bestBoat(rebirths: number): number
	local best = 1
	for tier, info in Config.BOATS do if rebirths >= ((info :: any).rebirth or 0) then best = tier end end
	return best
end

function Economy.upgradePrice(key: string, level: number, rebirths: number): number
	local u = Config.UPGRADES[key]
	return math.floor(u.base * u.growth ^ level / 5 + 0.5) * 5 * Economy.scale(rebirths)
end

function Economy.rebirthPrice(rebirths: number): number
	local voyage, extra = Economy.voyage(rebirths)
	return math.floor(voyage.price * Config.VOYAGE_GROWTH ^ extra + 0.5)
end

function Economy.petId(egg: number, rarity: number): string
	return `e{egg}_r{rarity}`
end

function Economy.parsePet(id: string): (number?, number?)
	local e, r = string.match(id, "^e(%d+)_r(%d+)$")
	local egg, rarity = tonumber(e), tonumber(r)
	if egg and rarity and Config.EGGS[egg] and Config.RARITIES[rarity] then
		return egg, rarity
	end
	return nil, nil
end

function Economy.petRate(id: string): number
	local egg, rarity = Economy.parsePet(id)
	return if egg and rarity then Config.EGGS[egg].mult * Config.PET_RATES[rarity] else 0
end

function Economy.petSell(id: string): number
	local egg = Economy.parsePet(id)
	return if egg then math.floor(Config.EGGS[egg].price * Config.PET_SELL) else 0
end

function Economy.penSlots(level: number, rebirths: number): number
	return Config.PEN_SLOTS + level + math.min(rebirths, #Config.VOYAGES - 1)
end

function Economy.total(t: { [string]: number }): number
	local n = 0
	for _, amount in t do n += amount end
	return n
end

-- Coiny za sekundu ze vsech mazlicku v ohrade.
function Economy.income(placed: { [string]: number }, rebirths: number): number
	local sum = 0
	for id, amount in placed do sum += Economy.petRate(id) * amount end
	return math.floor(sum * (1 + Config.REBIRTH_COINS * rebirths))
end

-- Nejlepsi mazlicci, kteri se vejdou do ohrady.
function Economy.best(pets: { [string]: number }, slots: number): { [string]: number }
	local order, out = {}, {}
	for id, amount in pets do
		if amount > 0 and Economy.petRate(id) > 0 then table.insert(order, id) end
	end
	table.sort(order, function(a, b)
		local x, y = Economy.petRate(a), Economy.petRate(b)
		return if x == y then a < b else x > y
	end)
	for _, id in order do
		local n = math.min(pets[id], slots)
		if n > 0 then
			out[id] = n
			slots -= n
		end
	end
	return out
end

-- Vylepseni clunu. bought = kolik urovni si hrac koupil, skutecna uroven je o uroven zadarmo vyssi. 0 = clun to nema.
function Economy.fitLevel(boat: number, key: string, bought: number?): number
	local b = Config.BOATS[boat]
	return if b and (b.fit :: any)[key] then (Config.FIT :: any)[key].free + (bought or 0) else 0
end

function Economy.fitMax(boat: number, key: string): number
	local b = Config.BOATS[boat]
	local prices = b and (b.fit :: any)[key]
	return if prices then (Config.FIT :: any)[key].free + #prices else 0
end

function Economy.fits(boat: number, bought: { [string]: number }): { [string]: number }
	local out = {}
	for _, key in Config.FIT_ORDER do out[key] = Economy.fitLevel(boat, key, bought[key]) end
	return out
end

-- Cena dalsi urovne, nil = uz je na maximu.
function Economy.fitPrice(boat: number, key: string, bought: number, rebirths: number): number?
	local prices = (Config.BOATS[boat].fit :: any)[key]
	local price = prices and prices[bought + 1]
	return if price then price * Economy.scale(rebirths) else nil
end

function Economy.capacity(boat: number, level: number): number
	return Config.BOATS[boat].basket + level
end

function Economy.speed(boat: number, level: number): number
	return Config.BOATS[boat].speed * (1 + Config.FIT.motor.power * level)
end

function Economy.catchRange(level: number): number
	return Config.CATCH_RANGE + (Config.FIT.net.reach[level] or 0)
end

function Economy.hold(rarity: number, level: number): number
	return Config.RARITIES[rarity].hold * (1 - (Config.FIT.net.quick[level] or 0))
end

-- Smi hrac do tohohle more?
function Economy.open(zone: number, boat: number, rebirths: number): boolean
	local z = Config.ZONES[zone]
	return boat >= z.boat and rebirths >= (z.rebirth or 0)
end

function Economy.maxRadius(boat: number, rebirths: number): number
	local radius = 0
	for i, z in Config.ZONES do
		if Economy.open(i, boat, rebirths) then
			radius = z.outer
		end
	end
	return radius
end

function Economy.zoneAt(radius: number): number?
	for i, z in Config.ZONES do
		if radius >= z.inner - 10 and radius < z.outer + 10 then
			return i
		end
	end
	return nil
end

local function trim(value: number, unit: string): string
	return (string.gsub(string.format("%.1f", value), "%.0$", "")) .. unit
end
function Economy.short(n: number): string
	if n >= 1e9 then
		return trim(n / 1e9, "B")
	elseif n >= 1e6 then
		return trim(n / 1e6, "M")
	elseif n >= 1e4 then
		return trim(n / 1e3, "K")
	end
	return tostring(math.floor(n))
end

return Economy
