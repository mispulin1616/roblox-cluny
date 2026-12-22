"""Vyfoti ohradu ze ctyr mist (Edit). python tools/tests/fence.py pred|po [cislo ohrady]"""
import sys,pathlib; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio(); pre=sys.argv[1]; pen=sys.argv[2] if len(sys.argv)>2 else "2"
V={"cela":((15,15,-50),(0,3,-6)),"detail":((-27,6.5,-31),(-17,2.6,-19)),"zevnitr":((4,8,-4),(-20,2,16)),"branka":((-5,6,-37),(2,6,-18))}
try:
    for n,(a,b) in V.items():
        r=s.lua('local c=workspace.Island.Pens.Pen%s.Floor.CFrame local a,b=c*Vector3.new(%s,%s,%s),c*Vector3.new(%s,%s,%s) return table.concat({a.X,a.Y,a.Z,b.X,b.Y,b.Z},",")'%((pen,)+a+b))
        s.shot(f"plot_{pre}_{n}",[float(x) for x in r.split(",")],"Edit")
finally: s.close()
