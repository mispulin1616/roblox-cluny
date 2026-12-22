# okno vajicek, vyliknuti a vzhled na malem telefonu
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
D='local v=game:GetService("StudioDeviceSimulatorService") '
try:
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestPearls",5000)',"Server")
    for tag in ["","iPhone 7"]:
        if tag: print(s.lua(D+f'for _,id in v:GetDeviceListAsync() do if v:GetDeviceInfoAsync(id).Name=="{tag}" then v:SetDeviceAsync(id) task.wait(1) end end return tostring(workspace.CurrentCamera.ViewportSize)',"Client"))
        s.lua('local p=workspace.Island.Stand_eggs:GetPivot().Position local H=game.Players.LocalPlayer.Character H:PivotTo(CFrame.new(p+Vector3.new(0,3,10))) task.wait(.4) local r=H.HumanoidRootPart.Position workspace.CurrentCamera.CFrame=CFrame.lookAt(r+Vector3.new(0,5,12),p+Vector3.new(0,3,0)) task.wait(.6) return ""',"Client")
        s.shot("hud"+tag.replace(" ","")); s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":"keyDown","key_code":"E"},{"action":"wait","wait_time_ms":200},{"action":"keyUp","key_code":"E"}]); time.sleep(.5); s.shot("eggs"+tag.replace(" ",""))
        c=s.lua('local best for _,b in game.Players.LocalPlayer.PlayerGui.Hud:GetDescendants() do if b:IsA("TextLabel") and b.Text:upper()=="SPIN!" and b.AbsoluteSize.X>0 then local p=b.AbsolutePosition+b.AbsoluteSize/2 if not best or p.Y<best.Y then best=p end end end return best.X..","..best.Y',"Client"); x,y=map(float,c.split(","))
        s.call("user_mouse_input",datamodel_type="Client",actions=[{"action":"mouseButtonClick","mouse_button":"left","x":x,"y":y}]); time.sleep(1.6); s.shot("hatch"+tag.replace(" ","")); time.sleep(3)
        s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":"keyPress","key_code":"Q"}])
    print(s.lua(D+'v:StopSimulationAsync() return "sim off"',"Client")); print("log:",s.call("get_console_output")[0].get("text"))
    print(s.lua('local t=game:GetService("StudioTestService") local o={} for _,n in {"ExecuteMultiplayerTestAsync","ExecutePlayModeAsync","AddPlayers","EndTest"} do table.insert(o,n.."="..tostring(pcall(function() return (t::any)[n] end))) end return table.concat(o," ")',"Edit"))
finally: s.close()
