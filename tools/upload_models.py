"""Nahraje modely ze slozky models na Roblox ucet a zapise cisla do models/assets.json. python tools/upload_models.py z1_r1 ..."""
import sys,json,time,pathlib; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
from studio import Studio, ROOT
f=ROOT/"models/assets.json"; ids=json.loads(f.read_text()) if f.exists() else {}
s=Studio()
def api(**a):
    t="\n".join(c.get("text","") for c in s.call("open_cloud_invoke",**a)); print(t[:600]); return t
def find(o,k):
    if isinstance(o,str):
        try: o=json.JSONDecoder().raw_decode(o[o.index("{"):])[0]
        except Exception: return None
    if isinstance(o,dict):
        if k in o: return o[k]
        o=list(o.values())
    if isinstance(o,list):
        for v in o:
            r=find(v,k)
            if r is not None: return r
try:
    user=s.lua('return tostring(game:GetService("StudioService"):GetUserId())').strip()
    for slot in sys.argv[1:]:
        slot,_,known=slot.partition("=")  # z1_r1=<cislo operace> jen dohleda uz odeslany model
        if slot in ids: print(slot,"uz je nahrany"); continue
        t=json.dumps({"operationId":known}) if known else api(method="POST",endpoint="/assets/v1/assets",body=json.dumps({"request":{"assetType":"Model","displayName":"Cluny "+slot,"description":"Sea creature model","creationContext":{"creator":{"userId":user}}}}),files=[{"name":"fileContent","path":str(ROOT/"models"/(slot+".glb"))}],scopes=["asset:read","asset:write"])
        op=find(t,"operationId") or (find(t,"path") or "").split("/")[-1]
        if not op: print("NEPROSLO",slot); break
        for _ in range(20):
            time.sleep(3); t=api(method="GET",endpoint="/assets/v1/operations/"+op,scopes=["asset:read"])
            if find(t,"assetId"): ids[slot]=str(find(t,"assetId")); f.write_text(json.dumps(ids,indent=1)); break
        if slot not in ids: print("BEZ CISLA",slot); break
finally: s.close()
