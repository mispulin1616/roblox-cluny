# novy hrac: zvuky, stuzka k prvnimu zviratku, chyceni, prodej, stuzka k automatu, vyhra se neprozradi drive
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
C=lambda b: s.lua(b,"Client")
k=lambda *a: s.call("user_keyboard_input",datamodel_type="Client",actions=list(a))
G='local g=game.Players.LocalPlayer.PlayerGui.Hud local b for _,x in workspace.Terrain:GetChildren() do if x:IsA("Beam") then b=x end end local t="" for _,l in g:GetDescendants() do if l:IsA("TextLabel") and (l.Text:find("creature") or l.Text:find("Egg Machine") or l.Text:find("Collect") or l.Text:find("Great") or l.Text:find("Boat to")) then t=l.Text end end return "stuzka "..tostring(b.Enabled).." -> "..tostring(b.Attachment1.WorldPosition).." | "..t'
try:
    print(C('''local f=game.SoundService.GameSounds game:GetService("ContentProvider"):PreloadAsync(f:GetChildren()) local top={} for _,x in f:GetChildren() do top[x]=0 end
local keep={} for _,x in f:GetChildren() do keep[x]=x.Volume if not x.IsPlaying then x:Play() end end
local t=os.clock() while os.clock()-t<4 do for x in top do top[x]=math.max(top[x],x.PlaybackLoudness) end task.wait() end
local o={} for x,v in top do table.insert(o,x.Name.." nacteno="..tostring(x.IsLoaded).." delka="..math.floor(x.TimeLength*10)/10 .." hlasitost="..math.floor(v).."*"..x.Volume) end for x in keep do if x.Name~="calm" and x.Name~="waves" and x.Name~="gulls" then x:Stop() end end return table.concat(o,"\\n")'''))
    print("start:",C(G)); k({"action":"keyPress","key_code":"F"}); time.sleep(1.8)
    print("v clunu:",C(G)); s.shot("n_ribbon")
    print(C('''local r=game.Players.LocalPlayer.Character.HumanoidRootPart local best,bd for _,m in workspace.MyCreatures:GetChildren() do if m:IsA("Model") then local d=(m.Ring.Position-r.Position).Magnitude if not bd or d<bd then best,bd=m,d end end end
if not best then return "zadne blizko" end local b=workspace.Boats.Boat local c=b.Root.CFrame b:PivotTo(c.Rotation+best.Ring.Position+Vector3.new(0,1,0)-c.LookVector*Vector3.new(1,0,1)*14) task.wait(.2) local cam=workspace.CurrentCamera cam.CFrame=CFrame.lookAt(r.Position+Vector3.new(0,9,0)-c.LookVector*14,best.Ring.Position) task.wait(.6) return best.Name.." "..math.floor(bd)'''))
    k({"action":"keyDown","key_code":"E"},{"action":"wait","wait_time_ms":1800},{"action":"keyUp","key_code":"E"}); time.sleep(.6)
    print("po chyceni:",C(G)); s.shot("n_catch")
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestPearls",400) return ""',"Server")
    k({"action":"keyPress","key_code":"H"}); time.sleep(2)
    print("doma:",C(G)); s.shot("n_egg")
    M='local m=game.Players.LocalPlayer.PlayerGui.Hud.Window.Panel.Machine '
    s.lua('local p=workspace.Island.Stand_eggs:GetPivot().Position game.Players.LocalPlayer.Character:PivotTo(CFrame.lookAt(p:Lerp(Vector3.new(0,p.Y,20),.25)+Vector3.new(0,3,0),p+Vector3.new(0,3,0))) task.wait(.5) local r=game.Players.LocalPlayer.Character.HumanoidRootPart.Position workspace.CurrentCamera.CFrame=CFrame.lookAt(r+(r-p).Unit*12+Vector3.new(0,5,0),p+Vector3.new(0,3,0)) task.wait(.6) return ""',"Client")
    k({"action":"keyDown","key_code":"E"},{"action":"wait","wait_time_ms":250},{"action":"keyUp","key_code":"E"}); time.sleep(.6)
    p=C(M+'local b=m:FindFirstChild("Spin",true) local p=b.AbsolutePosition+b.AbsoluteSize/2 return p.X..","..p.Y'); x,y=map(float,p.split(","))
    s.call("user_mouse_input",datamodel_type="Client",actions=[{"action":"mouseButtonClick","mouse_button":"left","x":x,"y":y}])
    names='local o={} for _,l in m:GetDescendants() do if l:IsA("TextLabel") and l.TextSize==16 then table.insert(o,l.Text) end end return table.concat(o," / ")'
    print("pri toceni:",C(M+names)); time.sleep(5); s.shot("n_pet"); s.call("user_mouse_input",datamodel_type="Client",actions=[{"action":"mouseButtonClick","mouse_button":"left","x":300,"y":300}]); time.sleep(.5); print("po toceni:",C(M+names))
    print("log:",s.call("get_console_output")[0].get("text"))
finally: s.close()
