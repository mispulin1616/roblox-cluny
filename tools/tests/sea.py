"""Jizda po vlnach ve hre: fotky vody, stopy za clunem, houpani a mereni naklonu a rychlosti. python tools/tests/sea.py [stupen clunu] [vzdalenost od ostrova]"""
import sys, pathlib, time
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
tier, away = int(sys.argv[1]) if len(sys.argv) > 1 else 1, int(sys.argv[2]) if len(sys.argv) > 2 else 430
s = Studio()
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    print(s.lua(f'''workspace.Boats:Destroy() local p=game.Players:GetPlayers()[1] local Boats=require(game.ServerScriptService.Server.Boats)
p.Character:PivotTo(CFrame.new({away},4,60) * CFrame.Angles(0,0,0)) task.wait(1) return tostring(Boats.summon(p,{tier},{{}},true))''', "Server"))
    time.sleep(1.5); s.shot(f"more_stoji{tier}")
    print(s.lua('''local p=game.Players.LocalPlayer local seat=p.Character.Humanoid.SeatPart if not seat then return "nesedi" end
local root=seat.Parent.Root local lo,hi,tilt,t0=9,-9,0,os.clock() local from=root.Position local n=0
_G.go=game:GetService("RunService").PreSimulation:Connect(function() seat.ThrottleFloat=1 end)
while os.clock()-t0<4 do game:GetService("RunService").Heartbeat:Wait() n+=1 lo=math.min(lo,root.Position.Y) hi=math.max(hi,root.Position.Y) tilt=math.max(tilt,math.deg(math.acos(root.CFrame.UpVector.Y))) end
return string.format("vyska %.2f az %.2f, naklon %.1f st, ujeto %.0f, snimku/s %.0f", lo,hi,tilt,(root.Position-from).Magnitude,n/4)''', "Client"))
    s.shot(f"more_jede{tier}")
    r = s.lua('''local r=game.Players.LocalPlayer.Character.HumanoidRootPart.Position return r.X.." "..r.Y.." "..r.Z''', "Client").split()
    x, y, z = map(float, r[:3]); s.shot(f"more_shora{tier}", (x + 35, 32, z + 10, x, 0, z), "Client")
    print(s.lua('''local w=workspace.MyWater local n,b,tr=0,0,"" for _,d in w:GetDescendants() do if d:IsA("Beam") and d.Transparency.Keypoints[3] and d.Transparency.Keypoints[3].Value<.95 then b+=1 end if d:IsA("Trail") then tr..=tostring(d.Enabled).." " end end return "pruhu "..b.." stopa "..tr''',"Client"))
    log=s.call("get_console_output")[0].get("text"); print("\n".join(l for l in log.splitlines() if "representation" not in l and "do_not_fall" not in l)[-1500:])
finally: s.close()
