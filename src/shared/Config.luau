--!strict
-- Vsechna cisla hry na jednom miste. Kdyz chces neco vyvazit, men to tady.
local Config = {}

Config.RARITIES = {
	{ name = "Common", weight = 60, luck = 0, value = 5, respawn = 10, hold = 0.4, color = Color3.fromRGB(190, 200, 210) },
	{ name = "Uncommon", weight = 25, luck = 0.5, value = 12, respawn = 15, hold = 0.5, color = Color3.fromRGB(80, 210, 100) },
	{ name = "Rare", weight = 10, luck = 1, value = 35, respawn = 25, hold = 0.7, color = Color3.fromRGB(60, 150, 255) },
	{ name = "Epic", weight = 3.8, luck = 1.5, value = 120, respawn = 45, hold = 0.9, color = Color3.fromRGB(180, 90, 255) },
	{ name = "Legendary", weight = 1, luck = 2, value = 500, respawn = 90, hold = 1.2, color = Color3.fromRGB(255, 180, 30) },
	{ name = "Mythic", weight = 0.2, luck = 2, value = 2500, respawn = 150, hold = 1.5, color = Color3.fromRGB(255, 70, 130) },
}

-- Domaci ostrov: vzdy teple odpoledne. mood = barvy svetla, vzduchu a vody, swell = vyska vln.
Config.HOME = { hour = 15.8, swell = 0.3, mood = { light = Color3.fromRGB(156, 162, 176), air = Color3.fromRGB(200, 225, 245), glow = Color3.fromRGB(106, 140, 170), haze = 1.2, fog = 0.28, water = Color3.fromRGB(8, 118, 158), clouds = Color3.fromRGB(255, 250, 244) } }

-- Prstence more kolem ostrova. boat = nejnizsi clun, ktery tam doplave, hour = denni doba, boss = kdo tam honi, chase = jak rychle.
-- rebirth = po kolikatem rebirthu se more otevre, island = jeden velky ostrov (uhel a polomer), air = co poletuje vzduchem, sky = polarni zare nebo bourka na obloze.
-- Dalsi oblast = dalsi radek tady, jmena v NAMES, pripadne vajicko v EGGS. Mapa se podle toho postavi sama.
Config.ZONES = {
	{ name = "Calm Lagoon", inner = 280, outer = 590, boat = 1, mult = 1, slots = 18, hour = 15.2, swell = 0.55, boss = "King Croak", chase = 30, color = Color3.fromRGB(90, 220, 220),
		mood = { light = Color3.fromRGB(156, 162, 176), air = Color3.fromRGB(200, 225, 245), glow = Color3.fromRGB(106, 140, 170), haze = 1.2, fog = 0.28, water = Color3.fromRGB(8, 118, 158), clouds = Color3.fromRGB(255, 250, 244) } },
	{ name = "Coral Sea", inner = 610, outer = 970, boat = 2, mult = 4, slots = 26, hour = 16.9, swell = 0.8, boss = "Captain Inky", chase = 37, color = Color3.fromRGB(255, 130, 110),
		mood = { light = Color3.fromRGB(172, 150, 144), air = Color3.fromRGB(236, 222, 226), glow = Color3.fromRGB(240, 170, 150), haze = 1.2, fog = 0.3, water = Color3.fromRGB(14, 128, 142), clouds = Color3.fromRGB(255, 222, 200) } },
	{ name = "Misty Waters", inner = 990, outer = 1330, boat = 3, mult = 14, slots = 32, hour = 17.5, swell = 0.7, boss = "Lanternjaw", chase = 48, color = Color3.fromRGB(150, 130, 230),
		mood = { light = Color3.fromRGB(160, 146, 190), air = Color3.fromRGB(196, 178, 232), glow = Color3.fromRGB(130, 110, 190), haze = 2.4, fog = 0.4, water = Color3.fromRGB(56, 78, 146), clouds = Color3.fromRGB(214, 196, 240) } },
	{ name = "Starry Ocean", inner = 1350, outer = 1650, boat = 4, mult = 45, slots = 36, hour = 21.5, swell = 1.05, boss = "Cosmo Shark", chase = 60, color = Color3.fromRGB(255, 220, 110),
		mood = { light = Color3.fromRGB(168, 158, 224), air = Color3.fromRGB(92, 84, 170), glow = Color3.fromRGB(50, 40, 110), haze = 1.4, fog = 0.34, water = Color3.fromRGB(46, 62, 168), clouds = Color3.fromRGB(120, 110, 190) } },
	{ name = "Ember Bay", inner = 1670, outer = 1990, boat = 5, rebirth = 1, mult = 130, slots = 40, hour = 17.5, swell = 0.95, boss = "Baron Magma", chase = 77, color = Color3.fromRGB(255, 120, 50), island = { angle = 62, size = 62 }, air = "embers",
		mood = { light = Color3.fromRGB(206, 140, 150), air = Color3.fromRGB(255, 130, 120), glow = Color3.fromRGB(200, 70, 110), haze = 2.4, fog = 0.3, water = Color3.fromRGB(44, 40, 96), clouds = Color3.fromRGB(255, 176, 130) } },
	{ name = "Frozen Fjord", inner = 2010, outer = 2330, boat = 6, rebirth = 2, mult = 360, slots = 44, hour = 19.4, swell = 0.65, boss = "Yeti Brr", chase = 90, color = Color3.fromRGB(150, 225, 255), island = { angle = 118, size = 60 }, air = "snow", sky = "aurora",
		mood = { light = Color3.fromRGB(196, 212, 255), air = Color3.fromRGB(120, 176, 230), glow = Color3.fromRGB(60, 120, 190), haze = 1.8, fog = 0.3, water = Color3.fromRGB(40, 158, 206), clouds = Color3.fromRGB(130, 140, 210) } },
	{ name = "Thunder Reef", inner = 2350, outer = 2670, boat = 7, rebirth = 3, mult = 1000, slots = 48, hour = 17.7, swell = 1.15, boss = "Old Tempest", chase = 106, color = Color3.fromRGB(190, 130, 255), island = { angle = 88, size = 64 }, air = "rain", sky = "storm",
		mood = { light = Color3.fromRGB(200, 184, 236), air = Color3.fromRGB(150, 110, 210), glow = Color3.fromRGB(120, 70, 170), haze = 2.6, fog = 0.33, water = Color3.fromRGB(38, 190, 196), clouds = Color3.fromRGB(116, 88, 176), cover = 0.86 } },
}

-- Zvuky z oficialnich knihoven zdarma v Roblox Creator Store. cut = po kolika vterinach zvuk utnout.
Config.SOUNDS = {
	calm = { id = 1845913205, volume = 0.25, loop = true },
	chase = { id = 9038713417, volume = 0.4, loop = true },
	waves = { id = 9120570887, volume = 1.2, loop = true },
	gulls = { id = 9112870623, volume = 0.6, loop = true },
	click = { id = 15675032796, volume = 0.4 },
	tick = { id = 9119975775, volume = 0.35, cut = 0.2 },
	catch = { id = 9119293555, volume = 1.6, cut = 1.5 },
	chime = { id = 9116394545, volume = 4, cut = 3 },
	great = { id = 1844016113, volume = 0.3, cut = 6 },
	pay = { id = 9113849011, volume = 0.6, cut = 2 },
	turbo = { id = 9126229255, volume = 0.2, cut = 1.5 },
	thunder = { id = 9120015808, volume = 0.35, cut = 8 },
	horn = { id = 9119077419, volume = 0.3, cut = 2 },
} :: { [string]: { id: number, volume: number, loop: boolean?, cut: number? } }

-- Jmena, poradi = vzacnost 1 az 6. Model se hleda v ReplicatedStorage.CreatureModels podle id (z1_r1 ...).
Config.NAMES = {
	{ "Lilyshell", "Captain Otter", "Reedwing Heron", "Wavetail Fox", "Island Whale", "Dreamscale Koi" },
	{ "Bubblepuff", "Coralotl", "Pearl Mermaid", "Sir Seahorse", "Coral Stag", "Opal Nautilus" },
	{ "Cloud Duckling", "Lighthouse Crab", "Lantern Jelly", "Mushroom Wizard", "Moonmist Wolf", "Lunar Moth" },
	{ "Twinkle Starfish", "Astro Hamster", "Crystal Narwhal", "Galaxy Manta", "Comet Pegasus", "Aurora Dragon" },
	{ "Cinder Snail", "Ember Newt", "Volcano Tortoise", "Magma Ram", "Obsidian Rhino", "Sunfire Lion" },
	{ "Snowball Seal", "Mitten Penguin", "Frost Owl", "Crystal Mammoth", "Northlight Bear", "Winter Swan" },
	{ "Sparky Eel", "Thunder Lamb", "Wind Sprite", "Thunder Tiger", "Storm Eagle", "Tempest Kirin" },
}

-- ===== CLUNY: vsechno o nich je v teto tabulce =====
-- basket = kolik zviratek uveze, friends = sedadla pro kamarady, rebirth = po kolikatem rebirthu se clun prodava, fit = vylepseni a cena kazde dalsi urovne v coinech.
-- Kazdy clun ma svoje vlastni urovne. Nastroje (net, turbo, radar, magnet, shield, twin) ma clun na urovni 1 zadarmo.
-- Pravidlo: novy clun bez vylepseni musi byt rychlejsi a vetsi nez predchozi clun se vsemi vylepsenimi (hlida to test).
Config.BOATS = {
	{ name = "Raft", price = 0, speed = 36, basket = 4, friends = 0, size = Vector3.new(9, 3, 13),
		fit = { motor = { 10, 20, 30 }, basket = { 15 } } },
	{ name = "Rowboat", price = 400, speed = 44, basket = 6, friends = 1, size = Vector3.new(9, 3, 18),
		fit = { motor = { 150, 250, 400 }, basket = { 200, 300 }, net = { 150, 250 } } },
	{ name = "Motorboat", price = 6000, speed = 56, basket = 9, friends = 2, size = Vector3.new(11, 3, 23),
		fit = { motor = { 1000, 1800, 2800 }, basket = { 1400, 2100 }, net = { 1000, 1800 }, turbo = { 1000, 1800 } } },
	{ name = "Speedboat", price = 40000, speed = 70, basket = 12, friends = 3, size = Vector3.new(12, 3, 28),
		fit = { motor = { 7500, 12000, 20000 }, basket = { 10000, 15000, 22000 }, net = { 7500, 12000 }, turbo = { 7500, 12000 }, radar = { 7500, 12000 } } },
	{ name = "Star Ship", price = 300000, speed = 90, basket = 16, friends = 5, size = Vector3.new(16, 4, 36),
		fit = { motor = { 36000, 60000, 96000 }, basket = { 48000, 72000, 110000 }, net = { 36000, 60000 }, turbo = { 36000, 60000 }, radar = { 36000, 60000 }, magnet = { 36000, 60000 } } },
	{ name = "Icebreaker", rebirth = 1, price = 1000000, speed = 107, basket = 20, friends = 5, size = Vector3.new(18, 4, 38),
		fit = { motor = { 120000, 200000, 320000 }, basket = { 160000, 240000, 360000, 480000 }, net = { 120000, 200000 }, turbo = { 120000, 200000 }, radar = { 120000, 200000 }, magnet = { 120000, 200000 }, shield = { 120000, 200000 } } },
	{ name = "Stormcatcher", rebirth = 2, price = 3500000, speed = 126, basket = 26, friends = 5, size = Vector3.new(19, 4, 40),
		fit = { motor = { 480000, 800000, 1300000 }, basket = { 640000, 960000, 1400000, 1900000, 2400000 }, net = { 480000, 800000 }, turbo = { 480000, 800000 }, radar = { 480000, 800000 }, magnet = { 480000, 800000 }, shield = { 480000, 800000 }, twin = { 480000, 800000 } } },
}
-- Co vylepseni delaji. free = uroven, kterou ma novy clun zadarmo. steps = co je napsane v dilne u kazde urovne.
Config.FIT_ORDER = { "motor", "basket", "net", "turbo", "radar", "magnet", "shield", "twin" }
Config.FIT = {
	motor = { name = "Engine", free = 0, text = "Each level makes this boat 5% faster.", power = 0.05 },
	basket = { name = "Basket", free = 0, text = "Each level makes room for 1 more creature." },
	net = { name = "Net", free = 1, text = "Catch faster and from farther away.", quick = { 0.1, 0.2, 0.3 }, reach = { 4, 8, 12 },
		steps = { "10% faster, reach +4", "20% faster, reach +8", "30% faster, reach +12" } },
	turbo = { name = "Turbo", free = 1, text = "Press Turbo to go 40% faster.", power = 0.4, time = { 2, 2.5, 3 }, wait = { 15, 13, 11 },
		steps = { "2s, ready again in 15s", "2.5s, ready again in 13s", "3s, ready again in 11s" } },
	radar = { name = "Radar", free = 1, text = "An arrow points to the nearest creature with 4 or more stars.", range = { 500, 750, 1000 },
		steps = { "Finds up to 500 away", "Finds up to 750 away", "Finds up to 1000 away" } },
	magnet = { name = "Magnet", free = 1, text = "Common creatures jump into your basket.", range = { 12, 18, 24 },
		steps = { "Pulls from 12 away", "Pulls from 18 away", "Pulls from 24 away" } },
	shield = { name = "Shield", free = 1, text = "Pushes a boss away. Ready again when you visit the dock.", time = { 3, 5, 7 },
		steps = { "Slows the boss for 3s", "Slows the boss for 5s", "Slows the boss for 7s" } },
	twin = { name = "Twin Net", free = 1, text = "A second net also catches the nearest creature.", range = { 160, 220, 280 },
		steps = { "Reaches 160 away", "Reaches 220 away", "Reaches 280 away" } },
}

-- Vylepseni na ostrove, plati pro vsechny cluny.
Config.MAX_LEVEL = 10
Config.UPGRADE_ORDER = { "luck", "pen" }
Config.UPGRADES = {
	luck = { name = "Luck", text = "Better chance of rare creatures and pets", base = 250, growth = 2 },
	pen = { name = "Bigger Pen", text = "Room for 1 more pet. You keep it after a rebirth.", base = 300, growth = 2.3 },
}

-- Plavby: prvni radek je zacatek hry, dalsi po kazdem rebirthu. boat = s jakym clunem se zacina, scale = kolikrat je vsechno drazsi (mazlicci totiz zustavaji), price = cena dalsiho rebirthu.
Config.VOYAGES = {
	{ boat = 1, scale = 1, price = 1e6 },
	{ boat = 3, scale = 15, price = 30e6 },
	{ boat = 4, scale = 40, price = 160e6 },
	{ boat = 5, scale = 110, price = 350e6 },
}
Config.VOYAGE_GROWTH = 2.5 -- po posledni radce uz jen tolikrat drazsi
Config.REBIRTH_COINS = 0.5 -- +50 % perel i coinu navzdy za kazdy rebirth
Config.REBIRTH_LUCK = 0.05
Config.REBIRTH_LUCK_CAP = 10
Config.DISCOVERY_COINS = 0.02 -- +2 % perel za kazdy objeveny druh
Config.DISCOVERY_BONUS = 3 -- prvni kus noveho druhu ma trojnasobnou cenu

Config.PLAYERS = 6 -- tolik je na ostrove ohrad
Config.CATCH_SHARE = 0.2 -- cast ceny v perlach hned pri chyceni, plna cena pak u mola
Config.PEN_SLOTS = 5
Config.PET_SELL = 0.2 -- za prodej mazlicka se vrati petina ceny vajicka

-- Kolik coinu za sekundu vydela mazlicek podle vzacnosti 1 az 6 (krat mult vajicka).
Config.PET_RATES = { 1, 2, 4, 9, 25, 90 }
-- Vajicka padaji z tociciho automatu jen za perly. pets = jmena podle vzacnosti 1 az 6.
-- Model mazlicka je v ReplicatedStorage.PetModels pod jmenem e1_r3.
Config.EGGS = {
	{ name = "Lagoon Egg", price = 40, mult = 1, color = Color3.fromRGB(90, 220, 220), pets = { "Clover Bunny", "Acorn Squirrel", "Honey Bear", "Blossom Unicorn", "Golden Griffin", "Rainbow Phoenix" } },
	{ name = "Coral Egg", price = 300, mult = 4, color = Color3.fromRGB(255, 130, 110), pets = { "Pebble Hedgehog", "Berry Panda", "Frost Kitten", "Ember Dragon", "Coral Griffin", "Sunset Phoenix" } },
	{ name = "Misty Egg", price = 1800, mult = 14, color = Color3.fromRGB(150, 130, 230), pets = { "Misty Bunny", "Dusk Squirrel", "Lilac Bear", "Twilight Unicorn", "Moonlit Griffin", "Storm Phoenix" } },
	{ name = "Starry Egg", price = 9000, mult = 45, color = Color3.fromRGB(255, 220, 110), pets = { "Comet Hedgehog", "Nebula Panda", "Starlight Kitten", "Cosmic Dragon", "Eclipse Griffin", "Galaxy Phoenix" } },
	{ name = "Ember Egg", price = 40000, mult = 130, color = Color3.fromRGB(255, 120, 50), pets = { "Cinder Bunny", "Lava Squirrel", "Magma Bear", "Blaze Unicorn", "Sunfire Griffin", "Inferno Phoenix" } },
	{ name = "Frost Egg", price = 160000, mult = 360, color = Color3.fromRGB(150, 215, 255), pets = { "Icicle Hedgehog", "Snowy Panda", "Glacier Kitten", "Blizzard Dragon", "Aurora Griffin", "Crystal Phoenix" } },
	{ name = "Storm Egg", price = 600000, mult = 1000, color = Color3.fromRGB(178, 120, 255), pets = { "Thunder Bunny", "Lightning Squirrel", "Raincloud Bear", "Tempest Unicorn", "Thunder Griffin", "Lightning Phoenix" } },
}

-- Bossove: v kazde oblasti jeden. Probudi ho chyceni vzacneho zviratka, honi jen toho, kdo ho chytil. Model boss_z1, boss_z2 ... v ReplicatedStorage.BossModels.
Config.BOSS = {
	rarity = 3, -- od kolika hvezdicek boss zviratko hlida
	boat = 2, -- dokud ma hrac v prvni plavbe jen vor, boss spi
	start = 110, -- vynori se tak daleko od clunu
	warn = 2, -- tolik sekund jen varuje, nez vyrazi
	chase = 25, -- po tolika sekundach to vzda
	charge = 0.25, charge_every = 8, charge_time = 2, -- kazdych 8 s na 2 s zrychli o 25 %
	reach = 14, -- na tuhle vzdalenost chytne
	rest = 90, -- dalsi honicka stejneho hrace nejdriv za tak dlouho
	reward = 0.25, -- kdyz hrac ujede, dostane za hlidane zviratko o ctvrtinu vic
	swim = 14,
}

-- Calm Lagoon jako cesta plna objevovani. Mista jsou v MapData.
Config.CHEST = { pearls = 10, refill = 240, range = 46 } -- kazdy hrac ma kazdou truhlu pro sebe, po refill sekundach je zase plna
Config.TIDE = { zone = 1, first = 240, wait = { 480, 780 }, time = 75 } -- zlaty priliv: v tomhle mori jsou chvili dvojnasobne perly
Config.CURRENT = 0.6 -- o kolik rychleji jede clun po proudu
Config.COVE_ROLLS = 3 -- v zatokach se losuje trikrat a plati nejvzacnejsi

Config.CATCH_RANGE = 24
Config.DEPOSIT_RANGE = 60
Config.SHOP_RANGE = 215
Config.ROTATE_SECONDS = 180 -- nechycene zviratko se po case vymeni, ale jen kdyz je hrac daleko
Config.ROTATE_DISTANCE = 500
Config.BEAM_DISTANCE = 900 -- z teto dalky je videt sloup svetla nad vzacnymi (4 hvezdy a vic)
Config.HOME_COOLDOWN = 30
Config.WATER_Y = 0
Config.DOCK = Vector3.new(0, 4, 250)
Config.HARBOR = 380 -- bliz k ostrovu se clun vola k molu

return Config
