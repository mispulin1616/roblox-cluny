--!strict
-- Co poletuje vzduchem v nekterych morich (Config: air). Jeden zdroj, ktery se drzi pred kamerou.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Air = {}

local C, KP = Color3.fromRGB, NumberSequenceKeypoint.new
local KINDS = {
	embers = { height = -4, rate = 34, size = 0.42, life = NumberRange.new(4, 7), speed = NumberRange.new(3, 7), up = true, color = ColorSequence.new(C(255, 190, 80), C(255, 80, 30)), pull = Vector3.new(1.2, 0.2, 0.5), glow = 1 },
}
local box = Instance.new("Part")
box.Name, box.Size, box.Transparency, box.Anchored, box.CanCollide, box.CanTouch, box.CanQuery = "Air", Vector3.new(130, 1, 130), 1, true, false, false, false
local dust = Instance.new("ParticleEmitter")
dust.Texture, dust.SpreadAngle, dust.Enabled, dust.Parent = "rbxasset://textures/particles/sparkles_main.dds", Vector2.new(35, 35), false, box
local height = 0

function Air.set(zone: number)
	local z = Config.ZONES[zone] :: any
	local kind = z and z.air and (KINDS :: any)[z.air]
	dust.Enabled = kind ~= nil
	if not kind then return end
	height = kind.height
	dust.EmissionDirection = if kind.up then Enum.NormalId.Top else Enum.NormalId.Bottom
	dust.Rate = kind.rate * (if UserInputService.PreferredInput == Enum.PreferredInput.Touch then 0.4 else 1)
	dust.Lifetime, dust.Speed, dust.Color, dust.Acceleration, dust.LightEmission = kind.life, kind.speed, kind.color, kind.pull, kind.glow
	dust.Size = NumberSequence.new({ KP(0, 0), KP(0.15, kind.size), KP(0.7, kind.size * 0.7), KP(1, 0) })
end

function Air.start()
	box.Parent = workspace
	RunService.Heartbeat:Connect(function()
		local camera = workspace.CurrentCamera
		if dust.Enabled and camera then
			local at = camera.CFrame.Position + camera.CFrame.LookVector * Vector3.new(50, 0, 50)
			box.Position = Vector3.new(at.X, if height < 0 then 1 else at.Y + height, at.Z)
		end
	end)
end

return Air
