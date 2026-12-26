-- What grows between the trees: ferns, broad leaves, grass, flowers, stones. Only around the camera, only on this device.
-- Every spot is decided by its place on the map, so it looks the same each time you come back.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local MeshKit = require(Shared:WaitForChild("MeshKit"))
local Quality = require(Shared:WaitForChild("Quality"))

MeshKit.wait()
local rgb = Color3.fromRGB
local M = Enum.Material
local CELL = 8
local REACH = { 40, 74, 118 } -- by quality level
local SHARE = { 0.5, 0.75, 1 }
local AWAY = CFrame.new(0, 30000, 0)

-- what grows where: how full the ground is, then { shape, share }
local SETS = {
	meadow = { full = 1, { "Grass2", 40 }, { "Grass0", 26 }, { "Flower0", 9 }, { "Flower1", 9 }, { "Flower2", 7 }, { "Flower3", 10 }, { "Pebbles", 2 }, { "Litter", 3 } },
	jungle = { full = 0.92, { "Fern0", 21 }, { "Fern1", 15 }, { "BigLeaf0", 11 }, { "BigLeaf1", 9 }, { "Grass0", 18 }, { "Grass2", 6 }, { "Flower0", 3 }, { "Flower2", 2 }, { "Flower3", 2 }, { "Bromeliad", 4 }, { "Mushrooms", 2 }, { "Pebbles", 3 }, { "Log", 0.7 }, { "Litter", 5 } },
	-- open grassland: a patch of tall grass in every square (the engine's own grass throws shadows and costs ten times as much)
	field = { full = 0.6, sward = { rgb(214, 246, 178), rgb(232, 250, 180), rgb(198, 238, 168) }, { "Grass0", 24 }, { "Grass2", 10 }, { "Flower1", 18 }, { "Flower3", 14 }, { "Flower2", 9 }, { "Pebbles", 3 } },
	savanna = { full = 0.5, sward = { rgb(255, 240, 160), rgb(244, 244, 166), rgb(255, 226, 144) }, { "GrassDry", 56 }, { "Grass0", 10 }, { "Flower1", 14 }, { "Pebbles", 6 } },
	sand = { full = 0.16, { "Shells", 30 }, { "GrassDry", 44 }, { "Pebbles", 16 }, { "Litter", 6 } },
	mud = { full = 0.62, { "Reeds", 26 }, { "Fern1", 14 }, { "Grass0", 24 }, { "BigLeaf1", 12 }, { "Mushrooms", 4 }, { "Pebbles", 7 }, { "Log", 1.4 }, { "Litter", 6 } },
	path = { full = 0.16, { "Litter", 34 }, { "Pebbles", 26 }, { "Grass2", 40 } },
	stone = { full = 0.2, { "Pebbles", 44 }, { "Fern0", 24 }, { "Grass2", 32 } },
	water = { full = 0.1, { "LilyPads", 100 } },
}
for _, set in SETS do
	local sum = 0
	for _, option in ipairs(set) do
		sum += option[2]
	end
	set.sum = sum
end
local GROUND = {
	[M.LeafyGrass] = "jungle", [M.Grass] = "field", [M.Sand] = "sand", [M.Mud] = "mud", [M.Ground] = "path",
	[M.Rock] = "stone", [M.Slate] = "stone", [M.Limestone] = "stone", [M.Sandstone] = "stone", [M.Water] = "water",
}
local TINTS = { rgb(255, 255, 255), rgb(238, 250, 226), rgb(255, 250, 220), rgb(224, 240, 230) }

local world = workspace:WaitForChild("World")
local HUB = world:GetAttribute("Hub") :: Vector3
-- camps and their pens keep their own ground
local kept = {}
for _, plot in world:WaitForChild("Plots"):GetChildren() do
	local at = plot:GetPivot()
	table.insert(kept, { at.Position, 33 })
	table.insert(kept, { (at * CFrame.new(0, 0, 49)).Position, 42 })
end

local stage = Instance.new("Folder")
stage.Name = "Undergrowth"
stage.Parent = workspace

local look = RaycastParams.new()
look.FilterType = Enum.RaycastFilterType.Exclude
local function hide()
	local list = { stage }
	for _, name in { "Forest", "Animals", "AnimalBodies", "Plants", "Floats", "Weather", "Life" } do
		local f = workspace:FindFirstChild(name)
		if f then
			table.insert(list, f)
		end
	end
	for _, p in game:GetService("Players"):GetPlayers() do
		if p.Character then
			table.insert(list, p.Character)
		end
	end
	look.FilterDescendantsInstances = list
end

----------------------------------------------------------------------------------------------------
local pools, sizes, centres = {}, {}, {}
local moved, frames = {}, {}
local function take(shape: string): BasePart
	local pool = pools[shape]
	if not pool then
		local model = MeshKit.get("u" .. shape)
		pool = {}
		pools[shape], sizes[shape], centres[shape] = pool, model.Size, model:GetAttribute("Centre")
	end
	local part = table.remove(pool)
	if not part then
		part = MeshKit.clone("u" .. shape)
		part.CastShadow = false
		part.CanCollide = shape == "Log"
		part.CFrame = AWAY
		part.Parent = stage
	end
	return part
end
local function rand(x: number, z: number, salt: number): number
	local h = bit32.bxor(x * 73856093, z * 19349663, salt * 83492791)
	h = bit32.bxor(h, bit32.rshift(h, 13)) * 1274126177
	return bit32.band(bit32.bxor(h, bit32.rshift(h, 16)), 0xffff) / 65536
end

local cells = {} -- [key] = { x, z, items = { { shape, part, at, scale, born } } }
local growing = {}
local spots = {} -- plants to pick: { [key of an 8-stud square] = { positions } }

local function near(list, x: number, z: number, r: number): boolean
	for _, p in list do
		if (p.X - x) ^ 2 + (p.Z - z) ^ 2 < r * r then
			return true
		end
	end
	return false
end
local function add(cell, shape: string, at: CFrame, s: Vector3, tint: Color3, quick: boolean)
	local part = take(shape)
	part.Color = tint
	local item = { shape, part, at, s, os.clock() }
	table.insert(cell.items, item)
	if quick then
		part.Size = sizes[shape] * s
		table.insert(moved, part)
		table.insert(frames, at * CFrame.new(centres[shape] * s))
	else
		growing[item] = true
	end
end
local function fill(cx: number, cz: number, share: number, quick: boolean)
	local cell = { x = cx, z = cz, items = {} }
	for n = 1, 2 do
		-- thick and thin patches a few dozen studs across
		local patch = math.noise(cx * CELL / 46, cz * CELL / 46, 7.3) * 0.9 + 0.7
		local thin = rand(cx, cz, n) > patch * share * (if n == 1 then 1 else 0.7)
		if thin and n == 2 then
			continue
		end
		local x, z = (cx + rand(cx, cz, n + 10)) * CELL, (cz + rand(cx, cz, n + 20)) * CELL
		if n == 1 then
			-- the first look at a square asks whether it is grassland: that is covered from edge to edge
			local mx, mz = (cx + 0.5) * CELL, (cz + 0.5) * CELL
			local hit = workspace:Raycast(Vector3.new(mx, 420, mz), Vector3.new(0, -500, 0), look)
			if hit and hit.Material == M.Grass and hit.Instance == workspace.Terrain and hit.Normal.Y > 0.6 and rand(cx, cz, 90) < share + 0.2 then
				local far = math.sqrt((mx - HUB.X) ^ 2 + (mz - HUB.Z) ^ 2)
				local tints = (if far > GameData.ZONES[4].from then SETS.savanna else SETS.field).sward :: any
				local up = hit.Normal
				local side = up:Cross(Vector3.zAxis).Unit
				local at = CFrame.fromMatrix(hit.Position, side, up) * CFrame.Angles(0, math.floor(rand(cx, cz, 91) * 4) * math.pi / 2, 0)
				local s = 0.95 + math.noise(mx / 60, mz / 60, 2) * 0.45
				add(cell, if rand(cx, cz, 92) < 0.5 then "Sward0" else "Sward1", at, Vector3.new(1, s, 1), tints[math.floor(rand(cx, cz, 93) * #tints) + 1], quick)
			end
		end
		if thin then
			continue
		end
		local skip = false
		for _, k in kept do
			if (x - k[1].X) ^ 2 + (z - k[1].Z) ^ 2 < k[2] * k[2] then
				skip = true
				break
			end
		end
		if skip or spots[cx * 8192 + cz] and near(spots[cx * 8192 + cz], x, z, 4) then
			continue
		end
		local hit = workspace:Raycast(Vector3.new(x, 420, z), Vector3.new(0, -500, 0), look)
		if not hit or hit.Instance ~= workspace.Terrain or hit.Normal.Y < 0.72 then
			continue
		end
		local name = GROUND[hit.Material]
		local far = math.sqrt((x - HUB.X) ^ 2 + (z - HUB.Z) ^ 2)
		if name == "water" then
			-- pads only over shallow, still water inland
			local bed = far < 1900 and workspace:Raycast(hit.Position - Vector3.new(0, 0.5, 0), Vector3.new(0, -7, 0), look)
			name = if bed and hit.Position.Y > -0.5 and math.noise(x / 90, z / 90, 3) > 0.1 then "water" else nil
		elseif name == "jungle" and far < GameData.ZONES[2].from then
			name = "meadow"
		elseif name == "field" and far > GameData.ZONES[4].from then
			name = "savanna"
		elseif name == "field" and far < GameData.ZONES[2].from then
			name = "meadow"
		end
		local set = name and SETS[name]
		if not set or rand(cx, cz, n + 30) > set.full then
			continue
		end
		local roll = rand(cx, cz, n + 40) * set.sum
		local shape = nil
		for _, option in ipairs(set) do
			roll -= option[2]
			if roll <= 0 then
				shape = option[1]
				break
			end
		end
		if not shape then
			continue
		end
		local s = 0.85 + rand(cx, cz, n + 50) * 0.7
		-- lean half-way with the slope
		local up = (hit.Normal + Vector3.yAxis).Unit
		local side = up:Cross(Vector3.zAxis).Unit
		local at = CFrame.fromMatrix(hit.Position - up * 0.08, side, up) * CFrame.Angles(0, rand(cx, cz, n + 60) * math.pi * 2, 0)
		add(cell, shape, at, Vector3.one * s, TINTS[math.floor(rand(cx, cz, n + 70) * #TINTS) + 1], quick)
	end
	return cell
end
local function empty(cell)
	for _, item in cell.items do
		growing[item] = nil
		table.insert(moved, item[2])
		table.insert(frames, AWAY)
		table.insert(pools[item[1]], item[2])
	end
end

----------------------------------------------------------------------------------------------------
local queue, nextPlan, nextSpots = {}, 0, 0
local plannedAt = nil -- what the camera saw at the last plan
local level = Quality.level
Quality.changed:Connect(function(now)
	level = now
	for k, cell in cells do
		empty(cell)
		cells[k] = nil
	end
	nextPlan, plannedAt = 0, nil
end)

local function plan(eye: CFrame)
	local reach = REACH[level]
	local ahead = eye.LookVector * Vector3.new(1, 0, 1)
	local at = eye.Position + (if ahead.Magnitude > 0.1 then ahead.Unit else Vector3.zero) * reach * 0.42
	for k, cell in cells do
		if ((cell.x + 0.5) * CELL - at.X) ^ 2 + ((cell.z + 0.5) * CELL - at.Z) ^ 2 > (reach + 14) ^ 2 then
			empty(cell)
			cells[k] = nil
		end
	end
	table.clear(queue)
	local r = math.ceil(reach / CELL)
	local mx, mz = math.floor(at.X / CELL), math.floor(at.Z / CELL)
	for dx = -r, r do
		for dz = -r, r do
			local x, z = mx + dx, mz + dz
			if not cells[x * 8192 + z] then
				local gap = ((x + 0.5) * CELL - at.X) ^ 2 + ((z + 0.5) * CELL - at.Z) ^ 2
				if gap < reach * reach then
					table.insert(queue, { x, z, ((x + 0.5) * CELL - eye.X) ^ 2 + ((z + 0.5) * CELL - eye.Z) ^ 2 })
				end
			end
		end
	end
	table.sort(queue, function(a, b)
		return a[3] > b[3]
	end)
end
local function readSpots()
	table.clear(spots)
	local plants = workspace:FindFirstChild("Plants")
	for _, plant in if plants then plants:GetChildren() else {} do
		if plant:IsA("Model") and plant.PrimaryPart then
			local p = plant:GetPivot().Position
			for dx = -1, 1 do
				for dz = -1, 1 do
					local k = (math.floor(p.X / CELL) + dx) * 8192 + math.floor(p.Z / CELL) + dz
					spots[k] = spots[k] or {}
					table.insert(spots[k], p)
				end
			end
		end
	end
end

local started = os.clock()
RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local now = os.clock()
	if now > nextSpots then
		nextSpots = now + 3
		readSpots()
		hide()
	end
	if now > nextPlan then
		nextPlan = now + 0.2
		local frame = camera.CFrame
		if not plannedAt or (plannedAt.Position - frame.Position).Magnitude > 2.5 or plannedAt.LookVector:Dot(frame.LookVector) < 0.985 then
			plannedAt = frame
			plan(frame)
		end
	end
	local budget = if now - started < 8 then 0.004 else 0.0009
	while #queue > 0 and os.clock() - now < budget do
		local spot = table.remove(queue)
		local k = spot[1] * 8192 + spot[2]
		if not cells[k] then
			cells[k] = fill(spot[1], spot[2], SHARE[level], now - started < 8 or level == 1)
		end
	end
	for item in growing do
		local t = math.min(1, (now - item[5]) / 0.4)
		local s = item[4] * (0.05 + 0.95 * (1 - (1 - t) ^ 3))
		item[2].Size = sizes[item[1]] * s
		table.insert(moved, item[2])
		table.insert(frames, item[3] * CFrame.new(centres[item[1]] * s))
		if t >= 1 then
			growing[item] = nil
		end
	end
	if #moved > 0 then
		workspace:BulkMoveTo(moved, frames, Enum.BulkMoveMode.FireCFrameChanged)
		table.clear(moved)
		table.clear(frames)
	end
end)
