"""Koupi postupne vsechny cluny a zmeri, jak se ridi: rozjezd, polomer zataceni, houpani, cena vody na snimek. python tools/tests/sail_all.py"""
import sys, pathlib, time
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s = Studio()
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestCoins",9000000)', "Server")
    for t in range(1, 6):
        print(t, s.lua(f'''local A=game.ReplicatedStorage.Remotes.Action local RS=game:GetService("RunService") local p=game.Players.LocalPlayer
if {t}>1 then p.Character.Humanoid.Sit=false task.wait(.4) p.Character:PivotTo(CFrame.new(0,15,60)) task.wait(1.2) local ok,m=A:InvokeServer("buyBoat",{t}) if not ok then return "nekoupeno "..tostring(m) end end
task.wait(4) p.Character:PivotTo(CFrame.new(410,3,-60)*CFrame.Angles(0,math.pi,0)) task.wait(1) local ok,m=A:InvokeServer("boat") task.wait(1.5)
local seat=p.Character.Humanoid.SeatPart if not seat then return "nesedi "..tostring(ok).." "..tostring(m).." "..tostring(p.Character:GetPivot().Position) end local root=seat.Parent.Root
local thr,ste=1,0 local c=RS.PreSimulation:Connect(function() seat.ThrottleFloat=thr seat.SteerFloat=ste end)
local t0,vmax,when=os.clock(),0,0 while os.clock()-t0<3 do RS.Heartbeat:Wait() local v=(root.AssemblyLinearVelocity*Vector3.new(1,0,1)).Magnitude if v>vmax*1.02 then vmax=v when=os.clock()-t0 end end
ste=1 local a=root.CFrame.LookVector local turn,slip,tilt,sub=0,0,0,9 t0=os.clock() while os.clock()-t0<2 do RS.Heartbeat:Wait() local b=root.CFrame.LookVector turn+=math.deg(math.acos(math.clamp((a*Vector3.new(1,0,1)).Unit:Dot((b*Vector3.new(1,0,1)).Unit),-1,1))) a=b local v=root.AssemblyLinearVelocity*Vector3.new(1,0,1) slip=math.max(slip,math.deg(math.acos(math.clamp(v.Unit:Dot((b*Vector3.new(1,0,1)).Unit),-1,1)))) tilt=math.max(tilt,math.deg(math.acos(root.CFrame.UpVector.Y))) sub=math.min(sub,root.Position.Y) end
thr,ste=0,0 local from=root.Position task.wait(2.5) c:Disconnect()
return string.format("rychlost %.0f za %.1fs, otoci %.0f st/s, skluz %.0f st, naklon %.0f st, nejniz %.2f, dojezd %.0f, voda %.2f ms, sedi %s",vmax,when,turn/2,slip,tilt,sub,(root.Position-from).Magnitude,workspace.MyWater:GetAttribute("Ms"),tostring(p.Character.Humanoid.SeatPart~=nil))''', "Client"))
        s.shot(f"plavba{t}")
    log = s.call('get_console_output')[0].get('text'); print([l for l in log.splitlines() if 'rror' in l or 'Client' in l][:8])
finally: s.close()
