# boss: probudi se u vzacneho zviratka, honi, da se mu ujet (odmena), a kdyz chyti, zmizi jen hlidane zviratko
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
S=lambda c: s.lua(c,"Server")
ST='local r=workspace.Bosses.Boss1.Root local p=game.Players:GetPlayers()[1] local h=p.Character.HumanoidRootPart local L=p.leaderstats return r:GetAttribute("Mode").." d="..math.floor((r.Position-h.Position).Magnitude).." jede="..tostring(p.Character.Humanoid.SeatPart~=nil).." perly="..L.Pearls.Value.." coiny="..L.Coins.Value.." r="..math.floor((h.Position*Vector3.new(1,0,1)).Magnitude)'
BOAT='local P=game.Players.LocalPlayer local A=game.ReplicatedStorage.Remotes.Action local b local function mine() for _,m in workspace.Boats:GetChildren() do if m:GetAttribute("Owner")==P.UserId then b=m end end end mine() '
# najde vzacne zviratko (3 a vic hvezd), nejdriv ale chyti dve obycejna
FIND=BOAT+'''local got=0 local function catch(c) local at=c.Parent.Position b:PivotTo(CFrame.new(at.X+9,1.2,at.Z)) task.wait(1) local ok=A:InvokeServer("catch",c:GetAttribute("CreatureKey")) return ok end
for i=0,9 do local a=i*0.63 b:PivotTo(CFrame.new(math.cos(a)*440,1.2,math.sin(a)*440)) task.wait(1.1)
 for _,m in workspace.MyCreatures:GetChildren() do local rar=tonumber(m.Name:match("_r(%d)")) local c=m:FindFirstChildWhichIsA("ProximityPrompt",true)
  if c and rar and rar<3 and got<2 then if catch(c) then got+=1 end elseif c and rar and rar>=3 and got>=2 then if catch(c) then return "chyceno "..m.Name end end end end return "nenaslo se"'''
D='local o="" for _,x in game.Players.LocalPlayer.PlayerGui.Hud:GetDescendants() do if x:IsA("TextLabel") and (x.Text:find("chasing") or x.Text:find("sees you") or x.Text:find("took back") or x.Text:find("got away") or x.Text:find("speeds")) then o=o..x.Text:gsub("\\n"," ").."; " end end return o'
key=lambda a: s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":a,"key_code":"W"}])
# natoci clun pryc od bosse, znovu nasedne, aby rizeni prevzalo smer
AWAY=BOAT+'''local h=P.Character.Humanoid local r=workspace.Bosses.Boss1.Root.Position local me=b.Root.Position local w=(me-r)*Vector3.new(1,0,1) local t=me.Unit:Cross(Vector3.yAxis) if t:Dot(w)<0 then t=-t end
b:PivotTo(CFrame.lookAt(me,me+t*Vector3.new(100,0,100))) return ""'''
RESIT='local p=game.Players:GetPlayers()[1] local h=p.Character.Humanoid local s=h.SeatPart if not s then return "nesedi" end h.Sit=false task.wait(.12) p.Character.HumanoidRootPart.CFrame=s.CFrame*CFrame.new(0,3,0) s:Sit(h) return "ok"'
try:
    S('game.Players:GetPlayers()[1]:SetAttribute("TestCoins",7000)')
    print(s.lua(BOAT+'local o={} for i=2,3 do local ok,m=A:InvokeServer("buyBoat",i) table.insert(o,tostring(m)) task.wait(.5) end A:InvokeServer("boat") task.wait(1.5) return table.concat(o," ")',"Client"))
    if sys.argv[1]=="unik":
        print(s.lua(FIND,"Client")); print(S(ST)); s.shot("boss_warn")
        s.lua(AWAY,"Client"); key("keyDown"); t0=time.time(); last=""
        while time.time()-t0<34:
            time.sleep(2.5); t=S(ST); print(round(time.time()-t0),t,s.lua(D,"Client"))
            if "chase" in last and "chase" not in t: break
            last=t
        key("keyUp")
    else:
        print(s.lua(FIND,"Client")); print(S(ST)); t0=time.time()
        while time.time()-t0<16:
            time.sleep(1.2); t=S(ST); print(t,s.lua(D,"Client"))
            if "jede=false" in t: break
        s.shot("boss_caught"); time.sleep(3.5); print(S(ST),s.lua(D,"Client"))
    print("log:",s.call("get_console_output")[0].get("text"))
finally: s.close()
