"""Vlozi nahrane modely (models/assets.json) do ReplicatedStorage (CreatureModels, BossModels, PetModels). python tools/place_models.py [z1_r3 boss_z1 ...]
Mazlicky (pet...) vkladej vzdy vsech deset najednou."""
import sys,json,pathlib; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
from studio import Studio, ROOT
ids=json.loads((ROOT/"models/assets.json").read_text()); s=Studio(); want=sys.argv[1:] or list(ids)
try:
    print(s.lua('for _,m in workspace:GetChildren() do if m.Name:match("^z%d_r%d$") or m.Name:match("^boss_z%d$") or m.Name:match("^pet%d%l?$") then m:Destroy() end end return "cisto"'))
    for slot in want:
        i=ids[slot]
        t=s.call("insert_asset",datamodel_type="Edit",assetId=i,assetType="Model",assetName=slot,parentPath="game.Workspace")[0].get("text","")
        if '"success"' not in t: print("NEVLOZENO",slot,t[:300])
    print(s.lua((ROOT/"tools/setup_creatures.luau").read_text(encoding="utf-8")))
    print(s.lua('''local o={} for _,n in {"CreatureModels","BossModels","PetModels"} do local f=game.ReplicatedStorage:FindFirstChild(n) for _,m in f and f:GetChildren() or {} do local b=m.PrimaryPart
o[#o+1]=m.Name.." "..tostring(b.Size).." tex="..tostring(b.TextureID~="").." parts="..#m:GetDescendants() end end table.sort(o) return table.concat(o,"\\n")'''))
finally: s.close()
