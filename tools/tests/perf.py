# rebirth naostro + vykon na ostrove a na mori
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
P='local n,t,w=0,os.clock(),0 while os.clock()-t<4 do local d=game:GetService("RunService").RenderStepped:Wait() n+=1 w=math.max(w,d) end local S=game:GetService("Stats") local function v(k) local ok,x=pcall(function() return S[k] end) return ok and tostring(x) or "?" end return math.floor(n/4).." fps, nejhorsi "..math.floor(w*1000).." ms, trojuhelniku "..v("SceneTriangleCount")..", kresleni "..v("SceneDrawcallCount").." pamet "..math.floor(S:GetTotalMemoryUsageMb())'
try:
    print("ostrov:",s.lua(P,"Client"))
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestCoins",900000000)',"Server")
    print(s.lua('local A=game.ReplicatedStorage.Remotes.Action local o={} for i=2,5 do task.wait(.45) local ok,m=A:InvokeServer("buyBoat",i) table.insert(o,tostring(ok)..tostring(m)) end task.wait(.5) local ok,m=A:InvokeServer("rebirth",0) table.insert(o,"REBIRTH "..tostring(ok).." "..tostring(m)) return table.concat(o,"; ")',"Client")); time.sleep(1.5)
    print(s.lua('local l=game.Players:GetPlayers()[1].leaderstats local o={} for _,x in l:GetChildren() do table.insert(o,x.Name.."="..x.Value) end return table.concat(o," ")',"Server"))
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestCoins",900000000)',"Server")
    print(s.lua('local A=game.ReplicatedStorage.Remotes.Action for i=2,5 do task.wait(.45) A:InvokeServer("buyBoat",i) end task.wait(.5) local ok=A:InvokeServer("boat") task.wait(1) workspace.Boats.Boat:PivotTo(CFrame.new(900,1.2,1150)) task.wait(4) return tostring(ok)',"Client"))
    print("more:",s.lua(P,"Client")); s.shot("perf")
    print("log:",s.call("get_console_output")[0].get("text"))
finally: s.close()
