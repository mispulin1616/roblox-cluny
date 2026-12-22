"""Vlozi nahrane modely (models/assets.json) do ReplicatedStorage.CreatureModels. python tools/place_models.py"""
import sys,json,pathlib; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
from studio import Studio, ROOT
ids=json.loads((ROOT/"models/assets.json").read_text()); s=Studio()
try:
    print(s.lua('for _,m in workspace:GetChildren() do if m.Name:match("^z%d_r%d$") then m:Destroy() end end return "cisto"'))
    for slot,i in ids.items():
        t=s.call("insert_asset",datamodel_type="Edit",assetId=i,assetType="Model",assetName=slot,parentPath="game.Workspace")[0].get("text","")
        if '"success"' not in t: print("NEVLOZENO",slot,t[:300])
    print(s.lua((ROOT/"tools/setup_creatures.luau").read_text(encoding="utf-8")))
    print(s.lua('''local o={} for _,m in game.ReplicatedStorage.CreatureModels:GetChildren() do local b=m.PrimaryPart
o[#o+1]=m.Name.." "..tostring(b.Size).." tex="..tostring(b.TextureID~="").." parts="..#m:GetDescendants() end table.sort(o) return table.concat(o,"\\n")'''))
finally: s.close()
