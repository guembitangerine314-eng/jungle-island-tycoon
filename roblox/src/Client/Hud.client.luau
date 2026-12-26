-- The whole on-screen interface: coins, camp buttons, the guide, the find moment, the server feed and the Field Index.
-- Look: an expedition's field journal. Paper panels, ink text, leather edges, chunky press-down buttons. No emoji.
-- Nothing here decides anything: every number comes from the server's State and Notify messages.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local PlantModels = require(Shared:WaitForChild("PlantModels"))
local AnimalModels = require(Shared:WaitForChild("AnimalModels"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
pcall(function()
	-- our own health bar replaces the stock one
	game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	-- the Camps panel lists the players, and the event clock takes that corner
	game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
end)
pcall(function()
	-- a shorter chat window, so it ends above the buttons on the left: even see-through it swallows clicks
	local chat = game:GetService("TextChatService"):FindFirstChildOfClass("ChatWindowConfiguration")
	if chat then
		chat.HeightScale = 0.4
		chat.WidthScale = 0.8
	end
end)
local StateRemote, NotifyRemote, ActionRemote = Remotes:WaitForChild("State"), Remotes:WaitForChild("Notify"), Remotes:WaitForChild("Action")

local player = Players.LocalPlayer
local commas, short = GameData.commas, GameData.short

local Ui = require(Shared:WaitForChild("UiKit"))
local make = Ui.make
local corner = Ui.corner
local stroke = Ui.stroke
local tween = Ui.tween
local hex = Ui.hex
local onPaper = Ui.onPaper
local label = Ui.label
local paper = Ui.paper
local coin = Ui.coin
local chunky = Ui.chunky
local PAPER = Ui.PAPER
local PAPER_DARK = Ui.PAPER_DARK
local PAPER_EDGE = Ui.PAPER_EDGE
local INK = Ui.INK
local INK_SOFT = Ui.INK_SOFT
local LEATHER = Ui.LEATHER
local LEATHER_DARK = Ui.LEATHER_DARK
local LEAF = Ui.LEAF
local LEAF_LIP = Ui.LEAF_LIP
local IDLE = Ui.IDLE
local IDLE_LIP = Ui.IDLE_LIP
local BRASS = Ui.BRASS
local BRASS_DARK = Ui.BRASS_DARK
local STAMP = Ui.STAMP
local TITLE_FONT = Ui.TITLE_FONT
local BODY_HEAVY = Ui.BODY_HEAVY
local rgb = Ui.rgb

local function describe(plantId: string, variantIndex: number?)
	local plant = GameData.itemById[plantId] -- or a fish
	local tier = GameData.TIERS[plant.tier]
	local variant = variantIndex and GameData.VARIANTS[variantIndex]
	return plant, tier, variant
end

-- a small 3D picture of a plant, an animal or a fish. `still`: it will not turn, so an animal can fill the frame
local function portrait(parent: Instance, plantId: string, variant, size: UDim2, position: UDim2, still: boolean?)
	local view = make("ViewportFrame", { Size = size, Position = position, BackgroundTransparency = 1, Ambient = rgb(170, 170, 170), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -2, -1) }, parent)
	local model: Model
	local turn = 0
	if GameData.plantById[plantId] then
		model = PlantModels.build(plantId, variant, 1)
		model:PivotTo(CFrame.new())
	else
		-- an animal or a fish: seen from the front quarter
		local rig = AnimalModels.build(plantId)
		AnimalModels.pose(rig, CFrame.new())
		model = rig.model
		turn = -1.5
	end
	model.Parent = view
	if still and turn ~= 0 then
		Ui.fitModel(view, model, Vector3.new(math.cos(0.9 + turn), 0.42, math.sin(0.9 + turn)), 30, size.X.Offset / size.Y.Offset)
		return view, function() end
	end
	local cf, extent = model:GetBoundingBox()
	local reach = math.max(extent.X, extent.Y, extent.Z)
	local camera = make("Camera", { FieldOfView = 36 }, view)
	view.CurrentCamera = camera
	local centre = cf.Position
	local function aim(angle: number)
		local eye = centre + Vector3.new(math.cos(angle + turn), 0.42, math.sin(angle + turn)).Unit * reach * 1.75
		camera.CFrame = CFrame.lookAt(eye, centre)
	end
	aim(0.9)
	return view, aim
end

local _, root = Ui.screen("Hud", 5)

----------------------------------------------------------------------------------------------------
-- coins
----------------------------------------------------------------------------------------------------
local plate = paper({ Size = UDim2.fromOffset(300, 78), Position = UDim2.new(0.5, 0, 0, 14), AnchorPoint = Vector2.new(0.5, 0) }, root)
local plateCoin = coin(plate, 40, UDim2.fromOffset(18, 19))
local coinSize = 36
local coinLabel = label({ Size = UDim2.new(1, -78, 0, 40), Position = UDim2.fromOffset(68, 8), Font = TITLE_FONT, TextSize = 36, Text = "0" }, plate)
local incomeLabel = label({ Size = UDim2.new(1, -78, 0, 20), Position = UDim2.fromOffset(69, 48), TextSize = 16, TextColor3 = INK_SOFT, Text = "" }, plate)

----------------------------------------------------------------------------------------------------
-- camp buttons
----------------------------------------------------------------------------------------------------
local askRebirth -- defined with the panels
local buttons = {}
local stack = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(230, 422), Position = UDim2.new(0, 16, 0.5, -196) }, root)
local UPGRADES = { "BuyLuck", "BuySpeed", "Rebirth" }
for i, action in UPGRADES do
	local b = chunky(stack, UDim2.fromOffset(230, 70), UDim2.fromOffset(0, (i - 1) * 80), IDLE, IDLE_LIP)
	local title = label({ Size = UDim2.new(1, -24, 0, 26), Position = UDim2.fromOffset(14, 9), Font = TITLE_FONT, TextSize = 22, TextColor3 = Color3.new(1, 1, 1), Text = "" }, b.button)
	local dot = coin(b.button, 16, UDim2.fromOffset(14, 39))
	local sub = label({ Size = UDim2.new(1, -44, 0, 20), Position = UDim2.fromOffset(36, 37), FontFace = BODY_HEAVY, TextSize = 16, TextColor3 = rgb(255, 244, 214), Text = "" }, b.button)
	b.button.Name = action
	if action == "Rebirth" then
		b.button.MouseButton1Click:Connect(function()
			askRebirth()
		end)
	else
		-- one press buys once; held down it keeps buying
		local held = 0
		b.button.MouseButton1Down:Connect(function()
			held += 1
			local mine = held
			ActionRemote:FireServer(action)
			task.wait(0.45)
			while held == mine do
				ActionRemote:FireServer(action)
				task.wait(0.17)
			end
		end)
		local function release()
			held += 1
		end
		b.button.MouseButton1Up:Connect(release)
		b.button.MouseLeave:Connect(release)
	end
	buttons[action] = { holder = b.holder, button = b.button, title = title, sub = sub, dot = dot }
end
local indexButton = chunky(stack, UDim2.fromOffset(111, 52), UDim2.fromOffset(119, 248), LEATHER, LEATHER_DARK)
label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 20, TextColor3 = PAPER, Text = "Index", TextXAlignment = Enum.TextXAlignment.Center }, indexButton.button)
local dailyButton = chunky(stack, UDim2.fromOffset(111, 52), UDim2.fromOffset(0, 308), LEATHER, LEATHER_DARK)
label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 20, TextColor3 = PAPER, Text = "Rewards", TextXAlignment = Enum.TextXAlignment.Center }, dailyButton.button)
dailyButton.button.MouseButton1Click:Connect(function()
	Ui.panel:Fire("rewards")
end)
-- a red dot on the button while a reward is waiting
local dailyDot = make("Frame", { Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, -4, 0, -6), AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = STAMP, BorderSizePixel = 0, Visible = false, ZIndex = 3 }, dailyButton.holder)
corner(dailyDot, 18)
stroke(dailyDot, PAPER, 2)

local suppliesButton = chunky(stack, UDim2.fromOffset(111, 52), UDim2.fromOffset(0, 248), BRASS, BRASS_DARK)
label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 20, TextColor3 = INK, Text = "Supplies", TextXAlignment = Enum.TextXAlignment.Center }, suppliesButton.button)
suppliesButton.button.MouseButton1Click:Connect(function()
	Ui.panel:Fire("supplies")
end)
local campsButton = chunky(stack, UDim2.fromOffset(111, 52), UDim2.fromOffset(119, 308), LEATHER, LEATHER_DARK)
label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 20, TextColor3 = PAPER, Text = "Camps", TextXAlignment = Enum.TextXAlignment.Center }, campsButton.button)
campsButton.button.MouseButton1Click:Connect(function()
	Ui.panel:Fire("camps")
end)
local storeButton = chunky(stack, UDim2.fromOffset(111, 52), UDim2.fromOffset(0, 368), Ui.SKY, Ui.SKY_LIP)
label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 20, TextColor3 = Color3.new(1, 1, 1), Text = "Store", TextXAlignment = Enum.TextXAlignment.Center }, storeButton.button)
storeButton.button.MouseButton1Click:Connect(function()
	Ui.panel:Fire("store")
end)
local homeButton = chunky(stack, UDim2.fromOffset(111, 52), UDim2.fromOffset(119, 368), LEATHER, LEATHER_DARK)
local homeLabel = label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 20, TextColor3 = PAPER, Text = "To Camp", TextXAlignment = Enum.TextXAlignment.Center }, homeButton.button)
homeButton.button.MouseButton1Click:Connect(function()
	ActionRemote:FireServer("GoHome")
end)
for name, b in { Index = indexButton, Rewards = dailyButton, Supplies = suppliesButton, Camps = campsButton, Store = storeButton, ToCamp = homeButton } do
	b.button.Name = name
end
local homeReadyAt = 0
local giftDue = nil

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
local saveLabel = label({ Size = UDim2.fromOffset(360, 20), Position = UDim2.new(0, 14, 1, -10), AnchorPoint = Vector2.new(0, 1), TextSize = 14, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.4, Text = "" }, root)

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
	local words = label({ AutomaticSize = Enum.AutomaticSize.XY, TextSize = 17, Text = text, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center }, card)
	make("UISizeConstraint", { MaxSize = Vector2.new(520, 200) }, words)
	task.delay(seconds or 3.2, function()
		card:Destroy()
	end)
end

local feed = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(380, 160), Position = UDim2.new(1, -16, 0, 134), AnchorPoint = Vector2.new(1, 0) }, root)
local feedLayout = make("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, feed)
local feedOrder = 0
local function feedText(text: string)
	feedOrder += 1
	local card = make("Frame", { BackgroundColor3 = PAPER, BackgroundTransparency = 0.08, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.XY, LayoutOrder = feedOrder }, feed)
	corner(card, 8)
	stroke(card, PAPER_EDGE, 2)
	make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5) }, card)
	label({ AutomaticSize = Enum.AutomaticSize.XY, TextSize = 15, Text = text }, card)
	task.delay(9, function()
		card:Destroy()
	end)
end
local function feedLine(who: string, plantId: string, variantIndex: number?, oneIn: number)
	local plant, tier, variant = describe(plantId, variantIndex)
	local name = (if variant then variant.name .. " " else "") .. plant.name
	feedText(who .. ' found <font color="' .. hex(onPaper(tier.color)) .. '">' .. name .. "</font>  1 in " .. commas(oneIn))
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
	local level = if info.big then 2 elseif info.oneIn >= 100000 then 3 elseif info.oneIn >= 1000 then 2 elseif info.oneIn >= 25 then 1 else 0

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
	local width, height = if big then 520 else 400, if big then 300 else 118
	local card = paper({ Size = UDim2.fromOffset(width, height), Position = if big then UDim2.fromScale(0.5, 0.44) else UDim2.new(0.5, 0, 0, feed.Position.Y.Offset + 100), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 23 }, root)
	local cardScale = make("UIScale", { Scale = 0.6 }, card)
	tween(cardScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	local view, aim
	if big then
		view, aim = portrait(card, info.plant, variant, UDim2.fromOffset(170, 170), UDim2.new(0.5, -85, 0, 6))
		view.ZIndex = 24
		label({ Size = UDim2.new(1, 0, 0, 38), Position = UDim2.fromOffset(0, 176), Font = TITLE_FONT, TextSize = 34, TextColor3 = onPaper(shine), Text = name, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 24 }, card)
		label({ Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 214), TextSize = 18, TextColor3 = onPaper(tier.color), Text = tier.name, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 24 }, card)
	else
		view, aim = portrait(card, info.plant, variant, UDim2.fromOffset(100, 100), UDim2.fromOffset(9, 9))
		view.ZIndex = 24
		label({ Size = UDim2.new(1, -140, 0, 34), Position = UDim2.fromOffset(120, 10), Font = TITLE_FONT, TextSize = 25, TextColor3 = onPaper(shine), Text = name, TextScaled = false, ZIndex = 24 }, card)
		label({ Size = UDim2.new(1, -140, 0, 22), Position = UDim2.fromOffset(121, 43), TextSize = 16, TextColor3 = onPaper(tier.color), Text = tier.name, ZIndex = 24 }, card)
	end
	local odds = label({
		Size = if big then UDim2.new(1, 0, 0, 34) else UDim2.new(1, -140, 0, 30),
		Position = if big then UDim2.fromOffset(0, 246) else UDim2.fromOffset(120, 74),
		Font = TITLE_FONT,
		TextSize = if big then 30 else 24,
		Text = "1 in 1",
		TextXAlignment = if big then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left,
		ZIndex = 24,
	}, card)
	if isNew then
		local stamp = label({ Size = UDim2.fromOffset(74, 30), Position = if big then UDim2.new(1, -18, 0, 16) else UDim2.new(1, -14, 0, 74), AnchorPoint = Vector2.new(1, 0), Rotation = 8, Font = TITLE_FONT, TextSize = 19, TextColor3 = STAMP, Text = "NEW", TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 25 }, card)
		stroke(stamp, STAMP, 3).ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		corner(stamp, 6)
	end

	-- the odds count up, the picture turns, the rays wheel round
	local hold = if level == 3 then 6 elseif level == 2 then 4.2 else 2.2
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
-- at home: plant the best of the bag in one press, sell what is left over
----------------------------------------------------------------------------------------------------
local campBar = make("Frame", { Name = "CampBar", BackgroundTransparency = 1, Size = UDim2.fromOffset(424, 60), Position = UDim2.new(0.5, 0, 1, -158), AnchorPoint = Vector2.new(0.5, 1), Visible = false }, root)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, campBar)
local campButtons = {}
for i, def in { { action = "PlantBest", key = "F", face = LEAF, lip = LEAF_LIP, ink = Color3.new(1, 1, 1) }, { action = "SellRest", key = "R", face = BRASS, lip = BRASS_DARK, ink = INK } } do
	local b = chunky(campBar, UDim2.fromOffset(206, 60), UDim2.new(), def.face, def.lip)
	b.holder.LayoutOrder = i
	b.button.Name = def.action
	local cap = Ui.keyCap(b.button, def.key, 26, UDim2.new(1, -34, 0, 8))
	campButtons[def.action] = {
		holder = b.holder, cap = cap,
		title = label({ Size = UDim2.new(1, -46, 0, 26), Position = UDim2.fromOffset(14, 5), Font = TITLE_FONT, TextSize = 21, TextColor3 = def.ink, Text = "" }, b.button),
		sub = label({ Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(14, 30), FontFace = BODY_HEAVY, TextSize = 15, TextColor3 = def.ink, Text = "" }, b.button),
	}
	b.button.MouseButton1Click:Connect(function()
		ActionRemote:FireServer(def.action)
	end)
end
UserInputService.InputBegan:Connect(function(input, taken)
	if taken or not campBar.Visible then
		return
	end
	if input.KeyCode == Enum.KeyCode.F and campButtons.PlantBest.holder.Visible then
		ActionRemote:FireServer("PlantBest")
	elseif input.KeyCode == Enum.KeyCode.R and campButtons.SellRest.holder.Visible then
		ActionRemote:FireServer("SellRest")
	end
end)
local lastState = nil
local function myDeck(): BasePart?
	local world = workspace:FindFirstChild("World")
	for _, plot in world and world:FindFirstChild("Plots") and world.Plots:GetChildren() or {} do
		if plot:GetAttribute("OwnerId") == player.UserId then
			return plot:FindFirstChild("Deck") :: BasePart
		end
	end
	return nil
end
local function refreshCampBar()
	local deck = myDeck()
	local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local s = lastState
	local home = s ~= nil and deck ~= nil and body ~= nil and ((body.Position - deck.Position) * Vector3.new(1, 0, 1)).Magnitude < 46
	local plant, sell = home and s.plantCount > 0, home and s.sellCount > 0
	campButtons.PlantBest.holder.Visible = plant
	campButtons.SellRest.holder.Visible = sell
	campBar.Visible = plant or sell
	if plant then
		campButtons.PlantBest.title.Text = "Plant best"
		campButtons.PlantBest.sub.Text = "+" .. short(s.plantGain) .. " every " .. GameData.TICK_SECONDS .. " s"
	end
	if sell then
		campButtons.SellRest.title.Text = "Sell " .. (if s.sellCount == 1 then "1 extra" else s.sellCount .. " extra")
		campButtons.SellRest.sub.Text = short(s.sellCoins) .. " coins"
	end
	local keys = not Ui.isTouch()
	campButtons.PlantBest.cap.Visible = keys
	campButtons.SellRest.cap.Visible = keys
end
task.spawn(function()
	while true do
		refreshCampBar()
		task.wait(0.25)
	end
end)

----------------------------------------------------------------------------------------------------
-- a new player starts with an almost empty screen: each button appears when the guide gets to it
----------------------------------------------------------------------------------------------------
local REVEAL = {
	{ button = buttons.BuyLuck, step = "luck" },
	{ button = buttons.BuySpeed, step = "speed" },
	{ button = buttons.Rebirth, step = "rebirth", early = function(s) return s.rebirth > 0 or (s.rebirthCost ~= nil and s.coins >= s.rebirthCost * 0.3) end },
	{ button = indexButton, step = "luck" },
	{ button = dailyButton, step = "beds" },
	{ button = campsButton, step = "speed" },
	{ button = homeButton, step = "home" },
	{ button = storeButton, step = "deep" },
	{ button = suppliesButton, step = "crate" },
}
local stepAt = {}
for i, step in GameData.GUIDE do
	stepAt[step.id] = i
end
for _, r in REVEAL do
	r.button.holder.Visible = false
end
local revealed = false -- after the first look everything that appears pops in
local arrangeButtons = nil -- set with the layout, below
local function reveal(s)
	for _, r in REVEAL do
		-- whoever goes their own way still gets every button after five minutes
		local due = s.guide >= stepAt[r.step] or s.playSeconds >= 300 or (r.early ~= nil and r.early(s))
		if due and not r.button.holder.Visible then
			if revealed then
				Ui.popIn(r.button.holder)
				Ui.sound:Fire("pop")
			else
				r.button.holder.Visible = true
			end
			arrangeButtons(revealed)
		end
	end
	-- health and bag mean nothing before the first plant is in the ground
	bagPlate.Visible = s.guide >= 3 or s.playSeconds >= 300 or s.rebirth > 0
	newcomer = s.guide <= GameData.GUIDE_FIRST and s.rebirth == 0
	revealed = true
end
-- the button the guide is talking about glows
local HINTS = { luck = buttons.BuyLuck, speed = buttons.BuySpeed, rebirth = buttons.Rebirth, crate = suppliesButton, home = homeButton }
-- and an arrow beside it that will not keep still, for the first steps
local arrow = make("Frame", { Name = "Arrow", Size = UDim2.fromOffset(34, 34), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 30, Visible = false }, root)
for _, back in { true, false } do
	for _, side in { -1, 1 } do
		-- two bars meeting in a point on the left
		local b = make("Frame", { Size = UDim2.fromOffset(if back then 36 else 28, if back then 18 else 10), Position = UDim2.fromOffset(15, 17 + side * 8), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = side * 42, BackgroundColor3 = if back then LEATHER_DARK else BRASS, BorderSizePixel = 0, ZIndex = if back then 30 else 31 }, arrow)
		corner(b, 9)
	end
end
local hinted = nil
local glow = stroke(buttons.BuyLuck.holder, BRASS, 0)
glow.Parent = nil
Ui.hint.Event:Connect(function(id: string)
	hinted = HINTS[id]
	glow.Parent = if hinted then hinted.holder else nil
end)
local pointAt = nil -- "Plant best" gets the arrow too while the player is new; set below
local newcomer = false
local arrowScale = nil
Ui.onLayout(function(m)
	arrowScale = m.scale
end)
task.spawn(function()
	while true do
		local t = os.clock()
		glow.Thickness = 2.5 + 2 * math.sin(t * 5)
		local own = pointAt and pointAt()
		local at: GuiObject? = own or (hinted and hinted.holder)
		arrow.Visible = newcomer and at ~= nil and at.Visible and next(Ui.open) == nil
		if arrow.Visible and at then
			local p, s = (at.AbsolutePosition - root.AbsolutePosition) / arrowScale, at.AbsoluteSize / arrowScale
			local hop = 7 + 7 * math.sin(t * 7)
			if own then
				arrow.Rotation, arrow.Position = -90, UDim2.fromOffset(p.X + s.X / 2, p.Y - 24 - hop)
			elseif p.X + s.X / 2 < root.AbsoluteSize.X / arrowScale / 2 then
				arrow.Rotation, arrow.Position = 0, UDim2.fromOffset(p.X + s.X + 26 + hop, p.Y + s.Y / 2)
			else
				arrow.Rotation, arrow.Position = 180, UDim2.fromOffset(p.X - 26 - hop, p.Y + s.Y / 2)
			end
		end
		task.wait(1 / 30)
	end
end)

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
local detail = label({ Size = UDim2.new(1, -40, 0, 48), Position = UDim2.new(0, 20, 1, -58), TextSize = 16, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Text = "Point at a picture to read about it.", ZIndex = 12 }, book)

local bookBody = Ui.scroller(book, 80, 494, 11)
Ui.fitPanel(book, 880, 640, bookBody, 80, 62)

-- three pages. `have`: which map in the server's state says what has been found
local PAGES = {
	{ name = "Plants", list = GameData.PLANTS, have = "found" },
	{ name = "Animals", list = GameData.ANIMALS, have = "foundAnimals" },
	{ name = "Fish", list = GameData.FISH, have = "foundFish" },
}
local pageAt = 1
for i, page in PAGES do
	page.grid = make("Frame", { Size = UDim2.new(1, -32, 0, 484), Position = UDim2.fromOffset(16, 6), BackgroundTransparency = 1, ZIndex = 11, Visible = false }, bookBody)
	make("UIGridLayout", { CellSize = UDim2.fromOffset(134, 116), CellPadding = UDim2.fromOffset(7, 6), SortOrder = Enum.SortOrder.LayoutOrder, FillDirectionMaxCells = 6 }, page.grid)
	page.tab = chunky(bookHead, UDim2.fromOffset(104, 34), UDim2.fromOffset(206 + (i - 1) * 112, 8), IDLE, IDLE_LIP)
	label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 18, TextColor3 = Color3.new(1, 1, 1), Text = page.name, TextXAlignment = Enum.TextXAlignment.Center }, page.tab.button)
	for _, d in { page.tab.holder, page.tab.button } do
		d.ZIndex = 12
	end
	for _, d in page.tab.button:GetChildren() do
		if d:IsA("GuiObject") then
			d.ZIndex = 13
		end
	end
	page.cells = nil -- drawn the first time the page is opened
end

local function describeCell(page, thing)
	local tier = GameData.TIERS[thing.tier]
	local found = lastState and lastState[page.have][thing.id]
	local tierText = '<font color="' .. hex(onPaper(tier.color)) .. '">' .. tier.name .. "</font>"
	if page.name == "Plants" then
		local odds = "1 in " .. commas(GameData.oneIn(thing.id, nil))
		if not found then
			detail.Text = "Not found yet.  " .. tierText .. " plant, " .. odds .. " when a plant grows, at Luck x1."
			return
		end
		local names = {}
		local mine = lastState.foundVariants[thing.id] or {}
		for _, variant in GameData.VARIANTS do
			if mine[variant.id] then
				table.insert(names, variant.name .. " x" .. variant.mult)
			end
		end
		detail.Text = "<b>" .. thing.name .. "</b>  " .. tierText .. "  " .. odds .. "  earns " .. commas(thing.value) .. " coins every " .. GameData.TICK_SECONDS .. " s when planted.\nVariants found: " .. (if #names > 0 then table.concat(names, ", ") else "none yet") .. "."
	elseif page.name == "Animals" then
		local share = "Lives in: " .. GameData.homesOf(thing.tier)
		if not found then
			detail.Text = "Not beaten yet.  " .. tierText .. " animal. " .. share .. "."
			return
		end
		local mood = if thing.mood == "flee" then "Runs from you." elseif thing.mood == "calm" then "Leaves you alone until you hit it." else "Attacks on sight."
		detail.Text = "<b>" .. thing.name .. "</b>  " .. tierText .. "  " .. commas(thing.hp) .. " health" .. (if thing.dmg > 0 then ", hits for " .. thing.dmg else "") .. ".  Earns " .. commas(thing.value) .. " coins every " .. GameData.TICK_SECONDS .. " s in your pen.\n" .. mood .. " " .. share .. "."
	else
		local odds = "1 in " .. commas(GameData.oneIn(thing.id, nil))
		detail.Text = if found then "<b>" .. thing.name .. "</b>  " .. tierText .. "  " .. odds .. "  earns " .. commas(thing.value) .. " coins every " .. GameData.TICK_SECONDS .. " s in a tank on one of your beds." else "Not caught yet.  " .. tierText .. " fish, " .. odds .. " of the fish in the water."
	end
end
local function buildPage(page)
	page.cells = {}
	for i, thing in page.list do
		local tier = GameData.TIERS[thing.tier]
		local cell = make("TextButton", { BackgroundColor3 = PAPER_DARK, BorderSizePixel = 0, Text = "", AutoButtonColor = false, LayoutOrder = i, ZIndex = 12 }, page.grid)
		corner(cell, 8)
		local edge = stroke(cell, PAPER_EDGE, 2)
		local plants = page.name == "Plants"
		local view = portrait(cell, thing.id, nil, if plants then UDim2.fromOffset(74, 74) else UDim2.fromOffset(112, 82), if plants then UDim2.new(0.5, -37, 0, 2) else UDim2.new(0.5, -56, 0, 2), true)
		view.ZIndex = 13
		local name = label({ Size = UDim2.new(1, -6, 0, 18), Position = UDim2.fromOffset(3, if plants then 76 else 88), TextSize = 13, Text = "", TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 13 }, cell)
		local dots = {}
		if plants then
			local pips = make("Frame", { Size = UDim2.new(1, 0, 0, 10), Position = UDim2.fromOffset(0, 98), BackgroundTransparency = 1, ZIndex = 13 }, cell)
			make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 4) }, pips)
			for _, variant in GameData.VARIANTS do
				local dot = make("Frame", { Size = UDim2.fromOffset(9, 9), BackgroundColor3 = PAPER_EDGE, BorderSizePixel = 0, ZIndex = 13 }, pips)
				corner(dot, 9)
				dots[variant.id] = dot
			end
		end
		cell.MouseEnter:Connect(function()
			edge.Color = LEATHER
			describeCell(page, thing)
		end)
		cell.MouseLeave:Connect(function()
			edge.Color = if lastState and lastState[page.have][thing.id] then onPaper(tier.color) else PAPER_EDGE
		end)
		cell.MouseButton1Click:Connect(function()
			describeCell(page, thing)
		end)
		page.cells[thing.id] = { cell = cell, view = view, name = name, dots = dots, edge = edge, tier = tier }
	end
end
local function refreshIndex(state)
	local page = PAGES[pageAt]
	for i, other in PAGES do
		other.grid.Visible = i == pageAt
		other.tab.button.BackgroundColor3 = if i == pageAt then LEAF else IDLE
		other.tab.holder.BackgroundColor3 = if i == pageAt then LEAF_LIP else IDLE_LIP
	end
	if page.name == "Plants" then
		local count = GameData.foundCount(state.found)
		local nextTitle = nil
		for _, t in GameData.TITLES do
			if t.at > count then
				nextTitle = t
				break
			end
		end
		bookSub.Text = count .. " of " .. #GameData.PLANTS .. " plants found.  Title: " .. GameData.titleFor(count) .. (if nextTitle then "  (" .. nextTitle.name .. " at " .. nextTitle.at .. ")" else "") .. "   Whole tiers: " .. state.tierSets .. " of " .. #GameData.TIERS .. ", camp income +" .. math.round(state.tierSets * GameData.TIER_SET_INCOME * 100) .. "%"
	elseif page.name == "Animals" then
		bookSub.Text = GameData.countOf(state.foundAnimals) .. " of " .. #GameData.ANIMALS .. " animals beaten.  " .. commas(state.kills) .. " in all."
	else
		bookSub.Text = GameData.countOf(state.foundFish) .. " of " .. #GameData.FISH .. " fish caught."
	end
	if not page.cells then
		buildPage(page)
	end
	for _, thing in page.list do
		local c = page.cells[thing.id]
		local found = state[page.have][thing.id] == true
		c.view.ImageColor3 = if found then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
		c.view.ImageTransparency = if found then 0 else 0.6
		c.name.Text = if found then thing.name else "Not found"
		c.name.TextColor3 = if found then INK else INK_SOFT
		c.cell.BackgroundColor3 = if found then PAPER else PAPER_DARK
		c.edge.Color = if found then onPaper(c.tier.color) else PAPER_EDGE
		local mine = state.foundVariants[thing.id] or {}
		for id, dot in c.dots do
			dot.BackgroundColor3 = if mine[id] then onPaper(GameData.VARIANTS[GameData.variantIndex[id]].color) else PAPER_EDGE
		end
	end
end
for i, page in PAGES do
	page.tab.button.MouseButton1Click:Connect(function()
		pageAt = i
		detail.Text = "Point at a picture to read about it."
		if lastState then
			refreshIndex(lastState)
		end
	end)
end
local function setIndex(open: boolean)
	if open then
		Ui.panel:Fire("index")
	end
	shade.Visible = open
	book.Visible = open
	Ui.covering("index", open)
	if open and lastState then
		refreshIndex(lastState)
		detail.Text = if Ui.isTouch() then "Tap a picture to read about it." else "Point at a picture to read about it."
		if not lastState.indexSeen then
			ActionRemote:FireServer("SeenIndex")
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

Ui.panel.Event:Connect(function(name: string)
	if name ~= "index" then
		setIndex(false)
	end
end)

----------------------------------------------------------------------------------------------------
-- Rebirth: what goes, what stays, and one more press
----------------------------------------------------------------------------------------------------
local askShade = make("TextButton", { Name = "AskShade", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 14 }, root)
local ask = paper({ Name = "AskRebirth", Size = UDim2.fromOffset(440, 296), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 15 }, root)
local askTitle = label({ Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromOffset(0, 14), Font = TITLE_FONT, TextSize = 32, Text = "Rebirth", TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 16 }, ask)
local askGain = label({ Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(0, 56), Font = TITLE_FONT, TextSize = 25, TextColor3 = LEAF_LIP, Text = "", TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 16 }, ask)
local askLines = label({ Size = UDim2.new(1, -56, 0, 130), Position = UDim2.fromOffset(28, 100), TextSize = 17, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LineHeight = 1.15, Text = "", ZIndex = 16 }, ask)
local askYes = chunky(ask, UDim2.fromOffset(230, 60), UDim2.fromOffset(24, 214), LEAF, LEAF_LIP)
askYes.button.Name = "Yes"
local askYesText = label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 21, TextColor3 = Color3.new(1, 1, 1), Text = "Rebirth", TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 17 }, askYes.button)
local askNo = chunky(ask, UDim2.fromOffset(150, 60), UDim2.fromOffset(266, 214), LEATHER, LEATHER_DARK)
askNo.button.Name = "No"
label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 21, TextColor3 = PAPER, Text = "Not yet", TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 17 }, askNo.button)
for _, b in { askYes, askNo } do
	b.holder.ZIndex, b.button.ZIndex = 16, 16
end
Ui.fitPanel(ask, 440, 296)
local function setAsk(open: boolean)
	ask.Visible = open
	askShade.Visible = open
	Ui.covering("ask", open)
end
local function fillAsk()
	local s = lastState
	if not s or not s.rebirthCost then
		setAsk(false)
		return
	end
	local canPay = s.coins >= s.rebirthCost
	askTitle.Text = "Rebirth " .. s.rebirth + 1
	askGain.Text = "Camp income x" .. string.format("%.1f", GameData.rebirthMult(s.rebirth)) .. " to x" .. string.format("%.1f", GameData.rebirthMult(s.rebirth + 1))
	askLines.Text = "<b>You give</b> " .. commas(s.rebirthCost) .. " coins. Luck starts over, " .. math.round(GameData.REBIRTH_LUCK * 100) .. "% higher.\n<b>You keep</b> all plants, beds, animals, weapons, Speed and your Index."
	askYesText.Text = if canPay then "Rebirth" else short(s.rebirthCost - s.coins) .. " to go"
	askYes.button.BackgroundColor3 = if canPay then LEAF else IDLE
	askYes.holder.BackgroundColor3 = if canPay then LEAF_LIP else IDLE_LIP
end
function askRebirth()
	if ask.Visible or not lastState or not lastState.rebirthCost then
		setAsk(false)
		return
	end
	Ui.panel:Fire("ask")
	fillAsk()
	setAsk(true)
end
askYes.button.MouseButton1Click:Connect(function()
	if lastState and lastState.rebirthCost and lastState.coins >= lastState.rebirthCost then
		ActionRemote:FireServer("Rebirth")
		setAsk(false)
	end
end)
askNo.button.MouseButton1Click:Connect(function()
	setAsk(false)
end)
askShade.MouseButton1Click:Connect(function()
	setAsk(false)
end)
Ui.panel.Event:Connect(function(name: string)
	if name ~= "ask" then
		setAsk(false)
	end
end)

----------------------------------------------------------------------------------------------------
-- the Pick / Plant prompt, drawn in the same style (the stock one shows the key in the system's keyboard language)
----------------------------------------------------------------------------------------------------
ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt, inputType: Enum.ProximityPromptInputType)
	if prompt.Style ~= Enum.ProximityPromptStyle.Custom then
		return
	end
	local plot = prompt:FindFirstAncestorWhichIsA("Model")
	while plot and plot:GetAttribute("OwnerId") == nil and plot.Parent and plot.Parent:IsA("Model") do
		plot = plot.Parent
	end
	local theirs = plot and plot:GetAttribute("OwnerId")
	if theirs and theirs ~= player.UserId and prompt.Name ~= "Like" then
		return
	end
	if theirs == player.UserId and prompt.Name == "Like" then
		return
	end
	local isTouch = inputType == Enum.ProximityPromptInputType.Touch
	local board = make("BillboardGui", { Name = "Prompt", Adornee = prompt.Parent, Size = UDim2.fromOffset(190, 50), StudsOffsetWorldSpace = Vector3.new(0, if prompt.Parent and prompt.Parent.Name == "Head" then -1.6 else 3, 0), AlwaysOnTop = true, LightInfluence = 0, Active = true, ResetOnSpawn = false }, player.PlayerGui)
	local card = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = PAPER, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, board)
	corner(card, 10)
	stroke(card, LEATHER, 3)
	local key = make("Frame", { Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = LEATHER, BorderSizePixel = 0 }, card)
	corner(key, 7)
	label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = if isTouch then 13 else 20, TextColor3 = PAPER, Text = if isTouch then "TAP" elseif inputType == Enum.ProximityPromptInputType.Gamepad then "X" else "E", TextXAlignment = Enum.TextXAlignment.Center }, key)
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
	elseif info.kind == "crateFeed" then
		local w = GameData.WEAPONS[info.weapon][info.tier]
		feedText(info.who .. ' pulled <font color="' .. hex(onPaper(GameData.WEAPON_TIERS[info.tier].color)) .. '">' .. w.name .. "</font> from a crate")
	elseif info.kind == "grown" then
		local plant = GameData.plantById[info.plant]
		local tier = GameData.TIERS[plant.tier]
		local where = GameData.ZONES[info.zone].name
		if plant.tier >= 7 then
			Ui.shout:Fire(GameData.withArticle(tier.name):gsub("^a", "A") .. " plant has grown", "It stands in the " .. where .. ", marked on everyone's map. First come, first served.", tier.color, 8)
		else
			feedText((GameData.withArticle(tier.name):gsub("^a", "A")) .. ' plant has grown: <font color="' .. hex(onPaper(tier.color)) .. '">' .. plant.name .. "</font>, " .. where .. ". See your map.")
		end
	elseif info.kind == "boss" then
		local where = GameData.ZONES[GameData.BOSS.zone].name
		if info.what == "back" then
			feedText(GameData.BOSS.name .. " is back in the " .. where .. ". See your map.")
		elseif info.what == "fight" then
			feedText((info.who or "Someone") .. " is fighting the T-Rex in the " .. where .. ". Everyone who helps gets coins.")
		else
			local others = info.others or 0
			feedText((info.who or "Someone") .. (if others > 0 then " and " .. others .. (if others == 1 then " other" else " others") else "") .. " beat " .. GameData.BOSS.name:gsub("^The", "the") .. ".")
		end
	elseif info.kind == "feedText" then
		feedText(info.text)
	elseif info.kind == "planted" then
		toast((if info.count == 1 then "Planted. " else "Planted " .. info.count .. ". ") .. "+" .. short(info.gain) .. " every " .. GameData.TICK_SECONDS .. " s.", "good", 2.4)
	elseif info.kind == "sold" then
		toast("Sold " .. info.count .. " for " .. short(info.coins) .. " coins.", "good", 2.4)
	elseif info.kind == "partyRush" then
		toast(info.who .. " started a Party Rush: every camp here earns x" .. GameData.RUSH_MULT .. " for " .. info.minutes .. " minutes.", "good", 6)
	elseif info.kind == "serverLuck" then
		toast(info.who .. " gave everyone here Luck x" .. GameData.SERVER_LUCK_MULT .. " for " .. info.minutes .. " minutes.", "good", 6)
	elseif info.kind == "hurt" then
		showHurt(info.dmg)
	elseif info.kind == "died" then
		toast((if info.by == "lava" then "The lava got you." elseif info.by then (GameData.withArticle(info.by):gsub("^a", "A")) .. " got you." else "You were knocked out.") .. (if info.dropped then " The " .. info.dropped .. " you carried is lying where you fell." else "") .. (if info.bag > 0 then " Your bag is lying there too. Fetch it within " .. info.seconds // 60 .. " minutes." else " You keep your coins and your bag."), "bad", 7)
	elseif info.kind == "rebirth" then
		toast("Rebirth " .. info.rebirth .. ". Your camp now earns x" .. string.format("%.1f", GameData.rebirthMult(info.rebirth)) .. " for good.", "good", 6)
	end
end)

----------------------------------------------------------------------------------------------------
-- where everything sits. Phones: small buttons top left, upgrades top right, thumbs free at the bottom corners.
----------------------------------------------------------------------------------------------------
task.spawn(function()
	-- on phones the chat starts folded away: its icon in the top bar opens it
	Ui.onLayout(function(m)
		if m.compact then
			task.spawn(function()
				for _ = 1, 10 do
					if pcall(function()
						game:GetService("StarterGui"):SetCore("ChatActive", false)
					end) then
						break
					end
					task.wait(1)
				end
			end)
		end
	end)
end)
local showButtons = nil -- set below
local small = { indexButton, dailyButton, campsButton, storeButton, homeButton, suppliesButton } -- in the order the guide brings them in
local compact = false
function arrangeButtons(slide: boolean)
	local function put(holder: GuiObject, at: UDim2)
		if slide and holder.Visible then
			tween(holder, 0.25, { Position = at })
		else
			holder.Position = at
		end
	end
	local rows = 0
	for i, action in UPGRADES do
		local holder = buttons[action].holder
		if compact then
			put(holder, UDim2.new(1, -158, 0, (i - 1) * 58))
		else
			put(holder, UDim2.fromOffset(0, rows * 80))
		end
		rows += if holder.Visible then 1 else 0
	end
	local n = 0
	for _, b in small do
		local column, row = n % 2, n // 2
		put(b.holder, if compact then UDim2.fromOffset(column * 100, row * 58) else UDim2.fromOffset(column * 119, rows * 80 + 8 + row * 60))
		n += if b.holder.Visible then 1 else 0
	end
end
Ui.onLayout(function(m)
	local c = m.compact
	stack.Position = if c then UDim2.fromOffset(12, 74) else UDim2.new(0, 16, 0.5, -184)
	stack.Size = if c then UDim2.new(1, -24, 0, 190) else UDim2.fromOffset(230, 422)
	compact = c
	for _, action in UPGRADES do
		local b = buttons[action]
		b.holder.Size = if c then UDim2.fromOffset(158, 52) else UDim2.fromOffset(230, 70)
		b.title.TextSize = if c then 17 else 22
		b.title.Position = UDim2.fromOffset(if c then 11 else 14, if c then 3 else 9)
		b.sub.TextSize = if c then 14 else 16
		b.dot.Position = UDim2.fromOffset(if c then 11 else 14, if c then 26 else 39)
		b.dot.Size = UDim2.fromOffset(if c then 14 else 16, if c then 14 else 16)
	end
	for _, b in small do
		b.holder.Size = if c then UDim2.fromOffset(94, 52) else UDim2.fromOffset(111, 52)
	end
	arrangeButtons(false)
	homeLabel.TextSize = if c then 16 else 19

	plate.Size = if c then UDim2.fromOffset(212, 56) else UDim2.fromOffset(300, 78)
	plate.Position = UDim2.new(0.5, 0, 0, if c then 8 else 14)
	plateCoin.Size = UDim2.fromOffset(if c then 30 else 40, if c then 30 else 40)
	plateCoin.Position = UDim2.fromOffset(if c then 12 else 18, if c then 13 else 19)
	coinLabel.Position = UDim2.fromOffset(if c then 52 else 68, if c then 3 else 8)
	coinLabel.Size = UDim2.new(1, if c then -56 else -78, 0, if c then 30 else 40)
	coinSize = if c then 26 else 36
	coinLabel.TextSize = coinSize
	incomeLabel.Position = UDim2.fromOffset(if c then 53 else 69, if c then 32 else 48)
	incomeLabel.TextSize = if c then 13 else 16

	bagPlate.Size = if c then UDim2.fromOffset(300, 44) else UDim2.fromOffset(420, 62)
	bagPlate.Position = UDim2.new(0.5, 0, 1, if c then -math.round(66 / m.scale) else -84)
	healthTrack.Position = UDim2.fromOffset(12, if c then 6 else 9)
	healthTrack.Size = UDim2.new(1, -24, 0, if c then 15 else 20)
	healthLabel.TextSize = if c then 11 else 14
	bagLabel.Position = UDim2.fromOffset(0, if c then 22 else 33)
	bagLabel.Size = UDim2.new(1, 0, 0, if c then 20 else 24)
	bagLabel.TextSize = if c then 13 else 16
	-- on phones finds are announced under the guide: the right side belongs to the upgrade buttons
	feed.AnchorPoint = Vector2.new(if c then 0.5 else 1, 0)
	feed.Position = if c then UDim2.new(0.5, 0, 0, 138) else UDim2.new(1, -16, 0, 134)
	campBar.Position = UDim2.new(0.5, 0, 1, bagPlate.Position.Y.Offset - bagPlate.Size.Y.Offset - 10)
	toastList.Position = UDim2.new(0.5, 0, 1, campBar.Position.Y.Offset - 70)
	feedLayout.HorizontalAlignment = if c then Enum.HorizontalAlignment.Center else Enum.HorizontalAlignment.Right
	saveLabel.Visible = not c
	if showButtons then
		showButtons() -- the prices sit beside their coins, which have just moved
	end
end)

local function setButton(action: string, title: string, cost: number?, coins: number, doneText: string)
	local b = buttons[action]
	local canPay = cost ~= nil and coins >= cost
	b.title.Text = title
	b.sub.Text = if cost then short(cost) else doneText
	b.dot.Visible = cost ~= nil
	b.sub.Position = UDim2.fromOffset(if cost then b.dot.Position.X.Offset + 22 else b.dot.Position.X.Offset, b.dot.Position.Y.Offset - 2)
	b.button.BackgroundColor3 = if canPay then LEAF else IDLE
	b.holder.BackgroundColor3 = if canPay then LEAF_LIP else IDLE_LIP
end

local function trim(n: number): string
	return (string.format("%.2f", n):gsub("0+$", ""):gsub("%.$", ""))
end
function showButtons()
	local state = lastState
	if not state then
		return
	end
	setButton("BuyLuck", "Luck x" .. string.format("%.2f", state.luckMult), state.luckCost, state.coins, "At the maximum")
	setButton("BuySpeed", "Speed " .. string.format("%.1f", GameData.runSpeed(state.speed)):gsub("%.0$", ""), state.speedCost, state.coins, "At the maximum")
	setButton("Rebirth", if state.rebirthCost then "Rebirth for x" .. trim(GameData.rebirthMult(state.rebirth + 1)) else "Rebirth " .. state.rebirth, state.rebirthCost, state.coins, "Final rebirth")
end

local shownCoins = 0
StateRemote.OnClientEvent:Connect(function(state)
	lastState = state
	if state.coins > shownCoins and shownCoins > 0 then
		-- a small bump when coins arrive
		coinLabel.TextSize = coinSize + 5
		tween(coinLabel, 0.25, { TextSize = coinSize })
	end
	shownCoins = state.coins
	coinLabel.Text = if state.coins < 1e9 then commas(state.coins) else short(state.coins)
	incomeLabel.Text = "+" .. short(state.income) .. " every " .. GameData.TICK_SECONDS .. " s" .. (if state.boost > 1 then "  (x" .. string.format("%.1f", state.boost):gsub("%.0$", "") .. ")" else "")
	showButtons()
	bagLabel.Text = "Bag <b>" .. state.bag .. "</b> of " .. state.bagMax .. "     Beds <b>" .. state.beds .. "</b> of " .. state.bedCount .. "     Pen <b>" .. state.pen .. "</b> of " .. state.penSlots
	homeReadyAt = os.clock() + state.homeWait
	saveLabel.Text = if state.saving then "" else "Test session: progress is not saved"
	reveal(state)
	refreshCampBar()
	if ask.Visible then
		fillAsk()
	end
	if book.Visible then
		refreshIndex(state)
	end
	-- the first gift comes two minutes in: say so once
	local gift = state.gifts[1]
	if giftDue == nil then
		giftDue = not gift.taken and gift.wait > 0
	elseif giftDue and gift.wait <= 0 then
		giftDue = false
		if not gift.taken then
			toast("Your first gift is ready. Open Rewards.", "good", 5)
			Ui.sound:Fire("step")
		end
	end
	local waiting = state.daily.canClaim
	for _, gift in state.gifts do
		waiting = waiting or (not gift.taken and gift.wait <= 0)
	end
	dailyDot.Visible = waiting
end)

pointAt = function(): GuiObject?
	return if campBar.Visible and campButtons.PlantBest.holder.Visible and (lastState and lastState.guide <= 8) then campButtons.PlantBest.holder else nil
end

-- the wait on Return to Camp, counted down here between server messages
task.spawn(function()
	while true do
		local wait = math.ceil(homeReadyAt - os.clock())
		homeLabel.Text = if wait > 0 then string.format("Camp %d:%02d", math.floor(wait / 60), wait % 60) else "To Camp"
		homeButton.button.BackgroundColor3 = if wait > 0 then IDLE else LEATHER
		homeButton.holder.BackgroundColor3 = if wait > 0 then IDLE_LIP else LEATHER_DARK
		task.wait(0.5)
	end
end)
