--!strict
-- Stavba a vyvolani clunu. Kazdy hrac ma vzdy nejvys jeden.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local MapData = require(ReplicatedStorage.Shared.MapData)
local BoatModels = require(ReplicatedStorage.Shared.BoatModels)
local Waves = require(ReplicatedStorage.Shared.Waves)
local Boats = {}
local active: { [Player]: Model } = {}
local folder = Instance.new("Folder")
folder.Name = "Boats"
folder.Parent = workspace

function Boats.remove(player: Player)
	local model = active[player]
	active[player] = nil
	if model then model:Destroy() end
end

function Boats.isDriving(player: Player): boolean
	local model = active[player]
	local seat = model and model:FindFirstChild("Seat") :: VehicleSeat?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return seat ~= nil and humanoid ~= nil and seat.Occupant == humanoid
end

-- Kazdy hrac ma po celou dobu sve misto u mola.
local berths: { [number]: Player } = {}
local function berth(player: Player): CFrame
	local index = 0
	for i = 1, 16 do
		if berths[i] == player then
			index = i
			break
		elseif index == 0 and (berths[i] == nil or berths[i].Parent == nil) then
			index = i
		end
	end
	if index == 0 then index = 1 + player.UserId % 16 end
	for i, owner in berths do
		if owner == player and i ~= index then berths[i] = nil end
	end
	berths[index] = player
	local n = index - 1
	local side = if n % 2 == 0 then 1 else -1
	return CFrame.new(side * (24 + 24 * (n // 8)), Config.WATER_Y + 1.2, 238 + (n // 2 % 4) * 42) * CFrame.Angles(0, math.pi, 0)
end

function Boats.leave(player: Player)
	Boats.remove(player)
	for i, owner in berths do
		if owner == player then berths[i] = nil end
	end
end

-- Clun se objevi u mola, nebo u hrace, kdyz zrovna plave na sirem mori.
function Boats.summon(player: Player, tier: number, fit: { [string]: number }, sit: boolean): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local hrp = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not humanoid or not hrp or humanoid.Health <= 0 then return false end
	local radius = Vector2.new(hrp.Position.X, hrp.Position.Z).Magnitude
	local seaX, seaZ = MapData.pushOut(hrp.Position.X, hrp.Position.Z)
	local at = if radius > Config.HARBOR
		then CFrame.new(seaX, Config.WATER_Y + 1.2, seaZ) * CFrame.Angles(0, math.atan2(-hrp.CFrame.LookVector.X, -hrp.CFrame.LookVector.Z), 0)
		else berth(player)
	humanoid.Sit = false
	Boats.remove(player)
	local model, root, seat = BoatModels.build(tier, fit)
	model:SetAttribute("Owner", player.UserId)
	model:PivotTo(at)
	;(root:FindFirstChild("Turn") :: AlignOrientation).CFrame = at.Rotation
	model.Parent = folder
	root.Anchored = false
	;(root:FindFirstChild("Move") :: LinearVelocity).MaxForce = root.AssemblyMass * 1500
	model:SetAttribute("Tier", tier)
	model:SetAttribute("Yaw", math.atan2(-at.LookVector.X, -at.LookVector.Z))
	active[player] = model

	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		if not root:IsDescendantOf(workspace) then return end
		local occupant = seat.Occupant
		if occupant then
			local owner = Players:GetPlayerFromCharacter(occupant.Parent)
			if owner ~= player then
				-- cizi clun: jen vlastnik muze ridit
				task.defer(function() occupant.Sit = false end)
				return
			end
			root:SetNetworkOwner(player)
		else
			local look = root.CFrame.LookVector
			model:SetAttribute("Yaw", math.atan2(-look.X, -look.Z))
			root:SetNetworkOwner(nil)
		end
	end)

	if sit then
		task.wait(0.15) -- nejdriv musi skoncit predchozi sezeni
		if humanoid.Parent and seat.Parent then
			hrp.CFrame = seat.CFrame * CFrame.new(0, 3, 0)
			seat:Sit(humanoid)
		end
	end
	return true
end

-- Prazdne cluny houpe na vlnach server, obsazene ridi pocitac jejich kapitana.
task.spawn(function()
	while true do
		task.wait(1 / 15)
		local now = Waves.now()
		for _, model in active do
			local root = model:FindFirstChild("Root") :: BasePart?
			local seat = model:FindFirstChild("Seat") :: VehicleSeat?
			local move = root and root:FindFirstChild("Move") :: LinearVelocity?
			local turn = root and root:FindFirstChild("Turn") :: AlignOrientation?
			if not root or not seat or not move or not turn or seat.Occupant then continue end
			local size = Config.BOATS[model:GetAttribute("Tier") :: number].size
			local yaw = model:GetAttribute("Yaw") :: number
			local wave, pitch, roll = Waves.pose(root.Position.X, root.Position.Z, yaw, size.X, size.Z, now)
			move.VectorVelocity = Vector3.new(0, math.clamp((Config.WATER_Y + 1.2 + wave - root.Position.Y) * 5, -20, 20), 0)
			turn.CFrame = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, roll)
		end
	end
end)

return Boats
