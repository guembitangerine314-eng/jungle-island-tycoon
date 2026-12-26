-- The Settings panel, opened with the gear beside the coins. Switches, and the list of keys; the server keeps them with the save.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Ui = require(Shared:WaitForChild("UiKit"))
local Quality = require(Shared:WaitForChild("Quality"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateRemote, ActionRemote = Remotes:WaitForChild("State"), Remotes:WaitForChild("Action")
local make, label, paper, chunky, corner, stroke, tween = Ui.make, Ui.label, Ui.paper, Ui.chunky, Ui.corner, Ui.stroke, Ui.tween
local CENTRE = Enum.TextXAlignment.Center

local _, root = Ui.screen("Settings", 6)

----------------------------------------------------------------------------------------------------
-- the gear
----------------------------------------------------------------------------------------------------
local gear = make("TextButton", { Name = "Gear", BackgroundTransparency = 1, Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0) }, root)
local wheel = Ui.pic(gear, "gear", { Name = "Wheel", Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5) })
-- its key, right under it
local gearKey = Ui.keyCap(gear, "P", 22, UDim2.new(0.5, 0, 1, 2))
gearKey.AnchorPoint = Vector2.new(0.5, 0)
gear.MouseEnter:Connect(function()
	tween(wheel, 0.3, { Rotation = 45 }, Enum.EasingStyle.Back)
end)
gear.MouseLeave:Connect(function()
	tween(wheel, 0.3, { Rotation = 0 }, Enum.EasingStyle.Back)
end)
Ui.onLayout(function(m)
	-- in the corner, beside the clocks
	local s = if m.compact then 40 else 46
	gear.Size = UDim2.fromOffset(s, s)
	gearKey.Position = UDim2.new(0.5, 0, 1, if m.compact then -14 else 2) -- a small window has the map right below
	gear.Position = UDim2.new(1, if m.compact then -8 else -14, 0, if m.compact then 4 else 11)
end)

----------------------------------------------------------------------------------------------------
-- the panel
----------------------------------------------------------------------------------------------------
-- `off`: the field of the save that is true when the switch shows Off. `on`: the same for On.
local ROWS = {
	{ off = "musicOff", icon = "note", name = "Music", text = "A quiet tune now and then." },
	{ off = "mouseFree", icon = "mouse", name = "Mouse look", text = "Move the mouse to look around. L turns it on and off." },
	{ off = "sfxOff", icon = "speaker", name = "Sounds", text = "Animals, weather, picking and planting." },
	{ on = "lowGfx", icon = "bolt", name = "Low graphics", text = "If the game feels slow: fewer plants and no shadows." },
	{ off = "auraOff", icon = "star", name = "My glow", text = "The light of your rarest find. Everyone can see it." },
}
local KEYS = {
	{ "L", "Mouse look on or off" }, { "V", "First or third person" }, { "C", "Zoom in, held" }, { "Alt", "Free the mouse, held" }, { "E", "Pick, plant, talk" }, { "F", "Plant best" }, { "R", "Sell extra" },
	{ "Y", "To Camp" }, { "M", "Map" }, { "B", "Index" }, { "G", "Store" }, { "T", "Rewards" }, { "U", "Supplies" }, { "N", "Camps" }, { "Z", "Buy Luck" }, { "X", "Buy Speed" }, { "K", "Rebirth" }, { "P", "Settings" },
}
local ROWS_HEIGHT = #ROWS * 84 + 12
local HEIGHT = ROWS_HEIGHT + 40 + math.ceil(#KEYS / 2) * 36 + 12
local shade = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.OUTLINE, BackgroundTransparency = 0.4, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false }, root)
local panel = paper({ Name = "Panel", Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }, root)
local _, headLine, closeButton = Ui.panelHead(panel, "Settings")
headLine.Text = "Kept with your save."
local body = Ui.scroller(panel, 74, HEIGHT)
Ui.fitPanel(panel, 620, 74 + HEIGHT + 6, body, 74, 6)

local function show(row, on: boolean, slide: boolean)
	row.isOn = on
	local time = if slide then 0.14 else 0
	tween(row.track, time, { BackgroundColor3 = if on then Ui.LEAF else Ui.IDLE })
	tween(row.knob, time, { Position = UDim2.new(0, if on then 54 else 4, 0.5, 0) })
	row.word.Text = if on then "On" else "Off"
	row.word.Position = UDim2.fromOffset(if on then 8 else 40, 0)
end
for i, row in ROWS do
	local y = 8 + (i - 1) * 84
	local tile = Ui.tile(make("Frame", { Size = UDim2.new(1, -36, 0, 76), Position = UDim2.fromOffset(18, y + 4), BackgroundColor3 = Ui.CARD, BorderSizePixel = 0 }, body))
	corner(tile, 12)
	Ui.pic(body, row.icon, { Size = UDim2.fromOffset(62, 62), Position = UDim2.fromOffset(28, y + 10), ZIndex = 2 })
	label({ Size = UDim2.new(1, -230, 0, 28), Position = UDim2.fromOffset(100, y + 13), Font = Ui.TITLE_FONT, TextSize = 23, Text = row.name, ZIndex = 2 }, body)
	label({ Size = UDim2.new(1, -230, 0, 22), Position = UDim2.fromOffset(100, y + 41), TextSize = 15, TextColor3 = Ui.INK_SOFT, Text = row.text, ZIndex = 2 }, body)
	-- the whole row can be pressed
	local press = make("TextButton", { Name = row.off or row.on, Size = UDim2.new(1, 0, 0, 84), Position = UDim2.fromOffset(0, y), BackgroundTransparency = 1, Text = "", ZIndex = 4 }, body)
	row.track = make("Frame", { Size = UDim2.fromOffset(92, 42), Position = UDim2.new(1, -126, 0, y + 21), BackgroundColor3 = Ui.LEAF, BorderSizePixel = 0, ZIndex = 2 }, body)
	corner(row.track, 21)
	stroke(row.track, Ui.OUTLINE, 3)
	row.word = label({ Size = UDim2.new(0, 44, 1, 0), Font = Ui.TITLE_FONT, TextSize = 18, TextColor3 = Color3.new(1, 1, 1), Text = "", TextXAlignment = CENTRE, ZIndex = 2 }, row.track)
	row.knob = make("Frame", { Size = UDim2.fromOffset(34, 34), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Ui.PAPER, BorderSizePixel = 0, ZIndex = 3 }, row.track)
	corner(row.knob, 17)
	show(row, row.off ~= nil, false)
	press.MouseButton1Click:Connect(function()
		Ui.sound:Fire("click")
		show(row, not row.isOn, true) -- at once; the server's next message settles it
		ActionRemote:FireServer("Toggle", row.off or row.on)
	end)
end

-- every key there is
label({ Size = UDim2.new(1, -44, 0, 30), Position = UDim2.fromOffset(24, ROWS_HEIGHT + 4), Font = Ui.TITLE_FONT, TextSize = 23, Text = "Keys" }, body)
for i, k in KEYS do
	local x, y = 24 + (i - 1) % 2 * 290, ROWS_HEIGHT + 40 + (i - 1) // 2 * 36
	local cap = make("Frame", { Size = UDim2.fromOffset(if #k[1] > 1 then 44 else 30, 28), Position = UDim2.fromOffset(x, y), BackgroundColor3 = Ui.PAPER, BorderSizePixel = 0 }, body)
	corner(cap, 7)
	label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 18, TextColor3 = Ui.PANEL, Text = k[1], TextXAlignment = CENTRE }, cap)
	label({ Size = UDim2.fromOffset(230, 28), Position = UDim2.fromOffset(x + 54, y), FontFace = Ui.BODY_HEAVY, TextSize = 17, Text = k[2] }, body)
end

local function setOpen(open: boolean)
	shade.Visible = open
	panel.Visible = open
	Ui.covering("settings", open)
end
game:GetService("UserInputService").InputBegan:Connect(function(input, taken)
	if not taken and input.KeyCode == Enum.KeyCode.P then
		Ui.panel:Fire("settings")
	end
end)
gear.MouseButton1Click:Connect(function()
	Ui.sound:Fire("click")
	Ui.panel:Fire("settings")
end)
closeButton.MouseButton1Click:Connect(function()
	setOpen(false)
end)
shade.MouseButton1Click:Connect(function()
	setOpen(false)
end)
Ui.panel.Event:Connect(function(name: string)
	setOpen(name == "settings" and not panel.Visible)
end)
StateRemote.OnClientEvent:Connect(function(state)
	for _, row in ROWS do
		local on = if row.off then not state[row.off] else state[row.on] == true
		if on ~= row.isOn then
			show(row, on, panel.Visible)
		end
	end
	Quality.hold(state.lowGfx == true)
end)
