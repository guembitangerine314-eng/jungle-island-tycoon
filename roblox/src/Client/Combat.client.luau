--!native
-- How fighting looks: a three-blow combo for sword and axe, the ribbon of light behind the blade, sparks and a jolt where it lands,
-- and the trails players wear. The server decides what is hit; it only counts swings (attribute "Swing" on the character), and
-- every device plays them for every fighter near enough to see. Your own start with the click, not with the server's answer.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local NotifyRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Notify")
local player = Players.LocalPlayer
local SEEN = 160 -- studs
local rad = math.rad

local function make(class: string, props, parent: Instance?): any
	local inst = Instance.new(class)
	for key, value in props do
		(inst :: any)[key] = value
	end
	inst.Parent = parent
	return inst
end

----------------------------------------------------------------------------------------------------
-- the blows. An arm is aimed by: yaw (left +), pitch (0 hangs down, 90 forward, 175 overhead), roll about its own length.
-- With the wrist at -80 the blade lies in line with the arm; roll -85 turns the edge left, +85 right, 0 down.
----------------------------------------------------------------------------------------------------
local function arm(yaw: number, pitch: number, roll: number?): CFrame
	return CFrame.Angles(0, rad(yaw), 0) * CFrame.Angles(rad(pitch), 0, 0) * CFrame.Angles(0, rad(roll or 0), 0)
end
local function turn(x: number, y: number, z: number?): CFrame
	return CFrame.fromEulerAnglesYXZ(rad(x), rad(y), rad(z or 0))
end
-- { time as a share of the blow, { joint = where it is } }. "light": the ribbon burns between these times
local BLOWS = {
	{ -- from the right shoulder across to the left
		from = 0.16, to = 0.52, tilt = 1.5,
		keys = {
			{ 0.00, { Waist = turn(0, -20), RightShoulder = arm(-35, 90, -40), RightElbow = turn(50, 0), RightWrist = turn(-10, 0), LeftShoulder = arm(-10, 40), LeftElbow = turn(50, 0), Neck = turn(0, 15) } },
			{ 0.17, { Waist = turn(4, -58), RightShoulder = arm(-72, 112, -85), RightElbow = turn(42, 0), RightWrist = turn(-35, 0), LeftShoulder = arm(-30, 62), LeftElbow = turn(65, 0), Neck = turn(0, 46) } },
			{ 0.42, { Waist = turn(-10, 46), RightShoulder = arm(48, 82, -85), RightElbow = turn(6, 0), RightWrist = turn(-86, 0), LeftShoulder = arm(35, -35), LeftElbow = turn(40, 0), Neck = turn(4, -36) } },
			{ 0.62, { Waist = turn(-10, 60), RightShoulder = arm(72, 74, -85), RightElbow = turn(20, 0), RightWrist = turn(-92, 0), LeftShoulder = arm(40, -42), LeftElbow = turn(45, 0), Neck = turn(4, -46) } },
			{ 1.00, { Waist = turn(-3, 25), RightShoulder = arm(35, 80, -60), RightElbow = turn(45, 0), RightWrist = turn(-45, 0), LeftShoulder = arm(10, 5), LeftElbow = turn(35, 0), Neck = turn(0, -20) } },
		},
	},
	{ -- back again, rising from the left hip
		from = 0.14, to = 0.52, tilt = -1.5,
		keys = {
			{ 0.00, { Waist = turn(-5, 40), RightShoulder = arm(60, 66, 60), RightElbow = turn(35, 0), RightWrist = turn(-60, 0), LeftShoulder = arm(20, 0), LeftElbow = turn(45, 0), Neck = turn(0, -30) } },
			{ 0.15, { Waist = turn(-12, 60), RightShoulder = arm(82, 56, 85), RightElbow = turn(32, 0), RightWrist = turn(-62, 0), LeftShoulder = arm(15, 30), LeftElbow = turn(60, 0), Neck = turn(4, -46) } },
			{ 0.42, { Waist = turn(8, -48), RightShoulder = arm(-52, 118, 85), RightElbow = turn(4, 0), RightWrist = turn(-86, 0), LeftShoulder = arm(-20, 48), LeftElbow = turn(55, 0), Neck = turn(-4, 40) } },
			{ 0.62, { Waist = turn(10, -62), RightShoulder = arm(-78, 126, 85), RightElbow = turn(14, 0), RightWrist = turn(-92, 0), LeftShoulder = arm(-25, 58), LeftElbow = turn(60, 0), Neck = turn(-4, 48) } },
			{ 1.00, { Waist = turn(2, -20), RightShoulder = arm(-30, 120, 30), RightElbow = turn(50, 0), RightWrist = turn(-30, 0), LeftShoulder = arm(-10, 30), LeftElbow = turn(45, 0), Neck = turn(0, 15) } },
		},
	},
	{ -- both hands, straight down
		from = 0.26, to = 0.56, heavy = true, tilt = 0,
		keys = {
			{ 0.00, { Waist = turn(4, -10), RightShoulder = arm(0, 130), RightElbow = turn(45, 0), RightWrist = turn(-10, 0), LeftShoulder = arm(-15, 125), LeftElbow = turn(50, 0), Neck = turn(5, 0) } },
			{ 0.27, { Waist = turn(20, -8), RightShoulder = arm(4, 182), RightElbow = turn(55, 0), RightWrist = turn(8, 0), LeftShoulder = arm(-20, 178), LeftElbow = turn(60, 0), Neck = turn(12, 6) } },
			{ 0.46, { Waist = turn(-38, 4), RightShoulder = arm(8, 72), RightElbow = turn(4, 0), RightWrist = turn(-78, 0), LeftShoulder = arm(-24, 66), LeftElbow = turn(10, 0), Neck = turn(18, 0) } },
			{ 0.72, { Waist = turn(-42, 4), RightShoulder = arm(8, 62), RightElbow = turn(6, 0), RightWrist = turn(-82, 0), LeftShoulder = arm(-24, 58), LeftElbow = turn(12, 0), Neck = turn(20, 0) } },
			{ 1.00, { Waist = turn(-8, 0), RightShoulder = arm(0, 80), RightElbow = turn(30, 0), RightWrist = turn(-30, 0), LeftShoulder = arm(-5, 30), LeftElbow = turn(30, 0), Neck = turn(4, 0) } },
		},
	},
}
local JOINTS = { "Waist", "Neck", "RightShoulder", "RightElbow", "RightWrist", "LeftShoulder", "LeftElbow" }

local function pose(keys, joint: string, t: number): CFrame
	for i = 2, #keys do
		if t <= keys[i][1] then
			local a, b = keys[i - 1], keys[i]
			local k = (t - a[1]) / (b[1] - a[1])
			-- into the blow it speeds up, out of it it settles
			k = if i == 3 then k * k * (2.2 - 1.2 * k) else 1 - (1 - k) * (1 - k)
			return a[2][joint]:Lerp(b[2][joint], k)
		end
	end
	return keys[#keys][2][joint]
end

----------------------------------------------------------------------------------------------------
-- fighters
----------------------------------------------------------------------------------------------------
local fighters = {} -- [character] = { joints, blow, began, takes, ... }

local function jointsOf(character: Model)
	local found = {}
	for _, d in character:GetDescendants() do
		if (d:IsA("Motor6D") or d:IsA("AnimationConstraint")) and table.find(JOINTS, d.Name) then
			found[d.Name] = d
		end
	end
	return found
end

-- the ribbon runs from just above the guard to the tip of whatever is held
local function ribbon(tool: Tool)
	local handle = tool:FindFirstChild("Handle") :: BasePart?
	if not handle then
		return nil
	end
	local old = handle:FindFirstChild("Swoosh")
	if old then
		return old :: Trail
	end
	local top = 3
	for _, p in tool:GetChildren() do
		if p:IsA("MeshPart") then
			local at = handle.CFrame:PointToObjectSpace(p.Position)
			top = math.max(top, at.Y + p.Size.Y / 2)
		end
	end
	local color = Color3.new(1, 1, 1)
	for kind, list in GameData.WEAPONS do
		for tier, w in list :: any do
			if type(tier) == "number" and tool.Name == w.name and tier > 0 then
				color = GameData.WEAPON_TIERS[tier].color
			end
		end
	end
	local a = make("Attachment", { Name = "SwooshTip", Position = Vector3.new(0, top, 0) }, handle)
	local b = make("Attachment", { Name = "SwooshRoot", Position = Vector3.new(0, top * 0.36, 0) }, handle)
	local pale = color:Lerp(Color3.new(1, 1, 1), 0.65)
	return make("Trail", {
		Name = "Swoosh", Attachment0 = a, Attachment1 = b, Enabled = false, FaceCamera = false, LightEmission = 0.85, LightInfluence = 0, Lifetime = 0.16, MinLength = 0.02,
		Color = ColorSequence.new(pale, color), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.4, 0.45), NumberSequenceKeypoint.new(1, 1) }),
		WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.55) }),
	}, handle)
end

local shake, shakeUntil = 0, 0
local function jolt(size: number, seconds: number)
	shake, shakeUntil = math.max(shake, size), math.max(shakeUntil, os.clock() + seconds)
end

local function swing(character: Model, tool: Tool, cooldown: number)
	local f = fighters[character]
	if not f then
		f = { joints = jointsOf(character), count = 0, last = -10, held = 0 }
		fighters[character] = f
	end
	local now = os.clock()
	-- keep hitting and the blows follow each other; a pause starts the combo again
	f.count = if now - f.last < 1.3 then f.count % #BLOWS + 1 else 1
	f.last, f.began, f.blow, f.held = now, now, BLOWS[f.count], 0
	f.takes = math.clamp(cooldown * 1.02, 0.42, 0.8)
	if f.trail and f.trail.Parent then
		f.trail.Enabled = false
	end
	f.trail = ribbon(tool)
	if character == player.Character then
		-- a step into the blow, longer for the heavy one
		local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if root and humanoid and humanoid.FloorMaterial ~= Enum.Material.Air then
			local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
			if look.Magnitude > 0.1 then
				root.AssemblyLinearVelocity += look.Unit * (if f.blow.heavy then 20 else 9)
			end
		end
	end
end

-- after the animations have been worked out, before anything is drawn
RunService.PreSimulation:Connect(function()
	local now = os.clock()
	for character, f in fighters do
		if not character.Parent then
			fighters[character] = nil
			continue
		end
		if not f.began then
			continue
		end
		local t = (now - f.began - f.held) / f.takes
		if t >= 1.22 then
			f.began = nil
			if f.trail and f.trail.Parent then
				f.trail.Enabled = false
			end
			continue
		end
		local weight = math.clamp(t / 0.08, 0, 1) * math.clamp((1.22 - t) / 0.3, 0, 1)
		for name, joint in f.joints do
			joint.Transform = joint.Transform:Lerp(pose(f.blow.keys, name, math.min(t, 1)), weight)
		end
		if f.trail and f.trail.Parent then
			f.trail.Enabled = t > f.blow.from and t < f.blow.to
		end
	end
end)

----------------------------------------------------------------------------------------------------
-- who swings
----------------------------------------------------------------------------------------------------
local function near(character: Model): boolean
	local camera, root = workspace.CurrentCamera, character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return camera ~= nil and root ~= nil and (root.Position - camera.CFrame.Position).Magnitude < SEEN
end
local function watchTool(tool: Instance)
	if not tool:IsA("Tool") or tool:GetAttribute("Weapon") == nil or tool:GetAttribute("Watched") then
		return
	end
	tool:SetAttribute("Watched", true)
	local last = 0
	tool.Activated:Connect(function()
		local now, cooldown = os.clock(), tool:GetAttribute("Cooldown") or 0.55
		if now - last < cooldown or not player.Character then
			return
		end
		last = now
		if tool:GetAttribute("Weapon") == "rod" then
			-- the stock Animate script plays a slash when it sees this value: good enough for a cast
			make("StringValue", { Name = "toolanim", Value = "Slash" }, tool)
		else
			swing(player.Character, tool, cooldown)
		end
	end)
end
local function watchCharacter(owner: Player, character: Model)
	fighters[character] = nil
	if owner == player then
		character.ChildAdded:Connect(watchTool)
		for _, child in character:GetChildren() do
			watchTool(child)
		end
	else
		character:GetAttributeChangedSignal("Swing"):Connect(function()
			local tool = character:FindFirstChildOfClass("Tool")
			if tool and near(character) then
				swing(character, tool, tool:GetAttribute("Cooldown") or 0.55)
			end
		end)
	end
end

----------------------------------------------------------------------------------------------------
-- where it lands
----------------------------------------------------------------------------------------------------
local function burst(at: Vector3, color: Color3, big: boolean)
	local spot = make("Attachment", { WorldPosition = at }, workspace.Terrain)
	local pale = color:Lerp(Color3.new(1, 1, 1), 0.6)
	local sparks = make("ParticleEmitter", {
		Enabled = false, Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(pale, color), LightEmission = 1, LightInfluence = 0,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, if big then 1.1 else 0.7), NumberSequenceKeypoint.new(1, 0) }), Lifetime = NumberRange.new(0.25, 0.5),
		Speed = NumberRange.new(14, if big then 34 else 24), Drag = 4, Acceleration = Vector3.new(0, -30, 0), SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360),
	}, spot)
	local ring = make("ParticleEmitter", {
		Enabled = false, Texture = "rbxasset://textures/particles/explosion01_shockwave_main.dds", Color = ColorSequence.new(pale), LightEmission = 1, LightInfluence = 0,
		Size = NumberSequence.new(1, if big then 9 else 5), Transparency = NumberSequence.new(0.35, 1), Lifetime = NumberRange.new(0.22), Speed = NumberRange.new(0), Rotation = NumberRange.new(0, 360),
	}, spot)
	sparks:Emit(if big then 26 else 14)
	ring:Emit(1)
	task.delay(0.7, function()
		spot:Destroy()
	end)
end
NotifyRemote.OnClientEvent:Connect(function(info)
	if info.kind ~= "hit" then
		return
	end
	local f = player.Character and fighters[player.Character]
	local heavy = f ~= nil and f.blow ~= nil and f.blow.heavy == true
	-- wait for the blade: the answer can be back before it has come down
	local due = if f and f.began then f.began + f.takes * 0.4 - os.clock() else 0
	task.delay(math.clamp(due, 0, 0.35), function()
		burst(info.at, if info.wood then Color3.fromRGB(226, 170, 96) elseif heavy then Color3.fromRGB(255, 170, 60) else Color3.fromRGB(255, 226, 130), heavy)
		jolt(if heavy then 0.42 else 0.18, if heavy then 0.2 else 0.11)
		if f and f.began and f.held == 0 then
			f.held = if heavy then 0.07 else 0.035 -- the blade bites for a moment
		end
	end)
end)
RunService:BindToRenderStep("Jolt", Enum.RenderPriority.Camera.Value + 3, function()
	local left = shakeUntil - os.clock()
	local camera = workspace.CurrentCamera
	if left > 0 and camera then
		local k = shake * math.clamp(left / 0.15, 0, 1)
		camera.CFrame *= CFrame.new((math.random() - 0.5) * k, (math.random() - 0.5) * k, 0) * CFrame.Angles(0, 0, (math.random() - 0.5) * k * 0.05)
	else
		shake = 0
	end
end)

----------------------------------------------------------------------------------------------------
-- the trails players wear
----------------------------------------------------------------------------------------------------
local function dress(owner: Player)
	local character = owner.Character
	local root = character and character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not root then
		return
	end
	for _, name in { "WornTrail", "WornSparks", "WornA", "WornB" } do
		local old = root:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	local colors = GameData.TRAILS[owner:GetAttribute("Trail") or ""]
	if not colors then
		return
	end
	local a = make("Attachment", { Name = "WornA", Position = Vector3.new(0, 0.6, 0.4) }, root)
	local b = make("Attachment", { Name = "WornB", Position = Vector3.new(0, -2.4, 0.4) }, root)
	make("Trail", {
		Name = "WornTrail", Attachment0 = a, Attachment1 = b, LightEmission = 0.8, LightInfluence = 0, Lifetime = 0.75, MinLength = 0.1, FaceCamera = true,
		Color = ColorSequence.new(colors[1], colors[2]), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) }),
		WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.1) }),
	}, root)
	make("ParticleEmitter", {
		Name = "WornSparks", Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(colors[1], colors[2]), LightEmission = 1, LightInfluence = 0,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) }), Lifetime = NumberRange.new(0.8, 1.6), Rate = 9, Speed = NumberRange.new(0.5, 1.5),
		SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, 1.5, 0),
	}, root)
end
local function join(owner: Player)
	owner.CharacterAdded:Connect(function(character)
		watchCharacter(owner, character)
		dress(owner)
	end)
	owner:GetAttributeChangedSignal("Trail"):Connect(function()
		dress(owner)
	end)
	if owner.Character then
		watchCharacter(owner, owner.Character)
		task.spawn(dress, owner)
	end
end
Players.PlayerAdded:Connect(join)
for _, owner in Players:GetPlayers() do
	join(owner)
end
