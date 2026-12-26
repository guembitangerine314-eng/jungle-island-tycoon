-- The glow a player wears for the rarest thing they ever found. The server only says how strong (AuraLevel 0 to 5) and which
-- colour; every device draws it by itself, and only for players close enough to see.
-- 1: a ring of light at the feet. 2: sparks rise from it. 3: two lights circle the player. 4: four, and a second ring.
-- 5: pillars of light all round.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local NEAR = 170 -- studs

local function make(class: string, props, parent: Instance?)
	local inst = Instance.new(class)
	for key, value in props do
		(inst :: any)[key] = value
	end
	inst.Parent = parent
	return inst
end

local auras = {} -- [Player] = what is drawn for them

local function clear(player: Player)
	local a = auras[player]
	if a then
		a.base:Destroy()
		for _, orb in a.orbs do
			orb:Destroy()
		end
		auras[player] = nil
	end
end

local function build(player: Player, level: number, color: Color3)
	local base = make("Part", { Name = "Aura", Size = Vector3.new(1, 0.2, 1), Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, workspace)
	local pale = color:Lerp(Color3.new(1, 1, 1), 0.45)
	local a = { base = base, orbs = {}, level = level, color = color, spin = math.random() * 6 }
	local function ring(size: number, rate: number, life: number)
		make("ParticleEmitter", {
			Texture = "rbxasset://textures/particles/explosion01_shockwave_main.dds", Color = ColorSequence.new(pale, color), LightEmission = 0.9, LightInfluence = 0,
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size * 0.72), NumberSequenceKeypoint.new(1, size) }),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.25), NumberSequenceKeypoint.new(0.7, 0.45), NumberSequenceKeypoint.new(1, 1) }),
			Lifetime = NumberRange.new(life), Rate = rate, Speed = NumberRange.new(0.02), EmissionDirection = Enum.NormalId.Top, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
			LockedToPart = true, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(30), ZOffset = 0.2,
		}, base)
	end
	ring(5.4 + level * 0.5, 1.6, 1.5)
	make("PointLight", { Color = color, Range = 7 + level * 2.5, Brightness = 0.45 + level * 0.15, Shadows = false }, base)
	if level >= 2 then
		local wide = make("Part", { Name = "Sparks", Size = Vector3.new(4.5, 0.2, 4.5), Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, base)
		a.wide = wide
		make("ParticleEmitter", {
			Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(pale, color), LightEmission = 1, LightInfluence = 0,
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.28 + level * 0.04), NumberSequenceKeypoint.new(1, 0) }),
			Transparency = NumberSequence.new(0.1), Lifetime = NumberRange.new(1, 1.9), Rate = 5 + level * 5, Speed = NumberRange.new(2.4, 4.6), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(8, 8),
			RotSpeed = NumberRange.new(-120, 120), Rotation = NumberRange.new(0, 360),
		}, wide)
	end
	if level >= 3 then
		for i = 1, if level >= 4 then 4 else 2 do
			local orb = make("Part", { Name = "AuraLight", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.38, Material = Enum.Material.Neon, Color = pale, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, workspace)
			local top = make("Attachment", { Position = Vector3.new(0, 0.17, 0) }, orb)
			local bottom = make("Attachment", { Position = Vector3.new(0, -0.17, 0) }, orb)
			make("Trail", { Attachment0 = top, Attachment1 = bottom, Lifetime = 0.55, FaceCamera = true, LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(pale, color), Transparency = NumberSequence.new(0.15, 1), WidthScale = NumberSequence.new(1, 0), MinLength = 0.02 }, orb)
			a.orbs[i] = orb
		end
	end
	if level >= 4 then
		ring(9.5, 0.9, 2.2)
	end
	if level >= 5 then
		a.pillars = {}
		for i = 1, 6 do
			local low = make("Attachment", {}, base)
			local high = make("Attachment", {}, base)
			make("Beam", { Attachment0 = low, Attachment1 = high, Width0 = 0.9, Width1 = 0.5, FaceCamera = true, LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(pale, color), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.4, 0.7), NumberSequenceKeypoint.new(1, 1) }), Segments = 1 }, base)
			a.pillars[i] = { low, high }
		end
	end
	auras[player] = a
end

RunService.Heartbeat:Connect(function(dt)
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	for _, player in Players:GetPlayers() do
		local level = player:GetAttribute("AuraLevel") or 0
		local color = player:GetAttribute("AuraColor")
		local character = player.Character
		local body = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local shown = level > 0 and typeof(color) == "Color3" and body ~= nil and humanoid ~= nil and humanoid.Health > 0 and (body.Position - eye).Magnitude < NEAR
		local a = auras[player]
		if a and (not shown or a.level ~= level or a.color ~= color) then
			clear(player)
			a = nil
		end
		if shown and not a then
			build(player, level, color)
			a = auras[player]
		end
		if a and body and humanoid then
			a.spin += dt
			local feet = body.Position - Vector3.new(0, body.Size.Y / 2 + humanoid.HipHeight - 0.15, 0)
			a.base.CFrame = CFrame.new(feet)
			if a.wide then
				a.wide.CFrame = CFrame.new(feet)
			end
			for i, orb in a.orbs do
				local turn = a.spin * 2.1 + i * math.pi * 2 / #a.orbs
				local high = 2.6 + math.sin(a.spin * 1.7 + i * 1.3) * 1.5
				orb.CFrame = CFrame.new(feet + Vector3.new(math.cos(turn) * 2.7, high, math.sin(turn) * 2.7))
			end
			for i, pair in a.pillars or {} do
				local turn = a.spin * 0.6 + i * math.pi / 3
				local at = Vector3.new(math.cos(turn) * 3.1, 0, math.sin(turn) * 3.1)
				pair[1].Position = at
				pair[2].Position = at + Vector3.new(0, 5.5 + math.sin(a.spin * 2 + i) * 1.6, 0)
			end
		end
	end
end)
Players.PlayerRemoving:Connect(clear)
