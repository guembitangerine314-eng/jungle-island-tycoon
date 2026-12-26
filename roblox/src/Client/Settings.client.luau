-- The Settings panel, opened with the gear beside the coins. Four switches; the server keeps them with the save.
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
local gear = chunky(root, UDim2.fromOffset(50, 50), UDim2.new(), Ui.LEATHER, Ui.LEATHER_DARK)
gear.button.Name = "Gear"
local wheel = make("Frame", { Name = "Wheel", BackgroundTransparency = 1, Size = UDim2.fromScale(0.64, 0.64), Position = UDim2.fromScale(0.5, 0.53), AnchorPoint = Vector2.new(0.5, 0.5), SizeConstraint = Enum.SizeConstraint.RelativeYY }, gear.button)
for i = 0, 3 do
	local tooth = make("Frame", { Size = UDim2.fromScale(0.25, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = i * 45, BackgroundColor3 = Ui.PAPER, BorderSizePixel = 0 }, wheel)
	corner(tooth, 2)
end
local disc = make("Frame", { Size = UDim2.fromScale(0.72, 0.72), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Ui.PAPER, BorderSizePixel = 0 }, wheel)
corner(disc, 40)
local hole = make("Frame", { Size = UDim2.fromScale(0.3, 0.3), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Ui.LEATHER, BorderSizePixel = 0 }, wheel)
corner(hole, 40)
Ui.onLayout(function(m)
	-- left of the coins
	local s = if m.compact then 44 else 50
	gear.holder.Size = UDim2.fromOffset(s, s)
	gear.holder.Position = UDim2.new(0.5, if m.compact then -106 - 8 - s else -150 - 12 - s, 0, if m.compact then 14 else 28)
end)

----------------------------------------------------------------------------------------------------
-- the panel
----------------------------------------------------------------------------------------------------
-- `off`: the field of the save that is true when the switch shows Off. `on`: the same for On.
local ROWS = {
	{ off = "musicOff", name = "Music", text = "A quiet tune now and then." },
	{ off = "sfxOff", name = "Sounds", text = "Animals, weather, picking and planting." },
	{ on = "lowGfx", name = "Low graphics", text = "If the game feels slow: fewer plants and no shadows." },
	{ off = "auraOff", name = "My glow", text = "The light of your rarest find. Everyone can see it." },
}
local HEIGHT = #ROWS * 84 + 12
local shade = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false }, root)
local panel = paper({ Name = "Panel", Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }, root)
local _, headLine, closeButton = Ui.panelHead(panel, "Settings")
headLine.Text = "Kept with your save."
local body = Ui.scroller(panel, 74, HEIGHT)
Ui.fitPanel(panel, 580, 74 + HEIGHT + 6, body, 74, 6)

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
	if i > 1 then
		make("Frame", { Size = UDim2.new(1, -44, 0, 2), Position = UDim2.fromOffset(22, y - 1), BackgroundColor3 = Ui.PAPER_EDGE, BorderSizePixel = 0 }, body)
	end
	label({ Size = UDim2.new(1, -160, 0, 28), Position = UDim2.fromOffset(24, y + 14), Font = Ui.TITLE_FONT, TextSize = 23, Text = row.name }, body)
	label({ Size = UDim2.new(1, -160, 0, 22), Position = UDim2.fromOffset(24, y + 43), TextSize = 16, TextColor3 = Ui.INK_SOFT, Text = row.text }, body)
	-- the whole row can be pressed
	local press = make("TextButton", { Name = row.off or row.on, Size = UDim2.new(1, 0, 0, 84), Position = UDim2.fromOffset(0, y), BackgroundTransparency = 1, Text = "", ZIndex = 4 }, body)
	row.track = make("Frame", { Size = UDim2.fromOffset(92, 42), Position = UDim2.new(1, -120, 0, y + 21), BackgroundColor3 = Ui.LEAF, BorderSizePixel = 0 }, body)
	corner(row.track, 21)
	stroke(row.track, Ui.LEATHER_DARK, 2)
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

local function setOpen(open: boolean)
	shade.Visible = open
	panel.Visible = open
	Ui.covering("settings", open)
end
gear.button.MouseButton1Click:Connect(function()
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
