# zustavaji po zavreni oken drahe veci? A: jen okna, B: jen simulace mobilu
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
M='local S=game:GetService("Stats") local c=workspace.CurrentCamera c.CameraType=Enum.CameraType.Scriptable c.CFrame=CFrame.lookAt(Vector3.new(0,32,30),Vector3.new(0,22,-30)) task.wait(1.2) return S.SceneTriangleCount.." / "..S.SceneDrawcallCount.." "..tostring(c.ViewportSize)'
D='local v=game:GetService("StudioDeviceSimulatorService") '
m=lambda t: print(t,s.lua(M,"Client"))
k=lambda key: s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":"keyPress","key_code":key}])
try:
    m("zacatek")
    for _ in range(3):
        for key in "BP": k(key); time.sleep(.3); k("Q"); time.sleep(.3)
    m("po oknech")
    for n in ("iPhone 7",):
        s.lua(D+f'for _,id in v:GetDeviceListAsync() do if v:GetDeviceInfoAsync(id).Name=="{n}" then v:SetDeviceAsync(id) task.wait(1) end end return ""',"Client"); m(n)
    s.lua(D+'v:StopSimulationAsync() return ""',"Client"); time.sleep(1); m("po simulaci")
finally: s.close()
