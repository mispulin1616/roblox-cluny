"""Vyfoti bosse na vode v jejich oblasti a vsech 24 mazlicku v rade (v Edit, po sobe uklidi). python tools/tests/lineup.py"""
import sys,pathlib; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
HEAD='''local Sh=game.ReplicatedStorage.Shared:Clone() Sh.Parent=game.ServerStorage Sh.Name="TmpShared"
local C,M=require(Sh.Config),require(Sh.Mood) local L=require(game.StarterPlayer.StarterPlayerScripts.Client.Looks:Clone())
local old=workspace:FindFirstChild("TmpLineup") if old then old:Destroy() end local f=Instance.new("Folder") f.Name="TmpLineup" f.Parent=workspace '''
WAIT=' game:GetService("ContentProvider"):PreloadAsync(f:GetChildren()) task.wait(3) '
try:
    for z in (1,2,3,4):
        r=s.lua(HEAD+'''local z=%d local Z=C.ZONES[z] local at
for a=0,350,10 do local r=(Z.inner+Z.outer)/2 local p=Vector3.new(math.cos(math.rad(a))*r,0,math.sin(math.rad(a))*r) if #workspace:GetPartBoundsInRadius(p,60)==0 then at=p break end end
at=at or Vector3.new(0,0,(Z.inner+Z.outer)/2) local m=L.boss(z) m.Parent=f m:PivotTo(CFrame.new(at)*CFrame.Angles(0,math.rad(28),0))'''%z+WAIT+'M.apply(z,0) Sh:Destroy() return at.X..","..at.Z')
        x,zz=map(float,r.strip().split(",")); s.shot("boss_%d"%z,[x,11,zz-34,x,8,zz],"Edit")
    r=s.lua(HEAD+'''M.apply(0,0) local pen=workspace.Island.Pens:GetChildren()[1].Floor local top=pen.CFrame*CFrame.new(0,pen.Size.Y/2,0)
for e=1,4 do for r=1,6 do local m=game.ReplicatedStorage.PetModels["e"..e.."_r"..r]:Clone() m:ScaleTo(.95) m.Parent=f m:PivotTo(top*CFrame.new((r-3.5)*5,0,(e-2.5)*5.2-1)*CFrame.Angles(0,math.rad(20),0)) end end'''+WAIT+'''Sh:Destroy() local a,b=(top*CFrame.new(0,11,-19)).Position,(top*CFrame.new(0,0,-1)).Position return table.concat({a.X,a.Y,a.Z,b.X,b.Y,b.Z},",")''')
    s.shot("mazlicci",list(map(float,r.strip().split(","))),"Edit")
finally:
    print(s.lua(HEAD+'f:Destroy() M.apply(0,0) Sh:Destroy() return "uklizeno"')); s.close()
