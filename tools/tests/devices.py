import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
C=lambda b: print(s.lua(b,"Client"))
D='local v=game:GetService("StudioDeviceSimulatorService") '
try:
    C(D+'local o={} for _,id in v:GetDeviceListAsync() do local i=v:GetDeviceInfoAsync(id) table.insert(o,i.Name) end return table.concat(o,", ")')
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestCoins",90000000)',"Server")
    C('local A=game.ReplicatedStorage.Remotes.Action local o={} for _,k in {"motor","basket","luck","net"} do for i=1,11 do task.wait(.15) local ok,m=A:InvokeServer("upgrade",k) if i>9 then table.insert(o,k.." "..tostring(ok).." "..tostring(m)) end end end return table.concat(o,"\\n")')
    k=lambda key: s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":"keyPress","key_code":key}])
    for tag in sys.argv[1:]:
        C(D+f'for _,id in v:GetDeviceListAsync() do if v:GetDeviceInfoAsync(id).Name=="{tag}" then v:SetDeviceAsync(id) task.wait(.5) pcall(function() v:SetOrientationAsync(Enum.ScreenOrientation.LandscapeLeft) end) task.wait(.5) return tostring(workspace.CurrentCamera.ViewportSize).." "..tostring(game:GetService("UserInputService").PreferredInput) end end return "nenalezeno"')
        n=tag.replace(" ","_"); C('game.Players.LocalPlayer.PlayerGui.Hud.Enabled=true return ""')
        k("F"); time.sleep(1.2); s.shot("d_"+n); k("B"); time.sleep(.4); s.shot("d_"+n+"_book"); k("Q")
    print(s.call("get_console_output")[0].get("text"))
finally: s.close()
