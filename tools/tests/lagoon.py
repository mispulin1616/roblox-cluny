"""Prvni more: clun sam propluje proudy, kanon, jeskyni i zatoky, otevre truhly a vyzkousi zlaty priliv. python tools/tests/lagoon.py [cislo clunu]"""
import sys, pathlib, time
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
TIER = int(sys.argv[1]) if len(sys.argv) > 1 else 1
s = Studio(); C = lambda c: s.lua(c, "Client")
A = 'local A=game.ReplicatedStorage.Remotes.Action local p=game.Players.LocalPlayer '
PILOT = '''local M=require(game.ReplicatedStorage.Shared.MapData) local seat=game.Players.LocalPlayer.Character.Humanoid.SeatPart if not seat then return "nesedi" end local root=seat.Parent.Root
local function P(d,r) d=math.rad(d) return Vector3.new(math.cos(d)*r,0,math.sin(d)*r) end
local pts=%s local i,top,t0,last,lastT,stuck=1,0,os.clock(),root.Position,os.clock(),0
local c=game:GetService("RunService").PreSimulation:Connect(function() local w=pts[i] if not w then return end local d=(w-root.Position)*Vector3.new(1,0,1) if d.Magnitude<%d then i+=1 return end
 local l=root.CFrame:VectorToObjectSpace(d.Unit) local a=math.atan2(l.X,-l.Z) seat.SteerFloat=math.clamp(a*2,-1,1) seat.ThrottleFloat=if math.abs(a)>1 then .4 else 1 top=math.max(top,(root.AssemblyLinearVelocity*Vector3.new(1,0,1)).Magnitude) end)
while pts[i] and os.clock()-t0<%d do task.wait(.5) if os.clock()-lastT>3 then if (root.Position-last).Magnitude<6 then stuck+=1 end last,lastT=root.Position,os.clock() end end c:Disconnect() seat.SteerFloat=0 seat.ThrottleFloat=0
local w=pts[i] return (if w then "NEDOPLUL, bod "..i else "ok").." za "..math.floor(os.clock()-t0).." s, nejvic "..math.floor(top)..", zaseknuti "..stuck'''
def put(x, z, lx, lz): C(A + f'local b for _,m in workspace.Boats:GetChildren() do if m:GetAttribute("Owner")==p.UserId then b=m end end if not b then A:InvokeServer("boat") task.wait(2) for _,m in workspace.Boats:GetChildren() do if m:GetAttribute("Owner")==p.UserId then b=m end end end local at=Vector3.new({x},1.2,{z}) b:PivotTo(CFrame.lookAt(at,Vector3.new({lx},1.2,{lz}))) task.wait(1.5)')
import math
def P(d, r): d = math.radians(d); return math.cos(d) * r, math.sin(d) * r
def sail(name, start, first, pts, near=16, limit=80, shot=None):
    put(*start, *first); print(name, C(PILOT % (pts, near, limit)))
    if shot: s.shot(shot)
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    for t in range(2, min(TIER, 5) + 1):
        s.lua(f'game.Players:GetPlayers()[1]:SetAttribute("TestCoins",{int(5e9)+t})', "Server"); time.sleep(.6); C(A + f'A:InvokeServer("buyBoat",{t})')
    time.sleep(1); print(C(A + 'local a,b=A:InvokeServer("boat") return tostring(a)')); time.sleep(2)
    s.shot("g_molo")
    sail("hlavni brana", (0, 380), (0, 500), "{P(90,470),P(90,580)}", shot="g_brana")
    sail("kanon", P(122, 440), P(130, 440), "{P(130,440),P(136,440),P(142,440),P(148,440)}", shot="g_kanon")
    sail("kanon dal", P(150, 440), P(156, 440), "{P(156,440),P(162,440),P(168,440),P(175,440),P(180,436)}")
    sail("jeskyne", P(205, 340), P(205, 440), "{P(205,410),P(205,432)}", shot="g_jeskyne")
    sail("jeskyne ven", P(205, 445), P(205, 500), "{P(205,500),P(205,585)}")
    sail("treti brana", P(325, 440), P(325, 500), "{P(325,500),P(325,585)}", shot="g_brana3")
    for d, r, side in ((38, 442, 1), (247, 448, -1)):
        x, z = P(d, r); o = math.radians(d) + side * math.pi / 2; q = (x + math.cos(o) * 110, z + math.sin(o) * 110)
        sail(f"zatoka {d}", q, (x, z), f"{{Vector3.new({x+math.cos(o)*10},0,{z+math.sin(o)*10})}}", 14, 40, f"g_zatoka{d}")
        x, z = x + math.cos(o) * 8, z + math.sin(o) * 8
        print("  ven:", C(PILOT % (f"{{Vector3.new({q[0]},0,{q[1]})}}", 20, 40)))
    for i in range(1, 6):
        # clun se musi k truhle opravdu otocit, vyzva ke stisku je videt jen pred kamerou
        print("truhla", i, C(A + f'''local M=require(game.ReplicatedStorage.Shared.MapData) local c=M.chests[{i}] local b for _,m in workspace.Boats:GetChildren() do if m:GetAttribute("Owner")==p.UserId then b=m end end if not b then A:InvokeServer("boat") task.wait(2) for _,m in workspace.Boats:GetChildren() do if m:GetAttribute("Owner")==p.UserId then b=m end end end
local d=(c.look-c.position).Unit b:PivotTo(CFrame.new(c.position+d*{48 if i == 2 else 62}+Vector3.new(0,1.2,0))) task.wait(1.5) return "x"'''), C(PILOT % (f"{{M.chests[{i}].position}}", 31, 14)))
        time.sleep(1.5); s.shot(f"g_truhla{i}")
        before = s.lua('return game.Players:GetPlayers()[1].leaderstats.Pearls.Value', "Server")
        s.call("user_keyboard_input", datamodel_type="Client", actions=[{"action": "keyDown", "key_code": "E"}, {"action": "wait", "wait_time_ms": 900}, {"action": "keyUp", "key_code": "E"}]); time.sleep(.9); s.shot(f"g_truhla{i}b")
        print("  perly", before, "->", s.lua('return game.Players:GetPlayers()[1].leaderstats.Pearls.Value', "Server"), C(A + f'local a,b=A:InvokeServer("chest",{i}) return "znovu: "..tostring(a).." "..tostring(b)'))
    print("daleko:", C(A + 'local a,b=A:InvokeServer("chest",1) return tostring(a).." "..tostring(b)'))
    s.lua('workspace:SetAttribute("GoldenTide",true)', "Server"); put(*P(80, 430), 0, 600); time.sleep(1); s.shot("g_priliv0"); time.sleep(2.5); s.shot("g_priliv")
    s.lua('workspace:SetAttribute("GoldenTide",nil)', "Server"); time.sleep(4)
    print(C('local n,w,t=0,0,os.clock() while os.clock()-t<4 do local d=game:GetService("RunService").RenderStepped:Wait() n+=1 w=math.max(w,d) end local S=game:GetService("Stats") return math.floor(n/4).." snimku/s, trojuhelniku "..S.SceneTriangleCount.." kresleni "..S.SceneDrawcallCount'))
    log = s.call("get_console_output")[0].get("text"); print("\n".join(l for l in log.splitlines() if "representation" not in l and "DataStore" not in l)[-900:])
finally: s.call("start_stop_play", is_start=False); s.close()
