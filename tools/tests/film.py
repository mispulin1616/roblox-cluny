"""Natoci kratke video plavby: rozjezd, zatacky, vlny. python tools/tests/film.py [stupen clunu] [x z]"""
import sys, pathlib, time, json, shutil
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio, SHOTS
tier = int(sys.argv[1]) if len(sys.argv) > 1 else 2
x, z = (sys.argv[2], sys.argv[3]) if len(sys.argv) > 3 else ("410", "-60")
s = Studio()
key = lambda a, k: s.call("user_keyboard_input", datamodel_type="Client", actions=[{"action": a, "key_code": k}])
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestCoins",9000000)', "Server")
    print(s.lua(f'''local A=game.ReplicatedStorage.Remotes.Action local p=game.Players.LocalPlayer for t=2,{tier} do task.wait(.5) A:InvokeServer("buyBoat",t) end
task.wait(1) p.Character:PivotTo(CFrame.new({x},3,{z})*CFrame.Angles(0,math.pi,0)) task.wait(5) local ok,m=A:InvokeServer("boat") task.wait(2) return tostring(ok).." "..tostring(m)''', "Client"))
    print(s.call("video_capture", datamodel_type="Client", is_start=True)); time.sleep(1.5)
    key("keyDown", "W"); time.sleep(5); key("keyDown", "A"); time.sleep(1.3); key("keyUp", "A"); time.sleep(2); key("keyDown", "D"); time.sleep(2.2); key("keyUp", "D"); time.sleep(2.5); key("keyUp", "W"); time.sleep(2)
    r = s.call("video_capture", datamodel_type="Client", is_start=False); print(r)
finally: s.close()
