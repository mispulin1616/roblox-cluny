--!strict
-- Prvni more: truhly, sipky v proudech a zlaty priliv. Mista jsou v MapData, pravidla hlida server.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Config = require(ReplicatedStorage.Shared.Config)
local MapData = require(ReplicatedStorage.Shared.MapData)
local Mood = require(ReplicatedStorage.Shared.Mood)
local Waves = require(ReplicatedStorage.Shared.Waves)
local Looks = require(script.Parent:WaitForChild("Looks"))
local Lagoon = {}
local C = Color3.fromRGB

-- ===== Truhly =====
local fullAt: { [number]: number } = {} -- kdy bude truhla zase plna
local function show(item: Instance, quick: boolean)
	local index = item:GetAttribute("Index") :: number
	local lid = item:FindFirstChild("Lid") :: Model?
	local base = item:FindFirstChild("Base") :: BasePart?
	if not lid or not base then return end
	local empty = os.clock() < (fullAt[index] or 0)
	if item:GetAttribute("Empty") == empty then return end
	item:SetAttribute("Empty", empty)
	local prompt = base:FindFirstChildOfClass("ProximityPrompt")
	if prompt then prompt.Enabled = not empty end
	for _, d in item:GetDescendants() do
		if d:IsA("ParticleEmitter") or d:IsA("PointLight") then (d :: any).Enabled = not empty end
	end
	local hinge = base.CFrame * (item:GetAttribute("Hinge") :: CFrame)
	local from, to = if empty then 0 else 1.9, if empty then 1.9 else 0
	task.spawn(function()
		local began = os.clock()
		while not quick and os.clock() - began < 0.45 and lid.Parent do
			local k = TweenService:GetValue((os.clock() - began) / 0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			lid:PivotTo(hinge * CFrame.Angles(from + (to - from) * k, 0, 0))
			RunService.Heartbeat:Wait()
		end
		if lid.Parent then lid:PivotTo(hinge * CFrame.Angles(to, 0, 0)) end
		local gold = item:FindFirstChild("Gold") :: BasePart?
		if gold and empty then task.delay(0.8, function() gold.Transparency = 1 end) elseif gold then gold.Transparency = 0 end
	end)
end
function Lagoon.opened(index: number)
	fullAt[index] = os.clock() + Config.CHEST.refill
	for _, item in CollectionService:GetTagged("Treasure") do
		if item:GetAttribute("Index") ~= index then continue end
		local base = item:FindFirstChild("Base")
		local burst = base and base:FindFirstChild("Burst")
		if burst and burst:IsA("ParticleEmitter") then burst:Emit(26) end
		show(item, false)
	end
end

-- ===== Proudy: bile sipky plujou po smeru =====
type Lane = { points: { Vector3 }, length: number, marks: { { left: Part, right: Part } } }
local lanes: { Lane } = {}
local GAP, FLOW = 26, 34
local function along(lane: Lane, s: number): (Vector3, Vector3)
	for i = 1, #lane.points - 1 do
		local part = lane.points[i + 1] - lane.points[i]
		if s <= part.Magnitude or i == #lane.points - 1 then return lane.points[i] + part.Unit * s, part.Unit end
		s -= part.Magnitude
	end
	return lane.points[1], Vector3.zAxis
end
local function build()
	local folder = Instance.new("Folder")
	folder.Name = "Currents"
	folder.Parent = workspace
	for _, points in MapData.currents do
		local length = 0
		for i = 1, #points - 1 do length += (points[i + 1] - points[i]).Magnitude end
		local lane: Lane = { points = points, length = length, marks = {} }
		for _ = 1, math.floor(length / GAP) do
			local function arm(): Part return Looks.part(folder, Vector3.new(1.5, 0.3, 11), CFrame.new(0, -500, 0), C(236, 252, 255), Enum.PartType.Block, Enum.Material.SmoothPlastic) end
			table.insert(lane.marks, { left = arm(), right = arm() })
		end
		table.insert(lanes, lane)
	end
end
local function flow(center: Vector3)
	local t = Waves.now()
	for _, lane in lanes do
		local gap = lane.length / #lane.marks
		for i, mark in lane.marks do
			local s = (t * FLOW + i * gap) % lane.length
			local at, way = along(lane, s)
			if (at - center).Magnitude > 340 then
				if mark.left.Transparency < 1 then mark.left.Transparency, mark.right.Transparency = 1, 1 end
				continue
			end
			local y = Config.WATER_Y + 0.45 + Waves.height(at.X, at.Z, t)
			local cf = CFrame.lookAt(Vector3.new(at.X, y, at.Z), Vector3.new(at.X, y, at.Z) + way)
			local fade = 0.3 + 0.7 * (1 - math.clamp(math.min(s, lane.length - s) / 40, 0, 1))
			mark.left.CFrame = cf * CFrame.new(-3.6, 0, 0) * CFrame.Angles(0, -0.75, 0)
			mark.right.CFrame = cf * CFrame.new(3.6, 0, 0) * CFrame.Angles(0, 0.75, 0)
			mark.left.Transparency, mark.right.Transparency = fade, fade
		end
	end
end

-- ===== Zlaty priliv =====
local golden = false
local warm: ColorCorrectionEffect
local glitter: Part
-- Vola se porad dokola. Vrati true jen v okamziku, kdy pro hrace priliv zacal.
function Lagoon.tide(zone: number): boolean
	local now = zone == Config.TIDE.zone and workspace:GetAttribute("GoldenTide") == true
	if now == golden or not warm then return false end
	golden = now
	local slow = TweenInfo.new(3)
	TweenService:Create(warm, slow, { TintColor = if now then C(255, 226, 164) else Color3.new(1, 1, 1), Saturation = if now then 0.12 else 0 }):Play()
	;(glitter:FindFirstChildOfClass("ParticleEmitter") :: ParticleEmitter).Enabled = now
	if now then
		TweenService:Create(workspace.Terrain, slow, { WaterColor = C(70, 158, 140) }):Play()
	else
		Mood.apply(zone, 3)
	end
	return now
end

function Lagoon.start()
	build()
	warm = Instance.new("ColorCorrectionEffect")
	warm.Name = "GoldenTide"
	warm.Parent = Lighting
	glitter = Looks.part(workspace, Vector3.new(170, 1, 170), CFrame.new(0, -500, 0), Color3.new(1, 1, 1), Enum.PartType.Block)
	glitter.Name, glitter.Transparency = "Glitter", 1
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.LightEmission, e.LightInfluence = "rbxasset://textures/particles/sparkles_main.dds", ColorSequence.new(C(255, 224, 120)), 0.8, 0
	e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = 110, NumberRange.new(1.6, 2.6), NumberRange.new(2, 5), Vector2.new(20, 20)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.4, 1.5), NumberSequenceKeypoint.new(1, 0) })
	e.EmissionDirection, e.Enabled, e.Parent = Enum.NormalId.Top, false, glitter
	CollectionService:GetInstanceAddedSignal("Treasure"):Connect(function(item) task.defer(show, item, true) end)
	local nextLook = 0
	RunService.Heartbeat:Connect(function()
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then return end
		local at = root.Position
		if os.clock() > nextLook then
			nextLook = os.clock() + 0.5
			for _, item in CollectionService:GetTagged("Treasure") do show(item, true) end
		end
		if at.X ^ 2 + at.Z ^ 2 < 1060 ^ 2 then flow(at) end
		if golden then glitter.CFrame = CFrame.new(at.X, Config.WATER_Y + 1, at.Z) end
	end)
end

return Lagoon
