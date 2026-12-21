--!strict
-- Vsechny zvuky hry. Cisla zvuku a hlasitosti jsou v Config.SOUNDS.
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Sounds = {}
local made: { [string]: Sound } = {}
local playing: string? = nil

local folder = Instance.new("Folder")
folder.Name = "GameSounds"
folder.Parent = SoundService
for name, info in Config.SOUNDS do
	local sound = Instance.new("Sound")
	sound.Name, sound.SoundId, sound.Volume, sound.Looped = name, "rbxassetid://" .. info.id, info.volume, info.loop == true
	sound.Parent = folder
	made[name] = sound
end

function Sounds.play(name: string, speed: number?)
	local sound = made[name]
	if not sound then return end
	sound.PlaybackSpeed = speed or 1
	sound.TimePosition = 0
	sound:Play()
	local limit = Config.SOUNDS[name].cut
	if limit then
		task.delay(limit, function()
			if sound.TimePosition >= limit - 0.1 then sound:Stop() end
		end)
	end
end

-- Hudba se plynule prolne, nikdy nehraji dve najednou.
function Sounds.music(name: string)
	if playing == name then return end
	local old = playing and made[playing]
	playing = name
	if old then
		TweenService:Create(old, TweenInfo.new(0.8), { Volume = 0 }):Play()
		task.delay(0.9, function()
			if playing ~= old.Name then old:Pause() end
		end)
	end
	local new = made[name]
	new.Volume = 0
	if name == "chase" then new.TimePosition = 0 end
	if new.IsPaused then new:Resume() else new:Play() end
	TweenService:Create(new, TweenInfo.new(0.8), { Volume = Config.SOUNDS[name].volume }):Play()
end

function Sounds.start()
	made.waves:Play()
	made.gulls:Play()
	Sounds.music("calm")
end

return Sounds
