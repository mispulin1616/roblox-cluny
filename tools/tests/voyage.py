"""Cela cesta do pozdniho more: rebirthy, vsechny cluny, dilna, automat, plavba, chytani a cela honicka (stit, pak chyceni). python tools/tests/voyage.py 6 [menu]"""
import sys, pathlib, time
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
N = int(sys.argv[1]); s = Studio()
A = 'local A=game.ReplicatedStorage.Remotes.Action local p=game.Players.LocalPlayer '
def say(code): print(s.lua(A + code, "Client"))
def money(c, q=0): s.lua(f'local p=game.Players:GetPlayers()[1] p:SetAttribute("TestCoins",{c}) p:SetAttribute("TestPearls",{q})', "Server"); time.sleep(1)
def key(k, a="keyPress"): s.call("user_keyboard_input", datamodel_type="Client", actions=[{"action": a, "key_code": k}])
def stand(name, shot, before=""):
    s.lua(f'local p=workspace.Island.Stand_{name}:GetPivot().Position local H=game.Players.LocalPlayer.Character H:PivotTo(CFrame.new(p:Lerp(Vector3.new(0,p.Y,20),{.12 if name=="eggs" else .25})+Vector3.new(0,3,0))) task.wait(.8)', "Client")
    key("E", "keyDown"); time.sleep(.3); key("E", "keyUp"); time.sleep(.8)
    if before: s.lua(before, "Client"); time.sleep(.5)
    if name == "eggs": s.lua(f'local o for _,b in game.Players.LocalPlayer.PlayerGui.Hud:GetDescendants() do if b.Name=="Tab" and b.LayoutOrder=={N} then o=b end end game:GetService("GuiService").SelectedObject=o', "Client"); key("Return"); time.sleep(.6)
    s.shot(shot); key("Q"); time.sleep(.4)
BOSS = f'local r=workspace.Bosses.Boss{N}.Root local p=game.Players:GetPlayers()[1] local h=p.Character.HumanoidRootPart return tostring(r:GetAttribute("Mode")).." pomaly="..tostring(r:GetAttribute("Slow")).." d="..math.floor((r.Position-h.Position).Magnitude).." polomer="..math.floor((h.Position*Vector3.new(1,0,1)).Magnitude).." perly="..p.leaderstats.Pearls.Value'
SCROLL = 'for _,f in game.Players.LocalPlayer.PlayerGui.Hud:GetDescendants() do if f:IsA("ScrollingFrame") then f.CanvasPosition=Vector2.new(0,%d) end end'
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    print(s.lua('return tostring(workspace.StreamingEnabled)', "Client"))
    for reb in range(N - 4):
        money(int(5e9) + reb)
        say(f'local S=game.ReplicatedStorage.Shared local E=require(S.Economy) local C=require(S.Config) local o={{}} if {reb}==0 then local a,b=A:InvokeServer("buyBoat",6) o[1]="bez poradi: "..tostring(b) end for t=E.voyage({reb}).boat+1,E.bestBoat({reb})+1 do task.wait(.4) local a,b=A:InvokeServer("buyBoat",t) o[#o+1]=tostring(b) end task.wait(1.1) local a,b=A:InvokeServer("rebirth",{reb}) o[#o+1]="rebirth "..tostring(b) return table.concat(o," | ")')
        time.sleep(1)
    money(int(6e9), int(2e6))
    say(f'local S=game.ReplicatedStorage.Shared local E=require(S.Economy) local o={{}} for t=E.voyage({N-4}).boat+1,{N} do task.wait(.4) local a,b=A:InvokeServer("buyBoat",t) o[#o+1]=tostring(b) end return table.concat(o," | ")')
    stand('boats', f'cesta{N}_cluny', SCROLL % 900); stand('upgrades', f'cesta{N}_dilna', SCROLL % 620); stand('eggs', f'cesta{N}_vajicko')
    say(f'local a,id=A:InvokeServer("hatch",{N}) return "vajicko "..tostring(a).." "..tostring(id)')
    if "menu" in sys.argv: raise SystemExit
    s.lua(f'local z=require(game.ReplicatedStorage.Shared.Config).ZONES[{N}] game.Players:GetPlayers()[1].Character:PivotTo(CFrame.new(CFrame.Angles(0,.9,0)*Vector3.new(0,6,z.inner-45)))', "Server"); time.sleep(6)
    say('local a,b=A:InvokeServer("boat") return tostring(a)..tostring(b)'); time.sleep(2)
    print(s.lua('''local seat=game.Players.LocalPlayer.Character.Humanoid.SeatPart if not seat then return "nesedi" end local root=seat.Parent.Root local v=0
local r0=Vector2.new(root.Position.X,root.Position.Z).Magnitude _G.go=game:GetService("RunService").PreSimulation:Connect(function() seat.ThrottleFloat=1 v=math.max(v,(root.AssemblyLinearVelocity*Vector3.new(1,0,1)).Magnitude) end) task.wait(4) _G.go:Disconnect()
return "polomer "..math.floor(r0).." -> "..math.floor(Vector2.new(root.Position.X,root.Position.Z).Magnitude).." rychlost "..math.floor(v)''', "Client"))
    s.shot(f"cesta{N}_plavba")
    BOAT = A + 'local b for _,m in workspace.Boats:GetChildren() do if m:GetAttribute("Owner")==p.UserId then b=m end end '
    print(s.lua(BOAT + f"""local z=require(game.ReplicatedStorage.Shared.Config).ZONES[{N}] local R=(z.inner+z.outer)/2 local n=0
for i=0,14 do local a=i*0.42+2.6 b:PivotTo(CFrame.new(math.cos(a)*R,1.2,math.sin(a)*R)) task.wait(2)
 for _,m in workspace.MyCreatures:GetChildren() do local z,r=m.Name:match("^z(%d)_r(%d)") local c=m:FindFirstChildWhichIsA("ProximityPrompt",true)
  if c and z=="{N}" and (n<2 or tonumber(r)>=3) then local at=c.Parent.Position b:PivotTo(CFrame.new(at.X+9,1.2,at.Z)) task.wait(1) local ok=A:InvokeServer("catch",c:GetAttribute("CreatureKey")) if ok then n+=1 if tonumber(r)>=3 then return "chyceno "..n..", hlidane "..m.Name end end end end end return "jen "..n""", "Client"))
    seen = ""
    for n in range(26):  # clun stoji: boss dojede, stit ho odrazi, podruhe chyti
        t = s.lua(BOSS, "Server"); print(t)
        if "pomaly=true" in t and "S" not in seen: seen += "S"; s.shot(f"cesta{N}_stit")
        if 'B' not in seen and t.startswith('chase'):
            seen += 'B'
            r = s.lua(f'local b,h=workspace.Bosses.Boss{N}.Root.Position,game.Players.LocalPlayer.Character.HumanoidRootPart.Position local w=(b-h).Unit local c=b-w*30+Vector3.new(0,10,0) return c.X.." "..c.Y.." "..c.Z.." "..b.X.." "..b.Y+6 .." "..b.Z', "Client"); s.shot(f"cesta{N}_boss", tuple(map(float, r.split())))
        if t.startswith("swim"): break
        time.sleep(.7)
    time.sleep(1); s.shot(f"cesta{N}_chycen")
    print(s.lua('local n,w,t=0,0,os.clock() while os.clock()-t<4 do local d=game:GetService("RunService").RenderStepped:Wait() n+=1 w=math.max(w,d) end local S=game:GetService("Stats") return math.floor(n/4).." snimku/s, nejhorsi "..math.floor(w*1000).." ms, trojuhelniku "..S.SceneTriangleCount.." kresleni "..S.SceneDrawcallCount', "Client"))
    log = s.call("get_console_output")[0].get("text"); print("\n".join(l for l in log.splitlines() if "representation" not in l and "DataStore" not in l)[-1200:])
finally: s.call("start_stop_play", is_start=False); s.close()
