-- The Store: what each thing does in numbers, the price Roblox reports for this player, and for Server Luck the full odds
-- before and after. Also the one Starter Pack card a visit, never in a player's first five minutes.
-- Pressing a price only asks the server; the server opens Roblox's own purchase window.
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local Odds = require(Shared:WaitForChild("Odds"))
local Ui = require(Shared:WaitForChild("UiKit"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateRemote, ActionRemote = Remotes:WaitForChild("State"), Remotes:WaitForChild("Action")

local make, label, paper, chunky, coin, corner, stroke, tween = Ui.make, Ui.label, Ui.paper, Ui.chunky, Ui.coin, Ui.corner, Ui.stroke, Ui.tween
local rgb, onPaper = Ui.rgb, Ui.onPaper
local CENTRE, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local WHITE = Color3.new(1, 1, 1)
local CARD = Ui.CARD
local state = nil
local prices = {} -- [key] = Robux, as Roblox reports them

local _, root = Ui.screen("Store", 6)

----------------------------------------------------------------------------------------------------
-- a picture for each item, on a tile of its own colour
----------------------------------------------------------------------------------------------------
local PICTURES = {
	starter = { "gift", rgb(236, 92, 74) }, double = { "coins", rgb(232, 150, 30) }, auto = { "bag", rgb(96, 176, 62) }, vip = { "crown", rgb(150, 88, 220) },
	offline = { "moon", rgb(62, 78, 170) }, travel = { "tent", rgb(40, 150, 210) }, gilded = { "home", rgb(214, 140, 24), rgb(255, 214, 96) },
	swift = { "boot", rgb(226, 120, 40) }, swift2 = { "boot", rgb(196, 60, 190) }, trail_leaf = { "sprout", rgb(30, 120, 70) }, trail_ember = { "ember", rgb(150, 40, 30) }, trail_star = { "comet", rgb(60, 40, 140) },
	set3 = { "sword", rgb(40, 180, 120), rgb(120, 255, 200) }, set4 = { "sword", rgb(90, 50, 190), rgb(200, 150, 255) }, set5 = { "sword", rgb(230, 130, 20), rgb(255, 224, 120) }, lucky = { "clover", rgb(222, 170, 30) },
	pen = { "paw", rgb(196, 122, 66) }, luck = { "clover", rgb(40, 150, 96) }, rush = { "rush", rgb(226, 104, 40) }, party = { "friends", rgb(214, 84, 140) },
}
local function picture(parent: Instance, key: string, position: UDim2)
	local look = PICTURES[key]
	local tile = make("Frame", { Name = "Picture", Size = UDim2.fromOffset(84, 84), Position = position, BackgroundColor3 = look[2], BorderSizePixel = 0 }, parent)
	corner(tile, 11)
	Ui.tile(tile)
	Ui.pic(tile, "glow", { Size = UDim2.fromScale(1.1, 1.1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ImageTransparency = 0.35 })
	Ui.pic(tile, look[1], { Size = UDim2.fromScale(0.98, 0.98), Position = UDim2.fromScale(0.5, 0.47), AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = look[3] or WHITE, ZIndex = 2 })
	return tile
end

----------------------------------------------------------------------------------------------------
-- the panel
----------------------------------------------------------------------------------------------------
local shade = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.OUTLINE, BackgroundTransparency = 0.4, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false }, root)
local panel = paper({ Name = "Panel", Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }, root)
local _, headLine, closeButton = Ui.panelHead(panel, "Store")
headLine.Text = "Every plant, animal and weapon can be reached by playing. Coins are never sold."
-- what is bought once and kept, then what runs for a while or can be bought again
local SECTIONS = { { title = "Yours for good", items = {} }, { title = "Weapon sets", items = {} }, { title = "Boosts and more", items = {} }, { title = "Looks", items = {} } }
for _, item in GameData.STORE do
	if not item.of and not item.includes and not item.hidden then
		table.insert(SECTIONS[if item.look or item.key == "gilded" then 4 elseif item.set then 2 elseif item.kind == "pass" or item.needs then 1 else 3].items, item)
	end
end
local MAIN = GameData.storeByKey.all
local MAIN_HEIGHT = 204
local LIST_HEIGHT = 80 + MAIN_HEIGHT + 14
-- where each card goes: the Starter Pack has a row to itself, the rest stand in pairs
for _, section in SECTIONS do
	section.y = LIST_HEIGHT
	section.places = {}
	local n = 0
	for i, item in section.items do
		if item.key == "starter" then
			section.places[i] = { 18, section.y + 34 + n // 2 * 138, 861 }
			n += 2
		else
			section.places[i] = { 18 + n % 2 * 435, section.y + 34 + n // 2 * 138, 426 }
			n += 1
		end
	end
	LIST_HEIGHT += 36 + math.ceil(n / 2) * 138 + 8
end
local body = Ui.scroller(panel, 74, LIST_HEIGHT)
Ui.fitPanel(panel, 900, 74 + LIST_HEIGHT + 6, body, 74, 4)
local list = make("Frame", { Name = "List", Size = UDim2.new(1, 0, 0, LIST_HEIGHT), BackgroundTransparency = 1 }, body)

-- Coin Rushes in hand
local rushBar = make("Frame", { Size = UDim2.new(1, -36, 0, 56), Position = UDim2.fromOffset(18, 10), BackgroundColor3 = Ui.PAPER_DARK, BorderSizePixel = 0 }, list)
corner(rushBar, 11)
Ui.tile(rushBar)
Ui.pic(rushBar, "rush", { Size = UDim2.fromOffset(56, 56), Position = UDim2.fromOffset(4, -1), ZIndex = 2 })
local rushText = label({ Size = UDim2.new(1, -240, 1, 0), Position = UDim2.fromOffset(60, 0), TextSize = 16, TextWrapped = true, Text = "" }, rushBar)
local useRush = chunky(rushBar, UDim2.fromOffset(150, 44), UDim2.new(1, -158, 0, 6), Ui.LEAF, Ui.LEAF_LIP)
label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 19, TextColor3 = WHITE, Text = "Start one", TextXAlignment = CENTRE }, useRush.button)
useRush.button.Name = "UseRush"
useRush.button.MouseButton1Click:Connect(function()
	ActionRemote:FireServer("UseRush")
end)

local cards = {}
local openOdds, sizeButtons -- defined below
local SWITCH = { auto = { action = "ToggleAuto", off = "autoOff" }, gilded = { action = "ToggleGilded", off = "gildedOff" } } -- passes that can be turned off
-- a buy button for each size of the same thing: what it holds above, the price below
function sizeButtons(parent: Instance, item, position: UDim2, width: number)
	local out = {}
	for i, one in { item, GameData.storeByKey[item.more] } do
		local b = chunky(parent, UDim2.fromOffset(width, 46), position + UDim2.fromOffset((i - 1) * (width + 10), 0), Ui.LEAF, Ui.LEAF_LIP)
		b.button.Name = one.key
		label({ Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 4), FontFace = Ui.BODY_HEAVY, TextSize = 13, TextColor3 = WHITE, Text = one.label, TextXAlignment = CENTRE }, b.button)
		local price = label({ Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 19), Font = Ui.TITLE_FONT, TextSize = 17, TextColor3 = WHITE, Text = "", TextXAlignment = CENTRE }, b.button)
		b.button.MouseButton1Click:Connect(function()
			ActionRemote:FireServer("Buy", one.key)
		end)
		out[i] = { item = one, buy = b, price = price }
	end
	return out
end
local function starterExtras(card: Frame)
	for i, bit in { { "pen", GameData.STARTER.pen .. " pen slot" }, { "rush", GameData.STARTER.rushes .. " Coin Rushes" }, { "starter", "Banner" } } do
		local x = 430 + (i - 1) * 88
		local small = make("Frame", { Size = UDim2.fromOffset(84, 84), Position = UDim2.fromOffset(x, 14), BackgroundTransparency = 1 }, card)
		make("UIScale", { Scale = 0.76 }, small)
		picture(small, bit[1], UDim2.new())
		label({ Size = UDim2.fromOffset(96, 18), Position = UDim2.fromOffset(x - 16, 84), FontFace = Ui.BODY_HEAVY, TextSize = 13, Text = bit[2], TextXAlignment = CENTRE }, card)
	end
end
local function buildCard(item, x: number, y: number, width: number)
	local card = make("Frame", { Name = item.key, Size = UDim2.fromOffset(width, 130), Position = UDim2.fromOffset(x, y), BackgroundColor3 = CARD, BorderSizePixel = 0 }, list)
	corner(card, 11)
	Ui.tile(card)
	picture(card, item.key, UDim2.fromOffset(12, 21))
	label({ Size = UDim2.new(1, -118, 0, 26), Position = UDim2.fromOffset(108, 8), Font = Ui.TITLE_FONT, TextSize = 22, Text = item.name }, card)
	local text = label({ Size = UDim2.new(1, -118, 0, 46), Position = UDim2.fromOffset(108, 34), TextSize = 14, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Text = item.text }, card)
	local note = label({ Size = UDim2.fromOffset(140, 40), Position = UDim2.fromOffset(108, 83), TextSize = 14, TextColor3 = Ui.INK_SOFT, TextWrapped = true, Text = "" }, card)
	local buy = chunky(card, UDim2.fromOffset(158, 42), UDim2.new(1, -168, 1, -48), Ui.LEAF, Ui.LEAF_LIP)
	buy.button.Name = "Buy"
	local word = label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 19, TextColor3 = WHITE, Text = "", TextXAlignment = CENTRE }, buy.button)
	buy.button.MouseButton1Click:Connect(function()
		if not state then
			return
		end
		if item.trail and state.passes[item.key] then
			ActionRemote:FireServer("Wear", item.key)
		elseif SWITCH[item.key] and state.passes[item.key] then
			ActionRemote:FireServer(SWITCH[item.key].action)
		elseif item.random then
			openOdds(item)
		else
			ActionRemote:FireServer("Buy", item.key)
		end
	end)
	cards[item.key] = { card = card, note = note, buy = buy, word = word }
	if item.more and not item.random then
		-- the small pack and the big one, side by side
		buy.holder.Visible = false
		note.Visible = false
		cards[item.key].sizes = sizeButtons(card, item, UDim2.fromOffset(108, 80), 150)
	end
	if width > 426 then
		text.Size = UDim2.fromOffset(300, 60)
		starterExtras(card)
	end
end
-- the main offer: across the whole width, on top, with everything it holds laid out
local mainSum, mainRibbon
do
	local card = make("Frame", { Name = MAIN.key, Size = UDim2.fromOffset(861, MAIN_HEIGHT), Position = UDim2.fromOffset(18, 80), BackgroundColor3 = rgb(236, 158, 30), BorderSizePixel = 0 }, list)
	corner(card, 12)
	Ui.tile(card)
	stroke(card, rgb(255, 224, 90), 3)
	label({ Size = UDim2.fromOffset(330, 36), Position = UDim2.fromOffset(20, 12), Font = Ui.TITLE_FONT, TextSize = 33, TextColor3 = WHITE, Text = MAIN.name }, card)
	Ui.edge(card:FindFirstChildOfClass("TextLabel"), 3)
	label({ Size = UDim2.fromOffset(400, 22), Position = UDim2.fromOffset(21, 48), FontFace = Ui.BODY_HEAVY, TextSize = 17, TextColor3 = rgb(70, 34, 6), Text = MAIN.text }, card)
	mainRibbon = make("Frame", { Name = "Ribbon", Size = UDim2.fromOffset(118, 30), Position = UDim2.fromOffset(318, 12), Rotation = -4, BackgroundColor3 = Ui.STAMP, BorderSizePixel = 0, Visible = false }, card)
	corner(mainRibbon, 8)
	Ui.skin(mainRibbon, "button", 0.36)
	label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 17, TextColor3 = WHITE, Text = "Best value", TextXAlignment = CENTRE }, mainRibbon)
	local short = { double = "Income x2", vip = "VIP", auto = "Auto Gather", offline = "Night Shift", travel = "Fast Travel", swift = "Speed x1.5", gilded = "Gilded Camp" }
	for i, key in MAIN.includes do
		local small = make("Frame", { Size = UDim2.fromOffset(84, 84), Position = UDim2.fromOffset(16 + (i - 1) * 84, 88), BackgroundTransparency = 1 }, card)
		make("UIScale", { Scale = 0.85 }, small)
		picture(small, key, UDim2.new())
		label({ Size = UDim2.fromOffset(96, 20), Position = UDim2.fromOffset(-6, 91), Font = Ui.TITLE_FONT, TextSize = 15, TextColor3 = rgb(70, 34, 6), Text = short[key], TextXAlignment = CENTRE }, small)
	end
	mainSum = label({ Size = UDim2.fromOffset(236, 60), Position = UDim2.fromOffset(608, 46), FontFace = Ui.BODY_HEAVY, TextColor3 = rgb(70, 34, 6), TextSize = 17, TextWrapped = true, Text = "", TextXAlignment = CENTRE }, card)
	local buy = chunky(card, UDim2.fromOffset(236, 66), UDim2.fromOffset(608, 118), Ui.LEAF, Ui.LEAF_LIP)
	buy.button.Name = "Buy"
	local text = label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 27, TextColor3 = WHITE, Text = "", TextXAlignment = CENTRE }, buy.button)
	buy.button.MouseButton1Click:Connect(function()
		ActionRemote:FireServer("Buy", MAIN.key)
	end)
	cards[MAIN.key] = { card = card, note = label({ Visible = false, Text = "" }, card), buy = buy, word = text }
end
for _, section in SECTIONS do
	label({ Size = UDim2.fromOffset(400, 30), Position = UDim2.fromOffset(20, section.y), Font = Ui.TITLE_FONT, TextSize = 22, Text = section.title }, list)
	for i, item in section.items do
		buildCard(item, table.unpack(section.places[i]))
	end
end

----------------------------------------------------------------------------------------------------
-- the odds page for anything that changes chances
----------------------------------------------------------------------------------------------------
local oddsPage = make("Frame", { Name = "Odds", Size = UDim2.new(1, 0, 0, 480), BackgroundTransparency = 1, Visible = false }, body)
picture(oddsPage, "luck", UDim2.fromOffset(18, 12))
local oddsTitle = label({ Size = UDim2.fromOffset(440, 30), Position = UDim2.fromOffset(116, 12), Font = Ui.TITLE_FONT, TextSize = 26, Text = "" }, oddsPage)
local oddsText = label({ Size = UDim2.fromOffset(440, 50), Position = UDim2.fromOffset(116, 44), TextSize = 16, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Text = "" }, oddsPage)
local oddsSizes = sizeButtons(oddsPage, GameData.storeByKey.luck, UDim2.fromOffset(612, 14), 128)
-- the Lucky Charm goes up one step at a time: this button is always the next one
local charmBuy = chunky(oddsPage, UDim2.fromOffset(266, 46), UDim2.fromOffset(612, 14), Ui.LEAF, Ui.LEAF_LIP)
charmBuy.button.Name = "lucky"
local charmText = label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 21, TextColor3 = WHITE, Text = "", TextXAlignment = CENTRE }, charmBuy.button)
local function nextCharm()
	local now = GameData.charmMult(state.passes, state.charm)
	return if now >= 4 then nil elseif now >= 2 then GameData.storeByKey["lucky" .. now + 1] else GameData.storeByKey.lucky, now
end
charmBuy.button.MouseButton1Click:Connect(function()
	local item = nextCharm()
	if item then
		ActionRemote:FireServer("Buy", item.key)
	end
end)
local back = chunky(oddsPage, UDim2.fromOffset(266, 36), UDim2.fromOffset(612, 68), Ui.LEATHER, Ui.LEATHER_DARK)
back.button.Name = "Back"
label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 21, TextColor3 = Ui.PAPER, Text = "Back", TextXAlignment = CENTRE }, back.button)

local function tableOf(title: string, x: number, names: { { string | Color3 } })
	local box = make("Frame", { Size = UDim2.fromOffset(424, 300), Position = UDim2.fromOffset(x, 112), BackgroundColor3 = CARD, BorderSizePixel = 0 }, oddsPage)
	corner(box, 11)
	Ui.tile(box)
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
local RING_LUCK = ""
for i, zone in GameData.ZONES do
	RING_LUCK ..= (if i > 1 then ", " else "") .. zone.name .. " x" .. zone.luck
end
local shownItem = nil
local function fillOdds()
	local event = GameData.eventById[ReplicatedStorage:GetAttribute("Event") or ""]
	local charm = shownItem.key == "lucky"
	local step, have = nextCharm()
	local running = if charm then step == nil else serverLuckLeft() > 0
	local now = state.luckMult
	local with = if running then now else now * (if charm then (step.charm or GameData.LUCKY_MULT) / have else GameData.SERVER_LUCK_MULT)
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
	fine.Text = (if running and charm then "Your Lucky Charm is at x4, the highest there is, and it is counted in. " elseif running then "Server Luck is running already: another one adds time, not more luck. " else "")
		.. string.format("Worked out for you, where you stand now (%s): Luck x%.2f, and x%.2f with it.", GameData.ZONES[state.zone].name, now, with)
		.. " Rings multiply Luck: " .. RING_LUCK .. "."
		.. (if event then " " .. event.name .. " is counted in." else "")
		.. " Rainfed, Emberlit and Stardust only appear during their own events. A plant's tier is rolled when it grows back, its variant when you pick it. Figures are rounded, so a column may not add up to exactly 100%."
end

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

-- The six passes one by one against all of them together, in the prices this player really pays. Never a claim that is not true for them:
-- what they own already is left out of the sum.
local function compareMain()
	local sum, left, known = 0, 0, true
	for _, key in MAIN.includes do
		if not state.passes[key] then
			left += 1
			local p = prices[key] or (RunService:IsStudio() and GameData.storeByKey[key].plan) or nil
			if p then
				sum += p
			else
				known = false
			end
		end
	end
	local price = prices[MAIN.key] or (RunService:IsStudio() and MAIN.plan) or nil
	mainRibbon.Visible = false
	if state.passes[MAIN.key] or left == 0 then
		mainSum.Text = "You have all of these. Thank you!"
	elseif not known or not price then
		mainSum.Text = ""
	elseif sum > price then
		mainRibbon.Visible = true
		mainSum.Text = (if left == #MAIN.includes then "One by one: " else "The " .. left .. " you do not have: ") .. "<b>" .. GameData.commas(sum) .. "</b> Robux\nTogether: <b>" .. GameData.commas(price) .. "</b> Robux"
	else
		mainSum.Text = "You own most of these. The rest costs <b>" .. GameData.commas(sum) .. "</b> Robux one by one, which is less."
	end
end

function refresh()
	if not state then
		return
	end
	compareMain()
	rushText.Text = "<b>Coin Rush</b>: your camp earns x" .. GameData.RUSH_MULT .. " for " .. GameData.RUSH_SECONDS / 60 .. " minutes. You have <b>" .. state.rushes .. "</b>." .. (if state.rushLeft > 0 then " Running now, " .. mmss(state.rushLeft) .. " left." else "")
	useRush.button.BackgroundColor3 = if state.rushes > 0 then Ui.LEAF else Ui.IDLE
	useRush.holder.BackgroundColor3 = if state.rushes > 0 then Ui.LEAF_LIP else Ui.IDLE_LIP
	for _, item in GameData.STORE do
		local c = cards[item.key]
		if not c then
			continue
		end
		local owned = (item.kind == "pass" and state.passes[item.key] == true) or (item.set ~= nil and GameData.hasSet(state.weapons, item.set)) or (item.key == "swift2" and state.swift2)
		local waits = item.needs ~= nil and not state.passes[item.needs]
		if item.includes and not owned then
			owned = true
			for _, key in item.includes do
				owned = owned and state.passes[key] == true
			end
		end
		local full = item.key == "pen" and state.penBought >= GameData.PEN_BUY_MAX
		local blocked = item.random and state.restricted
		local price = priceText(item)
		local live = not owned and not waits and not full and not blocked and price ~= nil
		local text, note = price or "Soon", ""
		if owned then
			text = "Owned"
			local switch = SWITCH[item.key]
			if item.trail then
				local worn = state.trail == item.key
				text, live = if worn then "Take off" else "Wear it", true
				note = if worn then "Everyone sees it." else "Yours."
			elseif item.key == "lucky" and nextCharm() then
				text, live, note = "Raise it", true, "Yours is x" .. GameData.charmMult(state.passes, state.charm) .. "."
			end
			if switch then
				local off = state[switch.off]
				text, live = if off then "Turn on" else "Turn off", true
				note = if off then "Yours. It is off." else "Yours. It is on."
			end
		elseif full then
			text = "All bought"
		elseif waits then
			text, note = "Needs the boots", "Swift Boots x1.5 come first."
		elseif blocked then
			text, note = "Not available", "Not sold in your region or for your account."
		elseif item.random then
			text = "See odds"
			note = if price then price else ""
		end
		if item.key == "pen" then
			note = "Bought " .. state.penBought .. " of " .. GameData.PEN_BUY_MAX
		end
		if c.sizes then
			for _, one in c.sizes do
				local p = priceText(one.item)
				one.price.Text = p or "Soon"
				one.buy.button.BackgroundColor3 = if p then Ui.LEAF else Ui.IDLE
				one.buy.holder.BackgroundColor3 = if p then Ui.LEAF_LIP else Ui.IDLE_LIP
			end
		end
		c.word.Text = text
		c.note.Text = note
		c.buy.button.BackgroundColor3 = if live then Ui.LEAF else Ui.IDLE
		c.buy.holder.BackgroundColor3 = if live then Ui.LEAF_LIP else Ui.IDLE_LIP
	end
	if shownItem then
		for _, one in oddsSizes do
			one.price.Text = priceText(one.item) or "Soon"
			one.buy.holder.Visible = shownItem.key ~= "lucky"
		end
		charmBuy.holder.Visible = shownItem.key == "lucky"
		if shownItem.key == "lucky" then
			local step, have = nextCharm()
			charmText.Text = if step then "Luck x" .. (step.charm or GameData.LUCKY_MULT) .. "  " .. (priceText(step) or "Soon") else "x4, the highest"
			charmBuy.button.BackgroundColor3 = if step then Ui.LEAF else Ui.IDLE
			oddsText.Text = (if have > 1 then "Yours is x" .. have .. " now. " else "") .. "Luck x2, then x3, then x4, each for good. You pay each step once, and x3 and x4 count from ordinary Luck."
		end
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
	Ui.covering("store", open)
	if open then
		closeOdds()
		body.CanvasPosition = Vector2.zero
		refresh()
		-- opened from a button that is about one thing: show that thing
		local wanted = Ui.storeAt and cards[Ui.storeAt]
		if wanted then
			body.CanvasPosition = Vector2.new(0, math.max(0, wanted.card.Position.Y.Offset - 40))
			local ring = stroke(wanted.card, rgb(255, 224, 90), 4)
			task.delay(2.5, function()
				ring:Destroy()
			end)
		end
		Ui.storeAt = nil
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
local offered, mainOffered = false, false
local joined = os.clock()
local lastPanel = 0
Ui.panel.Event:Connect(function(name: string)
	lastPanel = os.clock()
	setOpen(name == "store" and not panel.Visible)
end)
local function offer(key: string)
	offered = true
	lastPanel = os.clock()
	ActionRemote:FireServer("OfferSeen", key)
	local phone = workspace.CurrentCamera.ViewportSize.Y < 500 or workspace:GetAttribute("TestView") ~= nil
	-- under the pictures on the left; the right side belongs to the upgrades and the map
	local away, there = UDim2.new(0, -40, 1, -146), UDim2.new(0, 368, 1, -146)
	if phone then
		away, there = UDim2.new(0.5, 165, 0, -110), UDim2.new(0.5, 165, 0, 236)
	end
	local card = paper({ Name = "Offer", Size = UDim2.fromOffset(330, 190), Position = away, AnchorPoint = Vector2.new(1, 0.5) }, root, "small")
	picture(card, if key == "all" then "vip" else key, UDim2.fromOffset(14, 14))
	label({ Size = UDim2.new(1, -120, 0, 28), Position = UDim2.fromOffset(110, 12), Font = Ui.TITLE_FONT, TextSize = 23, Text = GameData.storeByKey[key].name }, card)
	label({ Size = UDim2.new(1, -120, 0, 72), Position = UDim2.fromOffset(110, 40), TextSize = 14, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Text = if key == "all" then "Double Income, VIP, Speed x1.5 and four more passes for one price." else GameData.storeByKey[key].text }, card)
	local look = chunky(card, UDim2.fromOffset(170, 52), UDim2.fromOffset(14, 124), Ui.LEAF, Ui.LEAF_LIP)
	look.button.Name = "Look"
	label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 20, TextColor3 = WHITE, Text = priceText(GameData.storeByKey[key]) or "", TextXAlignment = CENTRE }, look.button)
	local no = chunky(card, UDim2.fromOffset(122, 52), UDim2.fromOffset(194, 124), Ui.LEATHER, Ui.LEATHER_DARK)
	no.button.Name = "NotNow"
	label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 20, TextColor3 = Ui.PAPER, Text = "Not now", TextXAlignment = CENTRE }, no.button)
	tween(card, 0.4, { Position = there }, Enum.EasingStyle.Back)
	local gone = false
	local function leave()
		if gone then
			return
		end
		gone = true
		tween(card, 0.25, { Position = away })
		task.wait(0.3)
		card:Destroy()
	end
	no.button.MouseButton1Click:Connect(leave)
	look.button.MouseButton1Click:Connect(function()
		ActionRemote:FireServer("Buy", key)
		leave()
	end)
	-- mouse look keeps the pointer away from the buttons, so say how to get there
	if not Ui.isTouch() then
		label({ Size = UDim2.new(1, -120, 0, 20), Position = UDim2.fromOffset(110, 96), FontFace = Ui.BODY_HEAVY, TextSize = 14, TextColor3 = Ui.INK_SOFT, Text = "Hold Alt for the mouse, or G for the Store." }, card)
	end
	local opened
	opened = Ui.panel.Event:Connect(function()
		opened:Disconnect()
		leave()
	end)
	task.delay(25, leave)
end

----------------------------------------------------------------------------------------------------
-- back after a while: what the camp earned meanwhile. The coins are in the purse already; the card only tells.
----------------------------------------------------------------------------------------------------
local function welcome(info)
	while not state do
		task.wait(0.2)
	end
	local night = GameData.storeByKey.offline
	-- what Night Shift would have made of the same absence, worked out from the same income
	local perHour = info.coins / math.max(info.seconds, 1) / GameData.OFFLINE_RATE * GameData.OFFLINE_RATE_PASS
	local would = math.floor(perHour * math.min(info.gone or info.seconds, GameData.OFFLINE_CAP_PASS))
	local tip = not state.passes.offline and state.playSeconds >= GameData.OFFER_AFTER_SECONDS and priceText(night) ~= nil and would > info.coins * 1.2
	local card = paper({ Name = "Welcome", Size = UDim2.fromOffset(440, if tip then 292 else 214), Position = UDim2.fromScale(0.5, 0.46), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4 }, root)
	local grow = make("UIScale", { Scale = 0.6 }, card)
	tween(grow, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	label({ Size = UDim2.new(1, 0, 0, 36), Position = UDim2.fromOffset(0, 14), Font = Ui.TITLE_FONT, TextSize = 30, Text = "Welcome back", TextXAlignment = CENTRE }, card)
	local hours, minutes = info.seconds // 3600, info.seconds % 3600 // 60
	label({ Size = UDim2.new(1, -30, 0, 20), Position = UDim2.fromOffset(15, 52), TextSize = 16, TextColor3 = Ui.INK_SOFT, TextXAlignment = CENTRE,
		Text = "Your camp worked for " .. (if hours > 0 then hours .. " h" else "") .. (if hours > 0 and minutes > 0 then " " else "") .. (if minutes > 0 then minutes .. " min" else "") .. (if info.capped then " (its limit)" else "") .. " and earned" }, card)
	local sum = make("Frame", { Size = UDim2.new(1, 0, 0, 44), Position = UDim2.fromOffset(0, 80), BackgroundTransparency = 1 }, card)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, sum)
	coin(sum, 34, UDim2.new()).LayoutOrder = 1
	local number = label({ AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 44), Font = Ui.TITLE_FONT, TextSize = 40, Text = "0", LayoutOrder = 2 }, sum)
	task.spawn(function()
		local began = os.clock()
		while number.Parent do
			local k = math.min(1, (os.clock() - began) / 0.9)
			number.Text = GameData.short(math.floor(info.coins * (1 - (1 - k) ^ 3)))
			if k >= 1 then
				break
			end
			task.wait()
		end
	end)
	local ok = chunky(card, UDim2.fromOffset(220, 56), UDim2.new(0.5, -110, 0, 140), Ui.LEAF, Ui.LEAF_LIP)
	ok.button.Name = "Ok"
	label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 23, TextColor3 = WHITE, Text = "Nice", TextXAlignment = CENTRE }, ok.button)
	local gone = false
	local function leave()
		if not gone then
			gone = true
			Ui.covering("welcome", false)
			tween(grow, 0.18, { Scale = 0.6 })
			task.wait(0.16)
			card:Destroy()
		end
	end
	ok.button.MouseButton1Click:Connect(leave)
	if tip then
		local strip = make("Frame", { Size = UDim2.new(1, -28, 0, 66), Position = UDim2.new(0, 14, 1, -80), BackgroundColor3 = Ui.PAPER_DARK, BorderSizePixel = 0 }, card)
		corner(strip, 10)
		label({ Size = UDim2.new(1, -160, 1, 0), Position = UDim2.fromOffset(14, 0), TextSize = 15, TextWrapped = true, Text = "With <b>Night Shift</b> it would have been <b>" .. GameData.short(would) .. "</b>." }, strip)
		local buy = chunky(strip, UDim2.fromOffset(126, 46), UDim2.new(1, -136, 0, 10), Ui.LEATHER, Ui.LEATHER_DARK)
		buy.button.Name = "NightShift"
		label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 17, TextColor3 = Ui.PAPER, Text = priceText(night) or "", TextXAlignment = CENTRE }, buy.button)
		buy.button.MouseButton1Click:Connect(function()
			ActionRemote:FireServer("Buy", "offline")
			leave()
		end)
	end
	Ui.covering("welcome", true)
	lastPanel = os.clock() -- the Starter Pack card waits its turn
	task.delay(40, leave)
end
Remotes:WaitForChild("Notify").OnClientEvent:Connect(function(info)
	if info.kind == "offline" then
		welcome(info)
	end
end)

StateRemote.OnClientEvent:Connect(function(s)
	state = s
	if panel.Visible then
		refresh()
	end
	local function ready(key: string): boolean
		local price = priceText(GameData.storeByKey[key])
		return price ~= nil and price ~= "..." and os.clock() - lastPanel > 20 and next(Ui.open) == nil
	end
	if not offered and s.playSeconds >= GameData.OFFER_AFTER_SECONDS and s.offers < GameData.OFFER_MAX and not s.passes.starter and ready("starter") then
		offer("starter")
	elseif not mainOffered and s.playSeconds >= GameData.MAIN_OFFER_AFTER_SECONDS and os.clock() - joined > 600 and s.mainOffers < GameData.OFFER_MAX and not s.passes.all and ready("all") then
		-- only while it is the better deal for this player
		local sum = 0
		for _, key in MAIN.includes do
			sum += if s.passes[key] then 0 else (prices[key] or GameData.storeByKey[key].plan)
		end
		mainOffered = true
		if sum > (prices.all or MAIN.plan) then
			offer("all")
		end
	end
end)
