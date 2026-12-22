--!strict
-- Zive more okolo hrace: hrebeny vln, pena u brehu, plovouci veci, stopa a triskani za cluny, slouchnuti a rybky.
-- Nic z toho nemeni pravidla hry, takze to bezi jen u hrace a jen blizko nej.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local Config = require(ReplicatedStorage.Shared.Config)
local MapData = require(ReplicatedStorage.Shared.MapData)
local Waves = require(ReplicatedStorage.Shared.Waves)
local Water = {}
local WHITE = Color3.fromRGB(246, 253, 255)
local HIDDEN = CFrame.new(0, -400, 0)
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local Y = Config.WATER_Y

local folder = Instance.new("Folder")
folder.Name = "MyWater"
folder.Parent = workspace
local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch

-- vsechno, co se v jednom snimku hybe, se posune najednou
local moved: { BasePart }, frames: { CFrame } = {}, {}
local function move(part: BasePart, cf: CFrame)
	table.insert(moved, part)
	table.insert(frames, cf)
end
local function holder(): BasePart
	local p = Instance.new("Part")
	p.Size, p.Transparency, p.Anchored, p.CFrame = Vector3.new(0.2, 0.2, 0.2), 1, true, HIDDEN
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	p.Parent = folder
	return p
end
local function numbers(...: number): NumberSequence
	local list, keys = { ... }, {}
	for i, v in list do table.insert(keys, NumberSequenceKeypoint.new((i - 1) / (#list - 1), v)) end
	return NumberSequence.new(keys)
end

-- Pruh peny s mekkymi okraji, lezi naplocho na vode a uprostred je prohnuty. Stoji jen par trojuhelniku.
type Strip = { at: BasePart, beam: Beam, shown: number }
local function strip(long: number, wide: number, puffs: number, bend: number): Strip
	local p = holder()
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.CFrame = CFrame.new(-long / 2, 0, 0) * CFrame.Angles(0, bend, 0) * CFrame.Angles(math.pi / 2, 0, 0) -- sirka pruhu je podel osy Y, ta musi lezet
	b.CFrame = CFrame.new(long / 2, 0, 0) * CFrame.Angles(0, -bend, 0) * CFrame.Angles(math.pi / 2, 0, 0)
	a.Parent, b.Parent = p, p
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1 = a, b, wide, wide
	beam.CurveSize0, beam.CurveSize1, beam.Segments = long * 0.35, long * 0.35, 8
	beam.FaceCamera, beam.Texture, beam.TextureMode, beam.TextureLength, beam.TextureSpeed = false, SMOKE, Enum.TextureMode.Stretch, 1 / puffs, 0
	beam.Color, beam.LightInfluence, beam.LightEmission, beam.Transparency = ColorSequence.new(WHITE), 0.7, 0.2, NumberSequence.new(1)
	beam.Parent = p
	return { at = p, beam = beam, shown = 1 }
end
local function show(s: Strip, transparency: number)
	if math.abs(s.shown - transparency) < 0.04 then return end
	s.shown = transparency
	local ends = math.min(transparency + 0.45, 1)
	s.beam.Transparency = numbers(1, ends, transparency, transparency, ends, 1)
end

-- Kruh na vode ze dvou ohnutych pruhu.
type Ring = { at: BasePart, a: Attachment, b: Attachment, beams: { Beam } }
local function ring(): Ring
	local p = holder()
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = p, p
	local beams = {}
	for i, side in { 1, -1 } do
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1, beam.Segments = a, b, 14
		beam.FaceCamera, beam.Texture, beam.TextureMode, beam.TextureLength, beam.TextureSpeed = false, SMOKE, Enum.TextureMode.Stretch, 0.2, 0
		beam.Color, beam.LightInfluence, beam.LightEmission, beam.Parent = ColorSequence.new(WHITE), 0.7, 0.2, p
		beams[i] = beam
	end
	return { at = p, a = a, b = b, beams = beams }
end
local function widen(r: Ring, radius: number, thick: number, transparency: number)
	r.a.CFrame = CFrame.fromMatrix(Vector3.new(-radius, 0, 0), Vector3.zAxis, Vector3.xAxis)
	r.b.CFrame = CFrame.fromMatrix(Vector3.new(radius, 0, 0), -Vector3.zAxis, Vector3.xAxis)
	for i, beam in r.beams do
		local bend = radius * 4 / 3 * (if i == 1 then 1 else -1)
		beam.CurveSize0, beam.CurveSize1, beam.Width0, beam.Width1 = bend, bend, thick, thick
		beam.Transparency = NumberSequence.new(transparency)
	end
end

-- ===== Kapky a kruhy na vode =====
local function drops(parent: Instance, size: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.LightInfluence, e.LightEmission = SMOKE, ColorSequence.new(WHITE), 0.6, 0.15
	e.Size, e.Transparency = numbers(size * 0.5, size, size * 0.6), numbers(0.1, 0.25, 1)
	e.Lifetime, e.Speed, e.Acceleration = NumberRange.new(0.45, 0.85), NumberRange.new(9, 17), Vector3.new(0, -38, 0)
	e.EmissionDirection, e.SpreadAngle, e.Rotation, e.RotSpeed = Enum.NormalId.Top, Vector2.new(35, 35), NumberRange.new(0, 360), NumberRange.new(-90, 90)
	e.Enabled, e.Parent = false, parent
	return e
end
type Splash = { at: BasePart, drops: ParticleEmitter, ring: Ring, start: number, size: number, x: number, z: number }
local splashes: { Splash } = {}
for i = 1, 8 do
	local at = holder()
	splashes[i] = { at = at, drops = drops(at, 1.1), ring = ring(), start = -10, size = 1, x = 0, z = 0 }
end
local nextSplash = 0
function Water.splash(x: number, z: number, size: number)
	nextSplash = nextSplash % #splashes + 1
	local s = splashes[nextSplash]
	s.start, s.size, s.x, s.z = os.clock(), size, x, z
	s.at.CFrame = CFrame.new(x, Y + Waves.height(x, z, Waves.now()) + 0.2, z)
	s.drops.Speed = NumberRange.new(6 + size * 4, 10 + size * 8)
	s.drops:Emit(math.floor(6 + size * 10))
end
local function stepSplashes(now: number, t: number)
	for _, s in splashes do
		local age = (now - s.start) / 1.3
		if age < 1 then
			local wide = (0.3 + math.sqrt(age)) * 9 * s.size
			widen(s.ring, wide / 2, (0.7 + age * 0.8) * (0.6 + s.size), 0.1 + age * 0.9)
			move(s.ring.at, CFrame.new(s.x, Y + Waves.height(s.x, s.z, t) + 0.55, s.z))
		elseif s.start > 0 then
			s.start = -10
			move(s.ring.at, HIDDEN)
		end
	end
end

-- ===== Hrebeny vln: jedou presne po vrcholech vln, ktere houpou clunem =====
local REACH = if touch then 130 else 190
local crests: { Strip } = {}
for i = 1, if touch then 16 else 34 do crests[i] = strip(20 + i % 4 * 5, 5 + i % 3 * 1.2, 2 + i % 3, 0.28) end
local WIDE = 48
local rocks: { MapData.Rock } = {} -- jen skaly pobliz, seznam se obnovuje parkrat za vterinu
local function open(x: number, z: number): boolean
	if math.abs(x) < 60 and z > 0 and z < 375 then return false end -- molo
	for _, rock in rocks do
		if (x - rock.position.X) ^ 2 + (z - rock.position.Z) ^ 2 < (rock.radius + 14) ^ 2 then return false end
	end
	return true
end
local function stepCrests(center: Vector3, t: number)
	local used = 0
	for n = 1, 2 do -- dve nejdelsi vlny
		local s, w = Waves.steps[n], Waves.LIST[n]
		local along = center.X * w.x + center.Z * w.z
		local across = -center.X * w.z + center.Z * w.x
		-- vrchol vlny je tam, kde je faze ctvrt otacky
		local crest = (t * s.omega - w.shift + math.pi / 2) / s.k
		local first = math.ceil((along - REACH - crest) / w.length)
		for i = first, first + math.floor(REACH * 2 / w.length) do
			local a = crest + i * w.length
			-- cislo vlny nezavisi na case, takze pena nepreskakuje z mista na misto
			local wave = i
			for c = math.floor((across - REACH) / WIDE), math.floor((across + REACH) / WIDE) do
				local pick = math.noise(wave * 0.37 + n * 9.1, c * 0.61, 4.2)
				local life = math.sin(t * 0.55 + (wave * 1.9 + c * 2.7) % 6.28) * 0.5 + 0.5
				if pick < -0.12 or life < 0.12 then continue end
				local b = (c + 0.5 + pick) * WIDE
				local x, z = a * w.x - b * w.z, a * w.z + b * w.x
				local far = math.sqrt((x - center.X) ^ 2 + (z - center.Z) ^ 2) / REACH
				if far > 1 then continue end
				local radius = math.sqrt(x * x + z * z)
				if radius < 232 or not open(x, z) then continue end
				used += 1
				local p = crests[used]
				if not p then return end
				show(p, 1 - math.min(life * 1.4, 1) * math.min((1 - far) * 3, 1) * 0.8)
				move(p.at, CFrame.new(x, Y + Waves.height(x, z, t) + 0.55, z) * CFrame.Angles(0, math.atan2(-w.x, -w.z), 0))
			end
		end
	end
	for i = used + 1, #crests do if crests[i].at.Position.Y > -100 then move(crests[i].at, HIDDEN) end end
end

-- ===== Pena u brehu dycha, na plaz nabihaji vlnky =====
type Lace = { part: BasePart, home: CFrame, center: Vector3, shore: boolean, turn: number }
local laces: { Lace } = {}
local laps: { Strip } = {}
for i = 1, if touch then 6 else 12 do laps[i] = strip(30, 4, 4, 0.1) end
local function stepShore(center: Vector3, t: number)
	for _, l in laces do
		if (l.center - center).Magnitude > (if l.shore then 420 else 260) then continue end
		-- pena se s vlnou zveda a klesa; ostruvek jako celek, pobrezi po dvanactinach
		local lift = if l.shore then math.sin(t * 1.1 + l.turn) * 0.15 else Waves.height(l.center.X, l.center.Z, t) * 0.4
		local turn = if l.shore then 0 else math.sin(t * 0.5 + l.turn) * 0.05
		move(l.part, l.home * CFrame.new(0, lift, 0) * CFrame.Angles(0, turn, 0))
	end
	local radius = math.sqrt(center.X ^ 2 + center.Z ^ 2)
	local here = math.floor(math.atan2(center.Z, center.X) / 0.13)
	for i, p in laps do
		local slot = here + i - math.ceil(#laps / 2)
		local angle = (slot + 0.5) * 0.13
		local k = (t * 0.17 + (slot * 0.618) % 1) % 1
		local out = 211 - k * 14
		local x, z = math.cos(angle) * out, math.sin(angle) * out
		if radius < 130 or radius > 330 or (math.abs(x) < 16 and z > 0) then
			if p.at.Position.Y > -100 then move(p.at, HIDDEN) end
			continue
		end
		show(p, 1 - math.sin(k * math.pi) * 0.85)
		move(p.at, CFrame.new(x, Y + 0.7 + k * 0.25, z) * CFrame.Angles(0, -angle + math.pi / 2, 0))
	end
end

-- ===== Boje, lekniny, sudy a lampiony plavou =====
type Float = { item: Instance, parts: { BasePart }, frames: { CFrame }, x: number, z: number, wide: number, near: boolean }
local floats: { Float } = {}
local function addFloat(item: Instance)
	if not item:IsA("Model") then return end
	local pivot, parts, list = item:GetPivot(), {}, {}
	for _, d in item:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(parts, d)
			table.insert(list, pivot:ToObjectSpace(d.CFrame))
		end
	end
	local base = CFrame.new(pivot.X, Y, pivot.Z):ToObjectSpace(pivot)
	for i, cf in list do list[i] = base * cf end
	table.insert(floats, { item = item, parts = parts, frames = list, x = pivot.X, z = pivot.Z, wide = math.max(item:GetExtentsSize().X * 0.8, 3), near = false })
end
local function stepFloats(t: number)
	for _, f in floats do
		if not f.near then continue end
		local wave, pitch, roll = Waves.pose(f.x, f.z, 0, f.wide, f.wide, t)
		local cf = CFrame.new(f.x, Y + wave, f.z) * CFrame.Angles(pitch * 1.3, 0, roll * 1.3)
		for i, part in f.parts do move(part, cf * f.frames[i]) end
	end
end

-- ===== Stopa za clunem, brazdy do V a triskani od pride =====
type Wake = { at: BasePart, foam: ParticleEmitter, trail: Trail, a: Attachment, b: Attachment, left: ParticleEmitter, right: ParticleEmitter,
	arms: { { strip: Strip, start: number, x: number, z: number, dx: number, dz: number, turn: CFrame } }, next: number, last: Vector3, dipped: boolean, wide: number, long: number }
local wakes: { [Instance]: Wake } = {}
local ARMS = if touch then 10 else 18
local function makeWake(wide: number, long: number, at: Vector3): Wake
	local p = holder()
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position, a.Parent, b.Parent = Vector3.new(-wide * 0.46, 0.12, 0), Vector3.new(wide * 0.46, 0.12, 0), p, p
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1, trail.Lifetime, trail.MinLength = a, b, 2.4, 1
	trail.Color, trail.LightInfluence = ColorSequence.new(WHITE), 0.7
	trail.Transparency, trail.WidthScale = numbers(0.05, 0.4, 0.75, 1), numbers(0.75, 1.15, 1.7)
	trail.Texture, trail.TextureMode, trail.TextureLength = SMOKE, Enum.TextureMode.Static, wide * 0.55
	trail.Enabled, trail.Parent = false, p
	-- penove bubliny lezi naplocho na hladine (castice kolmo na smer pohybu)
	local foam = Instance.new("ParticleEmitter")
	foam.Texture, foam.Color, foam.LightInfluence = SMOKE, ColorSequence.new(WHITE), 0.7
	foam.Orientation, foam.EmissionDirection = Enum.ParticleOrientation.VelocityPerpendicular, Enum.NormalId.Top
	foam.Speed, foam.SpreadAngle, foam.Lifetime = NumberRange.new(0.05, 0.08), Vector2.zero, NumberRange.new(1.2, 2.2)
	foam.Size, foam.Transparency = numbers(wide * 0.22, wide * 0.5, wide * 0.75), numbers(0.15, 0.5, 1)
	foam.Rotation, foam.RotSpeed, foam.Rate, foam.Parent = NumberRange.new(0, 360), NumberRange.new(-25, 25), 0, p
	local bowL, bowR = Instance.new("Attachment"), Instance.new("Attachment")
	bowL.Parent, bowR.Parent = p, p
	bowL.CFrame = CFrame.new(-wide * 0.3, 0.2, -long * 0.82) * CFrame.Angles(0, 0, 0.6)
	bowR.CFrame = CFrame.new(wide * 0.3, 0.2, -long * 0.82) * CFrame.Angles(0, 0, -0.6)
	local left, right = drops(bowL, 0.8), drops(bowR, 0.8)
	left.Rate, right.Rate = 0, 0
	left.Enabled, right.Enabled = true, true
	local arms = {}
	for i = 1, ARMS do arms[i] = { strip = strip(math.max(long * 0.34, 5) * 1.9, 3, 2, 0.05), start = -10, x = 0, z = 0, dx = 0, dz = 0, turn = CFrame.new() } end
	return { at = p, foam = foam, trail = trail, a = a, b = b, left = left, right = right, arms = arms, next = 0, last = at, dipped = false, wide = wide, long = long }
end
local function dropWake(w: Wake)
	w.at:Destroy()
	for _, arm in w.arms do arm.strip.at:Destroy() end
end
local ARM_LIFE = 1.9
local function stepWake(w: Wake, cf: CFrame, velocity: Vector3, now: number, t: number)
	local flatSpeed = Vector3.new(velocity.X, 0, velocity.Z)
	local speed = flatSpeed.Magnitude
	local look = cf.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.1 then look.Unit else -Vector3.zAxis
	local forward = flatSpeed:Dot(look) > 0
	local stern = cf.Position - look * w.long * 0.42
	local power = math.clamp((speed - 4) / 45, 0, 1)
	move(w.at, CFrame.lookAlong(Vector3.new(stern.X, Y + Waves.height(stern.X, stern.Z, t) + 0.3, stern.Z), look))
	w.trail.Enabled = speed > 5
	w.foam.Rate = if speed > 4 then 7 + power * 16 else 0
	local spray = if forward and speed > 14 then power * 34 else 0
	w.left.Rate, w.right.Rate = spray, spray
	-- prid dopadla do vlny
	local bow = cf.Position + look * w.long * 0.45
	local low = (cf * CFrame.new(0, 0, -w.long * 0.45)).Position.Y - Y - Waves.height(bow.X, bow.Z, t)
	if low < 0.75 and not w.dipped and speed > 22 then
		w.dipped = true
		w.left:Emit(math.floor(5 + power * 10))
		w.right:Emit(math.floor(5 + power * 10))
	elseif low > 1.15 then
		w.dipped = false
	end
	-- ramena brazdy: krajky peny, ktere se od clunu rozjizdeji do stran
	local gap = math.max(w.long * 0.34, 5)
	if speed > 6 and (cf.Position - w.last).Magnitude > gap then
		w.last = cf.Position
		for _, side in { -1, 1 } do
			w.next = w.next % #w.arms + 1
			local arm = w.arms[w.next]
			local out = Vector3.new(-look.Z, 0, look.X) * side
			local from = cf.Position + look * w.long * 0.1 + out * w.wide * 0.5
			arm.start, arm.x, arm.z = now, from.X, from.Z
			arm.dx, arm.dz = out.X * speed * 0.17, out.Z * speed * 0.17
			local along = look - out * 0.42 -- vnejsi strana zaostava, tak vznikne V
			arm.turn = CFrame.Angles(0, math.atan2(-along.X, -along.Z) + math.pi / 2, 0)
			arm.strip.beam.Width0, arm.strip.beam.Width1 = 2 + power * 2.4, 2 + power * 2.4
		end
	end
	for _, arm in w.arms do
		local age = (now - arm.start) / ARM_LIFE
		if age < 1 then
			local x, z = arm.x + arm.dx * age * ARM_LIFE, arm.z + arm.dz * age * ARM_LIFE
			show(arm.strip, 0.1 + age * 0.9)
			move(arm.strip.at, CFrame.new(x, Y + Waves.height(x, z, t) + 0.5, z) * arm.turn)
		elseif arm.start > 0 then
			arm.start = -10
			move(arm.strip.at, HIDDEN)
		end
	end
end
local function stepWakes(center: Vector3, now: number, t: number)
	local seen: { [Instance]: boolean } = {}
	local function track(key: Instance, root: BasePart, velocity: Vector3, wide: number, long: number)
		if (root.Position - center).Magnitude > 260 then return end
		seen[key] = true
		local w = wakes[key]
		if not w then
			w = makeWake(wide, long, root.Position)
			wakes[key] = w
		end
		stepWake(w, root.CFrame, velocity, now, t)
	end
	local boats = workspace:FindFirstChild("Boats")
	if boats then
		for _, boat in boats:GetChildren() do
			local root = boat:FindFirstChild("Root") :: BasePart?
			local tier = boat:GetAttribute("Tier") :: number?
			if root and tier then
				local size = Config.BOATS[tier].size
				track(boat, root, root.AssemblyLinearVelocity, size.X, size.Z)
			end
		end
	end
	local bosses = workspace:FindFirstChild("Bosses")
	if bosses then
		for _, boss in bosses:GetChildren() do
			local root = boss:FindFirstChild("Root") :: BasePart?
			if root and root:GetAttribute("Mode") == "chase" then
				local z = Config.ZONES[root:GetAttribute("Zone") :: number]
				track(boss, root, root.CFrame.LookVector * z.chase, 16, 18)
			end
		end
	end
	for key, w in wakes do
		if not seen[key] then
			dropWake(w)
			wakes[key] = nil
		end
	end
end

-- ===== Hrac ve vode =====
local wet, nextRing = false, 0
local function stepSwimmer(root: BasePart, humanoid: Humanoid, now: number)
	local inside = humanoid:GetState() == Enum.HumanoidStateType.Swimming and root.Position.Y < Y + 2.5
	if inside and not wet then
		Water.splash(root.Position.X, root.Position.Z, math.clamp(-root.AssemblyLinearVelocity.Y / 22, 0.5, 1.4))
		nextRing = now + 0.8
	elseif inside and now > nextRing and root.Position.Y > Y - 4 and root.AssemblyLinearVelocity.Magnitude > 4 then
		nextRing = now + 0.75
		Water.splash(root.Position.X, root.Position.Z, 0.35)
	end
	wet = inside
end

-- ===== Rybky obcas vyskoci z vody =====
local fish = Instance.new("Model")
do
	local function bit(size: Vector3, cf: CFrame, color: Color3, ball: boolean)
		local p = Instance.new("Part")
		p.Size, p.CFrame, p.Color, p.Material, p.Anchored = size, cf, color, Enum.Material.SmoothPlastic, true
		p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
		if ball then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, p
		end
		p.Parent = fish
		return p
	end
	fish.PrimaryPart = bit(Vector3.new(0.9, 1.3, 2.8), CFrame.new(), Color3.fromRGB(255, 150, 80), true)
	bit(Vector3.new(0.7, 0.9, 2.2), CFrame.new(0, -0.28, -0.1), Color3.fromRGB(255, 236, 200), true)
	for _, k in { -1, 1 } do
		bit(Vector3.new(0.2, 0.55, 1.2), CFrame.new(0, k * 0.4, 1.6) * CFrame.Angles(k * 0.7, 0, 0), Color3.fromRGB(240, 100, 74), false)
		bit(Vector3.new(0.3, 0.34, 0.34), CFrame.new(k * 0.36, 0.2, -0.85), Color3.fromRGB(27, 48, 66), true)
	end
	bit(Vector3.new(0.18, 0.7, 1), CFrame.new(0, 0.7, 0.1) * CFrame.Angles(0.5, 0, 0), Color3.fromRGB(240, 100, 74), false)
	fish.Name = "JumpingFish"
	fish:PivotTo(HIDDEN)
	fish.Parent = folder
end
local jump = { start = 0, from = Vector3.zero, way = Vector3.xAxis, active = false }
local nextJump = 0
local random = Random.new()
local function stepFish(center: Vector3, now: number)
	if jump.active then
		local k = (now - jump.start) / 1.05
		if k >= 1 then
			jump.active = false
			fish:PivotTo(HIDDEN)
			local to = jump.from + jump.way * 11
			Water.splash(to.X, to.Z, 0.5)
			return
		end
		local at = jump.from + jump.way * 11 * k + Vector3.new(0, math.sin(k * math.pi) * 5.5 - 0.8, 0)
		fish:PivotTo(CFrame.lookAlong(at, jump.way) * CFrame.Angles(math.cos(k * math.pi) * 1.1, 0, 0))
	elseif now > nextJump then
		nextJump = now + random:NextNumber(5, 11)
		local camera = workspace.CurrentCamera
		local look = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
		if look.Magnitude < 0.1 then return end
		local at = center + (CFrame.Angles(0, random:NextNumber(-0.6, 0.6), 0) * look.Unit) * random:NextNumber(35, 80)
		local radius = math.sqrt(at.X ^ 2 + at.Z ^ 2)
		if radius < 235 or not open(at.X, at.Z) then return end
		local angle = random:NextNumber(0, 6.28)
		jump.active, jump.start = true, now
		jump.from, jump.way = Vector3.new(at.X, Y, at.Z), Vector3.new(math.cos(angle), 0, math.sin(angle))
		Water.splash(at.X, at.Z, 0.4)
	end
end

function Water.start()
	local scenery = workspace:WaitForChild("Scenery")
	local foam = scenery:WaitForChild("Foam")
	local function addLace(p: Instance)
		if p:IsA("BasePart") then
			table.insert(laces, { part = p, home = p.CFrame, center = p:GetAttribute("Center") :: Vector3, shore = p.Name == "Shore", turn = #laces * 1.3 })
		end
	end
	foam.ChildAdded:Connect(addLace)
	for _, p in foam:GetChildren() do addLace(p) end
	foam.ChildRemoved:Connect(function(p)
		for i, l in laces do if l.part == p then table.remove(laces, i) break end end
	end)
	CollectionService:GetInstanceRemovedSignal("Float"):Connect(function(item)
		for i, f in floats do if f.item == item then table.remove(floats, i) break end end
	end)
	CollectionService:GetInstanceAddedSignal("Float"):Connect(addFloat)
	for _, item in CollectionService:GetTagged("Float") do addFloat(item) end
	local nextScan, cost, even = 0, 0, false
	RunService.Heartbeat:Connect(function()
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid then return end
		local now, t, center = os.clock(), Waves.now(), root.Position
		if now >= nextScan then
			nextScan = now + 0.3
			folder:SetAttribute("Ms", cost) -- kolik milisekund stoji voda jeden snimek, pro testy
			local reach = if touch then 170 else 260
			table.clear(rocks)
			for _, rock in MapData.rocks do
				if (rock.position - center).Magnitude < REACH + 60 then table.insert(rocks, rock) end
			end
			for _, f in floats do f.near = (f.x - center.X) ^ 2 + (f.z - center.Z) ^ 2 < reach * reach end
		end
		stepCrests(center, t)
		even = not even
		if even or not touch then stepShore(center, t) end -- na telefonu pobrezi a boje ob snimek
		if not even or not touch then stepFloats(t) end
		stepWakes(center, now, t)
		stepSwimmer(root, humanoid, now)
		stepFish(center, now)
		stepSplashes(now, t)
		workspace:BulkMoveTo(moved, frames, Enum.BulkMoveMode.FireCFrameChanged)
		table.clear(moved)
		table.clear(frames)
		cost += ((os.clock() - now) * 1000 - cost) * 0.05
	end)
end

return Water
