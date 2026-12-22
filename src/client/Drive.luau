--!strict
-- Rizeni clunu. VehicleSeat bere WASD i dotykovou packu, levou packu ovladace cteme pres InputAction.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(ReplicatedStorage.Shared.Economy)
local MapData = require(ReplicatedStorage.Shared.MapData)
local Waves = require(ReplicatedStorage.Shared.Waves)
local Drive = {}
local state: any = nil
local player = Players.LocalPlayer
Drive.blocked = nil :: ((number) -> ())?

function Drive.setState(s: any)
	state = s
end

function Drive.seat(): VehicleSeat?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	if seat and seat:IsA("VehicleSeat") and seat.Parent and seat.Parent:GetAttribute("Owner") == player.UserId then
		return seat
	end
	return nil
end

-- Turbo: kratke zrychleni, pak se dobiji. Vrati, kolik sekund jeste jede a kolik zbyva do dalsiho.
local boostEnd, boostReady = 0, 0
function Drive.turbo(): (number, number)
	return math.max(boostEnd - os.clock(), 0), math.max(boostReady - os.clock(), 0)
end
function Drive.boost()
	local level = if state then state.up.turbo else 0
	local now = os.clock()
	if level < 1 or now < boostReady or not Drive.seat() then return end
	boostEnd, boostReady = now + Config.FIT.turbo.time[level], now + Config.FIT.turbo.time[level] + Config.FIT.turbo.wait[level]
end

function Drive.start(stick: InputAction)
	local current: VehicleSeat? = nil
	local speed, yaw, lastBlocked = 0, 0, 0
	local glide, lean, lift, before = Vector3.zero, 0, 0, 0 -- skluz po vode, naklon v zatacce, zvednuta prid
	RunService.PreSimulation:Connect(function(dt)
		local seat = Drive.seat()
		if seat ~= current then
			current, speed = seat, 0
			glide, lean, lift = Vector3.zero, 0, 0
			if seat then
				local look = seat.CFrame.LookVector
				yaw = math.atan2(-look.X, -look.Z)
			end
		end
		if not seat or not state then return end
		local root = seat.Parent and seat.Parent:FindFirstChild("Root") :: BasePart?
		local move = root and root:FindFirstChild("Move") :: LinearVelocity?
		local turn = root and root:FindFirstChild("Turn") :: AlignOrientation?
		if not root or not move or not turn then return end

		local throttle, steer = seat.ThrottleFloat, seat.SteerFloat
		if throttle == 0 and steer == 0 then
			local v = stick:GetState() :: any
			if typeof(v) == "Vector2" and v.Magnitude > 0.15 then
				throttle, steer = v.Y, v.X
			end
		end
		if throttle == 0 and math.abs(steer) > 0.3 then throttle = 0.35 end -- samotne zataceni clun trochu rozjede

		local top = Economy.speed(state.boat, state.up.motor)
		local boosting = os.clock() < boostEnd
		if boosting then
			top *= 1 + Config.FIT.turbo.power
			throttle = math.max(throttle, 1)
		end
		local stream = if throttle > 0 then MapData.current(root.Position.X, root.Position.Z) else nil
		if stream then -- po proudu rychleji, proti proudu to nebrzdi
			top *= 1 + Config.CURRENT * math.clamp(stream:Dot(Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))), 0, 1)
		end
		local target = if throttle >= 0 then throttle * top else throttle * top * 0.45
		speed += (target - speed) * (1 - math.exp(-dt * (if boosting then 5 else 2.2)))
		yaw -= steer * (1.75 - 0.55 * math.min(top / 130, 1)) * dt

		local flame = seat.Parent and seat.Parent:FindFirstChild("Flame", true)
		if flame and flame:IsA("ParticleEmitter") then flame.Enabled = boosting end

		local direction = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
		glide = glide:Lerp(direction * speed, 1 - math.exp(-dt * 4)) -- v zatacce clun trochu klouze bokem
		local velocity = glide
		local flat = Vector3.new(root.Position.X, 0, root.Position.Z)
		local limit = Economy.maxRadius(state.boat, state.rebirths)
		if flat.Magnitude > limit then
			local outward = velocity:Dot(flat.Unit)
			if outward > 0 then
				velocity -= flat.Unit * outward
				if os.clock() - lastBlocked > 4 then
					lastBlocked = os.clock()
					if Drive.blocked then Drive.blocked(limit) end
				end
			end
			velocity -= flat.Unit * math.min((flat.Magnitude - limit) * 2, 30)
		end
		local size = Config.BOATS[state.boat].size
		local now = Waves.now()
		local wave, pitch, roll = Waves.pose(root.Position.X, root.Position.Z, yaw, size.X, size.Z, now)
		local ahead = Waves.pose(root.Position.X + velocity.X * dt, root.Position.Z + velocity.Z * dt, yaw, size.X, size.Z, now + dt)
		local fast = math.clamp(math.abs(speed) / top, 0, 1)
		lean += (-steer * (0.05 + 0.13 * fast) - lean) * (1 - math.exp(-dt * 4))
		lift += (math.clamp((speed - before) / math.max(dt, 1 / 240) / top, -0.8, 0.8) * 0.12 + fast * 0.05 - lift) * (1 - math.exp(-dt * 3))
		before = speed
		local height = Config.WATER_Y + 1.2 + wave + fast * 0.35 -- rozjety clun se z vody trochu vynori
		move.VectorVelocity = Vector3.new(velocity.X, math.clamp((height - root.Position.Y) * 7 + (ahead - wave) / math.max(dt, 1 / 240), -25, 25), velocity.Z)
		turn.CFrame = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch + lift, 0, roll + lean)
	end)
end

return Drive
