"""Zlaty priliv: obrazek a dvojnasobne perly za chyceni. python tools/tests/tide.py"""
import sys, pathlib, time
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s = Studio(); A = 'local A=game.ReplicatedStorage.Remotes.Action local p=game.Players.LocalPlayer '
CATCH = A + '''local b for _,m in workspace.Boats:GetChildren() do if m:GetAttribute("Owner")==p.UserId then b=m end end local v=p.leaderstats.Pearls for _,c in {{60,480},{-150,440},{200,380},{0,470},{-420,60},{420,60},{-200,-300},{100,-300}} do b:PivotTo(CFrame.new(c[1],1.2,c[2])) task.wait(1.6)
for _,m in workspace.MyCreatures:GetChildren() do local r=m.Name:match("^z1_r([12])") local q=m:FindFirstChildWhichIsA("ProximityPrompt",true) if r and q then local at=q.Parent.Position b:PivotTo(CFrame.new(at.X+9,1.2,at.Z)) task.wait(1) local n=v.Value if A:InvokeServer("catch",q:GetAttribute("CreatureKey")) then task.wait(.4) return m.Name.." +"..(v.Value-n) end end end end return "nic"'''
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    s.lua(A + 'A:InvokeServer("boat")', "Client"); time.sleep(2)
    print("bezne", s.lua(CATCH, "Client"))
    s.lua('workspace:SetAttribute("GoldenTide",true)', "Server"); print("priliv", s.lua(CATCH, "Client")); s.shot("g_priliv")
    s.lua('workspace:SetAttribute("GoldenTide",nil)', "Server"); time.sleep(4); s.shot("g_po_prilivu")
    print("vstup", s.lua(A + 'A:InvokeServer("home") task.wait(8) local S=game:GetService("Stats") return "doma trojuhelniku "..S.SceneTriangleCount.." kresleni "..S.SceneDrawcallCount', "Client"))
finally: s.call("start_stop_play", is_start=False); s.close()
