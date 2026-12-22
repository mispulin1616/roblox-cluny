--!strict
-- Ukladani postupu. Kdyz se nacteni nepovede, hrac hraje, ale stary postup se nikdy neprepise.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

export type Profile = {
	coins: number, pearls: number, pets: { [string]: number }, placed: { [string]: number }, boat: number, owned: number, fit: { { [string]: number } }, up: { [string]: number }, basket: { string },
	book: { [string]: number }, rebirths: number, caught: number, extra: number,
}
local Data = {}
local LOCK_SECONDS = 300
local profiles: { [Player]: Profile } = {}
local canSave: { [Player]: boolean } = {}
local store: DataStore? = nil
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore("Cluny_v1")
	end)
	if ok then store = result end
end

local function fresh(): Profile
	return { coins = 0, pearls = 0, pets = {}, placed = {}, boat = 1, owned = 1, fit = { {} }, up = { luck = 0, pen = 0 }, basket = {}, book = {}, rebirths = 0, caught = 0, extra = 0 }
end

local function fill(saved: any): Profile
	local p = fresh()
	if type(saved) ~= "table" then return p end
	for key, default in p :: any do
		if type(saved[key]) == type(default) then
			(p :: any)[key] = saved[key]
		end
	end
	for _, key in { "luck", "pen" } do
		p.up[key] = p.up[key] or 0
	end
	p.owned = math.clamp(p.owned, Config.VOYAGES[math.clamp(p.rebirths + 1, 1, #Config.VOYAGES)].boat, #Config.BOATS)
	p.boat = math.clamp(p.boat, 1, p.owned)
	for i = 1, p.owned do p.fit[i] = p.fit[i] or {} end -- fit[i] = vylepseni i-teho clunu
	return p
end

-- Zamek patri jednomu pripojeni hrace, ne celemu serveru.
local tokens: { [Player]: string } = {}
local closing: { [Player]: boolean } = {}
local releasing: { [number]: number } = {}
local lost: { [Player]: boolean } = {}
local pending = 0

function Data.load(player: Player): (Profile?, boolean)
	local token = HttpService:GenerateGUID(false)
	tokens[player] = token
	local profile, loaded, failures = nil :: Profile?, false, 0
	local limit = os.clock() + LOCK_SECONDS + 30
	-- rychly navrat na stejny server: pockej, az se dokonci minule ulozeni
	while (releasing[player.UserId] or 0) > 0 and os.clock() < limit do task.wait(0.2) end
	while store and game.GameId ~= 0 and os.clock() < limit and player.Parent do
		local locked, saved = false, nil :: any
		local ok, err = pcall(function()
			(store :: DataStore):UpdateAsync("User_" .. player.UserId, function(old: any)
				locked = false
				local value = if type(old) == "table" then old else {}
				local lock = value.lock
				if type(lock) == "table" and lock.id ~= token and os.time() - lock.time < LOCK_SECONDS then
					locked = true
					return nil
				end
				value.lock = { id = token, time = os.time() }
				saved = value.profile
				return value, { player.UserId }
			end)
		end)
		if ok and not locked then
			profile, loaded = fill(saved), true
			break
		end
		if ok then
			-- postup jeste drzi jiny server; radsi pockame, nez aby hrac zacal od nuly
			player:SetAttribute("Waiting", true)
			task.wait(8)
		else
			warn("[Data] nacteni selhalo:", err)
			failures += 1
			if failures >= 5 or RunService:IsStudio() then break end
			task.wait(2 * failures)
		end
	end
	if player.Parent == nil and not loaded then
		tokens[player] = nil
		return nil, false
	end
	local result = profile or fresh()
	profiles[player], canSave[player] = result, loaded
	return result, loaded
end

function Data.get(player: Player): Profile?
	return profiles[player]
end

function Data.isLost(player: Player): boolean
	return lost[player] == true
end

function Data.pending(): number
	return pending
end

local function write(player: Player, leaving: boolean): boolean
	local profile, token = profiles[player], tokens[player]
	if not profile or not token or not canSave[player] or not store then return false end
	if leaving then closing[player] = true end
	for attempt = 1, 3 do
		if closing[player] and not leaving then return false end
		local gone = false
		local ok, err = pcall(function()
			(store :: DataStore):UpdateAsync("User_" .. player.UserId, function(old: any)
				gone = type(old) ~= "table" or type(old.lock) ~= "table" or old.lock.id ~= token
				if gone or (closing[player] and not leaving) then return nil end
				return {
					profile = profile,
					lock = if leaving then nil else { id = token, time = os.time() },
				}, { player.UserId }
			end)
		end)
		if ok and gone then
			canSave[player], lost[player] = false, true
			return false
		end
		if ok then return true end
		warn("[Data] ulozeni selhalo:", err)
		task.wait(attempt)
	end
	return false
end

function Data.save(player: Player, leaving: boolean): boolean
	pending += 1
	local ok, result = pcall(write, player, leaving)
	pending -= 1
	return ok and result
end

function Data.release(player: Player)
	local id = player.UserId
	releasing[id] = (releasing[id] or 0) + 1
	Data.save(player, true)
	releasing[id] -= 1
	if releasing[id] == 0 then releasing[id] = nil end
	profiles[player], canSave[player], tokens[player], closing[player], lost[player] = nil, nil, nil, nil, nil
end

return Data
