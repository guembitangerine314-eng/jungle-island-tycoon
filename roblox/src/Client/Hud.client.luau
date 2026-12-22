-- First-pass HUD: coins, three buttons, messages. It only shows what the server sends and asks the server to act.
-- The real interface (camp-journal look, icons, Index, store) replaces this in week 2.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local GameData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameData"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateRemote = remotes:WaitForChild("State")
local NotifyRemote = remotes:WaitForChild("Notify")
local ActionRemote = remotes:WaitForChild("Action")

local INK = Color3.fromRGB(11, 26, 15)
local PAPER = Color3.fromRGB(251, 242, 210)
local LEAF = Color3.fromRGB(31, 74, 46)
local GOLD = Color3.fromRGB(255, 203, 52)

local gui = Instance.new("ScreenGui")
gui.Name = "Hud"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function commas(n: number): string
	local s = tostring(math.floor(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

local function make(class: string, props, parent: Instance?)
	local inst = Instance.new(class)
	for key, value in props do
		(inst :: any)[key] = value
	end
	inst.Parent = parent
	return inst
end

local function panel(props, parent: Instance)
	local frame = make("Frame", props, parent)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, frame)
	make("UIStroke", { Color = INK, Thickness = 2.5 }, frame)
	return frame
end

local function text(props, parent: Instance)
	props.BackgroundTransparency = 1
	props.Font = props.Font or Enum.Font.FredokaOne
	props.TextColor3 = props.TextColor3 or Color3.new(1, 1, 1)
	return make("TextLabel", props, parent)
end

-- coins, top centre
local coinPanel = panel({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(230, 58), BackgroundColor3 = LEAF }, gui)
local coinLabel = text({ Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(0, 2), TextSize = 28, TextColor3 = GOLD, Text = "0" }, coinPanel)
local incomeLabel = text({ Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 35), TextSize = 15, Text = "+0 every 5 s" }, coinPanel)

-- buttons, left side
local buttonColumn = make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(170, 190), BackgroundTransparency = 1 }, gui)
make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, buttonColumn)
local buttons = {}
local function button(order: number, action: string)
	local b = make("TextButton", { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = LEAF, AutoButtonColor = true, Text = "" }, buttonColumn)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, b)
	make("UIStroke", { Color = INK, Thickness = 2.5 }, b)
	local title = text({ Size = UDim2.new(1, -12, 0, 24), Position = UDim2.fromOffset(6, 4), TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left }, b)
	local sub = text({ Size = UDim2.new(1, -12, 0, 18), Position = UDim2.fromOffset(6, 30), TextSize = 14, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left }, b)
	b.Activated:Connect(function()
		ActionRemote:FireServer(action)
	end)
	buttons[action] = { title = title, sub = sub, button = b }
end
button(1, "BuyLuck")
button(2, "ExpandBeds")
button(3, "Rebirth")

local bagLabel = text({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset(300, 24), TextSize = 18, TextStrokeTransparency = 0, TextStrokeColor3 = INK, Text = "" }, gui)
local saveLabel = text({ AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -8), Size = UDim2.fromOffset(260, 18), TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 0, Text = "" }, gui)

-- messages, under the coins
local toastColumn = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 76), Size = UDim2.fromOffset(420, 200), BackgroundTransparency = 1 }, gui)
make("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, toastColumn)
local toastOrder = 0
local function toast(message: string, tone: string?, seconds: number?)
	toastOrder += 1
	local frame = panel({ LayoutOrder = toastOrder, Size = UDim2.fromOffset(400, 34), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = if tone == "bad" then Color3.fromRGB(120, 40, 34) else LEAF }, toastColumn)
	make("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, frame)
	text({ Size = UDim2.new(1, 0, 0, 20), AutomaticSize = Enum.AutomaticSize.Y, TextSize = 17, TextWrapped = true, RichText = true, Text = message }, frame)
	local children = toastColumn:GetChildren()
	if #children > 5 then
		for _, child in children do
			if child:IsA("Frame") and child ~= frame then
				child:Destroy()
				break
			end
		end
	end
	task.delay(seconds or 3, function()
		frame:Destroy()
	end)
end

-- the find: big for anything rarer than 1 in 100
local banner = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromOffset(560, 170), BackgroundTransparency = 1, Visible = false }, gui)
local bannerTier = text({ Size = UDim2.new(1, 0, 0, 78), TextSize = 68, TextStrokeTransparency = 0, TextStrokeColor3 = INK }, banner)
make("UIStroke", { Color = INK, Thickness = 5 }, bannerTier)
local bannerName = text({ Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(0, 80), TextSize = 28, TextStrokeTransparency = 0, TextStrokeColor3 = INK }, banner)
local bannerOdds = panel({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 120), Size = UDim2.fromOffset(250, 40), BackgroundColor3 = PAPER }, banner)
local bannerOddsText = text({ Size = UDim2.fromScale(1, 1), TextSize = 22, TextColor3 = INK }, bannerOdds)
local bannerToken = 0

local function hex(color: Color3): string
	return "#" .. color:ToHex()
end

local function describe(plantId: string, variantIndex: number?): (string, Color3, string)
	local plant = GameData.plantById[plantId]
	local tier = GameData.TIERS[plant.tier]
	local variant = variantIndex and GameData.VARIANTS[variantIndex]
	local name = plant.name
	if variant then
		name = '<font color="' .. hex(variant.color) .. '">' .. variant.name .. "</font> " .. name
	end
	return name, tier.color, tier.name
end

local function showFind(info)
	local name, tierColor, tierName = describe(info.plant, info.variant)
	local tag = if info.newSpecies then "  New" elseif info.newVariant then "  New variant" else ""
	toast("+1 " .. name .. '  <font color="' .. hex(tierColor) .. '">' .. tierName .. "</font>" .. (if info.oneIn >= 10 then "  1 in " .. commas(info.oneIn) else "") .. tag)
	if info.oneIn < 100 then
		return
	end
	local variant = info.variant and GameData.VARIANTS[info.variant]
	local headline = if variant and variant.mult >= 5 then variant.name else tierName
	bannerTier.Text = headline
	bannerTier.TextColor3 = if variant and variant.mult >= 5 then variant.color else tierColor
	bannerName.RichText = true
	bannerName.Text = name
	bannerOddsText.Text = "1 in " .. commas(info.oneIn)
	banner.Visible = true
	bannerTier.TextSize = 130
	TweenService:Create(bannerTier, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { TextSize = 68 }):Play()
	bannerToken += 1
	local token = bannerToken
	task.delay(2.8, function()
		if token == bannerToken then
			banner.Visible = false
		end
	end)
end

NotifyRemote.OnClientEvent:Connect(function(info)
	if info.kind == "toast" then
		toast(info.text, info.tone)
	elseif info.kind == "find" then
		showFind(info)
	elseif info.kind == "feed" then
		local name, tierColor, tierName = describe(info.plant, info.variant)
		toast(info.who .. " found " .. name .. '  <font color="' .. hex(tierColor) .. '">' .. tierName .. "</font>  1 in " .. commas(info.oneIn), nil, 5)
	elseif info.kind == "offline" then
		local hours, minutes = math.floor(info.seconds / 3600), math.floor(info.seconds % 3600 / 60)
		toast("While you were away (" .. (if hours > 0 then hours .. " h " else "") .. minutes .. " min) your camp earned " .. commas(info.coins) .. " coins." .. (if info.capped then " That is the 12 hour limit." else ""), nil, 6)
	elseif info.kind == "rebirth" then
		toast("Rebirth " .. info.rebirth .. ". Your camp now earns x" .. string.format("%.1f", 1 + GameData.REBIRTH_INCOME * info.rebirth) .. " for good.", nil, 6)
	end
end)

local function setButton(action: string, title: string, cost: number?, coins: number, doneText: string)
	local b = buttons[action]
	b.title.Text = title
	b.sub.Text = if cost then commas(cost) .. " coins" else doneText
	b.button.BackgroundColor3 = if cost and coins >= cost then Color3.fromRGB(63, 168, 51) else LEAF
end

StateRemote.OnClientEvent:Connect(function(state)
	coinLabel.Text = commas(state.coins)
	incomeLabel.Text = "+" .. commas(state.income) .. " every " .. GameData.TICK_SECONDS .. " s"
	setButton("BuyLuck", "Luck x" .. string.format("%.2f", state.luckMult), state.luckCost, state.coins, "Maximum")
	setButton("ExpandBeds", "Beds " .. state.bedCount .. " of " .. GameData.BEDS_MAX, state.bedCost, state.coins, "All open")
	setButton("Rebirth", "Rebirth " .. state.rebirth, state.rebirthCost, state.coins, "Final rebirth")
	bagLabel.Text = "Bag " .. state.bag .. " of " .. state.bagMax .. "   Planted " .. state.beds .. " of " .. state.bedCount
	saveLabel.Text = if state.saving then "" else "Test session: progress is not saved"
end)
