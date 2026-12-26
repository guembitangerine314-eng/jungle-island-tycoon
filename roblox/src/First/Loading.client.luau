-- The first thing a player sees: the game's name behind jungle leaves while the island is put together. As soon as the
-- world round the camp is drawn the leaves part. It never stays longer than LONGEST, whatever goes wrong.
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LONGEST = 45

local rgb = Color3.fromRGB
local function make(class: string, props, parent: Instance?)
	local inst = Instance.new(class)
	for key, value in props do
		(inst :: any)[key] = value
	end
	inst.Parent = parent
	return inst
end
local screen = make("ScreenGui", { Name = "Loading", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"))
local back = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, screen)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(16, 66, 58)), ColorSequenceKeypoint.new(0.55, rgb(44, 122, 72)), ColorSequenceKeypoint.new(1, rgb(20, 74, 44)) }) }, back)
ReplicatedFirst:RemoveDefaultLoadingScreen()

local root = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, screen)
-- everything is drawn for a screen 900 high and scaled to the real one, whenever its size becomes known or changes
local scales = {}
local closing = false
local function resize()
	local size = screen.AbsoluteSize
	local k = math.clamp(math.min(size.Y / 900, size.X / 1500), 0.3, 1.6)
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
-- leaves: two rows of rounded leaflets already read as a frond
----------------------------------------------------------------------------------------------------
local fronds = {}
local function frond(at: UDim2, turn: number, length: number, bend: number, dark: Color3, light: Color3, layer: number, away: Vector2)
	local holder = make("Frame", { Position = at, Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Rotation = turn, ZIndex = layer }, root)
	scaled(holder)
	local n = 17
	local x, y, a = 0, 0, 0
	for i = 1, n do
		local t = i / n
		a += math.rad(bend) / n
		x += math.sin(a) * length / n
		y -= math.cos(a) * length / n
		local reach = length * 0.34 * math.sin(math.pi * (0.16 + 0.8 * t)) ^ 0.8
		for _, side in { -1, 1 } do
			local dir = a + side * math.rad(58 - 26 * t)
			local dx, dy = math.sin(dir), -math.cos(dir)
			local leaf = make("Frame", {
				Position = UDim2.fromOffset(x + dx * reach / 2, y + dy * reach / 2), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(reach, length * 0.05),
				Rotation = math.deg(math.atan2(dy, dx)), BackgroundColor3 = (if side < 0 then dark else light):Lerp(rgb(214, 236, 120), t * 0.16), BorderSizePixel = 0, ZIndex = layer,
			}, holder)
			make("UICorner", { CornerRadius = UDim.new(1, 0) }, leaf)
		end
	end
	table.insert(fronds, { holder = holder, turn = turn, seed = #fronds * 1.7, away = away, at = at })
end
local D1, L1, D2, L2 = rgb(14, 70, 48), rgb(20, 88, 56), rgb(28, 112, 58), rgb(58, 150, 66)
-- behind the name
frond(UDim2.fromScale(0.16, 1.04), -8, 520, 24, D1, L1, 2, Vector2.new(-0.3, 0.5))
frond(UDim2.fromScale(0.34, 1.08), 10, 430, -30, D1, L1, 2, Vector2.new(-0.1, 0.6))
frond(UDim2.fromScale(0.68, 1.08), -12, 440, 26, D1, L1, 2, Vector2.new(0.1, 0.6))
frond(UDim2.fromScale(0.86, 1.04), 6, 520, -26, D1, L1, 2, Vector2.new(0.3, 0.5))
-- in front, hanging in from the corners
frond(UDim2.fromScale(-0.02, -0.06), 122, 560, -34, D2, L2, 8, Vector2.new(-0.45, -0.3))
frond(UDim2.fromScale(-0.05, 0.3), 98, 400, 22, D2, L2, 7, Vector2.new(-0.5, 0))
frond(UDim2.fromScale(1.02, -0.06), -122, 560, 34, L2, D2, 8, Vector2.new(0.45, -0.3))
frond(UDim2.fromScale(1.05, 0.3), -98, 400, -22, L2, D2, 7, Vector2.new(0.5, 0))
frond(UDim2.fromScale(-0.03, 1.06), 50, 520, 30, D2, L2, 8, Vector2.new(-0.45, 0.35))
frond(UDim2.fromScale(1.03, 1.06), -50, 520, -30, L2, D2, 8, Vector2.new(0.45, 0.35))

----------------------------------------------------------------------------------------------------
-- the name, the bar and a line worth knowing
----------------------------------------------------------------------------------------------------
local centre = make("Frame", { Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromOffset(900, 360), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 10 }, root)
local scale = scaled(centre)
local function word(text: string, size: number, y: number, color: Color3, edge: number)
	local l = make("TextLabel", { Size = UDim2.new(1, 0, 0, size), Position = UDim2.fromOffset(0, y), BackgroundTransparency = 1, Font = Enum.Font.FredokaOne, TextSize = size, TextColor3 = color, Text = text, ZIndex = 10 }, centre)
	make("UIStroke", { Color = rgb(46, 30, 18), Thickness = edge, LineJoinMode = Enum.LineJoinMode.Round }, l)
	return l
end
word("Jungle Island", 124, 0, rgb(255, 248, 226), 9)
word("Tycoon", 82, 122, rgb(255, 204, 72), 8)
local bar = make("Frame", { Size = UDim2.fromOffset(460, 26), Position = UDim2.new(0.5, 0, 0, 248), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = rgb(46, 30, 18), BorderSizePixel = 0, ZIndex = 10 }, centre)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)
local fill = make("Frame", { Size = UDim2.new(0, 18, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundColor3 = rgb(255, 204, 72), BorderSizePixel = 0, ZIndex = 11 }, bar)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
local TIPS = {
	"A column of light marks a rare plant.",
	"The deeper the jungle, the rarer the plants.",
	"Your camp keeps earning while you are away.",
	"Animals hit hard out there. The camp meadow is always safe.",
	"Every friend on your server raises your camp's income.",
}
local tip = make("TextLabel", {
	Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 292), BackgroundTransparency = 1, FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold),
	TextSize = 25, TextColor3 = rgb(236, 244, 214), Text = TIPS[math.random(#TIPS)], ZIndex = 10,
}, centre)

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
		f.holder.Rotation = f.turn + math.sin(t * 1.1 + f.seed) * 1.8
	end
	-- the bar never stands still, so nobody thinks the game has frozen
	shown += (math.max(progress(), 0.9 * (1 - math.exp(-(t - started) / 9))) - shown) * math.min(1, dt * 4)
	fill.Size = UDim2.new(math.clamp(shown, 0.04, 1), -8, 1, -8)
end)
local nextTip = started + 5
repeat
	task.wait(0.1)
	if os.clock() > nextTip then
		nextTip += 5
		tip.Text = TIPS[(table.find(TIPS, tip.Text) or 1) % #TIPS + 1]
	end
until progress() > 0.99 or os.clock() - started > LONGEST
task.wait(0.35)
sway:Disconnect()
closing = true
-- the first look: from behind the player, out over the front of the camp, with the first plant and the home tree ahead
local character = game:GetService("Players").LocalPlayer.Character
local body = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
local camera = workspace.CurrentCamera
if body and camera then
	local ahead = (body.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
	camera.CFrame = CFrame.lookAt(body.Position - ahead * 13 + Vector3.new(0, 6.5, 0), body.Position + ahead * 12 + Vector3.new(0, 1, 0))
end

-- the leaves part
local ease = TweenInfo.new(0.95, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
for _, f in fronds do
	TweenService:Create(f.holder, ease, { Position = f.at + UDim2.fromScale(f.away.X, f.away.Y), Rotation = f.turn + f.away.X * 50 }):Play()
end
TweenService:Create(scale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 }):Play()
TweenService:Create(back, TweenInfo.new(0.7, Enum.EasingStyle.Sine), { BackgroundTransparency = 1 }):Play()
task.wait(1.1)
screen:Destroy()
