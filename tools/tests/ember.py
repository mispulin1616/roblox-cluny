"""Pohledy na Ember Bay. python tools/tests/ember.py"""
import sys, pathlib, time, math
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s = Studio()
X, Z = math.cos(math.radians(62)) * 1830, math.sin(math.radians(62)) * 1830
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    rocks = s.lua('local S=game.ReplicatedStorage.Shared:Clone() local o={} for _,r in require(S.MapData).rocks do if r.zone==5 and r.radius<40 then o[#o+1]=math.floor(r.position.X).." "..math.floor(r.position.Z).." "..math.floor(r.radius) end end return table.concat(o,"\\n")', "Client")
    rocks = [tuple(map(int, l.split())) for l in rocks.splitlines()]
    print(len(rocks), rocks[:4])
    def go(name, x, z, cam):
        s.lua(f"local c=game.Players.LocalPlayer.Character c:PivotTo(CFrame.new({x},8,{z})) task.wait(7)", "Client"); s.shot(name, cam)
    k = 1 - 150 / 1830
    go("ember_sopka", X * k, Z * k, (X * k, 14, Z * k, X, 34, Z))
    s.shot("ember_blizko", (X - 95, 40, Z - 60, X, 45, Z))
    for i in range(4):
        x, z, r = rocks[i]; d = math.hypot(x, z); q = 1 + (r + 45) * (1 if d < 1830 else -1) / d
        if i == 2: q = 1 - (r + 40) / d
        go(f"ember_{i}", x * q, z * q, (x * q + 12, 14, z * q, x, r * .5, z))
    go("ember_sopka", X * k, Z * k, (X * k, 14, Z * k, X, 34, Z))
    for n, (hour, air, glow, haze, fog, light, water) in enumerate([
        (17.3, (255,150,120), (255,110,120), 2, .34, (206,148,150), (52,44,104)),
        (17.0, (255,170,130), (255,120,90), 1.4, .3, (206,150,146), (60,40,96)),
        (17.5, (255,130,120), (200,70,110), 2.4, .3, (206,140,150), (44,40,96)),
        (16.8, (255,160,120), (255,90,60), 5, .32, (210,150,140), (40,52,104))] if "nalady" in sys.argv else []):
        c = lambda v: "Color3.fromRGB(%d,%d,%d)" % v
        s.lua(f"local L=game.Lighting L.ClockTime={hour} L.OutdoorAmbient={c(light)} local a=L:FindFirstChildOfClass('Atmosphere') a.Color={c(air)} a.Decay={c(glow)} a.Haze={haze} a.Density={fog} workspace.Terrain.WaterColor={c(water)} task.wait(1)", "Client")
        s.shot(f"nalada_{n}", (X * k, 14, Z * k, X, 34, Z))
finally: s.call("start_stop_play", is_start=False); s.close()
