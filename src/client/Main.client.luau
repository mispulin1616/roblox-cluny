--!strict
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local Creatures = require(script.Parent:WaitForChild("Creatures"))
local Drive = require(script.Parent:WaitForChild("Drive"))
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
		Hud.toast("Spojení zlobí, zkus to znovu.", nil)
		return
	end
	if name == "catch" then
		if ok then
			Creatures.remove(argument)
			local zone, rarity = Economy.parse(message)
			if zone and rarity then
				local info = Config.RARITIES[rarity]
				local same = 0
				for _, id in if state then state.basket else {} do
					if id == message then same += 1 end
				end
				local fresh = if state and not state.book[message] and same <= 1 then "NOVÝ DRUH! " else ""
				Hud.toast(`{fresh}{(Config.NAMES :: any)[zone][rarity]}\n{string.rep("★", rarity)} {info.name}`, info.color)
			end
			return
		end
	elseif ok and (name == "buyBoat" or name == "rebirth") then
		Hud.close()
	end
	if message then
		Hud.toast(message, if ok then Color3.fromRGB(120, 255, 150) else Color3.fromRGB(255, 200, 120))
	end
end
Hud.call = function(name, argument) task.spawn(call, name, argument) end

Drive.blocked = function(limit)
	for _, z in Config.ZONES do
		if z.inner >= limit then
			Hud.toast(`Dál: {z.name}.\nPotřebuješ: {Config.BOATS[z.boat].name}`, z.color)
			return
		end
	end
	Hud.toast("Tady oceán končí!", nil)
end

StateEvent.OnClientEvent:Connect(function(s)
	state = s
	Hud.setState(s)
	Drive.setState(s)
	Creatures.setNet(s.up.net)
end)
SpawnEvent.OnClientEvent:Connect(Creatures.update)
NoticeEvent.OnClientEvent:Connect(function(kind, data)
	if kind == "deposit" then
		local extra = if #data.news > 0 then `\nNové druhy: {#data.news} (trojnásobná cena)` else ""
		Hud.toast(`+{Economy.short(data.coins)} mincí za {data.count} {if data.count == 1 then "zvířátko" elseif data.count < 5 then "zvířátka" else "zvířátek"}{extra}`, Color3.fromRGB(255, 220, 90))
	elseif kind == "nosave" then
		Hud.toast("Teď se postup neukládá. Zkus hru zapnout znovu.", Color3.fromRGB(255, 180, 120))
	end
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt)
	local key = prompt:GetAttribute("CreatureKey")
	local page = prompt:GetAttribute("Panel")
	if key then
		call("catch", key)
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
inputs.Close.Pressed:Connect(function() if Hud.isOpen() then Hud.close() end end)

Hud.start()
Creatures.start()
Drive.start(inputs.Stick)

-- Zluta stuzka ukazuje cestu k molu, kdyz je kosik plny.
local target = Instance.new("Attachment")
target.Position = Config.DOCK + Vector3.new(0, 4, 0)
target.Parent = workspace.Terrain
local guide = Instance.new("Beam")
guide.Attachment1, guide.Width0, guide.Width1, guide.FaceCamera = target, 1.2, 3, true
guide.Color, guide.LightEmission = ColorSequence.new(Color3.fromRGB(255, 215, 70)), 0.7
guide.Transparency, guide.Enabled = NumberSequence.new(0.25), false
guide.Parent = workspace.Terrain

local function goal(): string
	if not state then
		return if player:GetAttribute("Waiting") then "Načítám tvůj postup, chvilku počkej..." else "Načítám..."
	end
	if #state.basket >= Economy.capacity(state.boat, state.up.basket) then
		return "🧺 Košík je plný! Pluj po žluté stužce k molu."
	elseif state.caught == 0 then
		return if Drive.seat() then "Připluj ke zvířátku a podrž Chytit." else "Nasedni do člunu tlačítkem 🚤."
	elseif state.coins == 0 and state.rebirths == 0 and next(state.book) == nil then
		return "Super! Chytej dál, nebo je odvez k molu."
	end
	local nextBoat = Config.BOATS[state.boat + 1]
	local name = if nextBoat then nextBoat.name else "Rebirth"
	local price = if nextBoat then nextBoat.price else Economy.rebirthPrice(state.rebirths)
	if state.coins >= price then return `Máš dost mincí! Další: {name}. Běž ke stánku na ostrově.` end
	return `Další cíl: {name}   💰 {Economy.short(state.coins)} / {Economy.short(price)}`
end

local HOURS = { 14, 16.6, 18, 21.5 }
local lastZone: number? = nil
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
			guide.Enabled = from ~= nil and #state.basket >= Economy.capacity(state.boat, state.up.basket)
			local radius = Vector2.new(root.Position.X, root.Position.Z).Magnitude
			local zone = Economy.zoneAt(radius)
			if zone and zone ~= lastZone then
				lastZone = zone
				Hud.toast(Config.ZONES[zone].name, Config.ZONES[zone].color)
				TweenService:Create(Lighting, TweenInfo.new(3), { ClockTime = HOURS[zone] }):Play()
			end
		end
	end
end)
