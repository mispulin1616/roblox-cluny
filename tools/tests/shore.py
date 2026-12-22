"""Pena na plazi a u skal, hrac stoji na miste. python tools/tests/shore.py"""
import sys, pathlib, time
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s = Studio()
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    s.lua('game.Players.LocalPlayer.Character:PivotTo(CFrame.new(150,8,95)) task.wait(4)', "Client")
    s.shot("breh_1", (170, 13, 150, 185, 0, 60)); s.shot("breh_2", (212, 18, 110, 172, 0, 60))
    s.lua('local r=require(game.ReplicatedStorage.Shared.MapData).rocks[3].position local c=game.Players.LocalPlayer.Character c:PivotTo(CFrame.new(r+Vector3.new(0,32,0))) task.wait(4)', "Client")
    r = [float(v) for v in s.lua('local r=require(game.ReplicatedStorage.Shared.MapData).rocks[3].position return r.X..","..r.Z', "Client").split(",")]
    s.shot("skala_1", (r[0] + 38, 14, r[1] + 26, r[0], 1, r[1])); s.shot("skala_2", (r[0] - 20, 40, r[1] + 40, r[0], 0, r[1]))
finally: s.close()
