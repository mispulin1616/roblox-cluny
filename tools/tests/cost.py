# co stoji nejvic trojuhelniku: postupne schova skupiny dilku a meri rozdil
import sys,pathlib; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
try:
    print(s.lua('''local S=game:GetService("Stats") local P=game.Players.LocalPlayer P.Character:PivotTo(CFrame.new(0,24,20))
local cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=CFrame.lookAt(Vector3.new(0,32,30),Vector3.new(0,22,-30)) task.wait(1)
local function m() task.wait(.5) return S.SceneTriangleCount,S.SceneDrawcallCount end
local o={} local t0,d0=m() table.insert(o,"celkem "..t0.." / "..d0)
local g={} local function add(k,d) g[k]=g[k] or {} table.insert(g[k],d) end
for _,d in workspace:GetDescendants() do if d:IsA("BasePart") and not d:IsA("Terrain") and d.Transparency<1 then local mesh=d:FindFirstChildOfClass("SpecialMesh") local far=(d.Position-cam.CFrame.Position).Magnitude local size=d.Size.Magnitude<3 and "male" or "velke"
add((d:IsA("Part") and d.Shape.Name or d.ClassName)..(mesh and "+oval" or "").." "..size.." "..(far<120 and "blizko" or far<400 and "stred" or "daleko"),d) end end
for k,list in g do local keep={} for _,d in list do keep[d]=d.Parent d.Parent=nil end local t,c=m() table.insert(o,k.." ks "..#list.." troj "..(t0-t).." kresl "..(d0-c)) for d,p in keep do d.Parent=p end end
task.wait(.5) local w={} for _,x in {"Decoration"} do end
game.Lighting.GlobalShadows=false local t,c=m() table.insert(o,"bez stinu "..(t0-t).." / "..(d0-c)) game.Lighting.GlobalShadows=true
return table.concat(o,"\\n")''',"Client"))
finally: s.close()
