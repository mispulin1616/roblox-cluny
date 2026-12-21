# naklady: ikony v rozhrani, teren, postava, dohled
import sys,pathlib; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
try:
    print(s.lua('''local S=game:GetService("Stats") local g=game.Players.LocalPlayer.PlayerGui.Hud
local function m() task.wait(.7) return S.SceneTriangleCount,S.SceneDrawcallCount end local o={} local t0,d0=m() table.insert(o,"bezna hra "..t0.." / "..d0)
local function try(n,f,b) f() local t,c=m() table.insert(o,n.." usetri "..(t0-t).." / "..(d0-c)) b() end
try("HUD",function() g.Enabled=false end,function() g.Enabled=true end)
local vis,hid=0,0 for _,v in g:GetDescendants() do if v:IsA("ViewportFrame") then local x,on=v,true while x and x:IsA("GuiObject") do on=on and x.Visible x=x.Parent end if on then vis+=1 else hid+=1 end end end table.insert(o,"viewportu videt "..vis.." skryto "..hid)
local L=game.Players.LocalPlayer.Character local p=L.Parent try("postava",function() for _,d in L:GetDescendants() do if d:IsA("BasePart") then d.LocalTransparencyModifier=1 end end end,function() end)
local I=workspace.Island local q=I.Parent try("ostrov",function() I.Parent=nil end,function() I.Parent=q end)
for _,x in workspace:GetChildren() do if x~=I and x~=L and (x:IsA("Folder") or x:IsA("Model")) and #x:GetDescendants()>20 then local par=x.Parent try(x.Name,function() x.Parent=nil end,function() x.Parent=par end) end end
return table.concat(o,"\\n")''',"Client"))
finally: s.close()
