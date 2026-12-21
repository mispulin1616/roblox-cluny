# opakovane vystoupit a znovu privolat clun: z mola, z vody, na mori
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
Q='local h=game.Players.LocalPlayer.Character.Humanoid local r=h.Parent.HumanoidRootPart local b=workspace.Boats:FindFirstChild("Boat") return "seat "..tostring(h.SeatPart).." state "..h:GetState().Name.." d "..tostring(b and (b.Root.Position-r.Position).Magnitude)'
try:
    k=lambda *a: s.call("user_keyboard_input",datamodel_type="Client",actions=list(a))
    k({"action":"keyPress","key_code":"Q"})
    ok=0
    for i in range(12):
        k({"action":"keyPress","key_code":"Space"},{"action":"wait","wait_time_ms":[150,600,1700][i%3]})
        if i%4==3: s.lua('game.Players.LocalPlayer.Character:PivotTo(CFrame.new(300,2,200)) return ""',"Client")
        time.sleep(.9)
        r=s.lua('local ok,m=game.ReplicatedStorage.Remotes.Action:InvokeServer("boat") task.wait(1) return tostring(ok).." "..tostring(m)',"Client")
        q=s.lua(Q,"Client"); ok+="seat Seat" in q; print(i,r,q)
    print("usedl",ok,"/ 12")
finally: s.close()
