# vajicka, ohrada, vyroba coinu, prodej, rebirth a neplatne pozadavky
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
A='local A=game.ReplicatedStorage.Remotes.Action local function c(n,a) task.wait(.45) local ok,m=A:InvokeServer(n,a) return n.." "..tostring(a).." -> "..tostring(ok).." "..tostring(m) end '
C=lambda b: s.lua(A+b,"Client")
ST='local p=game.Players:GetPlayers()[1] local l=p.leaderstats local pen for _,x in workspace.Island.Pens:GetChildren() do if x:GetAttribute("Owner")==p.UserId then pen=x end end return "coins "..l.Coins.Value.." pearls "..l.Pearls.Value.." "..pen.Name.." "..pen:GetAttribute("Pets")'
try:
    print(C('return table.concat({c("hatch",1),c("hatch",9),c("hatch","x"),c("hatch",0/0),c("place","e1_r1"),c("take","e1_r1"),c("sellPet","e1_r1"),c("sellPet",5),c("best")},"\\n")'))
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestPearls",100000)',"Server")
    print(C('local o={} for i=1,8 do table.insert(o,c("hatch",(i-1)%4+1)) end return table.concat(o,"\\n")'))
    a=s.lua(ST,"Server"); time.sleep(3); print(a); print(s.lua(ST,"Server"))
    print(C('return c("best")')); print(s.lua(ST,"Server"))
    pen='local p for _,x in workspace.Island.Pens:GetChildren() do if x:GetAttribute("Owner")==game.Players.LocalPlayer.UserId then p=x end end local f=p.Floor.CFrame game.Players.LocalPlayer.Character:PivotTo(f*CFrame.new(10,4,-28)) task.wait(1) workspace.CurrentCamera.CFrame=CFrame.lookAt((f*CFrame.new(6,18,-44)).Position,f.Position) task.wait(.3) return tostring(#workspace.PenPets:GetChildren())'
    print("mazlicku videt",s.lua(pen,"Client")); s.shot("mypen")
    k=lambda key: s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":"keyPress","key_code":key}])
    k("P"); time.sleep(.4); s.shot("mypets"); k("Q")
    print(s.lua('return tostring(game.ReplicatedStorage.Inputs.Play.Pets)',"Client"))
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestCoins",2000000)',"Server")
    print(C('return table.concat({c("upgrade","pen"),c("buyBoat",2),c("rebirth",0),c("buyBoat",2),c("best")},"\\n")')); print(s.lua(ST,"Server"))
    print("log:",s.call("get_console_output")[0].get("text"))
finally: s.close()
