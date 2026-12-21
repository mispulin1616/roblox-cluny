# projde vsechna okna a vypise texty, ve kterych zustala cestina
import sys,pathlib,time; sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent.parent))
from studio import Studio
s=Studio()
SCAN='''local bad,n,fit={},0,{} for _,root in {game.Players.LocalPlayer.PlayerGui,workspace} do for _,d in root:GetDescendants() do
local t={} if d:IsA("TextLabel") or d:IsA("TextButton") then t={d.Text} if d:IsA("TextLabel") and d:FindFirstAncestor("Hud") and d.AbsoluteSize.X>0 and not d.TextFits and d.Visible then table.insert(fit,d.Text) end elseif d:IsA("ProximityPrompt") then t={d.ActionText,d.ObjectText} end
for _,x in t do n+=1 for _,c in utf8.codes(x) do if c>=0xC0 and c<=0x17F then table.insert(bad,x) break end end end end end return n.." textu, cesky: "..table.concat(bad," | ").." ; nevejde se: "..table.concat(fit," | ")'''
try:
    s.lua('game.Players:GetPlayers()[1]:SetAttribute("TestCoins",1234567)',"Server")
    for page in ["boats","upgrades","rebirth","eggs"]:
        s.lua(f'''local H=game.Players.LocalPlayer.Character local st=workspace.Island["Stand_{page}"] local p=st:GetPivot().Position H:PivotTo(CFrame.new(p:Lerp(Vector3.new(0,p.Y,20),.25)+Vector3.new(0,3,0))) task.wait(.5) local r=H.HumanoidRootPart.Position workspace.CurrentCamera.CFrame=CFrame.lookAt(r+(r-p).Unit*12+Vector3.new(0,5,0),p+Vector3.new(0,3,0)) task.wait(.6) return ""''',"Client")
        s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":"keyDown","key_code":"E"},{"action":"wait","wait_time_ms":200},{"action":"keyUp","key_code":"E"}]); time.sleep(.5)
        print(page, s.lua(SCAN,"Client")); s.shot("en_"+page)
        s.call("user_keyboard_input",datamodel_type="Client",actions=[{"action":"keyPress","key_code":"Q"}])
    print(s.lua('local o={} for _,v in game.Players:GetPlayers()[1].leaderstats:GetChildren() do table.insert(o,v.Name.."="..v.Value) end return table.concat(o," ")',"Server"))
    print("log:",s.call("get_console_output")[0].get("text"))
finally: s.close()
