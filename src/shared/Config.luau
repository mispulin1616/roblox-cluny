--!strict
-- Vsechna cisla hry na jednom miste. Kdyz chces neco vyvazit, men to tady.
local Config = {}

Config.RARITIES = {
	{ name = "Běžná", weight = 60, luck = 0, value = 5, respawn = 10, hold = 0.4, color = Color3.fromRGB(190, 200, 210) },
	{ name = "Neobvyklá", weight = 25, luck = 0.5, value = 12, respawn = 15, hold = 0.5, color = Color3.fromRGB(80, 210, 100) },
	{ name = "Vzácná", weight = 10, luck = 1, value = 35, respawn = 25, hold = 0.7, color = Color3.fromRGB(60, 150, 255) },
	{ name = "Epická", weight = 3.8, luck = 1.5, value = 120, respawn = 45, hold = 0.9, color = Color3.fromRGB(180, 90, 255) },
	{ name = "Legendární", weight = 1, luck = 2, value = 500, respawn = 90, hold = 1.2, color = Color3.fromRGB(255, 180, 30) },
	{ name = "Mýtická", weight = 0.2, luck = 2, value = 2500, respawn = 150, hold = 1.5, color = Color3.fromRGB(255, 70, 130) },
}

-- Prstence more kolem ostrova. boat = nejnizsi clun, ktery tam doplave.
Config.ZONES = {
	{ name = "Klidná laguna", inner = 170, outer = 480, boat = 1, mult = 1, slots = 18, color = Color3.fromRGB(90, 220, 220) },
	{ name = "Korálové moře", inner = 500, outer = 860, boat = 2, mult = 4, slots = 26, color = Color3.fromRGB(255, 130, 110) },
	{ name = "Mlžné vody", inner = 880, outer = 1220, boat = 3, mult = 14, slots = 32, color = Color3.fromRGB(150, 130, 230) },
	{ name = "Hvězdný oceán", inner = 1240, outer = 1540, boat = 5, mult = 45, slots = 36, color = Color3.fromRGB(255, 220, 110) },
}

-- Docasna jmena, poradi = vzacnost 1 az 6. Model se hleda v ReplicatedStorage.CreatureModels podle id (z1_r1 ...).
Config.NAMES = {
	{ "Bublinka", "Krabík Štípek", "Želva Mechovka", "Delfín Jiskra", "Perlový koník", "Lagunový dráček" },
	{ "Korálová rybka", "Ježek Bodlinka", "Chobotnička Inka", "Rejnok Plamínek", "Mořská víla", "Korálový fénix" },
	{ "Mlžná medúza", "Žabák Lucerna", "Vydra Stínka", "Duch námořníka", "Měsíční jednorožec", "Mlžný leviatan" },
	{ "Hvězdička", "Kometový tučňák", "Galaktická želva", "Vesmírná velryba", "Hvězdný strážce", "Král oceánu" },
}

Config.BOATS = {
	{ name = "Vor", price = 0, speed = 36, basket = 4, size = Vector3.new(9, 3, 13) },
	{ name = "Loďka", price = 250, speed = 44, basket = 6, size = Vector3.new(8, 3, 15) },
	{ name = "Motorový člun", price = 3000, speed = 56, basket = 9, size = Vector3.new(9, 3, 18) },
	{ name = "Rychločlun", price = 20000, speed = 70, basket = 12, size = Vector3.new(9, 3, 21) },
	{ name = "Hvězdná loď", price = 120000, speed = 90, basket = 16, size = Vector3.new(12, 4, 26) },
}

Config.MAX_LEVEL = 10
Config.UPGRADE_ORDER = { "motor", "basket", "luck", "net" }
Config.UPGRADES = {
	motor = { icon = "⚙️", name = "Motor", text = "Člun je o 5 % rychlejší", base = 100, growth = 1.9 },
	basket = { icon = "🧺", name = "Košík", text = "O 1 místo víc na zvířátka", base = 150, growth = 2 },
	luck = { icon = "🍀", name = "Štěstí", text = "Větší šance na vzácná zvířátka", base = 200, growth = 2 },
	net = { icon = "🥅", name = "Síť", text = "Chytáš rychleji a z větší dálky", base = 80, growth = 1.8 },
}

Config.REBIRTH_BASE = 250000
Config.REBIRTH_GROWTH = 2.5
Config.REBIRTH_COINS = 0.5 -- +50 % minci navzdy za kazdy rebirth
Config.REBIRTH_LUCK = 0.05
Config.REBIRTH_LUCK_CAP = 10
Config.DISCOVERY_COINS = 0.02 -- +2 % minci za kazdy objeveny druh
Config.DISCOVERY_BONUS = 3 -- prvni kus noveho druhu ma trojnasobnou cenu

Config.CATCH_RANGE = 24
Config.DEPOSIT_RANGE = 60
Config.SHOP_RANGE = 150
Config.ROTATE_SECONDS = 180 -- nechycene zviratko se po case vymeni, ale jen kdyz je hrac daleko
Config.ROTATE_DISTANCE = 500
Config.BEAM_DISTANCE = 900 -- z teto dalky je videt sloup svetla nad vzacnymi (4 hvezdy a vic)
Config.HOME_COOLDOWN = 30
Config.WATER_Y = 0
Config.DOCK = Vector3.new(0, 4, 150)

return Config
