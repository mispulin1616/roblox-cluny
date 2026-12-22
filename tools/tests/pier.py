"""Vyfoti molo (Edit). python tools/tests/pier.py pred|po"""
import sys,pathlib; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio(); pre=sys.argv[1]
V={"vstup":(0,15,176,0,7,225),"zboku":(62,24,214,0,4,275),"paluba":(4,9.5,222,-3,4,262),"konec":(26,15,372,-2,5,334),"zvody":(34,5,262,4,3,244),"shora":(48,70,220,0,3,280)}
try:
    for n,c in V.items():
        if len(sys.argv)<3 or n in sys.argv[2:]: s.shot(f"molo_{pre}_{n}",list(c),"Edit")
finally: s.close()
