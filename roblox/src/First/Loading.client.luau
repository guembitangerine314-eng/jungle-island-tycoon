-- The first thing a player sees: the game's name over the island at dusk, framed by jungle leaves, while the world is put together.
-- A first-time player then gets the short opening (Shared/Intro); everyone else swoops straight down to their camp.
-- It never stays longer than LONGEST, whatever goes wrong.
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local LONGEST = 45

local rgb = Color3.fromRGB
local player = game:GetService("Players").LocalPlayer
local function make(class: string, props, parent: Instance?): any
	local inst = Instance.new(class)
	for key, value in props do
		(inst :: any)[key] = value
	end
	inst.Parent = parent
	return inst
end
local function tween(what: Instance, seconds: number, goal, style: Enum.EasingStyle?, way: Enum.EasingDirection?, wait: number?)
	local t = TweenService:Create(what, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, way or Enum.EasingDirection.Out, 0, false, wait or 0), goal)
	t:Play()
	return t
end
local screen = make("ScreenGui", { Name = "Loading", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))
local back = make("CanvasGroup", { Name = "Back", Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(16, 52, 46), BorderSizePixel = 0 }, screen)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(255, 196, 120)), ColorSequenceKeypoint.new(0.45, rgb(150, 190, 130)), ColorSequenceKeypoint.new(1, rgb(90, 140, 90)) }) }, back)
ReplicatedFirst:RemoveDefaultLoadingScreen()
local root = make("Frame", { Name = "Front", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, screen)

----------------------------------------------------------------------------------------------------
-- pictures made here, so nothing has to be downloaded. Any of them may fail: the plain shapes under them still look right
----------------------------------------------------------------------------------------------------
local function picture(width: number, height: number, fill: (buffer) -> ()): any
	local ok, content = pcall(function()
		local image = AssetService:CreateEditableImage({ Size = Vector2.new(width, height) })
		local pixels = buffer.create(width * height * 4)
		fill(pixels)
		image:WritePixelsBuffer(Vector2.zero, Vector2.new(width, height), pixels)
		return Content.fromObject(image)
	end)
	return if ok then content else nil
end
-- one leaflet: pointed at both ends, a pale rib down the middle, darker below it. White, so that each can be tinted.
local LW, LH = 192, 48
local leafImage = picture(LW, LH, function(pixels)
	for x = 0, LW - 1 do
		local u = (x + 0.5) / LW
		local half = (math.sin(math.pi * u ^ 0.72) ^ 0.9) * (LH / 2 - 1.5)
		for y = 0, LH - 1 do
			local v = y + 0.5 - LH / 2
			local a = math.clamp(half - math.abs(v) + 0.5, 0, 1)
			local shade = (if v < 0 then 1 else 0.8) - 0.1 * math.abs(v) / (LH / 2)
			-- side veins, and the rib
			if (x + math.abs(v) * 1.5) % 15 < 1.6 then
				shade -= 0.06
			end
			if math.abs(v) < 1.4 then
				shade = 1.12
			end
			local c = math.clamp(math.floor(shade * 226), 0, 255)
			buffer.writeu32(pixels, (y * LW + x) * 4, bit32.bor(c, bit32.lshift(c, 8), bit32.lshift(c, 16), bit32.lshift(math.floor(a * 255), 24)))
		end
	end
end)
-- a round glow
local glowImage = picture(64, 64, function(pixels)
	for y = 0, 63 do
		for x = 0, 63 do
			local r = math.sqrt((x - 31.5) ^ 2 + (y - 31.5) ^ 2) / 32
			local a = math.clamp(1 - r, 0, 1) ^ 2
			buffer.writeu32(pixels, (y * 64 + x) * 4, bit32.bor(0xFFFFFF, bit32.lshift(math.floor(a * 255), 24)))
		end
	end
end)
do
	local artModule = script:FindFirstChild("LoadingArt") or ReplicatedFirst:FindFirstChild("LoadingArt")
	local ok, art = pcall(function()
		return (require :: any)(artModule)
	end)
	local view = ok and picture(art.width, art.height, function(pixels)
		local raw = EncodingService:DecompressBuffer(EncodingService:Base64Decode(buffer.fromstring(art.data)), Enum.CompressionAlgorithm.Zstd)
		local w, h = art.width, art.height
		for plane = 0, 2 do
			for y = 0, h - 1 do
				local v = 0
				for x = 0, w - 1 do
					v = (v + buffer.readu8(raw, plane * w * h + y * w + x)) % 256
					buffer.writeu8(pixels, (y * w + x) * 4 + plane, v)
				end
			end
		end
		for i = 0, w * h - 1 do
			buffer.writeu8(pixels, i * 4 + 3, 255)
		end
	end)
	if view then
		local island = make("ImageLabel", { Name = "Island", Size = UDim2.fromScale(1.12, 1.12), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ImageContent = view, ScaleType = Enum.ScaleType.Crop }, back)
		-- it drifts, very slowly
		tween(island, 30, { Size = UDim2.fromScale(1.32, 1.32) }, Enum.EasingStyle.Linear)
	end
	if glowImage then
		make("ImageLabel", { Name = "Sun", Size = UDim2.fromScale(1.5, 1.5), Position = UDim2.fromScale(0.5, 0.4), AnchorPoint = Vector2.new(0.5, 0.5), SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundTransparency = 1, ImageContent = glowImage, ImageColor3 = rgb(255, 214, 130), ImageTransparency = 0.35, ZIndex = 2 }, back)
	end
end

-- everything is drawn for a screen 900 high and scaled to the real one, whenever its size becomes known or changes
local scales = {}
local closing = false
local function resize()
	local size = screen.AbsoluteSize
	local k = math.clamp(math.min(size.Y / 900, size.X / 1400), 0.3, 1.6)
	for _, s in scales do
		s.Scale = k
	end
end
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if not closing then
		resize()
	end
end)
local function scaled(frame: Instance)
	local s = make("UIScale", {}, frame)
	table.insert(scales, s)
	return s
end

----------------------------------------------------------------------------------------------------
-- palm fronds round the edge
----------------------------------------------------------------------------------------------------
local fronds = {}
local function frond(at: UDim2, turn: number, length: number, bend: number, dark: Color3, light: Color3, layer: number, away: Vector2)
	local holder = make("Frame", { Position = at, Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Rotation = turn, ZIndex = layer }, root)
	scaled(holder)
	local n = 15
	local x, y, a = 0, 0, 0
	for i = 1, n do
		local t = i / n
		a += math.rad(bend) / n
		x += math.sin(a) * length / n
		y -= math.cos(a) * length / n
		-- the stem
		make("Frame", { Position = UDim2.fromOffset(x, y), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(length * 0.018 * (1.25 - t), length / n + 3), Rotation = math.deg(a), BackgroundColor3 = dark:Lerp(Color3.new(), 0.25), BorderSizePixel = 0, ZIndex = layer }, holder)
		local reach = length * 0.44 * math.sin(math.pi * (0.14 + 0.8 * t)) ^ 0.75
		for _, side in { -1, 1 } do
			local dir = a + side * math.rad(64 - 34 * t)
			local dx, dy = math.sin(dir), -math.cos(dir)
			local props: any = {
				Position = UDim2.fromOffset(x + dx * reach * 0.47, y + dy * reach * 0.47), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(reach, length * (if leafImage then 0.095 else 0.05)),
				Rotation = math.deg(math.atan2(dy, dx)), ZIndex = layer,
			}
			local tint = (if side < 0 then dark else light):Lerp(rgb(228, 240, 130), t * 0.2)
			if leafImage then
				props.BackgroundTransparency, props.ImageContent, props.ImageColor3 = 1, leafImage, tint
				make("ImageLabel", props, holder)
			else
				props.BackgroundColor3, props.BorderSizePixel = tint, 0
				make("UICorner", { CornerRadius = UDim.new(1, 0) }, make("Frame", props, holder))
			end
		end
	end
	table.insert(fronds, { holder = holder, turn = turn, seed = #fronds * 1.7, away = away, at = at, layer = layer })
end
local D1, L1, D2, L2 = rgb(8, 50, 38), rgb(14, 68, 46), rgb(24, 112, 54), rgb(70, 170, 66)
-- behind: dark, against the light
frond(UDim2.fromScale(0.08, 1.12), 10, 520, 26, D1, L1, 2, Vector2.new(-0.3, 0.6))
frond(UDim2.fromScale(0.26, 1.16), -4, 380, -30, D1, L1, 2, Vector2.new(-0.1, 0.7))
frond(UDim2.fromScale(0.74, 1.16), 4, 380, 30, D1, L1, 2, Vector2.new(0.1, 0.7))
frond(UDim2.fromScale(0.92, 1.12), -10, 520, -26, D1, L1, 2, Vector2.new(0.3, 0.6))
-- in front, reaching in from the corners
frond(UDim2.fromScale(-0.05, -0.08), 114, 520, -26, D2, L2, 8, Vector2.new(-0.5, -0.35))
frond(UDim2.fromScale(0.1, -0.14), 146, 400, 24, D2, L2, 7, Vector2.new(-0.4, -0.4))
frond(UDim2.fromScale(1.05, -0.08), -114, 520, 26, L2, D2, 8, Vector2.new(0.5, -0.35))
frond(UDim2.fromScale(0.9, -0.14), -146, 400, -24, L2, D2, 7, Vector2.new(0.4, -0.4))
frond(UDim2.fromScale(-0.06, 1.1), 40, 520, 30, D2, L2, 8, Vector2.new(-0.5, 0.4))
frond(UDim2.fromScale(-0.08, 0.74), 66, 330, 20, D2, L2, 7, Vector2.new(-0.6, 0.1))
frond(UDim2.fromScale(1.06, 1.1), -40, 520, -30, L2, D2, 8, Vector2.new(0.5, 0.4))
frond(UDim2.fromScale(1.08, 0.74), -66, 330, -20, L2, D2, 7, Vector2.new(0.6, 0.1))

----------------------------------------------------------------------------------------------------
-- the name: each letter on its own, along a gentle arch, standing on a dark edge
----------------------------------------------------------------------------------------------------
local FONT = Enum.Font.FredokaOne
local logo = make("Frame", { Name = "Logo", Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromOffset(1000, 380), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 12 }, root)
local logoScale = scaled(logo)
if glowImage then
	make("ImageLabel", { Name = "Shade", Size = UDim2.fromOffset(1250, 640), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ImageContent = glowImage, ImageColor3 = rgb(10, 34, 28), ImageTransparency = 0.3, ZIndex = 9 }, logo)
end
local letters = {}
local function word(text: string, size: number, y: number, arch: number, top: Color3, low: Color3, edge: number, depth: number, gap: number)
	local widths, total = {}, 0
	for i = 1, #text do
		local ch = text:sub(i, i)
		widths[i] = (if ch == " " then size * 0.3 else TextService:GetTextSize(ch, 100, FONT, Vector2.new(1000, 1000)).X * size / 100) + gap
		total += widths[i]
	end
	local x = -total / 2
	for i = 1, #text do
		local ch = text:sub(i, i)
		local mid = x + widths[i] / 2
		x += widths[i]
		if ch ~= " " then
			local k = mid / (total / 2)
			-- text stops growing at 100, so a letter is drawn at 100 and the frame round it is scaled
			local cell = make("Frame", { Size = UDim2.fromOffset(130, 130), Position = UDim2.new(0.5, mid, 0, y + arch * k * k), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = k * arch * 0.16, BackgroundTransparency = 1, ZIndex = 12 }, logo)
			local full = size / 100
			local pop = make("UIScale", { Scale = 0 }, cell)
			local function face(dy: number, z: number, thick: number, edgeColor: Color3)
				local l = make("TextLabel", { Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, dy), BackgroundTransparency = 1, Font = FONT, TextSize = 100, Text = ch, TextColor3 = Color3.new(1, 1, 1), ZIndex = z }, cell)
				make("UIStroke", { Color = edgeColor, Thickness = thick, LineJoinMode = Enum.LineJoinMode.Round }, l)
				return l
			end
			face(depth / full, 12, (edge + 5) / full, rgb(30, 18, 12)).TextColor3 = rgb(30, 18, 12) -- the side of the letter
			local front = face(0, 13, edge / full, rgb(74, 40, 20))
			make("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, top), ColorSequenceKeypoint.new(0.42, top), ColorSequenceKeypoint.new(0.62, low), ColorSequenceKeypoint.new(1, low) }) }, front)
			table.insert(letters, { cell = cell, pop = pop, full = full, rest = cell.Position })
		end
	end
end
word("Loot the", 104, 74, 12, rgb(255, 252, 238), rgb(236, 222, 184), 8, 8, 1)
word("Jungle", 236, 232, 20, rgb(255, 232, 110), rgb(246, 150, 34), 12, 14, 2)
for i, l in letters do
	tween(l.pop, 0.5, { Scale = l.full }, Enum.EasingStyle.Back, nil, 0.15 + i * 0.045)
end

----------------------------------------------------------------------------------------------------
-- the bar and a line worth knowing
----------------------------------------------------------------------------------------------------
local foot = make("CanvasGroup", { Name = "Foot", Position = UDim2.fromScale(0.5, 0.79), Size = UDim2.fromOffset(900, 110), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 12 }, root)
scaled(foot)
local bar = make("Frame", { Size = UDim2.fromOffset(560, 30), Position = UDim2.new(0.5, 0, 0, 12), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = rgb(30, 18, 12), BorderSizePixel = 0, ZIndex = 12 }, foot)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)
local fill = make("Frame", { Size = UDim2.new(0, 22, 1, -10), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 13 }, bar)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 226, 104), rgb(246, 158, 40)) }, fill)
local TIPS = {
	"A column of light marks a rare plant.",
	"The deeper the jungle, the rarer the plants.",
	"Your camp keeps earning while you are away.",
	"Beat the T-Rex together. Everyone who helps gets coins.",
	"Every friend on your server raises your camp's income.",
}
local tip = make("TextLabel", {
	Size = UDim2.new(1, 0, 0, 36), Position = UDim2.fromOffset(0, 58), BackgroundTransparency = 1, FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold),
	TextSize = 27, TextColor3 = rgb(255, 250, 232), Text = TIPS[math.random(#TIPS)], ZIndex = 13,
}, foot)
make("UIStroke", { Color = rgb(30, 18, 12), Thickness = 3, LineJoinMode = Enum.LineJoinMode.Round }, tip)

----------------------------------------------------------------------------------------------------
-- how far are we: the place itself, the shapes, the forest round the camp
----------------------------------------------------------------------------------------------------
local function progress(): number
	local p = if game:IsLoaded() then 0.2 else 0.05
	local meshes = ReplicatedStorage:FindFirstChild("Meshes")
	local count = meshes and meshes:GetAttribute("Count")
	if meshes and count then
		p += 0.6 * math.min(1, #meshes:GetChildren() / count)
	end
	local forest = workspace:FindFirstChild("Forest")
	if forest and forest:GetAttribute("Drawn") then
		p += 0.2
	end
	return p
end
resize()
local started = os.clock()
local shown = 0
local sway = RunService.RenderStepped:Connect(function(dt)
	local t = os.clock()
	for _, f in fronds do
		f.holder.Rotation = f.turn + math.sin(t * 1.1 + f.seed) * (if f.layer > 5 then 2.2 else 1.2)
	end
	for i, l in letters do
		l.cell.Position = l.rest + UDim2.fromOffset(0, math.sin(t * 2.2 - i * 0.5) * 4)
	end
	-- the bar never stands still, so nobody thinks the game has frozen
	shown += (math.max(progress(), 0.9 * (1 - math.exp(-(t - started) / 9))) - shown) * math.min(1, dt * 4)
	fill.Size = UDim2.new(math.clamp(shown, 0.06, 1), -10, 1, -10)
end)
local nextTip = started + 5
repeat
	task.wait(0.1)
	if os.clock() > nextTip then
		nextTip += 5
		tip.Text = TIPS[(table.find(TIPS, tip.Text) or 1) % #TIPS + 1]
	end
until progress() > 0.99 or os.clock() - started > LONGEST
-- the server says who is here for the first time once their save is read
while player:GetAttribute("Newcomer") == nil and os.clock() - started < LONGEST do
	task.wait(0.05)
end
closing = true

local character = player.Character
local body = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
local gotIntro, Intro = pcall(function()
	return (require :: any)(ReplicatedStorage:WaitForChild("Shared", 5):WaitForChild("Intro", 5))
end)
-- the leaves part, the picture gives way to the island itself
local function open()
	for _, f in fronds do
		tween(f.holder, 0.95, { Position = f.at + UDim2.fromScale(f.away.X, f.away.Y), Rotation = f.turn + f.away.X * 50 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
	end
	tween(foot, 0.3, { GroupTransparency = 1 })
	tween(back, 0.8, { GroupTransparency = 1 }, Enum.EasingStyle.Sine)
	task.delay(0.95, function()
		sway:Disconnect()
	end)
end
local function dropLogo()
	for i, l in letters do
		tween(l.pop, 0.3, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In, i * 0.018)
	end
	local shade = logo:FindFirstChild("Shade")
	if shade then
		tween(shade, 0.35, { ImageTransparency = 1 })
	end
end
if gotIntro and body then
	local ok, err = pcall(function()
		if player:GetAttribute("Newcomer") then
			Intro.play(body, open, dropLogo)
		else
			dropLogo()
			Intro.swoop(body, open)
		end
	end)
	if not ok then
		warn("[Intro] " .. tostring(err))
		Intro.stop()
		open()
		dropLogo()
	end
else
	open()
	dropLogo()
end
player:SetAttribute("Playing", true)
task.wait(1)
screen:Destroy()
