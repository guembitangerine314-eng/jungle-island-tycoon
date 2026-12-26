-- The opening. A first-time player sees what the game is about in seven seconds, without a word of explanation: the island from the
-- air, themselves running off with a glowing plant with the T-Rex behind them, and their own camp. Any key, tap or click skips it.
-- Everyone else gets one second of flying down to their camp.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local AnimalModels = require(Shared:WaitForChild("AnimalModels"))
local PlantModels = require(Shared:WaitForChild("PlantModels"))
local MapData = require(Shared:WaitForChild("MapData"))
local Ui = require(Shared:WaitForChild("UiKit"))
local player = Players.LocalPlayer
local V, FLAT = Vector3.new, Vector3.new(1, 0, 1)
local make, tween = Ui.make, Ui.tween

local Intro = {}
local SKY, CHASE, HOME = 2.5, 3.0, 1.7 -- seconds of each shot

local function A(x: number, y: number?, z: number?): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
end
local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

----------------------------------------------------------------------------------------------------
-- the camera is ours until `stop`
----------------------------------------------------------------------------------------------------
local held = false
local frame, fov = CFrame.identity, 70
local ownFov = 70
local function hold()
	if held then
		return
	end
	held = true
	ownFov = workspace.CurrentCamera.FieldOfView
	RunService:BindToRenderStep("Intro", Enum.RenderPriority.Last.Value, function()
		local camera = workspace.CurrentCamera
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = frame
		camera.FieldOfView = fov
	end)
end
-- the view play starts with: from behind the player, over the front of the camp, the first plant and the home tree ahead
local function behind(body: BasePart): CFrame
	local ahead = (body.CFrame.LookVector * FLAT).Unit
	return CFrame.lookAt(body.Position - ahead * 13 + V(0, 6.5, 0), body.Position + ahead * 12 + V(0, 1, 0))
end
function Intro.stop()
	if held then
		held = false
		RunService:UnbindFromRenderStep("Intro")
		local camera = workspace.CurrentCamera
		camera.FieldOfView = ownFov
		camera.CameraType = Enum.CameraType.Custom
	end
end
-- runs `shot(t)` for t from 0 to 1 every frame. Returns early once `quit()` says so
local function film(seconds: number, shot: (number, number) -> (), quit: (() -> boolean)?)
	local t0 = os.clock()
	local slow = RunService:IsStudio() and workspace:GetAttribute("IntroSlow") or 1 -- for looking at it frame by frame
	while true do
		local e = (os.clock() - t0) / slow
		if e >= seconds or (quit and quit()) then
			break
		end
		shot(e / seconds, e)
		RunService.RenderStepped:Wait()
	end
	shot(1, seconds)
end

----------------------------------------------------------------------------------------------------
function Intro.swoop(body: BasePart, open: () -> ())
	local to = behind(body)
	local from = CFrame.lookAt(to.Position - to.LookVector * FLAT * 46 + V(0, 34, 0), body.Position)
	frame, fov = from, 78
	hold()
	open()
	film(1.35, function(t)
		local k = 1 - (1 - t) ^ 3
		frame = from:Lerp(to, k)
		fov = 78 + (ownFov - 78) * k
	end)
	Intro.stop()
	workspace.CurrentCamera.CFrame = to
end

----------------------------------------------------------------------------------------------------
-- the path out of the meadow, as one line walked towards the camps
----------------------------------------------------------------------------------------------------
local function trackLine()
	local list, points = MapData.toDeep, {}
	for i = 13, 6, -1 do
		table.insert(points, V(list[i * 3 - 2], list[i * 3 - 1], list[i * 3]))
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { workspace.Terrain }
	rp.IgnoreWater = true
	local function flatAt(s: number): (Vector3, Vector3)
		for i = 2, #points do
			local d = (points[i] - points[i - 1]) * FLAT
			if s <= d.Magnitude or i == #points then
				return points[i - 1]:Lerp(points[i], s / d.Magnitude), d.Unit
			end
			s -= d.Magnitude
		end
		return points[1], Vector3.xAxis
	end
	return function(s: number): (Vector3, Vector3)
		-- corners rounded: the middle of what lies a little before and a little after
		local a, b = flatAt(s - 9), flatAt(s + 9)
		local p = (a + b) / 2
		local hit = workspace:Raycast(p + V(0, 60, 0), V(0, -160, 0), rp)
		return if hit then hit.Position else p, ((b - a) * FLAT).Unit
	end
end

-- a copy of the player, to act the part. Their own body stays at the camp
local function double(): (Model?, { [string]: any })
	local character = player.Character
	if not character then
		return nil, {}
	end
	local could = character.Archivable
	character.Archivable = true
	local copy = character:Clone()
	character.Archivable = could
	if not copy then
		return nil, {}
	end
	copy.Name = "Double"
	local joints = {}
	for _, d in copy:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Tool") or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ParticleEmitter") then
			d:Destroy()
		elseif d:IsA("AnimationConstraint") or d:IsA("Motor6D") then
			joints[d.Name] = d
		elseif d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
		end
	end
	local humanoid = copy:FindFirstChildOfClass("Humanoid")
	local body = copy:FindFirstChild("HumanoidRootPart")
	if not humanoid or not body then
		copy:Destroy()
		return nil, {}
	end
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.EvaluateStateMachine = false
	body.Anchored = true
	return copy, joints
end

----------------------------------------------------------------------------------------------------
-- open: parts the loading leaves. dropLogo: takes the game's name away
----------------------------------------------------------------------------------------------------
function Intro.play(body: BasePart, open: () -> (), dropLogo: () -> ())
	local hub: Vector3 = workspace.World:GetAttribute("Hub")
	local quitAt = nil
	local gui = make("ScreenGui", { Name = "Opening", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 990, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player.PlayerGui)
	-- the rest of the screen waits
	local waiting = {}
	local function park(g: Instance)
		if g:IsA("ScreenGui") and g ~= gui and g.Name ~= "Loading" and g.Enabled then
			g.Enabled = false
			table.insert(waiting, g)
		end
	end
	for _, g in player.PlayerGui:GetChildren() do
		park(g)
	end
	local more = player.PlayerGui.ChildAdded:Connect(park)
	-- and so do the names over plants and heads
	local signs = {}
	for _, d in workspace:GetDescendants() do
		if d:IsA("BillboardGui") and d.Enabled then
			d.Enabled = false
			table.insert(signs, d)
		end
	end

	-- black bars whose edges are teeth: they shut like jaws between the shots
	local jaws = {}
	for i, y in { 0, 1 } do
		local jaw = make("Frame", { Size = UDim2.fromScale(1, 0.6), Position = UDim2.fromScale(0, y), AnchorPoint = Vector2.new(0, 1 - y), BackgroundColor3 = Color3.new(), BorderSizePixel = 0 }, gui)
		for k = 0, 16 do
			make("Frame", { Size = UDim2.fromScale(0.0425, 0.0425), SizeConstraint = Enum.SizeConstraint.RelativeXX, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale((k + (i - 1) * 0.5) / 16, 1 - y), Rotation = 45, BackgroundColor3 = Color3.new(), BorderSizePixel = 0 }, jaw)
		end
		jaws[i] = { frame = jaw, y = y }
	end
	-- 0 open, a thin film bar at BAR, 1 shut
	local BAR = 0.17
	local function bite(k: number, seconds: number, style: Enum.EasingStyle?)
		for _, j in jaws do
			-- the frame hangs off the screen by (0.6 + the teeth) when open
			local reach = -0.06 + 0.6 * k
			tween(j.frame, seconds, { Position = UDim2.fromScale(0, if j.y == 0 then reach else 1 - reach) }, style or Enum.EasingStyle.Quad)
		end
	end
	for _, j in jaws do
		j.frame.Position = UDim2.fromScale(0, if j.y == 0 then -0.06 else 1.06)
		j.frame.AnchorPoint = Vector2.new(0, if j.y == 0 then 1 else 0)
	end
	local line = make("TextLabel", { Size = UDim2.fromScale(1, 0.1), Position = UDim2.fromScale(0.5, 0.79), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Font = Ui.TITLE_FONT, TextScaled = true, Text = "", TextColor3 = Color3.fromRGB(255, 250, 232), ZIndex = 5 }, gui)
	make("UIStroke", { Color = Color3.fromRGB(46, 28, 16), Thickness = 5, LineJoinMode = Enum.LineJoinMode.Round }, line)
	local lineScale = make("UIScale", { Scale = 0 }, line)
	local function say(text: string)
		line.Text = text
		lineScale.Scale = 0.5
		tween(lineScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	local skip = make("TextLabel", { Size = UDim2.fromScale(0.2, 0.036), Position = UDim2.fromScale(0.985, 0.985), AnchorPoint = Vector2.new(1, 1), BackgroundTransparency = 1, FontFace = Ui.BODY_HEAVY, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Color3.fromRGB(230, 226, 214), Text = if Ui.isTouch() then "Tap to skip" else "Press any key to skip", ZIndex = 6 }, gui)

	local began = os.clock()
	local input = UserInputService.InputBegan:Connect(function(i)
		local t = i.UserInputType
		if os.clock() - began > 0.35 and (t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Keyboard or t.Name:find("^Gamepad")) then
			quitAt = quitAt or os.clock()
		end
	end)
	local function quit(): boolean
		return quitAt ~= nil
	end

	-- the cast, built while the camera is up in the air
	local stage = make("Folder", { Name = "Opening" }, workspace)
	local runner, joints, plant, rex, moving = nil, {}, nil, nil, nil
	local pose = {}
	local function cast()
		runner, joints = double()
		if runner then
			runner:PivotTo(CFrame.new(hub + V(0, -300, 0)))
			runner.Parent = stage
		end
		plant = PlantModels.build("volcano_lotus", nil, 0.7)
		for _, d in plant:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
			end
		end
		plant.Parent = stage
		local lamp = make("PointLight", { Color = Color3.fromRGB(255, 170, 80), Range = 16, Brightness = 1.4, Shadows = false }, plant:FindFirstChildWhichIsA("BasePart", true))
		lamp.Name = "Lamp"
		rex = AnimalModels.build("trex", 1.2)
		for _, e in rex.parts do
			e.part.Anchored = true
		end
		rex.model.Parent = stage
		moving = RunService.PreSimulation:Connect(function()
			for name, joint in joints do
				joint.Transform = pose[name] or CFrame.identity
			end
		end)
	end

	local ok, err = pcall(function()
		-- 1. the island
		local from, over = hub + V(74, 226, 118), hub + V(-190, 78, -420)
		local to = hub + V(8, 176, 14)
		frame, fov = CFrame.lookAt(from, over), 66
		hold()
		open()
		bite(BAR, 0.8)
		task.defer(function()
			pcall(cast)
		end)
		local gone = false
		film(SKY, function(t)
			local k = smooth(t * 0.92)
			frame = CFrame.lookAt(from:Lerp(to, k), over:Lerp(hub + V(-150, 40, -300), k))
			fov = 66 + 6 * t
			if t > 0.76 and not gone then
				gone = true
				dropLogo()
			end
		end, quit)
		if not gone then
			dropLogo()
		end

		-- 2. the chase
		if not quit() and runner and rex and plant then
			bite(1, 0.16)
			task.wait(0.17)
			local walk = trackLine()
			local side = 0
			local run = function(t: number, e: number)
				local s = 20 + e * 25
				local at, dir = walk(s)
				local right = dir:Cross(Vector3.yAxis)
				local step = e * 13
				local swing = math.sin(step)
				pose.RightHip, pose.LeftHip = A(58 * swing + 8), A(-58 * swing + 8)
				pose.RightKnee, pose.LeftKnee = A(-42 - 36 * math.cos(step)), A(-42 + 36 * math.cos(step))
				pose.RightShoulder, pose.LeftShoulder = A(168, 0, 16), A(168, 0, -16)
				pose.RightElbow, pose.LeftElbow = A(14), A(14)
				pose.Neck, pose.Waist = A(8, 10 * math.sin(e * 3)), A(4, 7 * swing)
				local bob = 0.35 * math.abs(math.cos(step))
				local hip = (runner :: Model).PrimaryPart
				local stand = 3 * ((runner :: Model):GetScale())
				local rootFrame = CFrame.lookAt(at + V(0, stand + bob, 0), at + V(0, stand + bob, 0) + dir) * A(-13, 0, 3 * swing);
				(runner :: Model):PivotTo(rootFrame)
				local held2 = rootFrame * CFrame.new(0, 3.2, 0.2) * A(13 + 5 * swing, 0, 6 * math.cos(step))
				;(plant :: Model):PivotTo(held2)
				-- it gains on you
				local gap = 21 - 7.5 * smooth(t)
				local rat, rdir = walk(s - gap)
				local stomp = e * 8.5
				local lunge = smooth((t - 0.72) / 0.28)
				local rexFrame = CFrame.lookAt(rat + V(0, 0.5 * math.abs(math.sin(stomp)), 0) - right * 1.5, rat + rdir - right * 1.5) * A(-3 - 7 * lunge, 4 * math.sin(stomp), 3 * math.sin(stomp))
				AnimalModels.pose(rex, rexFrame, {
					leg1 = A(40 * math.sin(stomp)), leg2 = A(-40 * math.sin(stomp)),
					head = A(9 - 20 * lunge + 5 * math.sin(e * 7), 5 * math.sin(e * 4), 5 * math.sin(e * 5)), tail = A(3, 14 * math.sin(stomp * 0.5)),
				})
				-- the camera runs ahead, low, and shakes with every step of the T-Rex
				local ahead = walk(s + 12.5)
				local thud = math.max(0, math.cos(stomp * 2)) ^ 6 * (0.2 + 0.5 * t)
				local eye = ahead + V(0, 4.6 - 1.3 * t, 0) + right * (3.6 - 1.8 * t)
				frame = CFrame.lookAt(eye, at + V(0, 5.6 + 0.9 * t, 0) - dir * 5) * A(thud * 1.6 * math.sin(e * 61), thud * 1.2 * math.cos(e * 53), 2.5 * math.sin(e * 1.7))
				fov = 66 + 8 * t
				side = hip and 1 or side
			end
			run(0, 0)
			Ui.sound:Fire("roar")
			bite(BAR, 0.28)
			say("Loot rare plants")
			local second = false
			film(CHASE, function(t, e)
				run(t, e)
				if t > 0.5 and not second then
					second = true
					say("Outrun what guards them")
					Ui.sound:Fire("growl")
				end
			end, quit)
			Ui.sound:Fire("bite")
			bite(1, 0.13, Enum.EasingStyle.Quint)
			task.wait(0.15)
		end

		-- 3. home
		stage:Destroy()
		local last = behind(body)
		if quit() then
			bite(0, 0.35)
			frame, fov = last, ownFov
		else
			local start = CFrame.lookAt(last.Position - last.LookVector * FLAT * 60 + V(0, 46, 0), body.Position)
			frame, fov = start, 80
			task.wait(0.06)
			bite(BAR, 0.25)
			say("Grow your camp")
			film(HOME, function(t)
				local k = 1 - (1 - t) ^ 3
				frame = start:Lerp(behind(body), k)
				fov = 80 + (ownFov - 80) * k
				if t > 0.8 then
					bite(0, 0.35)
				end
			end, quit)
			frame = behind(body)
		end
	end)
	input:Disconnect()
	more:Disconnect()
	if moving then
		moving:Disconnect()
	end
	stage:Destroy()
	dropLogo()
	bite(0, 0.3)
	tween(lineScale, 0.2, { Scale = 0 })
	skip.Visible = false
	for _, list in { waiting, signs } do
		for _, g in list do
			g.Enabled = true
		end
	end
	Intro.stop()
	workspace.CurrentCamera.CFrame = behind(body)
	ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action"):FireServer("IntroDone", quitAt ~= nil)
	task.delay(0.6, function()
		gui:Destroy()
	end)
	if not ok then
		warn("[Intro] " .. tostring(err))
	end
end

return Intro
