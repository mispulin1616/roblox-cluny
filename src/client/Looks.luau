--!strict
-- Podoba zviratek a mazlicku: hotovy model z ReplicatedStorage.CreatureModels, jinak docasna postavicka.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Looks = { LIGHT = { 0.35, 0.45, 1.3, 2.4 } } -- sila svetla u zviratek podle oblasti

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
	local template = library and (library:FindFirstChild(id))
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
function Looks.glow(model: Model, strength: number)
	local root = model.PrimaryPart
	if not root then return end
	local spot = Instance.new("Attachment")
	spot.Parent = root
	spot.WorldPosition = (model:GetPivot() * CFrame.new(0, 5, -5.5)).Position
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = Color3.fromRGB(255, 244, 228), 14, strength, false, spot
end

local function oval(parent: Instance, size: Vector3, cf: CFrame, color: Color3): Part
	local p = part(parent, size, cf, color, Enum.PartType.Block)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, p
	return p
end
-- Docasna podoba bosse (celem k -Z, y = 0 je hladina), dokud nejsou schvalene obrazky.
function Looks.boss(zone: number): Model
	local library = ReplicatedStorage:FindFirstChild("CreatureModels")
	local template = library and library:FindFirstChild("b" .. zone)
	if template and template:IsA("Model") then return template:Clone() end
	local model = Instance.new("Model")
	local V, C, white, dark = Vector3.new, Color3.fromRGB, Color3.new(1, 1, 1), Color3.fromRGB(24, 26, 40)
	local color = ({ C(226, 84, 66), C(120, 74, 160), C(62, 96, 112), C(52, 66, 150) })[zone]
	local light = color:Lerp(white, 0.35)
	local body = oval(model, if zone == 1 then V(19, 9, 13) elseif zone == 2 then V(14, 16, 14) else V(13, 12, 17), CFrame.new(0, 3, 0), color)
	oval(model, V(9, 5, 9), CFrame.new(0, 0.6, -3), light)
	for _, side in { -1, 1 } do
		local eye = CFrame.new(side * 3, if zone == 1 then 8.6 else 6.4, if zone == 1 then -4 else -6)
		if zone == 1 then part(model, V(4, 1, 1), eye * CFrame.new(0, -2, 0) * CFrame.Angles(0, 0, math.pi / 2), color, Enum.PartType.Cylinder) end
		oval(model, V(3.4, 3.4, 2.6), eye, white)
		oval(model, V(1.5, 1.8, 1), eye * CFrame.new(-side * 0.3, -0.1, -1), dark)
		part(model, V(4.2, 1, 1), eye * CFrame.new(0, 1.7, -0.7) * CFrame.Angles(0, 0, side * 0.45), dark, Enum.PartType.Block) -- zamracene oboci
		if zone == 1 then
			oval(model, V(4, 3, 7), CFrame.new(side * 10, 3, -6) * CFrame.Angles(0, side * 0.4, 0), color)
			for _, k in { -1, 1 } do oval(model, V(2.6, 5, 7), CFrame.new(side * 9.5 + k * 1.6, 4.4, -11.5) * CFrame.Angles(0.2, k * 0.35, 0), light) end
		elseif zone == 3 then
			oval(model, V(8, 1.2, 6), CFrame.new(side * 8, 2, 2) * CFrame.Angles(0, side * 0.5, side * -0.3), light)
			for k = 0, 2 do part(model, V(1, 2.2, 1), CFrame.new(side * (1 + k * 1.7), 1.6, -8.4 + k * 0.7), white, Enum.PartType.Block) end
		end
	end
	if zone == 2 then
		for i = 1, 6 do local a = i * math.pi / 3 oval(model, V(3.4, 3.4, 13), CFrame.new(math.sin(a) * 9, 0.4, math.cos(a) * 9) * CFrame.Angles(0, a, 0) * CFrame.Angles(-0.25, 0, 0), color:Lerp(dark, 0.12)) end
	elseif zone == 3 then
		part(model, V(7, 0.5, 0.5), CFrame.new(0, 11, -5) * CFrame.Angles(0, math.pi / 2, 0.5), dark, Enum.PartType.Cylinder)
		part(model, V(2.6, 2.6, 2.6), CFrame.new(0, 11.6, -9), C(255, 232, 130), Enum.PartType.Ball, Enum.Material.Neon)
	elseif zone == 4 then
		for i = 1, 5 do oval(model, V(11 - i * 1.5, 11 - i * 1.4, 10), CFrame.new(math.sin(i * 1.1) * 3, 2 + math.cos(i * 1.6) * 2, 4 + i * 6.5), if i % 2 == 0 then color else light) end
		for i = -1, 1 do part(model, V(1.2, 4.4, 1.2), CFrame.new(i * 2.4, 10.4 - math.abs(i), -1), C(255, 206, 80), Enum.PartType.Block) end
	end
	model.PrimaryPart = body
	model.WorldPivot = CFrame.new()
	body.PivotOffset = body.CFrame:Inverse()
	return model
end

return Looks
