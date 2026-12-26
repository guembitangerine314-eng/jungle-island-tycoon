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
		plant = "Take it to your camp and " .. (if touch then "tap Plant best." else "press F to plant it."),
		rare = "An Epic plant just grew. Go and get it!",
		luck = (if touch then "Buy Luck" else "Press Z to buy Luck") .. " to find rarer plants.",
		beds = "Fill 4 beds. More plants, more coins.",
		speed = (if touch then "Buy Speed." else "Press X to buy Speed.") .. " You are going to need it.",
		deep = "A Legendary plant! Follow the arrows into the jungle.",
		home = "Got it! " .. (if touch then "Tap To Camp" else "Press Y") .. " to go home, then plant it.",
		crate = (if touch then "Open Supplies" else "Press U") .. " and drop a Field Crate for a better weapon.",
		animal = "Beat an animal: " .. click .. " to swing. Then carry it to your pen.",
		rebirth = "Save up for a Rebirth. Your camp earns " .. math.round(GameData.REBIRTH_INCOME * 100) .. "% more, for good.",
		fish = "Hold your rod by the water and " .. click .. ". When the float sinks, " .. click .. " again.",
		lost = "Follow the arrows to the Lost Lands. Luck there is x" .. GameData.ZONES[4].luck .. ". Watch out!",
		species = "Find 10 different plants. The Index shows which ones are missing.",
	} :: any)[id] or ""
end

local card = paper({ Name = "Card", AnchorPoint = Vector2.new(0.5, 0), Visible = false }, root, "pill")
local STEP_ICON = { pick = "flower", plant = "sprout", rare = "flower", luck = "clover", beds = "sprout", speed = "boot", deep = "flower", home = "home", crate = "crate", animal = "sword", rebirth = "crown", fish = "fish", lost = "map", species = "book" }
local picture = nil :: ImageLabel?
local words = label({ TextWrapped = true, Font = Ui.TITLE_FONT, Text = "" }, card)
local pay = make("Frame", { Size = UDim2.fromOffset(92, 30), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), BackgroundTransparency = 1 }, card)
local payCoin = coin(pay, 24, UDim2.new(0, 0, 0.5, 0), Vector2.new(0, 0.5))
local payText = label({ Size = UDim2.new(1, -32, 1, 0), Position = UDim2.fromOffset(32, 0), Font = Ui.TITLE_FONT, TextSize = 21, TextColor3 = Color3.fromRGB(255, 224, 90), Text = "" }, pay)
-- how far through the first steps, drawn along the bottom edge
local track = make("Frame", { Size = UDim2.new(1, -170, 0, 4), Position = UDim2.new(0, 66, 1, -8), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.82, BorderSizePixel = 0 }, card)
corner(track, 5)
local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Ui.LEAF, BorderSizePixel = 0 }, track)
corner(fill, 5)
-- "Done": covers the card for a moment
local done = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.LEAF, BorderSizePixel = 0, Visible = false, ZIndex = 5 }, card)
corner(done, 99)
Ui.skin(done, "button", 0.6)
local doneText = Ui.edge(label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 22, TextColor3 = Color3.new(1, 1, 1), Text = "", TextXAlignment = CENTRE, ZIndex = 6 }, done), 2.5)

local isCompact = false
Ui.onLayout(function(m)
	local c = m.compact
	card.Position = UDim2.new(0.5, 0, 0, if c then 60 else 84)
	card.Size = UDim2.fromOffset(if c then math.clamp(m.width - 2 * 190, 300, 480) else 560, if c then 48 else 56)
	isCompact = c
	words.Size = UDim2.new(1, -170, 1, -8)
	words.Position = UDim2.fromOffset(66, 0)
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
	if not picture or picture.Name ~= STEP_ICON[step.id] then
		if picture then
			picture:Destroy()
		end
		local new = Ui.pic(card, STEP_ICON[step.id], { Name = STEP_ICON[step.id], Size = UDim2.fromScale(1.28, 1.28), SizeConstraint = Enum.SizeConstraint.RelativeYY, Position = UDim2.new(0, 30, 0.5, -2), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = -6, ZIndex = 3 })
		picture = new
		tween(make("UIScale", { Scale = 0.4 }, new), 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	words.Text = wordsFor(step.id)
	words.TextSize = (if isCompact then 16 else 20) - (if #words.Text > 46 then 3 else 0)
	payCoin.Visible = step.coins ~= nil
	payText.Text = if step.coins then "+" .. GameData.short(step.coins) else "x2 Rush"
	tween(fill, 0.3, { Size = UDim2.fromScale((state.guide - 1 - from) / (to - from), 1) })
end

----------------------------------------------------------------------------------------------------
-- the marker
----------------------------------------------------------------------------------------------------
-- drawn on the screen, not in the world: nothing ever stands in front of it
local marker = make("Frame", { Name = "Marker", Size = UDim2.fromOffset(260, 70), AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 1, Visible = false }, root)
local markAt, markOn = nil :: Vector3?, false
Ui.pic(marker, "arrow", { Size = UDim2.fromOffset(48, 48), Position = UDim2.new(0.5, 0, 1, -18), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 180, ImageColor3 = Color3.fromRGB(255, 214, 40) })
local markerText = Ui.edge(label({ Size = UDim2.new(1, 0, 0, 24), Font = Ui.TITLE_FONT, TextSize = 20, TextColor3 = Color3.new(1, 1, 1), Text = "", TextXAlignment = CENTRE }, marker), 2.5)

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
-- when the place is behind the player or off to a side: an arrow at the edge of the view, turned towards it
local pointer = make("Frame", { Name = "Pointer", Size = UDim2.fromOffset(74, 74), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Visible = false }, root)
local needle = Ui.pic(pointer, "arrow", { Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = Color3.fromRGB(255, 214, 40) })
local needlePop = make("UIScale", {}, needle)
game:GetService("RunService").RenderStepped:Connect(function()
	local camera, goal = workspace.CurrentCamera, markAt
	local shown, over = false, false
	if camera and goal and markOn and not Ui.moment and card.Visible and next(Ui.open) == nil then
		local at = goal :: Vector3
		local view = camera.ViewportSize
		local p, inView = camera:WorldToViewportPoint(at + Vector3.new(0, 5, 0))
		if inView then
			over = true
			marker.Position = UDim2.fromScale(p.X / view.X, p.Y / view.Y) + UDim2.fromOffset(0, -8 - 5 * math.sin(os.clock() * 5))
		else
			shown = true
			-- as seen from above, turned with the camera: straight ahead is up
			local local_ = camera.CFrame:PointToObjectSpace(at)
			local dir = Vector2.new(local_.X, local_.Z)
			dir = if dir.Magnitude > 0.1 then dir.Unit else Vector2.new(0, 1)
			pointer.Position = UDim2.fromScale(0.5 + dir.X * 0.27 * math.min(1, view.Y / view.X * 1.4), 0.5 + dir.Y * 0.27)
			needle.Rotation = math.deg(math.atan2(dir.X, -dir.Y))
			needlePop.Scale = 1 + 0.12 * math.sin(os.clock() * 7)
		end
	end
	pointer.Visible, marker.Visible = shown, over
end)
-- the nearest point of the trail to the Deep Jungle, while the player is not on it yet
local function trailStart(at: Vector3): Vector3?
	local list, best, bestAt = MapData.toDeep, nil, 1e9
	for i = 7, #list, 3 do -- the first two points lie on the square with the boards
		local p = Vector3.new(list[i], list[i + 1], list[i + 2])
		local d = (p - at).Magnitude
		if d < bestAt then
			best, bestAt = p, d
		end
	end
	return if bestAt > 26 then best else nil
end
-- a point of the trail some way ahead of the player: the marker leads along the path, not straight at a cliff
local function trailAhead(at: Vector3): Vector3
	local list, best, bestAt = MapData.toDeep, 7, 1e9
	for i = 7, #list, 3 do
		local d = (Vector3.new(list[i], list[i + 1], list[i + 2]) - at).Magnitude
		if d < bestAt then
			best, bestAt = i, d
		end
	end
	local from = Vector3.new(list[best], list[best + 1], list[best + 2])
	while best + 5 <= #list do
		best += 3
		local p = Vector3.new(list[best], list[best + 1], list[best + 2])
		if (p - from).Magnitude > 70 then
			return p
		end
	end
	return Vector3.new(list[#list - 2], list[#list - 1], list[#list])
end
task.spawn(function()
	while true do
		local character = player.Character
		local body = character and character:FindFirstChild("HumanoidRootPart")
		local part, text = nil, ""
		if body then
			part, text = target(body.Position)
		end
		markAt = if part and body and step and step.id == "deep" and text == "Legendary" and (part.Position - body.Position).Magnitude > 100 then trailAhead(body.Position) elseif part then part.Position else nil
		if part and body then
			local studs = math.floor((part.Position - body.Position).Magnitude)
			markerText.Text = text .. "  " .. studs .. " studs"
			markOn = studs > 10 or (step ~= nil and step.id == "pick")
			-- the first steps also get arrows on the ground, straight to the thing; the far trail has its own
			leadTo = if state and state.guide <= 8 and studs > 12 and step.id ~= "deep" then part.Position else nil
		else
			markOn = false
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
		for i = if list == MapData.toDeep then 7 else 1, #list, 3 do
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
local ringName = label({ Size = UDim2.new(1, 0, 0, 54), Font = Ui.TITLE_FONT, TextSize = 48, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.2, TextStrokeColor3 = Ui.OUTLINE, Text = "", TextXAlignment = CENTRE }, banner)
local ringLine = label({ Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 54), FontFace = Ui.BODY_HEAVY, TextSize = 21, TextColor3 = Color3.fromRGB(255, 226, 150), TextStrokeTransparency = 0.3, TextStrokeColor3 = Ui.OUTLINE, Text = "", TextXAlignment = CENTRE }, banner)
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
