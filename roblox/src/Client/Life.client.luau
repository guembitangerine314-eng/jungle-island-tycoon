-- The jungle breathes: birds over the trees, butterflies and falling leaves near you, dust in the sun, fireflies at night.
-- All of it is drawn on this device only and costs a few dozen small parts.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local MeshKit = require(Shared:WaitForChild("MeshKit"))
local Eye = require(Shared:WaitForChild("Eye"))
local Quality = require(Shared:WaitForChild("Quality"))

MeshKit.wait()
local rgb = Color3.fromRGB
local rng = Random.new()
local stage = Instance.new("Folder")
stage.Name = "Life"
stage.Parent = workspace
local AWAY = CFrame.new(0, 30000, 0)

local moved, frames = {}, {}
local function put(part: BasePart, cf: CFrame)
	table.insert(moved, part)
	table.insert(frames, cf)
end
local function piece(shape: string, scale: number, color: Color3): BasePart
	local part = MeshKit.clone("u" .. shape)
	part.Size *= scale
	part.Color = color
	part.CastShadow = false
	part.CFrame = AWAY
	part.Parent = stage
	return part
end
local groundRay = RaycastParams.new()
groundRay.FilterType = Enum.RaycastFilterType.Include
groundRay.FilterDescendantsInstances = { workspace.Terrain }
groundRay.IgnoreWater = false
local function ground(x: number, y: number, z: number): number?
	local hit = workspace:Raycast(Vector3.new(x, y + 60, z), Vector3.new(0, -160, 0), groundRay)
	return hit and hit.Position.Y
end

----------------------------------------------------------------------------------------------------
-- birds: a white flock high up, and pairs of macaws crossing the valley
----------------------------------------------------------------------------------------------------
local FLOCKS = {
	{ count = 9, scale = 1.5, color = rgb(250, 250, 244), height = 118, radius = 230, speed = 0.085, flap = 5.5, gap = 7 },
	{ count = 4, scale = 1.15, color = rgb(226, 44, 40), height = 58, radius = 120, speed = 0.17, flap = 8.5, gap = 5 },
	{ count = 3, scale = 1.15, color = rgb(38, 112, 226), height = 66, radius = 150, speed = -0.15, flap = 8, gap = 5 },
}
local bodyAt, wingAt = MeshKit.centre("uBirdBody"), MeshKit.centre("uBirdWing")
for _, flock in FLOCKS do
	flock.birds, flock.turn = {}, rng:NextNumber(0, 6)
	for i = 1, flock.count do
		flock.birds[i] = {
			piece("BirdBody", flock.scale, flock.color), piece("BirdWing", flock.scale, flock.color), piece("BirdWing", flock.scale, flock.color),
			-- a loose V behind the leader
			side = (if i % 2 == 0 then 1 else -1) * (i // 2) * flock.gap * rng:NextNumber(0.85, 1.15), back = (i // 2) * flock.gap * 0.9, up = rng:NextNumber(-2, 2), beat = rng:NextNumber(0, 6),
		}
	end
end
local function flyBirds(t: number, dt: number, eye: Vector3)
	for _, flock in FLOCKS do
		-- the circle drifts after the player, so there is always something overhead
		flock.centre = if flock.centre then flock.centre:Lerp(eye, math.min(1, dt * 0.05)) else eye
		if (flock.centre - eye).Magnitude > 900 then
			flock.centre = eye
		end
		flock.turn += flock.speed * dt
		local a = flock.turn
		local wobble = 1 + 0.18 * math.sin(a * 2.3)
		local lead = Vector3.new(flock.centre.X + math.cos(a) * flock.radius * wobble, math.max(eye.Y, 20) + flock.height + math.sin(a * 1.7) * 9, flock.centre.Z + math.sin(a) * flock.radius * wobble)
		local dir = Vector3.new(-math.sin(a), 0, math.cos(a)) * math.sign(flock.speed)
		if not Eye.sees(lead, 40) then
			continue
		end
		local frame = CFrame.lookAt(lead, lead + dir) * CFrame.Angles(0, 0, -0.22 * math.sign(flock.speed))
		for _, bird in flock.birds do
			local s = flock.scale
			local beat = t * flock.flap + bird.beat
			-- a few strokes, then a glide
			local flap = math.sin(beat) * 0.62 * math.clamp(math.sin(t * 0.9 + bird.beat) * 2 + 1.2, 0.12, 1) + 0.12
			local at = frame * CFrame.new(bird.side, bird.up + math.sin(beat) * -0.25, bird.back)
			put(bird[1], at * CFrame.new(bodyAt * s))
			put(bird[2], at * CFrame.new(0.16 * s, 0.1 * s, -0.15 * s) * CFrame.Angles(0, 0, flap) * CFrame.new(wingAt * s))
			put(bird[3], at * CFrame.new(-0.16 * s, 0.1 * s, -0.15 * s) * CFrame.Angles(0, 0, math.pi - flap) * CFrame.new(wingAt * s))
		end
	end
end

----------------------------------------------------------------------------------------------------
-- butterflies and falling leaves around the player
----------------------------------------------------------------------------------------------------
local WINGS = { rgb(64, 150, 255), rgb(255, 176, 48), rgb(255, 250, 240), rgb(255, 112, 172), rgb(150, 232, 96) }
local FALL = { rgb(232, 178, 62), rgb(196, 214, 88), rgb(224, 120, 52), rgb(150, 190, 80) }
local flies, leaves = {}, {}
local wingMid, leafMid = MeshKit.centre("uButterfly"), MeshKit.centre("uLeaf")
for i = 1, 9 do
	local color, s = WINGS[(i - 1) % #WINGS + 1], rng:NextNumber(0.8, 1.15)
	flies[i] = { piece("Butterfly", s, color), piece("Butterfly", s, color), s = s, seed = rng:NextNumber(0, 60) }
end
for i = 1, 14 do
	leaves[i] = { piece("Leaf", rng:NextNumber(0.8, 1.3), FALL[(i - 1) % #FALL + 1]), seed = rng:NextNumber(0, 60) }
end
local function around(eye: CFrame, near: number, far: number): Vector3
	local a = math.atan2(eye.LookVector.Z, eye.LookVector.X) + rng:NextNumber(-1.2, 1.2)
	local d = rng:NextNumber(near, far)
	return Vector3.new(eye.X + math.cos(a) * d, eye.Y, eye.Z + math.sin(a) * d)
end
local function flutter(t: number, dt: number, eye: CFrame, jungle: boolean, day: boolean)
	local want = if day then ({ 3, 6, 9 })[Quality.level] else 0
	for i, fly in flies do
		if i > want then
			if fly.home then
				fly.home = nil
				put(fly[1], AWAY)
				put(fly[2], AWAY)
			end
			continue
		end
		if not fly.home or (fly.home - eye.Position).Magnitude > 75 then
			local p = around(eye, 14, 55)
			local y = ground(p.X, p.Y, p.Z)
			fly.home = y and Vector3.new(p.X, y + 2.6, p.Z)
			if not fly.home then
				continue
			end
		end
		local u = t * 0.42 + fly.seed
		local at = fly.home + Vector3.new(math.sin(u * 1.3) * 7 + math.sin(u * 3.1) * 1.6, math.sin(u * 2.2) * 1.3 + math.sin(t * 9 + fly.seed) * 0.16, math.cos(u * 0.9) * 7 + math.cos(u * 2.7) * 1.6)
		local before = fly.at or at - Vector3.zAxis
		local dir = (at - before) * Vector3.new(1, 0, 1)
		fly.at = at
		fly.face = if dir.Magnitude > 1e-3 then (fly.face or dir.Unit):Lerp(dir.Unit, math.min(1, dt * 6)) else fly.face or Vector3.zAxis
		if not Eye.sees(at, 2) then
			continue
		end
		local frame = CFrame.lookAt(at, at + fly.face) * CFrame.Angles(0.25, 0, 0)
		local flap = 0.35 + math.abs(math.sin(t * 13 + fly.seed)) * 0.95
		put(fly[1], frame * CFrame.Angles(0, 0, flap) * CFrame.new(wingMid * fly.s))
		put(fly[2], frame * CFrame.Angles(0, 0, math.pi - flap) * CFrame.new(wingMid * fly.s))
	end
	local falling = if jungle then ({ 0, 7, 14 })[Quality.level] else 0
	for i, leaf in leaves do
		if i > falling then
			if leaf.at then
				leaf.at = nil
				put(leaf[1], AWAY)
			end
			continue
		end
		if not leaf.at or leaf.at.Y < leaf.floor or (leaf.at - eye.Position).Magnitude > 90 then
			local p = around(eye, 8, 60)
			leaf.floor = (ground(p.X, p.Y, p.Z) or p.Y - 6) + 0.1
			leaf.at = Vector3.new(p.X, leaf.floor + rng:NextNumber(if leaf.old then 24 else 2, 30), p.Z)
			leaf.old = true
		end
		local u = t + leaf.seed
		leaf.at -= Vector3.new(math.sin(u * 1.7) * 2.2 - 0.8, 3.1 + math.sin(u * 3.4) * 1.1, math.cos(u * 1.3) * 1.8) * dt
		if Eye.sees(leaf.at, 2) then
			put(leaf[1], CFrame.new(leaf.at) * CFrame.Angles(math.sin(u * 1.7) * 0.9, u * 0.8, math.cos(u * 2.1) * 0.9) * CFrame.new(leafMid))
		end
	end
end

----------------------------------------------------------------------------------------------------
-- dust in the light by day, fireflies by night
----------------------------------------------------------------------------------------------------
local air = Instance.new("Part")
air.Name = "Air"
air.Size = Vector3.new(70, 22, 70)
air.Transparency = 1
air.Anchored = true
air.CanCollide = false
air.CanQuery = false
air.CanTouch = false
air.CastShadow = false
air.Parent = stage
local function emitter(props)
	local e = Instance.new("ParticleEmitter")
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.LightInfluence = 0
	e.Enabled = false
	for k, v in props do
		(e :: any)[k] = v
	end
	e.Parent = air
	return e
end
local FADE = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.35), NumberSequenceKeypoint.new(0.75, 0.35), NumberSequenceKeypoint.new(1, 1) })
local dust = emitter({ Name = "Dust", Color = ColorSequence.new(rgb(255, 244, 206)), Size = NumberSequence.new(0.09), Transparency = FADE, LightEmission = 0.7, Lifetime = NumberRange.new(5, 8), Speed = NumberRange.new(0.2, 0.7), SpreadAngle = Vector2.new(180, 180) })
local BLINK = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0), NumberSequenceKeypoint.new(0.35, 0.8), NumberSequenceKeypoint.new(0.55, 0), NumberSequenceKeypoint.new(0.8, 0.7), NumberSequenceKeypoint.new(1, 1) })
local fireflies = emitter({ Name = "Fireflies", Color = ColorSequence.new(rgb(214, 255, 120), rgb(255, 232, 110)), Size = NumberSequence.new(0.34), Transparency = BLINK, LightEmission = 1, Brightness = 3, Lifetime = NumberRange.new(4, 7), Speed = NumberRange.new(0.6, 1.6), SpreadAngle = Vector2.new(180, 180) })

----------------------------------------------------------------------------------------------------
-- shafts of sunlight between the trees. Each has its own place in the jungle; the nearest few are drawn
----------------------------------------------------------------------------------------------------
local GAP = 46
local SHAFTS = { 0, 5, 9 } -- by quality level
-- light falls in shafts only where there are crowns to break it
local woods = {} -- [key of a 40-stud square] = how many tall trees stand in it
do
	local trees = require(Shared:WaitForChild("Forest")).load()
	for i = 1, trees.count do
		local kind = trees.kind[i]
		if kind == "CanopyTree" or kind == "EmergentTree" or kind == "Bamboo" then
			local k = (trees.x[i] // 40) * 4096 + trees.z[i] // 40
			woods[k] = (woods[k] or 0) + 1
		end
	end
end
local function wooded(x: number, z: number): boolean
	local n = 0
	for dx = -20, 20, 40 do
		for dz = -20, 20, 40 do
			n += woods[((x + dx) // 40) * 4096 + (z + dz) // 40] or 0
		end
	end
	return n >= 3
end
local holder = Instance.new("Part")
holder.Name = "Shafts"
holder.Size = Vector3.one
holder.CFrame = CFrame.identity
holder.Transparency = 1
holder.Anchored = true
holder.CanCollide, holder.CanQuery, holder.CanTouch, holder.CastShadow = false, false, false, false
holder.Parent = stage
local shafts, freeShafts = {}, {} -- [key of its place] = { beam, foot, head, at, shown }
local function newShaft()
	local foot, head = Instance.new("Attachment"), Instance.new("Attachment")
	foot.Parent, head.Parent = holder, holder
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = foot, head
	beam.Texture = "rbxasset://textures/particles/smoke_main.dds"
	beam.TextureMode = Enum.TextureMode.Stretch
	beam.TextureLength = 1
	beam.TextureSpeed = 0
	beam.FaceCamera = true
	beam.Segments = 1
	beam.LightEmission, beam.LightInfluence, beam.Brightness = 1, 0, 2.2
	beam.Color = ColorSequence.new(rgb(255, 238, 186))
	beam.Transparency = NumberSequence.new(1)
	beam.Parent = holder
	return { beam = beam, foot = foot, head = head, at = Vector3.zero, shown = 0 }
end
local function place(eye: Vector3, on: boolean)
	local want = if on then SHAFTS[Quality.level] else 0
	local spots = {}
	if want > 0 then
		local mx, mz = math.floor(eye.X / GAP), math.floor(eye.Z / GAP)
		for dx = -3, 3 do
			for dz = -3, 3 do
				local cx, cz = mx + dx, mz + dz
				local h = bit32.bxor(cx * 73856093, cz * 19349663) % 1009
				if h < 520 then
					local x, z = (cx + 0.2 + h % 7 / 10) * GAP, (cz + 0.2 + h % 11 / 18) * GAP
					local d = math.sqrt((x - eye.X) ^ 2 + (z - eye.Z) ^ 2)
					if d < 125 and wooded(x, z) then
						table.insert(spots, { cx * 4096 + cz, d, x, z, h })
					end
				end
			end
		end
		table.sort(spots, function(a, b)
			return a[2] < b[2]
		end)
	end
	local keep = {}
	for i = 1, math.min(want, #spots) do
		keep[spots[i][1]] = spots[i]
	end
	for key, shaft in shafts do
		if not keep[key] and shaft.shown < 0.02 then
			shaft.beam.Enabled = false
			shafts[key] = nil
			table.insert(freeShafts, shaft)
		end
		shaft.keep = keep[key] ~= nil
	end
	local sun = Lighting:GetSunDirection()
	sun = Vector3.new(sun.X, math.max(sun.Y, 0.45), sun.Z).Unit
	for key, spot in keep do
		if not shafts[key] then
			local y = ground(spot[3], eye.Y, spot[4])
			if y then
				local shaft = table.remove(freeShafts) or newShaft()
				shaft.at, shaft.keep, shaft.shown = Vector3.new(spot[3], y, spot[4]), true, 0
				shaft.foot.Position, shaft.head.Position = shaft.at - sun * 12, shaft.at + sun * (74 + spot[5] % 20)
				shaft.beam.Width0, shaft.beam.Width1 = 15 + spot[5] % 8, 11 + spot[5] % 6
				shaft.beam.Enabled = true
				shafts[key] = shaft
			end
		end
	end
end
local function shine(dt: number, eye: Vector3)
	for _, shaft in shafts do
		local d = ((shaft.at - eye) * Vector3.new(1, 0, 1)).Magnitude
		local goal = if shaft.keep then math.clamp((d - 9) / 22, 0, 1) * math.clamp((122 - d) / 34, 0, 1) else 0
		local now = shaft.shown + math.clamp(goal - shaft.shown, -dt * 1.2, dt * 1.2)
		if math.abs(now - shaft.shown) > 0.004 or (now == goal and shaft.shown ~= goal) then
			shaft.shown = now
			local t = 1 - now * 0.92
			shaft.beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, t), NumberSequenceKeypoint.new(0.6, t), NumberSequenceKeypoint.new(1, 1) })
		end
	end
end

local world = workspace:WaitForChild("World")
local HUB = world:GetAttribute("Hub") :: Vector3
local nextLook = 0
local jungle, day = false, true
local waited = 0
RunService.RenderStepped:Connect(function(dt)
	waited += dt
	if waited < 1 / 32 or not Eye.update() then
		return
	end
	dt, waited = math.min(waited, 0.1), 0
	local eye = workspace.CurrentCamera.CFrame
	local t = os.clock()
	if t > nextLook then
		nextLook = t + 0.5
		day = Lighting.ClockTime > 6 and Lighting.ClockTime < 18
		local far = ((eye.Position - HUB) * Vector3.new(1, 0, 1)).Magnitude
		jungle = far > 200 and far < 1500
		local k = Quality.level
		dust.Rate = ({ 3, 7, 12 })[k]
		fireflies.Rate = ({ 5, 11, 20 })[k]
		dust.Enabled, fireflies.Enabled = day, not day
		place(eye.Position, day and jungle and ReplicatedStorage:GetAttribute("Event") ~= "monsoon")
	end
	air.CFrame = CFrame.new(eye.Position + eye.LookVector * Vector3.new(26, 0, 26))
	table.clear(moved)
	table.clear(frames)
	flyBirds(t, dt, eye.Position)
	flutter(t, dt, eye, jungle, day)
	shine(dt, eye.Position)
	if #moved > 0 then
		workspace:BulkMoveTo(moved, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)
