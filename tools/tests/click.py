# klik na volne misto v okne ho nesmi zavrit, klik na cenu koupi vajicko, klik mimo zavre
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
I='local g=game.Players.LocalPlayer.PlayerGui.Hud local L=g:FindFirstChildWhichIsA("ScrollingFrame",true) local best for _,b in L:GetDescendants() do if b.Name=="Buy" and (not best or b.AbsolutePosition.Y<best.AbsolutePosition.Y) then best=b end end local w=L.Parent.Parent '
def click(x,y): s.call("user_mouse_input",datamodel_type="Client",actions=[{"action":"mouseButtonClick","mouse_button":"left","x":x,"y":y}]); time.sleep(.5)
def st(t): print(t,s.lua(I+'return "okno "..tostring(w.Visible).." pearls "..game.Players.LocalPlayer.leaderstats.Pearls.Value',"Client"))
try:
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestPearls",5001)',"Server")
    s.lua('local p=workspace.Island.Stand_eggs:GetPivot().Position local H=game.Players.LocalPlayer.Character H:PivotTo(CFrame.new(p+Vector3.new(0,3,10))) task.wait(.4) local r=H.HumanoidRootPart.Position workspace.CurrentCamera.CFrame=CFrame.lookAt(r+Vector3.new(0,5,12),p+Vector3.new(0,3,0)) task.wait(.6) return ""',"Client")
    s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":"keyDown","key_code":"E"},{"action":"wait","wait_time_ms":200},{"action":"keyUp","key_code":"E"}]); time.sleep(.6); st("otevreno")
    x,y,yy=map(float,s.lua(I+'local p=best.AbsolutePosition+best.AbsoluteSize/2 return p.X..","..p.Y..","..(p.Y+best.AbsoluteSize.Y)',"Client").split(","))
    click(x,yy); st("volne misto"); click(x,y); time.sleep(1); s.shot("hatch"); st("koupeno"); time.sleep(3); st("po vyliknuti")
    click(300,500); st("mimo"); print("log:",s.call("get_console_output")[0].get("text"))
finally: s.close()
