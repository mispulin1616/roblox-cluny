--!strict
-- Podoba vsech clunu. Server z ni stavi skutecny clun, obchod jeho nahled.
local Config = require(script.Parent.Config)
local BoatModels = {}

local WOOD, DARK = Color3.fromRGB(170, 115, 65), Color3.fromRGB(105, 70, 45)

local function add(model: Model, root: BasePart, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material, class: string?): BasePart
	local part = Instance.new(class or "Part") :: BasePart
	part.Size, part.Color, part.Material = size, color, material
	part.CFrame = root.CFrame * offset
	part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = false, false, false, true
	part.CastShadow = false
	if part:IsA("Part") then
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	end
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = root, part, part
	part.Parent = model
	return part
end

local function hull(model: Model, root: BasePart, s: Vector3, main: Color3, trim: Color3, material: Enum.Material)
	local bow = s.Z * 0.28
	local body = s.Z - bow
	add(model, root, Vector3.new(s.X - 0.2, 1, body - 0.1), CFrame.new(0, -0.9, bow / 2), trim, material)
	for _, side in { -1, 1 } do
		add(model, root, Vector3.new(0.7, 2.4, body), CFrame.new(side * (s.X / 2 - 0.35), 0.3, bow / 2), main, material)
		-- pulka prid'e: klin lezici na boku
		add(model, root, Vector3.new(2.4, bow, s.X / 2),
			CFrame.new(side * s.X / 4, 0.3, -s.Z / 2 + bow / 2) * CFrame.fromMatrix(Vector3.zero, Vector3.new(0, side, 0), Vector3.new(0, 0, 1), Vector3.new(side, 0, 0)),
			main, material, "WedgePart")
	end
	add(model, root, Vector3.new(s.X - 1.4, 2.4, 0.7), CFrame.new(0, 0.3, s.Z / 2 - 0.35), trim, material)
end

function BoatModels.build(tier: number): (Model, BasePart, VehicleSeat)
	local info = Config.BOATS[tier]
	local s = info.size
	local model = Instance.new("Model")
	model.Name = "Boat"
	local root = Instance.new("Part")
	root.Name, root.Size, root.Transparency = "Root", s, 1
	root.CustomPhysicalProperties = PhysicalProperties.new(0.5, 0.05, 0, 100, 1)
	root.Anchored = true
	root.Parent = model
	model.PrimaryPart = root
	local plastic, wood, neon, metal = Enum.Material.SmoothPlastic, Enum.Material.WoodPlanks, Enum.Material.Neon, Enum.Material.Metal

	if tier == 1 then
		for i = -2, 2 do
			local log = add(model, root, Vector3.new(s.Z, 1.7, 1.7), CFrame.new(i * 1.75, -0.5, 0) * CFrame.Angles(0, math.pi / 2, 0), if i % 2 == 0 then WOOD else DARK, Enum.Material.Wood) :: Part
			log.Shape = Enum.PartType.Cylinder
		end
		add(model, root, Vector3.new(s.X, 0.4, 1), CFrame.new(0, 0.5, -4), DARK, Enum.Material.Wood)
		add(model, root, Vector3.new(s.X, 0.4, 1), CFrame.new(0, 0.5, 5), DARK, Enum.Material.Wood)
		add(model, root, Vector3.new(0.4, 9, 0.4), CFrame.new(-3.6, 5, -2.5), DARK, Enum.Material.Wood)
		add(model, root, Vector3.new(4.5, 3, 0.2), CFrame.new(-3.6, 7.9, -2.8), Color3.fromRGB(255, 235, 190), plastic).Transparency = 0.2
	elseif tier == 2 then
		hull(model, root, s, WOOD, DARK, wood)
		add(model, root, Vector3.new(s.X - 1, 0.4, 1.5), CFrame.new(0, 0.7, -2), DARK, wood)
		for _, side in { -1, 1 } do
			add(model, root, Vector3.new(7, 0.3, 0.3), CFrame.new(side * 6, 1.4, 0) * CFrame.Angles(0, side * 0.3, side * -0.25), WOOD, Enum.Material.Wood)
			add(model, root, Vector3.new(0.75, 0.3, s.Z * 0.6), CFrame.new(side * (s.X / 2 - 0.35), 1.6, 2), Color3.fromRGB(80, 200, 190), plastic)
		end
	elseif tier == 3 then
		hull(model, root, s, Color3.fromRGB(245, 245, 245), Color3.fromRGB(230, 80, 65), plastic)
		add(model, root, Vector3.new(s.X - 2, 2.2, 0.3), CFrame.new(0, 2.4, -2.8) * CFrame.Angles(-0.45, 0, 0), Color3.fromRGB(150, 220, 255), Enum.Material.Glass).Transparency = 0.45
		add(model, root, Vector3.new(2.2, 3, 2), CFrame.new(0, 1.8, s.Z / 2 + 0.6), Color3.fromRGB(50, 55, 65), metal)
		for _, side in { -1, 1 } do
			add(model, root, Vector3.new(0.75, 0.35, s.Z * 0.7), CFrame.new(side * (s.X / 2 - 0.3), 1.6, 2.5), Color3.fromRGB(230, 80, 65), plastic)
		end
	elseif tier == 4 then
		hull(model, root, s, Color3.fromRGB(35, 45, 80), Color3.fromRGB(30, 210, 230), plastic)
		add(model, root, Vector3.new(s.X - 2, 2, 0.3), CFrame.new(0, 2.3, -3.5) * CFrame.Angles(-0.8, 0, 0), Color3.fromRGB(120, 230, 255), Enum.Material.Glass).Transparency = 0.4
		add(model, root, Vector3.new(s.X + 1, 0.4, 2.2), CFrame.new(0, 4.6, s.Z / 2 - 2), Color3.fromRGB(35, 45, 80), plastic)
		for _, side in { -1, 1 } do
			add(model, root, Vector3.new(0.4, 3.4, 1.2), CFrame.new(side * 3.5, 3, s.Z / 2 - 2), Color3.fromRGB(35, 45, 80), plastic)
			add(model, root, Vector3.new(0.2, 0.4, s.Z * 0.65), CFrame.new(side * (s.X / 2 + 0.05), 0.6, 2.5), Color3.fromRGB(30, 230, 255), neon)
			add(model, root, Vector3.new(1.6, 1.6, 2), CFrame.new(side * 2.4, 0.4, s.Z / 2 + 0.8), Color3.fromRGB(60, 65, 80), metal)
		end
	else
		hull(model, root, s, Color3.fromRGB(80, 55, 150), Color3.fromRGB(255, 205, 80), plastic)
		add(model, root, Vector3.new(0.7, 17, 0.7), CFrame.new(0, 9, -4), Color3.fromRGB(255, 205, 80), metal)
		add(model, root, Vector3.new(11, 6, 0.3), CFrame.new(0, 12, -4.6), Color3.fromRGB(205, 180, 255), plastic).Transparency = 0.3
		add(model, root, Vector3.new(7, 3, 0.3), CFrame.new(0, 17, -4.6), Color3.fromRGB(235, 220, 255), plastic).Transparency = 0.3
		local star = add(model, root, Vector3.new(2.4, 2.4, 2.4), CFrame.new(0, 1.8, -s.Z / 2 - 0.6), Color3.fromRGB(255, 240, 140), neon) :: Part
		star.Shape = Enum.PartType.Ball
		for _, side in { -1, 1 } do
			add(model, root, Vector3.new(0.3, 0.5, s.Z * 0.68), CFrame.new(side * (s.X / 2 + 0.05), 1, 3.4), Color3.fromRGB(255, 230, 120), neon)
		end
	end

	local seat = Instance.new("VehicleSeat")
	seat.Name, seat.Size, seat.Color = "Seat", Vector3.new(2.6, 0.6, 2.6), DARK
	seat.CFrame = root.CFrame * CFrame.new(0, 0.5, 2.5)
	seat.HeadsUpDisplay, seat.MaxSpeed, seat.Torque = false, 0, 0
	seat.Massless, seat.CanCollide = true, false
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = root, seat, seat
	seat.Parent = model

	local attachment = Instance.new("Attachment")
	attachment.Name = "Drive"
	attachment.Parent = root
	local move = Instance.new("LinearVelocity")
	move.Name, move.Attachment0, move.RelativeTo = "Move", attachment, Enum.ActuatorRelativeTo.World
	move.VectorVelocity = Vector3.zero
	move.Parent = root
	local turn = Instance.new("AlignOrientation")
	turn.Name, turn.Mode, turn.Attachment0 = "Turn", Enum.OrientationAlignmentMode.OneAttachment, attachment
	turn.MaxTorque, turn.Responsiveness = math.huge, 25
	turn.Parent = root
	return model, root, seat
end

return BoatModels
