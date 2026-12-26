-- The Camps panel: friends and what they add, everyone on this server, how their camp is doing, a button to go and look, and one Like a day each.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local Ui = require(Shared:WaitForChild("UiKit"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateRemote, ActionRemote = Remotes:WaitForChild("State"), Remotes:WaitForChild("Action")

local make, label, paper, chunky, corner, stroke = Ui.make, Ui.label, Ui.paper, Ui.chunky, Ui.corner, Ui.stroke
local short = GameData.short
local CENTRE, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local WHITE = Color3.new(1, 1, 1)
local me = Players.LocalPlayer
local ROW = 66
local TOP = 76 -- the friends strip above the rows

local _, root = Ui.screen("Camps", 6)
local shade = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.OUTLINE, BackgroundTransparency = 0.4, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false }, root)
local panel = paper({ Name = "Panel", Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }, root)
local _, headLine, closeButton = Ui.panelHead(panel, "Camps")
headLine.Text = "Visit a camp and Like it, once a day each. The present is " .. GameData.storeByKey.gift.rushes .. " Coin Rushes for them, bought with Robux."
local body = Ui.scroller(panel, 74, 0)
local setHeight = Ui.fitPanel(panel, 800, 74 + TOP + 8 * ROW + 22, body, 74, 4)

----------------------------------------------------------------------------------------------------
-- friends: each one on this server adds to your camp's income
----------------------------------------------------------------------------------------------------
local strip = make("Frame", { Name = "Friends", Size = UDim2.new(1, -32, 0, 62), Position = UDim2.fromOffset(16, 12), BackgroundColor3 = Ui.PAPER_DARK, BorderSizePixel = 0 }, body)
corner(strip, 11)
Ui.tile(strip)
Ui.pic(strip, "friends", { Size = UDim2.fromOffset(62, 62), Position = UDim2.fromOffset(6, -2), ZIndex = 2 })
local friendsLine = label({ Size = UDim2.new(1, -290, 0, 26), Position = UDim2.fromOffset(76, 7), Font = Ui.TITLE_FONT, TextSize = 20, Text = "" }, strip)
label({ Size = UDim2.new(1, -270, 0, 20), Position = UDim2.fromOffset(76, 34), TextSize = 14, TextColor3 = Ui.INK_SOFT, Text = "Every friend here adds " .. math.round(GameData.FRIEND_INCOME * 100) .. "% to your camp's income, up to " .. math.round(GameData.FRIEND_INCOME * GameData.FRIEND_MAX * 100) .. "%." }, strip)
local invite = chunky(strip, UDim2.fromOffset(180, 48), UDim2.new(1, -190, 0, 7), Ui.LEAF, Ui.LEAF_LIP)
invite.button.Name = "Invite"
label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 19, TextColor3 = WHITE, Text = "Invite friends", TextXAlignment = CENTRE }, invite.button)
invite.button.MouseButton1Click:Connect(function()
	-- Roblox shows its own invite window; not every account may send invites
	pcall(function()
		if SocialService:CanSendGameInviteAsync(me) then
			SocialService:PromptGameInvite(me)
		end
	end)
end)
local friendsHere = 0
local giftsOn = false

local liked = {}
local rows = {} -- [Player] = its row

local function build(other: Player)
	local card = make("Frame", { Name = other.Name, Size = UDim2.new(1, -32, 0, ROW - 8), BackgroundColor3 = if other == me then Ui.PAPER_DARK else Ui.CARD, BorderSizePixel = 0 }, body)
	corner(card, 11)
	Ui.tile(card)
	local face = make("ImageLabel", { Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(8, 7), BackgroundColor3 = Ui.PAPER_EDGE, BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. other.UserId .. "&w=48&h=48" }, card)
	corner(face, 22)
	label({ Size = UDim2.fromOffset(210, 24), Position = UDim2.fromOffset(62, 7), Font = Ui.TITLE_FONT, TextSize = 20, Text = other.DisplayName, RichText = false, TextTruncate = Enum.TextTruncate.AtEnd }, card)
	local row = { card = card }
	row.friend = label({ Size = UDim2.fromOffset(60, 18), Position = UDim2.fromOffset(212, 31), FontFace = Ui.BODY_HEAVY, TextSize = 13, TextColor3 = Ui.LEAF_LIP, Text = "Friend", TextXAlignment = RIGHT, Visible = false }, card)
	if other ~= me then
		task.spawn(function()
			local ok, yes = pcall(function()
				return me:IsFriendsWithAsync(other.UserId)
			end)
			row.friend.Visible = ok and yes
		end)
	end
	row.title = label({ Size = UDim2.fromOffset(150, 18), Position = UDim2.fromOffset(62, 31), TextSize = 14, TextColor3 = Ui.INK_SOFT, Text = "" }, card)
	row.income = label({ Size = UDim2.fromOffset(150, 22), Position = UDim2.fromOffset(276, 8), FontFace = Ui.BODY_HEAVY, TextSize = 16, TextXAlignment = RIGHT, Text = "" }, card)
	row.rebirths = label({ Size = UDim2.fromOffset(150, 18), Position = UDim2.fromOffset(276, 31), TextSize = 14, TextColor3 = Ui.INK_SOFT, TextXAlignment = RIGHT, Text = "" }, card)
	row.likes = label({ Size = UDim2.fromOffset(74, 24), Position = UDim2.fromOffset(430, 17), FontFace = Ui.BODY_HEAVY, TextSize = 16, TextXAlignment = CENTRE, Text = "" }, card)
	if other == me then
		label({ Size = UDim2.fromOffset(206, 24), Position = UDim2.new(1, -216, 0, 17), TextSize = 16, TextColor3 = Ui.INK_SOFT, TextXAlignment = CENTRE, Text = "Your camp" }, card)
	else
		local visit = chunky(card, UDim2.fromOffset(98, 44), UDim2.new(1, -216, 0, 7), Ui.LEATHER, Ui.LEATHER_DARK)
		label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 19, TextColor3 = Ui.PAPER, Text = "Visit", TextXAlignment = CENTRE }, visit.button)
		visit.button.Name = "Visit"
		-- a present, paid in Robux: never in a player's first five minutes
		row.gift = chunky(card, UDim2.fromOffset(46, 44), UDim2.new(1, -266, 0, 7), Ui.SKY, Ui.SKY_LIP)
		row.gift.button.Name = "Gift"
		row.gift.holder.Visible = false
		Ui.pic(row.gift.button, "gift", { Size = UDim2.fromOffset(40, 40), Position = UDim2.fromScale(0.5, 0.45), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 2 })
		row.gift.button.MouseButton1Click:Connect(function()
			ActionRemote:FireServer("Buy", "gift", other.UserId)
		end)
		row.like = chunky(card, UDim2.fromOffset(98, 44), UDim2.new(1, -110, 0, 7), Ui.LEAF, Ui.LEAF_LIP)
		row.likeText = label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 19, TextColor3 = WHITE, Text = "Like", TextXAlignment = CENTRE }, row.like.button)
		row.like.button.Name = "Like"
		visit.button.MouseButton1Click:Connect(function()
			ActionRemote:FireServer("Visit", other.UserId)
			shade.Visible = false
			panel.Visible = false
		end)
		row.like.button.MouseButton1Click:Connect(function()
			ActionRemote:FireServer("LikeCamp", other.UserId)
		end)
	end
	return row
end

local function refresh()
	for other, row in rows do
		if other.Parent ~= Players then
			row.card:Destroy()
			rows[other] = nil
		end
	end
	local list = Players:GetPlayers()
	table.sort(list, function(a, b)
		local x, y = a:GetAttribute("Income") or 0, b:GetAttribute("Income") or 0
		return if x == y then a.UserId < b.UserId else x > y
	end)
	for i, other in list do
		local row = rows[other] or build(other)
		rows[other] = row
		row.card.Position = UDim2.fromOffset(16, 12 + TOP + (i - 1) * ROW)
		row.title.Text = other:GetAttribute("Title") or ""
		row.income.Text = short(other:GetAttribute("Income") or 0) .. " / " .. GameData.TICK_SECONDS .. " s"
		local rebirths, likes = other:GetAttribute("Rebirths") or 0, other:GetAttribute("Likes") or 0
		row.rebirths.Text = rebirths .. (if rebirths == 1 then " rebirth" else " rebirths")
		row.likes.Text = short(likes) .. (if likes == 1 then " Like" else " Likes")
		if row.gift then
			row.gift.holder.Visible = giftsOn
		end
		if row.like then
			local done = liked[tostring(other.UserId)] == true
			row.likeText.Text = if done then "Liked" else "Like"
			row.like.button.BackgroundColor3 = if done then Ui.IDLE else Ui.LEAF
			row.like.holder.BackgroundColor3 = if done then Ui.IDLE_LIP else Ui.LEAF_LIP
		end
	end
	body.CanvasSize = UDim2.fromOffset(0, 16 + TOP + #list * ROW)
	setHeight(74 + TOP + #list * ROW + 22)
	friendsLine.Text = if friendsHere == 0 then "No friends on this server yet" else friendsHere .. (if friendsHere == 1 then " friend" else " friends") .. " here: +" .. math.round((GameData.friendMult(friendsHere) - 1) * 100) .. "% income"
end

local function setOpen(open: boolean)
	shade.Visible = open
	panel.Visible = open
	Ui.covering("camps", open)
	if open then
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
	setOpen(name == "camps" and not panel.Visible)
end)
StateRemote.OnClientEvent:Connect(function(state)
	liked = state.liked or {}
	friendsHere = state.friends or 0
	giftsOn = state.playSeconds >= GameData.OFFER_AFTER_SECONDS and (GameData.storeByKey.gift.id > 0 or game:GetService("RunService"):IsStudio())
	if panel.Visible then
		refresh()
	end
end)
Players.PlayerRemoving:Connect(function()
	task.defer(function()
		if panel.Visible then
			refresh()
		end
	end)
end)
