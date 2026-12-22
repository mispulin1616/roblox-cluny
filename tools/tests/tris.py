"""Co stoji nejvic trojuhelniku: na trech mistech schova postupne ruzne veci a zmeri rozdil. python tools/tests/tris.py"""
import sys, pathlib, time
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s = Studio(); A = 'local A=game.ReplicatedStorage.Remotes.Action local p=game.Players.LocalPlayer '
M = '''local S=game:GetService("Stats") local function now() task.wait(.5) local t,d=0,0 for _=1,6 do task.wait() t+=S.SceneTriangleCount d+=S.SceneDrawcallCount end return t/6,d/6 end
local names={} local function add(n,l) names[#names+1]={n,l} end local palms,plants={},{} for _,d in workspace:GetDescendants() do if d:IsA("Model") and d.Name=="Palm" then palms[#palms+1]=d elseif d:IsA("Model") and (d.Name:find("^Bush") or d.Name:find("^Tree") or d.Name:find("^Grass") or d.Name:find("^Flower")) then plants[#plants+1]=d end end
add("palmy "..#palms,palms) add("kere a stromy "..#plants,plants) for _,f in {workspace.Island,workspace.Scenery} do for _,c in f:GetChildren() do if #c:GetDescendants()>60 then add(c.Name,{c}) end end end for _,n in {"MyCreatures","Boats","Bosses","Pens","Currents","Decor"} do local f=workspace:FindFirstChild(n) if f then add(n,{f}) end end
local t0,d0=now() local o={"celkem "..math.floor(t0/1000).."k / "..math.floor(d0)} local r={}
for _,e in names do local ps={} for _,q in e[2] do ps[#ps+1]={q,q.Parent} q.Parent=nil end local t,d=now() for _,q in ps do q[1].Parent=q[2] end if t0-t>6000 then r[#r+1]={t0-t,e[1].." "..math.floor((t0-t)/1000).."k/"..math.floor(d0-d)} end end
table.sort(r,function(a,b) return a[1]>b[1] end) for i=1,math.min(#r,9) do o[#o+1]=r[i][2] end
local L=game:GetService("Lighting") L.GlobalShadows=false local t,d=now() L.GlobalShadows=true o[#o+1]="stiny "..math.floor((t0-t)/1000).."k/"..math.floor(d0-d) return table.concat(o," | ")'''
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    print("ostrov:", s.lua(M, "Client"))
    s.lua(A + 'A:InvokeServer("boat")', "Client"); time.sleep(3); print("molo:", s.lua(M, "Client"))
    s.lua(A + 'local b for _,m in workspace.Boats:GetChildren() do if m:GetAttribute("Owner")==p.UserId then b=m end end b:PivotTo(CFrame.new(75,1.2,423)) task.wait(4)', "Client"); print("more:", s.lua(M, "Client"))
finally: s.call("start_stop_play", is_start=False); s.close()
