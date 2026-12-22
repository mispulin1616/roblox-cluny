--!strict
-- Bossove: v kazde oblasti plave jeden. Vynori se, kdyz hrac chyti zviratko, ktere hlida, a vzdycky se mu da ujet.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local MapData = require(ReplicatedStorage.Shared.MapData)

type Boss = { zone: number, root: Part, at: Vector3, yaw: number, mode: string, since: number, goal: Vector3, target: Player?, slow: number, bored: number }
local Bosses = {}
Bosses.sailing = nil :: ((Player) -> boolean)?
Bosses.caught = nil :: ((Player, number) -> ())?
Bosses.shield = nil :: ((Player, number) -> number?)? -- kolik sekund bude boss po odrazeni pomaly, nil = stit neni
Bosses.escaped = nil :: ((Player, number, boolean) -> ())? -- true = opravdu ujel, false = vystoupil z clunu nebo odesel
local list: { Boss } = {}
local B = Config.BOSS
local safe: { [Player]: number } = {}
local random = Random.new()

local function position(player: Player): Vector3?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return if root then Vector3.new(root.Position.X, 0, root.Position.Z) else nil
end

local function set(boss: Boss, mode: string, target: Player?)
	boss.mode, boss.since, boss.target = mode, os.clock(), target
	boss.root:SetAttribute("Mode", mode)
	boss.root:SetAttribute("Target", if target then target.UserId else 0)
end

local function stop(boss: Boss)
	boss.goal = MapData.randomPoint(boss.zone, random)
	boss.slow = 0
	boss.root:SetAttribute("Slow", false)
	set(boss, "swim", nil)
end

local function giveUp(boss: Boss, away: boolean)
	local player = boss.target
	stop(boss)
	if player and Bosses.escaped then Bosses.escaped(player, boss.zone, away) end
end

-- Hrac chytil hlidane zviratko: boss se vynori kousek od nej. Vrati false, kdyz zrovna nikoho honit nebude.
function Bosses.wake(player: Player, zone: number): boolean
	local boss, at = list[zone], position(player)
	if not boss or not at or boss.mode ~= "swim" or os.clock() < (safe[player] or 0) then return false end
	local z = Config.ZONES[zone]
	local best, gap = nil, math.huge
	for i = 1, 12 do
		local a = random:NextNumber(0, math.pi * 2)
		local x, y = MapData.pushOut(at.X + math.cos(a) * B.start, at.Z + math.sin(a) * B.start)
		local point = Vector3.new(x, 0, y)
		local off = math.abs((point - at).Magnitude - B.start)
		if point.Magnitude > z.inner + 10 and point.Magnitude < z.outer - 10 and off < gap then best, gap = point, off end
	end
	if not best or gap > 30 then return false end
	safe[player] = os.clock() + B.rest
	boss.at = best
	set(boss, "warn", player)
	return true
end

local function move(boss: Boss, to: Vector3, speed: number, dt: number)
	local way = Vector3.new(to.X - boss.at.X, 0, to.Z - boss.at.Z)
	if way.Magnitude < 1 then return end
	local z = Config.ZONES[boss.zone]
	local next = boss.at + way.Unit * math.min(speed * dt, way.Magnitude)
	local x, y = MapData.pushOut(next.X, next.Z)
	local flat = Vector3.new(x, 0, y)
	local radius = math.clamp(flat.Magnitude, z.inner + 10, z.outer - 10) -- ze sve oblasti nikdy neodejde
	boss.at = flat.Unit * radius
	boss.yaw = math.atan2(-way.X, -way.Z)
	boss.root.CFrame = CFrame.new(boss.at.X, Config.WATER_Y, boss.at.Z) * CFrame.Angles(0, boss.yaw, 0)
end

local function think(boss: Boss, dt: number)
	local now = os.clock()
	local z = Config.ZONES[boss.zone]
	if boss.mode == "swim" then
		-- skaly ho muzou zastavit, proto si po case vybere jiny cil
		if (boss.goal - boss.at).Magnitude < 20 or now > boss.bored then boss.goal, boss.bored = MapData.randomPoint(boss.zone, random), now + 20 end
		move(boss, boss.goal, B.swim, dt)
		return
	end
	local player = boss.target
	local at = player and player.Parent and position(player)
	if not player or not at or not (Bosses.sailing and Bosses.sailing(player)) then
		giveUp(boss, false)
		return
	end
	if boss.mode == "warn" then
		boss.yaw = math.atan2(boss.at.X - at.X, boss.at.Z - at.Z)
		boss.root.CFrame = CFrame.new(boss.at.X, Config.WATER_Y, boss.at.Z) * CFrame.Angles(0, boss.yaw, 0)
		if now - boss.since > B.warn then set(boss, "chase", player) end
	elseif at.Magnitude < z.inner - 5 or at.Magnitude > z.outer + 5 or now - boss.since > B.chase then
		giveUp(boss, true)
	elseif (at - boss.at).Magnitude < B.reach then
		local slow = Bosses.shield and Bosses.shield(player, boss.zone)
		if slow then
			local away = boss.at - at
			move(boss, boss.at + (if away.Magnitude > 1 then away.Unit else Vector3.xAxis) * 45, 45 / dt, dt)
			boss.slow = now + slow
			return
		end
		stop(boss)
		if Bosses.caught then Bosses.caught(player, boss.zone) end
	else
		local fast = (now - boss.since) % B.charge_every > B.charge_every - B.charge_time
		local slow = now < boss.slow
		boss.root:SetAttribute("Fast", fast and not slow)
		boss.root:SetAttribute("Slow", slow)
		move(boss, at, z.chase * (if slow then 0.35 elseif fast then 1 + B.charge else 1), dt)
	end
end

function Bosses.start()
	local folder = Instance.new("Folder")
	folder.Name = "Bosses"
	for zone in Config.ZONES do
		-- Persistent: klient o bossovi vi, i kdyz je daleko a zbytek more se jeste nenacetl
		local model = Instance.new("Model")
		model.Name, model.ModelStreamingMode = "Boss" .. zone, Enum.ModelStreamingMode.Persistent
		local root = Instance.new("Part")
		root.Name, root.Size, root.Transparency, root.Anchored = "Root", Vector3.new(4, 4, 4), 1, true
		root.CanCollide, root.CanTouch, root.CanQuery = false, false, false
		root:SetAttribute("Zone", zone)
		root.Parent = model
		model.PrimaryPart = root
		local at = MapData.randomPoint(zone, random)
		local boss: Boss = { zone = zone, root = root, at = at, yaw = 0, mode = "swim", since = 0, goal = MapData.randomPoint(zone, random), target = nil, slow = 0, bored = 0 }
		root.CFrame = CFrame.new(at.X, Config.WATER_Y, at.Z)
		set(boss, "swim", nil)
		model.Parent = folder
		table.insert(list, boss)
	end
	folder.Parent = workspace
	Players.PlayerRemoving:Connect(function(player) safe[player] = nil end)
	local last = os.clock()
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now - last < 1 / 15 then return end
		local dt = math.min(now - last, 0.2)
		last = now
		for _, boss in list do think(boss, dt) end
	end)
end

return Bosses
