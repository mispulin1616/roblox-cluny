--!strict
-- Kazdy hrac dostane jednu ze sesti ohrad. Mazlicky v ni kresli az pocitac hrace.
local HttpService = game:GetService("HttpService")
local Pens = {}
local folder = workspace:WaitForChild("Island"):WaitForChild("Pens")
local owned: { [Player]: Model } = {}

local function sign(pen: Model, message: string)
	local label = pen:FindFirstChild("SignText", true)
	if label and label:IsA("TextLabel") then label.Text = message end
end

local function clear(pen: Model)
	pen:SetAttribute("Owner", 0)
	pen:SetAttribute("Pets", "{}")
	sign(pen, "Free Pen")
end

function Pens.assign(player: Player): Model?
	if owned[player] then return owned[player] end
	for i = 1, #folder:GetChildren() do
		local pen = folder:FindFirstChild("Pen" .. i) :: Model?
		if pen and (pen:GetAttribute("Owner") or 0) == 0 then
			pen:SetAttribute("Owner", player.UserId)
			sign(pen, player.DisplayName .. "'s Pen")
			owned[player] = pen
			return pen
		end
	end
	return nil
end

function Pens.show(player: Player, placed: { [string]: number })
	local pen = owned[player]
	if pen then pen:SetAttribute("Pets", HttpService:JSONEncode(placed)) end
end

function Pens.leave(player: Player)
	local pen = owned[player]
	owned[player] = nil
	if pen then clear(pen) end
end

for _, pen in folder:GetChildren() do clear(pen :: Model) end
return Pens
