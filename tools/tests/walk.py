# vystoupit z clunu na molo, dojit ke stanku a otevrit obchod; z vody po schudkach
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
P='return tostring(game.Players.LocalPlayer.Character.HumanoidRootPart.Position)'
try:
    k=lambda *a: s.call("user_keyboard_input",datamodel_type="Client",actions=list(a))
    k({"action":"keyPress","key_code":"Space"}); time.sleep(1); print("po skoku",s.lua(P,"Client"))
    s.lua('game.Players.LocalPlayer.Character:PivotTo(CFrame.new(26,0,120)) return ""',"Client"); time.sleep(.5)
    for n,(x,y,z) in {"molo":(0,6,120),"spawn":(0,13,20),"stanek":(-15,13,-10)}.items():
        print(n, s.call("character_navigation",datamodel_type="Client",x=x,y=y,z=z)[0].get("text","")[:120], s.lua(P,"Client"))
    k({"action":"keyDown","key_code":"E"},{"action":"wait","wait_time_ms":300},{"action":"keyUp","key_code":"E"}); time.sleep(.5); s.shot("shop")
finally: s.close()
