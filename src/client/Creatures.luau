--!strict
-- Kresli jen zviratka blizko hrace, proto hra bezi i na slabsim telefonu.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Economy = require(Shared.Economy)
local MapData = require(Shared.MapData)
local Waves = require(Shared.Waves)

type Item = { key: number, id: string, position: Vector3, zone: number, rarity: number, model: Model?, beam: Part?, base: CFrame }
local Looks = require(script.Parent:WaitForChild("Looks"))
local Creatures = {}
local items: { [number]: Item } = {}
local netLevel = 0
local radar, magnet, boat, rebirths = 0, 0, 1, 0 -- dosah radaru a magnetu clunu, na kterem hrac jede
Creatures.pull = nil :: ((number) -> ())?
Creatures.sailing = nil :: (() -> boolean)?
local folder = Instance.new("Folder")
folder.Name = "MyCreatures"
folder.Parent = workspace

local SCALE = 1.3 -- aby byla zviratka z clunu dobre videt
task.spawn(function() -- barvy stahnout predem, jinak by zviratka byla chvili hneda
	for _, name in { "CreatureModels", "PetModels", "BossModels" } do
		game:GetService("ContentProvider"):PreloadAsync(ReplicatedStorage:WaitForChild(name):GetChildren())
	end
end)
local function build(item: Item)
	local r = Config.RARITIES[item.rarity]
	local model = Looks.make(item.id, item.zone, item.rarity)
	model.Name = item.id
	model:ScaleTo(model:GetScale() * SCALE)
	model:PivotTo(item.base)

	Looks.glow(model, Looks.LIGHT[item.zone])
	local anchor = Looks.ring(model, Vector3.new(item.position.X, Config.WATER_Y + 0.35, item.position.Z), 8.5 + item.rarity * 0.6, r.color)

	local gui = Instance.new("BillboardGui")
	gui.Size, gui.StudsOffset = UDim2.fromScale(13, 3.4), Vector3.new(0, 7.5, 0)
	gui.MaxDistance, gui.LightInfluence, gui.Adornee = 170, 0, anchor
	for i, text in { (Config.NAMES :: any)[item.zone][item.rarity], string.rep("★", item.rarity) .. " " .. r.name } do
		local label = Instance.new("TextLabel")
		label.Size, label.Position = UDim2.fromScale(1, 0.5), UDim2.fromScale(0, (i - 1) * 0.5)
		label.BackgroundTransparency, label.TextScaled, label.Font = 1, true, Enum.Font.FredokaOne
		label.Text, label.TextColor3 = text, if i == 1 then Color3.new(1, 1, 1) else r.color
		label.TextStrokeTransparency, label.TextStrokeColor3 = 0, Color3.fromRGB(20, 25, 45)
		label.Parent = gui
	end
	gui.Parent = anchor

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText = "Catch", (Config.NAMES :: any)[item.zone][item.rarity]
	prompt.HoldDuration = Economy.hold(item.rarity, netLevel)
	prompt.MaxActivationDistance = Economy.catchRange(netLevel)
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode, prompt.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	prompt:SetAttribute("CreatureKey", item.key)
	prompt.Parent = anchor
	model.Parent = folder
	item.model = model
end

local function clear(item: Item)
	if item.model then item.model:Destroy() end
	if item.beam then item.beam:Destroy() end
	item.model, item.beam = nil, nil
end

function Creatures.remove(key: number)
	local item = items[key]
	if item then
		clear(item)
		items[key] = nil
	end
end

function Creatures.update(added: { any }, removed: { number }, reset: boolean)
	if reset then
		for key in items do Creatures.remove(key) end
	end
	for _, key in removed do Creatures.remove(key) end
	for _, c in added do
		local zone, rarity = Economy.parse(c.id)
		if zone and rarity then
			items[c.key] = { key = c.key, id = c.id, position = c.position, zone = zone, rarity = rarity, base = CFrame.new(c.position) * CFrame.Angles(0, c.key * 2.4, 0) }
		end
	end
end

function Creatures.where(key: number): Vector3?
	local item = items[key]
	return if item then item.position else nil
end

function Creatures.setNet(level: number)
	if level == netLevel then return end
	netLevel = level
	for _, item in items do clear(item) end
end

function Creatures.setTools(radarLevel: number, magnetLevel: number, tier: number, reborn: number)
	radar, magnet, boat, rebirths = Config.FIT.radar.range[radarLevel] or 0, Config.FIT.magnet.range[magnetLevel] or 0, tier, reborn
end

-- Sipka radaru: plave pred clunem a miri na nejblizsi vzacne zviratko
local arrow = Instance.new("Model")
arrow.Name = "RadarArrow"
local arrowLabel: TextLabel
do
	local core = Looks.part(arrow, Vector3.new(0.5, 0.5, 0.5), CFrame.new(), Color3.new(1, 1, 1), Enum.PartType.Block)
	core.Transparency = 1
	arrow.PrimaryPart = core
	for _, side in { -1, 1 } do
		Looks.part(arrow, Vector3.new(1.1, 0.7, 4.4), CFrame.new(side * 1.25, 0, -1.4) * CFrame.Angles(0, side * 0.7, 0), Color3.new(1, 1, 1), Enum.PartType.Block, Enum.Material.Neon)
	end
	Looks.part(arrow, Vector3.new(1.1, 0.7, 4), CFrame.new(0, 0, 1), Color3.new(1, 1, 1), Enum.PartType.Block, Enum.Material.Neon)
	local gui = Instance.new("BillboardGui")
	gui.Size, gui.StudsOffset, gui.LightInfluence, gui.AlwaysOnTop, gui.Adornee = UDim2.fromOffset(150, 26), Vector3.new(0, 3, 0), 0, true, core
	arrowLabel = Instance.new("TextLabel")
	arrowLabel.Size, arrowLabel.BackgroundTransparency, arrowLabel.TextScaled, arrowLabel.Font = UDim2.fromScale(1, 1), 1, true, Enum.Font.FredokaOne
	arrowLabel.TextStrokeTransparency, arrowLabel.TextStrokeColor3, arrowLabel.TextColor3 = 0, Color3.fromRGB(20, 25, 45), Color3.new(1, 1, 1)
	arrowLabel.Parent = gui
	gui.Parent = core
end
local function pointArrow()
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local best, nearest = nil :: Item?, radar
	if root and radar > 0 and Creatures.sailing and Creatures.sailing() then
		for _, item in items do
			local distance = (root.Position - item.position).Magnitude
			if item.rarity >= 4 and distance < nearest and Economy.open(item.zone, boat, rebirths) then best, nearest = item, distance end
		end
	end
	if not best or not root or nearest < 30 then
		arrow.Parent = nil
		return
	end
	local from = Vector3.new(root.Position.X, Config.WATER_Y + 11, root.Position.Z)
	local way = (best.position - root.Position) * Vector3.new(1, 0, 1)
	arrow:PivotTo(CFrame.lookAt(from + way.Unit * 13, from + way.Unit * 40))
	local color = Config.RARITIES[best.rarity].color
	if arrowLabel.TextColor3 ~= color then
		arrowLabel.TextColor3 = color
		for _, part in arrow:GetChildren() do (part :: BasePart).Color = color end
	end
	arrowLabel.Text = `{string.rep("★", best.rarity)} {math.floor(nearest / 10) * 10} m`
	arrow.Parent = workspace
end

-- nejblizsi zviratko, na ktere hracuv clun staci (ukazatel cesty pro novacky)
function Creatures.nearest(from: Vector3): Vector3?
	local best, near = nil :: Vector3?, math.huge
	for _, item in items do
		local distance = (item.position - from).Magnitude
		if distance < near and Economy.open(item.zone, boat, rebirths) then
			if not MapData.clear(from, item.position) then distance += 400 end -- za skalou: radsi jine, ke kteremu vede rovna cesta
			if distance < near then best, near = item.position, distance end
		end
	end
	return best
end

function Creatures.start()
	local nextScan = 0
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now >= nextScan then
			nextScan = now + 0.25
			local character = Players.LocalPlayer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
				local near = if touch then 260 else 360
				local built = 0
				local pulled, closest = nil, magnet
				for _, item in items do
					local distance = (root.Position - item.position).Magnitude
					if item.rarity == 1 and distance < closest then pulled, closest = item.key, distance end
					if distance < near and not item.model then
						if built < 4 then
							build(item)
							built += 1
						end
					elseif distance > near + 40 and item.model then
						item.model:Destroy()
						item.model = nil
					end
					local wantBeam = item.rarity >= 4 and distance < Config.BEAM_DISTANCE
					if wantBeam and not item.beam then
						local beam = Looks.part(folder, Vector3.new(160, 3, 3), CFrame.new(item.position + Vector3.new(0, 82, 0)) * CFrame.Angles(0, 0, math.pi / 2), Config.RARITIES[item.rarity].color, Enum.PartType.Cylinder, Enum.Material.Neon)
						beam.Transparency = 0.6
						item.beam = beam
					elseif not wantBeam and item.beam then
						item.beam:Destroy()
						item.beam = nil
					end
				end
				if pulled and Creatures.pull and Creatures.sailing and Creatures.sailing() then Creatures.pull(pulled) end
			end
		end
		pointArrow()
		local time = Waves.now()
		for key, item in items do
			local model = item.model
			local ring = model and model:FindFirstChild("Ring") :: BasePart?
			if model and ring then
				local x, z = item.position.X, item.position.Z
				local wave, pitch, roll = Waves.pose(x, z, 0, 7, 7, time)
				local float = CFrame.new(x, Config.WATER_Y + wave, z) * CFrame.Angles(pitch, 0, roll)
				model:PivotTo(float * CFrame.new(0, item.position.Y - Config.WATER_Y + math.sin(now * 2 + key) * 0.3, 0) * item.base.Rotation * CFrame.Angles(0, math.sin(now * 0.7 + key) * 0.6, 0))
				ring.CFrame = float * CFrame.new(0, 0.45, 0)
			end
		end
	end)
end

return Creatures
