--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Economy = require(Shared.Economy)
local MapData = require(Shared.MapData)
local Data = require(script.Parent.Data)
local Spawns = require(script.Parent.Spawns)
local Boats = require(script.Parent.Boats)
local Pens = require(script.Parent.Pens)
local Bosses = require(script.Parent.Bosses)

local remotes = ReplicatedStorage.Remotes
local StateEvent: RemoteEvent = remotes.State
local SpawnEvent: RemoteEvent = remotes.Spawns
local NoticeEvent: RemoteEvent = remotes.Notice
local Action: RemoteFunction = remotes.Action

local random = Random.new()
local lastCall: { [Player]: { [string]: number } } = {}
local ready: { [Player]: boolean } = {}
local saved: { [Player]: boolean } = {}

local function count(t: { [any]: any }): number
	local n = 0
	for _ in t do n += 1 end
	return n
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function flat(v: Vector3): Vector2
	return Vector2.new(v.X, v.Z)
end

-- Uroven vylepseni clunu, na kterem hrac prave jezdi.
local function gear(p: Data.Profile, key: string): number
	return Economy.fitLevel(p.boat, key, p.fit[p.boat][key])
end

local function push(player: Player)
	local p = Data.get(player)
	if not p then return end
	local up = table.clone(p.up)
	for _, key in Config.FIT_ORDER do up[key] = gear(p, key) end
	StateEvent:FireClient(player, {
		coins = p.coins, pearls = p.pearls, pets = p.pets, placed = p.placed, boat = p.boat, owned = p.owned, fit = p.fit, up = up, basket = p.basket, book = p.book,
		rebirths = p.rebirths, caught = p.caught, saving = saved[player] == true,
	})
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		(stats:FindFirstChild("Coins") :: NumberValue).Value = p.coins;
		(stats:FindFirstChild("Pearls") :: NumberValue).Value = p.pearls;
		(stats:FindFirstChild("Discoveries") :: NumberValue).Value = count(p.book)
	end
end

local function deposit(player: Player, p: Data.Profile): number
	local total, news = 0, {}
	for _, id in p.basket do
		local zone, rarity = Economy.parse(id)
		if zone and rarity then
			local value = Economy.value(zone, rarity, Economy.multiplier(p.rebirths, count(p.book)))
			if not p.book[id] then
				value *= Config.DISCOVERY_BONUS
				table.insert(news, id)
			end
			p.book[id] = (p.book[id] or 0) + 1
			total += value
		end
	end
	local amount = #p.basket
	total += p.extra -- odmena za unik bossovi
	p.basket, p.extra = {}, 0
	p.pearls += total
	push(player)
	if amount > 0 then NoticeEvent:FireClient(player, "deposit", { pearls = total, count = amount, news = news }) end
	return total
end

local guarded: { [Player]: string } = {} -- zviratko, ktere prave hlida boss
local handlers: { [string]: (Player, Data.Profile, any) -> (boolean, string?) } = {}

-- Perly hned pri chyceni. Za zlateho prilivu k tomu jeste jednou cela cena.
local function reward(p: Data.Profile, zone: number, rarity: number)
	local value = Economy.value(zone, rarity, Economy.multiplier(p.rebirths, count(p.book)))
	p.pearls += math.max(1, math.floor(value * Config.CATCH_SHARE))
	if zone == Config.TIDE.zone and workspace:GetAttribute("GoldenTide") then p.pearls += math.floor(value * (1 + Config.CATCH_SHARE)) end
end

-- Dvojita sit: vezme i druhe nejblizsi zviratko, kdyz je v dosahu a v kosiku je misto.
local function twin(player: Player, p: Data.Profile, from: Vector3)
	local range = Config.FIT.twin.range[gear(p, "twin")]
	if not range or #p.basket >= Economy.capacity(p.boat, gear(p, "basket")) then return end
	local best, nearest = nil, range
	for _, other in Spawns.all(player) do
		local zone = Economy.parse(other.id)
		local distance = (flat(other.position) - flat(from)).Magnitude
		if zone and distance < nearest and Economy.open(zone, p.boat, p.rebirths) then best, nearest = other, distance end
	end
	if not best then return end
	local zone, rarity = Economy.parse(best.id)
	Spawns.take(player, best.key)
	table.insert(p.basket, best.id)
	p.caught += 1
	reward(p, zone :: number, rarity :: number)
	NoticeEvent:FireClient(player, "twin", { key = best.key, id = best.id })
end

function handlers.catch(player, p, key)
	if type(key) ~= "number" then return false, nil end
	local creature = Spawns.find(player, key)
	local root = rootOf(player)
	if not creature or not root then return false, nil end
	local zone, rarity = Economy.parse(creature.id)
	if not zone or not rarity then return false, nil end
	if not Boats.isDriving(player) then return false, "Get in your boat first." end
	if #p.basket >= Economy.capacity(p.boat, gear(p, "basket")) then return false, "Your basket is full. Sail back to the dock!" end
	if not Economy.open(zone, p.boat, p.rebirths) then return false, if p.boat < Config.ZONES[zone].boat then "You need a better boat here." else "This sea opens after a rebirth." end
	if (flat(root.Position) - flat(creature.position)).Magnitude > Economy.catchRange(gear(p, "net")) + 14 then
		return false, "Too far away. Sail closer!"
	end
	local calls = lastCall[player]
	local now = os.clock()
	if now - (calls.caughtAt or 0) < Economy.hold(rarity, gear(p, "net")) * 0.8 then return false, nil end
	calls.caughtAt = now
	Spawns.take(player, key)
	table.insert(p.basket, creature.id)
	p.caught += 1
	reward(p, zone, rarity)
	twin(player, p, creature.position)
	push(player)
	if rarity >= Config.BOSS.rarity and (p.owned >= Config.BOSS.boat or p.rebirths > 0) and Bosses.wake(player, zone) then guarded[player] = creature.id end
	return true, creature.id
end

-- Truhla s perlami: kazdy hrac ma svoji, znovu se naplni za par minut.
function handlers.chest(player, p, index)
	local spot = if type(index) == "number" then MapData.chests[index] else nil
	local root = rootOf(player)
	if not spot or not root then return false, nil end
	if (flat(root.Position) - flat(spot.position)).Magnitude > Config.CHEST.range then return false, "Too far away. Sail closer!" end
	local calls = lastCall[player]
	calls.chests = calls.chests or {}
	if os.clock() - (calls.chests[index] or -1000) < Config.CHEST.refill then return false, "This chest is empty. Come back later!" end
	calls.chests[index] = os.clock()
	local pearls = math.floor(Config.CHEST.pearls * Economy.multiplier(p.rebirths, count(p.book)) + 0.5)
	p.pearls += pearls
	push(player)
	return true, `Treasure! +{pearls} pearls`
end

local function nearShop(player: Player): boolean
	local root = rootOf(player)
	return root ~= nil and flat(root.Position).Magnitude < Config.SHOP_RANGE
end

function handlers.buyBoat(player, p, tier)
	if tier ~= p.owned + 1 or not Config.BOATS[tier] then return false, "You can't buy this boat yet." end
	if tier > Economy.bestBoat(p.rebirths) then return false, "This boat comes after a rebirth." end
	if not nearShop(player) then return false, "The shop is on the island." end
	local price = Economy.boatPrice(tier, p.rebirths)
	if p.coins < price then return false, "You don't have enough coins yet." end
	p.coins -= price
	p.boat, p.owned, p.fit[tier] = tier, tier, {}
	Boats.remove(player)
	push(player)
	return true, `New boat: {Config.BOATS[tier].name}!`
end

function handlers.useBoat(player, p, tier)
	if type(tier) ~= "number" or tier % 1 ~= 0 or tier < 1 or tier > p.owned or tier == p.boat then return false, nil end
	if not nearShop(player) then return false, "Change boats on the island." end
	if #p.basket > 0 then return false, "Drop off your creatures at the dock first." end
	p.boat = tier
	Boats.remove(player)
	push(player)
	return true, `You will sail the {Config.BOATS[tier].name}.`
end

-- Vylepseni jednoho clunu, wanted = { boat, key }
function handlers.fit(player, p, wanted)
	if type(wanted) ~= "table" then return false, nil end
	local tier, key = wanted.boat, wanted.key
	if type(tier) ~= "number" or type(key) ~= "string" or not p.fit[tier] or tier > p.owned then return false, nil end
	if Economy.fitMax(tier, key) == 0 then return false, nil end
	local bought = p.fit[tier][key] or 0
	local price = Economy.fitPrice(tier, key, bought, p.rebirths)
	if not price then return false, "This is already at max level." end
	if not nearShop(player) then return false, "The shop is on the island." end
	if p.coins < price then return false, "You don't have enough coins yet." end
	p.coins -= price
	p.fit[tier][key] = bought + 1
	if tier == p.boat then Boats.remove(player) end -- pri dalsim nastoupeni uz ma vylepseni na sobe
	push(player)
	return true, `{Config.BOATS[tier].name}: {(Config.FIT :: any)[key].name} level {Economy.fitLevel(tier, key, bought + 1)}!`
end

function handlers.upgrade(player, p, key)
	if type(key) ~= "string" or not Config.UPGRADES[key] then return false, nil end
	local level = p.up[key]
	if level >= Config.MAX_LEVEL then return false, "This is already at max level." end
	if not nearShop(player) then return false, "The shop is on the island." end
	local price = Economy.upgradePrice(key, level, p.rebirths)
	if p.coins < price then return false, "You don't have enough coins yet." end
	p.coins -= price
	p.up[key] = level + 1
	push(player)
	return true, `{Config.UPGRADES[key].name}: level {level + 1}!`
end

function handlers.rebirth(player, p, expected)
	-- klient posila, kolikaty rebirth potvrdil, aby dvojklik neudelal dva
	if expected ~= p.rebirths then return false, nil end
	if not nearShop(player) then return false, "Rebirth is on the island." end
	if #p.basket > 0 then return false, "Drop off your creatures at the dock first." end
	local best = Economy.bestBoat(p.rebirths)
	if p.owned < best then return false, `Get the {Config.BOATS[best].name} first.` end
	local price = Economy.rebirthPrice(p.rebirths)
	if p.coins < price then return false, "You don't have enough coins yet." end
	p.coins, p.pearls, p.basket, p.extra = 0, 0, {}, 0
	p.up = { luck = 0, pen = p.up.pen } -- mazlicci i velikost ohrady zustavaji
	p.rebirths += 1
	local first = Economy.voyage(p.rebirths).boat
	p.boat, p.owned, p.fit = first, first, {}
	for i = 1, first do p.fit[i] = {} end
	Boats.remove(player)
	push(player)
	return true, "Rebirth! You now earn faster."
end

local function havePet(p: Data.Profile, id: any): boolean
	return type(id) == "string" and Economy.parsePet(id) ~= nil and (p.pets[id] or 0) > 0
end

function handlers.hatch(player, p, egg)
	local info = if type(egg) == "number" then Config.EGGS[egg] else nil
	if not info then return false, nil end
	if not nearShop(player) then return false, "Eggs are on the island." end
	if p.pearls < info.price then return false, "You don't have enough pearls yet." end
	p.pearls -= info.price
	local id = Economy.petId(egg, Economy.roll(Economy.luck(p.up.luck, p.rebirths), random))
	p.pets[id] = (p.pets[id] or 0) + 1
	if Economy.total(p.placed) < Economy.penSlots(p.up.pen, p.rebirths) then
		p.placed[id] = (p.placed[id] or 0) + 1
		Pens.show(player, p.placed)
	end
	push(player)
	return true, id
end

function handlers.place(player, p, id)
	if not havePet(p, id) or (p.placed[id] or 0) >= p.pets[id] then return false, nil end
	if Economy.total(p.placed) >= Economy.penSlots(p.up.pen, p.rebirths) then return false, "Your pen is full." end
	p.placed[id] = (p.placed[id] or 0) + 1
	Pens.show(player, p.placed)
	push(player)
	return true, nil
end

function handlers.take(player, p, id)
	if not havePet(p, id) or (p.placed[id] or 0) < 1 then return false, nil end
	local left = p.placed[id] - 1
	p.placed[id] = if left > 0 then left else nil
	Pens.show(player, p.placed)
	push(player)
	return true, nil
end

function handlers.best(player, p)
	p.placed = Economy.best(p.pets, Economy.penSlots(p.up.pen, p.rebirths))
	Pens.show(player, p.placed)
	push(player)
	return true, "Your best pets are in the pen!"
end

function handlers.sellPet(player, p, id)
	if not havePet(p, id) then return false, nil end
	if p.pets[id] <= (p.placed[id] or 0) then return false, "Take the pet out of your pen first." end
	local left = p.pets[id] - 1
	p.pets[id] = if left > 0 then left else nil
	local price = Economy.petSell(id)
	p.pearls += price
	push(player)
	return true, `+{price} pearls`
end

function handlers.boat(player, p)
	if Boats.isDriving(player) then return false, "You are already in your boat." end
	return Boats.summon(player, p.boat, Economy.fits(p.boat, p.fit[p.boat]), true), nil
end

local function sendHome(player: Player): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then return false end
	humanoid.Sit = false
	task.wait(0.15)
	Boats.remove(player)
	character:PivotTo(workspace.Island.Spawn.CFrame * CFrame.new(0, 5, 0))
	return true
end

function handlers.home(player)
	local calls = lastCall[player]
	local wait = Config.HOME_COOLDOWN - (os.clock() - (calls.homeAt or -1000))
	if wait > 0 then return false, `You can go home again in {math.ceil(wait)}s.` end
	if not sendHome(player) then return false, nil end
	calls.homeAt = os.clock()
	return true, nil
end

Bosses.sailing = Boats.isDriving
-- Stit clunu odrazi bosse jednou, znovu se nabije u mola.
local shieldUsed: { [Player]: boolean } = {}
Bosses.shield = function(player, zone)
	local p = Data.get(player)
	local level = if p then Economy.fitLevel(p.boat, "shield", p.fit[p.boat].shield) else 0
	if level == 0 or shieldUsed[player] then return nil end
	shieldUsed[player] = true
	NoticeEvent:FireClient(player, "shield", { boss = zone })
	return Config.FIT.shield.time[level]
end
-- Boss vezme jen zviratko, ktere hlidal. Zbytek kosiku se odevzda na ostrove, vsechno ostatni zustava.
Bosses.caught = function(player, zone)
	local p, id = Data.get(player), guarded[player]
	guarded[player] = nil
	if not p then return end
	local at = if id then table.find(p.basket, id) else nil
	if at then table.remove(p.basket, at) end
	local kept = #p.basket
	NoticeEvent:FireClient(player, "caught", { boss = zone, id = id, kept = kept })
	if kept > 0 then deposit(player, p) else push(player) end
	task.spawn(sendHome, player)
end
Bosses.escaped = function(player, zone, away)
	local p, id = Data.get(player), guarded[player]
	guarded[player] = nil
	local z, rarity = Economy.parse(id or "")
	if not away or not p or not z or not rarity then return end
	local extra = math.floor(Economy.value(z, rarity, Economy.multiplier(p.rebirths, count(p.book))) * Config.BOSS.reward)
	-- u ostrova se kosik mohl stihnout odevzdat driv, pak odmena prijde rovnou
	if #p.basket > 0 then p.extra += extra else
		p.pearls += extra
		push(player)
	end
	NoticeEvent:FireClient(player, "escaped", { boss = zone, extra = extra })
end
Bosses.start()

local COOLDOWN = { catch = 0.1, chest = 0.3, boat = 1.5, home = 0.5, buyBoat = 0.3, upgrade = 0.12, rebirth = 1, hatch = 0.4, useBoat = 0.3, fit = 0.12, place = 0.1, take = 0.1, best = 0.5, sellPet = 0.15 }

Action.OnServerInvoke = function(player: Player, name: any, argument: any): (boolean, string?)
	local p = Data.get(player)
	local handler = type(name) == "string" and handlers[name]
	if not p or not handler or not ready[player] then return false, nil end
	local calls = lastCall[player]
	local now = os.clock()
	if now - (calls[name] or -10) < COOLDOWN[name] then return false, nil end
	calls[name] = now
	return handler(player, p, argument)
end

local function luckOf(p: Data.Profile): number
	return Economy.luck(p.up.luck, p.rebirths)
end

StateEvent.OnServerEvent:Connect(function(player)
	-- klient hlasi, ze ma nactenou obrazovku
	local p = Data.get(player)
	local calls = lastCall[player]
	if not p or not calls or os.clock() - (calls.hello or -10) < 2 then return end
	calls.hello = os.clock()
	ready[player] = true
	push(player)
	SpawnEvent:FireClient(player, Spawns.all(player), {}, true)
	if not saved[player] then NoticeEvent:FireClient(player, "nosave", {}) end
end)

local function join(player: Player)
	if lastCall[player] then return end
	lastCall[player] = {}
	local p, loaded = Data.load(player)
	if not p then return end
	if player.Parent == nil then
		Data.release(player)
		return
	end
	saved[player] = loaded
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	for _, name in { "Coins", "Pearls", "Discoveries" } do
		local v = Instance.new("NumberValue")
		v.Name, v.Parent = name, stats
	end
	stats.Parent = player
	Spawns.start(player, luckOf(p))
	Pens.assign(player)
	Pens.show(player, p.placed)
	player:SetAttribute("Loaded", true)
	if RunService:IsStudio() then
		-- jen pro zkouseni ve Studiu: na serveru nastav hraci atribut TestCoins
		player:GetAttributeChangedSignal("TestCoins"):Connect(function()
			p.coins = player:GetAttribute("TestCoins") or p.coins
			push(player)
		end)
		player:GetAttributeChangedSignal("TestPearls"):Connect(function()
			p.pearls = player:GetAttribute("TestPearls") or p.pearls
			push(player)
		end)
	end
end

Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do task.spawn(join, player) end

Players.PlayerRemoving:Connect(function(player)
	Boats.leave(player)
	Pens.leave(player)
	Spawns.stop(player)
	ready[player], saved[player], guarded[player], shieldUsed[player] = nil, nil, nil, nil
	Data.release(player)
	lastCall[player] = nil
end)

game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		task.spawn(Data.save, player, true)
	end
	-- pocita i ukladani hracu, kteri prave odesli
	local limit = os.clock() + 25
	while Data.pending() > 0 and os.clock() < limit do task.wait(0.1) end
end)

task.spawn(function()
	while true do
		task.wait(60)
		for _, player in Players:GetPlayers() do
			task.spawn(function()
				Data.save(player, false)
				if saved[player] and Data.isLost(player) then
					saved[player] = false
					NoticeEvent:FireClient(player, "nosave", {})
				end
			end)
		end
	end
end)

-- Zlaty priliv: obcas na chvili, pro vsechny najednou. Klient podle atributu obarvi vodu.
task.spawn(function()
	task.wait(Config.TIDE.first)
	while true do
		workspace:SetAttribute("GoldenTide", true)
		task.wait(Config.TIDE.time)
		workspace:SetAttribute("GoldenTide", nil)
		task.wait(random:NextNumber(Config.TIDE.wait[1], Config.TIDE.wait[2]))
	end
end)

local nextIncome = os.clock() + 1
while true do
	task.wait(0.5)
	local payday = os.clock() >= nextIncome
	if payday then nextIncome = math.max(nextIncome + 1, os.clock()) end
	for _, player in Players:GetPlayers() do
		local p = Data.get(player)
		if not p or not ready[player] then continue end
		if payday then
			local income = Economy.income(p.placed, p.rebirths)
			if income > 0 then
				p.coins += income
				-- jen cislo, aby se otevrene okno obchodu neprekreslovalo kazdou sekundu
				NoticeEvent:FireClient(player, "coins", p.coins)
				local stats = player:FindFirstChild("leaderstats")
				local value = stats and stats:FindFirstChild("Coins")
				if value then (value :: NumberValue).Value = p.coins end
			end
		end
		local root = rootOf(player)
		if root and (flat(root.Position) - flat(Config.DOCK)).Magnitude < Config.DEPOSIT_RANGE then
			shieldUsed[player] = nil
			if #p.basket > 0 then deposit(player, p) end
		end
		local added, removed = Spawns.step(player, luckOf(p), root and root.Position)
		if #added > 0 or #removed > 0 then
			SpawnEvent:FireClient(player, added, removed, false)
		end
	end
end
