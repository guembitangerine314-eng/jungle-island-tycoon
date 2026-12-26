-- Wild animals: where they are, what they want, what they do to players and what players do to them.
-- Each animal is one unseen part in workspace.Animals. Players' devices draw the body on top of it (Client/Animals).
-- Attributes on the part tell them what to draw: Species, State, Hp, MaxHp, Hits.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameData"))
local Lava = require(ReplicatedStorage.Shared:WaitForChild("Lava"))

local AnimalService = {}

local STEP = 0.1
local ACTIVE_RANGE = 260 -- animals with no player this close stand still and cost nothing
local CHASE_SECONDS = 14
local WORLD_HALF = 2304

local rng = Random.new()
local folder = Instance.new("Folder")
folder.Name = "Animals"
folder.Parent = workspace

local HUB = Vector3.zero
local hooks -- set by start(): { hurt, killed, carry }
local wild = {} -- [part] = record
local carcasses = {} -- [part] = { spec, owner, untilOwner, gone }
local lastSwing = {} -- [Player] = os.clock()

local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Include
groundParams.FilterDescendantsInstances = { workspace.Terrain }
groundParams.IgnoreWater = true
local blockParams = RaycastParams.new()
blockParams.FilterType = Enum.RaycastFilterType.Include

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function groundAt(x: number, z: number): RaycastResult?
	return workspace:Raycast(Vector3.new(x, 420, z), Vector3.new(0, -480, 0), groundParams)
end
local function inCamp(p: Vector3): boolean
	return flat(p - HUB).Magnitude < GameData.SAFE_RADIUS
end

----------------------------------------------------------------------------------------------------
-- where animals live
----------------------------------------------------------------------------------------------------
local WALKABLE = { LeafyGrass = true, Grass = true, Ground = true, Mud = true, Sand = true, Slate = true, Basalt = true }
local function findHome(spec, zoneIndex: number): Vector3?
	local allowed = nil
	if spec.ground then
		allowed = {}
		for _, name in spec.ground do
			allowed[name] = true
		end
	end
	-- anywhere in its own ring; the ones that attack on sight keep a little further from the camps
	local from = GameData.ZONES[zoneIndex].from + (if spec.mood == "hunt" then 110 else 30)
	local to = GameData.ZONES[zoneIndex + 1] and GameData.ZONES[zoneIndex + 1].from or 2900
	for try = 1, 220 do
		local a = rng:NextNumber(0, math.pi * 2)
		local d = math.sqrt(from ^ 2 + rng:NextNumber() * (to ^ 2 - from ^ 2)) -- even over the ring's area
		local x, z = HUB.X + math.cos(a) * d, HUB.Z + math.sin(a) * d
		if math.abs(x) < WORLD_HALF and math.abs(z) < WORLD_HALF then
			local hit = groundAt(x, z)
			if hit and hit.Position.Y > 1 and hit.Normal.Y > 0.82 and not Lava.near(x, z, 10) then
				local name = hit.Material.Name
				-- after 160 misses a picky animal settles for any ground
				if (allowed and try <= 160 and allowed[name]) or ((not allowed or try > 160) and WALKABLE[name]) then
					return hit.Position
				end
			end
		end
	end
	return nil
end

local function place(record)
	local lift = record.part.Size.Y / 2
	record.part.CFrame = CFrame.new(record.pos + Vector3.new(0, lift, 0)) * CFrame.Angles(0, record.yaw, 0)
end

local function setState(record, state: string)
	if record.state ~= state then
		record.state = state
		record.since = os.clock()
		record.part:SetAttribute("State", state)
	end
end

local function newPart(spec, state: string): Part
	local size = math.max(spec.r * 1.6, 2)
	local part = Instance.new("Part")
	part.Name = spec.id
	part.Size = Vector3.new(size, size, size)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part:SetAttribute("Species", spec.id)
	part:SetAttribute("State", state)
	return part
end

local function spawnWild(spec, position: Vector3, zoneIndex: number?)
	local part = newPart(spec, "idle")
	part:SetAttribute("Hp", spec.hp)
	part:SetAttribute("MaxHp", spec.hp)
	part:SetAttribute("Hits", 0)
	local record = {
		part = part, spec = spec, zone = zoneIndex, hp = spec.hp, pos = position, home = position, yaw = rng:NextNumber(0, math.pi * 2),
		state = "idle", since = os.clock(), damage = {}, target = nil, goal = nil, restUntil = 0, tiredUntil = 0,
	}
	place(record)
	part.Parent = folder
	wild[part] = record
	return record
end

local function rollSpecies(zoneIndex: number)
	local u, tierIndex = rng:NextNumber(), 1
	for i, odds in GameData.ZONES[zoneIndex].animalOdds do
		tierIndex = i
		u -= odds
		if u < 0 then
			break
		end
	end
	local choices = GameData.animalsByTier[tierIndex]
	return choices[rng:NextInteger(1, #choices)]
end
-- the one that is always there
local boss = nil
local function bossArrives()
	local B = GameData.BOSS
	local spec = GameData.animalById[B.id]
	for _ = 1, 300 do
		local a, d = rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber()) * B.radius
		local x, z = B.near[1] + math.cos(a) * d, B.near[2] + math.sin(a) * d
		local hit = groundAt(x, z)
		local open = hit ~= nil and hit.Position.Y > 1 and WALKABLE[hit.Material.Name] and GameData.zoneAt(flat(hit.Position - HUB).Magnitude) == B.zone
		-- level ground all round: room for a fight, and to be seen coming
		for k = 0, 7 do
			local side = open and groundAt(x + math.cos(k * math.pi / 4) * 16, z + math.sin(k * math.pi / 4) * 16)
			open = side and math.abs(side.Position.Y - hit.Position.Y) < 5
		end
		if open then
			boss = spawnWild(spec, hit.Position, nil)
			boss.boss = true
			hooks.boss("back", nil)
			return
		end
	end
	warn("[Animals] no place for the boss")
end
-- where it is now, for everyone's map; nil while it is gone
function AnimalService.bossAt(): Vector3?
	return if boss and wild[boss.part] then boss.pos else nil
end
local function arrive(zoneIndex: number)
	local spec = rollSpecies(zoneIndex)
	local home = findHome(spec, zoneIndex)
	if home then
		spawnWild(spec, home, zoneIndex)
	end
end

----------------------------------------------------------------------------------------------------
-- moving
----------------------------------------------------------------------------------------------------
-- one step towards `goal`; returns false when nothing in that direction can be walked
local function moveTowards(record, goal: Vector3, speed: number, brave: boolean): boolean
	local to = flat(goal - record.pos)
	if to.Magnitude < 0.5 then
		return true
	end
	local wanted = math.atan2(-to.X, -to.Z)
	local step = math.min(speed * STEP, to.Magnitude)
	for _, turn in { 0, 0.6, -0.6, 1.2, -1.2, 1.9, -1.9 } do
		local yaw = wanted + turn
		local dir = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
		local nextPos = record.pos + dir * step
		local hit = groundAt(nextPos.X, nextPos.Z)
		if hit and not inCamp(nextPos) and (brave or not Lava.near(nextPos.X, nextPos.Z, 1.5)) then
			local y = hit.Position.Y
			local swims = y < -1.2
			local rise = (y - record.pos.Y) / math.max(step, 0.2)
			local wall = workspace:Raycast(record.pos + Vector3.new(0, math.max(record.spec.r * 0.8, 1.5), 0), dir * (record.spec.r + 2), blockParams)
			if (brave or not swims) and (rise < 1.3 or swims) and not wall then
				if swims then
					y = -1.2 -- it swims with its back out of the water
				end
				record.pos = Vector3.new(nextPos.X, y, nextPos.Z)
				-- turn the body smoothly
				local diff = (yaw - record.yaw + math.pi) % (2 * math.pi) - math.pi
				record.yaw += math.clamp(diff, -0.5, 0.5)
				place(record)
				return true
			end
		end
	end
	return false
end

local function face(record, point: Vector3)
	local to = flat(point - record.pos)
	if to.Magnitude > 0.1 then
		record.yaw = math.atan2(-to.X, -to.Z)
		place(record)
	end
end

local function living(player: Player?): BasePart?
	local character = player and player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root then
		return root :: BasePart
	end
	return nil
end

local function wander(record, now: number)
	local spec = record.spec
	if record.goal then
		if flat(record.goal - record.pos).Magnitude < 2 or not moveTowards(record, record.goal, spec.walk, false) then
			record.goal = nil
			record.restUntil = now + rng:NextNumber(2, 7)
			setState(record, "idle")
		else
			setState(record, "walk")
		end
	elseif now > record.restUntil then
		local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(8, 34)
		record.goal = record.home + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
	end
end

local function giveUp(record, now: number)
	record.target = nil
	record.goal = nil
	record.home = record.pos -- it stays where the chase ended
	record.tiredUntil = now + 6
	record.restUntil = now + 1.5
	setState(record, "idle")
end

local function think(record, now: number, nearest: Player?, nearestDist: number)
	local spec = record.spec

	if spec.mood == "flee" then
		local scared = record.target or (nearestDist < spec.sense and nearest)
		local root = living(scared or nil)
		if root and (root.Position - record.pos).Magnitude < spec.sense + 26 and now > record.tiredUntil then
			if not record.target then
				record.target = scared
				record.chaseSince = now
			end
			local away = flat(record.pos - root.Position)
			away = if away.Magnitude > 0.1 then away.Unit else Vector3.xAxis
			setState(record, "run")
			if not moveTowards(record, record.pos + away * 12, spec.run, false) or now - record.chaseSince > 7 then
				giveUp(record, now) -- out of breath: the chance to catch it
			end
		else
			if record.target then
				giveUp(record, now)
			end
			wander(record, now)
		end
		return
	end

	-- a strike once begun is finished: the player has `wind` seconds to step away
	if record.state == "windup" then
		local root = living(record.target)
		if now - record.since < spec.wind then
			if root and now - record.since < spec.wind * 0.6 then
				face(record, root.Position)
			end
			return
		end
		setState(record, "strike")
		if root then
			local gap = (root.Position - record.pos).Magnitude - spec.r
			local dir = Vector3.new(-math.sin(record.yaw), 0, -math.cos(record.yaw))
			local to = flat(root.Position - record.pos)
			if gap < spec.range + 2 and (to.Magnitude < spec.r + 1 or dir:Dot(to.Unit) > 0.3) then
				hooks.hurt(record.target, spec)
			end
		end
		return
	elseif record.state == "strike" then
		if now - record.since < 0.4 then
			return
		end
		setState(record, "recover")
		return
	elseif record.state == "recover" then
		if now - record.since < 0.9 then
			return
		end
	end

	if not record.target and spec.mood == "hunt" and nearest and nearestDist < spec.sense and now > record.tiredUntil then
		local root = living(nearest)
		if root and not inCamp(root.Position) and hooks.huntable(nearest) then
			record.target = nearest
			record.chaseSince = now
		end
	end
	if record.target then
		local root = living(record.target)
		if not root or inCamp(root.Position) or now - record.chaseSince > CHASE_SECONDS or (root.Position - record.pos).Magnitude > 130 then
			giveUp(record, now)
			return
		end
		local gap = (root.Position - record.pos).Magnitude - spec.r
		if gap <= spec.range then
			face(record, root.Position)
			setState(record, "windup")
			record.chaseSince = now -- a fight in progress is not a chase going nowhere
			return
		end
		setState(record, "run")
		if not moveTowards(record, root.Position, spec.run, true) then
			giveUp(record, now)
		end
		return
	end
	wander(record, now)
end

----------------------------------------------------------------------------------------------------
-- carcasses
----------------------------------------------------------------------------------------------------
function AnimalService.dropCarcass(spec, position: Vector3, yaw: number, owner: Player?)
	local hit = groundAt(position.X, position.Z)
	local ground = if hit then Vector3.new(position.X, math.max(hit.Position.Y, -0.6), position.Z) else position
	local part = newPart(spec, "dead")
	part.CFrame = CFrame.new(ground + Vector3.new(0, part.Size.Y / 2, 0)) * CFrame.Angles(0, yaw, 0)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Carry"
	prompt.ObjectText = spec.name
	prompt.HoldDuration = 0.4
	prompt.MaxActivationDistance = math.max(10, spec.r + 8)
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.Parent = part
	local now = os.clock()
	local record = { spec = spec, owner = owner, untilOwner = now + GameData.CARCASS_OWNER_SECONDS, gone = now + GameData.CARCASS_SECONDS }
	carcasses[part] = record
	part:SetAttribute("Hunter", owner and owner.UserId)
	prompt.Triggered:Connect(function(player)
		if carcasses[part] ~= record then
			return
		end
		local root = living(player)
		if not root or (root.Position - part.Position).Magnitude > prompt.MaxActivationDistance + 6 then
			return
		end
		if hooks.carry(player, spec, record.owner, os.clock() < record.untilOwner) then
			carcasses[part] = nil
			part:Destroy()
		end
	end)
	part.Parent = folder
	return part
end

----------------------------------------------------------------------------------------------------
-- players hitting animals
----------------------------------------------------------------------------------------------------
local function die(record)
	local helpers = {}
	for player, amount in record.damage do
		if player.Parent then
			table.insert(helpers, { player = player, dealt = amount })
		end
	end
	table.sort(helpers, function(a, b)
		return a.dealt > b.dealt
	end)
	local best = helpers[1] and helpers[1].player
	wild[record.part] = nil
	record.part:Destroy()
	AnimalService.dropCarcass(record.spec, record.pos, record.yaw, best)
	for i, h in helpers do
		hooks.killed(h.player, record.spec, GameData.killShare(h.dealt, record.spec.hp), i == 1, #helpers)
	end
	if record.boss then
		hooks.boss("beaten", best, math.max(#helpers - 1, 0))
		task.delay(GameData.BOSS.back, bossArrives)
	end
	if record.zone then
		task.delay(rng:NextNumber(GameData.ANIMAL_RESPAWN_SECONDS[1], GameData.ANIMAL_RESPAWN_SECONDS[2]), arrive, record.zone)
	end
end

-- one swing of a weapon. Everything is measured from where the server sees the player.
-- Returns the player's root part if the swing was allowed (nil if it came too soon) and how many animals it hit.
function AnimalService.swing(player: Player, weapon): (BasePart?, number)
	local now = os.clock()
	if now - (lastSwing[player] or 0) < weapon.cooldown * 0.9 then
		return nil, 0
	end
	local root = living(player)
	if not root then
		return nil, 0
	end
	lastSwing[player] = now
	local look = flat(root.CFrame.LookVector)
	look = if look.Magnitude > 0.05 then look.Unit else Vector3.zAxis
	local hitList = {}
	for part, record in wild do
		local to = record.pos + Vector3.new(0, record.spec.r * 0.6, 0) - root.Position
		local gap = to.Magnitude - record.spec.r
		if gap < weapon.range then
			local f = flat(to)
			if f.Magnitude < record.spec.r + 2 or look:Dot(f.Unit) > 0.15 then
				table.insert(hitList, { part = part, record = record, gap = gap })
			end
		end
	end
	table.sort(hitList, function(a, b)
		return a.gap < b.gap
	end)
	for i = 1, math.min(#hitList, 3) do -- a swing cuts through at most three animals
		local record = hitList[i].record
		record.damage[player] = (record.damage[player] or 0) + math.min(weapon.dmg, record.hp)
		record.hp -= weapon.dmg
		if record.boss then
			if now - (record.lastHit or -1e9) > GameData.BOSS_CALL_SECONDS and record.hp > 0 then
				hooks.boss("fight", player)
			end
			record.lastHit = now
		end
		hooks.hit(player, record.pos + Vector3.new(0, record.spec.r * 1.4, 0), weapon.dmg)
		if record.hp <= 0 then
			die(record)
		else
			record.part:SetAttribute("Hp", record.hp)
			record.part:SetAttribute("Hits", record.part:GetAttribute("Hits") + 1)
			if not record.target or record.spec.mood == "flee" then
				record.target = player
				record.chaseSince = now
				record.tiredUntil = 0
			end
		end
	end
	return root, #hitList
end

----------------------------------------------------------------------------------------------------
-- pens: tame animals on show at a camp. They walk about on the players' screens only.
----------------------------------------------------------------------------------------------------
function AnimalService.showInPen(spec, cf: CFrame, earns: string): Part
	local part = newPart(spec, "pen")
	part.CFrame = cf + Vector3.new(0, part.Size.Y / 2, 0)
	part:SetAttribute("Earns", earns)
	part.Parent = folder
	return part
end

function AnimalService.count(): (number, { number })
	local n, byZone = 0, {}
	for _, record in wild do
		n += 1
		byZone[record.zone or 0] = (byZone[record.zone or 0] or 0) + 1
	end
	return n, byZone
end

function AnimalService.forget(player: Player)
	lastSwing[player] = nil
	for _, record in wild do
		record.damage[player] = nil
		if record.target == player then
			record.target = nil
		end
	end
	for _, c in carcasses do
		if c.owner == player then
			c.owner = nil
		end
	end
end

-- Studio playtests: put one animal somewhere
function AnimalService.debugSpawn(id: string, position: Vector3)
	local hit = groundAt(position.X, position.Z)
	return spawnWild(GameData.animalById[id], if hit then hit.Position else position)
end
function AnimalService.debugList()
	return wild
end

function AnimalService.start(hub: Vector3, world: Instance, callbacks)
	HUB = hub
	hooks = callbacks
	blockParams.FilterDescendantsInstances = { world }
	task.spawn(function()
		for zoneIndex, zone in GameData.ZONES do
			for i = 1, zone.animals do
				arrive(zoneIndex)
				if i % 6 == 0 then
					task.wait()
				end
			end
		end
		bossArrives()
	end)
	task.spawn(function()
		while true do
			task.wait(STEP)
			local now = os.clock()
			local roots = {}
			for _, player in Players:GetPlayers() do
				local root = living(player)
				if root then
					roots[player] = root.Position
				end
			end
			for part, record in wild do
				local nearest, dist = nil, math.huge
				for player, p in roots do
					local d = (p - record.pos).Magnitude
					if d < dist then
						nearest, dist = player, d
					end
				end
				if dist < ACTIVE_RANGE then
					local ok, err = pcall(think, record, now, nearest, dist)
					if not ok then
						warn("[Animals] " .. record.spec.id .. ": " .. tostring(err))
						giveUp(record, now)
					end
				elseif record.state ~= "idle" then
					giveUp(record, now)
				end
			end
			for part, c in carcasses do
				if now > c.gone then
					carcasses[part] = nil
					part:Destroy()
				end
			end
		end
	end)
end

return AnimalService
