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

function Economy.upgradePrice(key: string, level: number): number
	local u = Config.UPGRADES[key]
	return math.floor(u.base * u.growth ^ level / 5 + 0.5) * 5
end

function Economy.rebirthPrice(rebirths: number): number
	return math.floor(Config.REBIRTH_BASE * Config.REBIRTH_GROWTH ^ rebirths)
end

function Economy.capacity(boat: number, level: number): number
	return Config.BOATS[boat].basket + level
end

function Economy.speed(boat: number, level: number): number
	return Config.BOATS[boat].speed * (1 + 0.05 * level)
end

function Economy.catchRange(level: number): number
	return Config.CATCH_RANGE + level * 1.5
end

function Economy.hold(rarity: number, level: number): number
	return Config.RARITIES[rarity].hold * (1 - 0.06 * level)
end

function Economy.maxRadius(boat: number): number
	local radius = 0
	for _, z in Config.ZONES do
		if boat >= z.boat then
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

function Economy.short(n: number): string
	if n >= 1e9 then
		return (string.gsub(string.format("%.1f mld", n / 1e9), "%.", ","))
	elseif n >= 1e6 then
		return (string.gsub(string.format("%.1f mil", n / 1e6), "%.", ","))
	elseif n >= 1e4 then
		return (string.gsub(string.format("%.1f tis", n / 1e3), "%.", ","))
	end
	return tostring(math.floor(n))
end

return Economy
