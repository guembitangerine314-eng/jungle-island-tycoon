-- The Store: what each thing does in numbers, the price Roblox reports for this player, and for Server Luck the full odds
-- before and after. Also the one Starter Pack card a visit, never in a player's first five minutes.
-- Pressing a price only asks the server; the server opens Roblox's own purchase window.
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local Odds = require(Shared:WaitForChild("Odds"))
local PlantModels = require(Shared:WaitForChild("PlantModels"))
local AnimalModels = require(Shared:WaitForChild("AnimalModels"))
local Ui = require(Shared:WaitForChild("UiKit"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateRemote, ActionRemote = Remotes:WaitForChild("State"), Remotes:WaitForChild("Action")

local make, label, paper, chunky, coin, corner, stroke, tween = Ui.make, Ui.label, Ui.paper, Ui.chunky, Ui.coin, Ui.corner, Ui.stroke, Ui.tween
local rgb, onPaper = Ui.rgb, Ui.onPaper
local CENTRE, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local WHITE = Color3.new(1, 1, 1)
local CARD = rgb(250, 242, 220)
local state = nil
local prices = {} -- [key] = Robux, as Roblox reports them

local _, root = Ui.screen("Store", 6)

----------------------------------------------------------------------------------------------------
-- a small drawn picture for each item
----------------------------------------------------------------------------------------------------
local function modelView(parent: Instance, model: Model, angle: number, lift: number)
	local view = make("ViewportFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = rgb(180, 180, 180), LightColor = WHITE, LightDirection = Vector3.new(-1, -2, -1) }, parent)
	model.Parent = view
	local cf, extent = model:GetBoundingBox()
	local camera = make("Camera", { FieldOfView = 34 }, view)
	view.CurrentCamera = camera
	local reach = math.max(extent.X, extent.Y, extent.Z)
	camera.CFrame = CFrame.lookAt(cf.Position + Vector3.new(math.cos(angle), lift, math.sin(angle)).Unit * reach * 1.75, cf.Position)
end
local function round(parent: Instance, size: number, x: number, y: number, color: Color3)
	local f = make("Frame", { Size = UDim2.fromOffset(size, size), Position = UDim2.fromOffset(x, y), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = color, BorderSizePixel = 0 }, parent)
	corner(f, size)
	return f
end
local PICTURES = {
	starter = function(tile)
		make("Frame", { Size = UDim2.fromOffset(6, 68), Position = UDim2.fromOffset(18, 8), BackgroundColor3 = Ui.LEATHER_DARK, BorderSizePixel = 0 }, tile)
		local flag = make("Frame", { Size = UDim2.fromOffset(44, 50), Position = UDim2.fromOffset(24, 12), BackgroundColor3 = rgb(176, 48, 38), BorderSizePixel = 0 }, tile)
		for _, turn in { 0, 45, 90, 135 } do
			make("Frame", { Size = UDim2.fromOffset(5, if turn % 90 == 0 then 32 else 20), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = turn, BackgroundColor3 = Ui.BRASS, BorderSizePixel = 0 }, flag)
		end
	end,
	double = function(tile)
		coin(tile, 46, UDim2.fromOffset(8, 10))
		coin(tile, 46, UDim2.fromOffset(30, 28))
	end,
	auto = function(tile)
		modelView(tile, PlantModels.build("wild_banana", nil, 1), 0.9, 0.42)
	end,
	vip = function(tile)
		local plaque = make("Frame", { Size = UDim2.fromOffset(70, 40), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Ui.BRASS, BorderSizePixel = 0 }, tile)
		corner(plaque, 8)
		stroke(plaque, Ui.BRASS_DARK, 4)
		label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 28, Text = "VIP", TextColor3 = Ui.LEATHER_DARK, TextXAlignment = CENTRE }, plaque)
	end,
	offline = function(tile)
		tile.BackgroundColor3 = rgb(44, 54, 96)
		tile.ClipsDescendants = true
		round(tile, 50, 42, 42, rgb(255, 232, 170))
		round(tile, 46, 56, 34, rgb(44, 54, 96))
		for _, s in { { 66, 20 }, { 70, 58 }, { 16, 16 } } do
			round(tile, 5, s[1], s[2], WHITE)
		end
	end,
	pen = function(tile)
		local rig = AnimalModels.build("capybara")
		AnimalModels.pose(rig, CFrame.new())
		modelView(tile, rig.model, -0.6, 0.42)
	end,
	luck = function(tile)
		local stem = make("Frame", { Size = UDim2.fromOffset(6, 34), Position = UDim2.fromOffset(48, 60), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = -20, BackgroundColor3 = Ui.LEAF_LIP, BorderSizePixel = 0 }, tile)
		corner(stem, 3)
		for _, leaf in { { 29, 27 }, { 53, 27 }, { 29, 51 }, { 53, 51 } } do
			stroke(round(tile, 27, leaf[1], leaf[2], Ui.LEAF), Ui.LEAF_LIP, 2)
		end
	end,
}
local function picture(parent: Instance, key: string, position: UDim2)
	local tile = make("Frame", { Size = UDim2.fromOffset(84, 84), Position = position, BackgroundColor3 = Ui.PAPER_DARK, BorderSizePixel = 0 }, parent)
	corner(tile, 10)
	stroke(tile, Ui.PAPER_EDGE, 2)
	PICTURES[key](tile)
	return tile
end

----------------------------------------------------------------------------------------------------
-- the panel
----------------------------------------------------------------------------------------------------
local shade = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false }, root)
local panel = paper({ Name = "Panel", Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }, root)
local _, headLine, closeButton = Ui.panelHead(panel, "Store")
headLine.Text = "Every plant, animal and weapon can be reached by playing. Coins are never sold."
local ROWS = math.ceil(#GameData.STORE / 2)
local LIST_HEIGHT = 76 + ROWS * 138 + 4
local body = Ui.scroller(panel, 74, LIST_HEIGHT)
Ui.fitPanel(panel, 900, 74 + LIST_HEIGHT + 6, body, 74, 4)
local list = make("Frame", { Name = "List", Size = UDim2.new(1, 0, 0, LIST_HEIGHT), BackgroundTransparency = 1 }, body)

-- Coin Rushes in hand
local rushBar = make("Frame", { Size = UDim2.new(1, -36, 0, 56), Position = UDim2.fromOffset(18, 10), BackgroundColor3 = Ui.PAPER_DARK, BorderSizePixel = 0 }, list)
corner(rushBar, 10)
coin(rushBar, 32, UDim2.fromOffset(14, 12))
local rushText = label({ Size = UDim2.new(1, -240, 1, 0), Position = UDim2.fromOffset(60, 0), TextSize = 16, TextWrapped = true, Text = "" }, rushBar)
local useRush = chunky(rushBar, UDim2.fromOffset(150, 44), UDim2.new(1, -158, 0, 6), Ui.LEAF, Ui.LEAF_LIP)
label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 19, TextColor3 = WHITE, Text = "Start one", TextXAlignment = CENTRE }, useRush.button)
useRush.button.Name = "UseRush"
useRush.button.MouseButton1Click:Connect(function()
	ActionRemote:FireServer("UseRush")
end)

local cards = {}
local openOdds -- defined below
for i, item in GameData.STORE do
	local column, row = (i - 1) % 2, (i - 1) // 2
	local card = make("Frame", { Name = item.key, Size = UDim2.fromOffset(426, 130), Position = UDim2.fromOffset(18 + column * 435, 76 + row * 138), BackgroundColor3 = CARD, BorderSizePixel = 0 }, list)
	corner(card, 10)
	stroke(card, Ui.PAPER_EDGE, 2)
	picture(card, item.key, UDim2.fromOffset(12, 23))
	label({ Size = UDim2.new(1, -118, 0, 26), Position = UDim2.fromOffset(108, 8), Font = Ui.TITLE_FONT, TextSize = 22, Text = item.name }, card)
	label({ Size = UDim2.new(1, -118, 0, 46), Position = UDim2.fromOffset(108, 34), TextSize = 14, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Text = item.text }, card)
	local note = label({ Size = UDim2.fromOffset(140, 40), Position = UDim2.fromOffset(108, 83), TextSize = 14, TextColor3 = Ui.INK_SOFT, TextWrapped = true, Text = "" }, card)
	local buy = chunky(card, UDim2.fromOffset(158, 42), UDim2.new(1, -168, 1, -48), Ui.LEAF, Ui.LEAF_LIP)
	buy.button.Name = "Buy"
	local word = label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 19, TextColor3 = WHITE, Text = "", TextXAlignment = CENTRE }, buy.button)
	buy.button.MouseButton1Click:Connect(function()
		if not state then
			return
		end
		if item.key == "auto" and state.passes.auto then
			ActionRemote:FireServer("ToggleAuto")
		elseif item.random then
			openOdds(item)
		else
			ActionRemote:FireServer("Buy", item.key)
		end
	end)
	cards[item.key] = { card = card, note = note, buy = buy, word = word }
end

----------------------------------------------------------------------------------------------------
-- the odds page for anything that changes chances
----------------------------------------------------------------------------------------------------
local oddsPage = make("Frame", { Name = "Odds", Size = UDim2.new(1, 0, 0, 480), BackgroundTransparency = 1, Visible = false }, body)
picture(oddsPage, "luck", UDim2.fromOffset(18, 12))
local oddsTitle = label({ Size = UDim2.fromOffset(440, 30), Position = UDim2.fromOffset(116, 12), Font = Ui.TITLE_FONT, TextSize = 26, Text = "" }, oddsPage)
local oddsText = label({ Size = UDim2.fromOffset(440, 50), Position = UDim2.fromOffset(116, 44), TextSize = 16, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Text = "" }, oddsPage)
local oddsBuy = chunky(oddsPage, UDim2.fromOffset(160, 52), UDim2.fromOffset(714, 14), Ui.LEAF, Ui.LEAF_LIP)
oddsBuy.button.Name = "Buy"
local oddsBuyWord = label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 21, TextColor3 = WHITE, Text = "", TextXAlignment = CENTRE }, oddsBuy.button)
local back = chunky(oddsPage, UDim2.fromOffset(120, 52), UDim2.fromOffset(584, 14), Ui.LEATHER, Ui.LEATHER_DARK)
back.button.Name = "Back"
label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 21, TextColor3 = Ui.PAPER, Text = "Back", TextXAlignment = CENTRE }, back.button)

local function tableOf(title: string, x: number, names: { { string | Color3 } })
	local box = make("Frame", { Size = UDim2.fromOffset(424, 300), Position = UDim2.fromOffset(x, 112), BackgroundColor3 = CARD, BorderSizePixel = 0 }, oddsPage)
	corner(box, 10)
	stroke(box, Ui.PAPER_EDGE, 2)
	label({ Size = UDim2.fromOffset(200, 24), Position = UDim2.fromOffset(12, 6), FontFace = Ui.BODY_HEAVY, TextSize = 15, Text = title }, box)
	label({ Size = UDim2.fromOffset(90, 24), Position = UDim2.fromOffset(212, 6), TextSize = 14, TextColor3 = Ui.INK_SOFT, Text = "Now", TextXAlignment = RIGHT }, box)
	label({ Size = UDim2.fromOffset(98, 24), Position = UDim2.fromOffset(312, 6), TextSize = 14, TextColor3 = Ui.INK_SOFT, Text = "With it", TextXAlignment = RIGHT }, box)
	local rows = {}
	for i, n in names do
		local y = 32 + (i - 1) * 33
		local bar = make("Frame", { Size = UDim2.new(1, -16, 0, 29), Position = UDim2.fromOffset(8, y), BackgroundColor3 = Ui.PAPER_DARK, BackgroundTransparency = if i % 2 == 1 then 0.3 else 1, BorderSizePixel = 0 }, box)
		corner(bar, 6)
		label({ Size = UDim2.fromOffset(190, 29), Position = UDim2.fromOffset(6, 0), FontFace = Ui.BODY_HEAVY, TextSize = 15, TextColor3 = n[2], Text = n[1] }, bar)
		rows[i] = {
			now = label({ Size = UDim2.fromOffset(100, 29), Position = UDim2.fromOffset(194, 0), TextSize = 15, Text = "", TextXAlignment = RIGHT }, bar),
			with = label({ Size = UDim2.fromOffset(108, 29), Position = UDim2.fromOffset(294, 0), FontFace = Ui.BODY_HEAVY, TextSize = 15, Text = "", TextXAlignment = RIGHT }, bar),
		}
	end
	return rows
end
local variantNames, tierNames = { { "No variant", Ui.INK } }, {}
for _, v in GameData.VARIANTS do
	table.insert(variantNames, { v.name .. " x" .. v.mult, onPaper(v.color) })
end
for _, t in GameData.TIERS do
	table.insert(tierNames, { t.name, onPaper(t.color) })
end
local variantRows = tableOf("Variant on each pick", 18, variantNames)
local tierRows = tableOf("Plant that grows back", 456, tierNames)
local fine = label({ Size = UDim2.fromOffset(862, 58), Position = UDim2.fromOffset(18, 418), TextSize = 14, TextColor3 = Ui.INK_SOFT, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Text = "" }, oddsPage)

-- five meaningful figures, so rounding stays well under what the policy allows
local function percent(p: number): string
	if p <= 0 then
		return "0%"
	end
	local digits = math.clamp(4 - math.floor(math.log10(p * 100)), 0, 9)
	local text = string.format("%." .. digits .. "f", p * 100)
	if text:find("%.") then
		text = text:gsub("0+$", ""):gsub("%.$", "")
	end
	return text .. "%"
end
local function serverLuckLeft(): number
	return math.max(0, (ReplicatedStorage:GetAttribute("ServerLuckEnds") or 0) - workspace:GetServerTimeNow())
end
local function fillOdds()
	local event = GameData.eventById[ReplicatedStorage:GetAttribute("Event") or ""]
	local running = serverLuckLeft() > 0
	local now = state.luckMult
	local with = if running then now else now * GameData.SERVER_LUCK_MULT
	local v0, v1 = Odds.variant(GameData.VARIANTS, now, event), Odds.variant(GameData.VARIANTS, with, event)
	local t0, t1 = Odds.tier(GameData.TIERS, now, event), Odds.tier(GameData.TIERS, with, event)
	local function fill(rows, a, b)
		for i, row in rows do
			row.now.Text = percent(a[i])
			row.with.Text = percent(b[i])
			row.with.TextColor3 = if b[i] > a[i] * 1.000001 then Ui.LEAF_LIP else Ui.INK
		end
	end
	fill(variantRows, v0, v1)
	fill(tierRows, t0, t1)
	fine.Text = (if running then "Server Luck is running already: another one adds 15 minutes, not more luck. " else "")
		.. string.format("Worked out for your own Luck this moment: x%.2f now, x%.2f with it.", now, with)
		.. (if event then " " .. event.name .. " is counted in." else "")
		.. " Rainfed, Emberlit and Stardust only appear during their own events. Plant odds stop improving at Luck x" .. Odds.TIER_LUCK_CAP .. ". Figures are rounded, so a column may not add up to exactly 100%."
end

local shownItem = nil
local refresh -- defined below
function openOdds(item)
	shownItem = item
	list.Visible = false
	oddsPage.Visible = true
	body.CanvasPosition = Vector2.zero
	body.CanvasSize = UDim2.fromOffset(0, 480)
	oddsTitle.Text = item.name
	oddsText.Text = item.text
	refresh()
end
local function closeOdds()
	shownItem = nil
	list.Visible = true
	oddsPage.Visible = false
	body.CanvasSize = UDim2.fromOffset(0, LIST_HEIGHT)
end
back.button.MouseButton1Click:Connect(closeOdds)
oddsBuy.button.MouseButton1Click:Connect(function()
	if shownItem then
		ActionRemote:FireServer("Buy", shownItem.key)
	end
end)

----------------------------------------------------------------------------------------------------
-- prices, straight from Roblox
----------------------------------------------------------------------------------------------------
local function priceText(item): string?
	if prices[item.key] then
		return prices[item.key] .. " Robux"
	end
	return if item.id == 0 then (if RunService:IsStudio() then "Studio test" else nil) else "..."
end
local function mmss(seconds: number): string
	seconds = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

function refresh()
	if not state then
		return
	end
	rushText.Text = "<b>Coin Rush</b>: your camp earns x" .. GameData.RUSH_MULT .. " for " .. GameData.RUSH_SECONDS / 60 .. " minutes. You have <b>" .. state.rushes .. "</b>." .. (if state.rushLeft > 0 then " Running now, " .. mmss(state.rushLeft) .. " left." else "")
	useRush.button.BackgroundColor3 = if state.rushes > 0 then Ui.LEAF else Ui.IDLE
	useRush.holder.BackgroundColor3 = if state.rushes > 0 then Ui.LEAF_LIP else Ui.IDLE_LIP
	for _, item in GameData.STORE do
		local c = cards[item.key]
		local owned = item.kind == "pass" and state.passes[item.key] == true
		local full = item.key == "pen" and state.penBought >= GameData.PEN_BUY_MAX
		local blocked = item.random and state.restricted
		local price = priceText(item)
		local live = not owned and not full and not blocked and price ~= nil
		local text, note = price or "Soon", ""
		if owned then
			text = "Owned"
			if item.key == "auto" then
				text, live = if state.autoOff then "Turn on" else "Turn off", true
				note = if state.autoOff then "Yours. It is off." else "Yours. It is on."
			end
		elseif full then
			text = "All bought"
		elseif blocked then
			text, note = "Not available", "Not sold in your region or for your account."
		elseif item.random then
			text = "See odds"
			note = if price then price else ""
		end
		if item.key == "pen" then
			note = "Bought " .. state.penBought .. " of " .. GameData.PEN_BUY_MAX
		end
		c.word.Text = text
		c.note.Text = note
		c.buy.button.BackgroundColor3 = if live then Ui.LEAF else Ui.IDLE
		c.buy.holder.BackgroundColor3 = if live then Ui.LEAF_LIP else Ui.IDLE_LIP
	end
	if shownItem then
		oddsBuyWord.Text = priceText(shownItem) or "Soon"
		fillOdds()
	end
end

task.spawn(function()
	for _, item in GameData.STORE do
		if item.id > 0 then
			task.spawn(function()
				for i = 1, 5 do
					local ok, info = pcall(function()
						return MarketplaceService:GetProductInfoAsync(item.id, if item.kind == "pass" then Enum.InfoType.GamePass else Enum.InfoType.Product)
					end)
					if ok and info and info.PriceInRobux then
						prices[item.key] = info.PriceInRobux
						refresh()
						return
					end
					task.wait(i * 3)
				end
			end)
		end
	end
end)

local function setOpen(open: boolean)
	shade.Visible = open
	panel.Visible = open
	if open then
		closeOdds()
		body.CanvasPosition = Vector2.zero
		refresh()
	end
end
closeButton.MouseButton1Click:Connect(function()
	setOpen(false)
end)
shade.MouseButton1Click:Connect(function()
	setOpen(false)
end)

----------------------------------------------------------------------------------------------------
-- the Starter Pack card: once a visit, after five minutes of play, small and easy to wave away
----------------------------------------------------------------------------------------------------
local offered = false
local lastPanel = 0
Ui.panel.Event:Connect(function(name: string)
	lastPanel = os.clock()
	setOpen(name == "store" and not panel.Visible)
end)
local function offer()
	offered = true
	ActionRemote:FireServer("OfferSeen")
	local card = paper({ Name = "Offer", Size = UDim2.fromOffset(330, 190), Position = UDim2.new(1, 350, 0.5, 40), AnchorPoint = Vector2.new(1, 0.5) }, root)
	picture(card, "starter", UDim2.fromOffset(14, 14))
	label({ Size = UDim2.new(1, -120, 0, 28), Position = UDim2.fromOffset(110, 12), Font = Ui.TITLE_FONT, TextSize = 23, Text = "Starter Pack" }, card)
	label({ Size = UDim2.new(1, -120, 0, 72), Position = UDim2.fromOffset(110, 40), TextSize = 14, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Text = GameData.storeByKey.starter.text }, card)
	local look = chunky(card, UDim2.fromOffset(170, 52), UDim2.fromOffset(14, 124), Ui.LEAF, Ui.LEAF_LIP)
	look.button.Name = "Look"
	label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 20, TextColor3 = WHITE, Text = priceText(GameData.storeByKey.starter) or "", TextXAlignment = CENTRE }, look.button)
	local no = chunky(card, UDim2.fromOffset(122, 52), UDim2.fromOffset(194, 124), Ui.LEATHER, Ui.LEATHER_DARK)
	no.button.Name = "NotNow"
	label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 20, TextColor3 = Ui.PAPER, Text = "Not now", TextXAlignment = CENTRE }, no.button)
	tween(card, 0.4, { Position = UDim2.new(1, -16, 0.5, 40) }, Enum.EasingStyle.Back)
	local gone = false
	local function leave()
		if gone then
			return
		end
		gone = true
		tween(card, 0.25, { Position = UDim2.new(1, 350, 0.5, 40) })
		task.wait(0.3)
		card:Destroy()
	end
	no.button.MouseButton1Click:Connect(leave)
	look.button.MouseButton1Click:Connect(function()
		ActionRemote:FireServer("Buy", "starter")
		leave()
	end)
	task.delay(25, leave)
end

StateRemote.OnClientEvent:Connect(function(s)
	state = s
	if panel.Visible then
		refresh()
	end
	if not offered and s.playSeconds >= GameData.OFFER_AFTER_SECONDS and s.offers < GameData.OFFER_MAX and not s.passes.starter
		and priceText(GameData.storeByKey.starter) and priceText(GameData.storeByKey.starter) ~= "..." and os.clock() - lastPanel > 20 then
		offer()
	end
end)
