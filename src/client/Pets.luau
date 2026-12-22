--!strict
-- Kresli mazlicky v ohradach a nechava je prochazet. Daleke ohrady se nekresli.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local Looks = require(script.Parent:WaitForChild("Looks"))

type Pet = { model: Model, at: Vector3, goal: Vector3, wait: number, yaw: number, seed: number }
type View = { shown: string, pets: { Pet } }
local Pets = {}
local views: { [Instance]: View } = {}
local random = Random.new()
local folder = Instance.new("Folder")
folder.Name = "PenPets"
folder.Parent = workspace
local SCALE = 0.95

local function spot(): Vector3
	return Vector3.new(random:NextNumber(-18, 18), 0, random:NextNumber(-14, 15))
end

local function add(view: View, id: string)
	local egg, rarity = Economy.parsePet(id)
	if not egg or not rarity then return end
	local model = Looks.make(id, egg, rarity)
	model.Name = id
	model:ScaleTo(model:GetScale() * SCALE)
	local gui = Instance.new("BillboardGui")
	gui.Size, gui.StudsOffset, gui.MaxDistance, gui.LightInfluence = UDim2.fromScale(9, 2.4), Vector3.new(0, 4, 0), 70, 0
	gui.Adornee = model.PrimaryPart
	for i, text in { Config.EGGS[egg].pets[rarity], `+{Economy.short(Economy.petRate(id))}/s` } do
		local label = Instance.new("TextLabel")
		label.Size, label.Position = UDim2.fromScale(1, 0.5), UDim2.fromScale(0, (i - 1) * 0.5)
		label.BackgroundTransparency, label.TextScaled, label.Font = 1, true, Enum.Font.FredokaOne
		label.Text, label.TextColor3 = text, if i == 1 then Config.RARITIES[rarity].color else Color3.fromRGB(255, 225, 110)
		label.TextStrokeTransparency, label.TextStrokeColor3 = 0, Color3.fromRGB(20, 25, 45)
		label.Parent = gui
	end
	gui.Parent = model
	model.Parent = folder
	local at = spot()
	table.insert(view.pets, { model = model, at = at, goal = spot(), wait = 0, yaw = 0, seed = random:NextNumber(0, 6) })
end

local function clear(view: View)
	for _, pet in view.pets do pet.model:Destroy() end
	view.pets, view.shown = {}, ""
end

function Pets.start()
	local pens = workspace:WaitForChild("Island"):WaitForChild("Pens")
	local nextScan, nextMove, last = 0, 0, os.clock()
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root and now >= nextScan then
			nextScan = now + 0.4
			local reach = if UserInputService.PreferredInput == Enum.PreferredInput.Touch then 130 else 220
			for _, pen in pens:GetChildren() do
				local view = views[pen]
				if not view then
					view = { shown = "", pets = {} }
					views[pen] = view
				end
				local floor = pen:FindFirstChild("Floor") :: BasePart?
				local want = pen:GetAttribute("Pets")
				if not floor or (floor.Position - root.Position).Magnitude > reach or type(want) ~= "string" then
					if #view.pets > 0 then clear(view) end
				elseif view.shown ~= want then
					clear(view)
					view.shown = want
					for id, amount in HttpService:JSONDecode(want) do
						for _ = 1, amount do add(view, id) end
					end
				end
			end
		end
		if now < nextMove then return end
		nextMove = now + 1 / 30
		local dt = math.min(now - last, 0.2)
		last = now
		for pen, view in views do
			local floor = #view.pets > 0 and pen:FindFirstChild("Floor") :: BasePart?
			if not floor then continue end
			for _, pet in view.pets do
				local way = pet.goal - pet.at
				local hop = 0
				if pet.wait > 0 then
					pet.wait -= dt
				elseif way.Magnitude < 0.5 then
					pet.goal, pet.wait = spot(), random:NextNumber(0.5, 3)
				else
					pet.at += way.Unit * math.min(5 * dt, way.Magnitude)
					pet.yaw = math.atan2(-way.X, -way.Z)
					hop = math.abs(math.sin(now * 6 + pet.seed)) * 0.9
				end
				pet.model:PivotTo(floor.CFrame * CFrame.new(pet.at + Vector3.new(0, floor.Size.Y / 2 + hop, 0)) * CFrame.Angles(0, pet.yaw, 0))
			end
		end
	end)
end

return Pets
