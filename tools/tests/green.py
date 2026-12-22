"""Vyfoti zelen na ostrove (Edit). python tools/tests/green.py pred|po"""
import sys,pathlib; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio(); pre=sys.argv[1]
V={"prehled":(0,95,-190,0,0,-20),"strom":(48,18,78,20,14,48),"kopecek":(-150,22,-20,-150,14,60),"cesta":(0,17,100,12,12,40),"louka":(-40,16,-60,-100,11,-30),"plaz":(120,22,130,165,8,60)}
try:
    for n,c in V.items(): s.shot(f"zelen_{pre}_{n}",list(c),"Edit")
finally: s.close()
