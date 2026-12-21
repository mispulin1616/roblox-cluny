# dotyk: tlacitko Clun a packa; ovladac: hodnota packy pres InputAction
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
C=lambda b: print(s.lua(b,"Client"))
D='local v=game:GetService("StudioDeviceSimulatorService") '
V='local r=game.Players.LocalPlayer.Character.HumanoidRootPart local h=r.Parent.Humanoid return "seat "..tostring(h.SeatPart).." vel "..tostring(r.AssemblyLinearVelocity).." steer "..(h.SeatPart and h.SeatPart.SteerFloat.." thr "..h.SeatPart.ThrottleFloat or "")'
M=lambda *a: s.call("user_mouse_input",datamodel_type="Client",actions=list(a))[0].get("text","")[:300]
try:
    C(D+'for _,id in v:GetDeviceListAsync() do if v:GetDeviceInfoAsync(id).Name=="iPhone 7" then v:SetDeviceAsync(id) task.wait(1) end end return tostring(game:GetService("UserInputService").PreferredInput)')
    print(M({"action":"moveTo","instance_path":"LocalPlayer.PlayerGui.Hud.Frame.Frame"} ) if 0 else "")
    C('local b=game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild("🚤\\nBoat",true) return tostring(b and b.AbsolutePosition).." "..tostring(b and b.AbsoluteSize).." "..tostring(b and b.Text)')
    c=s.lua('local b=game.Players.LocalPlayer.PlayerGui.Hud:FindFirstChild("🚤\\nBoat",true) local p=b.AbsolutePosition+b.AbsoluteSize/2+game:GetService("GuiService"):GetGuiInset() return p.X..","..p.Y',"Client")
    x,y=map(float,c.split(",")); print(M({"action":"mouseButtonClick","mouse_button":"left","x":x,"y":y})); time.sleep(1.5); C(V)
    print(M({"action":"mouseButtonDown","mouse_button":"left","x":110,"y":290},{"action":"wait","wait_time_ms":200},{"action":"moveTo","x":110,"y":260},{"action":"wait","wait_time_ms":100},{"action":"moveTo","x":110,"y":220},{"action":"wait","wait_time_ms":1500}))
    C(V); s.shot("touch")
    M({"action":"mouseButtonUp","mouse_button":"left","x":110,"y":220}); time.sleep(1.5); C(V)
    C('local a=game.ReplicatedStorage.Inputs.Play.Stick local ok,e=pcall(function() a:Fire(Vector2.new(0,1)) end) task.wait(1.5) local r=game.Players.LocalPlayer.Character.HumanoidRootPart local x="stick "..tostring(ok).." "..tostring(e).." state "..tostring(a:GetState()).." vel "..r.AssemblyLinearVelocity.Magnitude pcall(function() a:Fire(Vector2.zero) end) return x')
    C(D+'v:StopSimulationAsync() return "sim off"')
    print(s.call("get_console_output")[0].get("text"))
finally: s.close()
