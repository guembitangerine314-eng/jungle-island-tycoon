-- The game's look, shared by every screen: colours, fonts and the paper-and-leather building blocks.
local TweenService = game:GetService("TweenService")
local Ui = {}

local rgb = Color3.fromRGB
local PAPER, PAPER_DARK, PAPER_EDGE = rgb(244, 232, 201), rgb(228, 211, 170), rgb(201, 180, 134)
local INK, INK_SOFT = rgb(46, 34, 24), rgb(112, 92, 68)
local LEATHER, LEATHER_DARK = rgb(118, 76, 42), rgb(78, 48, 26)
local LEAF, LEAF_LIP = rgb(64, 160, 70), rgb(36, 104, 46)
local IDLE, IDLE_LIP = rgb(176, 160, 132), rgb(128, 112, 88)
local BRASS, BRASS_DARK = rgb(246, 190, 56), rgb(176, 120, 22)
local STAMP = rgb(196, 62, 44)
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
	return { holder = holder, button = button }
end


-- a ScreenGui whose root frame is scaled so the layout holds on small screens
function Ui.screen(name: string, order: number)
	local gui = make("ScreenGui", { Name = name, ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = order }, game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"))
	local root = make("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	local uiScale = make("UIScale", {}, root)
	local function fit()
		local camera = workspace.CurrentCamera
		local view = if camera then camera.ViewportSize else Vector2.new(1280, 720)
		local s = math.clamp(math.min(view.Y / 820, view.X / 1280), 0.55, 1.15)
		uiScale.Scale = s
		root.Size = UDim2.fromScale(1 / s, 1 / s)
	end
	fit()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	return gui, root
end

-- Only one panel is open at a time, whichever script it lives in: fire the name of the panel that is opening.
Ui.panel = Instance.new("BindableEvent")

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
Ui.TITLE_FONT = TITLE_FONT
Ui.BODY = BODY
Ui.BODY_HEAVY = BODY_HEAVY
Ui.rgb = rgb

return Ui
