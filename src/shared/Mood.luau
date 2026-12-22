--!strict
-- Nalada kazde oblasti: denni doba, barva vzduchu, svetla a vody. 0 = domaci ostrov.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Config = require(script.Parent.Config)
local Mood = {}

function Mood.apply(zone: number, seconds: number)
	local z = if zone == 0 then Config.HOME else Config.ZONES[zone]
	local m = z.mood
	local info = TweenInfo.new(seconds)
	local function to(item: Instance?, goal: { [string]: any })
		if not item then return end
		if seconds <= 0 then
			for key, value in goal do (item :: any)[key] = value end
		else
			TweenService:Create(item, info, goal):Play()
		end
	end
	to(Lighting, { ClockTime = z.hour, OutdoorAmbient = m.light, Ambient = m.light:Lerp(Color3.new(), 0.25) })
	to(Lighting:FindFirstChildOfClass("Atmosphere"), { Color = m.air, Decay = m.glow, Haze = m.haze, Density = m.fog })
	to(workspace.Terrain, { WaterColor = m.water, WaterWaveSize = math.min(0.7 + z.swell * 0.5, 1), WaterWaveSpeed = 15, WaterReflectance = 1, WaterTransparency = 0.8 })
	to(workspace.Terrain:FindFirstChildOfClass("Clouds"), { Color = m.clouds, Cover = (m :: any).cover or 0.56 })
end

return Mood
