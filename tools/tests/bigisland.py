"""Pohledy na jedno more s velkym ostrovem a na cluny u nej. python tools/tests/bigisland.py 6 [clun]"""
import sys, pathlib, time, math
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
N = int(sys.argv[1]) if len(sys.argv) > 1 else 6
s = Studio()
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    out = s.lua(f'local S=game.ReplicatedStorage.Shared:Clone() local o={{}} for _,r in require(S.MapData).rocks do if r.zone=={N} then o[#o+1]=math.floor(r.position.X).." "..math.floor(r.position.Z).." "..math.floor(r.radius) end end return table.concat(o,"\\n")', "Client")
    rocks = [tuple(map(int, l.split())) for l in out.splitlines()]
    X, Z, big = max(rocks, key=lambda r: r[2]); D = math.hypot(X, Z); rocks = [r for r in rocks if r[2] < 40]
    print(len(rocks))
    def go(name, x, z, cam, wait=8):
        s.lua(f"local c=game.Players.LocalPlayer.Character c:PivotTo(CFrame.new({x},8,{z})) task.wait({wait})", "Client"); s.shot(name, cam)
    k = 1 - (big + 90) / D
    go(f"more{N}_ostrov", X * k, Z * k, (X * k, 14, Z * k, X, 34, Z), 6)
    go(f"more{N}_ostrov", X * k, Z * k, (X * k, 14, Z * k, X, 34, Z), 9)
    if "clun" in sys.argv:
        at = (X * k, Z * k)
        r = s.lua(f'''local S=game.ReplicatedStorage.Shared:Clone() local B,C,E=require(S.BoatModels),require(S.Config),require(S.Economy)
for i,b in {{{{}},{{motor=3,basket=4,net=2,turbo=2,radar=2,magnet=2,shield=2,twin=2}}}} do local m=B.build(math.min({N},#C.BOATS),E.fits(math.min({N},#C.BOATS),b)) m:PivotTo(CFrame.lookAt(Vector3.new({at[0]},1.2,{at[1]}),Vector3.zero)*CFrame.new(i*34-51,0,0)*CFrame.Angles(0,if i==1 then -.7 else .8,0)) m.Parent=workspace end
local c=CFrame.lookAt(Vector3.new({at[0]},1.2,{at[1]}),Vector3.zero) local a,b=(c*CFrame.new(0,15,-46)).Position,(c*CFrame.new(0,5,0)).Position task.wait(2) return table.concat({{a.X,a.Y,a.Z,b.X,b.Y,b.Z}}," ")''', "Client")
        s.shot(f"more{N}_cluny", tuple(map(float, r.split())))
    for i in range(4):
        x, z, r = rocks[i]; d = math.hypot(x, z); q = 1 + (r + 42) * (-1 if d > (D - 120) else 1) / d
        go(f"more{N}_{i}", x * q, z * q, (x * q + 12, 14, z * q, x, r * .5, z))
finally: s.call("start_stop_play", is_start=False); s.close()
