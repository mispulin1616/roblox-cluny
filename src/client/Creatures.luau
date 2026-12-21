--!strict
-- Kresli jen zviratka blizko hrace, proto hra bezi i na slabsim telefonu.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Economy = require(Shared.Economy)

type Item = { key: number, id: string, position: Vector3, zone: number, rarity: number, model: Model?, beam: Part?, base: CFrame }
local Creatures = {}
local items: { [number]: Item } = {}
local netLevel = 0
local folder = Instance.new("Folder")
folder.Name = "MyCreatures"
folder.Parent = workspace

local function part(parent: Instance, size: Vector3, cf: CFrame, color: Color3, shape: Enum.PartType, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Shape, p.Size, p.CFrame, p.Color = shape, size, cf, color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Parent = parent
	return p
end

-- Docasna podoba, dokud nejsou schvalene hotove modely.
local function placeholder(zone: number, rarity: number): Model
	local model = Instance.new("Model")
	local color = Config.ZONES[zone].color
	local ball, dark = Enum.PartType.Ball, Color3.fromRGB(25, 30, 45)
	local scale = 1 + rarity * 0.12
	local body = part(model, Vector3.one * 3.6 * scale, CFrame.new(0, 1, 0), color, ball)
	for _, side in { -1, 1 } do
		part(model, Vector3.one * 0.9, CFrame.new(side * 0.8 * scale, 1.7 * scale, -1.45 * scale), Color3.new(1, 1, 1), ball)
		part(model, Vector3.one * 0.55, CFrame.new(side * 0.8 * scale, 1.75 * scale, -1.8 * scale), dark, ball)
		part(model, Vector3.one * 1.3 * scale, CFrame.new(side * 1.8 * scale, 1, 0.3), color:Lerp(Color3.new(1, 1, 1), 0.35), ball)
	end
	model.PrimaryPart = body
	return model
end

local function build(item: Item)
	local r = Config.RARITIES[item.rarity]
	local library = ReplicatedStorage:FindFirstChild("CreatureModels")
	local template = library and library:FindFirstChild(item.id)
	local model: Model
	if template and template:IsA("Model") then
		model = template:Clone()
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.CastShadow = true, false, false, false, false
			end
		end
	else
		model = placeholder(item.zone, item.rarity)
	end
	model.Name = item.id
	model:PivotTo(item.base)

	local anchor = part(model, Vector3.new(0.25, 7 + item.rarity * 0.6, 7 + item.rarity * 0.6), CFrame.new(item.position.X, Config.WATER_Y + 0.35, item.position.Z) * CFrame.Angles(0, 0, math.pi / 2), r.color, Enum.PartType.Cylinder, Enum.Material.Neon)
	anchor.Name, anchor.Transparency = "Ring", 0.35

	local gui = Instance.new("BillboardGui")
	gui.Size, gui.StudsOffset = UDim2.fromScale(13, 3.4), Vector3.new(0, 7.5, 0)
	gui.MaxDistance, gui.LightInfluence, gui.Adornee = 170, 0, anchor
	for i, text in { (Config.NAMES :: any)[item.zone][item.rarity], string.rep("★", item.rarity) .. " " .. r.name } do
		local label = Instance.new("TextLabel")
		label.Size, label.Position = UDim2.fromScale(1, 0.5), UDim2.fromScale(0, (i - 1) * 0.5)
		label.BackgroundTransparency, label.TextScaled, label.Font = 1, true, Enum.Font.BuilderSansExtraBold
		label.Text, label.TextColor3 = text, if i == 1 then Color3.new(1, 1, 1) else r.color
		label.TextStrokeTransparency, label.TextStrokeColor3 = 0, Color3.fromRGB(20, 25, 45)
		label.Parent = gui
	end
	gui.Parent = anchor

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText = "Chytit", (Config.NAMES :: any)[item.zone][item.rarity]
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

function Creatures.setNet(level: number)
	if level == netLevel then return end
	netLevel = level
	for _, item in items do clear(item) end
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
				for _, item in items do
					local distance = (root.Position - item.position).Magnitude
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
						local beam = part(folder, Vector3.new(160, 3, 3), CFrame.new(item.position + Vector3.new(0, 82, 0)) * CFrame.Angles(0, 0, math.pi / 2), Config.RARITIES[item.rarity].color, Enum.PartType.Cylinder, Enum.Material.Neon)
						beam.Transparency = 0.6
						item.beam = beam
					elseif not wantBeam and item.beam then
						item.beam:Destroy()
						item.beam = nil
					end
				end
			end
		end
		for key, item in items do
			local model = item.model
			local ring = model and model:FindFirstChild("Ring") :: BasePart?
			if model and ring then
				local ringFrame = ring.CFrame
				model:PivotTo(item.base * CFrame.new(0, math.sin(now * 2 + key) * 0.45, 0) * CFrame.Angles(0, math.sin(now * 0.7 + key) * 0.6, 0))
				ring.CFrame = ringFrame
			end
		end
	end)
end

return Creatures
