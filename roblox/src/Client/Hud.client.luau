-- The whole on-screen interface: coins, camp buttons, the guide, the find moment, the server feed and the Field Index.
-- Look: an expedition's field journal. Paper panels, ink text, leather edges, chunky press-down buttons. No emoji.
-- Nothing here decides anything: every number comes from the server's State and Notify messages.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local PlantModels = require(Shared:WaitForChild("PlantModels"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
pcall(function()
	-- our own health bar replaces the stock one
	game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
end)
local StateRemote, NotifyRemote, ActionRemote = Remotes:WaitForChild("State"), Remotes:WaitForChild("Notify"), Remotes:WaitForChild("Action")

local player = Players.LocalPlayer
local commas = GameData.commas

local rgb = Color3.fromRGB
local PAPER, PAPER_DARK, PAPER_EDGE = rgb(244, 232, 201), rgb(228, 211, 170), rgb(201, 180, 134)
local INK, INK_SOFT = rgb(46, 34, 24), rgb(112, 92, 68)
local LEATHER, LEATHER_DARK = rgb(118, 76, 42), rgb(78, 48, 26)
local LEAF, LEAF_LIP = rgb(64, 160, 70), rgb(36, 104, 46)
local IDLE, IDLE_LIP = rgb(176, 160, 132), rgb(128, 112, 88)
local BRASS, BRASS_DARK = rgb(246, 190, 56), rgb(176, 120, 22)
local STAMP = rgb(196, 62, 44)
local TITLE_FONT = Enum.Font.FredokaOne
local BODY = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)
local BODY_HEAVY = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)

----------------------------------------------------------------------------------------------------
-- small builders
----------------------------------------------------------------------------------------------------
local function make(class: string, props, parent: Instance?)
	local inst = Instance.new(class)
	for key, value in props do
		(inst :: any)[key] = value
	end
	inst.Parent = parent
	return inst
end
local function corner(parent: Instance, radius: number)
	return make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end
local function stroke(parent: Instance, color: Color3, thickness: number)
	return make("UIStroke", { Color = color, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end
local function tween(inst: Instance, seconds: number, props, style: Enum.EasingStyle?, direction: Enum.EasingDirection?)
	local t = TweenService:Create(inst, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end
local function hex(c: Color3): string
	return string.format("#%02x%02x%02x", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end
-- tier colours are picked for the 3D world; on paper they need to be darker to read
local function onPaper(c: Color3): Color3
	local h, s, v = c:ToHSV()
	return Color3.fromHSV(h, math.max(s, 0.55), math.min(v, 0.62))
end
local function label(props, parent: Instance?)
	local base = { BackgroundTransparency = 1, TextColor3 = INK, FontFace = BODY, TextSize = 16, RichText = true, TextXAlignment = Enum.TextXAlignment.Left }
	for key, value in props do
		base[key] = value
	end
	return make("TextLabel", base, parent)
end
local function paper(props, parent: Instance?)
	local base = { BackgroundColor3 = PAPER, BorderSizePixel = 0 }
	for key, value in props do
		base[key] = value
	end
	local f = make("Frame", base, parent)
	corner(f, 12)
	stroke(f, LEATHER, 3)
	return f
end
-- a drawn coin: brass disc with a darker ring
local function coin(parent: Instance, size: number, position: UDim2, anchor: Vector2?)
	local c = make("Frame", { Size = UDim2.fromOffset(size, size), Position = position, AnchorPoint = anchor or Vector2.zero, BackgroundColor3 = BRASS, BorderSizePixel = 0 }, parent)
	corner(c, size)
	stroke(c, BRASS_DARK, math.max(2, size / 9))
	local inner = make("Frame", { Size = UDim2.fromScale(0.46, 0.46), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = rgb(255, 222, 120), BorderSizePixel = 0 }, c)
	corner(inner, size)
	return c
end
-- a button that sits on a darker lip and sinks when pressed
local function chunky(parent: Instance, size: UDim2, position: UDim2, face: Color3, lip: Color3)
	local holder = make("Frame", { Size = size, Position = position, BackgroundColor3 = lip, BorderSizePixel = 0 }, parent)
	corner(holder, 12)
	local button = make("TextButton", { Size = UDim2.new(1, 0, 1, -5), BackgroundColor3 = face, BorderSizePixel = 0, AutoButtonColor = false, Text = "" }, holder)
	corner(button, 12)
	local shine = make("Frame", { Size = UDim2.new(1, -16, 0, 3), Position = UDim2.fromOffset(8, 5), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.72, BorderSizePixel = 0 }, button)
	corner(shine, 3)
	local down = false
	local function settle()
		tween(button, 0.07, { Position = UDim2.fromOffset(0, if down then 4 else 0) })
	end
	button.MouseButton1Down:Connect(function()
		down = true
		settle()
	end)
	button.MouseButton1Up:Connect(function()
		down = false
		settle()
	end)
	button.MouseLeave:Connect(function()
		down = false
		settle()
	end)
	return { holder = holder, button = button }
end

local function describe(plantId: string, variantIndex: number?)
	local plant = GameData.plantById[plantId]
	local tier = GameData.TIERS[plant.tier]
	local variant = variantIndex and GameData.VARIANTS[variantIndex]
	return plant, tier, variant
end

-- a small 3D picture of a plant
local function portrait(parent: Instance, plantId: string, variant, size: UDim2, position: UDim2)
	local view = make("ViewportFrame", { Size = size, Position = position, BackgroundTransparency = 1, Ambient = rgb(170, 170, 170), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -2, -1) }, parent)
	local model = PlantModels.build(plantId, variant, 1)
	model:PivotTo(CFrame.new())
	model.Parent = view
	local cf, extent = model:GetBoundingBox()
	local reach = math.max(extent.X, extent.Y, extent.Z)
	local camera = make("Camera", { FieldOfView = 36 }, view)
	view.CurrentCamera = camera
	local centre = cf.Position
	local function aim(angle: number)
		local eye = centre + Vector3.new(math.cos(angle), 0.42, math.sin(angle)).Unit * reach * 1.75
		camera.CFrame = CFrame.lookAt(eye, centre)
	end
	aim(0.9)
	return view, aim
end

----------------------------------------------------------------------------------------------------
-- root, scaled so the layout holds on small screens
----------------------------------------------------------------------------------------------------
local gui = make("ScreenGui", { Name = "Hud", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 5 }, player:WaitForChild("PlayerGui"))
local root = make("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
local uiScale = make("UIScale", {}, root)
local function fit()
	local camera = workspace.CurrentCamera
	local view = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	local s = math.clamp(math.min(view.Y / 820, view.X / 1280), 0.55, 1.15)
	uiScale.Scale = s
	root.Size = UDim2.fromScale(1 / s, 1 / s)
end
fit()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

----------------------------------------------------------------------------------------------------
-- coins
----------------------------------------------------------------------------------------------------
local plate = paper({ Size = UDim2.fromOffset(300, 78), Position = UDim2.new(0.5, 0, 0, 14), AnchorPoint = Vector2.new(0.5, 0) }, root)
coin(plate, 40, UDim2.fromOffset(18, 19))
local coinLabel = label({ Size = UDim2.new(1, -78, 0, 40), Position = UDim2.fromOffset(68, 8), Font = TITLE_FONT, TextSize = 36, Text = "0" }, plate)
local incomeLabel = label({ Size = UDim2.new(1, -78, 0, 20), Position = UDim2.fromOffset(69, 48), TextSize = 16, TextColor3 = INK_SOFT, Text = "" }, plate)

----------------------------------------------------------------------------------------------------
-- camp buttons
----------------------------------------------------------------------------------------------------
local buttons = {}
local stack = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(230, 422), Position = UDim2.new(0, 16, 0.5, -196) }, root)
for i, action in { "BuyLuck", "ExpandBeds", "Rebirth" } do
	local b = chunky(stack, UDim2.fromOffset(230, 70), UDim2.fromOffset(0, (i - 1) * 80), IDLE, IDLE_LIP)
	local title = label({ Size = UDim2.new(1, -24, 0, 26), Position = UDim2.fromOffset(14, 9), Font = TITLE_FONT, TextSize = 22, TextColor3 = Color3.new(1, 1, 1), Text = "" }, b.button)
	local dot = coin(b.button, 16, UDim2.fromOffset(14, 39))
	local sub = label({ Size = UDim2.new(1, -44, 0, 20), Position = UDim2.fromOffset(36, 37), FontFace = BODY_HEAVY, TextSize = 16, TextColor3 = rgb(255, 244, 214), Text = "" }, b.button)
	b.button.MouseButton1Click:Connect(function()
		ActionRemote:FireServer(action)
	end)
	buttons[action] = { holder = b.holder, button = b.button, title = title, sub = sub, dot = dot }
end
local indexButton = chunky(stack, UDim2.fromOffset(230, 52), UDim2.fromOffset(0, 248), LEATHER, LEATHER_DARK)
label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 22, TextColor3 = PAPER, Text = "Field Index", TextXAlignment = Enum.TextXAlignment.Center }, indexButton.button)
local dailyButton = chunky(stack, UDim2.fromOffset(230, 52), UDim2.fromOffset(0, 308), LEATHER, LEATHER_DARK)
label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 22, TextColor3 = PAPER, Text = "Daily Rewards", TextXAlignment = Enum.TextXAlignment.Center }, dailyButton.button)
-- a red dot on the button while today's reward is waiting
local dailyDot = make("Frame", { Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, -4, 0, -6), AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = STAMP, BorderSizePixel = 0, Visible = false, ZIndex = 3 }, dailyButton.holder)
corner(dailyDot, 18)
stroke(dailyDot, PAPER, 2)

local homeButton = chunky(stack, UDim2.fromOffset(230, 52), UDim2.fromOffset(0, 368), LEATHER, LEATHER_DARK)
local homeLabel = label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 22, TextColor3 = PAPER, Text = "Return to Camp", TextXAlignment = Enum.TextXAlignment.Center }, homeButton.button)
homeButton.button.MouseButton1Click:Connect(function()
	ActionRemote:FireServer("GoHome")
end)
local homeReadyAt = 0

-- health and bag, above the tool bar
local bagPlate = paper({ Size = UDim2.fromOffset(420, 62), Position = UDim2.new(0.5, 0, 1, -84), AnchorPoint = Vector2.new(0.5, 1) }, root)
local healthTrack = make("Frame", { Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(12, 9), BackgroundColor3 = rgb(120, 92, 72), BorderSizePixel = 0 }, bagPlate)
corner(healthTrack, 10)
local healthFill = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = STAMP, BorderSizePixel = 0 }, healthTrack)
corner(healthFill, 10)
local healthLabel = label({ Size = UDim2.fromScale(1, 1), FontFace = BODY_HEAVY, TextSize = 14, TextColor3 = Color3.new(1, 1, 1), Text = "", TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2 }, healthTrack)
local bagLabel = label({ Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 33), TextSize = 16, Text = "", TextXAlignment = Enum.TextXAlignment.Center }, bagPlate)
local function watchHealth(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 15) :: Humanoid?
	if not humanoid then
		return
	end
	local function show()
		local k = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
		tween(healthFill, 0.15, { Size = UDim2.fromScale(k, 1) })
		healthLabel.Text = math.max(0, math.ceil(humanoid.Health)) .. " / " .. math.ceil(humanoid.MaxHealth) .. " health"
	end
	humanoid.HealthChanged:Connect(show)
	show()
end
player.CharacterAdded:Connect(watchHealth)
if player.Character then
	task.spawn(watchHealth, player.Character)
end
-- the edges of the view redden when something bites
local hurtFrame = make("Frame", { Name = "Hurt", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 19 }, root)
local hurtEdges = {}
for _, e in { { UDim2.fromScale(1, 0.22), UDim2.fromScale(0, 0), 90 }, { UDim2.fromScale(1, 0.22), UDim2.fromScale(0, 0.78), 270 }, { UDim2.fromScale(0.16, 1), UDim2.fromScale(0, 0), 0 }, { UDim2.fromScale(0.16, 1), UDim2.fromScale(0.84, 0), 180 } } do
	local f = make("Frame", { Size = e[1], Position = e[2], BackgroundColor3 = rgb(180, 20, 16), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 19 }, hurtFrame)
	make("UIGradient", { Rotation = e[3], Transparency = NumberSequence.new(0, 1) }, f)
	table.insert(hurtEdges, f)
end
local function showHurt(dmg: number)
	for _, f in hurtEdges do
		f.BackgroundTransparency = math.clamp(0.7 - dmg / 90, 0.1, 0.65)
		tween(f, 0.6, { BackgroundTransparency = 1 })
	end
end
local saveLabel = label({ Size = UDim2.fromOffset(360, 20), Position = UDim2.new(1, -14, 1, -10), AnchorPoint = Vector2.new(1, 1), TextSize = 14, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.4, TextXAlignment = Enum.TextXAlignment.Right, Text = "" }, root)

----------------------------------------------------------------------------------------------------
-- messages
----------------------------------------------------------------------------------------------------
local toastList = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(560, 200), Position = UDim2.new(0.5, 0, 1, -158), AnchorPoint = Vector2.new(0.5, 1) }, root)
make("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, toastList)
local toastOrder = 0
local function toast(text: string, tone: string?, seconds: number?)
	toastOrder += 1
	local edge = if tone == "bad" then STAMP elseif tone == "good" then LEAF_LIP else LEATHER
	local card = make("Frame", { BackgroundColor3 = PAPER, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.XY, LayoutOrder = toastOrder }, toastList)
	corner(card, 10)
	stroke(card, edge, 3)
	make("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, card)
	label({ AutomaticSize = Enum.AutomaticSize.XY, TextSize = 17, Text = text, TextWrapped = false }, card)
	task.delay(seconds or 3.2, function()
		card:Destroy()
	end)
end

local feed = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(380, 160), Position = UDim2.new(1, -14, 0, 64), AnchorPoint = Vector2.new(1, 0) }, root)
make("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, feed)
local feedOrder = 0
local function feedLine(who: string, plantId: string, variantIndex: number?, oneIn: number)
	local plant, tier, variant = describe(plantId, variantIndex)
	feedOrder += 1
	local card = make("Frame", { BackgroundColor3 = PAPER, BackgroundTransparency = 0.08, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.XY, LayoutOrder = feedOrder }, feed)
	corner(card, 8)
	stroke(card, PAPER_EDGE, 2)
	make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5) }, card)
	local name = (if variant then variant.name .. " " else "") .. plant.name
	label({ AutomaticSize = Enum.AutomaticSize.XY, TextSize = 15, Text = who .. ' found <font color="' .. hex(onPaper(tier.color)) .. '">' .. name .. "</font>  1 in " .. commas(oneIn) }, card)
	task.delay(9, function()
		card:Destroy()
	end)
end

----------------------------------------------------------------------------------------------------
-- the find moment: the rarer the find, the bigger the moment
----------------------------------------------------------------------------------------------------
local wash = make("Frame", { Name = "Wash", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 20 }, root)
local rays = make("Frame", { Name = "Rays", Size = UDim2.fromOffset(1500, 1500), Position = UDim2.fromScale(0.5, 0.44), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 21, Visible = false }, root)
local rayBars = {}
for i = 0, 11 do
	table.insert(rayBars, make("Frame", { Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = i * 15, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.8, BorderSizePixel = 0, ZIndex = 21 }, rays))
end
local hush = label({ Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromScale(0, 0.42), Font = TITLE_FONT, TextSize = 30, TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1, Text = "Something stirs in the jungle", TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 22 }, root)

local findQueue = {}
local findBusy = false
local function playFind(info)
	local plant, tier, variant = describe(info.plant, info.variant)
	local shine = if variant then variant.color else tier.color
	local name = (if variant then variant.name .. " " else "") .. plant.name
	local isNew = info.newSpecies or info.newVariant
	local level = if info.oneIn >= 100000 then 3 elseif info.oneIn >= 1000 then 2 elseif info.oneIn >= 25 then 1 else 0

	if level == 0 then
		toast("+1 " .. name .. '  <font color="' .. hex(onPaper(tier.color)) .. '">' .. tier.name .. "</font>" .. (if isNew then '  <font color="' .. hex(STAMP) .. '">New</font>' else ""), nil, 2.4)
		return
	end

	local camera = workspace.CurrentCamera
	if level == 3 then
		wash.BackgroundColor3 = Color3.new(0, 0, 0)
		tween(wash, 0.5, { BackgroundTransparency = 0.25 })
		tween(hush, 0.5, { TextTransparency = 0 })
		task.wait(1.4)
		tween(hush, 0.2, { TextTransparency = 1 })
	end
	if level >= 2 then
		wash.BackgroundColor3 = shine
		wash.BackgroundTransparency = 0.1
		tween(wash, 1.1, { BackgroundTransparency = 0.78 })
		for _, bar in rayBars do
			bar.BackgroundColor3 = shine:Lerp(Color3.new(1, 1, 1), 0.6)
		end
		rays.Visible = true
		rays.Size = UDim2.fromOffset(300, 300)
		tween(rays, 0.5, { Size = UDim2.fromOffset(1500, 1500) }, Enum.EasingStyle.Back)
		if camera then
			local fov = camera.FieldOfView
			camera.FieldOfView = fov - 9
			tween(camera, 0.7, { FieldOfView = fov }, Enum.EasingStyle.Elastic)
		end
	end

	local big = level >= 2
	local width, height = if big then 520 else 420, if big then 300 else 132
	local card = paper({ Size = UDim2.fromOffset(width, height), Position = UDim2.new(0.5, 0, if big then 0.44 else 0.2, 0), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 23 }, root)
	local cardScale = make("UIScale", { Scale = 0.6 }, card)
	tween(cardScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	local view, aim
	if big then
		view, aim = portrait(card, info.plant, variant, UDim2.fromOffset(170, 170), UDim2.new(0.5, -85, 0, 6))
		view.ZIndex = 24
		label({ Size = UDim2.new(1, 0, 0, 38), Position = UDim2.fromOffset(0, 176), Font = TITLE_FONT, TextSize = 34, TextColor3 = onPaper(shine), Text = name, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 24 }, card)
		label({ Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 214), TextSize = 18, TextColor3 = onPaper(tier.color), Text = tier.name, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 24 }, card)
	else
		view, aim = portrait(card, info.plant, variant, UDim2.fromOffset(112, 112), UDim2.fromOffset(10, 10))
		view.ZIndex = 24
		label({ Size = UDim2.new(1, -140, 0, 34), Position = UDim2.fromOffset(130, 14), Font = TITLE_FONT, TextSize = 28, TextColor3 = onPaper(shine), Text = name, TextScaled = false, ZIndex = 24 }, card)
		label({ Size = UDim2.new(1, -140, 0, 22), Position = UDim2.fromOffset(131, 50), TextSize = 17, TextColor3 = onPaper(tier.color), Text = tier.name, ZIndex = 24 }, card)
	end
	local odds = label({
		Size = if big then UDim2.new(1, 0, 0, 34) else UDim2.new(1, -140, 0, 30),
		Position = if big then UDim2.fromOffset(0, 246) else UDim2.fromOffset(130, 82),
		Font = TITLE_FONT,
		TextSize = if big then 30 else 24,
		Text = "1 in 1",
		TextXAlignment = if big then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left,
		ZIndex = 24,
	}, card)
	if isNew then
		local stamp = label({ Size = UDim2.fromOffset(84, 34), Position = UDim2.new(1, -18, 0, 14), AnchorPoint = Vector2.new(1, 0), Rotation = 9, Font = TITLE_FONT, TextSize = 22, TextColor3 = STAMP, Text = "NEW", TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 25 }, card)
		stroke(stamp, STAMP, 3).ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		corner(stamp, 6)
	end

	-- the odds count up, the picture turns, the rays wheel round
	local hold = if level == 3 then 6 elseif level == 2 then 4.2 else 2.6
	local countFor = if big then 1.1 else 0.5
	local started = os.clock()
	local spin = RunService.RenderStepped:Connect(function()
		local t = os.clock() - started
		aim(0.9 + t * 1.3)
		rays.Rotation = t * 22
		local k = math.clamp(t / countFor, 0, 1)
		odds.Text = "1 in " .. commas(math.max(1, math.floor(info.oneIn ^ k)))
	end)
	task.wait(hold)
	spin:Disconnect()
	odds.Text = "1 in " .. commas(info.oneIn)
	tween(cardScale, 0.2, { Scale = 0.7 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tween(wash, 0.3, { BackgroundTransparency = 1 })
	task.wait(0.2)
	card:Destroy()
	rays.Visible = false
end
local function showFind(info)
	table.insert(findQueue, info)
	if findBusy then
		return
	end
	findBusy = true
	task.spawn(function()
		while #findQueue > 0 do
			local ok, err = pcall(playFind, table.remove(findQueue, 1))
			if not ok then
				warn("find moment failed: " .. tostring(err))
				wash.BackgroundTransparency = 1
				rays.Visible = false
			end
		end
		findBusy = false
	end)
end

----------------------------------------------------------------------------------------------------
-- the guide: one next thing to do, and a marker in the world showing where
----------------------------------------------------------------------------------------------------
local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local use = if touch then "tap the button on it" else "hold E"
local STEPS = {
	{ text = "Pick the plant growing beside your camp: walk up to it and " .. use .. ".", done = function(s) return s.gathers >= 1 end, target = "plant" },
	{ text = "Carry it home. Stand at a soil bed on your camp deck and " .. use .. " to plant it.", done = function(s) return s.beds >= 1 or s.gathers >= 2 end, target = "camp" },
	{ text = "A rare plant has come up near your camp. Go and pick it.", done = function(s) return s.gathers >= 2 end, target = "plant" },
	{ text = "Fill four beds. Every planted bed pays coins every 5 seconds.", done = function(s) return s.beds >= 4 or s.rebirth >= 1 end, target = "camp" },
	{ text = "Buy Luck once. Luck makes rare plants and variants turn up more often.", done = function(s) return s.luck >= 1 or s.rebirth >= 1 end },
	{ text = "Beat an animal: walk out of the meadow, click to swing, then " .. use .. " to carry it to the pen behind your camp.", done = function(s) return s.pen >= 1 or s.rebirth >= 1 end },
	{ text = "Open the Field Index to see every plant on the island.", done = function(s) return s.indexSeen end },
	{ text = "Expand your camp to 9 beds.", done = function(s) return s.bedCount >= 9 end },
	{ text = "Save up and Rebirth: coins and Luck start over, your camp earns x1.5 for good.", done = function(s) return s.rebirth >= 1 end },
}
local guide = paper({ Size = UDim2.fromOffset(560, 58), Position = UDim2.new(0.5, 0, 0, 102), AnchorPoint = Vector2.new(0.5, 0), Visible = false }, root)
local guideBadge = make("Frame", { Size = UDim2.fromOffset(40, 40), Position = UDim2.fromOffset(9, 9), BackgroundColor3 = LEATHER, BorderSizePixel = 0 }, guide)
corner(guideBadge, 40)
local guideCount = label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 18, TextColor3 = PAPER, Text = "1/8", TextXAlignment = Enum.TextXAlignment.Center }, guideBadge)
local guideText = label({ Size = UDim2.new(1, -70, 0, 40), Position = UDim2.fromOffset(60, 5), TextSize = 16, TextWrapped = true, Text = "" }, guide)
local guideTrack = make("Frame", { Size = UDim2.new(1, -70, 0, 5), Position = UDim2.new(0, 60, 1, -11), BackgroundColor3 = PAPER_DARK, BorderSizePixel = 0 }, guide)
corner(guideTrack, 5)
local guideFill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = LEAF, BorderSizePixel = 0 }, guideTrack)
corner(guideFill, 5)

local marker = make("BillboardGui", { Name = "GuideMarker", Size = UDim2.fromOffset(150, 64), StudsOffsetWorldSpace = Vector3.new(0, 7, 0), AlwaysOnTop = true, LightInfluence = 0, Enabled = false, ResetOnSpawn = false }, player.PlayerGui)
local diamond = make("Frame", { Size = UDim2.fromOffset(22, 22), Position = UDim2.new(0.5, 0, 1, -16), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, BackgroundColor3 = BRASS, BorderSizePixel = 0 }, marker)
stroke(diamond, LEATHER_DARK, 3)
local markerText = label({ Size = UDim2.new(1, 0, 0, 22), Font = TITLE_FONT, TextSize = 18, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0, TextStrokeColor3 = LEATHER_DARK, Text = "", TextXAlignment = Enum.TextXAlignment.Center }, marker)
local guideTarget: string? = nil

local function myPlot(): Model?
	local world = workspace:FindFirstChild("World")
	local plots = world and world:FindFirstChild("Plots")
	for _, plot in if plots then plots:GetChildren() else {} do
		if plot:GetAttribute("OwnerId") == player.UserId then
			return plot
		end
	end
	return nil
end
local function myPlant(): Model?
	local plants = workspace:FindFirstChild("Plants")
	for _, plant in if plants then plants:GetChildren() else {} do
		if plant:GetAttribute("OwnerId") == player.UserId and not plant:GetAttribute("Taken") then
			return plant
		end
	end
	return nil
end
task.spawn(function()
	while true do
		local adornee: Instance? = nil
		if guideTarget == "plant" then
			local plant = myPlant()
			adornee = plant and plant.PrimaryPart
		elseif guideTarget == "camp" then
			local plot = myPlot()
			adornee = plot and plot:FindFirstChild("Deck")
		end
		marker.Adornee = adornee
		marker.Enabled = adornee ~= nil
		local character = player.Character
		local rootPart = character and character:FindFirstChild("HumanoidRootPart")
		if adornee and rootPart then
			local studs = math.floor(((adornee :: BasePart).Position - rootPart.Position).Magnitude)
			markerText.Text = (if guideTarget == "plant" then "Pick this" else "Your camp") .. "  " .. studs .. " studs"
			marker.Enabled = studs > 9
		end
		task.wait(0.4)
	end
end)

local function updateGuide(state)
	local at = #STEPS + 1
	for i, step in STEPS do
		if not step.done(state) then
			at = i
			break
		end
	end
	if at > #STEPS then
		guide.Visible = false
		guideTarget = nil
		return
	end
	guide.Visible = true
	guideCount.Text = at .. "/" .. #STEPS
	guideText.Text = STEPS[at].text
	guideTarget = STEPS[at].target
	tween(guideFill, 0.3, { Size = UDim2.fromScale((at - 1) / #STEPS, 1) })
end

----------------------------------------------------------------------------------------------------
-- the Field Index
----------------------------------------------------------------------------------------------------
local shade = make("TextButton", { Name = "Shade", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 10 }, root)
local book = paper({ Size = UDim2.fromOffset(880, 640), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 11 }, root)
local bookHead = make("Frame", { Size = UDim2.new(1, 0, 0, 74), BackgroundColor3 = LEATHER, BorderSizePixel = 0, ZIndex = 11 }, book)
corner(bookHead, 12)
make("Frame", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14), BackgroundColor3 = LEATHER, BorderSizePixel = 0, ZIndex = 11 }, bookHead)
label({ Size = UDim2.fromOffset(300, 36), Position = UDim2.fromOffset(22, 8), Font = TITLE_FONT, TextSize = 30, TextColor3 = PAPER, Text = "Field Index", ZIndex = 12 }, bookHead)
local bookSub = label({ Size = UDim2.new(1, -120, 0, 22), Position = UDim2.fromOffset(23, 44), TextSize = 16, TextColor3 = rgb(240, 220, 180), Text = "", ZIndex = 12 }, bookHead)
local closeButton = chunky(bookHead, UDim2.fromOffset(92, 44), UDim2.new(1, -108, 0, 14), STAMP, rgb(130, 36, 26))
closeButton.holder.ZIndex = 12
closeButton.button.ZIndex = 12
label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 20, TextColor3 = Color3.new(1, 1, 1), Text = "Close", TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 13 }, closeButton.button)
local grid = make("Frame", { Size = UDim2.new(1, -32, 0, 484), Position = UDim2.fromOffset(16, 86), BackgroundTransparency = 1, ZIndex = 11 }, book)
make("UIGridLayout", { CellSize = UDim2.fromOffset(134, 116), CellPadding = UDim2.fromOffset(7, 6), SortOrder = Enum.SortOrder.LayoutOrder, FillDirectionMaxCells = 6 }, grid)
local detail = label({ Size = UDim2.new(1, -40, 0, 48), Position = UDim2.new(0, 20, 1, -58), TextSize = 16, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Text = "Point at a plant to read about it.", ZIndex = 12 }, book)

local cells = {}
local lastState = nil
local function describeCell(plant)
	local tier = GameData.TIERS[plant.tier]
	local found = lastState and lastState.found[plant.id]
	local odds = "1 in " .. commas(GameData.oneIn(plant.id, nil))
	local tierText = '<font color="' .. hex(onPaper(tier.color)) .. '">' .. tier.name .. "</font>"
	if not found then
		detail.Text = "Not found yet.  " .. tierText .. " plant, " .. odds .. " each time a plant grows."
		return
	end
	local names = {}
	local mine = lastState.foundVariants[plant.id] or {}
	for _, variant in GameData.VARIANTS do
		if mine[variant.id] then
			table.insert(names, variant.name .. " x" .. variant.mult)
		end
	end
	detail.Text = "<b>" .. plant.name .. "</b>  " .. tierText .. "  " .. odds .. "  earns " .. commas(plant.value) .. " coins every " .. GameData.TICK_SECONDS .. " s when planted.\nVariants found: " .. (if #names > 0 then table.concat(names, ", ") else "none yet") .. "."
end
local function buildIndex()
	for i, plant in GameData.PLANTS do
		local tier = GameData.TIERS[plant.tier]
		local cell = make("TextButton", { BackgroundColor3 = PAPER_DARK, BorderSizePixel = 0, Text = "", AutoButtonColor = false, LayoutOrder = i, ZIndex = 12 }, grid)
		corner(cell, 8)
		local edge = stroke(cell, PAPER_EDGE, 2)
		local view = portrait(cell, plant.id, nil, UDim2.fromOffset(74, 74), UDim2.new(0.5, -37, 0, 2))
		view.ZIndex = 13
		local name = label({ Size = UDim2.new(1, -6, 0, 18), Position = UDim2.fromOffset(3, 76), TextSize = 13, Text = "", TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 13 }, cell)
		local pips = make("Frame", { Size = UDim2.new(1, 0, 0, 10), Position = UDim2.fromOffset(0, 98), BackgroundTransparency = 1, ZIndex = 13 }, cell)
		make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 4) }, pips)
		local dots = {}
		for _, variant in GameData.VARIANTS do
			local dot = make("Frame", { Size = UDim2.fromOffset(9, 9), BackgroundColor3 = PAPER_EDGE, BorderSizePixel = 0, ZIndex = 13 }, pips)
			corner(dot, 9)
			dots[variant.id] = dot
		end
		cell.MouseEnter:Connect(function()
			edge.Color = LEATHER
			describeCell(plant)
		end)
		cell.MouseLeave:Connect(function()
			edge.Color = if lastState and lastState.found[plant.id] then onPaper(tier.color) else PAPER_EDGE
		end)
		cell.MouseButton1Click:Connect(function()
			describeCell(plant)
		end)
		cells[plant.id] = { cell = cell, view = view, name = name, dots = dots, edge = edge, tier = tier }
	end
end
local function refreshIndex(state)
	local count = GameData.foundCount(state.found)
	local nextTitle = nil
	for _, t in GameData.TITLES do
		if t.at > count then
			nextTitle = t
			break
		end
	end
	bookSub.Text = count .. " of " .. #GameData.PLANTS .. " plants found.  Title: " .. GameData.titleFor(count) .. (if nextTitle then "  (" .. nextTitle.name .. " at " .. nextTitle.at .. ")" else "") .. "   Whole tiers: " .. state.tierSets .. " of " .. #GameData.TIERS .. ", camp income +" .. math.round(state.tierSets * GameData.TIER_SET_INCOME * 100) .. "%"
	for _, plant in GameData.PLANTS do
		local c = cells[plant.id]
		if c then
			local found = state.found[plant.id] == true
			c.view.ImageColor3 = if found then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
			c.view.ImageTransparency = if found then 0 else 0.6
			c.name.Text = if found then plant.name else "Not found"
			c.name.TextColor3 = if found then INK else INK_SOFT
			c.cell.BackgroundColor3 = if found then PAPER else PAPER_DARK
			c.edge.Color = if found then onPaper(c.tier.color) else PAPER_EDGE
			local mine = state.foundVariants[plant.id] or {}
			for _, variant in GameData.VARIANTS do
				c.dots[variant.id].BackgroundColor3 = if mine[variant.id] then onPaper(variant.color) else PAPER_EDGE
			end
		end
	end
end
local indexBuilt = false
local function setIndex(open: boolean)
	if open and not indexBuilt then
		indexBuilt = true
		buildIndex()
	end
	shade.Visible = open
	book.Visible = open
	if open then
		if lastState then
			refreshIndex(lastState)
			if not lastState.indexSeen then
				ActionRemote:FireServer("SeenIndex")
			end
		end
	end
end
indexButton.button.MouseButton1Click:Connect(function()
	setIndex(not book.Visible)
end)
closeButton.button.MouseButton1Click:Connect(function()
	setIndex(false)
end)
shade.MouseButton1Click:Connect(function()
	setIndex(false)
end)

----------------------------------------------------------------------------------------------------
-- daily rewards: seven days in a row, one card each
----------------------------------------------------------------------------------------------------
local dailyPanel = paper({ Name = "Daily", Size = UDim2.fromOffset(900, 330), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 11 }, root)
local dailyHead = make("Frame", { Size = UDim2.new(1, 0, 0, 74), BackgroundColor3 = LEATHER, BorderSizePixel = 0, ZIndex = 11 }, dailyPanel)
corner(dailyHead, 12)
make("Frame", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14), BackgroundColor3 = LEATHER, BorderSizePixel = 0, ZIndex = 11 }, dailyHead)
label({ Size = UDim2.fromOffset(400, 36), Position = UDim2.fromOffset(22, 8), Font = TITLE_FONT, TextSize = 30, TextColor3 = PAPER, Text = "Daily Rewards", ZIndex = 12 }, dailyHead)
local dailySub = label({ Size = UDim2.new(1, -140, 0, 22), Position = UDim2.fromOffset(23, 44), TextSize = 16, TextColor3 = rgb(240, 220, 180), Text = "", ZIndex = 12 }, dailyHead)
local dailyClose = chunky(dailyHead, UDim2.fromOffset(92, 44), UDim2.new(1, -108, 0, 14), STAMP, rgb(130, 36, 26))
label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 20, TextColor3 = Color3.new(1, 1, 1), Text = "Close", TextXAlignment = Enum.TextXAlignment.Center }, dailyClose.button)
local dailyRow = make("Frame", { Size = UDim2.new(1, -32, 0, 220), Position = UDim2.fromOffset(16, 92), BackgroundTransparency = 1, ZIndex = 11 }, dailyPanel)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, dailyRow)
local dailyCards = {}
for i = 1, #GameData.DAILY do
	local card = make("Frame", { Size = UDim2.fromOffset(117, 220), BackgroundColor3 = PAPER_DARK, BorderSizePixel = 0, LayoutOrder = i }, dailyRow)
	corner(card, 10)
	local edge = stroke(card, PAPER_EDGE, 2)
	label({ Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 8), Font = TITLE_FONT, TextSize = 20, Text = "Day " .. i, TextXAlignment = Enum.TextXAlignment.Center }, card)
	local icon = coin(card, 44, UDim2.new(0.5, 0, 0, 44), Vector2.new(0.5, 0))
	local leaf = make("Frame", { Size = UDim2.fromOffset(40, 46), Position = UDim2.new(0.5, 0, 0, 42), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = LEAF, BorderSizePixel = 0, Rotation = 18, Visible = false }, card)
	corner(leaf, 20)
	stroke(leaf, LEAF_LIP, 3)
	local reward = label({ Size = UDim2.new(1, -10, 0, 44), Position = UDim2.fromOffset(5, 98), FontFace = BODY_HEAVY, TextSize = 15, TextWrapped = true, Text = "", TextXAlignment = Enum.TextXAlignment.Center }, card)
	local status = label({ Size = UDim2.new(1, -10, 0, 40), Position = UDim2.fromOffset(5, 168), TextSize = 13, TextColor3 = INK_SOFT, TextWrapped = true, Text = "", TextXAlignment = Enum.TextXAlignment.Center }, card)
	local claim = chunky(card, UDim2.new(1, -16, 0, 46), UDim2.fromOffset(8, 164), LEAF, LEAF_LIP)
	label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 20, TextColor3 = Color3.new(1, 1, 1), Text = "Take", TextXAlignment = Enum.TextXAlignment.Center }, claim.button)
	claim.button.MouseButton1Click:Connect(function()
		ActionRemote:FireServer("ClaimDaily")
	end)
	dailyCards[i] = { card = card, edge = edge, icon = icon, leaf = leaf, reward = reward, status = status, claim = claim.holder }
end
local function refreshDaily(state)
	local daily = state.daily
	if not daily then
		return
	end
	dailyDot.Visible = daily.canClaim
	local hours, minutes = math.floor(daily.wait / 3600), math.floor(daily.wait % 3600 / 60)
	dailySub.Text = if daily.canClaim then "Day " .. daily.day .. " is ready. Come back every day: miss one and the run starts again at day 1."
		else "Day " .. daily.day .. " taken. Next reward in " .. hours .. " h " .. minutes .. " min."
	for i, c in dailyCards do
		local r = daily.rewards[i]
		local taken = i < daily.day or (i == daily.day and not daily.canClaim)
		local isToday = i == daily.day and daily.canClaim
		c.icon.Visible = r.coins ~= nil
		c.leaf.Visible = r.coins == nil
		c.reward.Text = if r.coins then commas(r.coins) .. " coins" else r.text
		c.claim.Visible = isToday
		c.status.Text = if taken then "Taken" else ""
		c.status.TextColor3 = if taken then STAMP else INK_SOFT
		c.card.BackgroundColor3 = if isToday then PAPER elseif taken then PAPER_DARK else PAPER
		c.card.BackgroundTransparency = if taken then 0.35 else 0
		c.edge.Color = if isToday then LEAF_LIP else PAPER_EDGE
		c.edge.Thickness = if isToday then 4 else 2
	end
end
local function setDaily(open: boolean)
	if open then
		setIndex(false)
	end
	shade.Visible = open
	dailyPanel.Visible = open
	if open and lastState then
		refreshDaily(lastState)
	end
end
dailyButton.button.MouseButton1Click:Connect(function()
	setDaily(not dailyPanel.Visible)
end)
dailyClose.button.MouseButton1Click:Connect(function()
	setDaily(false)
end)
shade.MouseButton1Click:Connect(function()
	dailyPanel.Visible = false
end)
indexButton.button.MouseButton1Click:Connect(function()
	dailyPanel.Visible = false -- one panel at a time
end)

----------------------------------------------------------------------------------------------------
-- the Pick / Plant prompt, drawn in the same style (the stock one shows the key in the system's keyboard language)
----------------------------------------------------------------------------------------------------
ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt, inputType: Enum.ProximityPromptInputType)
	if prompt.Style ~= Enum.ProximityPromptStyle.Custom then
		return
	end
	local isTouch = inputType == Enum.ProximityPromptInputType.Touch
	local board = make("BillboardGui", { Name = "Prompt", Adornee = prompt.Parent, Size = UDim2.fromOffset(190, 50), StudsOffsetWorldSpace = Vector3.new(0, if prompt.Parent and prompt.Parent.Name == "Head" then -1.6 else 3, 0), AlwaysOnTop = true, LightInfluence = 0, Active = true, ResetOnSpawn = false }, player.PlayerGui)
	local card = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = PAPER, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, board)
	corner(card, 10)
	stroke(card, LEATHER, 3)
	local key = make("Frame", { Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = LEATHER, BorderSizePixel = 0 }, card)
	corner(key, 7)
	label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = if isTouch then 13 else 20, TextColor3 = PAPER, Text = if isTouch then "TAP" else "E", TextXAlignment = Enum.TextXAlignment.Center }, key)
	local fill = make("Frame", { Size = UDim2.new(0, 0, 0, 4), Position = UDim2.new(0, 8, 1, -7), BackgroundColor3 = LEAF, BorderSizePixel = 0 }, card)
	corner(fill, 4)
	label({ Size = UDim2.new(1, -56, 0, 22), Position = UDim2.fromOffset(50, 5), Font = TITLE_FONT, TextSize = 18, Text = prompt.ActionText, TextTruncate = Enum.TextTruncate.AtEnd }, card)
	label({ Size = UDim2.new(1, -56, 0, 16), Position = UDim2.fromOffset(50, 26), TextSize = 13, TextColor3 = INK_SOFT, Text = prompt.ObjectText, TextTruncate = Enum.TextTruncate.AtEnd }, card)
	local connections = {}
	table.insert(connections, prompt.PromptButtonHoldBegan:Connect(function()
		fill.Size = UDim2.new(0, 0, 0, 4)
		tween(fill, math.max(prompt.HoldDuration, 0.05), { Size = UDim2.new(1, -16, 0, 4) }, Enum.EasingStyle.Linear)
	end))
	table.insert(connections, prompt.PromptButtonHoldEnded:Connect(function()
		tween(fill, 0.1, { Size = UDim2.new(0, 0, 0, 4) })
	end))
	table.insert(connections, card.MouseButton1Down:Connect(function()
		prompt:InputHoldBegin()
	end))
	table.insert(connections, card.MouseButton1Up:Connect(function()
		prompt:InputHoldEnd()
	end))
	prompt.PromptHidden:Wait()
	for _, c in connections do
		c:Disconnect()
	end
	board:Destroy()
end)

----------------------------------------------------------------------------------------------------
-- messages from the server
----------------------------------------------------------------------------------------------------
NotifyRemote.OnClientEvent:Connect(function(info)
	if info.kind == "toast" then
		toast(info.text, info.tone)
	elseif info.kind == "find" then
		showFind(info)
	elseif info.kind == "feed" then
		feedLine(info.who, info.plant, info.variant, info.oneIn)
	elseif info.kind == "hurt" then
		showHurt(info.dmg)
	elseif info.kind == "died" then
		toast((if info.by then (GameData.withArticle(info.by):gsub("^a", "A")) .. " got you." else "You were knocked out.") .. (if info.dropped then " The " .. info.dropped .. " you carried is lying where you fell." else " You keep your coins and your bag."), "bad", 6)
	elseif info.kind == "offline" then
		local hours, minutes = math.floor(info.seconds / 3600), math.floor(info.seconds % 3600 / 60)
		toast("While you were away (" .. (if hours > 0 then hours .. " h " else "") .. minutes .. " min) your camp earned " .. commas(info.coins) .. " coins." .. (if info.capped then " That is the 12 hour limit." else ""), "good", 7)
	elseif info.kind == "rebirth" then
		toast("Rebirth " .. info.rebirth .. ". Your camp now earns x" .. string.format("%.1f", 1 + GameData.REBIRTH_INCOME * info.rebirth) .. " for good.", "good", 6)
	end
end)

local function setButton(action: string, title: string, cost: number?, coins: number, doneText: string)
	local b = buttons[action]
	local canPay = cost ~= nil and coins >= cost
	b.title.Text = title
	b.sub.Text = if cost then commas(cost) else doneText
	b.dot.Visible = cost ~= nil
	b.sub.Position = UDim2.fromOffset(if cost then 36 else 14, 37)
	b.button.BackgroundColor3 = if canPay then LEAF else IDLE
	b.holder.BackgroundColor3 = if canPay then LEAF_LIP else IDLE_LIP
end

local shownCoins = 0
StateRemote.OnClientEvent:Connect(function(state)
	lastState = state
	if state.coins > shownCoins and shownCoins > 0 then
		-- a small bump when coins arrive
		coinLabel.TextSize = 41
		tween(coinLabel, 0.25, { TextSize = 36 })
	end
	shownCoins = state.coins
	coinLabel.Text = commas(state.coins)
	incomeLabel.Text = "+" .. commas(state.income) .. " every " .. GameData.TICK_SECONDS .. " s"
	setButton("BuyLuck", "Luck x" .. string.format("%.2f", state.luckMult), state.luckCost, state.coins, "At the maximum")
	setButton("ExpandBeds", "Beds " .. state.bedCount .. " of " .. GameData.BEDS_MAX, state.bedCost, state.coins, "All beds open")
	setButton("Rebirth", "Rebirth " .. state.rebirth, state.rebirthCost, state.coins, "Final rebirth")
	bagLabel.Text = "Bag <b>" .. state.bag .. "</b> of " .. state.bagMax .. "     Beds <b>" .. state.beds .. "</b> of " .. state.bedCount .. "     Pen <b>" .. state.pen .. "</b> of " .. state.penSlots
	homeReadyAt = os.clock() + state.homeWait
	saveLabel.Text = if state.saving then "" else "Test session: progress is not saved"
	updateGuide(state)
	if book.Visible then
		refreshIndex(state)
	end
	refreshDaily(state)
end)

-- the wait on Return to Camp, counted down here between server messages
task.spawn(function()
	while true do
		local wait = math.ceil(homeReadyAt - os.clock())
		homeLabel.Text = if wait > 0 then string.format("Camp in %d:%02d", math.floor(wait / 60), wait % 60) else "Return to Camp"
		homeButton.button.BackgroundColor3 = if wait > 0 then IDLE else LEATHER
		homeButton.holder.BackgroundColor3 = if wait > 0 then IDLE_LIP else LEATHER_DARK
		task.wait(0.5)
	end
end)
