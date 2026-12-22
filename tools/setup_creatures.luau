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
}
local RS = game:GetService("ReplicatedStorage")
local folder = RS:FindFirstChild("CreatureModels") or Instance.new("Folder")
folder.Name = "CreatureModels"
folder.Parent = RS
for slot, info in CREATURES do
	local found = workspace:FindFirstChild(slot, true)
	local mesh = found and (found:IsA("MeshPart") and found or found:FindFirstChildWhichIsA("MeshPart", true))
	if not mesh then
		warn("Missing import:", slot)
		continue
	end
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
