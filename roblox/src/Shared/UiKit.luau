-- The game's look, shared by every screen: bamboo frames, carved signs, jelly buttons, and the icons (Shared/UiArt).
-- Every picture is laid over a plain shape in the same colour, so a device that cannot show the pictures still gets a clean screen.
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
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
local PAPER = rgb(255, 247, 224) -- the colour of words
local INK, INK_SOFT = PAPER, rgb(188, 222, 184)
local PANEL, CARD, PAPER_DARK, PAPER_EDGE = rgb(18, 58, 42), rgb(44, 116, 82), rgb(18, 50, 38), rgb(12, 36, 26)
local LEATHER, LEATHER_DARK = rgb(176, 108, 54), rgb(30, 20, 12)
local LEAF, LEAF_LIP = rgb(98, 212, 44), rgb(152, 240, 98)
local IDLE, IDLE_LIP = rgb(132, 152, 140), rgb(90, 106, 96)
local BRASS, BRASS_DARK = rgb(255, 196, 42), rgb(196, 118, 14)
local STAMP = rgb(255, 82, 66)
local SKY, SKY_LIP = rgb(54, 176, 250), rgb(24, 98, 156)
local OUTLINE = rgb(14, 30, 18)
local TITLE_FONT = Enum.Font.FredokaOne
local BODY = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)
local BODY_HEAVY = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)

----------------------------------------------------------------------------------------------------
-- small builders
----------------------------------------------------------------------------------------------------
local function make(class: string, props, parent: Instance?): any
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
-- tier colours are picked for the 3D world; as words on a dark panel they need to be lighter
local function onPaper(c: Color3): Color3
	local h, s, v = c:ToHSV()
	return Color3.fromHSV(h, math.min(s, 0.62), math.max(v, 0.96))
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
-- words that stand on their own over the world: a dark edge all round
function Ui.edge(text: TextLabel, thickness: number?)
	make("UIStroke", { Color = OUTLINE, Thickness = thickness or 2.5, LineJoinMode = Enum.LineJoinMode.Round }, text)
	return text
end

----------------------------------------------------------------------------------------------------
-- the pictures: one sheet, unpacked once
----------------------------------------------------------------------------------------------------
local art = require(script.Parent:WaitForChild("UiArt"))
local sheet: any = nil -- the whole sheet as image content, or its asset id once it has been uploaded (Tools/UploadArt)
do
	local id = script.Parent.UiArt:GetAttribute("Image")
	if id then
		sheet = Content.fromUri(id)
	else
		local ok, result = pcall(function()
			local text = {}
			for i = 1, art.parts do
				text[i] = (require :: any)(script.Parent:WaitForChild("UiArt" .. i))
			end
			local raw = EncodingService:DecompressBuffer(EncodingService:Base64Decode(buffer.fromstring(table.concat(text))), Enum.CompressionAlgorithm.Zstd)
			local pixels = buffer.create(1024 * 1024 * 4)
			local from = #art.list * 1024 -- the pictures come after their 256 colours each
			for n, name in art.list do
				local place = art.places[name]
				local x0, y0, w, h = place[1], place[2], place[3], place[4]
				local colors = table.create(256)
				for c = 0, 255 do
					colors[c] = buffer.readu32(raw, (n - 1) * 1024 + c * 4)
				end
				for y = 0, h - 1 do
					local to = ((y0 + y) * 1024 + x0) * 4
					for x = 0, w - 1 do
						buffer.writeu32(pixels, to + x * 4, colors[buffer.readu8(raw, from + x)])
					end
					from += w
				end
			end
			local image = AssetService:CreateEditableImage({ Size = Vector2.new(1024, 1024) })
			image:WritePixelsBuffer(Vector2.zero, Vector2.new(1024, 1024), pixels)
			return Content.fromObject(image)
		end)
		if ok then
			sheet = result
		else
			warn("[UiKit] no pictures: " .. tostring(result))
		end
	end
end
Ui.hasArt = sheet ~= nil
-- one picture from the sheet. `scale`: for frames, how large their corners are drawn
local function pic(parent: Instance?, name: string, props, scale: number?): any
	local place = art.places[name]
	local base: any = { Name = "Pic", BackgroundTransparency = 1 }
	if sheet then
		base.ImageContent = sheet
		base.ImageRectOffset, base.ImageRectSize = Vector2.new(place[1], place[2]), Vector2.new(place[3], place[4])
		if place[5] then
			base.ScaleType, base.SliceCenter, base.SliceScale = Enum.ScaleType.Slice, Rect.new(place[5], place[6], place[7], place[8]), scale or 0.5
		end
	end
	for key, value in props or {} do
		base[key] = value
	end
	return make("ImageLabel", base, parent)
end
-- dresses a plain frame in a picture that takes the frame's own BackgroundColor3. `out`: how far it reaches past the frame
local function skin(frame: GuiObject, name: string, scale: number, out: number?, tint: boolean?): any
	if not sheet then
		return nil
	end
	local o = out or 0
	local image = pic(frame, name, { Name = "Skin", Size = UDim2.new(1, o * 2, 1, o * 2), Position = UDim2.fromOffset(-o, -o), ZIndex = 0 }, scale)
	frame.BackgroundTransparency = 1
	if tint ~= false then
		image.ImageColor3 = frame.BackgroundColor3
		frame:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
			image.ImageColor3 = frame.BackgroundColor3
		end)
	end
	return image
end
Ui.pic, Ui.skin = pic, skin
function Ui.tile(frame: GuiObject)
	skin(frame, "tile", 0.62)
	return frame
end
function Ui.well(frame: GuiObject)
	skin(frame, "well", 0.55)
	return frame
end
-- how strongly a dressed frame shows
function Ui.fade(frame: GuiObject, transparency: number)
	local image = frame:FindFirstChild("Skin") :: any
	if image then
		image.ImageTransparency = transparency
	else
		frame.BackgroundTransparency = transparency
	end
end

-- what everything stands on. `kind`: "panel" (a bamboo frame), "small" (the same with thinner poles), "tile", or "pill" (floats over the world)
local function paper(props, parent: Instance?, kind: string?)
	local base = { BackgroundColor3 = PANEL, BorderSizePixel = 0 }
	for key, value in props do
		base[key] = value
	end
	local f = make("Frame", base, parent)
	corner(f, if kind == "pill" then 99 else 14)
	if kind == "pill" then
		local image = skin(f, "pill", 0.5, 0, false)
		if image then
			-- its ends stay half circles whatever its height
			local function round()
				image.SliceScale = math.max(0.2, f.Size.Y.Offset / art.places.pill[4])
			end
			f:GetPropertyChangedSignal("Size"):Connect(round)
			round()
		else
			f.BackgroundTransparency = 0.25
		end
	elseif kind == "tile" then
		f.BackgroundColor3 = CARD
		Ui.tile(f)
	else
		skin(f, "panel", if kind == "small" then 0.495 else 0.667, if kind == "small" then 25 else 34, false)
	end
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
-- the coin
local function coin(parent: Instance, size: number, position: UDim2, anchor: Vector2?)
	size = math.round(size * 1.18)
	local c = pic(parent, "coin", { Name = "Coin", Size = UDim2.fromOffset(size, size), Position = position, AnchorPoint = anchor or Vector2.zero, ZIndex = 2 })
	if not sheet then
		c.BackgroundTransparency, c.BackgroundColor3 = 0, BRASS
		corner(c, size)
		stroke(c, BRASS_DARK, math.max(2, size / 9))
	end
	return c
end
-- a button of coloured jelly: it swells under the pointer and squashes when pressed
local function chunky(parent: Instance, size: UDim2, position: UDim2, face: Color3, lip: Color3)
	local holder = make("Frame", { Size = size, Position = position, BackgroundColor3 = lip, BackgroundTransparency = if sheet then 1 else 0, BorderSizePixel = 0 }, parent)
	corner(holder, 14)
	local button = make("TextButton", { Size = UDim2.new(1, 0, 1, -5), Position = UDim2.new(0.5, 0, 0.5, -2), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = face, BorderSizePixel = 0, AutoButtonColor = false, Text = "" }, holder)
	corner(button, 14)
	local body = skin(button, "button", 0.5)
	local shine = nil
	if body then
		body.Size, body.Position = UDim2.new(1, 4, 1, 9), UDim2.fromOffset(-2, -2)
		shine = pic(button, "gloss", { Name = "Shine", Size = body.Size, Position = body.Position, ZIndex = 0 }, 0.5)
	end
	-- white words on jelly get a dark edge
	button.ChildAdded:Connect(function(child)
		if child:IsA("TextLabel") then
			make("UIStroke", { Color = OUTLINE, Thickness = 2, Transparency = 0.15, LineJoinMode = Enum.LineJoinMode.Round }, child)
		end
	end)
	local swell = make("UIScale", {}, button)
	local down, over = false, false
	local function settle()
		tween(swell, if down then 0.06 else 0.22, { Scale = if down then 0.95 elseif over then 1.035 else 1 }, if down then Enum.EasingStyle.Quad else Enum.EasingStyle.Back)
		if body then
			body.Size, body.Position = UDim2.new(1, 4, 1, if down then 6 else 9), UDim2.fromOffset(-2, if down then 1 else -2)
			shine.Size, shine.Position = body.Size, body.Position
		end
	end
	button.MouseButton1Down:Connect(function()
		down = true
		settle()
	end)
	button.MouseButton1Up:Connect(function()
		down = false
		settle()
	end)
	button.MouseEnter:Connect(function()
		over = not Ui.isTouch()
		settle()
	end)
	button.MouseLeave:Connect(function()
		down, over = false, false
		settle()
	end)
	button.MouseButton1Click:Connect(function()
		Ui.sound:Fire("click")
	end)
	return { holder = holder, button = button }
end
-- a button that is only its picture, with a word under it
function Ui.iconButton(parent: Instance, icon: string, text: string)
	local holder = make("Frame", { Size = UDim2.fromOffset(76, 78), BackgroundTransparency = 1 }, parent)
	corner(holder, 18)
	local button = make("TextButton", { Name = icon, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, holder)
	local image = pic(button, icon, { Size = UDim2.fromScale(0.78, 0.76), Position = UDim2.fromScale(0.5, 0.38), AnchorPoint = Vector2.new(0.5, 0.5), ScaleType = Enum.ScaleType.Fit })
	local word = Ui.edge(label({ Size = UDim2.new(1, 20, 0.28, 0), Position = UDim2.fromScale(0.5, 1), AnchorPoint = Vector2.new(0.5, 1), Font = TITLE_FONT, TextSize = 16, Text = text, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 }, button), 2.5)
	local swell = make("UIScale", {}, image)
	button.MouseEnter:Connect(function()
		if not Ui.isTouch() then
			tween(swell, 0.25, { Scale = 1.14 }, Enum.EasingStyle.Back)
			tween(image, 0.25, { Rotation = -6 }, Enum.EasingStyle.Back)
		end
	end)
	local function rest()
		tween(swell, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		tween(image, 0.25, { Rotation = 0 }, Enum.EasingStyle.Back)
	end
	button.MouseLeave:Connect(rest)
	button.MouseButton1Down:Connect(function()
		tween(swell, 0.06, { Scale = 0.88 })
	end)
	button.MouseButton1Up:Connect(rest)
	button.MouseButton1Click:Connect(function()
		Ui.sound:Fire("click")
	end)
	return { holder = holder, button = button, image = image, word = word }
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
		-- room for the bamboo all round and for the sign on top
		local above = if m.compact then 40 else 60
		local k = math.min(1, (m.width - 72) / width)
		local h = math.min(height, (m.height - above - 26) / k)
		scale.Scale = k
		panel.Position = UDim2.new(0.5, 0, 0.5, (above - 26) / 2)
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

-- the carved sign over every panel, a line under it, and the red button in the corner
function Ui.panelHead(panel: Frame, title: string, z: number?)
	local layer = z or 1
	local head = make("Frame", { Name = "Head", Size = UDim2.new(1, 0, 0, 74), BackgroundTransparency = 1, ZIndex = layer + 1 }, panel)
	local sign = make("Frame", { Name = "Sign", Size = UDim2.fromOffset(190 + #title * 19, 110), Position = UDim2.new(0.5, 0, 0, -17), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = LEATHER, BackgroundTransparency = 1, ZIndex = layer + 1 }, head)
	pic(sign, "plank", { Size = UDim2.fromScale(1, 1), ZIndex = layer + 1 }, 0.907)
	Ui.edge(label({ Size = UDim2.new(1, 0, 0, 62), Position = UDim2.fromOffset(0, 34), Font = TITLE_FONT, TextSize = 38, Text = title, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = layer + 2 }, sign), 3)
	Ui.onLayout(function(m)
		local small = sign:FindFirstChildOfClass("UIScale") or make("UIScale", {}, sign)
		small.Scale = if m.compact then 0.74 else 1
		sign.Position = UDim2.new(0.5, 0, 0, if m.compact then -10 else -17)
	end)
	local sub = label({ Size = UDim2.new(1, -110, 0, 24), Position = UDim2.new(0.5, 0, 0, 42), AnchorPoint = Vector2.new(0.5, 0), TextSize = 16, TextColor3 = INK_SOFT, Text = "", TextXAlignment = Enum.TextXAlignment.Center, ZIndex = layer + 1 }, head)
	local close = chunky(head, UDim2.fromOffset(54, 56), UDim2.new(1, -36, 0, -22), STAMP, rgb(130, 36, 26))
	close.button.Name = "Close"
	close.holder.ZIndex = layer + 3
	label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = 28, Text = "X", TextXAlignment = Enum.TextXAlignment.Center }, close.button)
	return head, sub, close.button
end

-- a little key cap, for players with a keyboard
function Ui.keyCap(parent: Instance, letter: string, size: number, position: UDim2)
	local cap = make("Frame", { Name = "Key", Size = UDim2.fromOffset(size, size), Position = position, BackgroundColor3 = OUTLINE, BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 4 }, parent)
	corner(cap, 6)
	label({ Size = UDim2.fromScale(1, 1), Font = TITLE_FONT, TextSize = math.floor(size * 0.72), TextColor3 = Color3.new(1, 1, 1), Text = letter, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 }, cap)
	local function show()
		cap.Visible = not Ui.isTouch()
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(show)
	show()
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
Ui.PANEL = PANEL
Ui.CARD = CARD
Ui.OUTLINE = OUTLINE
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
