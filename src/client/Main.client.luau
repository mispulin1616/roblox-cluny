--!strict
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Mood = require(Shared:WaitForChild("Mood"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local Creatures = require(script.Parent:WaitForChild("Creatures"))
local Drive = require(script.Parent:WaitForChild("Drive"))
local Looks = require(script.Parent:WaitForChild("Looks"))
local Pets = require(script.Parent:WaitForChild("Pets"))
local Bosses = require(script.Parent:WaitForChild("Bosses"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))
local Water = require(script.Parent:WaitForChild("Water"))
local Air = require(script.Parent:WaitForChild("Air"))
local Lagoon = require(script.Parent:WaitForChild("Lagoon"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateEvent, SpawnEvent, NoticeEvent = remotes:WaitForChild("State"), remotes:WaitForChild("Spawns"), remotes:WaitForChild("Notice")
local Action = remotes:WaitForChild("Action")
local inputs = ReplicatedStorage:WaitForChild("Inputs"):WaitForChild("Play")
local player = Players.LocalPlayer
local state: any = nil
local busy: { [string]: boolean } = {}

local function call(name: string, argument: any)
	if busy[name] then return end
	busy[name] = true
	local sent, ok, message = pcall(function()
		return Action:InvokeServer(name, argument)
	end)
	busy[name] = nil
	if not sent then
		Hud.toast("Connection problem. Please try again.", nil)
		return
	end
	if name == "catch" then
		if ok then
			local at = Creatures.where(argument)
			if at then Water.splash(at.X, at.Z, 1) end
			Creatures.remove(argument)
			local zone, rarity = Economy.parse(message)
			if zone and rarity then
				local info = Config.RARITIES[rarity]
				Sounds.play("catch")
				if rarity >= 3 then Sounds.play("chime", 0.9 + rarity * 0.05) end
				local same = 0
				for _, id in if state then state.basket else {} do
					if id == message then same += 1 end
				end
				local fresh = if state and not state.book[message] and same <= 1 then "NEW! " else ""
				Hud.toast(`{fresh}{(Config.NAMES :: any)[zone][rarity]}\n{string.rep("★", rarity)} {info.name}`, info.color)
			end
			return
		end
	elseif ok and name == "hatch" then
		task.spawn(Hud.hatch, message)
		return
	elseif ok and (name == "buyBoat" or name == "rebirth") then
		Hud.close()
		Sounds.play("great")
	elseif ok and name == "chest" then
		Lagoon.opened(argument)
		Sounds.play("pay")
	elseif ok and (name == "fit" or name == "upgrade") then
		Sounds.play("pay", 1.15)
	end
	if name == "hatch" then Hud.hatchFailed() end
	if message then
		Hud.toast(message, if ok then Color3.fromRGB(120, 255, 150) else Color3.fromRGB(255, 200, 120))
	end
end
Hud.call = function(name, argument) task.spawn(call, name, argument) end

Drive.blocked = function(limit)
	for _, z in Config.ZONES do
		if z.inner >= limit then
			Hud.toast(`Next: {z.name}\nYou need: {if state.boat < z.boat then Config.BOATS[z.boat].name else "a rebirth"}`, z.color)
			return
		end
	end
	Hud.toast("This is the end of the ocean!", nil)
end

StateEvent.OnClientEvent:Connect(function(s)
	state = s
	Hud.setState(s)
	Drive.setState(s)
	Creatures.setNet(s.up.net)
	Creatures.setTools(s.up.radar, s.up.magnet, s.boat, s.rebirths)
end)
SpawnEvent.OnClientEvent:Connect(Creatures.update)
NoticeEvent.OnClientEvent:Connect(function(kind, data)
	if kind == "deposit" then
		Sounds.play("pay")
		local extra = if #data.news > 0 then `\nNew kinds: {#data.news} (triple pearls)` else ""
		Hud.toast(`+{Economy.short(data.pearls)} pearls for {data.count} {if data.count == 1 then "creature" else "creatures"}{extra}`, Color3.fromRGB(255, 220, 90))
	elseif kind == "coins" then
		if state then
			state.coins = data
			Hud.setCoins(data)
		end
	elseif kind == "caught" then
		local zone, rarity = Economy.parse(data.id or "")
		local name = if zone and rarity then (Config.NAMES :: any)[zone][rarity] else "creature"
		task.delay(if data.kept > 0 then 3 else 0, function()
			Hud.toast(`{Config.ZONES[data.boss].boss} took back the {name}!\n{if data.kept > 0 then "Your other creatures are safe at the dock." else "Everything else is safe."}`, Color3.fromRGB(255, 170, 130))
		end)
	elseif kind == "escaped" then
		Hud.toast(`You got away from {Config.ZONES[data.boss].boss}!\nBrave bonus: +{Economy.short(data.extra)} pearls`, Color3.fromRGB(120, 255, 190))
	elseif kind == "twin" then
		local at, zone, rarity = Creatures.where(data.key), Economy.parse(data.id)
		if at then Water.splash(at.X, at.Z, 1) end
		Creatures.remove(data.key)
		if zone and rarity then
			task.delay(1.1, function()
				Sounds.play("catch", 1.15)
				Hud.toast(`Twin Net! {(Config.NAMES :: any)[zone][rarity]}\n{string.rep("★", rarity)} {Config.RARITIES[rarity].name}`, Config.RARITIES[rarity].color)
			end)
		end
	elseif kind == "shield" then
		Sounds.play("chime")
		Hud.toast(`{Config.ZONES[data.boss].boss} bounced off your shield!\nRecharge it at the dock.`, Color3.fromRGB(150, 225, 255))
		local seat = Drive.seat()
		if seat then
			local bubble = Looks.part(workspace, Vector3.one * 12, seat.CFrame, Color3.fromRGB(150, 225, 255), Enum.PartType.Ball, Enum.Material.ForceField)
			local grow = game:GetService("TweenService"):Create(bubble, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.one * 80, Transparency = 1 })
			grow:Play()
			task.delay(1, function() bubble:Destroy() end)
		end
	elseif kind == "nosave" then
		Hud.toast("Your progress is not being saved. Try rejoining the game.", Color3.fromRGB(255, 180, 120))
	end
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt)
	local key = prompt:GetAttribute("CreatureKey")
	local page = prompt:GetAttribute("Panel")
	local treasure = prompt:GetAttribute("Chest")
	if key then
		call("catch", key)
	elseif treasure then
		call("chest", treasure)
	elseif page then
		Hud.open(page)
	end
end)

inputs.Boat.Pressed:Connect(function() if not Hud.isOpen() then call("boat", nil) end end)
inputs.Home.Pressed:Connect(function() if not Hud.isOpen() then call("home", nil) end end)
inputs.Book.Pressed:Connect(function()
	if Hud.isOpen() then return end -- D-pad v okne slouzi k listovani
	Hud.open("book")
end)
inputs.Pets.Pressed:Connect(function() if not Hud.isOpen() then Hud.open("pets") end end)
inputs.Close.Pressed:Connect(function() if Hud.isOpen() then Hud.close() end end)

inputs.Turbo.Pressed:Connect(function() if not Hud.isOpen() then Drive.boost() end end)
Hud.boost = Drive.boost
local boosting = false
Creatures.sailing = function() return Drive.seat() ~= nil end
Creatures.pull = function(key)
	if state and #state.basket < Economy.capacity(state.boat, state.up.basket) then call("catch", key) end
end
RunService.Heartbeat:Connect(function()
	local left, wait = Drive.turbo()
	if left > 0 and not boosting then Sounds.play("turbo") end
	boosting = left > 0
	Hud.setTurbo(state ~= nil and state.up.turbo > 0 and Drive.seat() ~= nil, left > 0, wait)
end)

Hud.start()
Sounds.start()
Creatures.start()
Air.start()
Pets.start()
task.spawn(Bosses.start)
task.spawn(Water.start)
task.spawn(Lagoon.start)
-- vajicka v automatu na ostrove se porad pomalu michaji
RunService.Heartbeat:Connect(function(dt)
	local island = workspace:FindFirstChild("Island")
	local stand = island and island:FindFirstChild("Stand_eggs")
	local drum = stand and stand:FindFirstChild("Drum") :: Model?
	local character = player.Character
	if drum and character and (character:GetPivot().Position - drum:GetPivot().Position).Magnitude < 90 then
		drum:PivotTo(drum:GetPivot() * CFrame.Angles(0, dt * 0.7, 0))
	end
end)
Drive.start(inputs.Stick)

-- Zluta stuzka ukazuje cestu: k prvnimu zviratku, k molu s plnym kosikem, k automatu a k prvnimu novemu clunu.
local target = Instance.new("Attachment")
target.Position = Config.DOCK + Vector3.new(0, 4, 0)
target.Parent = workspace.Terrain
local guide = Instance.new("Beam")
guide.Attachment1, guide.Width0, guide.Width1, guide.FaceCamera = target, 0.4, 1.8, true
guide.Color, guide.LightEmission = ColorSequence.new(Color3.fromRGB(255, 215, 70)), 0.7
guide.Transparency, guide.Enabled = NumberSequence.new(0.35), false
guide.Parent = workspace.Terrain

local function goal(): (string, string?)
	if not state then
		return if player:GetAttribute("Waiting") then "Loading your progress, please wait..." else "Loading..."
	end
	if #state.basket >= Economy.capacity(state.boat, state.up.basket) then
		return "Basket full! Follow the yellow ribbon to the dock.", "basket"
	elseif state.caught == 0 then
		return if Drive.seat() then "Sail to a creature and hold Catch." else "Press Boat to set sail!", "boat"
	elseif next(state.book) == nil then
		return "Great! Catch more or take them to the dock.", "basket"
	end
	if next(state.pets) == nil then
		local price = Config.EGGS[1].price
		if state.pearls >= price then return "Spin the Egg Machine on the island!", "eggs" end
		return `Collect pearls for an egg: {state.pearls} / {price}`, "pearl"
	elseif next(state.placed) == nil then
		return "Put a pet in your pen to make coins!", "paw"
	end
	local nextBoat = if state.owned < Economy.bestBoat(state.rebirths) then Config.BOATS[state.owned + 1] else nil
	local name = if nextBoat then nextBoat.name else "Rebirth"
	local price = if nextBoat then Economy.boatPrice(state.owned + 1, state.rebirths) else Economy.rebirthPrice(state.rebirths)
	if state.coins >= price then return `You can get: {name}! Visit the stand on the island.`, if nextBoat then "boat" else "rebirth" end
	return `Next goal: {name}\n{Economy.short(state.coins)} / {Economy.short(price)} coins`, "coin"
end

local lastZone = 0
local function stand(name: string): Vector3?
	local island = workspace:FindFirstChild("Island")
	local item = island and island:FindFirstChild("Stand_" .. name) :: Model?
	return item and item:GetPivot().Position + Vector3.new(0, 3, 0)
end
local function lead(from: Vector3): Vector3?
	if #state.basket >= Economy.capacity(state.boat, state.up.basket) then return Config.DOCK + Vector3.new(0, 4, 0) end
	if Drive.seat() then
		if state.caught > 0 then return nil end
		local first = Creatures.nearest(from)
		return first and first + Vector3.new(0, 3, 0)
	end
	if lastZone ~= 0 then return nil end
	if #state.basket > 0 and next(state.book) == nil then return Config.DOCK + Vector3.new(0, 4, 0) end
	if next(state.pets) == nil and state.pearls >= Config.EGGS[1].price then return stand("eggs") end
	if state.owned == 1 and state.coins >= Economy.boatPrice(2, state.rebirths) then return stand("boats") end
	return nil
end
task.spawn(function()
	while not player:GetAttribute("Loaded") do
		Hud.setGoal(goal())
		task.wait(0.2)
	end
	StateEvent:FireServer()
	while true do
		task.wait(0.25)
		Hud.setGoal(goal())
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root and state then
			local from = root:FindFirstChild("RootAttachment") or root:FindFirstChild("RootRigAttachment")
			guide.Attachment0 = from :: Attachment?
			local way = lead(root.Position)
			if way then target.WorldPosition = way end
			guide.Enabled = from ~= nil and way ~= nil and (way - root.Position).Magnitude > 12
			local radius = Vector2.new(root.Position.X, root.Position.Z).Magnitude
			local zone = if radius < Config.SHOP_RANGE then 0 else Economy.zoneAt(radius) or lastZone
			if zone ~= lastZone then
				lastZone = zone
				if zone > 0 then Hud.toast(Config.ZONES[zone].name, Config.ZONES[zone].color) end
				Mood.apply(zone, 3)
				Air.set(zone)
			end
			local rising = Lagoon.tide(zone)
			if rising then
				Hud.toast(`GOLDEN TIDE!\nDouble pearls in {Config.ZONES[Config.TIDE.zone].name}`, Color3.fromRGB(255, 214, 90))
				Sounds.play("chime")
			end
		end
	end
end)
