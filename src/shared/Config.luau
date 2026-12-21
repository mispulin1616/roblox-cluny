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

-- Prstence more kolem ostrova. boat = nejnizsi clun, ktery tam doplave.
Config.ZONES = {
	{ name = "Calm Lagoon", inner = 280, outer = 590, boat = 1, mult = 1, slots = 18, color = Color3.fromRGB(90, 220, 220) },
	{ name = "Coral Sea", inner = 610, outer = 970, boat = 2, mult = 4, slots = 26, color = Color3.fromRGB(255, 130, 110) },
	{ name = "Misty Waters", inner = 990, outer = 1330, boat = 3, mult = 14, slots = 32, color = Color3.fromRGB(150, 130, 230) },
	{ name = "Starry Ocean", inner = 1350, outer = 1650, boat = 5, mult = 45, slots = 36, color = Color3.fromRGB(255, 220, 110) },
}

-- Jmena, poradi = vzacnost 1 az 6. Model se hleda v ReplicatedStorage.CreatureModels podle id (z1_r1 ...).
Config.NAMES = {
	{ "Lilyshell", "Captain Otter", "Mossy Turtle", "Wavetail Fox", "Island Whale", "Lagoon Dragon" },
	{ "Bubblepuff", "Coralotl", "Pearl Mermaid", "Flame Ray", "Coral Stag", "Coral Phoenix" },
	{ "Cloud Duckling", "Lighthouse Crab", "Lantern Jelly", "Mushroom Wizard", "Moon Unicorn", "Mist Leviathan" },
	{ "Little Star", "Comet Penguin", "Crystal Narwhal", "Galaxy Manta", "Star Guardian", "Aurora Dragon" },
}

Config.BOATS = {
	{ name = "Raft", price = 0, speed = 36, basket = 4, size = Vector3.new(9, 3, 13) },
	{ name = "Rowboat", price = 400, speed = 44, basket = 6, size = Vector3.new(8, 3, 15) },
	{ name = "Motorboat", price = 6000, speed = 56, basket = 9, size = Vector3.new(9, 3, 18) },
	{ name = "Speedboat", price = 40000, speed = 70, basket = 12, size = Vector3.new(9, 3, 21) },
	{ name = "Star Ship", price = 300000, speed = 90, basket = 16, size = Vector3.new(12, 4, 26) },
}

Config.MAX_LEVEL = 10
Config.UPGRADE_ORDER = { "motor", "basket", "luck", "net", "pen" }
Config.UPGRADES = {
	motor = { name = "Engine", text = "Your boat is 5% faster", base = 120, growth = 1.9 },
	basket = { name = "Basket", text = "Room for 1 more creature", base = 180, growth = 2 },
	luck = { name = "Luck", text = "Better chance of rare creatures and pets", base = 250, growth = 2 },
	net = { name = "Net", text = "Catch faster and from farther away", base = 100, growth = 1.8 },
	pen = { name = "Bigger Pen", text = "Room for 1 more pet. You keep it after a rebirth.", base = 300, growth = 2.3 },
}

Config.REBIRTH_BASE = 1000000
Config.REBIRTH_SCALE = 9 -- po kazdem rebirthu jsou lode a vylepseni drazsi, protoze mazlicci zustavaji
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
-- Model mazlicka se hleda jako e1_r3; dokud neni, ukaze se docasna postavicka.
Config.EGGS = {
	{ name = "Lagoon Egg", price = 40, mult = 1, color = Color3.fromRGB(90, 220, 220), pets = { "Puddle Pup", "Kelp Kitten", "Sandy Hamster", "Tidepool Panda", "Sunbeam Lion", "Golden Griffin" } },
	{ name = "Coral Egg", price = 300, mult = 4, color = Color3.fromRGB(255, 130, 110), pets = { "Coral Bunny", "Reef Gecko", "Sponge Hedgehog", "Blossom Fawn", "Ruby Parrot", "Coral Kirin" } },
	{ name = "Misty Egg", price = 1800, mult = 14, color = Color3.fromRGB(150, 130, 230), pets = { "Foggy Owl", "Moss Bear", "Lantern Moth", "Ghost Kitty", "Moonlit Wolf", "Storm Dragon" } },
	{ name = "Starry Egg", price = 9000, mult = 45, color = Color3.fromRGB(255, 220, 110), pets = { "Comet Mouse", "Nebula Koala", "Starlight Fox", "Astro Sloth", "Eclipse Panther", "Cosmic Unicorn" } },
}

-- Bossove: v kazde oblasti jeden, honi jen hrace, ktery veze zviratka. Model se hleda jako b1 az b4.
Config.BOSSES = { "Captain Pinch", "Inkbeard", "Old Fogjaw", "Queen Stormcoil" }
Config.BOSS = {
	sight = 150, -- z teto dalky si hrace vsimne
	warn = 2, -- tolik sekund jen varuje, nez vyrazi
	speed = 0.86, -- cast rychlosti hracova clunu, takze se da vzdycky ujet
	chase = 14, -- po tolika sekundach to vzda
	lose = 240, -- kdyz ma hrac tenhle naskok, unikl
	reach = 14, -- na tuhle vzdalenost chytne
	rest = 10, -- potom odpociva
	safe = 25, -- a stejneho hrace necha tak dlouho byt
	swim = 14,
}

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
