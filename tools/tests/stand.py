# obchod pres stanek, kamera miri na stanek; okno upgradu a odmitnuti rebirthu s plnym kosikem
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
try:
    k=lambda *a: s.call("user_keyboard_input",datamodel_type="Client",actions=list(a))
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestCoins",3000)',"Server")
    k({"action":"keyPress","key_code":"Space"}); time.sleep(.6)
    s.lua('local p=workspace.Island.Stand_upgrades:GetPivot().Position game.Players.LocalPlayer.Character:PivotTo(CFrame.lookAt(p:Lerp(Vector3.new(0,p.Y,20),.25)+Vector3.new(0,3,0),p+Vector3.new(0,3,0))) task.wait(.5) local r=game.Players.LocalPlayer.Character.HumanoidRootPart.Position workspace.CurrentCamera.CFrame=CFrame.lookAt(r+(r-p).Unit*12+Vector3.new(0,5,0),p+Vector3.new(0,3,0)) task.wait(.6) return ""',"Client")
    s.shot("stand"); k({"action":"keyDown","key_code":"E"},{"action":"wait","wait_time_ms":200},{"action":"keyUp","key_code":"E"}); time.sleep(.5); s.shot("shop")
    print(s.lua('local g=game.Players.LocalPlayer.PlayerGui.Hud local n=0 for _,b in g:GetDescendants() do if b.Name=="Buy" then n+=1 end end return "tlacitek "..n',"Client"))
    print(s.call("get_console_output")[0].get("text"))
finally: s.close()
