import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
ST='''local p=game.Players:GetPlayers()[1] local D=require(game.ServerScriptService.Server.Data)
return "module instance differs from game scripts"'''
NEAR='''local p=game.Players.LocalPlayer local r=p.Character.HumanoidRootPart local best,bd
for _,m in workspace.MyCreatures:GetChildren() do if m:IsA("Model") then local d=(m.Ring.Position-r.Position).Magnitude if not bd or d<bd then best,bd=m,d end end end
if not best then return "none" end local b=workspace.Boats.Boat local c=b.Root.CFrame b:PivotTo(c.Rotation+best.Ring.Position+Vector3.new(0,1,0)-c.LookVector*Vector3.new(1,0,1)*14) task.wait(.2) local cam=workspace.CurrentCamera cam.CFrame=CFrame.lookAt(r.Position+Vector3.new(0,9,0)-c.LookVector*14,best.Ring.Position) task.wait(.6) local _,on=cam:WorldToViewportPoint(best.Ring.Position) _G.key=best.Ring.ProximityPrompt:GetAttribute('CreatureKey') return tostring(on)..' '..best.Name.." "..math.floor(bd).." count "..#workspace.MyCreatures:GetChildren()'''
HUD='''local t={} for _,l in game.Players.LocalPlayer.PlayerGui.Hud:GetDescendants() do if l:IsA("TextLabel") and l.Visible and l.Text~="" and #t<8 then table.insert(t,l.Text) end end return table.concat(t," | ")'''
try:
    k=lambda *a: s.call("user_keyboard_input",datamodel_type="Client",actions=list(a))
    Q="local h=game.Players.LocalPlayer.Character.Humanoid return tostring(h.SeatPart)"
    print("pred F",s.lua(Q,"Client")); k({"action":"keyPress","key_code":"F"}); time.sleep(1.5); print("po F",s.lua(Q,"Client"))
    for i in range(4):
        print(s.lua(NEAR,"Client"), s.lua(Q,"Client"))
        if i==0: s.shot("near")
        k({"action":"keyDown","key_code":"E"},{"action":"wait","wait_time_ms":1800},{"action":"keyUp","key_code":"E"}); time.sleep(.3)
        if i==0: s.shot("caught")
        print(s.lua(HUD,"Client"))
    s.shot("full")
    s.lua('workspace.Boats.Boat:PivotTo(CFrame.new(22,1.2,270))',"Client"); time.sleep(1.2)
    print(s.lua(HUD,"Client")); s.shot("deposit")
    print(s.call("get_console_output")[0].get("text"))
finally: s.close()
