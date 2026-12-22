-- postavi vedle sebe vsech pet clunu (nahore bez vylepseni, dole plne vylepsene) k vyfoceni, "clear" je uklidi
local old = workspace:FindFirstChild("Fleet") if old then old:Destroy() end
local S = game.ReplicatedStorage.Shared:Clone()
local B, C, E = require(S.BoatModels), require(S.Config), require(S.Economy)
local f = Instance.new("Folder") f.Name = "Fleet" f.Parent = workspace
local out = {}
for full = 0, 1 do for t = 1, #C.BOATS do
	local m = B.build(t, E.fits(t, if full == 1 then { motor = 3, basket = 3, net = 2, turbo = 2, radar = 2, magnet = 2, shield = 2, twin = 2 } else {}))
	m:PivotTo(CFrame.new(({ 0, 20, 42, 68, 100, 136, 174 })[t] - 50, 1.2, -440 - full * 70) * CFrame.Angles(0, -0.55, 0)) m.Parent = f
	table.insert(out, #m:GetDescendants() // 2)
end end
return "dilku asi " .. table.concat(out, " ")
