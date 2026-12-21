# klavesa F po vystoupeni
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
try:
    k=lambda *a: s.call("user_keyboard_input",datamodel_type="Client",actions=list(a)); ok=0
    k({"action":"keyPress","key_code":"Q"})
    for i in range(6):
        k({"action":"keyPress","key_code":"Space"}); time.sleep(1.7)
        k({"action":"keyPress","key_code":"F"}); time.sleep(1.2)
        r=s.lua('return tostring(game.Players.LocalPlayer.Character.Humanoid.SeatPart)',"Client"); ok+=r=="Seat"; print(i,r)
    print(ok,"/ 6"); print("log:",s.call("get_console_output")[0].get("text"))
finally: s.close()
