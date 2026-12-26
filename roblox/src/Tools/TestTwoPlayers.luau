-- A temporary server Script for a two-player Studio test (see roblox/README.md). It plays through visiting and Liking,
-- then ends the test and hands back what it saw. Never part of the game: the runner deletes it afterwards.
local StudioTestService = game:GetService("StudioTestService")
if StudioTestService:GetTestArgs() ~= "two-players" then
	return
end
local Players = game:GetService("Players")
local out = {}
local function check(name: string, ok: boolean, detail: any?)
	table.insert(out, (if ok then "ok   " else "FAIL ") .. name .. (if detail ~= nil then "  " .. tostring(detail) else ""))
end
local ok, err = pcall(function()
	local t0 = os.clock()
	while #Players:GetPlayers() < 2 and os.clock() - t0 < 240 do
		task.wait(0.5)
	end
	task.wait(14)
	local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
	check("two players joined", a ~= nil and b ~= nil, math.floor(os.clock() - t0) .. " s")
	local debug = script.Parent:WaitForChild("Server").GameServer:WaitForChild("Debug", 10)
	debug:Invoke(a, { coins = 1000, pen = { ["1"] = "tiger" } })
	debug:Invoke(b, { coins = 1000 })
	local plots = {}
	for _, plot in workspace.World.Plots:GetChildren() do
		if plot:GetAttribute("OwnerId") then
			plots[plot:GetAttribute("OwnerId")] = plot
		end
	end
	check("each has a camp of their own", plots[a.UserId] ~= nil and plots[b.UserId] ~= nil and plots[a.UserId] ~= plots[b.UserId])
	debug:Invoke(b, { act = { "Visit", a.UserId } })
	task.wait(1)
	local d = (b.Character:GetPivot().Position - plots[a.UserId].SignBoard.Position).Magnitude
	check("Visit puts b by a's sign", d < 16, string.format("%.0f studs", d))
	local before = b.leaderstats.Coins.Value
	debug:Invoke(b, { act = { "LikeCamp", a.UserId } })
	check("a has 1 Like, on the sign too", a:GetAttribute("Likes") == 1 and plots[a.UserId].SignBoard:FindFirstChild("SignText", true).Text:find("1 Like") ~= nil, plots[a.UserId].SignBoard:FindFirstChild("SignText", true).Text:gsub("\n", " | "))
	check("b was paid 100 or more", b.leaderstats.Coins.Value >= before + 100, b.leaderstats.Coins.Value - before)
	debug:Invoke(b, { act = { "LikeCamp", a.UserId } })
	check("a second Like on the same day does nothing", a:GetAttribute("Likes") == 1)
	debug:Invoke(a, { act = { "LikeCamp", a.UserId } })
	check("Liking yourself does nothing", a:GetAttribute("Likes") == 1)
	b.Character:PivotTo(CFrame.new(workspace.World:GetAttribute("Hub") + Vector3.new(0, 120, 400)))
	task.wait(0.3)
	debug:Invoke(b, { act = { "Visit", a.UserId } })
	task.wait(0.5)
	check("no Visit from out in the jungle", (b.Character:GetPivot().Position - plots[a.UserId].SignBoard.Position).Magnitude > 150)
	debug:Invoke(b, { act = { "Visit", 123456 } })
	-- friends, a party, and a plant only one of them may have
	debug:Invoke(a, { set = { rushLeft = 0 } })
	local alone = a:GetAttribute("Income")
	debug:Invoke(a, { friend = b })
	debug:Invoke(a, {})
	check("a friend on the server adds 10%", math.abs(a:GetAttribute("Income") - alone * 1.1) <= 1, alone .. " to " .. a:GetAttribute("Income"))
	debug:Invoke(b, { receipt = { key = "party", purchase = "two-1" } })
	debug:Invoke(a, {})
	check("b's Party Rush doubles a's camp too", math.abs(a:GetAttribute("Income") - alone * 2.2) <= 2, a:GetAttribute("Income"))
	-- one animal, two hunters
	do
		local AnimalService = require(script.Parent.Server.AnimalService)
		b.Character:PivotTo(a.Character:GetPivot() * CFrame.new(4, 0, 0))
		task.wait(0.4)
		debug:Invoke(a, { coins = 0, set = { foundAnimals = {} }, animal = { id = "wildboar", offset = Vector3.new(0, 0, -5) } })
		debug:Invoke(b, { coins = 0, set = { foundAnimals = {} } })
		local function swing(who: Player, dmg: number)
			for _, x in workspace.Animals:GetChildren() do
				if x:GetAttribute("Species") == "wildboar" and x:GetAttribute("State") ~= "dead" and x:GetAttribute("State") ~= "pen" and (x.Position - who.Character:GetPivot().Position).Magnitude < 40 then
					who.Character:PivotTo(CFrame.lookAt(who.Character:GetPivot().Position, Vector3.new(x.Position.X, who.Character:GetPivot().Position.Y, x.Position.Z)))
				end
			end
			AnimalService.swing(who, { cooldown = 0, dmg = dmg, range = 40 })
		end
		local lastA, lastB = debug:Invoke(a, { peek = "coins" }), debug:Invoke(b, { peek = "coins" })
		swing(b, 13) -- a twentieth of its 260 health: half pay
		swing(a, 400)
		local gainA, gainB = debug:Invoke(a, { peek = "coins" }) - lastA, debug:Invoke(b, { peek = "coins" }) - lastB
		check("both hunters are paid: 120 and 60", gainA == 120 and gainB == 60, gainA .. " and " .. gainB)
		local theirs = false
		for _, x in workspace.Animals:GetChildren() do
			theirs = theirs or (x:GetAttribute("State") == "dead" and x:GetAttribute("Hunter") == a.UserId)
		end
		check("it is a's to carry, since a did the most", theirs)
		check("the Index entry takes a tenth of its health", debug:Invoke(a, { peek = "foundAnimals" }).wildboar == true and debug:Invoke(b, { peek = "foundAnimals" }).wildboar == nil)
	end
	a.Character:PivotTo(CFrame.new(110, 18, 809))
	task.wait(1.5)
	debug:Invoke(a, { bag = { { p = "durian" } }, set = { gathers = 30 } })
	a.Character.Humanoid.Health = 0
	task.wait(1)
	local bag = workspace.Dropped:FindFirstChild("Bag")
	check("a's bag lies in the jungle under a's name", bag ~= nil and bag:GetAttribute("OwnerId") == a.UserId)
	debug:Invoke(b, { find = { p = "jade_vine" } })
	debug:Invoke(a, { boards = true })
	local rows = workspace.World.Boards.Income.Board.Front.Rows
	check("the income board lists a first", rows.Row1.PlayerName.Text == a.DisplayName, rows.Row1.PlayerName.Text .. " " .. rows.Row1.Score.Text)
	local h = 0
	for _ = 1, 90 do
		h += game:GetService("RunService").Heartbeat:Wait()
	end
	check("server steps a second", true, math.floor(90 / h))
end)
if not ok then
	table.insert(out, "stopped: " .. tostring(err))
end
StudioTestService:EndTest(table.concat(out, "\n"))
