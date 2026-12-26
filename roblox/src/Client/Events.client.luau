-- Jungle events as this player sees them: the clock in the corner, the announcement, the sky, the rain, embers and comets.
-- The server says which event runs (attributes on ReplicatedStorage); nothing here changes the odds.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local Ui = require(Shared:WaitForChild("UiKit"))
local make, label, paper, corner, tween = Ui.make, Ui.label, Ui.paper, Ui.corner, Ui.tween
local rgb, onPaper = Ui.rgb, Ui.onPaper
local CENTRE = Enum.TextXAlignment.Center

----------------------------------------------------------------------------------------------------
-- the clock
----------------------------------------------------------------------------------------------------
local _, root = Ui.screen("Events", 5)
local plate = paper({ Name = "Clock", AnchorPoint = Vector2.new(1, 0), ClipsDescendants = true }, root)
local band = make("Frame", { Size = UDim2.new(0, 8, 1, 0), BackgroundColor3 = Ui.LEATHER, BorderSizePixel = 0 }, plate)
corner(band, 12)
local caption = label({ TextColor3 = Ui.INK_SOFT, Text = "" }, plate)
local title = label({ Font = Ui.TITLE_FONT, Text = "" }, plate)
local clock = label({ Font = Ui.TITLE_FONT, Text = "", TextXAlignment = Enum.TextXAlignment.Right }, plate)
local about = label({ TextSize = 15, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Text = "" }, plate)
local layout = nil
-- what else is running: bought Server Luck, a Party Rush, a Coin Rush
local chips = {}
local function chip(name: string, color: Color3)
	local c = paper({ Visible = false }, root)
	local edge = make("Frame", { Size = UDim2.new(0, 6, 1, 0), BackgroundColor3 = color, BorderSizePixel = 0 }, c)
	corner(edge, 12)
	local word = label({ TextSize = 13, Text = name }, c)
	local time = label({ Font = Ui.TITLE_FONT, Text = "", TextXAlignment = Enum.TextXAlignment.Right }, c)
	local this = { card = c, word = word, time = time, ends = 0 }
	table.insert(chips, this)
	return this
end
local luckChip = chip("Server Luck x" .. GameData.SERVER_LUCK_MULT, Ui.LEAF)
local partyChip = chip("Party Rush x" .. GameData.RUSH_MULT, rgb(214, 120, 70))
local rushChip = chip("Coin Rush x" .. GameData.RUSH_MULT, Ui.BRASS)
local updateChip = chip(GameData.NEXT_UPDATE.text, Ui.SKY)
updateChip.ends = GameData.NEXT_UPDATE.at
local fresh = true -- a brand-new player: no clock and no announcements until they know what planting is
ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("State").OnClientEvent:Connect(function(state)
	rushChip.ends = workspace:GetServerTimeNow() + state.rushLeft
	fresh = state.guide < 5 and state.playSeconds < 300 and state.rebirth == 0
end)
local function drawChips(now: number)
	luckChip.ends = ReplicatedStorage:GetAttribute("ServerLuckEnds") or 0
	partyChip.ends = ReplicatedStorage:GetAttribute("PartyEnds") or 0
	local n = 0
	for _, c in chips do
		local left = math.ceil(c.ends - now)
		local shown = left > 0 and not (c == updateChip and (fresh or left > 14 * 86400))
		c.card.Visible = shown
		if shown then
			local small = layout.compact
			c.card.Size = if small then UDim2.fromOffset(194, 28) else UDim2.fromOffset(172, 34)
			c.card.AnchorPoint = Vector2.new(if small then 0 else 1, 0)
			c.card.Position = if small then UDim2.fromOffset(12, 252 + n * 34) else UDim2.new(1, -326, 0, 14 + n * 42)
			c.word.Size, c.word.Position = UDim2.new(1, -20, 1, 0), UDim2.fromOffset(14, 0)
			c.time.Size, c.time.Position, c.time.TextSize = UDim2.new(1, -12, 1, 0), UDim2.new(), if small then 15 else 17
			c.time.Text = if left >= 86400 then left // 86400 .. " d " .. left % 86400 // 3600 .. " h" elseif left >= 3600 then left // 3600 .. " h " .. left % 3600 // 60 .. " m" else string.format("%d:%02d", left // 60, left % 60)
			n += 1
		end
	end
end
local function current()
	return GameData.eventById[ReplicatedStorage:GetAttribute("Event") or ""]
end
local function arrange()
	local c = layout.compact
	local live = current() ~= nil
	plate.Position = UDim2.new(1, if c then -12 else -16, 0, if c then 8 else 14)
	plate.Size = if c then UDim2.fromOffset(math.clamp(layout.width / 2 - 106 - 26, 200, 300), 56) else UDim2.fromOffset(300, if live then 112 else 58)
	caption.Size, caption.Position, caption.TextSize = UDim2.new(1, -100, 0, 16), UDim2.fromOffset(20, if c then 6 else 7), if c then 12 else 14
	title.Size, title.Position, title.TextSize = UDim2.new(1, -90, 0, 26), UDim2.fromOffset(20, if c then 22 else 24), if c then 20 else 23
	clock.Size, clock.Position, clock.TextSize = UDim2.fromOffset(80, 30), UDim2.new(1, -92, 0, if c then 13 else 14), if c then 21 else 24
	about.Visible = live and not c
	about.Size, about.Position = UDim2.new(1, -34, 0, 54), UDim2.fromOffset(20, 54)
end
Ui.onLayout(function(m)
	layout = m
	arrange()
end)
local function tick()
	local event = current()
	local now = workspace:GetServerTimeNow()
	drawChips(now)
	local shown = event or GameData.eventById[ReplicatedStorage:GetAttribute("NextEvent") or ""]
	local at = ReplicatedStorage:GetAttribute(if event then "EventEnds" else "NextEventAt")
	if fresh or not shown or not at then
		plate.Visible = false
		return
	end
	plate.Visible = true
	local left = math.max(0, math.ceil(at - now))
	caption.Text = if event then "Happening now" else "Next jungle event"
	title.Text = shown.name
	title.TextColor3 = onPaper(shown.color)
	band.BackgroundColor3 = shown.color
	clock.Text = string.format("%d:%02d", left // 60, left % 60)
	about.Text = if event then event.text else ""
end

----------------------------------------------------------------------------------------------------
-- the announcement
----------------------------------------------------------------------------------------------------
local function announce(name: string, text: string, color: Color3, seconds: number)
	local card = paper({ Name = "Announcement", Size = UDim2.fromOffset(540, 118), Position = UDim2.new(0.5, 0, 0, -140), AnchorPoint = Vector2.new(0.5, 0), ZIndex = 5 }, root)
	local strip = make("Frame", { Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = color, BorderSizePixel = 0 }, card)
	corner(strip, 8)
	label({ Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromOffset(0, 14), Font = Ui.TITLE_FONT, TextSize = 34, TextColor3 = onPaper(color), Text = name, TextXAlignment = CENTRE }, card)
	label({ Size = UDim2.new(1, -40, 0, 48), Position = UDim2.fromOffset(20, 58), TextSize = 17, TextWrapped = true, Text = text, TextXAlignment = CENTRE, TextYAlignment = Enum.TextYAlignment.Top }, card)
	tween(card, 0.5, { Position = UDim2.new(0.5, 0, 0, if layout.compact then 136 else 176) }, Enum.EasingStyle.Back)
	task.delay(seconds, function()
		tween(card, 0.35, { Position = UDim2.new(0.5, 0, 0, -140) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.wait(0.4)
		card:Destroy()
	end)
end

Ui.shout.Event:Connect(function(name: string, text: string, color: Color3, seconds: number)
	Ui.sound:Fire("epic")
	announce(name, text, color, seconds)
end)

----------------------------------------------------------------------------------------------------
-- the sky
----------------------------------------------------------------------------------------------------
local air = Lighting:WaitForChild("Atmosphere", 10) or Instance.new("Atmosphere", Lighting)
local grade = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect", Lighting)
local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds", workspace.Terrain)
local BASE = {
	hour = Lighting.ClockTime,
	light = { Brightness = Lighting.Brightness, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, ExposureCompensation = Lighting.ExposureCompensation },
	air = { Density = air.Density, Color = air.Color, Decay = air.Decay, Haze = air.Haze, Glare = air.Glare },
	grade = { TintColor = grade.TintColor, Saturation = grade.Saturation },
	clouds = { Cover = clouds.Cover, Density = clouds.Density, Color = clouds.Color },
}
-- nights stay bright enough to play in
local LOOKS = {
	monsoon = {
		hour = 15.5,
		light = { Brightness = 1.3, Ambient = rgb(92, 104, 112), OutdoorAmbient = rgb(132, 146, 156), ExposureCompensation = 0.15 },
		air = { Density = 0.36, Color = rgb(150, 168, 176), Decay = rgb(92, 108, 118), Haze = 2.2, Glare = 0 },
		grade = { TintColor = rgb(232, 242, 250), Saturation = 0.04 },
		clouds = { Cover = 0.92, Density = 0.75, Color = rgb(138, 150, 160) },
	},
	golden_hour = {
		hour = 16.7,
		light = { Brightness = 3.4, Ambient = rgb(124, 98, 66), OutdoorAmbient = rgb(184, 148, 98), ExposureCompensation = 0.2 },
		air = { Density = 0.32, Color = rgb(255, 204, 128), Decay = rgb(214, 130, 66), Haze = 1.6, Glare = 0.5 },
		grade = { TintColor = rgb(255, 232, 192), Saturation = 0.24 },
		clouds = { Cover = 0.6, Density = 0.4, Color = rgb(255, 214, 170) },
	},
	ember_night = {
		hour = 24,
		light = { Brightness = 1.6, Ambient = rgb(134, 90, 82), OutdoorAmbient = rgb(180, 118, 104), ExposureCompensation = 0.55 },
		air = { Density = 0.3, Color = rgb(120, 40, 38), Decay = rgb(90, 24, 24), Haze = 1.8, Glare = 0 },
		grade = { TintColor = rgb(255, 222, 206), Saturation = 0.16 },
		clouds = { Cover = 0.7, Density = 0.55, Color = rgb(150, 66, 56) },
	},
	comet_night = {
		hour = 24,
		light = { Brightness = 1.8, Ambient = rgb(92, 100, 150), OutdoorAmbient = rgb(122, 134, 198), ExposureCompensation = 0.5 },
		air = { Density = 0.22, Color = rgb(48, 58, 116), Decay = rgb(30, 34, 84), Haze = 1, Glare = 0 },
		grade = { TintColor = rgb(222, 230, 255), Saturation = 0.16 },
		clouds = { Cover = 0.3, Density = 0.3, Color = rgb(96, 108, 168) },
	},
}
local hour = Instance.new("NumberValue")
hour.Value = BASE.hour
hour.Changed:Connect(function(v)
	Lighting.ClockTime = v % 24
end)
local function setSky(id: string?, seconds: number)
	local look = id and LOOKS[id] or BASE
	local ease = TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	-- time only ever moves forward: night falls after the afternoon and the sun comes up again after the night
	local to = look.hour
	if to < hour.Value - 6 then
		to += 24
	end
	local turn = TweenService:Create(hour, ease, { Value = to })
	turn.Completed:Connect(function(state)
		if state == Enum.PlaybackState.Completed and hour.Value > 24 then
			hour.Value -= 24
		end
	end)
	turn:Play()
	TweenService:Create(Lighting, ease, look.light):Play()
	TweenService:Create(air, ease, look.air):Play()
	TweenService:Create(grade, ease, look.grade):Play()
	TweenService:Create(clouds, ease, look.clouds):Play()
end

----------------------------------------------------------------------------------------------------
-- weather: one unseen part that follows the camera, with the rain and the embers on it
----------------------------------------------------------------------------------------------------
local cloud = make("Part", { Name = "Weather", Size = Vector3.new(90, 1, 90), Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1 }, workspace)
local rain = make("ParticleEmitter", {
	Name = "Rain", Enabled = false, Rate = 420, Lifetime = NumberRange.new(0.75), Speed = NumberRange.new(85), SpreadAngle = Vector2.new(2, 2), EmissionDirection = Enum.NormalId.Bottom,
	Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(196, 222, 236)), Transparency = NumberSequence.new(0.35), LightEmission = 0.25, LightInfluence = 0.4,
	Size = NumberSequence.new(0.9), Squash = NumberSequence.new(2.6), Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, LockedToPart = false,
}, cloud)
local embers = make("ParticleEmitter", {
	Name = "Embers", Enabled = false, Rate = 34, Lifetime = NumberRange.new(5, 8), Speed = NumberRange.new(2, 5), SpreadAngle = Vector2.new(50, 50), EmissionDirection = Enum.NormalId.Top,
	Color = ColorSequence.new(rgb(255, 170, 70), rgb(255, 70, 30)), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.1), NumberSequenceKeypoint.new(0.8, 0.3), NumberSequenceKeypoint.new(1, 1) }),
	LightEmission = 1, LightInfluence = 0, Size = NumberSequence.new(0.34, 0.12), Acceleration = Vector3.new(1.2, 0.8, 0.4),
}, cloud)
local rng = Random.new()
local function comet(eye: Vector3, look: Vector3)
	-- most of them where the player is looking, low enough over the trees to be in view
	local angle = math.atan2(look.Z, look.X) + rng:NextNumber(-0.9, 0.9)
	local far = rng:NextNumber(500, 1100)
	local from = eye + Vector3.new(math.cos(angle) * far, far * rng:NextNumber(0.24, 0.5), math.sin(angle) * far)
	local side = Vector3.new(-look.Z, 0, look.X).Unit * (if rng:NextInteger(0, 1) == 0 then 1 else -1)
	local ball = make("Part", { Name = "Comet", Shape = Enum.PartType.Ball, Size = Vector3.one * 7, Position = from, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Color = rgb(226, 234, 255) }, workspace)
	local a = make("Attachment", { Position = Vector3.new(0, 3, 0) }, ball)
	local b = make("Attachment", { Position = Vector3.new(0, -3, 0) }, ball)
	make("Trail", { Attachment0 = a, Attachment1 = b, Lifetime = 0.7, FaceCamera = true, LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(rgb(236, 242, 255), rgb(120, 140, 255)), Transparency = NumberSequence.new(0.1, 1), WidthScale = NumberSequence.new(1, 0) }, ball)
	local seconds = rng:NextNumber(1.3, 2.1)
	TweenService:Create(ball, TweenInfo.new(seconds, Enum.EasingStyle.Linear), { Position = from + side * far * 0.55 - Vector3.new(0, far * 0.2, 0) }):Play()
	task.delay(seconds, function()
		ball.Transparency = 1
		task.wait(0.8)
		ball:Destroy()
	end)
end
local nextComet = 0
RunService.RenderStepped:Connect(function()
	local event = current()
	local camera = workspace.CurrentCamera
	if not camera or not event then
		return
	end
	local eye = camera.CFrame.Position
	if event.id == "monsoon" then
		cloud.CFrame = CFrame.new(eye + camera.CFrame.LookVector * Vector3.new(18, 0, 18) + Vector3.new(0, 34, 0))
	elseif event.id == "ember_night" then
		cloud.CFrame = CFrame.new(eye + Vector3.new(0, -9, 0))
	elseif event.id == "comet_night" and os.clock() > nextComet then
		nextComet = os.clock() + rng:NextNumber(0.25, 1.1)
		comet(eye, camera.CFrame.LookVector * Vector3.new(1, 0, 1))
	end
end)

----------------------------------------------------------------------------------------------------
-- an event starts or ends
----------------------------------------------------------------------------------------------------
local was = nil
local function changed(first: boolean)
	local event = current()
	if event == was then
		return
	end
	local before = was
	was = event
	arrange()
	tick()
	rain.Enabled = event ~= nil and event.id == "monsoon"
	embers.Enabled = event ~= nil and event.id == "ember_night"
	setSky(event and event.id, if first then 1 else 5)
	if fresh then
		return
	end
	if event then
		announce(event.name, event.text .. " Extra plants stand on the camp meadow.", event.color, 7)
	elseif before then
		local up = GameData.eventById[ReplicatedStorage:GetAttribute("NextEvent") or ""]
		announce(before.name .. " is over", "The event plants have withered." .. (if up then " Next: " .. up.name .. ", at " .. (if os.date("!*t", ReplicatedStorage:GetAttribute("NextEventAt")).min == 0 then "the full hour." else "half past.") else ""), Ui.LEATHER, 5)
	end
end
ReplicatedStorage:GetAttributeChangedSignal("Event"):Connect(function()
	changed(false)
end)
changed(true)
while true do
	tick()
	task.wait(0.5)
end
