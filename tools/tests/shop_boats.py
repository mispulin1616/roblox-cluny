# obchod, upgrady, vsechny cluny, rebirth, odmitnuti neplatnych pozadavku
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
A='local A=game.ReplicatedStorage.Remotes.Action local function c(n,a) task.wait(1.1) local ok,m=A:InvokeServer(n,a) return n.." "..tostring(a).." -> "..tostring(ok).." "..tostring(m) end '
S='local l=game.Players:GetPlayers()[1].leaderstats '
def client(b): print(s.lua(A+b,"Client"))
try:
    client('return table.concat({c("buyBoat",2),c("buyBoat",5),c("upgrade","motor"),c("upgrade","xx"),c("catch",1),c("catch","a"),c("catch",0/0),c("rebirth",0),c("nic",1)},"\\n")')
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestCoins",2000000)',"Server")
    for t in range(2,6):
        client(f'local r=c("buyBoat",{t}) local b=c("boat") return r.." | "..b'); time.sleep(1); s.shot(f"b{t}")
    client('local o={} for _,k in {"motor","basket","luck","net"} do for i=1,11 do task.wait(.15) local ok,m=A:InvokeServer("upgrade",k) if i>9 then table.insert(o,k.." "..tostring(ok).." "..tostring(m)) end end end return table.concat(o,"\\n")')
    print(s.lua(S+'return l.Coins.Value',"Server"))
    k=lambda *a: s.call("user_keyboard_input",datamodel_type="Client",actions=list(a))
    k({"action":"keyPress","key_code":"B"}); time.sleep(.5); s.shot("book")
    k({"action":"keyPress","key_code":"Q"})
    client('return table.concat({c("home"),c("home"),c("rebirth",0),c("rebirth",0)},"\\n")')
    print(s.lua(S+'return l.Coins.Value.." "..l.Discoveries.Value',"Server")); s.shot("home")
    print(s.call("get_console_output")[0].get("text"))
finally: s.close()
