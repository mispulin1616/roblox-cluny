"""Rodinna fotka zviratek a bosse jednoho more primo na vode. python tools/tests/family.py [more]"""
import sys, pathlib, time, math
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
z = int(sys.argv[1]) if len(sys.argv) > 1 else 5
s = Studio()
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    r = s.lua(f'''local Z=require(game.ReplicatedStorage.Shared:Clone().Config).ZONES[{z}] local a=math.rad((Z.island and Z.island.angle or 40)) local R=(Z.inner+Z.outer)/2+(Z.island and 105 or 0)
local at=Vector3.new(math.cos(a)*R,0,math.sin(a)*R) local out=at.Unit local side=out:Cross(Vector3.yAxis)
local c=game.Players.LocalPlayer.Character c:PivotTo(CFrame.new(at+out*34+Vector3.new(0,6,0))) task.wait(8)
for _,m in workspace.MyCreatures:GetChildren() do if m:IsA("Model") and (m:GetPivot().Position-at).Magnitude<70 then m:Destroy() end end
local cam=at+out*26+Vector3.new(0,9,0)
local function put(f,n,p) local m=game.ReplicatedStorage[f][n]:Clone() m:PivotTo(CFrame.lookAt(p,Vector3.new(cam.X,p.Y,cam.Z))) m.Parent=workspace end
for i=1,6 do put("CreatureModels","z{z}_r"..i,at+side*((i-3.5)*6.4)+out*(6-math.abs(i-3.5)*1.4)+Vector3.new(0,.4,0)) end
put("BossModels","boss_z{z}",at-out*9+Vector3.new(0,.5,0)) task.wait(12)
local l=at-out*4+Vector3.new(0,5,0) return table.concat({{cam.X,cam.Y,cam.Z,l.X,l.Y,l.Z}}," ")''', "Client")
    print(r); s.shot(f"rodina_{z}", tuple(map(float, r.split())))
finally: s.call("start_stop_play", is_start=False); s.close()
