-- The game's look, shared by every screen: colours, fonts and the paper-and-leather building blocks.
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Ui = {}
Ui.sound = Instance.new("BindableEvent") -- fire the name of a sound; Client/Sounds plays it
Ui.shout = Instance.new("BindableEvent") -- (title, text, colour, seconds): a big announcement; Client/Events shows it
Ui.hint = Instance.new("BindableEvent") -- the guide names the button the player needs next; the HUD makes it glow

-- is this player on a touch screen right now? (asked each time: a tablet can get a keyboard)
function Ui.isTouch(): boolean
	local ok, input = pcall(function()
		return UserInputService.PreferredInput
	end)
	if ok then
		return input == Enum.PreferredInput.Touch
	end
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local rgb = Color3.fromRGB
local PAPER, PAPER_DARK, PAPER_EDGE = rgb(244, 232, 201), rgb(228, 211, 170), rgb(201, 180, 134)
local INK, INK_SOFT = rgb(46, 34, 24), rgb(112, 92, 68)
local LEATHER, LEATHER_DARK = rgb(118, 76, 42), rgb(78, 48, 26)
local LEAF, LEAF_LIP = rgb(64, 160, 70), rgb(36, 104, 46)
local IDLE, IDLE_LIP = rgb(176, 160, 132), rgb(128, 112, 88)
local BRASS, BRASS_DARK = rgb(246, 190, 56), rgb(176, 120, 22)
local STAMP = rgb(196, 62, 44)
local SKY, SKY_LIP = rgb(52, 128, 160), rgb(30, 84, 108)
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
	if props.Font then
		base.FontFace = nil -- the two set the same thing, and tables have no order: whichever came last used to win
	end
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
-- puts a camera in a viewport so that the model just fills it, seen from `dir`. `aspect`: the viewport's width / height
function Ui.fitModel(view: Instance, model: Model, dir: Vector3, fov: number, aspect: number)
	local cf, extent = model:GetBoundingBox()
	dir = dir.Unit
	local look = CFrame.lookAt(Vector3.zero, -dir)
	local tall = math.tan(math.rad(fov / 2))
	local far = 0
	for i = 0, 7 do
		local corner_ = Vector3.new(if i % 2 == 0 then -0.5 else 0.5, if i // 2 % 2 == 0 then -0.5 else 0.5, if i // 4 == 0 then -0.5 else 0.5) * extent
		local c = look:VectorToObjectSpace(cf:VectorToWorldSpace(corner_))
		far = math.max(far, math.abs(c.X) / (tall * aspect) + c.Z, math.abs(c.Y) / tall + c.Z)
	end
	local camera = make("Camera", { FieldOfView = fov, CFrame = CFrame.lookAt(cf.Position + dir * far * 1.03, cf.Position) }, view);
	(view :: any).CurrentCamera = camera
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
	button.MouseButton1Click:Connect(function()
		Ui.sound:Fire("click")
	end)
	return { holder = holder, button = button }
end


----------------------------------------------------------------------------------------------------
-- screens. Two layouts: the full one, and a compact one for phones, where the full one would shrink past reading.
----------------------------------------------------------------------------------------------------
-- Studio tests can pretend to be a phone: workspace:SetAttribute("TestView", Vector2.new(812, 375))
local function viewSize(): Vector2
	local test = workspace:GetAttribute("TestView")
	if typeof(test) == "Vector2" then
		return test
	end
	local camera = workspace.CurrentCamera
	return if camera then camera.ViewportSize else Vector2.new(1280, 720)
end
local function metrics()
	local view = viewSize()
	local compact = view.Y < 500
	local s = if compact then math.clamp(view.Y / 480, 0.66, 1.05) else math.clamp(math.min(view.Y / 820, view.X / 1280), 0.6, 1.15)
	return { compact = compact, scale = s, width = view.X / s, height = view.Y / s }
end
local listeners = {}
local function relayout()
	local m = metrics()
	for _, fn in listeners do
		fn(m)
	end
end
-- runs now and again whenever the screen changes size. m: compact, scale, width, height (in the root frame's own units)
function Ui.onLayout(fn)
	table.insert(listeners, fn)
	fn(metrics())
end
workspace:GetAttributeChangedSignal("TestView"):Connect(relayout)
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(relayout)

function Ui.screen(name: string, order: number)
	local gui = make("ScreenGui", { Name = name, ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = order }, game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"))
	local root = make("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	local uiScale = make("UIScale", {}, root)
	Ui.onLayout(function(m)
		uiScale.Scale = m.scale
		root.Size = if workspace:GetAttribute("TestView") then UDim2.fromOffset(m.width, m.height) else UDim2.fromScale(1 / m.scale, 1 / m.scale)
	end)
	return gui, root
end

-- A centred panel of a fixed design size: made smaller to fit the width, and cut in height with its body scrolling.
-- `head`: height of the title bar. `foot`: space kept under the body.
-- Returns a function that changes the design height later.
function Ui.fitPanel(panel: Frame, width: number, height: number, body: ScrollingFrame?, head: number?, foot: number?)
	local scale = make("UIScale", {}, panel)
	local function fit(m)
		local k = math.min(1, (m.width - 16) / width)
		local h = math.min(height, (m.height - 14) / k)
		scale.Scale = k
		panel.Size = UDim2.fromOffset(width, h)
		if body then
			body.Size = UDim2.new(1, 0, 1, -(head or 74) - (foot or 6))
		end
	end
	Ui.onLayout(fit)
	return function(newHeight: number)
		height = newHeight
		fit(metrics())
	end
end
function Ui.scroller(parent: Instance, top: number, canvasHeight: number, z: number?)
	return make("ScrollingFrame", {
		Name = "Body", Position = UDim2.fromOffset(0, top), Size = UDim2.new(1, 0, 1, -top - 6), CanvasSize = UDim2.fromOffset(0, canvasHeight),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, ScrollBarImageColor3 = LEATHER, ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = z or 1,
	}, parent)
end

-- the leather title bar every panel has, with its Close button
function Ui.panelHead(panel: Frame, title: string, z: number?)
	local head = make("Frame", { Name = "Head", Size = UDim2.new(1, 0, 0, 74), BackgroundColor3 = LEATHER, BorderSizePixel = 0, ZIndex = z or 1 }, panel)
	corner(head, 12)
	make("Frame", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14), BackgroundColor3 = LEATHER, BorderSizePixel = 0 }, head)
	label({ Size = UDim2.fromOffset(400, 36), Position = UDim2.fromOffset(22, 8), Font = TITLE_FONT, TextSize = 30, TextColor3 = PAPER, Text = title }, head)
	local sub = label({ Size = UDim2.new(1, -140, 0, 22), Position = UDim2.fromOffset(23, 44), TextSize = 16, TextColor3 = rgb(240, 220, 180), Text = "" }, head)
	local close = chunky(head, UDim2.fromOffset(92, 44), UDim2.new(1, -108, 0, 14), STAMP, rgb(130, 36, 26))
	label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 20, TextColor3 = Color3.new(1, 1, 1), Text = "Close", TextXAlignment = Enum.TextXAlignment.Center }, close.button)
	return head, sub, close.button
end

-- a little key cap, for players with a keyboard
function Ui.keyCap(parent: Instance, letter: string, size: number, position: UDim2)
	local cap = make("Frame", { Name = "Key", Size = UDim2.fromOffset(size, size), Position = position, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.72, BorderSizePixel = 0 }, parent)
	corner(cap, 6)
	label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = math.floor(size * 0.66), TextColor3 = Color3.new(1, 1, 1), Text = letter, TextXAlignment = Enum.TextXAlignment.Center }, cap)
	return cap
end
-- something new on screen: it pops up from nothing
function Ui.popIn(holder: GuiObject)
	local scale = holder:FindFirstChildOfClass("UIScale") or make("UIScale", {}, holder)
	scale.Scale = 0.2
	holder.Visible = true
	tween(scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
end

-- Only one panel is open at a time, whichever script it lives in: fire the name of the panel that is opening.
Ui.panel = Instance.new("BindableEvent")
-- Roblox draws the tool bar over everything of ours and takes the clicks there, so it steps aside while a panel is open.
local covering = {}
Ui.open = covering -- [panel name] = true
function Ui.covering(name: string, open: boolean)
	covering[name] = if open then true else nil
	pcall(function()
		game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, next(covering) == nil)
	end)
end

Ui.make = make
Ui.corner = corner
Ui.stroke = stroke
Ui.tween = tween
Ui.hex = hex
Ui.onPaper = onPaper
Ui.label = label
Ui.paper = paper
Ui.coin = coin
Ui.chunky = chunky
Ui.PAPER = PAPER
Ui.PAPER_DARK = PAPER_DARK
Ui.PAPER_EDGE = PAPER_EDGE
Ui.INK = INK
Ui.INK_SOFT = INK_SOFT
Ui.LEATHER = LEATHER
Ui.LEATHER_DARK = LEATHER_DARK
Ui.LEAF = LEAF
Ui.LEAF_LIP = LEAF_LIP
Ui.IDLE = IDLE
Ui.IDLE_LIP = IDLE_LIP
Ui.BRASS = BRASS
Ui.BRASS_DARK = BRASS_DARK
Ui.STAMP = STAMP
Ui.SKY = SKY
Ui.SKY_LIP = SKY_LIP
Ui.TITLE_FONT = TITLE_FONT
Ui.BODY = BODY
Ui.BODY_HEAVY = BODY_HEAVY
Ui.rgb = rgb

return Ui
