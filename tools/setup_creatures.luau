-- Spousti tools/place_models.py po vlozeni modelu do Workspace.
-- Finds each imported mesh by its slot name in Workspace, sets size, pivot (waterline)
-- and PrimaryPart, then moves it to ReplicatedStorage.CreatureModels as a Model.
local CREATURES = {
	z1_r1 = { name = "Lilyshell", size = Vector3.new(3.764, 1.992, 4.0), center = Vector3.new(-0.071, 0.932, 0.243) },
	z1_r2 = { name = "Captain Otter", size = Vector3.new(4.19, 4.3, 3.209), center = Vector3.new(0.074, 1.938, 0.059) },
	z1_r4 = { name = "Wavetail Fox", size = Vector3.new(5.2, 4.732, 3.589), center = Vector3.new(0.28, 2.422, 0.11) },
	z1_r5 = { name = "Island Whale", size = Vector3.new(4.854, 4.959, 5.7), center = Vector3.new(0.002, 2.115, 0.255) },
	z2_r1 = { name = "Bubblepuff", size = Vector3.new(3.931, 3.054, 4.0), center = Vector3.new(0.004, 1.454, 0.273) },
	z2_r2 = { name = "Coralotl", size = Vector3.new(4.3, 3.049, 4.154), center = Vector3.new(0.222, 1.609, 0.032) },
	z2_r3 = { name = "Pearl Mermaid", size = Vector3.new(4.8, 3.384, 3.157), center = Vector3.new(0.0, 1.775, 0.272) },
	z2_r5 = { name = "Coral Stag", size = Vector3.new(3.214, 5.7, 4.927), center = Vector3.new(0.0, 2.815, 0.146) },
	z3_r1 = { name = "Cloud Duckling", size = Vector3.new(3.702, 3.126, 4.0), center = Vector3.new(0.0, 1.453, 0.043) },
	z3_r2 = { name = "Lighthouse Crab", size = Vector3.new(4.3, 3.714, 3.259), center = Vector3.new(-0.064, 1.794, 0.078) },
	z3_r3 = { name = "Lantern Jelly", size = Vector3.new(3.486, 4.8, 3.451), center = Vector3.new(0.0, 2.521, -0.036) },
	z3_r4 = { name = "Mushroom Wizard", size = Vector3.new(4.052, 5.2, 4.05), center = Vector3.new(0.106, 1.858, 0.089) },
	z4_r3 = { name = "Crystal Narwhal", size = Vector3.new(3.573, 3.374, 4.8), center = Vector3.new(-0.088, 1.614, -0.153) },
	z4_r4 = { name = "Galaxy Manta", size = Vector3.new(5.2, 2.835, 4.339), center = Vector3.new(0.174, 1.922, 0.343) },
	z4_r6 = { name = "Aurora Dragon", size = Vector3.new(5.149, 6.0, 3.906), center = Vector3.new(0.033, 1.937, -0.122) },
	z1_r3 = { name = "Reedwing Heron", size = Vector3.new(4.437, 4.8, 4.5), center = Vector3.new(0.0, 2.318, -0.054) },
	z1_r6 = { name = "Dreamscale Koi", size = Vector3.new(5.057, 5.339, 6.0), center = Vector3.new(0.0, 2.303, 0.141) },
	z2_r4 = { name = "Sir Seahorse", size = Vector3.new(3.836, 5.2, 2.852), center = Vector3.new(-0.354, 2.575, -0.009) },
	z2_r6 = { name = "Opal Nautilus", size = Vector3.new(5.298, 6.0, 5.412), center = Vector3.new(0.046, 3.1, 0.339) },
	z3_r5 = { name = "Moonmist Wolf", size = Vector3.new(3.411, 4.351, 5.7), center = Vector3.new(0.018, 2.082, 0.197) },
	z3_r6 = { name = "Lunar Moth", size = Vector3.new(6.0, 5.612, 1.988), center = Vector3.new(0.0, 2.912, 0.172) },
	z4_r1 = { name = "Twinkle Starfish", size = Vector3.new(4.0, 3.874, 1.426), center = Vector3.new(0.049, 1.836, -0.114) },
	z4_r2 = { name = "Astro Hamster", size = Vector3.new(3.59, 4.3, 3.614), center = Vector3.new(-0.107, 1.948, 0.023) },
	z4_r5 = { name = "Comet Pegasus", size = Vector3.new(5.7, 4.21, 5.238), center = Vector3.new(0.0, 2.008, 0.404) },
	boss_z1 = { name = "King Croak", size = Vector3.new(12.0, 9.542, 10.775), center = Vector3.new(-0.076, 4.707, -0.048) },
	boss_z2 = { name = "Captain Inky", size = Vector3.new(12.0, 11.597, 10.859), center = Vector3.new(0.405, 5.391, 0.319) },
	boss_z3 = { name = "Lanternjaw", size = Vector3.new(10.976, 9.001, 12.0), center = Vector3.new(0.001, 4.273, 1.067) },
	boss_z4 = { name = "Cosmo Shark", size = Vector3.new(9.634, 7.299, 12.0), center = Vector3.new(0.011, 3.143, 2.057) },
	z5_r1 = { name = "Cinder Snail", size = Vector3.new(3.107, 4.0, 3.91), center = Vector3.new(0.153, 1.965, -0.195) },
	z5_r2 = { name = "Ember Newt", size = Vector3.new(3.432, 2.746, 4.3), center = Vector3.new(0.009, 1.396, 0.074) },
	z5_r3 = { name = "Volcano Tortoise", size = Vector3.new(3.775, 4.8, 4.531), center = Vector3.new(-0.154, 2.251, -0.221) },
	z5_r4 = { name = "Magma Ram", size = Vector3.new(4.06, 5.2, 5.113), center = Vector3.new(-0.113, 2.631, -0.249) },
	z5_r5 = { name = "Obsidian Rhino", size = Vector3.new(4.35, 4.119, 5.7), center = Vector3.new(-0.211, 1.988, 0.135) },
	z5_r6 = { name = "Sunfire Lion", size = Vector3.new(5.137, 6.0, 5.293), center = Vector3.new(-0.042, 3.002, 0.008) },
	boss_z5 = { name = "Baron Magma", size = Vector3.new(11.204, 13.0, 8.443), center = Vector3.new(0.427, 5.552, 0.271) },
	z6_r1 = { name = "Snowball Seal", size = Vector3.new(2.899, 2.825, 4.0), center = Vector3.new(0.029, 1.278, 0.299) },
	z6_r2 = { name = "Mitten Penguin", size = Vector3.new(4.034, 4.3, 2.896), center = Vector3.new(-0.102, 2.141, -0.059) },
	z6_r3 = { name = "Frost Owl", size = Vector3.new(4.8, 2.679, 1.967), center = Vector3.new(0.0, 1.342, 0.175) },
	z6_r4 = { name = "Crystal Mammoth", size = Vector3.new(2.705, 3.723, 5.2), center = Vector3.new(0.003, 1.721, 0.061) },
	z6_r5 = { name = "Northlight Bear", size = Vector3.new(4.298, 3.987, 5.7), center = Vector3.new(0.07, 1.944, 0.387) },
	z6_r6 = { name = "Winter Swan", size = Vector3.new(6.0, 3.706, 3.645), center = Vector3.new(0.081, 1.765, 0.036) },
	boss_z6 = { name = "Yeti Brr", size = Vector3.new(12.45, 13.0, 7.72), center = Vector3.new(-0.018, 6.228, 0.266) },
	z7_r1 = { name = "Sparky Eel", size = Vector3.new(4.0, 3.579, 2.062), center = Vector3.new(0.065, 1.12, -0.121) },
	z7_r2 = { name = "Thunder Lamb", size = Vector3.new(3.274, 4.3, 4.089), center = Vector3.new(0.043, 1.993, 0.287) },
	z7_r3 = { name = "Wind Sprite", size = Vector3.new(3.791, 4.8, 3.081), center = Vector3.new(-0.194, 2.309, 0.061) },
	z7_r4 = { name = "Thunder Tiger", size = Vector3.new(4.014, 4.813, 5.2), center = Vector3.new(0.017, 2.348, 0.086) },
	z7_r5 = { name = "Storm Eagle", size = Vector3.new(5.7, 4.203, 2.866), center = Vector3.new(0.096, 1.675, 0.062) },
	z7_r6 = { name = "Tempest Kirin", size = Vector3.new(5.472, 6.0, 5.091), center = Vector3.new(0.051, 2.973, -0.002) },
	boss_z7 = { name = "Old Tempest", size = Vector3.new(12.347, 13.0, 9.059), center = Vector3.new(-0.317, 6.085, -0.571) },
	pet1a = { name = "Clover Bunny", size = Vector3.new(1.68, 3.0, 2.169), center = Vector3.new(-0.001, 1.483, 0.187) },
	pet1b = { name = "Pebble Hedgehog", size = Vector3.new(2.297, 1.938, 3.0), center = Vector3.new(-0.024, 0.96, 0.027) },
	pet2a = { name = "Acorn Squirrel", size = Vector3.new(3.2, 2.994, 2.566), center = Vector3.new(-0.059, 1.492, 0.296) },
	pet2b = { name = "Berry Panda", size = Vector3.new(3.2, 3.046, 2.837), center = Vector3.new(-0.403, 1.508, 0.348) },
	pet3a = { name = "Honey Bear", size = Vector3.new(3.5, 3.124, 2.578), center = Vector3.new(-0.0, 1.561, -0.165) },
	pet3b = { name = "Frost Kitten", size = Vector3.new(2.926, 3.5, 3.297), center = Vector3.new(-0.142, 1.754, -0.002) },
	pet4a = { name = "Blossom Unicorn", size = Vector3.new(3.496, 3.8, 3.799), center = Vector3.new(-0.22, 1.9, 0.153) },
	pet4b = { name = "Ember Dragon", size = Vector3.new(3.8, 3.119, 2.576), center = Vector3.new(0.005, 1.524, 0.137) },
	pet5 = { name = "Golden Griffin", size = Vector3.new(4.2, 2.459, 2.671), center = Vector3.new(0.062, 1.231, 0.002) },
	pet6 = { name = "Rainbow Phoenix", size = Vector3.new(4.5, 3.597, 2.317), center = Vector3.new(0.118, 1.795, -0.114) },
}
local RS = game:GetService("ReplicatedStorage")
local function library(name)
	local folder = RS:FindFirstChild(name) or Instance.new("Folder")
	folder.Name = name
	folder.Parent = RS
	return folder
end
-- nahrane modely prijdou jako balicky; odpojit hned, jinak Studio pri kazde zmene vyhodi okno o balickach
for _, d in workspace:GetDescendants() do if d:IsA("PackageLink") then d:Destroy() end end
for slot, info in CREATURES do
	local found = workspace:FindFirstChild(slot, true)
	local mesh = found and (found:IsA("MeshPart") and found or found:FindFirstChildWhichIsA("MeshPart", true))
	if not mesh then continue end -- tenhle se ted nevkladal
	local folder = library(if slot:match("^boss") then "BossModels" elseif slot:match("^pet") then "PetKit" else "CreatureModels")
	local model = Instance.new("Model")
	model.Name = slot
	model:SetAttribute("DisplayName", info.name)
	mesh.Name = "Body"
	mesh.Size = info.size
	mesh.CFrame = CFrame.Angles(0, math.pi, 0) * CFrame.new(info.center) -- soubor ma celo k +Z, hra k -Z
	mesh.PivotOffset = mesh.CFrame:Inverse() -- pivot sits on the waterline, front is -Z
	mesh.Anchored = true
	mesh.CanCollide = false
	mesh.CastShadow = false
	mesh.CanQuery, mesh.CanTouch = false, false
	mesh.Color, mesh.Material = Color3.new(1, 1, 1), Enum.Material.SmoothPlastic
	mesh.Parent = model
	model.PrimaryPart = mesh
	if found ~= mesh then found:Destroy() end
	local old = folder:FindFirstChild(slot)
	if old then old:Destroy() end
	model.Parent = folder
	print("Ready:", slot, info.name)
end

-- Mazlicci z vajicek: 10 modelu na 24 mist. V prvnich dvou vajickach jsou puvodni barvy, v dalsich vlastni nadech.
local kit = RS:FindFirstChild("PetKit") or game:GetService("ServerStorage"):FindFirstChild("PetKit")
if kit then
	local C = Color3.fromRGB
	local BIRD = { false, C(255, 120, 150), C(140, 110, 255), C(90, 190, 255), C(255, 110, 50), C(120, 235, 255), C(255, 225, 90) } -- duhovy fenix potrebuje silnejsi nadech
	local TINT = { false, C(255, 176, 160), C(176, 160, 255), C(150, 172, 255), C(255, 150, 96), C(170, 222, 255), C(196, 150, 255) }
	local pets = library("PetModels")
	pets:ClearAllChildren()
	for egg = 1, #TINT do
		for rarity = 1, 6 do
			local source = kit:FindFirstChild("pet" .. rarity .. (if rarity > 4 then "" elseif egg % 2 == 1 then "a" else "b"))
			if not source then continue end
			local model = source:Clone()
			model.Name = "e" .. egg .. "_r" .. rarity
			local body = model.PrimaryPart
			local tint = if egg == 2 and rarity < 5 then false elseif rarity == 6 then BIRD[egg] else TINT[egg]
			if tint then
				local coat = body:FindFirstChildOfClass("SurfaceAppearance") or Instance.new("SurfaceAppearance")
				if body.TextureID ~= "" then coat.ColorMap = body.TextureID end
				coat.Color = tint
				coat.Parent = body
			end
			if egg >= 4 then
				local stars = Instance.new("ParticleEmitter")
				stars.Texture, stars.Rate, stars.Lifetime, stars.Speed = "rbxasset://textures/particles/sparkles_main.dds", 3, NumberRange.new(0.8, 1.4), NumberRange.new(0.3, 0.8)
				stars.Size, stars.LightEmission, stars.Color = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) }), 1, ColorSequence.new(if egg == 5 then C(255, 130, 50) elseif egg == 6 then C(190, 236, 255) elseif egg == 7 then C(255, 226, 90) else C(255, 232, 150))
				stars.Parent = body
			end
			model.Parent = pets
		end
	end
	kit.Parent = game:GetService("ServerStorage")
end
