# boss: varovani, honicka, unik, chyceni; ztrati se jen kosik
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
S=lambda c: s.lua(c,"Server")
ST='local r=workspace.Bosses.Boss1.Root local p=game.Players:GetPlayers()[1] local h=p.Character.HumanoidRootPart local L=p.leaderstats return r:GetAttribute("Mode").." t="..r:GetAttribute("Target").." d="..math.floor((r.Position-h.Position).Magnitude).." seat="..tostring(p.Character.Humanoid.SeatPart).." pearls="..L.Pearls.Value.." coins="..L.Coins.Value.." r="..math.floor((h.Position*Vector3.new(1,0,1)).Magnitude)'
CATCH='''local P=game.Players.LocalPlayer local A=game.ReplicatedStorage.Remotes.Action A:InvokeServer("boat") task.wait(1.7)
local b for _,m in workspace.Boats:GetChildren() do if m:GetAttribute("Owner")==P.UserId then b=m end end
local boss=workspace.Bosses.Boss1.Root b:PivotTo(CFrame.new(0,1.2,420)) task.wait(1.2)
local n=0 for _,c in workspace.MyCreatures:GetDescendants() do if c:IsA("ProximityPrompt") and n<2 then local at=c.Parent.Position b:PivotTo(CFrame.new(at.X+9,1.2,at.Z)) task.wait(.9) local ok,m=A:InvokeServer("catch",c:GetAttribute("CreatureKey")) if ok then n+=1 end end end return "chyceno "..n'''
# boss zustane za zadi clunu, clun miri pryc od nej
TO='local P=game.Players.LocalPlayer local b for _,m in workspace.Boats:GetChildren() do if m:GetAttribute("Owner")==P.UserId then b=m end end local k=b.Root.CFrame.LookVector*Vector3.new(1,0,1) local r=workspace.Bosses.Boss1.Root.Position*Vector3.new(1,0,1) b:PivotTo(CFrame.lookAt(r+k*%d+Vector3.new(0,1.2,0),r+k*900+Vector3.new(0,1.2,0))) return ""'
D='local h=game.Players.LocalPlayer.PlayerGui.Hud local o="" for _,x in h:GetDescendants() do if x:IsA("TextLabel") and x.Visible and (x.Text:find("chasing") or x.Text:find("sees you") or x.Text:find("caught you") or x.Text:find("got away")) then o=o..x.Text:gsub("\\n"," ").." v="..tostring(x.Parent:IsA("GuiObject") and x.Parent.Visible).."; " end end return o'
try:
    print("bez zviratek:"); s.lua(CATCH.split("local n=0")[0]+'return ""',"Client"); s.lua(TO%90,"Client"); time.sleep(3); print(S(ST))
    print(s.lua(CATCH.replace('A:InvokeServer("boat") task.wait(1.7)',''),"Client")); print(S(ST))
    s.lua(TO%110,"Client"); time.sleep(1); print("1s",S(ST),s.lua(D,"Client")); s.shot("boss_warn")
    s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":"keyDown","key_code":"W"}]); time.sleep(4); print("ujizdim",S(ST),s.lua(D,"Client")); s.shot("boss_chase")
    for _ in range(12):
        time.sleep(1); t=S(ST)
        if "chase" not in t: break
    print("unik",t,s.lua(D,"Client")); s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":"keyUp","key_code":"W"}])
finally: s.close()
