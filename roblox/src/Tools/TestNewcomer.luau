-- Studio only: put this in StarterPlayerScripts as a LocalScript and press Play. A first-time player who reads each card for two seconds and
-- then does what it says; the times end up in the workspace attribute "Newbie". Remove it before saving.
local me = game.Players.LocalPlayer
local R = game.ReplicatedStorage:WaitForChild("Remotes")
local GD = require(game.ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameData"))
local M = require(game.ReplicatedStorage.Shared:WaitForChild("MapData"))
local st, log, t0 = nil, {}, os.clock()
local stepWas, seenAt = nil, 0
local function note(t) table.insert(log, ("%5.1f s  %s"):format(os.clock() - t0, t)) workspace:SetAttribute("Newbie", table.concat(log, "\n")) end
R:WaitForChild("State").OnClientEvent:Connect(function(s) st = s
	if s.guide ~= stepWas then stepWas, seenAt = s.guide, os.clock() note(("step %s  coins %d income %d"):format(GD.GUIDE[s.guide] and GD.GUIDE[s.guide].id or "end", s.coins, s.income)) end end)
while not me:GetAttribute("Playing") do task.wait() end
note("playing; camera " .. workspace.CurrentCamera.CameraType.Name) seenAt = os.clock()
while not st do task.wait(0.1) end
local ch = me.Character local hum, root = ch.Humanoid, ch.HumanoidRootPart
local plot for _, p in workspace.World.Plots:GetChildren() do if p:GetAttribute("OwnerId") == me.UserId then plot = p end end
local flat = Vector3.new(1, 0, 1)
local cam0 = workspace.CurrentCamera.CFrame.Position
local function walk(to, near)
	local s = os.clock()
	while ((root.Position - to) * flat).Magnitude > near and os.clock() - s < 16 do
		hum:MoveTo(Vector3.new(to.X, root.Position.Y, to.Z)) task.wait(0.1)
		if root.AssemblyLinearVelocity.Magnitude < 1.5 and os.clock() - s > 0.7 then hum.Jump = true end
	end
end
local function pick(mine)
	local best, d
	for _, m in workspace.Plants:GetChildren() do local o = m:GetAttribute("OwnerId")
		if m.PrimaryPart and ((mine and o == me.UserId) or (not mine and (not o or o == me.UserId))) then local x = (m.PrimaryPart.Position - root.Position).Magnitude if not d or x < d then best, d = m, x end end
	end
	if not best then task.wait(0.5) return end
	walk(best.PrimaryPart.Position, 6)
	local pr = best:FindFirstChildWhichIsA("ProximityPrompt", true)
	if pr then
		local c = workspace.CurrentCamera
		c.CFrame = CFrame.lookAt(c.CFrame.Position, best.PrimaryPart.Position)
		task.wait(0.2) pr:InputHoldBegin() task.wait(pr.HoldDuration + 0.15) pr:InputHoldEnd()
	end
	task.wait(0.5)
end
local function home() walk(plot.Deck.Position, 40) task.wait(0.4) R.Action:FireServer("PlantBest") task.wait(0.6) end
while os.clock() - t0 < 300 do
	local id = GD.GUIDE[st.guide] and GD.GUIDE[st.guide].id
	if os.clock() - seenAt < 2 then task.wait(0.2) continue end
	if id == "pick" or id == "rare" then pick(true) if id == "rare" then home() end
	elseif id == "plant" then home()
	elseif id == "luck" then if st.coins >= st.luckCost then R.Action:FireServer("BuyLuck") task.wait(0.5) else pick(false) if st.bag >= 2 then home() end end
	elseif id == "beds" then pick(false) if st.bag + st.beds >= 4 then home() end
	elseif id == "speed" then if st.coins >= st.speedCost then R.Action:FireServer("BuySpeed") task.wait(0.5) else pick(false) end
	elseif id == "deep" then
		-- to the start of the trail round whatever stands in the way
		local path = game:GetService("PathfindingService"):CreatePath({ AgentRadius = 3, AgentCanJump = true })
		path:ComputeAsync(root.Position, Vector3.new(M.toDeep[7], M.toDeep[8] + 2, M.toDeep[9]))
		for _, w in path:GetWaypoints() do walk(w.Position, 3) end
		note("on the trail, path " .. path.Status.Name)
		for i = 10, #M.toDeep, 3 do walk(Vector3.new(M.toDeep[i], 0, M.toDeep[i + 2]), 7) end note("end of the trail, health " .. math.floor(hum.Health)) pick(true) note("picked")
	elseif id == "home" then R.Action:FireServer("GoHome") task.wait(1.5) R.Action:FireServer("PlantBest") task.wait(1)
	else note("bot stops at " .. tostring(id)) break end
end
note(("coins %d income %d beds %d gathers %d, camera moved %.0f"):format(st.coins, st.income, st.beds, st.gathers, (workspace.CurrentCamera.CFrame.Position - cam0).Magnitude))
