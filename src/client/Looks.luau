--!strict
-- Podoba zviratek a mazlicku: hotovy model z ReplicatedStorage.CreatureModels, jinak docasna postavicka.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Looks = {}

function Looks.part(parent: Instance, size: Vector3, cf: CFrame, color: Color3, shape: Enum.PartType, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Shape, p.Size, p.CFrame, p.Color = shape, size, cf, color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Parent = parent
	return p
end
local part = Looks.part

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

function Looks.make(id: string, group: number, rarity: number): Model
	local library = ReplicatedStorage:FindFirstChild("CreatureModels")
	local template = library and (library:FindFirstChild(id) or library:FindFirstChild(`z{group}_r{rarity}`))
	if not template or not template:IsA("Model") then
		return placeholder(group, rarity)
	end
	local model = template:Clone()
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.CastShadow = true, false, false, false, false
		end
	end
	return model
end

return Looks
