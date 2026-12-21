# nastroje clunu: turbo zrychli, radar ukaze sipku, magnet sam chyta Common, prepnuti clunu, dilna na serveru
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
BOAT='local P=game.Players.LocalPlayer local A=game.ReplicatedStorage.Remotes.Action local b local function mine() for _,m in workspace.Boats:GetChildren() do if m:GetAttribute("Owner")==P.UserId then b=m end end end mine() '
C=lambda c: s.lua(BOAT+c,"Client")
SP=lambda: float(C('return tostring((b.Root.AssemblyLinearVelocity*Vector3.new(1,0,1)).Magnitude)'))
key=lambda a,k: s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":a,"key_code":k}])
try:
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestCoins",2000000)',"Server")
    print(C('local o={} local function c(n,a) task.wait(.35) local ok,m=A:InvokeServer(n,a) table.insert(o,tostring(ok).." "..tostring(m)) end c("fit",{boat=1,key="net"}) c("fit",{boat=2,key="motor"}) c("fit",{boat=0/0,key="motor"}) c("fit","x") for i=2,5 do c("buyBoat",i) end c("useBoat",9) c("useBoat",2) c("useBoat",5) for i=1,4 do c("fit",{boat=5,key="motor"}) end for i=1,3 do c("fit",{boat=5,key="magnet"}) end A:InvokeServer("boat") task.wait(1.6) return table.concat(o,"\\n")'))
    C('b:PivotTo(CFrame.lookAt(Vector3.new(0,1.2,430),Vector3.new(900,1.2,430))) return ""')
    key("keyDown","W"); time.sleep(2.5); a=SP(); key("keyPress","R"); time.sleep(1.2); t=SP(); s.shot("turbo"); time.sleep(3); e=SP(); key("keyUp","W")
    print("rychlost",round(a),"turbo",round(t),"potom",round(e))
    print("radar",C('for i=0,7 do local a=i*.8 b:PivotTo(CFrame.new(math.cos(a)*800,1.2,math.sin(a)*800)) task.wait(.6) local r=workspace:FindFirstChild("RadarArrow") if r then return r:FindFirstChildWhichIsA("TextLabel",true).Text end end return "nic"')); s.shot("radar")
    print("magnet",C('local before=P.leaderstats.Pearls.Value for i=0,5 do local a=i*.8 b:PivotTo(CFrame.new(math.cos(a)*440,1.2,math.sin(a)*440)) task.wait(1) for _,m in workspace.MyCreatures:GetChildren() do if m.Name=="z1_r1" and m:FindFirstChild("Ring") then b:PivotTo(CFrame.new(m.Ring.Position+Vector3.new(16,0,0))) task.wait(1.5) return "perly "..before.." -> "..P.leaderstats.Pearls.Value end end end return "nenasel"'))
    print("log:",s.call("get_console_output")[0].get("text"))
finally: s.close()
