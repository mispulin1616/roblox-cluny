"""Dvojita sit: jeden chyt = dve zviratka, plny kosik se neprekroci. python tools/tests/twin.py"""
import sys, pathlib, time
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s = Studio()
A = 'local A=game.ReplicatedStorage.Remotes.Action local p=game.Players.LocalPlayer '
try:
    s.call("start_stop_play", is_start=True); time.sleep(9)
    for reb in range(3):
        s.lua(f'game.Players:GetPlayers()[1]:SetAttribute("TestCoins",{int(5e9)+reb})', "Server"); time.sleep(1)
        print(s.lua(A + f'local E=require(game.ReplicatedStorage.Shared.Economy) for t=E.voyage({reb}).boat+1,E.bestBoat({reb}) do task.wait(.4) A:InvokeServer("buyBoat",t) end task.wait(1.1) local a,b=A:InvokeServer("rebirth",{reb}) return tostring(b)', "Client"))
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestCoins",6000000000)', "Server"); time.sleep(1)
    s.lua(A + 'local E=require(game.ReplicatedStorage.Shared.Economy) for t=E.voyage(3).boat+1,7 do task.wait(.4) A:InvokeServer("buyBoat",t) end', "Client")
    s.lua('local z=require(game.ReplicatedStorage.Shared.Config).ZONES[1] game.Players:GetPlayers()[1].Character:PivotTo(CFrame.new(0,6,z.outer-30))', "Server"); time.sleep(5)
    s.lua(A + 'A:InvokeServer("boat")', "Client"); time.sleep(2)
    # kazdy chyt (i magnetem) = jedna odpoved serveru; dvojita sit posle zpravu navic
    print(s.lua(A + """local b for _,m in workspace.Boats:GetChildren() do if m:GetAttribute("Owner")==p.UserId then b=m end end
local got=0 game.ReplicatedStorage.Remotes.Notice.OnClientEvent:Connect(function(k) if k=="twin" then got+=1 end end)
local C=require(game.ReplicatedStorage.Shared.Config).ZONES[1] local R=(C.inner+C.outer)/2
local function bag() for _,t in p.PlayerGui.Hud:GetDescendants() do if t:IsA("TextLabel") then local a,c=t.Text:match("^(%d+)%s*/%s*(%d+)$") if a then return tonumber(a),tonumber(c) end end end return 0,0 end
local start,top=bag(),0 for i=0,30 do local a=i*0.7 b:PivotTo(CFrame.new(math.cos(a)*(R+i%3*70-70),1.2,math.sin(a)*(R+i%3*70-70))) task.wait(1)
 for _,m in workspace.MyCreatures:GetChildren() do local c=m:FindFirstChildWhichIsA("ProximityPrompt",true) if c and m.Name:match("^z1_r[12]") then local at=c.Parent.Position b:PivotTo(CFrame.new(at.X+9,1.2,at.Z)) task.wait(.4) A:InvokeServer("catch",c:GetAttribute("CreatureKey")) task.wait(.6) break end end
 local n,c=bag() top=math.max(top,n) if n>=c then break end end
local n,c=bag() return "kosik "..start.." -> "..n.." z "..c..", nejvic "..top..", z toho druhou siti "..got""", "Client"))
finally: s.call("start_stop_play", is_start=False); s.close()
