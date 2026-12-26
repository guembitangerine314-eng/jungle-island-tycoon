-- Draws the forest on this device. Trees near the camera are whole, further ones simpler, the rest of the island a handful of
-- triangles each, so the hills are green to the horizon. Parts are kept in pools and moved, never made twice.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local Forest = require(Shared:WaitForChild("Forest"))
local MeshKit = require(Shared:WaitForChild("MeshKit"))
local Quality = require(Shared:WaitForChild("Quality"))
local NotifyRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Notify")

local rgb = Color3.fromRGB
local player = Players.LocalPlayer
MeshKit.wait()
local trees = Forest.load()

-- how far each level of detail reaches, by quality level: whole trees, simple trees with a shadow, simple trees, far trees
local REACH = { { 80, 110, 260, 1000 }, { 110, 200, 380, 1500 }, { 145, 290, 520, 2200 } }
local SINK = 0.7 -- the ground is not quite where the height map says
local AWAY = CFrame.new(0, 30000, 0)

----------------------------------------------------------------------------------------------------
-- which shape each tree has: chosen by its number, so it is the same tree for everybody
----------------------------------------------------------------------------------------------------
local GREENS = { rgb(255, 255, 255), rgb(240, 255, 226), rgb(255, 250, 220), rgb(226, 246, 236), rgb(250, 255, 206), rgb(214, 238, 214) }
local BLOSSOM = { rgb(255, 138, 186), rgb(255, 178, 74), rgb(255, 222, 92), rgb(196, 146, 255), rgb(255, 108, 92), rgb(255, 196, 220) }
local STONE = { rgb(255, 255, 255), rgb(236, 240, 232), rgb(250, 240, 222) }
-- { shape, share }, the trunk a player bumps into as { radius, height }
local LOOKS = {
	CanopyTree = { { "Canopy0", 35 }, { "Canopy1", 28 }, { "Canopy2", 28 }, { "Blossom", 9 }, trunk = { 1.5, 26 } },
	EmergentTree = { { "Emergent", 100 }, trunk = { 3, 48 } },
	UnderstoryTree = { { "Under", 46 }, { "TreeFern", 30 }, { "Banana", 24 }, trunk = { 0.7, 9 } },
	Palm = { { "Palm", 100 }, trunk = { 0.9, 8 } },
	Bamboo = { { "Bamboo", 100 }, trunk = { 1.6, 16 } },
	Acacia = { { "Acacia", 100 }, trunk = { 1, 7 } },
	Mangrove = { { "Mangrove", 100 }, trunk = { 2.1, 7 } },
	Bush = { { "Bush0", 55 }, { "Bush1", 45 } },
	Pine = { { "Pine", 100 }, trunk = { 0.9, 22 } },
	Boulder = { { "Rock0", 36 }, { "Rock1", 34 }, { "Rock2", 30 }, solid = true },
}
local function hash(i: number, salt: number): number
	return bit32.bxor(i * 73856093, salt * 19349663) % 10007 / 10007
end
local shapeOf, tintOf = table.create(trees.count), table.create(trees.count)
for i = 1, trees.count do
	local look = LOOKS[trees.kind[i]]
	local roll = hash(i, 3) * 100
	for _, option in ipairs(look) do
		roll -= option[2]
		if roll <= 0 then
			shapeOf[i] = option[1]
			break
		end
	end
	shapeOf[i] = shapeOf[i] or look[1][1]
	local tints = if shapeOf[i] == "Blossom" then BLOSSOM elseif trees.kind[i] == "Boulder" then STONE else GREENS
	tintOf[i] = tints[math.floor(hash(i, 11) * #tints) + 1]
end

----------------------------------------------------------------------------------------------------
-- parts, kept and used again
----------------------------------------------------------------------------------------------------
local stage = Instance.new("Folder")
stage.Name = "Forest"
stage.Parent = workspace

local pools = {} -- [shape] = { free parts }
local sizes, centres = {}, {}
local moved, frames = {}, {} -- everything that changes place this frame

local function take(shape: string): BasePart
	local pool = pools[shape]
	if not pool then
		local model = MeshKit.get(shape)
		pool = {}
		pools[shape], sizes[shape], centres[shape] = pool, model.Size, model:GetAttribute("Centre")
	end
	local part = table.remove(pool)
	if not part then
		part = MeshKit.clone(shape)
		local last = shape:sub(-1)
		part.CastShadow = last == "S" -- a near tree's shadow comes from a plain shape hidden inside it, a tenth of the work
		if part:GetAttribute("Solid") then
			part.CanCollide = last ~= "M" and last ~= "F"
		end
		part.CFrame = AWAY
		part.Parent = stage
	end
	return part
end
local function give(shape: string, part: BasePart)
	table.insert(moved, part)
	table.insert(frames, AWAY)
	table.insert(pools[shape], part)
end
local function flush()
	if #moved > 0 then
		workspace:BulkMoveTo(moved, frames, Enum.BulkMoveMode.FireCFrameChanged)
		table.clear(moved)
		table.clear(frames)
	end
end

local function placeOf(i: number): CFrame
	return CFrame.new(trees.x[i], trees.y[i] - SINK * trees.scale[i], trees.z[i]) * CFrame.Angles(0, trees.turn[i], 0)
end
local function put(out, i: number, shape: string, tint: Color3, base: CFrame, grow: number)
	local part = take(shape)
	local s = trees.scale[i] * grow
	local size = sizes[shape] * s
	if part.Size ~= size then
		part.Size = size
	end
	if part.Color ~= tint then
		part.Color = tint
	end
	table.insert(moved, part)
	table.insert(frames, base * CFrame.new(centres[shape] * s))
	table.insert(out, shape)
	table.insert(out, part)
end
local WHITE = Color3.new(1, 1, 1)
-- draws tree i at a level of detail (1 whole, 2 simple with a shadow, 3 simple, 4 far) and returns { shape, part, shape, part }
local function drawTree(i: number, level: number, base: CFrame?, grow: number?)
	local out, shape = {}, shapeOf[i]
	local at, g = base or placeOf(i), grow or 1
	if level == 1 then
		if MeshKit.get(shape .. "T") then
			put(out, i, shape .. "T", WHITE, at, g)
		end
		put(out, i, shape .. "C", tintOf[i], at, g)
		put(out, i, shape .. "S", WHITE, at, g)
	else
		put(out, i, shape .. (if level == 4 then "F" else "M"), tintOf[i], at, g)
		if level == 2 then
			put(out, i, shape .. "S", WHITE, at, g)
		end
	end
	return out
end
local function clearTree(list)
	for k = 1, #list, 2 do
		give(list[k], list[k + 1])
	end
end

----------------------------------------------------------------------------------------------------
-- the island in squares; each square is drawn at one level of detail
----------------------------------------------------------------------------------------------------
local cells = {} -- [key] = { x, z, trees = {}, level, drawn = { [i] = parts } }
local list = {}
for i = 1, trees.count do
	local k = Forest.key(trees.x[i], trees.z[i])
	local cell = cells[k]
	if not cell then
		cell = { x = (math.floor(k / 64) + 0.5) * Forest.CELL - Forest.HALF, z = (k % 64 + 0.5) * Forest.CELL - Forest.HALF, trees = {}, level = 0, drawn = {} }
		cells[k] = cell
		table.insert(list, cell)
	end
	table.insert(cell.trees, i)
end

local down = {} -- [tree] = true while felled
local falling = {} -- [tree] = { list, base, axis, began }
local growing = {} -- [tree] = when it came back

local function setLevel(cell, level: number)
	local old = cell.drawn
	cell.level, cell.drawn = level, {}
	if level > 0 then
		for _, i in cell.trees do
			if not down[i] then
				cell.drawn[i] = drawTree(i, level)
			end
		end
	end
	for _, parts in old do
		clearTree(parts)
	end
end

local function levelFor(cell, eye: Vector3, reach): (number, number)
	local half = Forest.CELL / 2
	local dx, dz = math.max(math.abs(eye.X - cell.x) - half, 0), math.max(math.abs(eye.Z - cell.z) - half, 0)
	local d = math.sqrt(dx * dx + dz * dz)
	for level = 1, 4 do
		-- a square keeps its level a little longer than it takes to reach it, so nothing flickers at the edge
		if d < reach[level] + (if cell.level > 0 and cell.level <= level then 14 else 0) then
			return level, d
		end
	end
	return 0, d
end

local queue = {}
local function plan(eye: Vector3)
	table.clear(queue)
	local reach = REACH[Quality.level]
	for _, cell in list do
		local level, d = levelFor(cell, eye, reach)
		if level ~= cell.level then
			cell.want, cell.d = level, d
			table.insert(queue, cell)
		end
	end
	table.sort(queue, function(a, b)
		return a.d > b.d -- nearest last: they are taken from the end
	end)
end

----------------------------------------------------------------------------------------------------
-- trunks to bump into, only around the player
----------------------------------------------------------------------------------------------------
local posts, freePosts = {}, {} -- [tree] = part
local function updatePosts(at: Vector3)
	local near = {}
	for dx = -1, 1 do
		for dz = -1, 1 do
			local cell = cells[Forest.key(at.X + dx * 60, at.Z + dz * 60)]
			if cell and not near[cell] then
				near[cell] = true
				for _, i in cell.trees do
					local trunk = LOOKS[trees.kind[i]].trunk
					if trunk and not down[i] and (trees.x[i] - at.X) ^ 2 + (trees.z[i] - at.Z) ^ 2 < 3600 then
						near[i] = trunk
					end
				end
			end
		end
	end
	for i, post in posts do
		if not near[i] then
			posts[i] = nil
			post.CFrame = AWAY
			table.insert(freePosts, post)
		end
	end
	for i, trunk in near do
		if type(i) == "number" and not posts[i] then
			local post = table.remove(freePosts)
			if not post then
				post = Instance.new("Part")
				post.Name = "Trunk"
				post.Shape = Enum.PartType.Cylinder
				post.Transparency = 1
				post.Anchored = true
				post.CanTouch = false
				post.CanQuery = false
				post.CastShadow = false
				post.Parent = stage
			end
			local s = trees.scale[i]
			post.Size = Vector3.new(trunk[2] * s, trunk[1] * 2 * s, trunk[1] * 2 * s)
			post.CFrame = CFrame.new(trees.x[i], trees.y[i] + trunk[2] * s / 2 - 1, trees.z[i]) * CFrame.Angles(0, 0, math.pi / 2)
			posts[i] = post
		end
	end
end

----------------------------------------------------------------------------------------------------
-- felled trees tip over, stay away for a while and grow back
----------------------------------------------------------------------------------------------------
local function cellOf(i: number)
	return cells[Forest.key(trees.x[i], trees.z[i])]
end
local function readFelled()
	local now = {}
	for word in (workspace:GetAttribute("Felled") or ""):gmatch("%d+") do
		now[tonumber(word)] = true
	end
	for i in now do
		if not down[i] then
			down[i] = true
			local cell = cellOf(i)
			local parts = cell.drawn[i]
			if parts and not falling[i] then
				cell.drawn[i] = nil
				falling[i] = { list = parts, base = placeOf(i), axis = Vector3.xAxis, began = os.clock() }
			end
		end
	end
	for i in down do
		if not now[i] then
			down[i] = nil
			local cell = cellOf(i)
			if cell.level > 0 then
				cell.drawn[i] = drawTree(i, cell.level, nil, if cell.level == 1 then 0.15 else 1)
				if cell.level == 1 then
					growing[i] = os.clock()
				end
			end
		end
	end
end
workspace:GetAttributeChangedSignal("Felled"):Connect(readFelled)
NotifyRemote.OnClientEvent:Connect(function(info)
	if info.kind ~= "felled" or type(info.tree) ~= "number" then
		return
	end
	local i = info.tree
	local away = (Vector3.new(trees.x[i], 0, trees.z[i]) - info.from) * Vector3.new(1, 0, 1)
	away = if away.Magnitude > 0.1 then away.Unit else Vector3.xAxis
	local axis = Vector3.yAxis:Cross(away) -- tips away from the axe
	if falling[i] then
		falling[i].axis = axis
	else
		local cell = cellOf(i)
		local parts = cell.drawn[i]
		if parts then
			cell.drawn[i] = nil
			falling[i] = { list = parts, base = placeOf(i), axis = axis, began = os.clock() }
		end
	end
end)

local function animate(now: number)
	for i, f in falling do
		local k = math.min(1, (now - f.began) / 1.15)
		local base = CFrame.new(f.base.Position) * CFrame.fromAxisAngle(f.axis, math.rad(88) * k * k) * f.base.Rotation
		for n = 1, #f.list, 2 do
			table.insert(moved, f.list[n + 1])
			table.insert(frames, base * CFrame.new(centres[f.list[n]] * trees.scale[i]))
		end
		if now - f.began > 1.9 then
			falling[i] = nil
			clearTree(f.list)
		end
	end
	for i, since in growing do
		local cell = cellOf(i)
		local parts = cell.drawn[i]
		local k = math.min(1, (now - since) / 0.9)
		if not parts or cell.level ~= 1 then
			growing[i] = nil
		else
			local g = 0.15 + 0.85 * (1 - (1 - k) ^ 3)
			local base = placeOf(i)
			for n = 1, #parts, 2 do
				local s = trees.scale[i] * g
				parts[n + 1].Size = sizes[parts[n]] * s
				table.insert(moved, parts[n + 1])
				table.insert(frames, base * CFrame.new(centres[parts[n]] * s))
			end
			if k >= 1 then
				growing[i] = nil
			end
		end
	end
end

----------------------------------------------------------------------------------------------------
readFelled()
local nextPlan, nextPosts, started = 0, 0, os.clock()
local plannedAt = nil -- where the eye was at the last plan
Quality.changed:Connect(function()
	nextPlan, plannedAt = 0, nil
end)
RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local now = os.clock()
	local eye = camera.CFrame.Position
	if now > nextPlan and #queue == 0 then
		nextPlan = now + 0.25
		if not plannedAt or (plannedAt - eye).Magnitude > 5 then
			plannedAt = eye
			plan(eye)
		end
	end
	-- a small slice of every frame; more while the player is still arriving
	local budget = if now - started < 8 then 0.008 else 0.0016
	while #queue > 0 and os.clock() - now < budget do
		local cell = table.remove(queue)
		setLevel(cell, cell.want)
	end
	animate(now)
	flush()
	if #queue == 0 and nextPlan > now and not stage:GetAttribute("Drawn") then
		stage:SetAttribute("Drawn", true) -- the loading screen waits for this
	end
	if now > nextPosts then
		nextPosts = now + 0.15
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		updatePosts(root and root.Position or eye)
	end
end)
