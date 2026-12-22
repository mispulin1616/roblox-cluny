--!strict
-- Kazdy hrac ma sva zviratka, takze mu je nikdo nesebere. Vse losuje server.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Economy = require(Shared.Economy)
local MapData = require(Shared.MapData)

export type Creature = { key: number, id: string, position: Vector3, born: number }
type Slot = { cove: Vector3?, zone: number, creature: Creature?, readyAt: number }
type Set = { slots: { Slot }, byKey: { [number]: Slot }, nextKey: number }

local Spawns = {}
local random = Random.new()
local sets: { [Player]: Set } = {}

local function make(set: Set, slot: Slot, luck: number, now: number): Creature
	local key = set.nextKey
	set.nextKey += 1
	local rarity = Economy.roll(luck, random)
	if slot.cove then for _ = 2, Config.COVE_ROLLS do rarity = math.max(rarity, Economy.roll(luck, random)) end end
	local creature = {
		key = key,
		id = Economy.id(slot.zone, rarity),
		position = if slot.cove then slot.cove + Vector3.new(random:NextNumber(-5, 5), Config.WATER_Y + 1.5, random:NextNumber(-5, 5)) else MapData.randomPoint(slot.zone, random),
		born = now + random:NextNumber(-40, 40),
	}
	slot.creature = creature
	set.byKey[key] = slot
	return creature
end

function Spawns.start(player: Player, luck: number): { Creature }
	local set: Set = { slots = {}, byKey = {}, nextKey = 1 }
	sets[player] = set
	local list = {}
	for zone, z in Config.ZONES do
		for i = 1, z.slots do
			local slot: Slot = { zone = zone, readyAt = 0, cove = if zone == 1 then MapData.coves[i] else nil }
			table.insert(set.slots, slot)
			table.insert(list, make(set, slot, luck, os.clock()))
		end
	end
	return list
end

function Spawns.stop(player: Player)
	sets[player] = nil
end

function Spawns.all(player: Player): { Creature }
	local list = {}
	local set = sets[player]
	if set then
		for _, slot in set.slots do
			if slot.creature then table.insert(list, slot.creature) end
		end
	end
	return list
end

function Spawns.find(player: Player, key: number): Creature?
	local set = sets[player]
	local slot = set and set.byKey[key]
	return slot and slot.creature
end

function Spawns.take(player: Player, key: number)
	local set = sets[player]
	local slot = set and set.byKey[key]
	if not set or not slot or not slot.creature then return end
	local _, rarity = Economy.parse(slot.creature.id)
	slot.readyAt = os.clock() + Config.RARITIES[rarity :: number].respawn
	slot.creature = nil
	set.byKey[key] = nil
end

-- Doplni chycena mista a vymeni stara zviratka daleko od hrace.
function Spawns.step(player: Player, luck: number, where: Vector3?): ({ Creature }, { number })
	local added, removed = {}, {}
	local set = sets[player]
	if not set then return added, removed end
	local now = os.clock()
	for _, slot in set.slots do
		local c = slot.creature
		if c and now - c.born > Config.ROTATE_SECONDS then
			-- vzacne nesmi zmizet, dokud je videt jeho sloup svetla
			local _, rarity = Economy.parse(c.id)
			local far = if (rarity or 1) >= 4 then Config.BEAM_DISTANCE + 50 else Config.ROTATE_DISTANCE
			if where and (where - c.position).Magnitude > far then
				set.byKey[c.key] = nil
				table.insert(removed, c.key)
				table.insert(added, make(set, slot, luck, now))
			end
		elseif not c and now >= slot.readyAt then
			table.insert(added, make(set, slot, luck, now))
		end
	end
	return added, removed
end

return Spawns
