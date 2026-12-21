--!strict
-- Bossove: v kazde oblasti plave jeden. Honi jen hrace na clunu, ktery veze zviratka, a vzdycky se mu da ujet.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local MapData = require(ReplicatedStorage.Shared.MapData)

type Prey = { boat: number, motor: number, carrying: number }
type Boss = { zone: number, root: Part, at: Vector3, yaw: number, mode: string, since: number, goal: Vector3, target: Player? }
local Bosses = {}
Bosses.prey = nil :: ((Player) -> Prey?)? -- vrati nil, kdyz hrac neni na clunu
Bosses.caught = nil :: ((Player, number) -> ())?
Bosses.escaped = nil :: ((Player, number) -> ())?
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

local function giveUp(boss: Boss)
	local player = boss.target
	if player then
		safe[player] = os.clock() + B.safe
		if player.Parent and boss.mode == "chase" and Bosses.escaped then Bosses.escaped(player, boss.zone) end
	end
	boss.goal = MapData.randomPoint(boss.zone, random)
	set(boss, "rest", nil)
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
		if (boss.goal - boss.at).Magnitude < 20 then boss.goal = MapData.randomPoint(boss.zone, random) end
		move(boss, boss.goal, B.swim, dt)
		local best, nearest = nil, B.sight
		for _, player in Players:GetPlayers() do
			local at = position(player)
			if not at or now < (safe[player] or 0) or at.Magnitude < z.inner or at.Magnitude > z.outer then continue end
			local distance = (at - boss.at * Vector3.new(1, 0, 1)).Magnitude
			local prey = distance < nearest and Bosses.prey and Bosses.prey(player)
			if prey and prey.carrying > 0 then best, nearest = player, distance end
		end
		if best then set(boss, "warn", best) end
	elseif boss.mode == "rest" then
		move(boss, boss.goal, B.swim, dt)
		if now - boss.since > B.rest then set(boss, "swim", nil) end
	else
		local player = boss.target
		local at = player and player.Parent and position(player)
		local prey = at and player and Bosses.prey and Bosses.prey(player)
		if not player or not at or not prey or prey.carrying == 0 or at.Magnitude < z.inner - 5 or at.Magnitude > z.outer + 5 then
			giveUp(boss)
			return
		end
		local distance = (at - boss.at * Vector3.new(1, 0, 1)).Magnitude
		if boss.mode == "warn" then
			boss.yaw = math.atan2(boss.at.X - at.X, boss.at.Z - at.Z)
			boss.root.CFrame = CFrame.new(boss.at.X, Config.WATER_Y, boss.at.Z) * CFrame.Angles(0, boss.yaw, 0)
			if now - boss.since > B.warn then set(boss, "chase", player) end
		elseif distance < B.reach then
			safe[player] = now + B.safe
			boss.goal = MapData.randomPoint(boss.zone, random)
			set(boss, "rest", nil)
			if Bosses.caught then Bosses.caught(player, boss.zone) end
		elseif distance > B.lose or now - boss.since > B.chase then
			giveUp(boss)
		else
			move(boss, at, Economy.speed(prey.boat, prey.motor) * B.speed, dt)
		end
	end
end

function Bosses.start()
	local folder = Instance.new("Folder")
	folder.Name = "Bosses"
	local list: { Boss } = {}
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
		local boss: Boss = { zone = zone, root = root, at = at, yaw = 0, mode = "swim", since = 0, goal = MapData.randomPoint(zone, random), target = nil }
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
