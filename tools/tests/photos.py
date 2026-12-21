# vyfoti vsechny casti mapy v rezimu uprav: python photos.py [cast nazvu]
import sys,pathlib; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
import math
s=Studio()
V={"m_ostrov":(150,130,300,0,0,20),"m_namesti":(0,16,64,0,9,0),"m_stanek_cluny":(-6,11,0,-26,8,-21),"m_stanek_dilna":(6,11,0,26,8,-21),"m_stanek_rebirth":(-12,11,12,-41,8,2),"m_stanek_knihy":(12,11,12,41,8,2),
"m_ohrada":(50,24,-52,68,4,-97),"m_molo":(40,20,215,-2,4,290),"m_plaz":(120,16,172,95,6,150),"m_plaz2":(-150,18,-150,-85,4,-155)}
try:
    want=sys.argv[1] if len(sys.argv)>1 else ""
    rocks=s.lua('local M=require(game.ReplicatedStorage.Shared:Clone().MapData) local n={} local o={} for _,r in M.rocks do n[r.zone]=(n[r.zone] or -1)+1 if n[r.zone]<3 then table.insert(o,r.zone.."_"..n[r.zone]..","..r.position.X..","..r.position.Z..","..r.radius) end end return table.concat(o,";")')
    for r in rocks.split(";"):
        n,x,z,rad=r.split(","); x,z,rad=float(x),float(z),float(rad); d=math.hypot(x,z); k=(d-rad*3.1)/d; V["r_"+n]=(x*k+14,rad*1.5,z*k,x,rad*.7,z)
    for n,c in V.items():
        if want in n:
            zone=n[2] if n[0]=='r' else 0
            s.lua(f'require(game.ReplicatedStorage.Shared:Clone().Mood).apply({zone},0) return ""')
            s.shot(n,list(c),"Edit")
    s.lua('require(game.ReplicatedStorage.Shared:Clone().Mood).apply(0,0) return ""')
finally: s.close()
