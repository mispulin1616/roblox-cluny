# hleda zvuky v Creator Store, jen od oficialnich knihoven: python tools/find_sound.py "dotaz:min:max" ...
import sys,json; sys.path.insert(0,'tools')
from studio import Studio
s=Studio()
try:
    for spec in sys.argv[1:]:
        q,a,b=spec.split(":"); print("##",q)
        t=s.call("search_asset",query=q,assetType="Audio",audioMinDuration=float(a),audioMaxDuration=float(b),scope="creator_store",priceFilter="free",maxResults=20)[0]["text"]
        try: r=json.loads(t)["results"]
        except Exception: print(t[:200]); continue
        for x in [x for x in r if x["creatorName"] in ("ProSoundEffects","APMOfficial","Roblox","MonstercatOfficial")][:6]:
            print(x["assetId"],x["creatorName"][:4],x["name"],"|",x["description"].split("\n")[0][:90])
finally: s.close()
