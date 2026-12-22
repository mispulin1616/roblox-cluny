--!strict
-- Kresli bosse blizko hrace a varuje, kdyz ho nektery honi.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Waves = require(ReplicatedStorage.Shared.Waves)
local Hud = require(script.Parent:WaitForChild("Hud"))
local Looks = require(script.Parent:WaitForChild("Looks"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))
local Bosses = {}
local hunted = false
local NEAR = 420

type View = { model: Model, name: TextLabel, cf: CFrame, sunk: number }
local views: { [BasePart]: View } = {}

local function build(root: BasePart, zone: number): View
	local model = Looks.boss(zone)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.CastShadow = true, false, false, false, false end
	end
	local gui = Instance.new("BillboardGui")
	gui.Size, gui.StudsOffset, gui.MaxDistance, gui.LightInfluence, gui.Adornee = UDim2.fromScale(24, 4), Vector3.new(0, 15, 0), NEAR, 0, model.PrimaryPart
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency, label.TextScaled, label.Font = UDim2.fromScale(1, 1), 1, true, Enum.Font.LuckiestGuy
	label.Text = Config.ZONES[zone].boss
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.Parent = Color3.fromRGB(27, 48, 66), 3, label
	label.Parent = gui
	gui.Parent = model
	model.Parent = workspace
	return { model = model, name = label, cf = root.CFrame, sunk = 0 }
end

function Bosses.start()
	local me = Players.LocalPlayer
	local folder = workspace:WaitForChild("Bosses")
	RunService.Heartbeat:Connect(function(dt)
		local character = me.Character
		local body = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local now, warning = os.clock(), nil
		local target = false
		for _, holder in folder:GetChildren() do
			local root = holder:FindFirstChild("Root") :: BasePart?
			if not root or not body then continue end
			local zone, mode = root:GetAttribute("Zone") :: number, root:GetAttribute("Mode")
			local mine = root:GetAttribute("Target") == me.UserId
			local distance = (root.Position - body.Position).Magnitude
			if mine then
				target = true
				warning = if mode == "warn" then `{Config.ZONES[zone].boss} sees you!\nGet ready to sail away!` elseif root:GetAttribute("Slow") then `Your shield slowed {Config.ZONES[zone].boss}!\nSail away! {math.floor(distance / 5) * 5} m` elseif root:GetAttribute("Fast") then `{Config.ZONES[zone].boss} speeds up!\nKeep going! {math.floor(distance / 5) * 5} m` else `{Config.ZONES[zone].boss} is chasing you!\nSail away! {math.floor(distance / 5) * 5} m`
			end
			local view = views[root]
			if distance < NEAR and not view then
				view = build(root, zone)
				views[root] = view
			elseif distance > NEAR + 60 and view then
				view.model:Destroy()
				views[root] = nil
				continue
			end
			if view then
				if (view.cf.Position - root.Position).Magnitude > 60 then view.cf, view.sunk = root.CFrame, 20 end -- vynori se z vody
				view.sunk *= math.exp(-dt * 2.6)
				view.cf = view.cf:Lerp(root.CFrame, 1 - math.exp(-dt * 7))
				local angry = mode == "warn" or mode == "chase"
				local bob = math.sin(now * (if angry then 7 else 2)) * (if angry then 0.9 else 0.6)
				local wave = Waves.height(view.cf.X, view.cf.Z, Waves.now())
				view.model:PivotTo(view.cf * CFrame.new(0, bob + wave - view.sunk, 0) * CFrame.Angles(0, 0, math.sin(now * (if angry then 9 else 1.6)) * 0.06))
				view.name.TextColor3 = if angry then Color3.fromRGB(255, 104, 84) else Color3.fromRGB(255, 243, 214)
			end
		end
		if target ~= hunted then
			hunted = target
			if target then Sounds.play("horn", 0.8) end
			Sounds.music(if target then "chase" else "calm")
		end
		Hud.setDanger(warning)
	end)
end

return Bosses
