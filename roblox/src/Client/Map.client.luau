-- The map: a small one in the corner that follows the player, and the whole island on M or a tap.
-- Drawn from Shared/MapData: every row of the map is a strip with a colour gradient, so it needs no picture file.
-- On it: the rings and their Luck, camps, friends, places, plants worth walking to, a dropped bag.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local MapData = require(Shared:WaitForChild("MapData"))
local Ui = require(Shared:WaitForChild("UiKit"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateRemote, ActionRemote = Remotes:WaitForChild("State"), Remotes:WaitForChild("Action")
local make, label, paper, chunky, corner, stroke = Ui.make, Ui.label, Ui.paper, Ui.chunky, Ui.corner, Ui.stroke
local rgb = Ui.rgb
local CENTRE = Enum.TextXAlignment.Center
local player = Players.LocalPlayer
local WIDTH = MapData.WORLD_HALF * 2
local HUB: Vector3 = workspace:WaitForChild("World"):GetAttribute("Hub") or Vector3.zero

local COLORS = {
	[0] = rgb(150, 184, 180), rgb(180, 206, 194), rgb(238, 220, 172), rgb(202, 208, 136), rgb(140, 172, 108),
	rgb(176, 166, 150), rgb(112, 104, 98), rgb(156, 148, 106), rgb(230, 112, 58),
}
local PLACES = {
	{ name = "Dock", x = 480, z = 1250 }, { name = "Shipwreck", x = -778, z = 80 }, { name = "Waterfall", x = -300, z = -320 },
	{ name = "Temple", x = -563, z = -443 }, { name = "Volcano", x = 610, z = -570 },
}

-- from the island to the map, 0 to 1
local function spot(position: Vector3): UDim2
	return UDim2.fromScale((position.X + MapData.WORLD_HALF) / WIDTH, (position.Z + MapData.WORLD_HALF) / WIDTH)
end

----------------------------------------------------------------------------------------------------
-- the drawing
----------------------------------------------------------------------------------------------------
local function drawIsland(parent: Instance)
	local sheet = make("Frame", { Name = "Island", Size = UDim2.fromScale(1, 1), BackgroundColor3 = COLORS[0], BorderSizePixel = 0 }, parent)
	local row = 0
	for line in (MapData.map .. "\n"):gmatch("(.-)\n") do
		local runs = {}
		for a, b, kind in line:gmatch("(.)(.)([%d%.])") do
			table.insert(runs, { ((string.byte(a) - 48) * 64 + string.byte(b) - 48) / MapData.COLUMNS, tonumber(kind) })
		end
		-- a gradient holds 20 colours: 9 runs at two each, with room to spare
		for first = 1, #runs - 1, 9 do
			local last = math.min(first + 9, #runs)
			local from, to = runs[first][1], runs[last][1]
			local keys = {}
			for i = first, last - 1 do
				local a, b = (runs[i][1] - from) / (to - from), (runs[i + 1][1] - from) / (to - from)
				local soft = 0.0007 / (to - from) -- a few studs of blend, so slanted shores look smooth
				a, b = if i == first then 0 else math.min(a + soft, b), if i == last - 1 then 1 else math.max(b - soft, a)
				if #keys > 0 and a <= keys[#keys].Time then
					a = keys[#keys].Time + 1e-5
				end
				table.insert(keys, ColorSequenceKeypoint.new(a, COLORS[runs[i][2]]))
				table.insert(keys, ColorSequenceKeypoint.new(math.min(1, math.max(b, a + 1e-5)), COLORS[runs[i][2]]))
			end
			local strip = make("Frame", { Size = UDim2.fromScale(to - from, 1.12 / MapData.ROWS), Position = UDim2.fromScale(from, row / MapData.ROWS), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, sheet)
			make("UIGradient", { Color = ColorSequence.new(keys) }, strip)
		end
		row += 1
	end
	return sheet
end
-- the borders of the rings, round the camps
local function drawRings(parent: Instance, thickness: number)
	for i, zone in GameData.ZONES do
		if i > 1 then
			local size = zone.from * 2 / WIDTH
			local ring = make("Frame", { Name = "Ring" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = spot(HUB), Size = UDim2.fromScale(size, size), BackgroundTransparency = 1, ZIndex = 3 }, parent)
			make("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
			local line = stroke(ring, zone.color:Lerp(Color3.new(0, 0, 0), 0.25), thickness)
			line.Transparency = 0.25
		end
	end
end
local function arrow(parent: Instance, size: number)
	-- a paper plane from above: two leaning strokes, turned with the player
	local a = make("Frame", { Name = "Me", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = 9 }, parent)
	for _, side in { -1, 1 } do
		local back = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + side * 0.17, 0.5), Size = UDim2.fromScale(0.4, 1), Rotation = side * -24, BackgroundColor3 = Ui.LEATHER_DARK, BorderSizePixel = 0, ZIndex = 9 }, a)
		corner(back, 4)
	end
	for _, side in { -1, 1 } do
		local front = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + side * 0.16, 0.5), Size = UDim2.fromScale(0.2, 0.78), Rotation = side * -24, BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 10 }, a)
		corner(front, 3)
	end
	return a
end

----------------------------------------------------------------------------------------------------
-- marks that sit on the island: camps, players, plants, the dropped bag
----------------------------------------------------------------------------------------------------
local function marks(parent: Instance, big: boolean)
	local pool = {}
	local used = 0
	local function dot(position: Vector3, size: number, color: Color3, edge: Color3, diamond: boolean, text: string?)
		used += 1
		local d = pool[used]
		if not d then
			local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, ZIndex = 6 }, parent)
			local round = corner(f, 99)
			d = { frame = f, round = round, edge = stroke(f, edge, 2), text = nil }
			pool[used] = d
		end
		d.frame.Visible = true
		d.frame.Position = spot(position)
		d.frame.Size = UDim2.fromOffset(size, size)
		d.frame.BackgroundColor3 = color
		d.frame.Rotation = if diamond then 45 else 0
		d.round.CornerRadius = UDim.new(0, if diamond then 2 else 99)
		d.edge.Color = edge
		if text and not d.text then
			d.text = label({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 2), Size = UDim2.fromOffset(160, 16), Font = Ui.TITLE_FONT, TextSize = 14, TextColor3 = Ui.INK, TextStrokeColor3 = Ui.PAPER, TextStrokeTransparency = 0.3, TextXAlignment = CENTRE, ZIndex = 7, Text = "" }, d.frame)
		end
		if d.text then
			d.text.Text = text or ""
			d.text.Rotation = if diamond then -45 else 0
			d.text.Position = if diamond then UDim2.new(1, 8, 1, -6) else UDim2.new(0.5, 0, 1, 2)
		end
	end
	return function()
		used = 0
		for _, plot in workspace.World.Plots:GetChildren() do
			local owner = plot:GetAttribute("OwnerId")
			local mine = owner == player.UserId
			if mine then
				dot(plot:GetPivot().Position, if big then 15 else 11, Ui.BRASS, Ui.LEATHER_DARK, true, if big then "Your camp" else nil)
			elseif owner then
				dot(plot:GetPivot().Position, if big then 10 else 7, Ui.PAPER, Ui.LEATHER, true)
			end
		end
		for _, other in Players:GetPlayers() do
			local body = other ~= player and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
			if body then
				dot(body.Position, if big then 11 else 8, rgb(90, 170, 240), rgb(24, 60, 100), false, if big then other.DisplayName else nil)
			end
		end
		-- the rare ones that are near enough to be loaded
		for _, plant in workspace:FindFirstChild("Plants") and workspace.Plants:GetChildren() or {} do
			local spec = GameData.plantById[plant:GetAttribute("PlantId") or ""]
			local owner = plant:GetAttribute("OwnerId")
			if spec and plant.PrimaryPart and not plant:GetAttribute("Taken") and (owner == player.UserId or (not owner and spec.tier >= 4)) then
				-- the rarer, the bigger; God and Singularity are named
				dot(plant.PrimaryPart.Position, (if big then 9 else 7) + (if spec.tier >= 6 then 3 else 0) + (if spec.tier >= 7 then 3 else 0), GameData.TIERS[spec.tier].color, rgb(40, 28, 20), false, if big and spec.tier >= 7 then GameData.TIERS[spec.tier].name else nil)
			end
		end
		local boss = ReplicatedStorage:GetAttribute("BossAt")
		if boss then
			dot(boss, if big then 17 else 13, rgb(96, 128, 60), rgb(200, 40, 30), true, if big then GameData.BOSS.name else nil)
		end
		for _, bag in workspace:FindFirstChild("Dropped") and workspace.Dropped:GetChildren() or {} do
			if bag:GetAttribute("OwnerId") == player.UserId and bag.PrimaryPart then
				dot(bag.PrimaryPart.Position, if big then 14 else 11, Ui.STAMP, Ui.PAPER, true, if big then "Your bag" else nil)
			end
		end
		for i = used + 1, #pool do
			pool[i].frame.Visible = false
		end
	end
end

----------------------------------------------------------------------------------------------------
-- the small map
----------------------------------------------------------------------------------------------------
local _, root = Ui.screen("Map", 3)
local SEEN = 760 -- studs across
local frame = make("TextButton", { Name = "Minimap", AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = Ui.LEATHER, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false }, root)
corner(frame, 14)
stroke(frame, Ui.LEATHER_DARK, 2)
local window = make("Frame", { Name = "Window", BackgroundColor3 = COLORS[0], BorderSizePixel = 0, ClipsDescendants = true }, frame)
local sheet = make("Frame", { Name = "Sheet", BackgroundTransparency = 1 }, window)
drawIsland(sheet)
drawRings(sheet, 2)
local drawMarks = marks(sheet, false)
local me = arrow(window, 22)
me.Position = UDim2.fromScale(0.5, 0.5)
-- the ring you are in, and what it does to Luck
local strip = make("Frame", { Name = "Strip", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1) }, frame)
local ringLabel = label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 16, TextColor3 = Ui.PAPER, Text = "", TextXAlignment = CENTRE }, strip)
local keyCap = Ui.keyCap(frame, "M", 20, UDim2.fromOffset(10, 10))
keyCap.BackgroundColor3 = Ui.LEATHER_DARK
keyCap.BackgroundTransparency = 0.15
keyCap.ZIndex = 12
for _, l in keyCap:GetDescendants() do
	if l:IsA("TextLabel") then
		l.ZIndex = 13
	end
end
local function showKey()
	keyCap.Visible = not Ui.isTouch()
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(showKey)
showKey()
local side = 180
Ui.onLayout(function(m)
	local c = m.compact
	side = if c then 96 else 186
	frame.Position = if c then UDim2.new(1, -12, 0, 74 + 3 * 58 + 6 + 96 + 24) else UDim2.new(1, -16, 1, -16)
	frame.Size = UDim2.fromOffset(side + 12, side + (if c then 28 else 34))
	window.Size, window.Position = UDim2.fromOffset(side, side), UDim2.fromOffset(6, 6)
	strip.Size, strip.Position = UDim2.new(1, 0, 0, if c then 20 else 28), UDim2.fromScale(0, 1)
	ringLabel.TextSize = if c then 12 else 16
	local whole = side * WIDTH / SEEN
	sheet.Size = UDim2.fromOffset(whole, whole)
end)

----------------------------------------------------------------------------------------------------
-- the whole island
----------------------------------------------------------------------------------------------------
local _, bigRoot = Ui.screen("BigMap", 6) -- over the HUD, like every other panel
local shade = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false }, bigRoot)
local panel = paper({ Name = "Panel", Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }, bigRoot)
local head, headLine, closeButton = Ui.panelHead(panel, "Island Map")
headLine.Text = "The further from camp, the more Luck, and the more danger."
local BIG = 700
local music = chunky(head, UDim2.fromOffset(120, 44), UDim2.new(1, -240, 0, 14), Ui.LEATHER_DARK, rgb(50, 30, 16))
music.button.Name = "Music"
local musicWord = label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 17, TextColor3 = Ui.PAPER, Text = "Music: on", TextXAlignment = CENTRE }, music.button)
music.button.MouseButton1Click:Connect(function()
	ActionRemote:FireServer("ToggleMusic")
end)
local bigWindow = make("Frame", { Name = "Window", Position = UDim2.fromOffset(10, 84), Size = UDim2.new(1, -20, 1, -94), BackgroundColor3 = COLORS[0], BorderSizePixel = 0, ClipsDescendants = true }, panel)
local bigSheet = make("Frame", { Name = "Sheet", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(BIG, BIG), BackgroundTransparency = 1 }, bigWindow)
local drawBigMarks = nil -- built the first time the map is opened
local bigMe = nil
Ui.fitPanel(panel, BIG + 20, BIG + 94)
Ui.onLayout(function(m)
	-- on a phone the map keeps its full width and shows what fits in height, centred on the player when it opens
	local k = math.min(1, (m.width - 16) / (BIG + 20))
	local h = math.min(BIG + 94, (m.height - 14) / k) - 94
	local size = math.max(h, math.min(BIG, h * 1.35))
	bigSheet.Size = UDim2.fromOffset(size, size)
end)
local function buildBig()
	drawIsland(bigSheet)
	drawRings(bigSheet, 3)
	drawBigMarks = marks(bigSheet, true)
	bigMe = arrow(bigSheet, 28)
	-- what the coloured dots are
	local legend = paper({ Name = "Legend", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -10), Size = UDim2.fromOffset(142, 24 * (#GameData.TIERS - 3) + 12), ZIndex = 11 }, bigWindow)
	for i = 4, #GameData.TIERS do
		local y = 6 + (i - 4) * 24
		local d = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(18, y + 12), Size = UDim2.fromOffset(11, 11), BackgroundColor3 = GameData.TIERS[i].color, BorderSizePixel = 0, ZIndex = 12 }, legend)
		corner(d, 11)
		stroke(d, rgb(40, 28, 20), 2)
		label({ Position = UDim2.fromOffset(34, y), Size = UDim2.fromOffset(104, 24), FontFace = Ui.BODY_HEAVY, TextSize = 15, Text = GameData.TIERS[i].name, ZIndex = 12 }, legend)
	end
	for _, place in PLACES do
		label({ AnchorPoint = Vector2.new(0.5, 0.5), Position = spot(Vector3.new(place.x, 0, place.z)), Size = UDim2.fromOffset(120, 18), Font = Ui.TITLE_FONT, TextSize = 15, TextColor3 = Ui.INK, TextStrokeColor3 = Ui.PAPER, TextStrokeTransparency = 0.45, TextXAlignment = CENTRE, Text = place.name, ZIndex = 5 }, bigSheet)
	end
	-- ring names, written along their inner edge north of the camps
	for i, zone in GameData.ZONES do
		if i > 1 then
			local at = HUB + Vector3.new(0, 0, -(zone.from + (if i == 2 then 150 else 90)))
			local tag = paper({ AnchorPoint = Vector2.new(0.5, 0.5), Position = spot(at), Size = UDim2.fromOffset(if zone.luck > 1 then 176 else 100, 26), ZIndex = 5 }, bigSheet)
			label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 15, TextXAlignment = CENTRE, Text = zone.name .. (if zone.luck > 1 then "  Luck x" .. zone.luck else ""), ZIndex = 6 }, tag)
		end
	end
end
local function setOpen(open: boolean)
	shade.Visible = open
	panel.Visible = open
	Ui.covering("map", open)
	if open then
		if not drawBigMarks then
			buildBig()
		end
		drawBigMarks()
	end
end
frame.MouseButton1Click:Connect(function()
	Ui.sound:Fire("page")
	Ui.panel:Fire("map")
end)
UserInputService.InputBegan:Connect(function(input, taken)
	if not taken and input.KeyCode == Enum.KeyCode.M and frame.Visible then
		Ui.panel:Fire("map")
	end
end)
closeButton.MouseButton1Click:Connect(function()
	setOpen(false)
end)
shade.MouseButton1Click:Connect(function()
	setOpen(false)
end)
Ui.panel.Event:Connect(function(name: string)
	setOpen(name == "map" and not panel.Visible)
end)

----------------------------------------------------------------------------------------------------
-- for a brand-new player the corner stays empty until the guide sends them out
----------------------------------------------------------------------------------------------------
local mapStep = 1
for i, step in GameData.GUIDE do
	if step.id == "deep" then
		mapStep = i
	end
end
local shownOnce = false
StateRemote.OnClientEvent:Connect(function(state)
	musicWord.Text = if state.musicOff then "Music: off" else "Music: on"
	local due = state.guide >= mapStep or state.playSeconds >= 300 or state.rebirth > 0
	if due and not frame.Visible then
		frame.Visible = true
		if shownOnce then
			Ui.popIn(frame)
		end
	end
	shownOnce = true
end)

local ringShown = 0
task.spawn(function()
	local n = 0
	while true do
		task.wait(0.08)
		n += 1
		local character = player.Character
		local body = character and character:FindFirstChild("HumanoidRootPart")
		if body and frame.Visible then
			local at = body.Position
			local whole = sheet.Size.X.Offset
			sheet.Position = UDim2.fromOffset(side / 2 - (at.X + MapData.WORLD_HALF) / WIDTH * whole, side / 2 - (at.Z + MapData.WORLD_HALF) / WIDTH * whole)
			local look = body.CFrame.LookVector
			local turn = math.deg(math.atan2(look.X, -look.Z))
			me.Rotation = turn
			if bigMe and panel.Visible then
				bigMe.Position = spot(at)
				bigMe.Rotation = turn
			end
			if n % 6 == 0 then
				if panel.Visible then
					drawBigMarks()
				else
					drawMarks()
				end
				local ring = GameData.zoneAt(((at - HUB) * Vector3.new(1, 0, 1)).Magnitude)
				if ring ~= ringShown then
					ringShown = ring
					local zone = GameData.ZONES[ring]
					ringLabel.Text = zone.name .. (if zone.luck > 1 then "  x" .. zone.luck else "")
				end
			end
		end
	end
end)
