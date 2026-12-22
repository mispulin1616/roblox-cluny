--!strict
-- Co poletuje vzduchem v nekterych morich (Config: air). Jeden zdroj, ktery se drzi pred kamerou.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Sounds = require(script.Parent:WaitForChild("Sounds"))
local Air = {}

local C, KP = Color3.fromRGB, NumberSequenceKeypoint.new
local KINDS = {
	embers = { height = -4, rate = 34, size = 0.42, life = NumberRange.new(4, 7), speed = NumberRange.new(3, 7), up = true, color = ColorSequence.new(C(255, 190, 80), C(255, 80, 30)), pull = Vector3.new(1.2, 0.2, 0.5), glow = 1 },
	snow = { height = 26, rate = 70, size = 0.34, texture = "rbxasset://textures/particles/smoke_main.dds", life = NumberRange.new(7, 9), speed = NumberRange.new(4, 7), up = false, color = ColorSequence.new(C(255, 255, 255)), pull = Vector3.new(0.5, 0, 0.3), glow = 0.6 },
	rain = { height = 34, rate = 150, size = 0.16, squash = 3, texture = "rbxasset://textures/particles/smoke_main.dds", life = NumberRange.new(0.7, 0.9), speed = NumberRange.new(62, 74), up = false, color = ColorSequence.new(C(214, 214, 255)), pull = Vector3.new(-6, -10, 0), glow = 0.3 },
}
local box = Instance.new("Part")
box.Name, box.Size, box.Transparency, box.Anchored, box.CanCollide, box.CanTouch, box.CanQuery = "Air", Vector3.new(130, 1, 130), 1, true, false, false, false
local dust = Instance.new("ParticleEmitter")
dust.Texture, dust.SpreadAngle, dust.Enabled, dust.Parent = "rbxasset://textures/particles/sparkles_main.dds", Vector2.new(35, 35), false, box
local height = 0

-- Polarni zare: zavesy z pruhu, ktere jedou s kamerou jako obloha.
local aurora = Instance.new("Part")
aurora.Name, aurora.Size, aurora.Transparency, aurora.Anchored, aurora.CanCollide, aurora.CanTouch, aurora.CanQuery = "Aurora", Vector3.one, 1, true, false, false, false
local curtains: { Beam } = {}
local GREEN, TEAL, VIOLET = C(96, 255, 176), C(70, 220, 255), C(176, 96, 255)
for i, c in { { -430, 40, -520, 330, 60, GREEN, TEAL }, { -60, -40, -640, 420, 110, TEAL, VIOLET }, { 380, 30, -500, 300, 50, GREEN, VIOLET }, { 0, 70, 560, 420, 80, TEAL, GREEN }, { -560, -90, 160, 340, 70, GREEN, VIOLET } } do
	local x, bend, z, long, up, a, b = c[1], c[2], c[3], c[4], c[5], c[6] :: Color3, c[7] :: Color3
	local out = Vector3.new(x, 0, z).Unit
	local along = out:Cross(Vector3.yAxis)
	for layer = 0, 1 do
		local ends = {}
		for k = -1, 1, 2 do
			local e = Instance.new("Attachment")
			local middle = out * (520 + layer * 40) + Vector3.new(0, 105 + up + layer * 50, 0)
			-- osa X = smer pruhu, osa Y = vyska zavesu
			e.CFrame = CFrame.fromMatrix(middle + along * long * k, (along + out * bend / 60 * k).Unit, Vector3.yAxis)
			e.Parent = aurora
			table.insert(ends, e)
		end
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = ends[1], ends[2]
		beam.CurveSize0, beam.CurveSize1, beam.Segments = long * 0.8, long * 0.8, 20
		beam.Width0, beam.Width1 = 240 + layer * 60, 270 + layer * 50
		beam.Texture, beam.TextureMode, beam.TextureLength, beam.TextureSpeed = "rbxasset://textures/particles/smoke_main.dds", Enum.TextureMode.Static, 84 + layer * 62, 0.02 + layer * 0.015 + i * 0.002
		beam.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.5, if layer == 0 then GREEN else b), ColorSequenceKeypoint.new(1, b) })
		beam.Transparency = NumberSequence.new({ KP(0, 1), KP(0.2, 0.05 + layer * 0.15), KP(0.8, 0.05 + layer * 0.15), KP(1, 1) })
		beam.Brightness = 2.2
		beam.LightEmission, beam.LightInfluence, beam.FaceCamera, beam.Enabled, beam.Parent = 1, 0, false, false, aurora
		table.insert(curtains, beam)
	end
end

-- Blesk: klikata svitici cara z mraku do more, vzdycky dal od hrace. Obloha jen jednou mekce prosvitne, nic neblika.
local storm = 0
local FLASH = C(255, 246, 196)
local function strike(eye: CFrame)
	local folder = Instance.new("Folder")
	folder.Name = "Bolt"
	local look = eye.LookVector * Vector3.new(1, 0, 1)
	local angle = math.atan2(look.Z, look.X) + (math.random() - 0.5) * 1.3
	local far = 380 + math.random() * 260
	local foot = Vector3.new(eye.X + math.cos(angle) * far, 0, eye.Z + math.sin(angle) * far)
	local function line(from: Vector3, to: Vector3, wide: number)
		local p = Instance.new("Part")
		p.Size, p.CFrame, p.Color, p.Material = Vector3.new(wide, wide, (to - from).Magnitude + wide * 0.6), CFrame.lookAt((from + to) / 2, to), FLASH, Enum.Material.Neon
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Parent = true, false, false, false, false, folder
	end
	local function crack(from: Vector3, to: Vector3, steps: number, wide: number)
		local last = from
		for i = 1, steps do
			local k = i / steps
			local jump = if i == steps then 0 else 26 * wide / 3
			local point = from:Lerp(to, k) + Vector3.new((math.random() - 0.5) * 2 * jump, (math.random() - 0.5) * jump * 0.4, (math.random() - 0.5) * 2 * jump)
			line(last, point, wide * (1.1 - k * 0.5))
			if wide > 2 and (i == 2 or i == 4) then
				crack(point, point + Vector3.new((math.random() - 0.5) * 150, -60 - math.random() * 40, (math.random() - 0.5) * 150), 3, 1.4)
			end
			last = point
		end
	end
	crack(foot + Vector3.new((math.random() - 0.5) * 90, 250, (math.random() - 0.5) * 90), foot, 7, 3.4)
	folder.Parent = workspace
	local glow = Instance.new("ColorCorrectionEffect")
	glow.Brightness, glow.TintColor, glow.Parent = 0.07, C(236, 226, 255), Lighting
	TweenService:Create(glow, TweenInfo.new(0.9), { Brightness = 0, TintColor = Color3.new(1, 1, 1) }):Play()
	for _, p in folder:GetChildren() do TweenService:Create(p :: BasePart, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play() end
	task.delay(1, function() folder:Destroy() glow:Destroy() end)
	task.delay(far / 420, function() Sounds.play("thunder", 0.85 + math.random() * 0.25) end)
end

function Air.set(zone: number)
	local z = Config.ZONES[zone] :: any
	for _, beam in curtains do beam.Enabled = z ~= nil and z.sky == "aurora" end
	storm = if z and z.sky == "storm" then os.clock() + 2.5 else 0
	local kind = z and z.air and (KINDS :: any)[z.air]
	dust.Enabled = kind ~= nil
	if not kind then return end
	height = kind.height
	dust.Texture = kind.texture or "rbxasset://textures/particles/sparkles_main.dds"
	dust.EmissionDirection = if kind.up then Enum.NormalId.Top else Enum.NormalId.Bottom
	dust.Rate = kind.rate * (if UserInputService.PreferredInput == Enum.PreferredInput.Touch then 0.4 else 1)
	dust.Lifetime, dust.Speed, dust.Color, dust.Acceleration, dust.LightEmission = kind.life, kind.speed, kind.color, kind.pull, kind.glow
	dust.Squash = NumberSequence.new(kind.squash or 0)
	dust.SpreadAngle = if kind.squash then Vector2.new(3, 3) else Vector2.new(35, 35)
	dust.Size = NumberSequence.new({ KP(0, 0), KP(0.15, kind.size), KP(0.7, kind.size * 0.7), KP(1, 0) })
end

function Air.start()
	box.Parent, aurora.Parent = workspace, workspace
	RunService.Heartbeat:Connect(function()
		local camera = workspace.CurrentCamera
		if camera and storm > 0 and os.clock() > storm then
			storm = os.clock() + 7 + math.random() * 7
			strike(camera.CFrame)
		end
		if camera and curtains[1].Enabled then aurora.Position = camera.CFrame.Position end
		if dust.Enabled and camera then
			local at = camera.CFrame.Position + camera.CFrame.LookVector * Vector3.new(50, 0, 50)
			box.Position = Vector3.new(at.X, if height < 0 then 1 else at.Y + height, at.Z)
		end
	end)
end

return Air
