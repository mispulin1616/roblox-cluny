"""Slouchnuti pri skoku do vody a barva vody v kazdem mori. python tools/tests/splash.py"""
import sys, pathlib, time
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s = Studio()
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    for n, (x, z) in enumerate(((430, 40), (800, 60), (1180, 60), (1500, 60)), 1):
        s.lua(f"local c=game.Players.LocalPlayer.Character c.Humanoid.Sit=false c:PivotTo(CFrame.new({x},14,{z})) task.wait(4.2)", "Client")
        s.lua(f"local c=game.Players.LocalPlayer.Character c:PivotTo(CFrame.new({x},26,{z})) local h=c.Humanoid local t=os.clock() repeat task.wait() until h:GetState()~=Enum.HumanoidStateType.Swimming or os.clock()-t>1 repeat task.wait() until h:GetState()==Enum.HumanoidStateType.Swimming or os.clock()-t>3 task.wait(.12)", "Client")
        s.shot(f"skok{n}", (x + 16, 9, z + 14, x - 6, 0, z - 4))
        s.lua("game.ReplicatedStorage.Remotes.Action:InvokeServer('home') task.wait(1.5)", "Client") if n == 1 else None
    log = s.call("get_console_output")[0].get("text"); print("\n".join(l for l in log.splitlines() if "representation" not in l)[-600:])
finally: s.close()
