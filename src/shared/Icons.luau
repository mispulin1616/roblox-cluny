--!strict
-- Vlastni ikony hry: male 3D modely slozene z dilku. Zadne obrazky, zadne smajliky.
local Icons = {}
type Piece = { any }
local C = Color3.fromRGB
local INK, CREAM, WOOD, DARK = C(27, 48, 66), C(255, 243, 214), C(190, 124, 66), C(118, 70, 38)
local GOLD, AMBER, CORAL, FOAM, WHITE = C(255, 201, 60), C(222, 146, 30), C(240, 92, 74), C(70, 190, 175), C(255, 255, 255)
local BRASS, STEEL = C(214, 164, 72), C(150, 170, 184)
Icons.INK, Icons.CREAM, Icons.WOOD, Icons.DARK, Icons.GOLD, Icons.CORAL, Icons.FOAM, Icons.BRASS, Icons.AMBER = INK, CREAM, WOOD, DARK, GOLD, CORAL, FOAM, BRASS, AMBER

-- Tvary: o = elipsoid, b = kvadr, c = valec (osa X), w = klin
local function p(shape: string, x: number, y: number, z: number, sx: number, sy: number, sz: number, color: Color3, rx: number?, ry: number?, rz: number?): Piece
	return { shape, CFrame.new(x, y, z) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0)), Vector3.new(sx, sy, sz), color }
end
local function ring(list: { Piece }, x: number, y: number, z: number, radius: number, thick: number, color: Color3, from: number, to: number, steps: number)
	for i = 0, steps - 1 do
		local a = math.rad(from + (to - from) * (i + 0.5) / steps)
		local long = math.rad(math.abs(to - from)) * radius / steps * 1.25
		table.insert(list, { "c", CFrame.new(x + math.cos(a) * radius, y + math.sin(a) * radius, z) * CFrame.Angles(0, 0, a + math.pi / 2), Vector3.new(long, thick, thick), color })
	end
end

local recipes: { [string]: () -> { Piece } } = {}
function recipes.coin()
	return {
		p("c", 0, 0, 0, 0.34, 2, 2, AMBER, 0, 90), p("c", 0, 0, 0.05, 0.34, 1.62, 1.62, GOLD, 0, 90),
		p("o", -0.1, 0, 0.24, 0.9, 0.56, 0.2, AMBER), p("b", 0.44, 0, 0.24, 0.36, 0.36, 0.12, AMBER, 0, 0, 45), p("o", -0.32, 0.07, 0.34, 0.12, 0.12, 0.1, INK),
	}
end
function recipes.pearl()
	return {
		p("o", 0, 0.28, -0.5, 2, 1.6, 0.6, CORAL, -18), p("o", 0, 0.26, -0.36, 1.7, 1.3, 0.5, C(255, 190, 170), -18),
		p("o", 0, -0.62, 0.1, 2.05, 0.7, 1.5, CORAL), p("o", 0, -0.44, 0.12, 1.75, 0.5, 1.25, C(255, 190, 170)),
		p("o", 0, -0.02, 0.25, 1, 1, 1, C(250, 246, 255)), p("o", -0.2, 0.22, 0.66, 0.24, 0.2, 0.12, WHITE),
	}
end
function recipes.basket()
	local list = {
		p("c", 0, -0.35, 0, 1.15, 1.7, 1.7, WOOD, 0, 0, 90), p("c", 0, 0.2, 0, 0.2, 1.95, 1.95, DARK, 0, 0, 90), p("c", 0, -0.35, 0, 0.18, 1.8, 1.8, DARK, 0, 0, 90),
		p("c", 0, 0.26, 0, 0.14, 1.6, 1.6, INK, 0, 0, 90), p("o", -0.3, 0.42, 0.1, 0.7, 0.55, 0.6, FOAM), p("o", 0.35, 0.4, 0, 0.6, 0.5, 0.6, CORAL),
	}
	ring(list, 0, 0.25, 0, 0.9, 0.16, DARK, 0, 180, 7)
	return list
end
function recipes.boat()
	return {
		p("b", 0, -0.62, 0, 1.3, 0.5, 0.8, CORAL), p("w", 0.92, -0.62, 0, 0.8, 0.5, 0.55, CORAL, 180, 90, 0), p("w", -0.92, -0.62, 0, 0.8, 0.5, 0.55, CORAL, 180, -90, 0),
		p("b", 0, -0.34, 0, 2.3, 0.12, 0.86, CREAM), p("b", -0.05, 0.4, 0, 0.12, 1.6, 0.12, DARK),
		p("w", 0.5, 0.4, 0, 0.1, 1.3, 0.9, CREAM, 0, -90, 0), p("w", -0.42, 0.22, 0, 0.1, 0.95, 0.6, GOLD, 0, 90, 0),
	}
end
function recipes.book()
	return {
		p("b", 0.06, 0, -0.2, 1.5, 1.9, 0.12, C(35, 110, 125)), p("b", 0.1, 0, 0, 1.4, 1.76, 0.34, CREAM), p("b", 0.06, 0, 0.2, 1.5, 1.9, 0.12, C(45, 140, 150)),
		p("b", -0.72, 0, 0, 0.2, 1.9, 0.52, C(30, 90, 105)), p("c", 0.12, 0.1, 0.28, 0.1, 0.85, 0.85, GOLD, 0, 90), p("o", 0.12, 0.1, 0.34, 0.24, 0.64, 0.1, CORAL, 0, 0, -30),
		p("b", 0.5, -0.86, 0, 0.18, 0.5, 0.1, CORAL),
	}
end
function recipes.paw()
	local fur = C(247, 160, 98)
	return {
		p("o", 0, -0.42, 0, 1.3, 1.05, 0.55, fur), p("o", -0.8, 0.12, 0, 0.5, 0.68, 0.45, fur, 0, 0, 22), p("o", -0.3, 0.6, 0, 0.52, 0.74, 0.45, fur, 0, 0, 7),
		p("o", 0.3, 0.6, 0, 0.52, 0.74, 0.45, fur, 0, 0, -7), p("o", 0.8, 0.12, 0, 0.5, 0.68, 0.45, fur, 0, 0, -22),
	}
end
function recipes.home() -- majak = cesta domu
	return {
		p("o", 0, -0.95, 0, 1.9, 0.5, 1.3, C(110, 185, 100)), p("c", 0, -0.55, 0, 0.55, 0.95, 0.95, CREAM, 0, 0, 90), p("c", 0, -0.08, 0, 0.42, 0.84, 0.84, CORAL, 0, 0, 90),
		p("c", 0, 0.28, 0, 0.36, 0.74, 0.74, CREAM, 0, 0, 90), p("c", 0, 0.49, 0, 0.12, 1.02, 1.02, INK, 0, 0, 90), p("c", 0, 0.7, 0, 0.36, 0.56, 0.56, GOLD, 0, 0, 90), p("o", 0, 0.93, 0, 0.86, 0.5, 0.86, CORAL),
	}
end
function recipes.motor()
	local list = {}
	for i = 0, 2 do
		local a = math.rad(90 + i * 120)
		table.insert(list, { "o", CFrame.new(math.cos(a) * 0.6, math.sin(a) * 0.6, 0) * CFrame.Angles(0, 0, a) * CFrame.Angles(0.5, 0, 0), Vector3.new(1.15, 0.72, 0.18), BRASS })
	end
	table.insert(list, p("c", 0, 0, 0.05, 0.5, 0.6, 0.6, AMBER, 0, 90))
	table.insert(list, p("o", 0, 0, 0.3, 0.46, 0.46, 0.4, GOLD))
	return list
end
function recipes.luck() -- hvezdice pro stesti
	local list = {}
	for i = 0, 4 do
		local a = math.rad(90 + i * 72)
		table.insert(list, { "o", CFrame.new(math.cos(a) * 0.52, math.sin(a) * 0.52, 0) * CFrame.Angles(0, 0, a), Vector3.new(1.15, 0.56, 0.42), C(255, 150, 60) })
		table.insert(list, { "o", CFrame.new(math.cos(a) * 0.6, math.sin(a) * 0.6, 0.2), Vector3.new(0.17, 0.17, 0.1), CREAM })
	end
	table.insert(list, p("o", 0, 0, 0.05, 0.9, 0.9, 0.5, C(255, 150, 60)))
	for _, side in { -1, 1 } do table.insert(list, p("o", side * 0.17, 0.08, 0.3, 0.14, 0.2, 0.1, INK)) end
	return list
end
function recipes.net()
	local list = { p("c", -0.55, -0.62, 0, 1.3, 0.2, 0.2, WOOD, 0, 0, 45), p("o", 0.3, 0.22, -0.2, 1.3, 1.3, 0.6, C(205, 232, 232)) }
	for i = -1, 1 do
		table.insert(list, p("b", 0.3 + i * 0.34, 0.22, 0.12, 0.05, 1.05, 0.05, STEEL))
		table.insert(list, p("b", 0.3, 0.22 + i * 0.34, 0.12, 1.05, 0.05, 0.05, STEEL))
	end
	ring(list, 0.3, 0.22, 0.05, 0.68, 0.2, CORAL, 0, 360, 14)
	return list
end
function recipes.pen()
	local list = { p("b", 0, 0.2, -0.08, 2.1, 0.2, 0.12, DARK), p("b", 0, -0.45, -0.08, 2.1, 0.2, 0.12, DARK) }
	for i = -1, 1 do
		table.insert(list, p("b", i * 0.68, -0.2, 0.05, 0.42, 1.5, 0.16, CREAM))
		table.insert(list, p("b", i * 0.68, 0.55, 0.05, 0.3, 0.3, 0.155, CREAM, 0, 0, 45))
	end
	return list
end
function recipes.radar() -- dalekohled
	return {
		p("c", 0.45, 0.32, 0, 0.9, 0.86, 0.86, BRASS, 0, 0, 32), p("c", -0.2, -0.09, 0, 0.8, 0.68, 0.68, CORAL, 0, 0, 32), p("c", -0.72, -0.42, 0, 0.6, 0.52, 0.52, BRASS, 0, 0, 32),
		p("c", 0.86, 0.58, 0, 0.12, 0.98, 0.98, INK, 0, 0, 32), p("c", 0.12, 0.11, 0, 0.12, 0.92, 0.92, INK, 0, 0, 32), p("c", -0.48, -0.27, 0, 0.12, 0.72, 0.72, INK, 0, 0, 32),
	}
end
function recipes.turbo() -- raketka s plamenem
	return {
		p("c", 0, 0.12, 0, 1.15, 0.72, 0.72, CREAM, 0, 0, 90), p("o", 0, 0.7, 0, 0.74, 0.9, 0.74, CORAL), p("c", 0, -0.5, 0, 0.18, 0.86, 0.86, INK, 0, 0, 90),
		p("b", -0.5, -0.2, 0, 0.42, 0.6, 0.14, CORAL, 0, 0, -28), p("b", 0.5, -0.2, 0, 0.42, 0.6, 0.14, CORAL, 0, 0, 28), p("o", 0, 0.25, 0.32, 0.34, 0.34, 0.16, FOAM),
		p("o", 0, -0.82, 0, 0.56, 0.8, 0.5, GOLD), p("o", 0, -0.72, 0.12, 0.3, 0.5, 0.4, CREAM),
	}
end
function recipes.magnet()
	local list = {
		p("b", -0.56, 0.3, 0, 0.42, 0.55, 0.42, CORAL), p("b", 0.56, 0.3, 0, 0.42, 0.55, 0.42, CORAL),
		p("b", -0.56, 0.74, 0, 0.44, 0.36, 0.44, CREAM), p("b", 0.56, 0.74, 0, 0.44, 0.36, 0.44, CREAM),
	}
	ring(list, 0, 0.04, 0, 0.56, 0.42, CORAL, 180, 360, 9)
	return list
end
function recipes.twin() -- dve zkrizene sitky
	local list = {}
	for _, s in { -1, 1 } do
		local z = s * 0.12
		table.insert(list, p("c", s * -0.12, -0.42, z, 1.5, 0.15, 0.15, WOOD, 0, 0, 90 - s * 38))
		ring(list, s * 0.5, 0.42, z, 0.44, 0.16, if s == 1 then CORAL else FOAM, 0, 360, 12)
		for i = -1, 1 do
			table.insert(list, p("b", s * 0.5 + i * 0.22, 0.42, z, 0.04, 0.72, 0.04, STEEL))
			table.insert(list, p("b", s * 0.5, 0.42 + i * 0.22, z, 0.72, 0.04, 0.04, STEEL))
		end
	end
	return list
end
function recipes.shield() -- namornicky stit s hvezdou
	return {
		p("b", 0, 0.42, 0, 1.7, 1, 0.3, BRASS), p("o", 0, -0.08, 0, 1.7, 2.1, 0.3, BRASS), p("b", 0, 0.42, 0.06, 1.4, 0.74, 0.3, FOAM), p("o", 0, -0.08, 0.06, 1.4, 1.78, 0.3, FOAM),
		p("b", 0, 0.12, 0.24, 0.62, 0.62, 0.1, CREAM), p("b", 0, 0.12, 0.25, 0.62, 0.62, 0.1, CREAM, 0, 0, 45), p("o", 0, 0.12, 0.32, 0.34, 0.34, 0.1, CORAL),
	}
end
function recipes.lock()
	local list = { p("b", 0, -0.35, 0, 1.4, 1.15, 0.5, BRASS), p("o", 0, -0.22, 0.26, 0.32, 0.32, 0.1, INK), p("b", 0, -0.5, 0.26, 0.14, 0.4, 0.06, INK) }
	ring(list, 0, 0.3, 0, 0.45, 0.22, STEEL, 0, 180, 7)
	table.insert(list, p("b", -0.45, 0.2, 0, 0.22, 0.3, 0.22, STEEL))
	table.insert(list, p("b", 0.45, 0.2, 0, 0.22, 0.3, 0.22, STEEL))
	return list
end
function recipes.rebirth() -- kompas: nova plavba
	return {
		p("c", 0, -0.05, 0, 0.4, 1.9, 1.9, BRASS, 0, 90), p("c", 0, -0.05, 0.1, 0.3, 1.55, 1.55, CREAM, 0, 90), p("c", 0, 1, 0, 0.2, 0.4, 0.4, BRASS, 0, 90),
		p("o", 0.21, 0.16, 0.28, 0.26, 0.78, 0.12, CORAL, 0, 0, -45), p("o", -0.21, -0.26, 0.28, 0.26, 0.78, 0.12, INK, 0, 0, -45), p("o", 0, -0.05, 0.34, 0.24, 0.24, 0.14, GOLD),
	}
end
local function egg(color: Color3): { Piece }
	local spot = color:Lerp(WHITE, 0.55)
	return {
		p("o", 0, -0.12, 0, 1.55, 1.75, 1.5, color), p("o", 0, 0.06, 0, 1.42, 1.84, 1.38, color), p("o", 0, 0.2, 0, 1.24, 1.8, 1.2, color),
		p("o", -0.34, 0.3, 0.5, 0.4, 0.44, 0.2, spot, -20, -28), p("o", 0.38, -0.1, 0.62, 0.46, 0.46, 0.2, spot, 0, 28), p("o", -0.24, -0.5, 0.6, 0.34, 0.32, 0.2, spot, 24, -18),
	}
end
function recipes.eggs() return egg(FOAM) end
function recipes.alert()
	return { p("c", 0, 0, 0, 0.3, 2, 2, CREAM, 0, 90), p("c", 0, 0, 0.05, 0.3, 1.7, 1.7, CORAL, 0, 90), p("o", 0, 0.22, 0.24, 0.34, 0.95, 0.2, WHITE), p("o", 0, -0.52, 0.24, 0.32, 0.32, 0.2, WHITE) }
end

local function assemble(list: { Piece }): Model
	local model = Instance.new("Model")
	for _, piece in list do
		local item: any = if piece[1] == "w" then Instance.new("WedgePart") else Instance.new("Part")
		if piece[1] == "c" then item.Shape = Enum.PartType.Cylinder end
		item.Size, item.CFrame, item.Color, item.Material = piece[3], piece[2], piece[4], Enum.Material.SmoothPlastic
		item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery, item.CastShadow = true, false, false, false, false
		if piece[1] == "o" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, item
		end
		item.Parent = model
	end
	model.WorldPivot = CFrame.new()
	return model
end
function Icons.model(name: string): Model
	return assemble(recipes[name]())
end
function Icons.egg(color: Color3): Model
	return assemble(egg(color))
end

-- Ukaze model v okenku. front = kam se model diva (ikony +Z, zviratka a lode -Z).
function Icons.show(parent: Instance, model: Model, look: Vector3, props: { [string]: any }): ViewportFrame
	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.Ambient, view.LightColor, view.LightDirection = Color3.fromRGB(175, 175, 185), Color3.fromRGB(255, 250, 235), Vector3.new(-0.6, -1, -look.Z * 1.2)
	for key, value in props do (view :: any)[key] = value end
	local center, size = model:GetBoundingBox()
	model.Parent = view
	local camera = Instance.new("Camera")
	camera.FieldOfView = 20
	local reach = math.max(size.X, size.Y, size.Z * 0.8) / 2 / math.tan(math.rad(10)) * 1.12
	camera.CFrame = CFrame.lookAt(center.Position + look.Unit * reach, center.Position)
	camera.Parent = view
	view.CurrentCamera = camera
	view.Parent = parent
	return view
end
function Icons.view(parent: Instance, name: string, props: { [string]: any }): ViewportFrame
	return Icons.show(parent, Icons.model(name), Vector3.new(0.28, 0.25, 1), props)
end

return Icons
