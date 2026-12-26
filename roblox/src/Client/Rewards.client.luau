-- The Rewards panel: six gifts for playing today, seven days of visit rewards, and a box for codes.
-- Every reward is worked out and handed over by the server; this only shows them and asks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local Ui = require(Shared:WaitForChild("UiKit"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateRemote, ActionRemote = Remotes:WaitForChild("State"), Remotes:WaitForChild("Action")
local make, label, paper, chunky, coin, corner, stroke = Ui.make, Ui.label, Ui.paper, Ui.chunky, Ui.coin, Ui.corner, Ui.stroke
local short = GameData.short
local CENTRE = Enum.TextXAlignment.Center
local WHITE = Color3.new(1, 1, 1)
local CARD = Color3.fromRGB(250, 242, 220)

local _, root = Ui.screen("Rewards", 6)
local state, stateAt = nil, 0

local shade = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false }, root)
local panel = paper({ Name = "Panel", Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }, root)
local _, headLine, closeButton = Ui.panelHead(panel, "Rewards")
headLine.Text = "Six gifts for playing, one for every day you visit. New ones each day."
local HEIGHT = 502 + (if GameData.GROUP_ID > 0 then 76 else 0)
local body = Ui.scroller(panel, 74, HEIGHT)
Ui.fitPanel(panel, 900, 74 + HEIGHT + 4, body, 74, 4)

-- a picture of what is inside: coins, a Coin Rush (a coin marked x2) or a plant
local function icon(card: Instance, y: number)
	local c = coin(card, 42, UDim2.new(0.5, 0, 0, y), Vector2.new(0.5, 0))
	local mark = label({ Size = UDim2.fromOffset(60, 26), Position = UDim2.new(0.5, 0, 0, y + 25), AnchorPoint = Vector2.new(0.5, 0), Font = Ui.TITLE_FONT, TextSize = 22, TextColor3 = Ui.STAMP, TextStrokeColor3 = Ui.PAPER, TextStrokeTransparency = 0, Text = "x2", TextXAlignment = CENTRE, ZIndex = 3 }, card)
	local leaf = make("Frame", { Size = UDim2.fromOffset(38, 44), Position = UDim2.new(0.5, 0, 0, y - 1), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Ui.LEAF, BorderSizePixel = 0, Rotation = 18 }, card)
	corner(leaf, 20)
	stroke(leaf, Ui.LEAF_LIP, 3)
	make("Frame", { Size = UDim2.new(0, 3, 0.8, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Ui.LEAF_LIP, BorderSizePixel = 0 }, leaf)
	return function(kind: string)
		c.Visible = kind ~= "plant"
		mark.Visible = kind == "rush"
		leaf.Visible = kind == "plant"
	end
end
local function heading(text: string, y: number)
	return label({ Size = UDim2.fromOffset(600, 26), Position = UDim2.fromOffset(20, y), Font = Ui.TITLE_FONT, TextSize = 21, Text = text }, body)
end

----------------------------------------------------------------------------------------------------
-- playtime gifts
----------------------------------------------------------------------------------------------------
heading("Today's gifts", 8)
local giftCards = {}
for i, gift in GameData.GIFTS do
	local card = make("Frame", { Name = "Gift" .. i, Size = UDim2.fromOffset(137, 164), Position = UDim2.fromOffset(18 + (i - 1) * 145, 38), BackgroundColor3 = CARD, BorderSizePixel = 0 }, body)
	corner(card, 10)
	local edge = stroke(card, Ui.PAPER_EDGE, 2)
	label({ Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 6), FontFace = Ui.BODY_HEAVY, TextSize = 15, TextColor3 = Ui.INK_SOFT, Text = gift.minutes .. " min", TextXAlignment = CENTRE }, card)
	local picture = icon(card, 32)
	local what = label({ Size = UDim2.new(1, -8, 0, 36), Position = UDim2.fromOffset(4, 80), FontFace = Ui.BODY_HEAVY, TextSize = 14, TextWrapped = true, Text = "", TextXAlignment = CENTRE }, card)
	local status = label({ Size = UDim2.new(1, -8, 0, 36), Position = UDim2.fromOffset(4, 120), Font = Ui.TITLE_FONT, TextSize = 18, TextColor3 = Ui.INK_SOFT, Text = "", TextXAlignment = CENTRE }, card)
	local take = chunky(card, UDim2.new(1, -14, 0, 42), UDim2.fromOffset(7, 116), Ui.LEAF, Ui.LEAF_LIP)
	take.button.Name = "Take"
	label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 19, TextColor3 = WHITE, Text = "Take", TextXAlignment = CENTRE }, take.button)
	take.button.MouseButton1Click:Connect(function()
		ActionRemote:FireServer("TakeGift")
	end)
	giftCards[i] = { card = card, edge = edge, picture = picture, what = what, status = status, take = take.holder }
end

----------------------------------------------------------------------------------------------------
-- seven days
----------------------------------------------------------------------------------------------------
local dayHeading = heading("Daily visit", 212)
local dayCards = {}
for i = 1, #GameData.DAILY do
	local card = make("Frame", { Name = "Day" .. i, Size = UDim2.fromOffset(117, 164), Position = UDim2.fromOffset(18 + (i - 1) * 124.5, 242), BackgroundColor3 = CARD, BorderSizePixel = 0 }, body)
	corner(card, 10)
	local edge = stroke(card, Ui.PAPER_EDGE, 2)
	label({ Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 6), FontFace = Ui.BODY_HEAVY, TextSize = 15, TextColor3 = Ui.INK_SOFT, Text = "Day " .. i, TextXAlignment = CENTRE }, card)
	local picture = icon(card, 32)
	local what = label({ Size = UDim2.new(1, -8, 0, 36), Position = UDim2.fromOffset(4, 80), FontFace = Ui.BODY_HEAVY, TextSize = 14, TextWrapped = true, Text = "", TextXAlignment = CENTRE }, card)
	local status = label({ Size = UDim2.new(1, -8, 0, 36), Position = UDim2.fromOffset(4, 120), Font = Ui.TITLE_FONT, TextSize = 18, TextColor3 = Ui.STAMP, Text = "Taken", TextXAlignment = CENTRE }, card)
	local take = chunky(card, UDim2.new(1, -14, 0, 42), UDim2.fromOffset(7, 116), Ui.LEAF, Ui.LEAF_LIP)
	take.button.Name = "Take"
	label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 19, TextColor3 = WHITE, Text = "Take", TextXAlignment = CENTRE }, take.button)
	take.button.MouseButton1Click:Connect(function()
		ActionRemote:FireServer("ClaimDaily")
	end)
	dayCards[i] = { card = card, edge = edge, picture = picture, what = what, status = status, take = take.holder }
end

----------------------------------------------------------------------------------------------------
-- codes
----------------------------------------------------------------------------------------------------
local codeRow = make("Frame", { Name = "Codes", Size = UDim2.new(1, -36, 0, 66), Position = UDim2.fromOffset(18, 422), BackgroundColor3 = Ui.PAPER_DARK, BorderSizePixel = 0 }, body)
corner(codeRow, 10)
label({ Size = UDim2.fromOffset(80, 66), Position = UDim2.fromOffset(16, 0), Font = Ui.TITLE_FONT, TextSize = 21, Text = "Code" }, codeRow)
local box = make("TextBox", {
	Name = "Box", Size = UDim2.new(1, -260, 0, 44), Position = UDim2.fromOffset(92, 11), BackgroundColor3 = CARD, BorderSizePixel = 0, FontFace = Ui.BODY_HEAVY, TextSize = 18, TextColor3 = Ui.INK,
	PlaceholderText = "Type a code from our videos and posts", PlaceholderColor3 = Ui.INK_SOFT, Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
}, codeRow)
corner(box, 8)
stroke(box, Ui.PAPER_EDGE, 2)
make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 8) }, box)
local use = chunky(codeRow, UDim2.fromOffset(140, 48), UDim2.new(1, -152, 0, 9), Ui.LEAF, Ui.LEAF_LIP)
use.button.Name = "Use"
label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 19, TextColor3 = WHITE, Text = "Use code", TextXAlignment = CENTRE }, use.button)
local function send()
	if #box.Text > 0 then
		ActionRemote:FireServer("Code", box.Text)
		box.Text = ""
	end
end
use.button.MouseButton1Click:Connect(send)
box.FocusLost:Connect(function(enter)
	if enter then
		send()
	end
end)

-- the gift for joining the group, once the game has one
local groupTake, groupWord = nil, nil
if GameData.GROUP_ID > 0 then
	local row = make("Frame", { Name = "Group", Size = UDim2.new(1, -36, 0, 66), Position = UDim2.fromOffset(18, 498), BackgroundColor3 = Ui.PAPER_DARK, BorderSizePixel = 0 }, body)
	corner(row, 10)
	label({ Size = UDim2.new(1, -200, 1, 0), Position = UDim2.fromOffset(16, 0), Font = Ui.TITLE_FONT, TextSize = 19, Text = "Join our group: " .. GameData.GROUP_GIFT.rushes .. " Coin Rushes for you" }, row)
	groupTake = chunky(row, UDim2.fromOffset(140, 48), UDim2.new(1, -152, 0, 9), Ui.LEAF, Ui.LEAF_LIP)
	groupTake.button.Name = "GroupGift"
	groupWord = label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 19, TextColor3 = WHITE, Text = "Take", TextXAlignment = CENTRE }, groupTake.button)
	groupTake.button.MouseButton1Click:Connect(function()
		ActionRemote:FireServer("TakeGroupGift")
	end)
end

----------------------------------------------------------------------------------------------------
local function contents(r): (string, string)
	if r.coins then
		return "coins", short(r.coins) .. " coins"
	elseif r.rushes then
		return "rush", r.rushes .. (if r.rushes == 1 then " Coin Rush" else " Coin Rushes")
	end
	return "plant", r.text
end
local function dress(c, kind: string, text: string, ready: boolean, over: boolean)
	c.picture(kind)
	c.what.Text = text
	c.take.Visible = ready
	c.card.BackgroundTransparency = if over then 0.45 else 0
	c.edge.Color = if ready then Ui.LEAF_LIP else Ui.PAPER_EDGE
	c.edge.Thickness = if ready then 4 else 2
end
local function refresh()
	if not state then
		return
	end
	local gone = os.clock() - stateAt
	local nextUp = true
	for i, c in giftCards do
		local g = state.gifts[i]
		local wait = math.max(0, math.ceil(g.wait - gone))
		local ready = not g.taken and wait <= 0
		local kind, text = contents(g)
		dress(c, kind, text, ready and nextUp, g.taken)
		c.status.Text = if g.taken then "Taken" elseif ready then "Ready" else string.format("%d:%02d", wait // 60, wait % 60)
		c.status.TextColor3 = if g.taken then Ui.STAMP elseif ready then Ui.LEAF_LIP else Ui.INK_SOFT
		if not g.taken then
			nextUp = false
		end
	end
	if groupTake then
		groupWord.Text = if state.groupGift then "Taken" else "Take"
		groupTake.button.BackgroundColor3 = if state.groupGift then Ui.IDLE else Ui.LEAF
		groupTake.holder.BackgroundColor3 = if state.groupGift then Ui.IDLE_LIP else Ui.LEAF_LIP
	end
	local daily = state.daily
	local hours, minutes = math.floor(daily.wait / 3600), math.floor(daily.wait % 3600 / 60)
	dayHeading.Text = "Daily visit" .. (if daily.canClaim then "" else ".  Next in " .. hours .. " h " .. minutes .. " min")
	for i, c in dayCards do
		local taken = i < daily.day or (i == daily.day and not daily.canClaim)
		local kind, text = contents(daily.rewards[i])
		dress(c, kind, text, i == daily.day and daily.canClaim, taken)
		c.status.Visible = taken
	end
end
local function setOpen(open: boolean)
	shade.Visible = open
	panel.Visible = open
	Ui.covering("rewards", open)
	if open then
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
Ui.panel.Event:Connect(function(name: string)
	setOpen(name == "rewards" and not panel.Visible)
end)
StateRemote.OnClientEvent:Connect(function(s)
	state, stateAt = s, os.clock()
	if panel.Visible then
		refresh()
	end
end)
task.spawn(function()
	while true do
		task.wait(1)
		if panel.Visible then
			refresh()
		end
	end
end)
