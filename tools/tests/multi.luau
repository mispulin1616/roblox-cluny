-- Tri hraci najednou: vlastni ohrady, cluny, mazlicci, odchod a novy hrac. Docasne skripty se po testu smazou.
-- POZOR: otevre nekolik oken Studia. Spoustet jen po domluve s uzivatelem.
local SSS, SPS, RS = game:GetService("ServerScriptService"), game:GetService("StarterPlayer").StarterPlayerScripts, game:GetService("ReplicatedStorage")
local r = Instance.new("RemoteEvent") r.Name = "MultiReport" r.Parent = RS
local c = Instance.new("LocalScript") c.Name = "MultiClient"
c.Source = [==[
local RS, P = game:GetService("ReplicatedStorage"), game:GetService("Players")
local me, A = P.LocalPlayer, RS:WaitForChild("Remotes"):WaitForChild("Action")
while not me:GetAttribute("TestPearls") do task.wait(0.2) end
task.wait(2)
local hatched = 0
for i = 1, 3 do task.wait(0.6) if A:InvokeServer("hatch", 1) then hatched += 1 end end
task.wait(3)
local seen = #workspace:WaitForChild("PenPets"):GetChildren()
local boat = A:InvokeServer("boat")
RS.MultiReport:FireServer(hatched, seen, boat)
me:GetAttributeChangedSignal("Leave"):Connect(function() game:GetService("StudioTestService"):LeaveTest() end)
]==]
c.Parent = SPS
local s = Instance.new("Script") s.Name = "MultiServer"
s.Source = [==[
local P, T, RS = game:GetService("Players"), game:GetService("StudioTestService"), game:GetService("ReplicatedStorage")
local log, reports = {}, 0
local function setup(p) while not p:GetAttribute("Loaded") do task.wait(0.1) end p:SetAttribute("TestPearls", 1000) end
P.PlayerAdded:Connect(setup) for _, p in P:GetPlayers() do task.spawn(setup, p) end
RS.MultiReport.OnServerEvent:Connect(function(p, h, seen, boat) reports += 1 table.insert(log, `{p.Name}: hatched {h} seen {seen} boat {boat}`) end)
local function state()
	local out, used = {}, {}
	for i = 1, 6 do local o = workspace.Island.Pens["Pen" .. i]:GetAttribute("Owner") table.insert(out, o) if o ~= 0 then assert(not used[o], "dve ohrady") used[o] = true end end
	local seated, near = 0, math.huge
	local boats = workspace.Boats:GetChildren()
	for i, b in boats do if b.Seat.Occupant then seated += 1 end for j = i + 1, #boats do near = math.min(near, (b.Root.Position - boats[j].Root.Position).Magnitude) end end
	table.insert(log, `pens {table.concat(out, ",")} players {#P:GetPlayers()} boats {#boats} seated {seated} nearest {math.floor(math.min(near, 999))}`)
end
local limit = os.clock() + 45
while reports < 3 and os.clock() < limit do task.wait(0.2) end
task.wait(1.5)
local ok, err = pcall(function()
	state()
	local gone = P:GetPlayers()[2] gone:SetAttribute("Leave", true)
	limit = os.clock() + 10 while #P:GetPlayers() > 2 and os.clock() < limit do task.wait(0.2) end
	task.wait(1) state()
	T:AddPlayers(1)
	limit = os.clock() + 25 while reports < 4 and os.clock() < limit do task.wait(0.2) end
	task.wait(1.5) state()
end)
T:EndTest(table.concat(log, "\n") .. (ok and "" or "\nERR " .. tostring(err)))
]==]
s.Parent = SSS
local ok, result = pcall(function() return game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(3, "multi") end)
r:Destroy() c:Destroy() s:Destroy()
return tostring(ok) .. "\n" .. tostring(result)
