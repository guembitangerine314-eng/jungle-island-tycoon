-- Run in Edit mode after BuildTerrain and BuildTrees. Builds the island's landmarks where the web prototype has them:
-- the Forgotten Temple, four bridges, the fishing dock, the crater's lava and smoke, the waterfall and the shipwreck.
-- Called with the decoded sites.json. Sizes and positions follow the prototype's builders (one unit = one stud).
local sites = ...

local world = workspace:WaitForChild("World")
local old = world:FindFirstChild("Landmarks")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "Landmarks"
folder.Parent = world

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = { workspace.Terrain }
rayParams.IgnoreWater = true
local function ground(x: number, z: number): number
	local hit = workspace:Raycast(Vector3.new(x, 500, z), Vector3.new(0, -600, 0), rayParams)
	return if hit then hit.Position.Y else -40
end

local function hex(n: number): Color3
	return Color3.fromRGB(bit32.rshift(n, 16), bit32.band(bit32.rshift(n, 8), 255), bit32.band(n, 255))
end

local noGrow = {} -- { x, z, r }: trees standing here are removed

-- `clear`: wild plants do not grow within this many studs of the landmark's centre
local function landmark(name: string, title: string, x: number, z: number, clear: number?): Model
	local m = Instance.new("Model")
	m.Name = name
	m:SetAttribute("Title", title)
	m:SetAttribute("Clear", clear or 0)
	m:SetAttribute("At", Vector3.new(x, ground(x, z), z))
	m.Parent = folder
	return m
end

local function finish(p: BasePart, parent: Instance, color: number, material: Enum.Material?)
	p.Color = hex(color)
	p.Material = material or Enum.Material.WoodPlanks
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
-- a box centred on (x, y, z), turned ry about the vertical like the prototype's addBox
local function box(parent, x, y, z, sx, sy, sz, color, ry: number?, rx: number?, rz: number?, material: Enum.Material?)
	local p = Instance.new("Part")
	p.Size = Vector3.new(sx, sy, sz)
	p.CFrame = CFrame.new(x, y, z) * CFrame.Angles(rx or 0, ry or 0, rz or 0)
	return finish(p, parent, color, material)
end
-- an upright cylinder centred on (x, y, z)
local function cyl(parent, x, y, z, radius, height, color, ry: number?, rx: number?, rz: number?, material: Enum.Material?)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(height, radius * 2, radius * 2)
	p.CFrame = CFrame.new(x, y, z) * CFrame.Angles(rx or 0, ry or 0, rz or 0) * CFrame.Angles(0, 0, math.pi / 2)
	return finish(p, parent, color, material or Enum.Material.Wood)
end
-- a plank deck `len` long in direction (dx, dz), its walking surface at `top`
local function deck(parent, cx, cz, dx, dz, len, width, top, color, edge): number
	local ry = math.atan2(-dz, dx)
	box(parent, cx, top - 0.4, cz, len, 0.8, width, color, ry)
	for _, side in { -1, 1 } do
		local ox, oz = -dz * side * (width / 2 - 0.4), dx * side * (width / 2 - 0.4)
		box(parent, cx + ox, top - 1.1, cz + oz, len, 0.9, 0.8, edge, ry, nil, nil, Enum.Material.Wood)
	end
	return ry
end
local function flame(parent, x, y, z)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(1.3, 1.3, 1.3)
	p.CFrame = CFrame.new(x, y, z)
	p.CanCollide = false
	finish(p, parent, 0xffa030, Enum.Material.Neon)
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 170, 80)
	light.Range = 22
	light.Brightness = 1.4
	light.Parent = p
	local fire = Instance.new("Fire")
	fire.Size = 4
	fire.Heat = 7
	fire.Parent = p
end
local rng = Random.new(20261222)

----------------------------------------------------------------------------------------------------
-- bridges
----------------------------------------------------------------------------------------------------
for i, b in sites.bridges do
	local m = landmark("Bridge" .. i, "Bridge", b.x, b.z)
	local nx, nz = -b.tz, b.tx -- the way across the river
	local len, top = 116, 6.4
	local ry = deck(m, b.x, b.z, nx, nz, len, 12, top, 0x9a7244, 0x805c36)
	for _, sd in { -6, 6 } do
		for o = -len / 2, len / 2, 11.6 do
			cyl(m, b.x + nx * o + b.tx * sd, top + 1.6, b.z + nz * o + b.tz * sd, 0.3, 3.2, 0x5e4630)
		end
		box(m, b.x + b.tx * sd, top + 3.1, b.z + b.tz * sd, len, 0.4, 0.4, 0x6e5232, ry, nil, nil, Enum.Material.Wood)
		box(m, b.x + b.tx * sd, top + 1.7, b.z + b.tz * sd, len, 0.25, 0.25, 0x6e5232, ry, nil, nil, Enum.Material.Wood)
		for _, o in { -34, -12, 12, 34 } do
			cyl(m, b.x + nx * o + b.tx * sd * 0.8, -1.5, b.z + nz * o + b.tz * sd * 0.8, 0.8, 15, 0x4e3a26)
		end
	end
	for _, o in { -len / 2, len / 2 } do
		for _, sd in { -6, 6 } do
			local px, pz = b.x + nx * o + b.tx * sd, b.z + nz * o + b.tz * sd
			cyl(m, px, top + 3, pz, 0.6, 7, 0x4e3a26)
			flame(m, px, top + 6.9, pz)
		end
		-- a short ramp from the bank up onto the planks
		local s = if o > 0 then 1 else -1
		local ex, ez = b.x + nx * (o + s * 6), b.z + nz * (o + s * 6)
		local drop = math.max(top - ground(b.x + nx * (o + s * 12), b.z + nz * (o + s * 12)), 0.4)
		box(m, ex, top - 0.4 - drop / 2, ez, 12.4, 0.8, 12, 0x9a7244, ry, nil, -s * math.atan2(drop, 12))
	end
	for o = -70, 70, 14 do
		table.insert(noGrow, { b.x + nx * o, b.z + nz * o, 13 })
	end
end
task.wait()

----------------------------------------------------------------------------------------------------
-- fishing dock, out to sea from the old landing beach
----------------------------------------------------------------------------------------------------
do
	local s = sites.spawn
	local r = 0
	while r < 200 and ground(s.x + s.dx * r, s.z + s.dz * r) >= 1.3 do
		r += 2
	end
	local x0, z0 = s.x + s.dx * (r - 6), s.z + s.dz * (r - 6)
	local len, top, px, pz = 104, 3.4, -s.dz, s.dx
	local cx, cz = x0 + s.dx * len / 2, z0 + s.dz * len / 2
	local ex, ez = x0 + s.dx * (len + 9), z0 + s.dz * (len + 9)
	local m = landmark("Dock", "Fishing Dock", ex, ez)
	deck(m, cx, cz, s.dx, s.dz, len, 10, top, 0x9a7244, 0x8a653c)
	for o = 10, len, 18 do
		for _, sd in { -5, 5 } do
			cyl(m, x0 + s.dx * o + px * sd, -4.5, z0 + s.dz * o + pz * sd, 0.6, 17, 0x5e4630)
		end
	end
	deck(m, ex, ez, px, pz, 32, 18, top, 0x9a7244, 0x8a653c)
	for _, a in { -15, 15 } do
		for _, b in { -8, 8 } do
			cyl(m, ex + px * a + s.dx * b, -4.5, ez + pz * a + s.dz * b, 0.6, 17, 0x5e4630)
		end
	end
	local facing = math.atan2(-s.dz, s.dx)
	cyl(m, ex + px * 14 + s.dx * 7, top + 4, ez + pz * 14 + s.dz * 7, 0.25, 8, 0x4a3a2a)
	flame(m, ex + px * 14 + s.dx * 7, top + 8.3, ez + pz * 14 + s.dz * 7)
	box(m, ex - px * 9, top + 1, ez - pz * 9, 3, 2, 3, 0x96703e, 0.4)
	cyl(m, ex - px * 12 + s.dx * 4, top + 1.4, ez - pz * 12 + s.dz * 4, 1.3, 2.8, 0x6e4c2a)
	-- a rowing boat tied up beside the walkway
	local bx, bz, bry = cx - px * 13, cz - pz * 13, facing + 0.25
	box(m, bx, 0.2, bz, 11, 1.5, 4.2, 0x7a5630, bry, nil, nil, Enum.Material.Wood)
	box(m, bx, 1.1, bz, 11.6, 0.5, 0.5, 0xb99a5e, bry, nil, nil, Enum.Material.Wood)
	box(m, bx, 0.95, bz, 1.2, 0.4, 4, 0xb99a5e, bry, nil, nil, Enum.Material.Wood)
	-- a step from the sand up to the planks
	box(m, x0 - s.dx * 4, top - 1.3, z0 - s.dz * 4, 9, 0.8, 10, 0x9a7244, facing, nil, math.atan2(1.8, 9))
	for o = -10, len, 12 do
		table.insert(noGrow, { x0 + s.dx * o, z0 + s.dz * o, 14 })
	end
end
task.wait()

----------------------------------------------------------------------------------------------------
-- the Forgotten Temple on the plateau
----------------------------------------------------------------------------------------------------
do
	local t = sites.temple
	local x, z = t.x, t.z
	local g = math.floor(ground(x, z) + 0.5)
	local m = landmark("Temple", "Forgotten Temple", x, z, 62)
	local STONE = Enum.Material.Cobblestone
	local sizes, colors = { 68, 54, 40, 26 }, { 0x8f8c7a, 0x9a9783, 0x8a8775, 0xa09d89 }
	for i, s in sizes do
		local tier = i - 1
		box(m, x, g + 5 * tier + 2.5, z, s, 5, s, colors[i], nil, nil, nil, STONE)
		-- moss on the ledges
		for _ = 1, 9 do
			local a, side, edge = (rng:NextNumber() - 0.5) * s * 0.9, rng:NextInteger(0, 3), s / 2 - 1.6
			local mx = if side < 2 then a else (if side == 2 then -edge else edge)
			local mz = if side < 2 then (if side == 1 then -edge else edge) else a
			local moss = box(m, x + mx, g + 5 * (tier + 1) + 0.08, z + mz, 3 + rng:NextNumber() * 4, 0.16, 3 + rng:NextNumber() * 4, 0x56783a, nil, nil, nil, Enum.Material.Grass)
			moss.CanCollide = false
		end
	end
	-- the front stair, sixteen steps up the south face
	for k = 0, 15 do
		local top = g + 1.25 * (k + 1)
		local zc = z + 54.6 - 2.6 * (k + 0.5)
		box(m, x, g + (top - g) / 2, zc, 10, top - g, 2.6, if k % 2 == 1 then 0xa29f8c else 0xaeab96, nil, nil, nil, Enum.Material.Concrete)
	end
	for _, sd in { -6.2, 6.2 } do
		box(m, x + sd, g + 5, z + 41, 2.4, 10, 27, 0x8a8775, nil, nil, nil, STONE)
	end
	-- the shrine on top
	local y0 = g + 20
	for _, o in { { -8, -8 }, { 8, -8 }, { -8, 8 }, { 8, 8 } } do
		cyl(m, x + o[1], y0 + 4.7, z + o[2], 1.1, 9.4, 0xaeab96, nil, nil, nil, Enum.Material.Concrete)
		box(m, x + o[1], y0 + 0.4, z + o[2], 3, 0.8, 3, 0x8a8775, nil, nil, nil, STONE)
	end
	box(m, x, y0 + 10.1, z, 22, 1.6, 22, 0x7d7a69, nil, nil, nil, STONE)
	box(m, x, y0 + 11.6, z, 15, 1.4, 15, 0x8f8c7a, nil, nil, nil, STONE)
	box(m, x, y0 + 12.9, z, 8, 1.2, 8, 0x9a9783, nil, nil, nil, STONE)
	box(m, x, y0 + 0.9, z, 4.4, 1.8, 4.4, 0x6f6c5d, nil, nil, nil, STONE)
	box(m, x, y0 + 3.4, z, 2.4, 3.2, 2.4, 0xd9ae3a, nil, nil, nil, Enum.Material.Foil)
	box(m, x, y0 + 5.5, z, 3.2, 1, 3.2, 0xc79c34, nil, nil, nil, Enum.Material.Foil)
	local gem = box(m, x, y0 + 8, z, 2.1, 2.1, 2.1, 0x3cffa0, math.rad(45), math.rad(35.3), math.rad(45), Enum.Material.Neon)
	gem.Name = "Gem"
	gem.CanCollide = false
	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromRGB(60, 255, 160)
	glow.Range = 26
	glow.Brightness = 1.6
	glow.Parent = gem
	-- broken columns around it, some standing, some fallen
	for k = 0, 11 do
		local a, d = k * 0.5236 + rng:NextNumber() * 0.3, 58 + rng:NextNumber() * 26
		local px, pz = x + math.cos(a) * d, z + math.sin(a) * d
		if not (math.abs(math.cos(a)) < 0.3 and math.sin(a) > 0) then -- keep the way to the stair open
			local pg = ground(px, pz)
			if rng:NextNumber() < 0.6 then
				local hh = 4 + rng:NextNumber() * 11
				cyl(m, px, pg + hh / 2, pz, 1.6, hh, 0xa09d89, nil, nil, nil, Enum.Material.Concrete)
				box(m, px, pg + 0.5, pz, 4.4, 1, 4.4, 0x8a8775, nil, nil, nil, STONE)
			else
				cyl(m, px, pg + 1.4, pz, 1.6, 9, 0x9a9783, rng:NextNumber() * 6, math.pi / 2, 0, Enum.Material.Concrete)
				box(m, px + 4, pg + 1.2, pz + 3, 2.6, 2.4, 2.6, 0x8f8c7a, rng:NextNumber() * 3, 0.3, 0.2, STONE)
			end
		end
	end
	-- worn paving up to the stair
	for k = 0, 8 do
		local pz, px = z + 58 + k * 5.4, x + (rng:NextNumber() - 0.5) * 1.5
		box(m, px, ground(px, pz) + 0.12, pz, 6.5, 0.24, 4.4, if k % 2 == 1 then 0x9a9783 else 0x8a8775, (rng:NextNumber() - 0.5) * 0.2, nil, nil, Enum.Material.Concrete)
	end
	table.insert(noGrow, { x, z, 90 })
	table.insert(noGrow, { x, z + 80, 24 })
end
task.wait()

----------------------------------------------------------------------------------------------------
-- the crater: a lake of lava and a column of smoke
----------------------------------------------------------------------------------------------------
do
	local v = sites.volcano
	local y = v.crater + 10
	local m = landmark("VolcanoCrater", "Volcano Crater", v.x, v.z, 72)
	local lava = cyl(m, v.x, y - 6, v.z, 64, 12, 0xff6a1a, nil, nil, nil, Enum.Material.CrackedLava)
	lava.Name = "Lava"
	local hot = cyl(m, v.x, y + 0.1, v.z, 30, 0.3, 0xffc23a, nil, nil, nil, Enum.Material.Neon)
	hot.CanCollide = false
	hot.Transparency = 0.35
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 120, 40)
	light.Range = 60
	light.Brightness = 3
	light.Parent = hot
	local vent = Instance.new("Part")
	vent.Name = "Vent"
	vent.Size = Vector3.new(40, 1, 40)
	vent.CFrame = CFrame.new(v.x, y + 8, v.z)
	vent.Transparency = 1
	vent.CanCollide = false
	vent.CanQuery = false
	finish(vent, m, 0x8a8580, Enum.Material.SmoothPlastic)
	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Color = ColorSequence.new(Color3.fromRGB(96, 90, 88), Color3.fromRGB(170, 166, 160))
	smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 14), NumberSequenceKeypoint.new(0.5, 44), NumberSequenceKeypoint.new(1, 70) })
	smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0.45), NumberSequenceKeypoint.new(0.7, 0.7), NumberSequenceKeypoint.new(1, 1) })
	smoke.Lifetime = NumberRange.new(16, 22)
	smoke.Rate = 2.2
	smoke.Speed = NumberRange.new(12, 16)
	smoke.SpreadAngle = Vector2.new(8, 8)
	smoke.Acceleration = Vector3.new(3.5, 0, 1.2) -- the wind leans it east
	smoke.Rotation = NumberRange.new(0, 360)
	smoke.RotSpeed = NumberRange.new(-8, 8)
	smoke.EmissionDirection = Enum.NormalId.Top
	smoke.Parent = vent
end

----------------------------------------------------------------------------------------------------
-- the waterfall: off the plateau and down to the lake
----------------------------------------------------------------------------------------------------
do
	local plat, lake = sites.plateau, sites.lakes[1]
	local dx, dz = lake.x - plat.x, lake.z - plat.z
	local l = math.sqrt(dx * dx + dz * dz)
	dx, dz = dx / l, dz / l
	local WIDTH, STEP = 14, 3
	local m
	local prev, last
	local samples = {}
	local d = plat.r - 95
	while d < l + 20 do
		local cx, cz = plat.x + dx * d, plat.z + dz * d
		local hc = ground(cx, cz)
		-- the ribbon is flat across, so it rides on the highest ground under its width
		local high = math.max(hc, ground(cx - dz * 5, cz + dx * 5), ground(cx + dz * 5, cz - dx * 5))
		local here = Vector3.new(cx, math.max(high + 0.6, 0.2), cz)
		if not m then
			m = landmark("Waterfall", "Waterfall", cx, cz)
			for k = 0, 6 do
				local a = k * 0.9 + 2
				local rock = Instance.new("Part")
				rock.Size = Vector3.new(3 + rng:NextNumber() * 2.5, 2.5 + rng:NextNumber() * 2, 3 + rng:NextNumber() * 2.5)
				rock.CFrame = CFrame.new(cx + math.cos(a) * 9, hc + 1, cz + math.sin(a) * 9) * CFrame.Angles(rng:NextNumber() * 0.4, rng:NextNumber() * 6, rng:NextNumber() * 0.4)
				finish(rock, m, 0xa9a498, Enum.Material.Slate)
			end
		end
		table.insert(samples, here)
		table.insert(noGrow, { cx, cz, 13 })
		prev, last = here, here
		if hc < -1 then
			break
		end
		d += STEP
	end
	-- The water does not hug every bump of the cliff: over any 24-stud stretch it runs like a taut ribbon laid on the
	-- ground from above, so it leaves the lip and falls clear instead of ducking into the rock.
	local function along(v: Vector3): number
		return (v.X - plat.x) * dx + (v.Z - plat.z) * dz
	end
	local hull = {}
	for _, pnt in samples do
		while #hull >= 2 do
			local a, b = hull[#hull - 1], hull[#hull]
			local cross = (along(b) - along(a)) * (pnt.Y - a.Y) - (b.Y - a.Y) * (along(pnt) - along(a))
			if cross >= 0 and along(pnt) - along(a) <= 24 then
				table.remove(hull)
			else
				break
			end
		end
		table.insert(hull, pnt)
	end
	for i = 2, #hull do
		local a, b = hull[i - 1], hull[i]
		local steep = math.abs(b.Y - a.Y) > (b - a).Magnitude * 0.5
		for layer = 1, 2 do
			local seg = Instance.new("Part")
			seg.Name = if layer == 1 then "Water" else "Foam"
			seg.Size = Vector3.new(if layer == 1 then WIDTH else WIDTH * 0.45, if layer == 1 then 0.6 else 0.7, (b - a).Magnitude + 0.8)
			seg.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.new(0, if steep then 1.2 else 0, 0)
			seg.CanCollide = false
			seg.CanQuery = false
			seg.Transparency = if layer == 1 then 0.2 else (if steep then 0.25 else 0.75)
			finish(seg, m, if layer == 1 then 0x8fd0ea else 0xffffff, if layer == 1 then Enum.Material.Glass else Enum.Material.SmoothPlastic)
		end
	end
	if m and last then
		m:SetAttribute("At", last)
		local foot = Instance.new("Part")
		foot.Name = "Mist"
		foot.Size = Vector3.new(22, 1, 18)
		foot.CFrame = CFrame.new(last.X, 1, last.Z)
		foot.Transparency = 1
		foot.CanCollide = false
		foot.CanQuery = false
		finish(foot, m, 0xffffff, Enum.Material.SmoothPlastic)
		local mist = Instance.new("ParticleEmitter")
		mist.Texture = "rbxasset://textures/particles/smoke_main.dds"
		mist.Color = ColorSequence.new(Color3.new(1, 1, 1))
		mist.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 4), NumberSequenceKeypoint.new(1, 12) })
		mist.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.6), NumberSequenceKeypoint.new(1, 1) })
		mist.Lifetime = NumberRange.new(2.5, 4)
		mist.Rate = 14
		mist.Speed = NumberRange.new(2, 5)
		mist.SpreadAngle = Vector2.new(50, 50)
		mist.EmissionDirection = Enum.NormalId.Top
		mist.Parent = foot
	end
end
task.wait()

----------------------------------------------------------------------------------------------------
-- the shipwreck on the west shore
----------------------------------------------------------------------------------------------------
do
	local dn = math.sqrt(1 + 0.01)
	local ux, uz = -1 / dn, 0.1 / dn
	local r = 400
	while r < 1600 and ground(ux * r, uz * r) >= 1.4 do
		r += 3
	end
	local x, z = ux * (r - 4), uz * (r - 4)
	local g = ground(x, z)
	local ry = 0.7
	local ax, az = math.cos(ry), -math.sin(ry)
	local m = landmark("Shipwreck", "Shipwreck", x, z, 26)
	local W = Enum.Material.Wood
	box(m, x, g + 1.6, z, 34, 7, 10, 0x5e4630, ry, 0.3, 0.06, W)
	box(m, x, g + 4.6, z - 1, 31, 0.8, 8.6, 0x7d6040, ry, 0.3, 0.06)
	box(m, x + ax * 18, g + 2.6, z + az * 18, 9, 6.4, 7.4, 0x54402a, ry + 0.45, 0.3, 0.1, W)
	box(m, x - ax * 18, g + 3.4, z - az * 18, 7, 9, 10.5, 0x664c30, ry, 0.3, 0.06, W)
	cyl(m, x + ax * 3, g + 15, z + az * 3, 0.75, 26, 0x4a3a2a, ry, 0.3, 0.42)
	box(m, x + ax * 3 - 3.5, g + 22, z + az * 3, 9, 0.6, 0.6, 0x4a3a2a, ry + 1.57, 0.1, 0.42, W)
	local sail = box(m, x + ax * 3 - 5, g + 17, z + az * 3 + 1, 0.15, 8, 6, 0xd8d0bc, ry + 1.57, 0.1, 0.42, Enum.Material.Fabric)
	sail.CanCollide = false
	for k = -2, 2 do
		box(m, x + ax * k * 6 + az * 6, g + 2.4, z + az * k * 6 - ax * 6, 0.7, 6.5, 0.7, 0x4e3a26, ry, -0.5, 0, W)
	end
	-- a chest washed up beside it
	local chx, chz = x - az * 13 + ax * 4, z + ax * 13 + az * 4
	local cg = ground(chx, chz)
	box(m, chx, cg + 1.1, chz, 3.4, 2.2, 2.3, 0x7a5630, 0.4, nil, nil, W).Name = "Chest"
	box(m, chx, cg + 2.35, chz, 3.6, 0.5, 2.5, 0xd9ae3a, 0.4, nil, nil, Enum.Material.Foil)
	box(m, chx, cg + 1.3, chz, 0.5, 2.3, 2.5, 0xd9ae3a, 0.4, nil, nil, Enum.Material.Foil)
	table.insert(noGrow, { x, z, 30 })
end

----------------------------------------------------------------------------------------------------
-- clear the trees that stand in the way
----------------------------------------------------------------------------------------------------
local removed = 0
local trees = world:FindFirstChild("Trees")
if trees then
	for i, tree in trees:GetChildren() do
		local p = tree:GetPivot().Position
		for _, n in noGrow do
			if (p.X - n[1]) ^ 2 + (p.Z - n[2]) ^ 2 < n[3] ^ 2 then
				tree:Destroy()
				removed += 1
				break
			end
		end
		if i % 1500 == 0 then
			task.wait()
		end
	end
end

local names, parts = {}, 0
for _, m in folder:GetChildren() do
	table.insert(names, m.Name .. " " .. #m:GetDescendants())
	parts += #m:GetDescendants()
end
return ("landmarks: %s (%d instances); %d trees cleared"):format(table.concat(names, ", "), parts, removed)
