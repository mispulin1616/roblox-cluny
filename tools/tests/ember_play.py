"""Cela cesta do Ember Bay: vsechny cluny, rebirth, plavba za hranici, chytani, boss, automat. python tools/tests/ember_play.py"""
import sys, pathlib, time
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s = Studio()
A = 'local A=game.ReplicatedStorage.Remotes.Action local p=game.Players.LocalPlayer '
def money(c, q=0): s.lua(f'local p=game.Players:GetPlayers()[1] p:SetAttribute("TestCoins",{c}) p:SetAttribute("TestPearls",{q})', "Server"); time.sleep(1)
def key(k, a="keyPress"): s.call("user_keyboard_input", datamodel_type="Client", actions=[{"action": a, "key_code": k}])
def stand(name, shot):
    s.lua(f'local p=workspace.Island.Stand_{name}:GetPivot().Position local H=game.Players.LocalPlayer.Character H:PivotTo(CFrame.new(p:Lerp(Vector3.new(0,p.Y,20),{.12 if name=='eggs' else .25})+Vector3.new(0,3,0))) task.wait(.5) local r=H.HumanoidRootPart.Position workspace.CurrentCamera.CFrame=CFrame.lookAt(r+(r-p).Unit*12+Vector3.new(0,5,0),p+Vector3.new(0,3,0)) task.wait(.6)', "Client")
    key("E", "keyDown"); time.sleep(.3); key("E", "keyUp"); time.sleep(.8)
    if name == "eggs": s.lua('local P=game.Players.LocalPlayer.PlayerGui local o for _,b in P.Hud:GetDescendants() do if b.Name=="Tab" and b.LayoutOrder==5 then o=b end end game:GetService("GuiService").SelectedObject=o', "Client"); key("Return"); time.sleep(.6)
    s.shot(shot); key("Q"); time.sleep(.4)
def say(code): print(s.lua(A + code, "Client"))
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    stand('rebirth', 'ember_rebirth')
    money(900000)
    say('for t=2,4 do task.wait(.4) A:InvokeServer("buyBoat",t) end task.wait(.4) local a,b=A:InvokeServer("rebirth",0) return "bez lodi: "..tostring(b)')
    money(3000000)
    say('A:InvokeServer("buyBoat",5) task.wait(.5) local a,b=A:InvokeServer("rebirth",0) return "rebirth: "..tostring(a).." "..tostring(b)')
    money(9000000, 90000)
    say('local o={} for t=4,5 do task.wait(.5) local a,b=A:InvokeServer("buyBoat",t) o[#o+1]=tostring(b) end return table.concat(o," | ")')
    stand('eggs', 'ember_vajicko')
    say('local a,id=A:InvokeServer("hatch",5) return "vajicko "..tostring(a).." "..tostring(id)')
    if "menu" in sys.argv: raise SystemExit
    s.lua('game.Players:GetPlayers()[1].Character:PivotTo(CFrame.new(1560,6,760))', "Server"); time.sleep(6)
    say('local a,b=A:InvokeServer("boat") return tostring(a)..tostring(b)'); time.sleep(2)
    print(s.lua('''local seat=game.Players.LocalPlayer.Character.Humanoid.SeatPart if not seat then return "nesedi" end local root=seat.Parent.Root
local r0=Vector2.new(root.Position.X,root.Position.Z).Magnitude _G.go=game:GetService("RunService").PreSimulation:Connect(function() seat.ThrottleFloat=1 end) task.wait(3) _G.go:Disconnect()
return "polomer "..math.floor(r0).." -> "..math.floor(Vector2.new(root.Position.X,root.Position.Z).Magnitude)''', "Client"))
    s.shot("ember_plavba")
    BOAT = A + 'local b for _,m in workspace.Boats:GetChildren() do if m:GetAttribute("Owner")==p.UserId then b=m end end '
    print(s.lua(BOAT + """local n,rare=0,nil
for i=0,11 do local a=i*0.52+1 b:PivotTo(CFrame.new(math.cos(a)*1800,1.2,math.sin(a)*1800)) task.wait(2)
 for _,m in workspace.MyCreatures:GetChildren() do local z,r=m.Name:match("^z(%d)_r(%d)") local c=m:FindFirstChildWhichIsA("ProximityPrompt",true)
  if c and z=="5" and (n<2 or tonumber(r)>=3) then local at=c.Parent.Position b:PivotTo(CFrame.new(at.X+9,1.2,at.Z)) task.wait(1) local ok,m2=A:InvokeServer("catch",c:GetAttribute("CreatureKey")) if ok then n+=1 if tonumber(r)>=3 then return "chyceno "..n..", hlidane "..m.Name end end end end end return "jen "..n""", "Client"))
    s.shot("ember_boss")
    s.lua(BOAT + 'local h=p.Character.Humanoid local seat=h.SeatPart _G.go=game:GetService("RunService").PreSimulation:Connect(function() if h.SeatPart then h.SeatPart.ThrottleFloat=1 h.SeatPart.SteerFloat=.12 end end)', "Client")
    for n in range(9):
        time.sleep(3)
        print(s.lua('local r=workspace.Bosses.Boss5.Root local h=game.Players:GetPlayers()[1].Character.HumanoidRootPart return tostring(r:GetAttribute("Mode")).." d="..math.floor((r.Position-h.Position).Magnitude).." r="..math.floor((h.Position*Vector3.new(1,0,1)).Magnitude).." perly="..game.Players:GetPlayers()[1].leaderstats.Pearls.Value', "Server"))
        if n == 0:
            r = s.lua('local b,h=workspace.Bosses.Boss5.Root.Position,game.Players.LocalPlayer.Character.HumanoidRootPart.Position local w=(b-h).Unit local c=b-w*30+Vector3.new(0,9,0) return c.X.." "..c.Y.." "..c.Z.." "..b.X.." "..b.Y+4 .." "..b.Z', "Client")
            print(r); s.shot("ember_boss_bliz", tuple(map(float, r.split())))
    print(s.lua('local n,w,t=0,0,os.clock() while os.clock()-t<4 do local d=game:GetService("RunService").RenderStepped:Wait() n+=1 w=math.max(w,d) end local S=game:GetService("Stats") return math.floor(n/4).." snimku/s, nejhorsi "..math.floor(w*1000).." ms, trojuhelniku "..S.SceneTriangleCount.." kresleni "..S.SceneDrawcallCount', "Client"))
    log = s.call("get_console_output")[0].get("text"); print("\n".join(l for l in log.splitlines() if "representation" not in l and "DataStore" not in l)[-900:])
finally: s.call("start_stop_play", is_start=False); s.close()
