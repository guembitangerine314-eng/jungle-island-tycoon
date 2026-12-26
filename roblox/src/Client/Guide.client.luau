-- One next thing to do: the card under the coins, a marker over the place, a trail of lights out to the far rings.
-- Also the name of the ring a player walks into, and the way back to a bag they dropped.
-- The server decides when a step is done and what it pays.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local MapData = require(Shared:WaitForChild("MapData"))
local Ui = require(Shared:WaitForChild("UiKit"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateRemote, NotifyRemote = Remotes:WaitForChild("State"), Remotes:WaitForChild("Notify")
local player = Players.LocalPlayer
local make, label, paper, corner, stroke, tween, coin = Ui.make, Ui.label, Ui.paper, Ui.corner, Ui.stroke, Ui.tween, Ui.coin
local CENTRE = Enum.TextXAlignment.Center

local _, root = Ui.screen("Guide", 4)
local state = nil

----------------------------------------------------------------------------------------------------
-- the words
----------------------------------------------------------------------------------------------------
local function wordsFor(id: string): string
	local touch = Ui.isTouch()
	local use = if touch then "tap its button" else "hold E"
	local click = if touch then "tap" else "click"
	return ({
		pick = "Walk to the plant and " .. use .. ".",
		plant = "Plant it at your camp. Plants earn coins.",
		rare = "An Epic plant just grew. Go and get it!",
		luck = "Buy Luck to find rarer plants.",
		beds = "Fill 4 beds. More plants, more coins.",
		speed = "Buy Speed. You are going to need it.",
		deep = "A Legendary plant! Follow the arrows into the jungle.",
		home = "Got it! Go home and plant it.",
		crate = "Open Supplies and drop a Field Crate for a better weapon.",
		animal = "Beat an animal: " .. click .. " to swing. Then carry it to the pen behind your camp.",
		rebirth = "Save up for a Rebirth. Your camp then earns " .. math.round(GameData.REBIRTH_INCOME * 100) .. "% more, for good.",
		fish = "Catch a fish. Stand by water, take out your rod and " .. click .. ". When the float goes under, " .. click .. " again.",
		lost = "Follow the lights to the Lost Lands. Luck is x" .. GameData.ZONES[4].luck .. " there, and so is the danger.",
		species = "Find 10 different plants. The Index shows which ones are missing.",
	} :: any)[id] or ""
end

local card = paper({ Name = "Card", Size = UDim2.fromOffset(560, 58), Position = UDim2.new(0.5, 0, 0, 102), AnchorPoint = Vector2.new(0.5, 0), Visible = false }, root)
local badge = make("Frame", { Size = UDim2.fromOffset(40, 40), Position = UDim2.fromOffset(9, 9), BackgroundColor3 = Ui.LEATHER, BorderSizePixel = 0 }, card)
corner(badge, 40)
local count = label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 19, TextColor3 = Ui.PAPER, Text = "1", TextXAlignment = CENTRE }, badge)
local words = label({ TextWrapped = true, Text = "" }, card)
local pay = make("Frame", { Size = UDim2.fromOffset(84, 26), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, -3), BackgroundTransparency = 1 }, card)
coin(pay, 17, UDim2.new(0, 2, 0.5, 0), Vector2.new(0, 0.5))
local payText = label({ Size = UDim2.new(1, -25, 1, 0), Position = UDim2.fromOffset(25, 0), Font = Ui.TITLE_FONT, TextSize = 18, Text = "" }, pay)
local track = make("Frame", { Size = UDim2.new(1, -70, 0, 5), Position = UDim2.new(0, 60, 1, -10), BackgroundColor3 = Ui.PAPER_DARK, BorderSizePixel = 0 }, card)
corner(track, 5)
local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Ui.LEAF, BorderSizePixel = 0 }, track)
corner(fill, 5)
-- "Done": covers the card for a moment
local done = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.LEAF, BorderSizePixel = 0, Visible = false, ZIndex = 5 }, card)
corner(done, 12)
local doneText = label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 22, TextColor3 = Color3.new(1, 1, 1), Text = "", TextXAlignment = CENTRE, ZIndex = 6 }, done)

Ui.onLayout(function(m)
	local c = m.compact
	card.Position = UDim2.new(0.5, 0, 0, if c then 72 else 102)
	card.Size = UDim2.fromOffset(if c then math.clamp(m.width - 2 * 218, 300, 520) else 560, 58)
	words.TextSize = if c then 15 else 19
	words.Size = UDim2.new(1, -150, 0, 44)
	words.Position = UDim2.fromOffset(60, if c then 2 else 4)
end)

local step = nil
local doneUntil = 0
local function draw()
	if not state then
		return
	end
	step = GameData.GUIDE[state.guide]
	card.Visible = step ~= nil or os.clock() < doneUntil
	Ui.hint:Fire(if step then step.id else "")
	if not step then
		return
	end
	local first = state.guide <= GameData.GUIDE_FIRST
	local from, to = if first then 0 else GameData.GUIDE_FIRST, if first then GameData.GUIDE_FIRST else #GameData.GUIDE
	count.Text = tostring(state.guide - from)
	words.Text = (if first then "" else "<b>Goal.</b> ") .. wordsFor(step.id)
	payText.Text = if step.coins then "+" .. GameData.short(step.coins) else "x2 Rush"
	tween(fill, 0.3, { Size = UDim2.fromScale((state.guide - 1 - from) / (to - from), 1) })
end

----------------------------------------------------------------------------------------------------
-- the marker
----------------------------------------------------------------------------------------------------
local marker = make("BillboardGui", { Name = "GuideMarker", Size = UDim2.fromOffset(240, 64), StudsOffsetWorldSpace = Vector3.new(0, 7, 0), AlwaysOnTop = true, LightInfluence = 0, Enabled = false, ResetOnSpawn = false }, player.PlayerGui)
local diamond = make("Frame", { Size = UDim2.fromOffset(22, 22), Position = UDim2.new(0.5, 0, 1, -16), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, BackgroundColor3 = Ui.BRASS, BorderSizePixel = 0 }, marker)
stroke(diamond, Ui.LEATHER_DARK, 3)
local markerText = label({ Size = UDim2.new(1, 0, 0, 22), Font = Ui.TITLE_FONT, TextSize = 18, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0, TextStrokeColor3 = Ui.LEATHER_DARK, Text = "", TextXAlignment = CENTRE }, marker)

local function myPlot(): Instance?
	local world = workspace:FindFirstChild("World")
	for _, plot in world and world:FindFirstChild("Plots") and world.Plots:GetChildren() or {} do
		if plot:GetAttribute("OwnerId") == player.UserId then
			return plot
		end
	end
	return nil
end
-- the nearest plant to `at`; only the player's own special ones if `mine`. Looks again every other second, or once the last one is gone
local lastPlant, lastMine, looked = nil :: BasePart?, false, 0
local function nearestPlant(at: Vector3, mine: boolean, reach: number?): BasePart?
	if lastPlant and mine == lastMine and os.clock() - looked < 2 and lastPlant:IsDescendantOf(workspace) and not (lastPlant.Parent :: Instance):GetAttribute("Taken") then
		return lastPlant
	end
	lastMine, looked = mine, os.clock()
	local best, bestAt = nil, reach or 420
	for _, plant in workspace:FindFirstChild("Plants") and workspace.Plants:GetChildren() or {} do
		local owner = plant:GetAttribute("OwnerId")
		if not plant:GetAttribute("Taken") and plant.PrimaryPart and ((mine and owner == player.UserId) or (not mine and (not owner or owner == player.UserId))) then
			local d = (plant.PrimaryPart.Position - at).Magnitude
			if d < bestAt then
				best, bestAt = plant.PrimaryPart, d
			end
		end
	end
	lastPlant = best
	return best
end
-- the nearest animal a beginner's blade can deal with
local function nearestAnimal(at: Vector3): (BasePart?, string)
	local best, bestAt, name = nil, 700, ""
	for _, part in workspace:FindFirstChild("Animals") and workspace.Animals:GetChildren() or {} do
		local spec = GameData.animalById[part:GetAttribute("Species") or ""]
		local s = part:GetAttribute("State")
		if spec and spec.tier <= 1 and s ~= "pen" and s ~= "dead" then
			local d = (part.Position - at).Magnitude
			if d < bestAt then
				best, bestAt, name = part, d, spec.name
			end
		end
	end
	return best, name
end
local function target(at: Vector3): (BasePart?, string)
	for _, bag in workspace:FindFirstChild("Dropped") and workspace.Dropped:GetChildren() or {} do
		if bag:GetAttribute("OwnerId") == player.UserId and bag.PrimaryPart then
			local left = math.max(0, bag:GetAttribute("Till") - math.floor(workspace:GetServerTimeNow()))
			return bag.PrimaryPart, string.format("Your bag  %d:%02d", left // 60, left % 60)
		end
	end
	if not step or not state then
		return nil, ""
	end
	local plot = myPlot()
	local deck = plot and plot:FindFirstChild("Deck") :: BasePart?
	if step.id == "pick" or step.id == "rare" then
		return nearestPlant(at, true), "Pick this"
	elseif step.id == "plant" or step.id == "home" then
		return deck, "Your camp"
	elseif step.id == "deep" then
		return nearestPlant(at, true, 2000), "Legendary"
	elseif step.id == "beds" then
		if state.bag > 0 then
			return deck, "Your camp"
		end
		return nearestPlant(at, false), "Pick this"
	elseif step.id == "animal" then
		if state.carrying then
			local pen = plot and plot:FindFirstChild("Pen")
			return pen and pen:FindFirstChild("Gate") :: BasePart?, "Your pen"
		end
		for _, part in workspace:FindFirstChild("Animals") and workspace.Animals:GetChildren() or {} do
			if part:GetAttribute("Hunter") == player.UserId and part:GetAttribute("State") == "dead" then
				return part, "Carry it home"
			end
		end
		return nearestAnimal(at)
	elseif step.id == "fish" then
		local dock = workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Landmarks") and workspace.World.Landmarks:FindFirstChild("Dock")
		return dock and dock:FindFirstChildWhichIsA("BasePart", true), "The dock"
	end
	return nil, ""
end
local leadTo: Vector3? = nil
-- the nearest point of the trail to the Deep Jungle, while the player is not on it yet
local function trailStart(at: Vector3): Vector3?
	local list, best, bestAt = MapData.toDeep, nil, 1e9
	for i = 1, #list, 3 do
		local p = Vector3.new(list[i], list[i + 1], list[i + 2])
		local d = (p - at).Magnitude
		if d < bestAt then
			best, bestAt = p, d
		end
	end
	return if bestAt > 26 then best else nil
end
task.spawn(function()
	while true do
		local character = player.Character
		local body = character and character:FindFirstChild("HumanoidRootPart")
		local part, text = nil, ""
		if body then
			part, text = target(body.Position)
		end
		marker.Adornee = part
		if part and body then
			local studs = math.floor((part.Position - body.Position).Magnitude)
			markerText.Text = text .. "  " .. studs .. " studs"
			marker.Enabled = studs > 10 or (step ~= nil and step.id == "pick")
			-- the first steps also get arrows on the ground, straight to the thing; the far trail has its own
			leadTo = if state and state.guide <= 8 and studs > 12 and step.id ~= "deep" then part.Position else nil
		else
			marker.Enabled = false
			leadTo = nil
		end
		if step and step.id == "deep" and body then
			leadTo = trailStart(body.Position)
		end
		task.wait(0.3)
	end
end)

----------------------------------------------------------------------------------------------------
-- the trail of lights to the Deep Jungle and on to the Lost Lands
----------------------------------------------------------------------------------------------------
local trail = make("Folder", { Name = "GuideTrail" }, workspace)
local dots = {}
local laid = nil
local function lay(which: string?)
	if which == laid then
		return
	end
	laid = which
	trail:ClearAllChildren()
	table.clear(dots)
	if not which then
		return
	end
	local points = {}
	for _, list in if which == "lost" then { MapData.toDeep, MapData.toLost } else { MapData.toDeep } do
		for i = 1, #list, 3 do
			table.insert(points, Vector3.new(list[i], list[i + 1] + 0.35, list[i + 2]))
		end
	end
	-- an arrow every 12 studs or so, lying on the slope and pointing on
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		if (b - a).Magnitude > 8 then
			for k = 0, 0.5, 0.5 do
				local at = CFrame.lookAt(a:Lerp(b, k), b)
				local arrow = {}
				for _, side in { -1, 1 } do
					table.insert(arrow, make("Part", {
						Name = "Arrow", Size = Vector3.new(0.6, 0.25, 2.5), CFrame = at * CFrame.Angles(0, math.rad(side * 42), 0) * CFrame.new(0, 0, 1.05),
						Color = Color3.fromRGB(255, 208, 96), Material = Enum.Material.Neon, Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
					}, trail))
				end
				table.insert(dots, arrow)
			end
		end
	end
end
task.spawn(function()
	local n = 0
	while true do
		task.wait(0.12)
		if #dots > 0 then
			local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			n = (n + 1) % 6
			for i, arrow in dots do
				-- a wave of light runs outward; what lies far off or underfoot stays dark
				local d = if body then (arrow[1].Position - body.Position).Magnitude else 1e9
				local clear = if d > 240 or d < 5 then 1 elseif i % 6 == n then 0 else 0.6
				if arrow[1].Transparency ~= clear then
					arrow[1].Transparency, arrow[2].Transparency = clear, clear
				end
			end
		end
	end
end)

-- up to eight arrows on the ground from the player to what the guide wants, a wave of light running along them
local leads = {}
for i = 1, 8 do
	local pair = {}
	for _, side in { -1, 1 } do
		table.insert(pair, make("Part", {
			Name = "Lead", Size = Vector3.new(0.7, 0.25, 2.8), Color = Color3.fromRGB(255, 208, 96), Material = Enum.Material.Neon, Transparency = 1,
			Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, CFrame = CFrame.new(0, -400, 0),
		}, workspace))
	end
	leads[i] = pair
end
task.spawn(function()
	local n, resting = 0, true
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.IgnoreWater = true
	while true do
		task.wait(0.12)
		local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local goal = leadTo
		if goal and body then
			resting = false
			n = (n + 1) % 4
			local world = workspace:FindFirstChild("World")
			rp.FilterDescendantsInstances = { workspace.Terrain, world and world:FindFirstChild("Plots") }
			local way = (goal - body.Position) * Vector3.new(1, 0, 1)
			local far = way.Magnitude
			local dir = if far > 0.1 then way.Unit else Vector3.zAxis
			-- they keep their places as the player walks past them
			local first = far % 7 + 5
			for i, pair in leads do
				local d = first + (i - 1) * 7
				local clear = 1
				if d < far - 3 then
					local p = body.Position + dir * d
					local hit = workspace:Raycast(Vector3.new(p.X, body.Position.Y + 14, p.Z), Vector3.new(0, -50, 0), rp)
					if hit then
						local flat = dir - hit.Normal * dir:Dot(hit.Normal)
						local at = CFrame.lookAt(hit.Position + hit.Normal * 0.2, hit.Position + hit.Normal * 0.2 + flat, hit.Normal)
						pair[1].CFrame = at * CFrame.Angles(0, math.rad(-42), 0) * CFrame.new(0, 0, 1.2)
						pair[2].CFrame = at * CFrame.Angles(0, math.rad(42), 0) * CFrame.new(0, 0, 1.2)
						clear = if (math.round((far - d) / 7) + n) % 4 == 0 then 0 else 0.5
					end
				end
				pair[1].Transparency, pair[2].Transparency = clear, clear
			end
		elseif not resting then
			resting = true
			for _, pair in leads do
				pair[1].Transparency, pair[2].Transparency = 1, 1
			end
		end
	end
end)

----------------------------------------------------------------------------------------------------
-- walking into another ring
----------------------------------------------------------------------------------------------------
local banner = make("Frame", { Name = "Banner", BackgroundTransparency = 1, Size = UDim2.fromOffset(620, 90), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.22), Visible = false }, root)
local ringName = label({ Size = UDim2.new(1, 0, 0, 54), Font = Ui.TITLE_FONT, TextSize = 48, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.2, TextStrokeColor3 = Ui.LEATHER_DARK, Text = "", TextXAlignment = CENTRE }, banner)
local ringLine = label({ Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 54), FontFace = Ui.BODY_HEAVY, TextSize = 21, TextColor3 = Color3.fromRGB(255, 226, 150), TextStrokeTransparency = 0.3, TextStrokeColor3 = Ui.LEATHER_DARK, Text = "", TextXAlignment = CENTRE }, banner)
local bannerRun = 0
local function showRing(zoneIndex: number, first: boolean)
	bannerRun += 1
	local mine = bannerRun
	local zone = GameData.ZONES[zoneIndex]
	ringName.Text = zone.name
	ringLine.Text = if zone.animals == 0 then "Safe ground" elseif zone.luck > 1 then "Luck x" .. zone.luck .. " here.  Stronger animals." else "Animals live here. Some of them hunt."
	banner.Visible = true
	for _, l in { ringName, ringLine } do
		l.TextTransparency, l.TextStrokeTransparency = 1, 1
		tween(l, 0.3, { TextTransparency = 0, TextStrokeTransparency = 0.25 })
	end
	task.delay(if first then 3.2 else 1.6, function()
		if bannerRun ~= mine then
			return
		end
		for _, l in { ringName, ringLine } do
			tween(l, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 })
		end
		task.wait(0.5)
		if bannerRun == mine then
			banner.Visible = false
		end
	end)
end

----------------------------------------------------------------------------------------------------
-- from the server
----------------------------------------------------------------------------------------------------
NotifyRemote.OnClientEvent:Connect(function(info)
	if info.kind == "step" then
		doneUntil = os.clock() + 1.3
		done.Visible = true
		card.Visible = true
		doneText.Text = "Done!" .. (if info.coins and info.coins > 0 then "  +" .. GameData.commas(info.coins) .. " coins" else "") .. (if info.rushes then "  +" .. info.rushes .. " Coin Rush" else "")
		Ui.sound:Fire("step")
		task.delay(1.3, function()
			if os.clock() >= doneUntil - 0.05 then
				done.Visible = false
				draw()
			end
		end)
	elseif info.kind == "zone" then
		showRing(info.zone, info.first)
	end
end)
StateRemote.OnClientEvent:Connect(function(s)
	state = s
	draw()
	lay(if step and (step.id == "deep" or step.id == "lost") then step.id else nil)
end)
