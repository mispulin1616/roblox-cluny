# snimky vsech oken: python look.py <pripona> [nazev zarizeni]
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio(); tag=sys.argv[1]; dev=sys.argv[2] if len(sys.argv)>2 else None
D='local v=game:GetService("StudioDeviceSimulatorService") '
C=lambda b: print(s.lua(b,"Client"))
def key(c): s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":"keyPress","key_code":c}]); time.sleep(.8)
def stand(n):
    s.lua(f'local p=workspace.Island.Stand_{n}:GetPivot().Position local H=game.Players.LocalPlayer.Character local to=(Vector3.new(0,p.Y,20)-p).Unit H:PivotTo(CFrame.new(p+to*10+Vector3.new(0,3,0))) task.wait(.3) workspace.CurrentCamera.CFrame=CFrame.lookAt(p+to*24+Vector3.new(0,9,0),p+Vector3.new(0,3,0)) task.wait(.5) return ""',"Client")
    s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":"keyDown","key_code":"E"},{"action":"wait","wait_time_ms":200},{"action":"keyUp","key_code":"E"}]); time.sleep(.7)
try:
    if dev: C(D+f'for _,id in v:GetDeviceListAsync() do if v:GetDeviceInfoAsync(id).Name=="{dev}" then v:SetDeviceAsync(id) task.wait(1) end end')
    s.lua('local p=game.Players:GetPlayers()[1] p:SetAttribute("TestPearls",(p:GetAttribute("TestPearls") or 9000)+1) p:SetAttribute("TestCoins",(p:GetAttribute("TestCoins") or 3000)+1)',"Server")
    s.shot(tag+"_hud")
    for n in ("boats","upgrades","rebirth","eggs"): stand(n); s.shot(f"{tag}_{n}"); key("Q")
    s.lua('local A=game.ReplicatedStorage.Remotes.Action for i=1,3 do A:InvokeServer("hatch",i) task.wait(.5) end return ""',"Client")
    for n,k in (("pets","P"),("book","B")): key(k); s.shot(f"{tag}_{n}"); key("Q")
    if dev: C(D+'v:StopSimulationAsync()')
    print("log:",s.call("get_console_output")[0].get("text"))
finally: s.close()
