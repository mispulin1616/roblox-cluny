--!strict
-- Podoba zviratek a mazlicku: hotovy model z ReplicatedStorage (CreatureModels, PetModels, BossModels), jinak docasna postavicka.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Looks = { LIGHT = { 0.35, 0.45, 1.3, 2.4, 0.9, 1.1, 1.1 }, BOSS_SCALE = 1.7 } -- sila svetla u zviratek podle oblasti, velikost bosse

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
	local library = ReplicatedStorage:FindFirstChild(if string.sub(id, 1, 1) == "e" then "PetModels" else "CreatureModels")
	local template = library and library:FindFirstChild(id)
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

-- Svitici kruh na vode v barve vzacnosti. Jedna plocha misto mnoha dilku, aby to stacilo i telefonu.
function Looks.ring(parent: Instance, position: Vector3, size: number, color: Color3): Part
	local p = part(parent, Vector3.new(size, 0.1, size), CFrame.new(position), color, Enum.PartType.Block)
	p.Name, p.Transparency = "Ring", 1
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence, gui.Brightness = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.PixelsPerStud, 30, 0, 1.6
	local round = Instance.new("Frame")
	round.AnchorPoint, round.Position, round.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.86, 0.86)
	round.BackgroundColor3, round.BackgroundTransparency = color, 0.82
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(0.5, 0), round
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.Parent = color, 13, round
	round.Parent = gui
	gui.Parent = p
	return p
end

-- Mekke svetlo pred zviratkem, aby barvy nezanikly ve stinu ani v noci.
function Looks.glow(model: Model, strength: number, far: number?)
	local k = far or 1
	local root = model.PrimaryPart
	if not root then return end
	local spot = Instance.new("Attachment")
	spot.Parent = root
	spot.WorldPosition = (model:GetPivot() * CFrame.new(0, 5 * k, -5.5 * k)).Position
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = Color3.fromRGB(255, 244, 228), 14 * k, strength, false, spot
end

-- Boss: hotovy model celem k -Z, y = 0 je hladina.
function Looks.boss(zone: number): Model
	local library = ReplicatedStorage:FindFirstChild("BossModels")
	local template = library and library:FindFirstChild("boss_z" .. zone)
	local model = if template and template:IsA("Model") then template:Clone() else placeholder(zone, 6)
	model:ScaleTo(Looks.BOSS_SCALE)
	Looks.glow(model, Looks.LIGHT[zone], 3)
	return model
end

return Looks
