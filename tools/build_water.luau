-- Voda okolo pevnych veci: melcina kolem ostrova, pena u brehu a u skal.
-- Spousti se po build_world.luau, da se poustet opakovane. Pohyb peny a stopy za cluny dela src/client/Water.luau.
local RS = game:GetService("ReplicatedStorage")
local Fresh = RS.Shared:Clone()
local MapData = require(Fresh.MapData)
local V, CF, M = Vector3.new, CFrame.new, Enum.Material
local T, WHITE = workspace.Terrain, Color3.fromRGB(246, 253, 255)
for r = 262, 198, -8 do -- svazujici se dno: u brehu je videt pisek, dal voda tmavne
	local top = -15 + (262 - r) / 64 * 11
	T:FillCylinder(CF(0, (top - 20) / 2, 0), top + 20, r, M.Sand)
	task.wait()
end
local o = RS:FindFirstChild("WaterKit") if o then o:Destroy() end
local old = workspace.Scenery:FindFirstChild("Foam") if old then old:Destroy() end
local foam = Instance.new("Folder") foam.Name = "Foam" foam.Parent = workspace.Scenery

-- okraj pevniny na hladine: paprsek z more smerem ke stredu
local rule = RaycastParams.new() rule.FilterType, rule.FilterDescendantsInstances, rule.IgnoreWater = Enum.RaycastFilterType.Include, { T }, true
local function edge(center, angle, far)
	local out = V(math.cos(angle), 0, math.sin(angle))
	local hit = workspace:Raycast(center + out * far + V(0, 0.15, 0), -out * far, rule)
	return if hit then (hit.Position - center).Magnitude else nil
end
-- mekky pas peny podel okraje: ohnute pruhy (Beam), textura po nich sama pomalu putuje
local function numbers(list) local keys = {} for i, v in list do keys[i] = NumberSequenceKeypoint.new((i - 1) / (#list - 1), v) end return NumberSequence.new(keys) end
local made = 0
local function lace(name, center, far, from, to, count, rng, closed, hidden)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Transparency, p.Anchored = name, V(0.2, 0.2, 0.2), CF(center + V(0, 0.8, 0)), 1, true
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	local spots = {}
	for i = 0, count do
		local a = from + (to - from) * i / count
		local r = edge(center, a, far)
		if r and hidden then -- skaly v rade: kde se dotykaji, pena byt nema
			local x, z = center.X + math.cos(a) * (r + 2), center.Z + math.sin(a) * (r + 2)
			for _, other in hidden do if (V(x, 0, z) - other).Magnitude < 15 then r = nil break end end
		end
		if r then spots[#spots + 1] = { a = a, r = r } end
	end
	if closed and #spots > 2 then spots[#spots].r = spots[1].r end
	for i = 1, #spots - 1 do
		local s, e = spots[i], spots[i + 1]
		if (e.a - s.a) > (to - from) / count * 1.5 then continue end
		for layer = 0, if hidden then 0 else 1 do -- uzky jasny okraj a siroka slaba pena za nim
			local over = (e.a - s.a) * 0.18 -- pruhy se prekryvaji, aby nebyly videt spoje
			local function spot(q, turn)
				local at = Instance.new("Attachment")
				local r = q.r + 1.2 + layer * 2.6
				local x, z = math.cos(q.a + turn), math.sin(q.a + turn)
				-- osa X pruhu miri podel brehu
				at.CFrame = CFrame.fromMatrix(V(x * r, -layer * 0.08, z * r), V(-z, 0, x), V(x, 0, z)) -- sirka pruhu je podel osy Y, ta musi lezet
				at.Parent = p
				return at
			end
			local b = Instance.new("Beam")
			b.Attachment0, b.Attachment1 = spot(s, -over), spot(e, over)
			local long = (b.Attachment0.Position - b.Attachment1.Position).Magnitude
			b.CurveSize0, b.CurveSize1, b.Segments = long * 0.33, long * 0.33, 4
			b.Width0, b.Width1 = 4 + layer * 4 + rng:NextNumber(0, 1.4), 4 + layer * 4 + rng:NextNumber(0, 1.4)
			b.FaceCamera, b.Texture, b.TextureMode = false, "rbxasset://textures/particles/smoke_main.dds", Enum.TextureMode.Wrap
			b.TextureLength, b.TextureSpeed = 5.5 + layer * 4.5, (if layer == 0 then 0.05 else -0.035)
			b.Color, b.LightInfluence, b.LightEmission, b.Transparency = ColorSequence.new(WHITE), 0.7, 0.2, numbers(if layer == 0 then { 0.4, 0, 0, 0.4 } else { 0.8, 0.45, 0.45, 0.8 })
			b.Parent = p
			made += 1
		end
	end
	p:SetAttribute("Center", center)
	p.Parent = foam
end
local rng = Random.new(3)
for k = 0, 11 do
	lace("Shore", V(0, 0, 0), 240, k * math.pi / 6, (k + 1) * math.pi / 6, 7, rng, false)
	task.wait()
end
for i, rock in MapData.rocks do
	local near = nil
	if rock.kind then
		near = {}
		for _, other in MapData.rocks do if other ~= rock and (other.position - rock.position).Magnitude < 60 then near[#near + 1] = other.position end end
	end
	lace("Rock", V(rock.position.X, 0, rock.position.Z), rock.radius * 2 + 12, 0, math.pi * 2, if near then 11 else 14, rng, near == nil, near)
	if i % 4 == 0 then task.wait() end
end
return `pena {#foam:GetChildren()} mist, pruhu {made}`
