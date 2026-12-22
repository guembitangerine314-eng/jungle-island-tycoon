-- Fishing. Real fish live in the water; a float only draws the ones near it, and only the fish that takes it is caught.
-- Fish are unseen parts in workspace.Animals, like the land animals; players' devices draw them (State "swim" or "lured").
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameData"))
local Odds = require(ReplicatedStorage.Shared:WaitForChild("Odds"))

local FishingService = {}

local STEP = 0.1
local WORLD_HALF = 2304
local rng = Random.new()
local folder: Instance
local floats = Instance.new("Folder")
floats.Name = "Floats"
floats.Parent = workspace

local HUB = Vector3.zero
local hooks -- { canCast, caught, say, bite }
local fish = {} -- [part] = { part, spec, pos, busy, shyUntil }
local lines = {} -- [Player] = the line in the water
local lastUse = {}

local bed = RaycastParams.new() -- the ground under the water
bed.FilterType = Enum.RaycastFilterType.Include
bed.FilterDescendantsInstances = { workspace.Terrain }
bed.IgnoreWater = true
local surface = RaycastParams.new()
surface.FilterType = Enum.RaycastFilterType.Include
surface.FilterDescendantsInstances = { workspace.Terrain }
surface.IgnoreWater = false

local function floorAt(x: number, z: number): number?
	local hit = workspace:Raycast(Vector3.new(x, 420, z), Vector3.new(0, -480, 0), bed)
	return hit and hit.Position.Y
end
-- the water's height at a point, if there is enough of it to fish in
local function waterAt(x: number, z: number): number?
	local hit = workspace:Raycast(Vector3.new(x, 420, z), Vector3.new(0, -480, 0), surface)
	if not hit or hit.Material ~= Enum.Material.Water then
		return nil
	end
	local floor = floorAt(x, z)
	return if floor and hit.Position.Y - floor > 1.4 then hit.Position.Y else nil
end

----------------------------------------------------------------------------------------------------
-- the fish
----------------------------------------------------------------------------------------------------
local function placeFish(record, yaw: number?)
	local size = record.part.Size.Y
	record.part.CFrame = CFrame.new(record.pos + Vector3.new(0, size / 2, 0)) * CFrame.Angles(0, yaw or 0, 0)
end

local function addFish(spec, x: number, z: number): any
	local water, floor = waterAt(x, z), floorAt(x, z)
	if not water or not floor then
		return nil
	end
	local part = Instance.new("Part")
	part.Name = spec.id
	part.Size = Vector3.new(2, 2, 2)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part:SetAttribute("Species", spec.id)
	part:SetAttribute("State", "swim")
	part:SetAttribute("Surface", water) -- devices draw the fish with its back fin at the surface
	-- just under the surface, so it can be seen, but never in the mud
	local record = { part = part, spec = spec, pos = Vector3.new(x, math.max(floor + 0.3, water - 1.5 - spec.r * 0.5), z), busy = false, shyUntil = 0 }
	placeFish(record, rng:NextNumber(0, 6.28))
	part.Parent = folder
	fish[part] = record
	return record
end

local function rollFish()
	local list = GameData.fishByTier[Odds.pick(GameData.FISH_ODDS, rng:NextNumber())]
	return list[rng:NextInteger(1, #list)]
end

-- fish keep to rivers, lakes and the shallows: water with land within 60 studs
local function stockOne(nearCamps: boolean)
	for _ = 1, 400 do
		local x, z
		if nearCamps then
			local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(230, 560)
			x, z = HUB.X + math.cos(a) * d, HUB.Z + math.sin(a) * d
		else
			x, z = rng:NextNumber(-WORLD_HALF, WORLD_HALF), rng:NextNumber(-WORLD_HALF, WORLD_HALF)
		end
		if waterAt(x, z) then
			local first = rng:NextNumber(0, 1.57)
			for i = 0, 3 do
				local a = first + i * math.pi / 2
				local floor = floorAt(x + math.cos(a) * 55, z + math.sin(a) * 55)
				if floor and floor > 0.5 then
					return addFish(rollFish(), x, z)
				end
			end
		end
	end
	return nil
end

-- nobody home: something swims in from a little way off
local function swimIn(at: Vector3)
	local spec = rollFish()
	for _ = 1, 14 do
		local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(14, 28)
		local record = addFish(spec, at.X + math.cos(a) * d, at.Z + math.sin(a) * d)
		if record then
			record.visitor = true
			return
		end
	end
end

----------------------------------------------------------------------------------------------------
-- lines
----------------------------------------------------------------------------------------------------
local function living(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if humanoid and humanoid.Health > 0 and root then root :: BasePart else nil
end

local function release(record, now: number)
	if record and fish[record.part] then
		record.busy = false
		record.shyUntil = now + 8
		record.part:SetAttribute("State", "swim")
	end
end
local function bringIn(player: Player)
	local line = lines[player]
	if line then
		lines[player] = nil
		release(line.fish, os.clock())
		line.float:Destroy()
	end
end

local function cast(player: Player, root: BasePart, tool: Tool, stats)
	if not hooks.canCast(player) then
		return
	end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.05 then look.Unit else Vector3.zAxis
	local at: Vector3? = nil
	for d = GameData.CAST_RANGE, 7, -2 do
		local p = root.Position + look * d
		local water = waterAt(p.X, p.Z)
		if water and root.Position.Y - water < 45 and root.Position.Y > water - 4 then
			at = Vector3.new(p.X, water, p.Z)
			break
		end
	end
	if not at then
		hooks.say(player, "Face deep enough water, then cast.", "bad")
		return
	end
	local float = Instance.new("Part")
	float.Name = "Float"
	float.Shape = Enum.PartType.Ball
	float.Size = Vector3.new(0.8, 0.8, 0.8)
	float.Color = Color3.fromRGB(210, 52, 40)
	float.Material = Enum.Material.SmoothPlastic
	float.Anchored = true
	float.CanCollide = false
	float.CanTouch = false
	float.CanQuery = false
	float.CFrame = CFrame.new(at + Vector3.new(0, 0.15, 0))
	float:SetAttribute("Owner", player.UserId)
	local knot = Instance.new("Attachment")
	knot.Position = Vector3.new(0, 0.4, 0)
	knot.Parent = float
	local handle = tool:FindFirstChild("Handle")
	local tip = handle and handle:FindFirstChild("Tip")
	if tip then
		local thread = Instance.new("Beam")
		thread.Attachment0, thread.Attachment1 = tip, knot
		thread.Width0, thread.Width1 = 0.05, 0.05
		thread.FaceCamera = true
		thread.Segments = 14
		thread.CurveSize0, thread.CurveSize1 = 0, 0
		thread.Color = ColorSequence.new(Color3.fromRGB(240, 240, 235))
		thread.Transparency = NumberSequence.new(0.25)
		thread.LightInfluence = 0.4
		thread.Parent = float
	end
	float.Parent = floats
	local now = os.clock()
	lines[player] = { float = float, at = at, tool = tool, stats = stats, from = root.Position, state = "wait", since = now, askAt = now + rng:NextNumber(3.5, 7), visitorAt = now + rng:NextNumber(5, 10), fish = nil }
end

-- the rod was used: cast, pull, or bring the line back in
function FishingService.use(player: Player, tool: Tool, stats)
	local now = os.clock()
	if now - (lastUse[player] or 0) < stats.cooldown * 0.8 then
		return
	end
	local root = living(player)
	if not root then
		return
	end
	lastUse[player] = now
	local line = lines[player]
	if not line then
		cast(player, root, tool, stats)
	elseif line.state == "bite" then
		local record = line.fish
		lines[player] = nil
		line.float:Destroy()
		if record and fish[record.part] then
			fish[record.part] = nil
			record.part:Destroy()
			hooks.caught(player, record.spec, line.at)
			if not record.visitor then
				task.delay(rng:NextNumber(15, 40), stockOne, rng:NextNumber() < 0.3)
			end
		end
	else
		bringIn(player)
	end
end

local function tick(player: Player, line, now: number)
	local root = living(player)
	if not root or line.tool.Parent ~= player.Character then
		bringIn(player)
		return
	elseif (root.Position - line.from).Magnitude > 14 then
		bringIn(player)
		hooks.say(player, "You walked off, so the line came in.")
		return
	end

	if line.state == "wait" then
		if now < line.askAt then
			return
		end
		line.askAt = now + 1
		local near = 0
		local eager = {}
		for _, record in fish do
			if not record.busy and now > record.shyUntil and ((record.pos - line.at) * Vector3.new(1, 0, 1)).Magnitude < GameData.FISH_NOTICE then
				near += 1
				-- a fish that swam in after the bait is keener than one that lives here
				if rng:NextNumber() < line.stats.bite * (if record.visitor then 4 else 1) then
					table.insert(eager, record)
				end
			end
		end
		if #eager > 0 then
			local record = eager[rng:NextInteger(1, #eager)]
			record.busy = true
			record.part:SetAttribute("State", "lured")
			line.fish, line.state = record, "coming"
		elseif near == 0 and now > line.visitorAt then
			line.visitorAt = now + rng:NextNumber(7, 14)
			swimIn(line.at)
		end
	elseif line.state == "coming" then
		local record = line.fish
		if not fish[record.part] then
			line.fish, line.state = nil, "wait"
			return
		end
		-- its mouth, not its middle, comes to the float
		local under = Vector3.new(line.at.X, record.pos.Y, line.at.Z)
		local to = (under - record.pos) * Vector3.new(1, 0, 1)
		local gap = to.Magnitude - record.spec.r * 0.9
		if gap < 0.6 then
			line.state = "nibble"
			line.biteAt = now + rng:NextNumber(0.7, 2.6)
			line.float:SetAttribute("Nibble", true)
			return
		end
		record.pos += to.Unit * math.min(gap, (record.spec.walk + 5) * STEP)
		placeFish(record, math.atan2(-to.X, -to.Z))
	elseif line.state == "nibble" then
		if now > line.biteAt then
			line.state = "bite"
			local window = GameData.BITE_WINDOW + line.stats.tier * 0.1
			line.biteUntil = now + window + 0.25 -- a little grace for a slow connection
			line.float:SetAttribute("Bite", true)
			hooks.bite(player, line.at, window)
		end
	elseif line.state == "bite" and now > line.biteUntil then
		release(line.fish, now)
		line.fish, line.state = nil, "wait"
		line.askAt = now + rng:NextNumber(2, 4)
		line.float:SetAttribute("Bite", nil)
		line.float:SetAttribute("Nibble", nil)
		hooks.say(player, "It got away. Click as soon as the float goes under.", "bad")
	end
end

function FishingService.forget(player: Player)
	bringIn(player)
	lastUse[player] = nil
end

-- Studio playtests
function FishingService.debug(player: Player, change)
	if change.at then -- a fish of one kind, close to the float
		local line = lines[player]
		local record = line and addFish(GameData.fishById[change.at], line.at.X + 6, line.at.Z) or (line and addFish(GameData.fishById[change.at], line.at.X, line.at.Z + 6))
		if record then
			record.visitor = true
		end
		return record ~= nil
	end
	local n, tiers = 0, {}
	for _, record in fish do
		n += 1
		tiers[record.spec.tier] = (tiers[record.spec.tier] or 0) + 1
	end
	local t = {}
	for i = 1, 8 do
		t[i] = tiers[i] or 0
	end
	local line = lines[player]
	return n .. " fish, by tier " .. table.concat(t, "/") .. ", line: " .. (if line then line.state else "none")
end

function FishingService.start(hub: Vector3, callbacks)
	HUB = hub
	hooks = callbacks
	folder = workspace:WaitForChild("Animals")
	task.spawn(function()
		for i = 1, GameData.FISH_IN_WATER do
			stockOne(i % 3 == 0)
			task.wait()
		end
	end)
	task.spawn(function()
		while true do
			task.wait(STEP)
			local now = os.clock()
			for player, line in lines do
				local ok, err = pcall(tick, player, line, now)
				if not ok then
					warn("[Fishing] " .. tostring(err))
					bringIn(player)
				end
			end
			-- visitors nobody caught leave again
			for part, record in fish do
				if record.visitor and not record.busy then
					record.leaves = record.leaves or now + 60
					if now > record.leaves then
						fish[part] = nil
						part:Destroy()
					end
				end
			end
		end
	end)
end

return FishingService
