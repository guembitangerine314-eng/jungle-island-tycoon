--!native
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
local StateRemote = Remotes:WaitForChild("State")
local make, label, paper, corner, stroke = Ui.make, Ui.label, Ui.paper, Ui.corner, Ui.stroke
local rgb = Ui.rgb
local CENTRE = Enum.TextXAlignment.Center
local player = Players.LocalPlayer
local WIDTH = MapData.WORLD_HALF * 2
local HUB: Vector3 = workspace:WaitForChild("World"):GetAttribute("Hub") or Vector3.zero

local SEA = rgb(18, 95, 140) -- shown until the painting is unpacked
local PLACES = {
	{ name = "Dock", x = 480, z = 1250 }, { name = "Shipwreck", x = -778, z = 80 }, { name = "Waterfall", x = -300, z = -320 },
	{ name = "Temple", x = -563, z = -610 }, { name = "Volcano", x = 610, z = -760 },
}

-- from the island to the map, 0 to 1
local function spot(position: Vector3): UDim2
	return UDim2.fromScale((position.X + MapData.WORLD_HALF) / WIDTH, (position.Z + MapData.WORLD_HALF) / WIDTH)
end

----------------------------------------------------------------------------------------------------
-- the drawing
----------------------------------------------------------------------------------------------------
-- one painting for both maps (Shared/MapArt), unpacked once in the background
local pictures = {} -- labels waiting for it
local painting: any = nil
local function drawIsland(parent: Instance)
	local image = make("ImageLabel", { Name = "Island", Size = UDim2.fromScale(1, 1), BackgroundColor3 = SEA, BorderSizePixel = 0 }, parent)
	if painting then
		image.ImageContent = painting
	else
		table.insert(pictures, image)
	end
	return image
end
task.spawn(function()
	local ok, err = pcall(function()
		local module = Shared:WaitForChild("MapArt")
		local art = (require :: any)(module)
		local uploaded = module:GetAttribute("Image")
		if uploaded then
			painting = Content.fromUri(uploaded)
		else
			local EncodingService, AssetService = game:GetService("EncodingService"), game:GetService("AssetService")
			local text = {}
			for i = 1, art.parts do
				text[i] = (require :: any)(Shared:WaitForChild("MapArt" .. i))
			end
			local raw = EncodingService:DecompressBuffer(EncodingService:Base64Decode(buffer.fromstring(table.concat(text))), Enum.CompressionAlgorithm.Zstd)
			local colors = table.create(256)
			for c = 0, 255 do
				colors[c] = buffer.readu32(raw, c * 4)
			end
			local size = art.size
			local pixels = buffer.create(size * size * 4)
			for y = 0, size - 1 do
				local from = 1024 + y * size
				for x = 0, size - 1 do
					buffer.writeu32(pixels, (y * size + x) * 4, colors[buffer.readu8(raw, from + x)])
				end
				if y % 64 == 63 then
					task.wait()
				end
			end
			local image = AssetService:CreateEditableImage({ Size = Vector2.new(size, size) })
			image:WritePixelsBuffer(Vector2.zero, Vector2.new(size, size), pixels)
			painting = Content.fromObject(image)
		end
		for _, label in pictures do
			label.ImageContent = painting
		end
		table.clear(pictures)
	end)
	if not ok then
		warn("[Map] no painting: " .. tostring(err))
	end
end)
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
	local a = Ui.pic(parent, "arrow", { Name = "Me", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size), ZIndex = 9 })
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
			d.text = label({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 2), Size = UDim2.fromOffset(160, 16), Font = Ui.TITLE_FONT, TextSize = 14, TextStrokeColor3 = Ui.OUTLINE, TextStrokeTransparency = 0.1, TextXAlignment = CENTRE, ZIndex = 7, Text = "" }, d.frame)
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
local frame = make("TextButton", { Name = "Minimap", AnchorPoint = Vector2.new(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false }, root)
-- a CanvasGroup, because only it cuts what it holds to a circle
local window = make("CanvasGroup", { Name = "Window", BackgroundColor3 = SEA, BorderSizePixel = 0 }, frame)
corner(window, 999)
local sheet = make("Frame", { Name = "Sheet", BackgroundTransparency = 1 }, window)
local wreath = Ui.pic(frame, "ring", { Name = "Ring", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 11 })
drawIsland(sheet)
drawRings(sheet, 2)
local drawMarks = marks(sheet, false)
local me = arrow(frame, 30)
-- the ring you are in, and what it does to Luck
local strip = make("Frame", { Name = "Strip", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 12 }, frame)
local ringLabel = Ui.edge(label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 16, Text = "", TextXAlignment = CENTRE, ZIndex = 13 }, strip), 2.5)
local keyCap = Ui.edge(label({ Name = "Key", Size = UDim2.fromOffset(24, 24), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.075), Font = Ui.TITLE_FONT, TextSize = 18, Text = "M", TextXAlignment = CENTRE, ZIndex = 13 }, frame), 2.5)
local function showKey()
	keyCap.Visible = not Ui.isTouch()
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(showKey)
showKey()
local side = 180
Ui.onLayout(function(m)
	local c = m.compact
	side = if c then 84 else 150
	local whole = side / 0.78 -- the vines round it
	frame.AnchorPoint = Vector2.new(1, if c then 0 else 1)
	frame.Position = if c then UDim2.new(1, -8, 0, 44) else UDim2.new(1, -14, 1, -26)
	frame.Size = UDim2.fromOffset(whole, whole)
	wreath.Size, wreath.Position = UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5)
	window.Size, window.Position = UDim2.fromOffset(side, side), UDim2.fromOffset((whole - side) / 2, (whole - side) / 2)
	me.Position = UDim2.fromScale(0.5, 0.5)
	strip.Size, strip.Position = UDim2.new(1, 60, 0, 20), UDim2.fromScale(0.5, 0.97)
	ringLabel.TextSize = if c then 13 else 17
	local island = side * WIDTH / SEEN
	sheet.Size = UDim2.fromOffset(island, island)
end)

----------------------------------------------------------------------------------------------------
-- the whole island
----------------------------------------------------------------------------------------------------
local _, bigRoot = Ui.screen("BigMap", 6) -- over the HUD, like every other panel
local shade = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.OUTLINE, BackgroundTransparency = 0.4, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false }, bigRoot)
local panel = paper({ Name = "Panel", Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }, bigRoot)
local _, headLine, closeButton = Ui.panelHead(panel, "Island Map")
headLine.Text = "The further from camp, the more Luck, and the more danger."
local BIG = 700
local bigWindow = make("Frame", { Name = "Window", Position = UDim2.fromOffset(10, 84), Size = UDim2.new(1, -20, 1, -94), BackgroundColor3 = SEA, BorderSizePixel = 0, ClipsDescendants = true }, panel)
local bigSheet = make("Frame", { Name = "Sheet", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(BIG, BIG), BackgroundTransparency = 1 }, bigWindow)
local drawBigMarks = nil -- built the first time the map is opened
local bigMe = nil
Ui.fitPanel(panel, BIG + 20, BIG + 94)
Ui.onLayout(function(m)
	-- on a phone the map keeps its full width and shows what fits in height, centred on the player when it opens
	local k = math.min(1, (m.width - 72) / (BIG + 20))
	local h = math.min(BIG + 94, (m.height - (if m.compact then 74 else 92)) / k) - 94
	local size = math.max(h, math.min(BIG, h * 1.35))
	bigSheet.Size = UDim2.fromOffset(size, size)
end)
local function buildBig()
	drawIsland(bigSheet)
	drawRings(bigSheet, 3)
	drawBigMarks = marks(bigSheet, true)
	bigMe = arrow(bigSheet, 28)
	-- what the coloured dots are
	local legend = paper({ Name = "Legend", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -10), BackgroundTransparency = 0.15, Size = UDim2.fromOffset(142, 24 * (#GameData.TIERS - 3) + 12), ZIndex = 11 }, bigWindow, "tile")
	for i = 4, #GameData.TIERS do
		local y = 6 + (i - 4) * 24
		local d = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(18, y + 12), Size = UDim2.fromOffset(11, 11), BackgroundColor3 = GameData.TIERS[i].color, BorderSizePixel = 0, ZIndex = 12 }, legend)
		corner(d, 11)
		stroke(d, rgb(40, 28, 20), 2)
		label({ Position = UDim2.fromOffset(34, y), Size = UDim2.fromOffset(104, 24), FontFace = Ui.BODY_HEAVY, TextSize = 15, Text = GameData.TIERS[i].name, ZIndex = 12 }, legend)
	end
	for _, place in PLACES do
		label({ AnchorPoint = Vector2.new(0.5, 0.5), Position = spot(Vector3.new(place.x, 0, place.z)), Size = UDim2.fromOffset(120, 18), Font = Ui.TITLE_FONT, TextSize = 15, TextStrokeColor3 = Ui.OUTLINE, TextStrokeTransparency = 0.1, TextXAlignment = CENTRE, Text = place.name, ZIndex = 5 }, bigSheet)
	end
	-- ring names, written along their inner edge north of the camps
	for i, zone in GameData.ZONES do
		if i > 1 then
			local at = HUB + Vector3.new(0, 0, -(zone.from + (if i == 2 then 150 else 90)))
			local tag = paper({ AnchorPoint = Vector2.new(0.5, 0.5), Position = spot(at), Size = UDim2.fromOffset(if zone.luck > 1 then 196 else 120, 30), ZIndex = 5 }, bigSheet, "pill")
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
