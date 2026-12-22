-- Kde ve hre zustaly balicky (PackageLink) a jestli modely sedi. Nic nemeni.
local o = {}
for _, s in { workspace, game.ReplicatedStorage, game.ServerStorage, game.ServerScriptService, game.StarterPlayer, game.StarterGui, game.Lighting } do
	for _, d in s:GetDescendants() do if d:IsA("PackageLink") then o[#o + 1] = d:GetFullName() .. " auto=" .. tostring(d.AutoUpdate) end end
end
local out = { "balicku " .. #o, table.concat(o, "\n", 1, math.min(#o, 40)) }
for _, n in { "CreatureModels", "BossModels", "PetModels" } do
	local f = game.ReplicatedStorage:FindFirstChild(n)
	local bad = 0
	for _, m in f:GetChildren() do local b = m.PrimaryPart if not b or b.TextureID == "" or b.PivotOffset == CFrame.identity then bad += 1 end end
	out[#out + 1] = n .. " " .. #f:GetChildren() .. " spatne " .. bad
end
return table.concat(out, "\n")
