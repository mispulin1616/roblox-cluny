"""Vyfoti vsechna zviratka na vode ve svetle jejich oblasti (v Edit, po sobe uklidi). python tools/tests/portraits.py [predpona]"""
import sys,pathlib; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio(); pre=(sys.argv[1] if len(sys.argv)>1 else "")+"p_"
HEAD='''local Sh=game.ReplicatedStorage.Shared:Clone() Sh.Parent=game.ServerStorage Sh.Name="TmpShared"
local C,M=require(Sh.Config),require(Sh.Mood) local L=require(game.StarterPlayer.StarterPlayerScripts.Client.Looks:Clone()) '''
try:
    for z in (1,2,3,4):
        r=s.lua(HEAD+'''local z=%d local Z=C.ZONES[z] local at
for a=0,350,10 do local r=(Z.inner+Z.outer)/2 local p=Vector3.new(math.cos(math.rad(a))*r,0,math.sin(math.rad(a))*r)
 if #workspace:GetPartBoundsInRadius(p,60)==0 then at=p break end end
at=at or Vector3.new(0,0,(Z.inner+Z.outer)/2)
local old=workspace:FindFirstChild("TmpPortraits") if old then old:Destroy() end
local f=Instance.new("Folder") f.Name="TmpPortraits" f.Parent=workspace local n,names=0,{}
for r=1,6 do local t=game.ReplicatedStorage.CreatureModels:FindFirstChild("z"..z.."_r"..r) if t then
 local m=t:Clone() local pos=at+Vector3.new(n*60,0,0) m.Parent=f m:PivotTo(CFrame.new(pos)*CFrame.Angles(0,math.rad(28),0))
 m:ScaleTo(1.3) L.glow(m,L.LIGHT[z]) L.ring(m,pos+Vector3.new(0,.35,0),8.5+r*.6,C.RARITIES[r].color)
 names[#names+1]=t.Name..","..pos.X..","..pos.Z..","..t.PrimaryPart.Size.Y n+=1 end end
game:GetService("ContentProvider"):PreloadAsync(f:GetChildren()) task.wait(3) M.apply(z,0) Sh:Destroy() return table.concat(names,";")'''%z)
        for row in r.strip().split(";"):
            n,x,zz,h=row.split(","); x,zz,h=float(x),float(zz),float(h)*1.3
            s.shot(pre+n,[x,h*.55+2.2,zz-(5+h*1.35),x,h*.42,zz],"Edit")
finally:
    print(s.lua(HEAD+'local f=workspace:FindFirstChild("TmpPortraits") if f then f:Destroy() end M.apply(0,0) Sh:Destroy() return "uklizeno"')); s.close()
