"""Projde molo: od brany na konec, po obou stranach, z vody po schodech, vylozeni kosiku, nastup do clunu. Spustit ve hre."""
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
GO='''local h=game.Players.LocalPlayer.Character.Humanoid local r=h.Parent.HumanoidRootPart
if %s then h.Sit=false task.wait(.2) h.Parent:PivotTo(CFrame.new(%s)) task.wait(1) end
local to=Vector3.new(%s) local low,t=99,os.clock()
while os.clock()-t<14 do h:MoveTo(to) task.wait(.1) low=math.min(low,r.Position.Y) if ((r.Position-to)*Vector3.new(1,0,1)).Magnitude<2.5 then return "OK  y="..math.floor(r.Position.Y*10)/10 .." nejnize="..math.floor(low*10)/10 end if h.FloorMaterial~=Enum.Material.Air and r.AssemblyLinearVelocity.Magnitude<.5 and os.clock()-t>3 then h.Jump=true end end
return "NEDOSEL "..tostring(r.Position)'''
def go(name,to,start=None): print(name, s.lua(GO%("true" if start else "false", start or "0,0,0", to),"Client"))
try:
    go("z ostrova na plosinu","0,6,250","0,10,165"); go("pres plosinu na konec","0,6,334"); go("k dalekohledu","2,6,343")
    go("zpet na breh","0,8,170"); go("po pravem kraji","6,6,320","6,10,196"); go("po levem kraji","-6,6,320","-6,10,196")
    go("z vody vpravo","0,6,222.5","20,1,222.5"); go("z vody vlevo","0,6,222.5","-20,1,222.5"); go("od clunu","0,6,238","0,8,300")
    r=s.lua('local ok,m=game.ReplicatedStorage.Remotes.Action:InvokeServer("boat") task.wait(2) local h=game.Players.LocalPlayer.Character.Humanoid local b=h.SeatPart and h.SeatPart.Parent return tostring(ok).." sedi="..tostring(h.SeatPart~=nil).." clun "..tostring(b and b:GetPivot().Position)',"Client"); print("nastup",r)
    s.shot("molo_clun")
finally: s.close()
