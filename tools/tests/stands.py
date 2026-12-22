"""Vyfoti stanky zepredu (Edit). python tools/tests/stands.py pred|po [jmena]"""
import sys,pathlib; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio(); pre=sys.argv[1]
try:
    for n in sys.argv[2:] or ["boats","upgrades","eggs","rebirth","book"]:
        r=s.lua('''local names,at={"boats","upgrades","eggs","rebirth","book"},nil
local m=workspace.Island["Stand_%s"] local p=m:FindFirstChildWhichIsA("ProximityPrompt",true).Parent.Position
local c=CFrame.lookAt(Vector3.new(p.X,p.Y,p.Z),Vector3.new(0,p.Y,20)) local a,b=c*Vector3.new(9,7,-19),c*Vector3.new(0,5,2) return table.concat({a.X,a.Y,a.Z,b.X,b.Y,b.Z},",")'''%n)
        s.shot(f"stanek_{pre}_{n}",[float(x) for x in r.split(",")],"Edit")
finally: s.close()
