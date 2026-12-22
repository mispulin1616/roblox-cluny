--!strict
-- Co poletuje vzduchem v nekterych morich (Config: air). Jeden zdroj, ktery se drzi pred kamerou.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Air = {}

local C, KP = Color3.fromRGB, NumberSequenceKeypoint.new
local KINDS = {
	embers = { height = -4, rate = 34, size = 0.42, life = NumberRange.new(4, 7), speed = NumberRange.new(3, 7), up = true, color = ColorSequence.new(C(255, 190, 80), C(255, 80, 30)), pull = Vector3.new(1.2, 0.2, 0.5), glow = 1 },
	snow = { height = 26, rate = 70, size = 0.34, texture = "rbxasset://textures/particles/smoke_main.dds", life = NumberRange.new(7, 9), speed = NumberRange.new(4, 7), up = false, color = ColorSequence.new(C(255, 255, 255)), pull = Vector3.new(0.5, 0, 0.3), glow = 0.6 },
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

function Air.set(zone: number)
	local z = Config.ZONES[zone] :: any
	for _, beam in curtains do beam.Enabled = z ~= nil and z.sky == "aurora" end
	local kind = z and z.air and (KINDS :: any)[z.air]
	dust.Enabled = kind ~= nil
	if not kind then return end
	height = kind.height
	dust.Texture = kind.texture or "rbxasset://textures/particles/sparkles_main.dds"
	dust.EmissionDirection = if kind.up then Enum.NormalId.Top else Enum.NormalId.Bottom
	dust.Rate = kind.rate * (if UserInputService.PreferredInput == Enum.PreferredInput.Touch then 0.4 else 1)
	dust.Lifetime, dust.Speed, dust.Color, dust.Acceleration, dust.LightEmission = kind.life, kind.speed, kind.color, kind.pull, kind.glow
	dust.Size = NumberSequence.new({ KP(0, 0), KP(0.15, kind.size), KP(0.7, kind.size * 0.7), KP(1, 0) })
end

function Air.start()
	box.Parent, aurora.Parent = workspace, workspace
	RunService.Heartbeat:Connect(function()
		local camera = workspace.CurrentCamera
		if camera and curtains[1].Enabled then aurora.Position = camera.CFrame.Position end
		if dust.Enabled and camera then
			local at = camera.CFrame.Position + camera.CFrame.LookVector * Vector3.new(50, 0, 50)
			box.Position = Vector3.new(at.X, if height < 0 then 1 else at.Y + height, at.Z)
		end
	end)
end

return Air
