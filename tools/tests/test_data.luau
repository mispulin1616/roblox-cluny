-- Zkusi ukladani na napodobenine DataStore: zamek, odchod, ztraceny zamek, vypadek.
local src = game.ServerScriptService.Server.Data.Source
local store, fail = {}, 0
local fake = { UpdateAsync = function(_, key, fn)
	if fail > 0 then fail -= 1 error("vypadek") end
	local HS = game:GetService("HttpService")
	local old = store[key] and HS:JSONDecode(store[key])
	local new = fn(old)
	if new ~= nil then store[key] = HS:JSONEncode(new) end
	return new
end }
_G.ClunyFakeStore = fake
src = src:gsub('DataStoreService:GetDataStore%("Cluny_v1"%)', "_G.ClunyFakeStore"):gsub("game%.GameId ~= 0", "true"):gsub("RunService:IsStudio%(%)", "false"):gsub("task%.wait%(8%)", "task.wait(0.05)")
	:gsub("local LOCK_SECONDS = 300", "local LOCK_SECONDS = 2")
local m = Instance.new("ModuleScript") m.Source = src m.Parent = game.ServerStorage
local ok, err = pcall(function()
	local D = require(m)
	local function fakePlayer() return { UserId = 5, Parent = true, SetAttribute = function() end } end
	local a = fakePlayer()
	local p, loaded = D.load(a) assert(loaded and p.coins == 0, "novy hrac")
	p.coins = 77 p.fit[1].motor = 3 assert(D.save(a, false), "prubezne ulozeni")
	fail = 1 p.coins = 88 D.release(a) assert(D.pending() == 0 and D.get(a) == nil, "odchod")
	local b = fakePlayer() local q, l2 = D.load(b) assert(l2 and q.coins == 88 and q.fit[1].motor == 3, "navrat")
	-- jiny server drzi zamek: c musi pockat na vyprseni a dostat stary postup, ne nulu
	local c = fakePlayer() local t = os.clock() local r, l3 = D.load(c)
	assert(l3 and r.coins == 88 and os.clock() - t > 0.8, "zamek")
	q.coins = 1 assert(not D.save(b, false) and D.isLost(b), "ztraceny zamek nesmi prepsat")
	r.coins = 99 D.release(c)
	q.coins = 2 D.release(b)
	local d = fakePlayer() local z = D.load(d) assert(z.coins == 99, "stary server neprepsal")
end)
m:Destroy() _G.ClunyFakeStore = nil
return ok and "DATA OK" or "DATA CHYBA " .. tostring(err)
