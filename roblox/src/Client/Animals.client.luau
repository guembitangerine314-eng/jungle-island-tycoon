-- Draws every animal on this device: wild ones, carcasses, the ones in pens and the ones players carry overhead.
-- The server moves unseen parts ten times a second; here the bodies glide after them and their legs, heads and tails move.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local AnimalModels = require(Shared:WaitForChild("AnimalModels"))
local Eye = require(Shared:WaitForChild("Eye"))
local Quality = require(Shared:WaitForChild("Quality"))
local NotifyRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Notify")

local player = Players.LocalPlayer
local source = workspace:WaitForChild("Animals")
local stage = Instance.new("Folder")
stage.Name = "AnimalBodies"
stage.Parent = workspace

local SIGHT = { 32, 46, 60 } -- how far off an animal is drawn, in its own lengths, by quality level
local OUTLINE = Color3.fromRGB(46, 34, 24)

local function textLabel(parent: Instance, size: UDim2, position: UDim2, textSize: number, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = size
	label.Position = position
	label.Font = Enum.Font.FredokaOne
	label.TextSize = textSize
	label.TextColor3 = color
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = OUTLINE
	label.Text = ""
	label.Parent = parent
	return label
end

local function tag(part: BasePart, spec, height: number)
	local gui = Instance.new("BillboardGui")
	gui.Adornee = part
	gui.Size = UDim2.fromOffset(200, 50)
	gui.StudsOffsetWorldSpace = Vector3.new(0, height - part.Size.Y / 2 + 1.6, 0)
	gui.MaxDistance = 60 + height * 6
	gui.LightInfluence = 0
	gui.Parent = part
	local tier = GameData.TIERS[spec.tier]
	local name = textLabel(gui, UDim2.new(1, 0, 0, 20), UDim2.new(), 16, Color3.new(1, 1, 1))
	name.Text = spec.name
	local line = textLabel(gui, UDim2.new(1, 0, 0, 16), UDim2.fromOffset(0, 18), 14, tier.color)
	line.Text = tier.name
	local back = Instance.new("Frame")
	back.Size = UDim2.fromOffset(110, 9)
	back.Position = UDim2.new(0.5, -55, 0, 37)
	back.BackgroundColor3 = OUTLINE
	back.BorderSizePixel = 0
	back.Visible = false
	back.Parent = gui
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = back
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(1, -4, 1, -4)
	fill.Position = UDim2.fromOffset(2, 2)
	fill.BackgroundColor3 = Color3.fromRGB(214, 66, 48)
	fill.BorderSizePixel = 0
	fill.Parent = back
	round:Clone().Parent = fill
	return { gui = gui, line = line, back = back, fill = fill }
end

----------------------------------------------------------------------------------------------------
-- bodies
----------------------------------------------------------------------------------------------------
local bodies = {} -- [server part] = body

local function flash(body)
	for _, entry in body.rig.parts do
		local p = entry.part
		p.Color = Color3.fromRGB(255, 96, 84) -- the paint of the body, reddened for a moment
		TweenService:Create(p, TweenInfo.new(0.28), { Color = Color3.new(1, 1, 1) }):Play()
	end
end

local function addBody(part: Instance)
	if not part:IsA("BasePart") or bodies[part] then
		return
	end
	local spec = GameData.creatureById[part:GetAttribute("Species")]
	if not spec then
		return
	end
	local body = {
		spec = spec, rig = nil, tag = nil, pos = nil, yaw = 0, walk = math.random() * 6, connections = {}, seed = math.random() * 100,
		length = AnimalModels.length(spec.id), due = 0, dt = 0, -- when it is moved next, and the time since it was
	}
	bodies[part] = body
	table.insert(body.connections, part:GetAttributeChangedSignal("Hits"):Connect(function()
		if body.rig then
			flash(body)
		end
		if body.tag then
			local hp, max = part:GetAttribute("Hp") or 0, part:GetAttribute("MaxHp") or 1
			body.tag.back.Visible = true
			TweenService:Create(body.tag.fill, TweenInfo.new(0.15), { Size = UDim2.new(math.clamp(hp / max, 0, 1), -4, 1, -4) }):Play()
		end
	end))
end
local function dropDrawing(body)
	if body.rig then
		body.rig.model:Destroy()
		body.rig = nil
		body.rested = nil
	end
	if body.tag then
		body.tag.gui:Destroy()
		body.tag = nil
	end
end
local function removeBody(part: Instance)
	local body = bodies[part]
	if body then
		bodies[part] = nil
		for _, c in body.connections do
			c:Disconnect()
		end
		dropDrawing(body)
	end
end
source.ChildAdded:Connect(addBody)
source.ChildRemoved:Connect(removeBody)
for _, part in source:GetChildren() do
	addBody(part)
end

local function draw(part: BasePart, body)
	local rig = AnimalModels.build(body.spec.id)
	if part:GetAttribute("State") == "pen" and rig.length > 18 then
		-- the giants are shown smaller in a pen, or they would stand through the fence
		local fit = 18 / rig.length
		rig.model:Destroy()
		rig = AnimalModels.build(body.spec.id, fit)
	end
	rig.model.Parent = stage
	body.rig = rig
	body.tag = tag(part, body.spec, rig.height)
	local state = part:GetAttribute("State")
	local surface = part:GetAttribute("Surface")
	if surface then
		-- the name floats above the water and only shows up close, or a busy pool is all names
		body.tag.gui.StudsOffsetWorldSpace = Vector3.new(0, surface - part.Position.Y + 2.4, 0)
		body.tag.gui.MaxDistance = 38
	end
	if state == "pen" then
		body.tag.line.Text = part:GetAttribute("Earns") or ""
	elseif state == "dead" then
		body.tag.gui.Enabled = false
	else
		local hp, max = part:GetAttribute("Hp") or 1, part:GetAttribute("MaxHp") or 1
		if hp < max then
			body.tag.back.Visible = true
			body.tag.fill.Size = UDim2.new(math.clamp(hp / max, 0, 1), -4, 1, -4)
		end
	end
end

-- where the joints are for this body at this moment
local function movesOf(body, state: string, t: number, speed: number)
	local rig, moves = body.rig, body.moves
	if not moves then
		moves = {}
		body.moves = moves
	end
	local stride = math.clamp(speed / 9, 0, 1)
	for name, j in rig.joints do
		if j.kind == "leg" then
			moves[name] = CFrame.Angles(math.sin(body.walk + j.phase) * 0.7 * stride, 0, 0)
		elseif j.kind == "tail" then
			moves[name] = CFrame.Angles(math.sin(t * 1.3 + body.seed) * 0.08, math.sin(t * 2 + body.seed) * 0.3, 0)
		elseif j.kind == "head" then
			local nod = math.sin(t * 1.1 + body.seed) * 0.05 + math.sin(body.walk * 2) * 0.04 * stride
			local side = math.sin(t * 0.5 + body.seed) * 0.16 * (1 - stride)
			if state == "windup" then
				nod, side = 0.38, 0
			elseif state == "strike" then
				nod, side = -0.42, 0
			end
			moves[name] = CFrame.Angles(nod, side, 0)
		elseif j.kind == "fin" then
			moves[name] = CFrame.Angles(0, math.sin(t * (4 + speed * 0.8) + body.seed) * 0.34, 0)
		elseif j.kind == "paddle" then
			moves[name] = CFrame.Angles(0, 0, math.sin(t * 2.6 + body.seed) * 0.32 * j.amp)
		elseif j.kind == "seg" then
			local wave = t * (1.5 + speed * 0.5) - j.phase
			moves[name] = CFrame.new(math.sin(wave) * j.amp, 0, 0) * CFrame.Angles(0, -math.atan(math.cos(wave) * j.amp * j.turn), 0)
		end
	end
	return moves
end

local batchParts, batchFrames = {}, {}

local function updateBody(part: BasePart, body, dt: number, t: number)
	if not body.rig then
		draw(part, body)
		body.half = Vector3.new(0, part.Size.Y / 2, 0)
	end
	local ground = part.Position - body.half
	local state = part:GetAttribute("State")
	local _, targetYaw = part.CFrame:ToOrientation()
	local surface = part:GetAttribute("Surface")
	if surface then
		ground = Vector3.new(ground.X, surface - body.rig.height * 0.93, ground.Z)
	end

	if state == "pen" or state == "swim" then
		-- stroll around the spot: a slow loop unique to each animal (fish get more room)
		local room = if state == "swim" then 6.5 else math.max(0.6, 6 - body.spec.r * 0.55)
		local w = t * (body.spec.walk / 14) + body.seed
		local offset = Vector3.new(math.sin(w) * room, 0, math.sin(w * 0.63 + body.seed) * room)
		local goal = ground + offset
		local last = body.pos or goal
		local moved = goal - last
		local speed = moved.Magnitude / math.max(dt, 1e-3)
		if moved.Magnitude > 1e-3 then
			local want = math.atan2(-moved.X, -moved.Z)
			local diff = (want - body.yaw + math.pi) % (2 * math.pi) - math.pi
			body.yaw += diff * math.min(1, dt * 3)
		end
		if state == "swim" and moved.Magnitude > 1.5 then
			-- it was just let off a hook or has only now come into view: glide back, do not jump
			goal = last:Lerp(goal, 1 - math.exp(-dt * 1.5))
			speed = math.min(speed, 8)
		end
		body.pos = goal
		body.walk += speed * dt * 1.6
		AnimalModels.pose(body.rig, CFrame.new(goal) * CFrame.Angles(0, body.yaw, 0), movesOf(body, state, t, speed), batchParts, batchFrames)
		return
	end

	local pos = body.pos or ground
	if (ground - pos).Magnitude > 60 then
		pos = ground
	end
	local nextPos = pos:Lerp(ground, 1 - math.exp(-dt * 11))
	local speed = (nextPos - pos).Magnitude / math.max(dt, 1e-3)
	body.speed = (body.speed or 0) + (speed - (body.speed or 0)) * math.min(1, dt * 8)
	body.pos = nextPos
	local diff = (targetYaw - body.yaw + math.pi) % (2 * math.pi) - math.pi
	body.yaw += diff * (1 - math.exp(-dt * 10))
	body.walk += body.speed * dt * math.clamp(2.4 / body.spec.r, 0.35, 1.7)

	local base = CFrame.new(nextPos) * CFrame.Angles(0, body.yaw, 0)
	if state == "dead" then
		if body.rested and (body.rested - ground).Magnitude < 0.02 then
			return -- it lies still
		end
		body.fall = math.min(1, (body.fall or 0) + dt * 3)
		body.rested = if body.fall == 1 and (nextPos - ground).Magnitude < 0.05 then ground else nil
		base *= CFrame.new(0, body.spec.r * 0.35 * body.fall, 0) * CFrame.Angles(0, 0, math.rad(86) * body.fall)
		AnimalModels.pose(body.rig, base, nil, batchParts, batchFrames)
		return
	end
	if state ~= body.lastState then
		body.lastState = state
		body.stateAt = t
	end
	local since = t - (body.stateAt or t)
	if state == "windup" then
		-- it draws back before it strikes: this is the warning
		local k = math.min(1, since / 0.25)
		base *= CFrame.new(0, -body.spec.r * 0.1 * k, body.spec.r * 0.45 * k) * CFrame.Angles(math.rad(7) * k, 0, 0)
	elseif state == "strike" then
		local k = math.sin(math.min(1, since / 0.4) * math.pi)
		base *= CFrame.new(0, body.spec.r * 0.12 * k, -(body.spec.range or 3) * 0.75 * k) * CFrame.Angles(math.rad(-8) * k, 0, 0)
	end
	AnimalModels.pose(body.rig, base, movesOf(body, state, t, body.speed), batchParts, batchFrames)
end

----------------------------------------------------------------------------------------------------
-- fishing floats: they ride the water, twitch when a fish noses them and go under on a bite
----------------------------------------------------------------------------------------------------
local floatFolder = workspace:WaitForChild("Floats")
local floatHome = {} -- [float] = where the server put it
floatFolder.ChildRemoved:Connect(function(float)
	floatHome[float] = nil
end)
local function updateFloats(t: number)
	for _, float in floatFolder:GetChildren() do
		if float:IsA("BasePart") then
			local home = floatHome[float]
			if not home then
				home = float.Position
				floatHome[float] = home
			end
			local y = math.sin(t * 2.2 + home.X) * 0.1
			if float:GetAttribute("Bite") then
				y = -0.95 + math.sin(t * 24) * 0.16
			elseif float:GetAttribute("Nibble") then
				y -= math.max(0, math.sin(t * 9)) * 0.28
			end
			float.CFrame = CFrame.new(home + Vector3.new(0, y, 0)) * CFrame.Angles(math.sin(t * 1.7) * 0.16, 0, math.cos(t * 1.4) * 0.16)
		end
	end
end

----------------------------------------------------------------------------------------------------
-- animals carried overhead
----------------------------------------------------------------------------------------------------
local carried = {} -- [Player] = { id, rig, scale }

local function updateCarried(t: number)
	for _, other in Players:GetPlayers() do
		local character = other.Character
		local id = character and character:GetAttribute("Carrying")
		local entry = carried[other]
		if entry and entry.id ~= id then
			entry.rig.model:Destroy()
			carried[other] = nil
			entry = nil
		end
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local head = character and character:FindFirstChild("Head")
		local title = head and head:FindFirstChild("TitleTag")
		if title and title:IsA("BillboardGui") then
			title.Enabled = id == nil -- the animal is where the title would be
		end
		if id and root and GameData.animalById[id] then
			if not entry then
				local rig = AnimalModels.build(id)
				-- giants are drawn small enough to carry
				local fit = math.min(1, 9 / rig.length)
				if fit < 1 then
					rig.model:Destroy()
					rig = AnimalModels.build(id, fit)
				end
				rig.model.Parent = stage
				entry = { id = id, rig = rig }
				carried[other] = entry
			end
			local rig = entry.rig
			local base = root.CFrame * CFrame.new(0, 2.5 + math.sin(t * 5) * 0.05, 0) * CFrame.Angles(0, math.rad(90), 0) * CFrame.new(0, 0, rig.length * 0.04)
			AnimalModels.pose(rig, base, nil, batchParts, batchFrames)
		end
	end
end
Players.PlayerRemoving:Connect(function(other)
	local entry = carried[other]
	if entry then
		entry.rig.model:Destroy()
		carried[other] = nil
	end
end)

-- arms up while carrying: set after the walk animation has been applied for the frame
RunService.Stepped:Connect(function()
	for _, other in Players:GetPlayers() do
		local character = other.Character
		if character and character:GetAttribute("Carrying") then
			local holding = character:FindFirstChildOfClass("Tool") ~= nil
			for _, side in { "Left", "Right" } do
				local upper = character:FindFirstChild(side .. "UpperArm")
				local shoulder = upper and upper:FindFirstChild(side .. "Shoulder")
				if shoulder and not (holding and side == "Right") then
					(shoulder :: any).Transform = CFrame.Angles(math.rad(172), 0, 0)
				end
			end
		end
	end
end)

-- Close and in the picture: every frame. Smaller in the picture: less often. Behind the camera: five times a second.
local function redraw(part: BasePart, body, t: number, sight: number)
	local at = part.Position
	local far = (at - Eye.at).Magnitude
	local reach = math.clamp(body.length * sight, 130, 460)
	if far > reach + (if body.rig then 18 else 0) then
		if body.rig then
			dropDrawing(body)
		end
		body.pos = nil
		body.due = t + 0.3 + math.min((far - reach) / 100, 2)
		return
	end
	local size = far / body.length
	body.due = t + (if not Eye.sees(at, body.length) then 0.2 elseif size < 13 then 0 elseif size < 26 then 1 / 32 elseif size < 50 then 1 / 16 else 1 / 9)
	updateBody(part, body, math.min(body.dt, 0.4), t)
	body.dt = 0
end

local lastJump = 0
RunService.RenderStepped:Connect(function(dt)
	if not Eye.update() then
		return
	end
	local t = os.clock()
	table.clear(batchParts)
	table.clear(batchFrames)
	local sight = SIGHT[Quality.level]
	local all = Eye.jumped ~= lastJump
	lastJump = Eye.jumped
	for part, body in bodies do
		body.dt += dt
		if all or t >= body.due then
			redraw(part :: BasePart, body, t, sight)
		end
	end
	updateCarried(t)
	updateFloats(t)
	if #batchParts > 0 then
		workspace:BulkMoveTo(batchParts, batchFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)

----------------------------------------------------------------------------------------------------
-- hits you land, and the swing itself
----------------------------------------------------------------------------------------------------
-- "Click!" over the float, with a bar that runs out
local function showBite(info)
	local anchor = Instance.new("Attachment")
	anchor.WorldPosition = info.at + Vector3.new(0, 2.6, 0)
	anchor.Parent = workspace.Terrain
	local gui = Instance.new("BillboardGui")
	gui.Name = "Bite"
	gui.Adornee = anchor
	gui.Size = UDim2.fromOffset(170, 66)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Parent = anchor
	local word = textLabel(gui, UDim2.new(1, 0, 0, 44), UDim2.new(), 38, Color3.fromRGB(255, 214, 80))
	word.Text = if game:GetService("UserInputService").TouchEnabled then "Tap!" else "Click!"
	local back = Instance.new("Frame")
	back.Size = UDim2.fromOffset(130, 12)
	back.Position = UDim2.new(0.5, -65, 0, 48)
	back.BackgroundColor3 = OUTLINE
	back.BorderSizePixel = 0
	back.Parent = gui
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -4, 1, -4)
	bar.Position = UDim2.fromOffset(2, 2)
	bar.BackgroundColor3 = Color3.fromRGB(255, 214, 80)
	bar.BorderSizePixel = 0
	bar.Parent = back
	TweenService:Create(bar, TweenInfo.new(info.window, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 1, -4) }):Play()
	local ends = os.clock() + info.window
	while os.clock() < ends do
		-- gone as soon as the line is in
		local mine = false
		for _, float in floatFolder:GetChildren() do
			if float:GetAttribute("Owner") == player.UserId then
				mine = true
			end
		end
		if not mine then
			break
		end
		task.wait(0.05)
	end
	anchor:Destroy()
end

NotifyRemote.OnClientEvent:Connect(function(info)
	if info.kind == "bite" then
		showBite(info)
		return
	end
	if info.kind ~= "hit" and not (info.kind == "felled" and info.by == player.UserId) then
		return
	end
	if info.kind == "felled" then
		info = { at = info.at + Vector3.new(0, 7, 0), text = "+" .. GameData.commas(info.coins) .. " coins" }
	end
	local anchor = Instance.new("Attachment")
	anchor.WorldPosition = info.at + Vector3.new(math.random() * 2 - 1, 0, math.random() * 2 - 1)
	anchor.Parent = workspace.Terrain
	local gui = Instance.new("BillboardGui")
	gui.Adornee = anchor
	gui.Size = UDim2.fromOffset(120, 40)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Parent = anchor
	local number = textLabel(gui, UDim2.fromScale(1, 1), UDim2.new(), 26, if info.wood then Color3.fromRGB(226, 190, 140) else Color3.fromRGB(255, 226, 120))
	number.Text = info.text or GameData.commas(info.dmg)
	TweenService:Create(gui, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffsetWorldSpace = Vector3.new(0, 3, 0) }):Play()
	TweenService:Create(number, TweenInfo.new(0.7), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(0.75, function()
		anchor:Destroy()
	end)
end)

local function watchTool(tool: Instance)
	if not tool:IsA("Tool") or tool:GetAttribute("Weapon") == nil or tool:GetAttribute("Watched") then
		return
	end
	tool:SetAttribute("Watched", true)
	local last = 0
	tool.Activated:Connect(function()
		local now = os.clock()
		if now - last < (tool:GetAttribute("Cooldown") or 0.55) then
			return
		end
		last = now
		-- the stock R15 Animate script plays a slash when it sees this value
		local anim = Instance.new("StringValue")
		anim.Name = "toolanim"
		anim.Value = "Slash"
		anim.Parent = tool
	end)
end
local function watchCharacter(character: Model)
	character.ChildAdded:Connect(watchTool)
	for _, child in character:GetChildren() do
		watchTool(child)
	end
end
player.CharacterAdded:Connect(watchCharacter)
if player.Character then
	watchCharacter(player.Character)
end
