-- The whole game runs here: who owns which camp, what grows where, what a gather rolls, what a bed earns.
-- Clients only ask (through prompts and the Action remote) and are told the result.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local PlantModels = require(Shared:WaitForChild("PlantModels"))
local Odds = require(Shared:WaitForChild("Odds"))
local Lava = require(Shared:WaitForChild("Lava"))
local MapData = require(Shared:WaitForChild("MapData"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local AnimalService = require(script.Parent:WaitForChild("AnimalService"))
local TreeService = require(script.Parent:WaitForChild("TreeService"))
local FishingService = require(script.Parent:WaitForChild("FishingService"))
local AnimalModels = require(Shared:WaitForChild("AnimalModels"))
local WeaponModels = require(Shared:WaitForChild("WeaponModels"))
local BoardService = require(script.Parent:WaitForChild("BoardService"))
local StoreService = require(script.Parent:WaitForChild("StoreService"))
local DropService = require(script.Parent:WaitForChild("DropService"))
local FriendService = require(script.Parent:WaitForChild("FriendService"))
local RewardService = require(script.Parent:WaitForChild("RewardService"))
local OwnerService = require(script.Parent:WaitForChild("OwnerService"))
local Track = require(script.Parent:WaitForChild("Track"))
local BadgeKeeper = require(script.Parent:WaitForChild("BadgeKeeper"))

local rng = Random.new()

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local function remote(name: string): RemoteEvent
	local r = Instance.new("RemoteEvent")
	r.Name = name
	r.Parent = remotes
	return r
end
local StateRemote = remote("State") -- server -> one client: their numbers
local NotifyRemote = remote("Notify") -- server -> client(s): things to show
local ActionRemote = remote("Action") -- client -> server: a button was pressed
remotes.Parent = ReplicatedStorage
require(script.Parent:WaitForChild("MeshBuilder")).start() -- the art, before anything is built from it

local world = workspace:WaitForChild("World")
local HUB: Vector3 = world:GetAttribute("Hub") or Vector3.zero
local WORLD_HALF = 2304 -- the island data covers x and z from -2304 to 2304
local plantsFolder = Instance.new("Folder")
plantsFolder.Name = "Plants"
plantsFolder.Parent = workspace

local currentEvent = nil -- the jungle event running now (an entry of GameData.EVENTS)

----------------------------------------------------------------------------------------------------
-- numbers
----------------------------------------------------------------------------------------------------
local serverLuckEnds = 0 -- os.time() when the bought Luck x2 runs out; everyone on the server has it
local partyEnds = 0 -- the same for the bought double income
local zoneOf = {} -- [Player] = which ring of GameData.ZONES they stand in
local plotOf = {} -- [Player] = their camp
local lastSpot = {} -- [Player] = { where, when }: to notice someone crossing the island faster than legs can
local tooFast = {} -- [Player] = os.clock() until which they pick nothing

local function ringOf(position: Vector3): number
	return GameData.zoneAt(((position - HUB) * Vector3.new(1, 0, 1)).Magnitude)
end

local function luckOf(data): number
	return (1 + data.luck / 100) * (1 + GameData.REBIRTH_LUCK * data.rebirth) * (currentEvent and currentEvent.luck or 1)
		* (if os.time() < serverLuckEnds then GameData.SERVER_LUCK_MULT else 1) * GameData.charmMult(data.passes, data.charm)
end

-- everything that multiplies a bed or a pen slot, day in day out
local function campMult(data): number
	return GameData.incomeMult(data.rebirth, data.found) * GameData.passMult(data.passes)
end

-- what the camp earns per tick on an ordinary day. Rewards and offline pay are worked out from this one.
local function baseIncomeOf(data): number
	local sum = 0
	for _, item in data.beds do
		sum += GameData.itemValue(item)
	end
	sum += GameData.penValue(data.pen)
	return math.round(sum * campMult(data))
end

-- what multiplies it for the moment: an event, Coin Rushes, friends on the server
local function boostOf(player: Player, data): number
	return (currentEvent and currentEvent.income or 1) * (if data.rushLeft > 0 then GameData.RUSH_MULT else 1)
		* (if os.time() < partyEnds then GameData.RUSH_MULT else 1) * GameData.friendMult(FriendService.count(player))
end

-- what it earns right now
local function incomeOf(player: Player, data): number
	return math.round(baseIncomeOf(data) * boostOf(player, data))
end

local function bedsUsed(data): number
	local n = 0
	for _ in data.beds do
		n += 1
	end
	return n
end

-- over a player's head, for everyone: their Index title and, below it, the rarest thing they ever found.
-- The glow that goes with the find is drawn by each device from the attributes set here.
local function showTitle(player: Player)
	local data = DataService.get(player)
	local head = player.Character and player.Character:FindFirstChild("Head")
	if not data then
		return
	end
	local title = GameData.titleFor(GameData.foundCount(data.found))
	player:SetAttribute("Title", title)
	player:SetAttribute("VIP", data.passes.vip == true)
	player:SetAttribute("Trail", if data.passes[data.trail] then data.trail else "")
	local find = data.bestFind
	local thing = find and GameData.itemById[find.p]
	local variant = find and find.v and GameData.VARIANTS[find.v]
	local color = if variant then variant.color elseif thing then GameData.TIERS[thing.tier].color else Color3.new(1, 1, 1)
	player:SetAttribute("AuraLevel", if thing and not data.auraOff then GameData.auraLevel(data.bestOneIn) else 0)
	player:SetAttribute("AuraColor", color)
	if not head then
		return
	end
	local gui = head:FindFirstChild("TitleTag")
	if not gui then
		gui = Instance.new("BillboardGui")
		gui.Name = "TitleTag"
		gui.Size = UDim2.fromOffset(300, 44)
		gui.StudsOffset = Vector3.new(0, 2.8, 0)
		gui.MaxDistance = 70
		gui.LightInfluence = 0
		for i, name in { "Text", "Best" } do
			local label = Instance.new("TextLabel")
			label.Name = name
			label.BackgroundTransparency = 1
			label.Size = UDim2.new(1, 0, 0, 22)
			label.Position = UDim2.fromOffset(0, (i - 1) * 21)
			label.Font = Enum.Font.FredokaOne
			label.TextSize = if i == 1 then 16 else 15
			label.TextColor3 = Color3.fromRGB(255, 214, 110)
			label.TextStrokeTransparency = 0
			label.TextStrokeColor3 = Color3.fromRGB(40, 28, 12)
			label.RichText = true
			label.Parent = gui
		end
		gui.Parent = head
	end
	gui.Text.Text = (if data.passes.vip then '<font color="#ff9a3c">VIP</font>  ' else "") .. title
	gui.Best.Text = if thing and data.bestOneIn >= GameData.AURA_AT[1] then (if variant then variant.name .. " " else "") .. thing.name .. "  1 in " .. GameData.commas(data.bestOneIn) else ""
	gui.Best.TextColor3 = color
end

-- a find that beats their record: from now on that is what they glow with
local function noteBest(player: Player, data, id: string, variantIndex: number?, oneIn: number)
	if oneIn > data.bestOneIn then
		data.bestOneIn = oneIn
		data.bestFind = { p = id, v = variantIndex }
		showTitle(player)
	end
end

local carrying = {} -- [Player] = animal id held overhead
local homeAt = {} -- [Player] = os.clock() when To Camp works again

local function today(): number
	return math.floor(os.time() / 86400) -- UTC day number
end

-- the seven-day visit rewards as this player sees them right now
local function dailyState(data)
	local day, canClaim = GameData.dailyNext(data.dailyDay or 0, data.dailyLast or 0, today())
	local income = baseIncomeOf(data)
	local rewards = {}
	for i, reward in GameData.DAILY do
		if reward.tier then
			rewards[i] = { text = GameData.VARIANTS[GameData.variantIndex[reward.variant]].name .. " " .. GameData.TIERS[reward.tier].name .. " plant" }
		else
			rewards[i] = { coins = GameData.dailyCoins(i, income) }
		end
	end
	return { day = day, canClaim = canClaim, wait = 86400 - os.time() % 86400, rewards = rewards }
end

-- pays for every step of the guide that is done and moves on to the next one
local function checkGuide(player: Player, data)
	while true do
		local step = GameData.GUIDE[data.guide]
		if not step or not step.done(data) then
			return
		end
		data.guide += 1
		data.coins += step.coins or 0
		data.rushes += step.rushes or 0
		Track.coins(player, step.coins or 0, "guide")
		Track.step(player, data.guide + 1, step.id) -- 1 is joining, 2 the opening
		NotifyRemote:FireClient(player, { kind = "step", id = step.id, coins = step.coins, rushes = step.rushes })
	end
end

local deepFinds = {} -- [Player] = that plant's model
local placeDeepFind -- the plant at the end of the first trail; defined with the plants

local function sendState(player: Player)
	local data = DataService.get(player)
	if not data then
		return
	end
	checkGuide(player, data)
	placeDeepFind(player, data)
	BadgeKeeper.check(player, data)
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Coins.Value = math.floor(data.coins)
		stats.Rebirths.Value = data.rebirth
	end
	local income = incomeOf(player, data)
	-- for the Camps panel on everyone's screen
	player:SetAttribute("Income", income)
	player:SetAttribute("Rebirths", data.rebirth)
	player:SetAttribute("Likes", data.likes)
	player:SetAttribute("Best", data.bestOneIn)
	player:SetAttribute("RunSpeed", GameData.runSpeed(data.speed) * GameData.swiftMult(data.passes, data.swift2))
	-- what the two camp buttons would do
	local put, _, rest, gain = GameData.bestPlan(data.bag, data.beds, data.bedCount)
	local sellCoins = 0
	for _, i in rest do
		sellCoins += GameData.sellPrice(data.bag[i], data.rebirth, data.found)
	end
	local zone = zoneOf[player] or 1
	StateRemote:FireClient(player, {
		coins = math.floor(data.coins),
		income = income,
		boost = boostOf(player, data),
		friends = FriendService.count(player),
		bag = #data.bag,
		bagMax = GameData.BAG_MAX,
		beds = bedsUsed(data),
		bedCount = data.bedCount,
		plantCount = GameData.countOf(put),
		plantGain = math.round(gain * campMult(data) * boostOf(player, data)),
		sellCount = #rest,
		sellCoins = sellCoins,
		luck = data.luck,
		luckMult = luckOf(data) * GameData.ZONES[zone].luck, -- right here, this moment
		luckCost = if data.luck < GameData.LUCK_MAX then GameData.luckCost(data.luck) else nil,
		speed = data.speed,
		speedCost = if data.speed < GameData.SPEED_MAX then GameData.speedCost(data.speed) else nil,
		zone = zone,
		visited = data.visited,
		guide = data.guide,
		rebirth = data.rebirth,
		rebirthCost = if data.rebirth < GameData.REBIRTH_MAX then GameData.rebirthCost(data.rebirth) else nil,
		saving = not DataService.isMemoryOnly(),
		gathers = data.gathers,
		found = data.found,
		foundVariants = data.foundVariants,
		bestOneIn = data.bestOneIn,
		bestFind = data.bestFind,
		auraOff = data.auraOff,
		musicOff = data.musicOff,
		sfxOff = data.sfxOff,
		lowGfx = data.lowGfx,
		mouseFree = data.mouseFree,
		tierSets = GameData.tierSets(data.found),
		indexSeen = data.indexSeen == true,
		daily = dailyState(data),
		gifts = RewardService.state(data, baseIncomeOf(data)),
		groupGift = data.groupGift,
		pen = GameData.countOf(data.pen),
		penSlots = GameData.penSlots(data.passes, data.penBought),
		kills = data.kills,
		weapons = data.weapons,
		foundAnimals = data.foundAnimals,
		foundFish = data.foundFish,
		carrying = carrying[player],
		passes = data.passes,
		penBought = data.penBought,
		rushes = data.rushes,
		rushLeft = data.rushLeft,
		autoOff = data.autoOff,
		gildedOff = data.gildedOff,
		restricted = StoreService.isRestricted(player),
		playSeconds = data.playSeconds,
		offers = data.offers,
		charm = data.charm,
		swift2 = data.swift2,
		trail = data.trail,
		mainOffers = data.mainOffers,
		likes = data.likes,
		liked = if data.likedDay == today() then data.liked else {},
		homeWait = math.max(0, math.ceil((homeAt[player] or 0) - os.clock())),
		owner = OwnerService.isOwner(player),
	})
end

local function toast(player: Player, text: string, kind: string?)
	NotifyRemote:FireClient(player, { kind = "toast", text = text, tone = kind })
end

----------------------------------------------------------------------------------------------------
-- building blocks
----------------------------------------------------------------------------------------------------
local function part(props): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in props do
		(p :: any)[key] = value
	end
	return p
end

local function billboard(adornee: BasePart, lines: { { text: string, color: Color3, size: number } }, height: number, seenFrom: number?)
	local gui = Instance.new("BillboardGui")
	gui.Adornee = adornee
	gui.Size = UDim2.fromOffset(220, 22 * #lines + 6)
	gui.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	gui.MaxDistance = seenFrom or 70
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	local layout = Instance.new("UIListLayout")
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = gui
	for _, line in lines do
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, 0, 0, line.size + 4)
		label.Font = Enum.Font.FredokaOne
		label.TextSize = line.size
		label.TextColor3 = line.color
		label.TextStrokeTransparency = 0
		label.TextStrokeColor3 = Color3.fromRGB(11, 26, 15)
		label.Text = line.text
		label.Parent = gui
	end
	gui.Parent = adornee
	return gui
end

local function plantTitle(plant, variantIndex: number?): string
	local variant = variantIndex and GameData.VARIANTS[variantIndex]
	return if variant then variant.name .. " " .. plant.name else plant.name
end

local function buildPlant(plant, variantIndex: number?, scale: number): Model
	local tier = GameData.TIERS[plant.tier]
	local variant = variantIndex and GameData.VARIANTS[variantIndex]
	-- the top four tiers give off a little light in their tier colour
	return PlantModels.build(plant.id, variant, scale, if plant.tier >= 5 then tier.color else nil)
end

----------------------------------------------------------------------------------------------------
-- camps: eight fixed plots, one per player, handed out on join
----------------------------------------------------------------------------------------------------
local plots = {}
for _, model in world:WaitForChild("Plots"):GetChildren() do
	table.insert(plots, { model = model, owner = nil :: Player?, bedParts = {}, bedPrompts = {}, penShown = {} })
end
table.sort(plots, function(a, b)
	return a.model.Name < b.model.Name
end)

local function setSign(plot, text: string)
	local label = plot.model:FindFirstChild("SignText", true)
	if label and label:IsA("TextLabel") then
		label.Text = text
	end
end
local function campSign(plot)
	local owner = plot.owner
	local data = owner and DataService.get(owner)
	if not owner or not data then
		setSign(plot, "Empty camp")
		return
	end
	setSign(plot, owner.DisplayName .. "'s Camp" .. (if data.likes > 0 then "\n" .. GameData.commas(data.likes) .. (if data.likes == 1 then " Like" else " Likes") else ""))
end

local function renderBed(plot, index: number)
	local bed = plot.bedParts[index]
	for _, name in { "Display", "Price" } do
		local old = bed:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	local owner = plot.owner
	local data = owner and DataService.get(owner)
	local locked = data == nil or index > data.bedCount
	local nextUp = data ~= nil and index == data.bedCount + 1
	bed.Color = if locked then Color3.fromRGB(70, 62, 54) else Color3.fromRGB(104, 66, 38)
	bed:SetAttribute("Locked", locked)
	local item = data and data.beds[tostring(index)]
	local plant = item and GameData.itemById[item.p]
	local prompt = plot.bedPrompts[index]
	prompt.Enabled = data ~= nil and (not locked or nextUp)
	prompt.HoldDuration = if nextUp then 0.35 else 0
	if nextUp then
		local cost = GameData.BED_COSTS[index - GameData.BEDS_START]
		prompt.ActionText = "Open this bed"
		prompt.ObjectText = GameData.commas(cost) .. " coins"
		billboard(bed, {
			{ text = "New bed", color = Color3.new(1, 1, 1), size = 16 },
			{ text = GameData.commas(cost) .. " coins", color = Color3.fromRGB(255, 214, 110), size = 16 },
		}, 2.2).Name = "Price"
		return
	end
	prompt.ActionText = if plant then "Take back" else "Plant your best"
	prompt.ObjectText = if plant then plantTitle(plant, item.v) else "Soil bed"
	if not plant then
		return
	end
	local display = if GameData.fishById[item.p] then AnimalModels.tank(item.p) else buildPlant(plant, item.v, 1.15)
	display.Name = "Display"
	display:PivotTo(CFrame.new(bed.Position + Vector3.new(0, bed.Size.Y / 2, 0)))
	local tier = GameData.TIERS[plant.tier]
	local earns = math.round(GameData.itemValue(item) * campMult(data))
	billboard(display.PrimaryPart, {
		{ text = plantTitle(plant, item.v), color = Color3.new(1, 1, 1), size = 17 },
		{ text = "+" .. GameData.short(earns) .. " / " .. GameData.TICK_SECONDS .. "s", color = tier.color, size = 15 },
	}, 1.5, 30)
	display.Parent = bed
end

local function renderPen(plot)
	for _, part in plot.penShown do
		part:Destroy()
	end
	table.clear(plot.penShown)
	local owner = plot.owner
	local data = owner and DataService.get(owner)
	local pen = plot.model:FindFirstChild("Pen")
	if not data or not pen then
		return
	end
	local mult = campMult(data)
	for key, id in data.pen do
		local spec, slot = GameData.animalById[id], pen:FindFirstChild("Slot" .. key)
		if spec and slot then
			table.insert(plot.penShown, AnimalService.showInPen(spec, slot.CFrame, "+" .. GameData.short(math.round(spec.value * mult)) .. " / " .. GameData.TICK_SECONDS .. "s"))
		end
	end
end

-- the Starter Pack's banner, across the path from the camp's sign
local function renderBanner(plot)
	local old = plot.model:FindFirstChild("Banner")
	if old then
		old:Destroy()
	end
	local data = plot.owner and DataService.get(plot.owner)
	if not data or not data.passes.starter then
		return
	end
	local m = Instance.new("Model")
	m.Name = "Banner"
	local base = plot.model:GetPivot() * CFrame.new(15, -4.5, -37)
	local WOOD, BRASS = Color3.fromRGB(104, 70, 42), Color3.fromRGB(246, 190, 56)
	part({ Size = Vector3.new(0.8, 17, 0.8), CFrame = base * CFrame.new(0, 8.5, 0), Color = WOOD, Material = Enum.Material.Wood, CastShadow = true, Parent = m })
	part({ Size = Vector3.new(6.4, 0.5, 0.5), CFrame = base * CFrame.new(-2.6, 15.6, 0), Color = WOOD, Material = Enum.Material.Wood, Parent = m })
	part({ Size = Vector3.new(5, 8.6, 0.16), CFrame = base * CFrame.new(-2.9, 11.1, 0), Color = Color3.fromRGB(176, 48, 38), Material = Enum.Material.Fabric, CastShadow = true, Parent = m })
	for _, x in { -5.2, -0.6 } do
		part({ Size = Vector3.new(0.4, 8.6, 0.2), CFrame = base * CFrame.new(x, 11.1, 0), Color = BRASS, Material = Enum.Material.Fabric, Parent = m })
	end
	for _, turn in { 45, 90, 135, 180 } do -- a compass star
		part({ Size = Vector3.new(0.45, if turn % 90 == 0 then 3.6 else 2.2, 0.3), CFrame = base * CFrame.new(-2.9, 11.4, 0) * CFrame.Angles(0, 0, math.rad(turn)), Color = BRASS, Material = Enum.Material.SmoothPlastic, Parent = m })
	end
	part({ Shape = Enum.PartType.Ball, Size = Vector3.one * 1.3, CFrame = base * CFrame.new(0, 17.4, 0), Color = BRASS, Material = Enum.Material.Metal, Parent = m })
	local lamp = part({ Size = Vector3.new(0.9, 1.2, 0.9), CFrame = base * CFrame.new(0.9, 6, 0), Color = Color3.fromRGB(255, 214, 130), Material = Enum.Material.Neon, Parent = m })
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = Color3.fromRGB(255, 200, 120), 18, 1.2
	light.Parent = lamp
	m.Parent = plot.model
end

-- Gilded Camp: gold rails and posts, a marble deck. Looks only: each player's device draws it (Client/Scenery).
local function dressCamp(plot)
	local data = plot.owner and DataService.get(plot.owner)
	plot.model:SetAttribute("Gilded", data ~= nil and data.passes.gilded == true and not data.gildedOff)
end

local function renderPlot(plot)
	for index in plot.bedParts do
		renderBed(plot, index)
	end
	renderPen(plot)
	renderBanner(plot)
	dressCamp(plot)
end

local function moveToCamp(player: Player)
	local plot = plotOf[player]
	local character = player.Character
	if plot and character then
		local spawnPart = plot.model:FindFirstChild("Spawn", true)
		if spawnPart then
			local at = spawnPart.CFrame + Vector3.new(0, 4, 0)
			-- coming home from far away: have the ground there before the feet
			if (character:GetPivot().Position - at.Position).Magnitude > 300 then
				local root = character.PrimaryPart
				if root then
					root.Anchored = true
				end
				pcall(function()
					player:RequestStreamAroundAsync(at.Position, 3)
				end)
				if root then
					root.Anchored = false
				end
				if player.Character ~= character or plotOf[player] ~= plot then
					return
				end
			end
			character:PivotTo(at)
			lastSpot[player] = nil
		end
	end
end

local function takePlot(player: Player): boolean
	for _, plot in plots do
		if not plot.owner then
			plot.owner = player
			plotOf[player] = plot
			plot.model:SetAttribute("OwnerId", player.UserId)
			campSign(plot)
			renderPlot(plot)
			return true
		end
	end
	return false
end

local function freePlot(player: Player)
	local plot = plotOf[player]
	if plot then
		plotOf[player] = nil
		plot.owner = nil
		plot.model:SetAttribute("OwnerId", nil)
		campSign(plot)
		renderPlot(plot)
	end
end

----------------------------------------------------------------------------------------------------
-- wild plants
----------------------------------------------------------------------------------------------------
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = { workspace.Terrain }

local function plotCenter(plot): Vector3
	return plot.model:GetPivot().Position
end

-- a point on the island's ground, in a ring around `near`
local BARE = { [Enum.Material.Water] = true, [Enum.Material.CrackedLava] = true }
-- landmarks that take up ground: { centre, radius }
local keepClear = {}
do
	local landmarks = world:FindFirstChild("Landmarks")
	for _, m in if landmarks then landmarks:GetChildren() else {} do
		local at, clear = m:GetAttribute("At"), m:GetAttribute("Clear")
		if typeof(at) == "Vector3" and type(clear) == "number" and clear > 0 then
			table.insert(keepClear, { at, clear })
		end
	end
end
local function findSpot(near: Vector3, minDist: number, maxDist: number): Vector3?
	for _ = 1, 200 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local d = math.sqrt(minDist ^ 2 + rng:NextNumber() * (maxDist ^ 2 - minDist ^ 2)) -- even over the ring's area
		local x, z = near.X + math.cos(angle) * d, near.Z + math.sin(angle) * d
		local ok = (x - HUB.X) ^ 2 + (z - HUB.Z) ^ 2 > 34 ^ 2 and math.abs(x) < WORLD_HALF and math.abs(z) < WORLD_HALF
		for _, c in keepClear do
			if (x - c[1].X) ^ 2 + (z - c[1].Z) ^ 2 < c[2] ^ 2 then
				ok = false
				break
			end
		end
		if ok then
			for _, plot in plots do
				local c = plotCenter(plot)
				local penCentre = (plot.model:GetPivot() * CFrame.new(0, 0, 49)).Position
				if (Vector3.new(x, c.Y, z) - c).Magnitude < 36 or (Vector3.new(x, penCentre.Y, z) - penCentre).Magnitude < 43 then
					ok = false
					break
				end
			end
		end
		if ok then
			-- dry, walkable ground only: not water, not the crater, not a cliff face
			local hit = workspace:Raycast(Vector3.new(x, 420, z), Vector3.new(0, -470, 0), rayParams)
			if hit and not BARE[hit.Material] and hit.Position.Y > 1.5 and hit.Normal.Y > 0.78 and not Lava.near(x, z, 8) then
				return hit.Position
			end
		end
	end
	return nil
end

local gather -- defined below
local quietUntil = os.clock() + 25 -- the first plants of a new server are not news

-- a soft column of light over a plant worth walking to, fading out into the sky
local function beacon(model: Model, color: Color3, height: number)
	local head = model.PrimaryPart :: BasePart
	local foot, top = Instance.new("Attachment"), Instance.new("Attachment")
	foot.Name, top.Name = "Foot", "Top"
	local drop = head.Position.Y - model:GetPivot().Position.Y
	foot.Position, top.Position = Vector3.new(0, -drop - height * 0.08, 0), Vector3.new(0, height, 0)
	foot.Parent, top.Parent = head, head
	local wide = 4 + height / 40
	local beam = Instance.new("Beam")
	beam.Name = "Beacon"
	beam.Attachment0, beam.Attachment1 = foot, top
	beam.Width0, beam.Width1 = wide, wide * 0.55
	beam.FaceCamera = true
	beam.Segments = 1
	-- one soft puff stretched over the whole length: no hard edges anywhere
	beam.Texture = "rbxasset://textures/particles/smoke_main.dds"
	beam.TextureMode, beam.TextureLength, beam.TextureSpeed = Enum.TextureMode.Stretch, 1, 0
	beam.LightEmission, beam.LightInfluence, beam.Brightness = 1, 0, 2.4
	beam.Color = ColorSequence.new(color)
	beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.15), NumberSequenceKeypoint.new(1, 1) })
	beam.Parent = head
end

local function spawnPlant(tierIndex: number, position: Vector3, zone: number, ownerId: number?, event)
	local choices = GameData.plantsByTier[tierIndex]
	local plant = choices[rng:NextInteger(1, #choices)]
	local tier = GameData.TIERS[tierIndex]
	local model = buildPlant(plant, nil, 1.2)
	model:PivotTo(CFrame.new(position - Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0))
	model:SetAttribute("PlantId", plant.id)
	model:SetAttribute("Zone", zone)
	if event then
		model:SetAttribute("Event", event.id) -- withers when the event ends
		beacon(model, event.color, 34)
	elseif tierIndex >= 4 then
		beacon(model, tier.color, if tierIndex >= 7 then 260 elseif tierIndex == 6 then 130 else 34 + tierIndex * 6)
		if tierIndex >= GameData.GROWN_NEWS then
			model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- on every map, however far away
		end
	elseif ownerId then
		beacon(model, Color3.fromRGB(255, 214, 110), 34)
	end
	if ownerId then
		model:SetAttribute("OwnerId", ownerId) -- a new player's first plants: nobody else can take them
	end
	billboard(model.PrimaryPart, {
		{ text = plant.name, color = Color3.new(1, 1, 1), size = 16 },
		{ text = tier.name, color = tier.color, size = 14 },
	}, 1.3)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Pick"
	prompt.ObjectText = plant.name
	prompt.HoldDuration = 0.2
	prompt.MaxActivationDistance = 11
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom -- drawn by the HUD
	prompt.Parent = model.PrimaryPart
	prompt.Triggered:Connect(function(player)
		gather(player, model)
	end)
	model.Parent = plantsFolder
	return model
end

-- one plant grows somewhere in a ring. `luck`: of the player whose picking made room for it, before the ring's own
-- the Legendary plant at the end of the first trail: it stands there for its player for as long as they need it
function placeDeepFind(player: Player, data)
	local step = GameData.GUIDE[data.guide]
	if not step or step.id ~= "deep" or data.deepFind or (deepFinds[player] and deepFinds[player].Parent) then
		return
	end
	local list = MapData.toDeep
	local spot = findSpot(Vector3.new(list[#list - 2], list[#list - 1], list[#list]), 9, 30)
	if spot then
		local model = spawnPlant(GameData.DEEP_FIND_TIER, spot, 3, player.UserId)
		model:SetAttribute("Gift", "deep")
		model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- the marker points at it from the camp
		deepFinds[player] = model
	end
end

local function regrow(zone: number, luck: number)
	local ring, after = GameData.ZONES[zone], GameData.ZONES[zone + 1]
	local spot = findSpot(HUB, math.max(ring.from, 45), if after then after.from else 2900)
	if spot then
		local chances = Odds.tier(GameData.TIERS, luck * ring.luck, currentEvent)
		local model = spawnPlant(Odds.pick(chances, rng:NextNumber()), spot, zone)
		local plant = GameData.plantById[model:GetAttribute("PlantId")]
		if plant.tier >= GameData.GROWN_NEWS and #Players:GetPlayers() > 0 and os.clock() > quietUntil then
			NotifyRemote:FireAllClients({ kind = "grown", plant = plant.id, zone = zone }) -- a race for whoever gets there first
		end
	end
end

-- A plant goes into the bag: the Index, the best-find record, the find moment and the server feed.
-- `counts`: it was picked in the jungle. What the game hands out goes in the bag and the Index, but it is no find:
-- it sets no record, lights no glow and is not told to the server.
-- `gift`: the two plants every new player is led to. They were bound to get them, so no record and no news; but it is a big moment.
local function collect(player: Player, data, plant, variantIndex: number?, counts: boolean, gift: boolean?)
	table.insert(data.bag, { p = plant.id, v = variantIndex })
	if counts then
		data.gathers += 1
	end
	local newSpecies = not data.found[plant.id]
	data.found[plant.id] = true
	local newVariant = false
	if variantIndex then
		local variantId = GameData.VARIANTS[variantIndex].id
		data.foundVariants[plant.id] = data.foundVariants[plant.id] or {}
		newVariant = not data.foundVariants[plant.id][variantId]
		data.foundVariants[plant.id][variantId] = true
	end
	local oneIn = GameData.oneIn(plant.id, variantIndex)
	if counts and not gift then
		noteBest(player, data, plant.id, variantIndex, oneIn)
	end
	if newSpecies then
		local count = GameData.foundCount(data.found)
		if GameData.titleFor(count) ~= GameData.titleFor(count - 1) then
			toast(player, "New title: " .. GameData.titleFor(count) .. ". Everyone can see it over your head.", "good")
		end
		showTitle(player)
		-- the last plant of a tier: the camp earns more from now on
		local whole = true
		for _, other in GameData.plantsByTier[plant.tier] do
			if not data.found[other.id] then
				whole = false
				break
			end
		end
		if whole then
			toast(player, "All " .. GameData.TIERS[plant.tier].name .. " plants found. Your camp earns +" .. math.round(GameData.TIER_SET_INCOME * 100) .. "% more for good.", "good")
			local plot = plotOf[player]
			if plot then
				renderPlot(plot)
			end
		end
	end

	local find = { kind = "find", plant = plant.id, variant = variantIndex, oneIn = oneIn, newSpecies = newSpecies, newVariant = newVariant, big = gift }
	NotifyRemote:FireClient(player, find)
	if counts and not gift and oneIn >= 100 then
		-- the whole server hears about a big find
		for _, other in Players:GetPlayers() do
			if other ~= player then
				NotifyRemote:FireClient(other, { kind = "feed", who = player.DisplayName, plant = plant.id, variant = variantIndex, oneIn = oneIn })
			end
		end
	end
end

function gather(player: Player, model: Model)
	local data = DataService.get(player)
	if not data or model.Parent ~= plantsFolder or model:GetAttribute("Taken") then
		return
	end
	local ownerId = model:GetAttribute("OwnerId")
	if ownerId and ownerId ~= player.UserId then
		return
	end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or (root.Position - model:GetPivot().Position).Magnitude > GameData.GATHER_RANGE then
		return
	end
	if os.clock() < (tooFast[player] or 0) then
		return -- they did not walk here
	end
	if #data.bag >= GameData.BAG_MAX then
		toast(player, "Your bag is full. Go home to plant and sell.", "bad")
		return
	end
	local plant = GameData.plantById[model:GetAttribute("PlantId")]
	if not plant then
		return
	end
	model:SetAttribute("Taken", true)

	-- the roll, with the luck of the ring the plant stands in
	local zone = model:GetAttribute("Zone") or 1
	local chances = Odds.variant(GameData.VARIANTS, luckOf(data) * GameData.ZONES[zone].luck, currentEvent)
	local variantIndex: number? = Odds.pick(chances, rng:NextNumber()) - 1
	if variantIndex == 0 then
		variantIndex = nil
	end
	local isFirstEver = data.gathers == 0
	if isFirstEver then
		local floor = GameData.variantIndex[GameData.FIRST_GATHER_VARIANT]
		if GameData.variantMult(variantIndex) < GameData.variantMult(floor) then
			variantIndex = floor
		end
	end

	local gift = model:GetAttribute("Gift")
	if gift == "deep" then
		data.deepFind = true
	end
	collect(player, data, plant, variantIndex, true, gift ~= nil)

	local fromEvent = model:GetAttribute("Event") ~= nil
	model:Destroy()
	if not ownerId and not fromEvent then
		local luck = luckOf(data)
		task.delay(rng:NextNumber(GameData.REGROW_SECONDS[1], GameData.REGROW_SECONDS[2]) / (currentEvent and currentEvent.regrow or 1), regrow, zone, luck)
	end
	if isFirstEver then
		-- inside the first minute: an Epic in front of the ramp, for this player only. Never behind, where the tent stands in the way
		local plot = plotOf[player]
		local spot = plot and findSpot((plot.model:GetPivot() * CFrame.new(0, 0, -48)).Position, 1, 13)
		if spot then
			spawnPlant(GameData.FIRST_FIND_TIER, spot, 1, player.UserId):SetAttribute("Gift", "first")
		end
	end
	sendState(player)
end

----------------------------------------------------------------------------------------------------
-- beds: plant the best thing in the bag, or take a plant back
----------------------------------------------------------------------------------------------------
local function useBed(player: Player, plot, index: number)
	local data = DataService.get(player)
	if not data or plot.owner ~= player then
		return
	end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or (root.Position - plot.bedParts[index].Position).Magnitude > GameData.GATHER_RANGE then
		return
	end
	local key = tostring(index)
	local planted = data.beds[key]
	if planted then
		if #data.bag >= GameData.BAG_MAX then
			toast(player, "Your bag is full.", "bad")
			return
		end
		data.beds[key] = nil
		table.insert(data.bag, planted)
	elseif index > data.bedCount then
		local cost = GameData.BED_COSTS[index - GameData.BEDS_START]
		if index ~= data.bedCount + 1 or not cost then
			return
		end
		if data.coins < cost then
			toast(player, "You need " .. GameData.commas(math.ceil(cost - data.coins)) .. " more coins.", "bad")
			return
		end
		data.coins -= cost
		data.bedCount = index
		Track.coins(player, -cost, "bed")
		toast(player, "Bed " .. index .. " is open.", "good")
		if plot.bedParts[index + 1] then
			renderBed(plot, index + 1)
		end
		renderBed(plot, index)
		sendState(player)
		return
	elseif #data.bag == 0 then
		toast(player, "Your bag is empty. Pick a plant or catch a fish first.")
		return
	else
		local best, bestValue = 1, -1
		for i, item in data.bag do
			local value = GameData.itemValue(item)
			if value > bestValue then
				best, bestValue = i, value
			end
		end
		data.beds[key] = table.remove(data.bag, best)
	end
	renderBed(plot, index)
	sendState(player)
end

local function setCarrying(player: Player, id: string?)
	carrying[player] = id
	if player.Character then
		player.Character:SetAttribute("Carrying", id) -- every player's device draws it overhead
	end
end

local function usePen(player: Player, plot)
	local data = DataService.get(player)
	if not data or plot.owner ~= player then
		return
	end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or (root.Position - plot.model.Pen.Gate.Position).Magnitude > 20 then
		return
	end
	local id = carrying[player]
	if not id then
		toast(player, "You are not carrying an animal. Beat one out in the jungle, then carry it here.")
		return
	end
	local slot, replaced = GameData.penSlotFor(data.pen, GameData.penSlots(data.passes, data.penBought), id)
	if not slot then
		toast(player, "Your pen is full of animals that earn more than this one.", "bad")
		return
	end
	data.pen[slot] = id
	setCarrying(player, nil)
	local name = GameData.animalById[id].name
	if replaced then
		toast(player, name .. " took the place of your " .. GameData.animalById[replaced].name .. ", which went back to the jungle.", "good")
	else
		toast(player, name .. " is up and well in your pen.", "good")
	end
	renderPen(plot)
	sendState(player)
end

local function likeCamp(player: Player, owner: Player)
	local data, theirs = DataService.get(player), DataService.get(owner)
	if not data or not theirs then
		return
	end
	if owner == player then
		toast(player, "This is your own camp. Likes come from other players.")
		return
	end
	if data.likedDay ~= today() then
		data.likedDay = today()
		data.liked = {}
	end
	local key = tostring(owner.UserId)
	if data.liked[key] then
		toast(player, "You already Liked this camp today. Come back tomorrow.")
		return
	end
	data.liked[key] = true
	theirs.likes += 1
	local mine, given = GameData.likeCoins(baseIncomeOf(data)), GameData.likeCoins(baseIncomeOf(theirs))
	data.coins += mine
	theirs.coins += given
	toast(player, "You Liked " .. owner.DisplayName .. "'s camp. +" .. GameData.commas(mine) .. " coins.", "good")
	toast(owner, player.DisplayName .. " Liked your camp. +" .. GameData.commas(given) .. " coins.", "good")
	if plotOf[owner] then
		campSign(plotOf[owner])
	end
	sendState(player)
	sendState(owner)
end

for _, plot in plots do
	for _, bed in plot.model:WaitForChild("Beds"):GetChildren() do
		local index = tonumber(bed.Name:match("%d+"))
		if index and bed:IsA("BasePart") then
			plot.bedParts[index] = bed
			local prompt = Instance.new("ProximityPrompt")
			plot.bedPrompts[index] = prompt
			prompt.Enabled = false -- until someone lives here
			prompt.MaxActivationDistance = 9
			prompt.RequiresLineOfSight = false
			prompt.Style = Enum.ProximityPromptStyle.Custom -- drawn by the HUD
			prompt.Parent = bed
			prompt.Triggered:Connect(function(player)
				useBed(player, plot, index)
			end)
		end
	end
	setSign(plot, "Empty camp")
	local board = plot.model:FindFirstChild("SignBoard")
	if board then
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "Like"
		prompt.ActionText = "Like this camp"
		prompt.ObjectText = "Once a day"
		prompt.HoldDuration = 0.2
		prompt.MaxActivationDistance = 13
		prompt.RequiresLineOfSight = false
		prompt.Style = Enum.ProximityPromptStyle.Custom
		prompt.Parent = board
		prompt.Triggered:Connect(function(player)
			if plot.owner then
				likeCamp(player, plot.owner)
			end
		end)
	end
	local pen = plot.model:FindFirstChild("Pen")
	local gate = pen and pen:FindFirstChild("Gate")
	if gate then
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Put in pen"
		prompt.ObjectText = "Animal pen"
		prompt.HoldDuration = 0.2
		prompt.MaxActivationDistance = 14
		prompt.RequiresLineOfSight = false
		prompt.Style = Enum.ProximityPromptStyle.Custom
		prompt.Parent = gate
		prompt.Triggered:Connect(function(player)
			usePen(player, plot)
		end)
	end
end

----------------------------------------------------------------------------------------------------
-- buttons
----------------------------------------------------------------------------------------------------
local lastAction = {} -- [Player] = os.clock()
local actions = {}

function actions.SeenIndex(_player, data)
	data.indexSeen = true
end

function actions.IntroDone(player, data, skipped)
	if not data.introSeen then
		data.introSeen = true
		Track.step(player, 2, "opening")
		if skipped == true then
			Track.event(player, "OpeningSkipped")
		end
	end
end

function actions.GoHome(player, data)
	local step = GameData.GUIDE[data.guide]
	local free = step ~= nil and step.id == "home"
	local wait = (homeAt[player] or 0) - os.clock()
	if wait > 0 and not free then
		return
	end
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 or not plotOf[player] then
		return
	end
	homeAt[player] = if free then 0 else os.clock() + (if data.passes.travel then GameData.HOME_COOLDOWN_PASS else GameData.HOME_COOLDOWN)
	moveToCamp(player)
end

local function atCamp(player: Player): any
	local plot = plotOf[player]
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return if plot and root and ((root.Position - plotCenter(plot)) * Vector3.new(1, 0, 1)).Magnitude < 50 then plot else nil
end

-- everything in the bag that beats what is planted goes on the beds, in one go
function actions.PlantBest(player, data)
	local plot = atCamp(player)
	if not plot then
		return
	end
	local before = baseIncomeOf(data)
	local put, off, rest = GameData.bestPlan(data.bag, data.beds, data.bedCount)
	if not next(put) then
		return
	end
	local bag, changed = {}, {}
	for _, i in rest do
		table.insert(bag, data.bag[i])
	end
	for _, key in off do
		table.insert(bag, data.beds[key])
		data.beds[key] = nil
		changed[key] = true
	end
	for i, key in put do
		data.beds[key] = data.bag[i]
		changed[key] = true
	end
	data.bag = bag
	for key in changed do
		renderBed(plot, tonumber(key) :: number)
	end
	NotifyRemote:FireClient(player, { kind = "planted", count = GameData.countOf(put), gain = math.round((baseIncomeOf(data) - before) * boostOf(player, data)) })
end

-- sells what no bed needs. Anything better than a planted one is kept back, so a good find is never sold by mistake.
function actions.SellRest(player, data)
	if not atCamp(player) then
		return
	end
	local _, _, rest = GameData.bestPlan(data.bag, data.beds, data.bedCount)
	if #rest == 0 then
		return
	end
	local selling, sum = {}, 0
	for _, i in rest do
		selling[i] = true
		sum += GameData.sellPrice(data.bag[i], data.rebirth, data.found)
	end
	local bag = {}
	for i, item in data.bag do
		if not selling[i] then
			table.insert(bag, item)
		end
	end
	data.bag = bag
	data.coins += sum
	Track.coins(player, sum, "sell")
	NotifyRemote:FireClient(player, { kind = "sold", count = #rest, coins = sum })
end

function actions.BuySpeed(player, data)
	if data.speed >= GameData.SPEED_MAX then
		return
	end
	local cost = GameData.speedCost(data.speed)
	if data.coins < cost then
		toast(player, "You need " .. GameData.commas(math.ceil(cost - data.coins)) .. " more coins.", "bad")
		return
	end
	data.coins -= cost
	data.speed += 1
	Track.coins(player, -cost, "speed")
end

-- step across the meadow to another camp. Only from the meadow, so it is never a free trip out of the jungle.
function actions.Visit(player, _data, userId)
	local owner = type(userId) == "number" and Players:GetPlayerByUserId(userId)
	local plot = owner and plotOf[owner]
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not plot or not humanoid or not root or humanoid.Health <= 0 then
		return
	end
	if ((root.Position - HUB) * Vector3.new(1, 0, 1)).Magnitude > GameData.SAFE_RADIUS then
		toast(player, "You are out in the jungle. Walk back to the camp meadow to visit.", "bad")
		return
	end
	-- in front of the sign, looking at the camp
	local at = plot.model:GetPivot() * CFrame.new(-1, 0, -46)
	character:PivotTo(CFrame.lookAt(at.Position, plot.model:GetPivot().Position * Vector3.new(1, 0, 1) + Vector3.new(0, at.Position.Y, 0)))
	lastSpot[player] = nil
end

-- a Coin Rush: camp income x2 for 15 minutes of play. Starting another adds its time.
function actions.UseRush(player, data)
	if data.rushes <= 0 then
		return
	end
	data.rushes -= 1
	data.rushLeft += GameData.RUSH_SECONDS
	toast(player, "Coin Rush: your camp earns x" .. GameData.RUSH_MULT .. " for " .. math.ceil(data.rushLeft / 60) .. " minutes.", "good")
end

function actions.ToggleAuto(_player, data)
	data.autoOff = not data.autoOff
end

function actions.ToggleGilded(player, data)
	data.gildedOff = not data.gildedOff
	if plotOf[player] then
		dressCamp(plotOf[player])
	end
end

-- one trail at a time; pressing the one you wear takes it off
function actions.Wear(player, data, key)
	if type(key) == "string" and GameData.TRAILS[key] and data.passes[key] then
		data.trail = if data.trail == key then "" else key
		showTitle(player)
	end
end

-- the switches in Settings
local SWITCHES = { musicOff = true, sfxOff = true, lowGfx = true, auraOff = true, mouseFree = true }
function actions.Toggle(player, data, field)
	if type(field) ~= "string" or not SWITCHES[field] then
		return
	end
	data[field] = not data[field]
	if field == "auraOff" then
		showTitle(player)
	end
end

-- hands over a gift, a day's reward or a code: coins, Coin Rushes, or one plant of a known tier and variant
local function hand(player: Player, data, what, label: string)
	if what.coins then
		data.coins += what.coins
		Track.coins(player, what.coins, "reward")
	end
	if what.rushes then
		data.rushes += what.rushes
	end
	if what.tier then
		local choices = GameData.plantsByTier[what.tier]
		collect(player, data, choices[rng:NextInteger(1, #choices)], GameData.variantIndex[what.variant], false)
	else
		local parts = {}
		if what.coins then
			table.insert(parts, GameData.commas(what.coins) .. " coins")
		end
		if what.rushes then
			table.insert(parts, what.rushes .. (if what.rushes == 1 then " Coin Rush" else " Coin Rushes"))
		end
		toast(player, label .. ": " .. table.concat(parts, " and ") .. ".", "good")
	end
end

function actions.TakeGift(player, data)
	local gift, why = RewardService.take(data)
	if not gift then
		toast(player, why)
		return
	end
	hand(player, data, { coins = gift.income and GameData.giftCoins(data.giftTaken, baseIncomeOf(data)), rushes = gift.rushes, tier = gift.tier, variant = gift.variant }, "Gift " .. data.giftTaken)
	Track.event(player, "Gift", data.giftTaken)
end

function actions.TakeGroupGift(player, data)
	if GameData.GROUP_ID == 0 or data.groupGift then
		return
	end
	local ok, member = pcall(function()
		return player:IsInGroupAsync(GameData.GROUP_ID)
	end)
	if not ok or not member then
		toast(player, "Join our group first: it is on the game's page. Then come back and take it.")
		return
	end
	if data.groupGift then
		return -- pressed twice while Roblox was answering
	end
	data.groupGift = true
	hand(player, data, GameData.GROUP_GIFT, "Group gift")
	Track.event(player, "GroupGift")
end

local codeTries = {} -- [Player] = os.clock() of the last try
function actions.Code(player, data, text)
	if os.clock() - (codeTries[player] or -9) < 1 then
		return -- no guessing machine
	end
	codeTries[player] = os.clock()
	local code, why = RewardService.redeem(data, text)
	if not code then
		toast(player, why, "bad")
		return
	end
	hand(player, data, code, "Code")
	Track.event(player, "Code")
end

function actions.OfferSeen(_player, data, which)
	if which == "all" then
		data.mainOffers += 1
	else
		data.offers += 1
	end
end

function actions.Buy(player, data, key, friendId)
	StoreService.buy(player, data, key, friendId)
end

function actions.LikeCamp(player, _data, userId)
	local owner = type(userId) == "number" and Players:GetPlayerByUserId(userId)
	if owner then
		likeCamp(player, owner)
	end
end

function actions.ClaimDaily(player, data)
	local day, canClaim = GameData.dailyNext(data.dailyDay or 0, data.dailyLast or 0, today())
	if not canClaim then
		return
	end
	local reward = GameData.DAILY[day]
	if reward.tier and #data.bag >= GameData.BAG_MAX then
		toast(player, "Your bag is full. Plant or sell something first, then take the reward.", "bad")
		return
	end
	hand(player, data, { coins = if reward.tier then nil else GameData.dailyCoins(day, baseIncomeOf(data)), tier = reward.tier, variant = reward.variant }, "Day " .. day)
	Track.event(player, "Daily", day)
	data.dailyDay = day
	data.dailyLast = today()
end

function actions.BuyLuck(player, data)
	if data.luck >= GameData.LUCK_MAX then
		return
	end
	local cost = GameData.luckCost(data.luck)
	if data.coins < cost then
		toast(player, "You need " .. GameData.commas(math.ceil(cost - data.coins)) .. " more coins.", "bad")
		return
	end
	data.coins -= cost
	data.luck += 1
	Track.coins(player, -cost, "luck")
end

function actions.Rebirth(player, data)
	if data.rebirth >= GameData.REBIRTH_MAX then
		return
	end
	local cost = GameData.rebirthCost(data.rebirth)
	if data.coins < cost then
		toast(player, "You need " .. GameData.commas(math.ceil(cost - data.coins)) .. " more coins.", "bad")
		return
	end
	data.coins -= cost -- what is left over stays: after a night away there can be enough for the next one too
	Track.coins(player, -cost, "rebirth")
	data.luck = 0
	data.rebirth += 1
	local plot = plotOf[player]
	if plot then
		renderPlot(plot) -- the labels show the new, higher income
	end
	Track.event(player, "Rebirth", data.rebirth)
	NotifyRemote:FireClient(player, { kind = "rebirth", rebirth = data.rebirth })
	for _, other in Players:GetPlayers() do
		if other ~= player then
			NotifyRemote:FireClient(other, { kind = "feedText", text = player.DisplayName .. " did Rebirth " .. data.rebirth .. "." })
		end
	end
end

ActionRemote.OnServerEvent:Connect(function(player, name, a, b)
	local data = DataService.get(player)
	local handler = type(name) == "string" and actions[name]
	if not data or not handler then
		return
	end
	local now = os.clock()
	if now - (lastAction[player] or 0) < 0.15 then
		return
	end
	lastAction[player] = now
	handler(player, data, a, b)
	sendState(player)
end)

----------------------------------------------------------------------------------------------------
-- players
----------------------------------------------------------------------------------------------------
-- Phones can show an ad while the game loads: PlayerAdded fires long before the player can see anything.
local function waitUntilPlayable(player: Player)
	pcall(function()
		while player.Parent and player.Presence ~= Enum.PlayerPresence.Connected do
			player:GetPropertyChangedSignal("Presence"):Wait()
		end
	end)
end

local function grantOffline(player: Player, data)
	if data.seen <= 0 then
		return
	end
	local gone = os.time() - data.seen
	local cap = if data.passes.offline then GameData.OFFLINE_CAP_PASS else GameData.OFFLINE_CAP_SECONDS
	local counted = math.min(cap, gone)
	local rate = if data.passes.offline then GameData.OFFLINE_RATE_PASS else GameData.OFFLINE_RATE
	local earned = math.floor(counted / GameData.TICK_SECONDS * baseIncomeOf(data) * rate)
	if gone >= 60 and earned > 0 then
		data.coins += earned
		if gone >= 300 then
			NotifyRemote:FireClient(player, { kind = "offline", coins = earned, seconds = counted, gone = gone, capped = gone > counted })
		end
	end
end

-- the best sword and axe this player owns, as tools. `hold`: which one to have in hand
local function giveWeapons(player: Player, hold: string?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not character or not humanoid or humanoid.Health <= 0 or not backpack then
		return
	end
	for _, place in { character, backpack } do
		for _, tool in place:GetChildren() do
			if tool:IsA("Tool") and tool:GetAttribute("Weapon") then
				if place == character then
					hold = hold or tool:GetAttribute("Weapon")
				end
				tool:Destroy()
			end
		end
	end
	local data = DataService.get(player)
	for _, kind in GameData.WEAPON_KINDS do -- sword, axe, rod: the order they sit in the tool bar
		local tier, level = GameData.bestWeapon(data and data.weapons[kind])
		local stats = GameData.weaponStats(kind, tier, level)
		local tool = WeaponModels.tool(stats)
		tool.Activated:Connect(function()
			if kind == "rod" then
				FishingService.use(player, tool, stats)
				return
			end
			local root = AnimalService.swing(player, stats)
			if root then
				-- every device plays the swing from this number
				local character = root.Parent :: Instance
				character:SetAttribute("SwingKind", kind)
				character:SetAttribute("Swing", ((character:GetAttribute("Swing") or 0) + 1) % 1000)
				TreeService.chop(player, root, stats)
			end
		end)
		tool.Parent = backpack
		if kind == (hold or "sword") then
			humanoid:EquipTool(tool)
		end
	end
end

local lastHurtBy = {} -- [Player] = animal name
local lastSafe = {} -- [Player] = the last dry ground they stood on, clear of the lava

local function outfit(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	local backpack = player:WaitForChild("Backpack", 10)
	if not humanoid or not backpack then
		return
	end
	giveWeapons(player, "sword")
	humanoid.Died:Once(function()
		local id = carrying[player]
		local root = character:FindFirstChild("HumanoidRootPart")
		if id and root then
			AnimalService.dropCarcass(GameData.animalById[id], root.Position, 0, player)
		end
		carrying[player] = nil
		character:SetAttribute("Carrying", nil)
		-- out in the wild the bag stays behind; newcomers keep theirs
		local data = DataService.get(player)
		local left = 0
		if data and data.gathers >= GameData.NEWCOMER_PICKS and (zoneOf[player] or 1) > 1 then
			left = DropService.fell(player, data, lastSafe[player] or (root and root.Position) or HUB)
		end
		NotifyRemote:FireClient(player, { kind = "died", by = lastHurtBy[player], dropped = id and GameData.animalById[id].name, bag = left, seconds = GameData.DROP_SECONDS })
		lastHurtBy[player] = nil
		sendState(player)
	end)
end

-- One supply crate. Everything is decided and saved here; the falling crate on screen only shows it.
function actions.OpenCrate(player, data, kind, crateIndex)
	local crate = type(crateIndex) == "number" and GameData.CRATES[crateIndex]
	if not crate or type(kind) ~= "string" or not table.find(GameData.WEAPON_KINDS, kind) then
		return
	end
	if data.coins < crate.price then
		toast(player, "You need " .. GameData.commas(math.ceil(crate.price - data.coins)) .. " more coins.", "bad")
		return
	end
	data.coins -= crate.price
	data.cratesOpened += 1
	Track.coins(player, -crate.price, "crate")
	local before = GameData.weaponStats(kind, GameData.bestWeapon(data.weapons[kind]))
	local tier = Odds.pick(crate.odds, rng:NextNumber())
	local what, level = GameData.grantWeapon(data.weapons[kind], tier)
	local refund = 0
	if what == "refund" then
		refund = math.floor(crate.price * GameData.CRATE_REFUND)
		data.coins += refund
	end
	local after = GameData.weaponStats(kind, GameData.bestWeapon(data.weapons[kind]))
	if after.power ~= before.power or after.tier ~= before.tier then
		task.delay(2.2, giveWeapons, player) -- once the crate has burst open on screen, not before
	end
	NotifyRemote:FireClient(player, {
		kind = "crate", weapon = kind, crate = crateIndex, tier = tier, result = what, level = level, refund = refund,
		odds = crate.odds[tier], before = before.powerText, after = after.powerText, better = after.power > before.power,
	})
	if tier >= 4 then
		for _, other in Players:GetPlayers() do
			if other ~= player then
				NotifyRemote:FireClient(other, { kind = "crateFeed", who = player.DisplayName, weapon = kind, tier = tier })
			end
		end
	end
end

FishingService.start(HUB, {
	canCast = function(player: Player): boolean
		local data = DataService.get(player)
		if not data then
			return false
		end
		if #data.bag >= GameData.BAG_MAX then
			toast(player, "Your bag is full. Go home to plant and sell.", "bad")
			return false
		end
		return true
	end,
	caught = function(player: Player, spec, _at: Vector3)
		local data = DataService.get(player)
		if not data then
			return
		end
		table.insert(data.bag, { p = spec.id })
		data.fishCaught += 1
		local new = not data.foundFish[spec.id]
		data.foundFish[spec.id] = true
		local oneIn = GameData.oneIn(spec.id)
		noteBest(player, data, spec.id, nil, oneIn)
		NotifyRemote:FireClient(player, { kind = "find", plant = spec.id, oneIn = oneIn, newSpecies = new, newVariant = false })
		if oneIn >= 100 then
			for _, other in Players:GetPlayers() do
				if other ~= player then
					NotifyRemote:FireClient(other, { kind = "feed", who = player.DisplayName, plant = spec.id, oneIn = oneIn })
				end
			end
		end
		sendState(player)
	end,
	say = toast,
	bite = function(player: Player, at: Vector3, window: number)
		NotifyRemote:FireClient(player, { kind = "bite", at = at, window = window })
	end,
})

TreeService.start(function(player: Player, tree: number, t, weapon, felled: boolean)
	NotifyRemote:FireClient(player, { kind = "hit", at = t.pos + Vector3.new(0, 5, 0), dmg = weapon.chop, wood = true })
	if not felled then
		return
	end
	local data = DataService.get(player)
	if not data then
		return
	end
	local coins = math.round(t.spec.coins * weapon.yield * GameData.incomeMult(data.rebirth, data.found))
	data.coins += coins
	data.treesFelled += 1
	Track.coins(player, coins, "tree")
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	NotifyRemote:FireAllClients({ kind = "felled", tree = tree, at = t.pos, from = root and root.Position or t.pos, by = player.UserId, coins = coins })
	sendState(player)
end)

AnimalService.start(HUB, world, {
	boss = function(what: string, by: Player?, others: number?)
		if os.clock() > quietUntil then
			NotifyRemote:FireAllClients({ kind = "boss", what = what, who = by and by.DisplayName, others = others })
		end
	end,
	-- animals that attack on sight leave newcomers alone
	huntable = function(player: Player): boolean
		local data = DataService.get(player)
		return data ~= nil and data.gathers >= GameData.NEWCOMER_PICKS
	end,
	hurt = function(player: Player, spec)
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			lastHurtBy[player] = spec.name
			humanoid:TakeDamage(spec.dmg)
			NotifyRemote:FireClient(player, { kind = "hurt", by = spec.name, dmg = spec.dmg })
		end
	end,
	hit = function(player: Player, at: Vector3, dmg: number)
		NotifyRemote:FireClient(player, { kind = "hit", at = at, dmg = dmg })
	end,
	-- `share`: how much of the pay they earned. `most`: they did the most damage, the animal is theirs to carry
	killed = function(player: Player, spec, share: number, most: boolean, hunters: number)
		local data = DataService.get(player)
		if not data then
			return
		end
		local coins = math.ceil(GameData.KILL_COINS[spec.tier] * share)
		data.coins += coins
		data.kills += 1
		Track.coins(player, coins, "animal")
		local first = not data.foundAnimals[spec.id]
		if most or share >= 1 then
			data.foundAnimals[spec.id] = true
		end
		toast(player, (if most and hunters == 1 then "You beat " elseif most then "You led the fight and beat " else "You helped beat ") .. GameData.withArticle(spec.name) .. "  +" .. GameData.commas(coins) .. " coins."
			.. (if most and (first or hunters > 1) then " Carry it to your pen to keep it." else ""), "good")
		sendState(player)
	end,
	carry = function(player: Player, spec, owner: Player?, owned: boolean): boolean
		if not DataService.get(player) then
			return false
		end
		if carrying[player] then
			toast(player, "You are already carrying an animal. Take it to your pen first.", "bad")
			return false
		end
		if owned and owner and owner ~= player and owner.Parent then
			toast(player, owner.DisplayName .. " beat this one. It is theirs for a little longer.", "bad")
			return false
		end
		setCarrying(player, spec.id)
		toast(player, "Take the " .. spec.name .. " to the pen behind your camp.")
		sendState(player)
		return true
	end,
})

StoreService.start({
	-- a pass was bought, or turned out to be owned
	changed = function(player: Player, data)
		showTitle(player)
		if plotOf[player] then
			renderPlot(plotOf[player])
		end
		sendState(player)
	end,
	serverLuck = function(player: Player, seconds: number)
		serverLuckEnds = math.max(serverLuckEnds, os.time()) + seconds
		ReplicatedStorage:SetAttribute("ServerLuckEnds", serverLuckEnds)
		NotifyRemote:FireAllClients({ kind = "serverLuck", who = player.DisplayName, minutes = math.ceil((serverLuckEnds - os.time()) / 60) })
		for other in DataService.all() do
			sendState(other)
		end
	end,
	partyRush = function(player: Player, seconds: number)
		partyEnds = math.max(partyEnds, os.time()) + seconds
		ReplicatedStorage:SetAttribute("PartyEnds", partyEnds)
		NotifyRemote:FireAllClients({ kind = "partyRush", who = player.DisplayName, minutes = math.ceil((partyEnds - os.time()) / 60) })
		for other in DataService.all() do
			sendState(other)
		end
	end,
	say = toast,
	weapons = function(player: Player)
		giveWeapons(player)
	end,
})
DropService.start({ changed = sendState, say = toast })
FriendService.start(sendState)

local function onPlayerAdded(player: Player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Parent = stats
	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Rebirths"
	rebirths.Parent = stats
	stats.Parent = player

	player.CharacterAdded:Connect(function(character)
		task.defer(moveToCamp, player)
		task.spawn(outfit, player, character)
		task.spawn(function()
			character:WaitForChild("Head", 10)
			showTitle(player)
		end)
	end)

	if player.Character then
		task.spawn(outfit, player, player.Character) -- it was there before we were listening
	end

	local data = DataService.load(player)
	if not data then
		if player.Parent then
			player:Kick("We could not load your save, so nothing was changed. Please join again in a minute.")
		end
		return
	end
	if not player.Parent then
		DataService.release(player)
		return
	end
	-- the loading screen waits for this: a first-time player gets the opening
	player:SetAttribute("Newcomer", data.gathers == 0 and not data.introSeen)
	if data.gathers == 0 then
		Track.step(player, 1, "joined")
	end
	showTitle(player)
	giveWeapons(player) -- the character may have arrived before the save did
	if not takePlot(player) then
		DataService.release(player)
		player:Kick("This server is full. Please join again.")
		return
	end
	moveToCamp(player)
	waitUntilPlayable(player)
	if not player.Parent then
		return
	end
	grantOffline(player, data)
	task.spawn(StoreService.load, player, data)
	FriendService.joined(player)
	DropService.show(player, data)
	zoneOf[player] = 1
	data.visited.meadow = true
	if data.gathers == 0 then
		-- ten seconds to the first gather: a plant on the path right in front of the camp
		local plot = plotOf[player]
		local spawnPart = plot and plot.model:FindFirstChild("FirstPlant", true)
		if spawnPart then
			spawnPlant(1, spawnPart.Position, 1, player.UserId)
		end
	end
	sendState(player)
end

Players.PlayerRemoving:Connect(function(player)
	for _, model in plantsFolder:GetChildren() do
		if model:GetAttribute("OwnerId") == player.UserId then
			model:Destroy()
		end
	end
	lastAction[player] = nil
	deepFinds[player] = nil
	carrying[player] = nil
	homeAt[player] = nil
	lastHurtBy[player] = nil
	lastSafe[player] = nil
	zoneOf[player] = nil
	codeTries[player] = nil
	lastSpot[player] = nil
	tooFast[player] = nil
	FriendService.left(player)
	DropService.forget(player)
	local leavingData = DataService.get(player)
	if leavingData then
		Track.flush(player, leavingData.coins)
	end
	AnimalService.forget(player)
	BadgeKeeper.forget(player)
	StoreService.forget(player)
	FishingService.forget(player)
	freePlot(player)
	DataService.release(player)
end)

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

-- the island starts full, the rings nearest the camps first
task.spawn(function()
	for zoneIndex, zone in GameData.ZONES do
		for i = 1, zone.plants do
			regrow(zoneIndex, 1)
			if i % 25 == 0 then
				task.wait()
			end
		end
	end
end)

-- where the T-Rex is, for the maps
task.spawn(function()
	while true do
		local at = AnimalService.bossAt()
		ReplicatedStorage:SetAttribute("BossAt", at and Vector3.new(math.round(at.X), 0, math.round(at.Z)))
		task.wait(2)
	end
end)

-- which ring everyone is in, and the last safe ground they stood on
task.spawn(function()
	local crater = world:FindFirstChild("Landmarks") and world.Landmarks:FindFirstChild("VolcanoCrater")
	local craterAt = crater and crater:GetAttribute("At")
	while true do
		task.wait(0.4)
		for player, data in DataService.all() do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if root and humanoid and humanoid.Health > 0 and plotOf[player] then
				local floor = humanoid.FloorMaterial
				if floor ~= Enum.Material.Air and floor ~= Enum.Material.Water and root.Position.Y > 2 and (not craterAt or ((root.Position - craterAt) * Vector3.new(1, 0, 1)).Magnitude > 84) then
					lastSafe[player] = root.Position - Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0)
				end
				-- the fastest run is 37 studs a second; three times that leaves room for lag and long falls
				local spot, now = lastSpot[player], os.clock()
				if spot then
					local moved = ((root.Position - spot[1]) * Vector3.new(1, 0, 1)).Magnitude
					if moved > 60 and moved / math.max(now - spot[2], 0.1) > 110 then
						tooFast[player] = now + 5
					end
				end
				lastSpot[player] = { root.Position, now }
				local zone = ringOf(root.Position)
				if zone ~= zoneOf[player] then
					zoneOf[player] = zone
					local id = GameData.ZONES[zone].id
					local first = not data.visited[id]
					data.visited[id] = true
					NotifyRemote:FireClient(player, { kind = "zone", zone = zone, first = first })
					sendState(player)
				end
			end
		end
	end
end)

----------------------------------------------------------------------------------------------------
-- jungle events
----------------------------------------------------------------------------------------------------
local forced = nil -- an event the owner (or a Studio test) has started: { event, ends }

local function endEvent()
	currentEvent = nil
	for _, model in plantsFolder:GetChildren() do
		if model:GetAttribute("Event") and not model:GetAttribute("Taken") then
			model:Destroy()
		end
	end
end

local function startEvent(event)
	currentEvent = event
	local count = GameData.EVENT_PLANTS[1] + GameData.EVENT_PLANTS[2] * #Players:GetPlayers()
	for i = 1, count do
		local spot = findSpot(HUB, 45, 200)
		if spot then
			local tier = Odds.pick(Odds.tier(GameData.TIERS, 1, event), rng:NextNumber())
			if i <= (event.sure or 0) then
				tier = math.max(tier, event.minTier)
			end
			spawnPlant(tier, spot, 1, nil, event)
		end
		if i % 10 == 0 then
			task.wait()
		end
	end
end

local function eventTick()
	local now = os.time()
	local event, ends, nextUp, nextAt = GameData.eventAt(now)
	if forced then
		if now < forced.ends then
			event, ends = forced.event, forced.ends
		else
			forced = nil
			event = nil
		end
	end
	if event == currentEvent then
		return
	end
	if currentEvent then
		endEvent()
	end
	if event then
		startEvent(event)
	end
	-- every device draws the sky and the clock from these
	ReplicatedStorage:SetAttribute("NextEvent", nextUp.id)
	ReplicatedStorage:SetAttribute("NextEventAt", nextAt)
	ReplicatedStorage:SetAttribute("EventEnds", if event then ends else nil)
	ReplicatedStorage:SetAttribute("Event", if event then event.id else nil)
	for player in DataService.all() do
		sendState(player)
	end
end
do
	local _, _, nextUp, nextAt = GameData.eventAt(os.time())
	ReplicatedStorage:SetAttribute("NextEvent", nextUp.id)
	ReplicatedStorage:SetAttribute("NextEventAt", nextAt)
end
task.spawn(function()
	task.wait(3) -- let the island fill first
	while true do
		eventTick()
		task.wait(1)
	end
end)

----------------------------------------------------------------------------------------------------
-- the owner's own buttons (see OwnerService): the same events and boosts everyone knows, started by hand
----------------------------------------------------------------------------------------------------
OwnerService.start({
	event = function(id: string, seconds: number)
		local event = GameData.eventById[id]
		if event then
			forced = { event = event, ends = os.time() + seconds }
			eventTick()
		end
	end,
	luck = function(who: string)
		serverLuckEnds = math.max(serverLuckEnds, os.time()) + GameData.storeByKey.luck.seconds
		ReplicatedStorage:SetAttribute("ServerLuckEnds", serverLuckEnds)
		NotifyRemote:FireAllClients({ kind = "serverLuck", who = who, minutes = math.ceil((serverLuckEnds - os.time()) / 60) })
	end,
	party = function(who: string)
		partyEnds = math.max(partyEnds, os.time()) + GameData.storeByKey.party.seconds
		ReplicatedStorage:SetAttribute("PartyEnds", partyEnds)
		NotifyRemote:FireAllClients({ kind = "partyRush", who = who, minutes = math.ceil((partyEnds - os.time()) / 60) })
	end,
	gift = function(who: string)
		for player, data in DataService.all() do
			data.rushes += 1
			toast(player, who .. " gave everyone a Coin Rush. Start it from the Store.", "good")
			sendState(player)
		end
	end,
	refresh = function()
		for player in DataService.all() do
			sendState(player)
		end
	end,
	say = toast,
})
function actions.Owner(player, _data, what, everywhere)
	OwnerService.press(player, what, everywhere == true)
end

----------------------------------------------------------------------------------------------------
-- Auto Gather: picks what its owner walks past, one plant at a time, by the same rules as picking by hand
----------------------------------------------------------------------------------------------------
task.spawn(function()
	while true do
		task.wait(0.4)
		for player, data in DataService.all() do
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if data.passes.auto and not data.autoOff and root and humanoid and humanoid.Health > 0 and #data.bag < GameData.BAG_MAX then
				local best, bestAt = nil, GameData.AUTO_RANGE
				for _, model in plantsFolder:GetChildren() do
					local ownerId = model:GetAttribute("OwnerId")
					if not ownerId or ownerId == player.UserId then
						local d = (model:GetPivot().Position - root.Position).Magnitude
						if d < bestAt then
							best, bestAt = model, d
						end
					end
				end
				if best then
					gather(player, best)
				end
			end
		end
	end
end)

----------------------------------------------------------------------------------------------------
-- lava burns
----------------------------------------------------------------------------------------------------
task.spawn(function()
	local crater = world:FindFirstChild("Landmarks") and world.Landmarks:FindFirstChild("VolcanoCrater")
	local lava = crater and crater:FindFirstChild("Lava")
	while lava do
		task.wait(0.5)
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if root and humanoid and humanoid.Health > 0 then
				local d = root.Position - lava.Position
				local burn = 0
				if (d * Vector3.new(1, 0, 1)).Magnitude < lava.Size.Y / 2 and d.Y < lava.Size.X / 2 + 4.5 then
					burn = GameData.LAVA_DAMAGE
				elseif humanoid.FloorMaterial ~= Enum.Material.Air and Lava.near(root.Position.X, root.Position.Z, 0) then
					burn = GameData.STREAM_DAMAGE -- one of the streams down the slope: jump over it
				end
				if burn > 0 then
					lastHurtBy[player] = "lava"
					humanoid:TakeDamage(burn)
					NotifyRemote:FireClient(player, { kind = "hurt", by = "lava", dmg = burn })
				end
			end
		end
	end
end)

BoardService.start(world, function(): { [Player]: any }
	local rows = {}
	for player, data in DataService.all() do
		rows[player] = { income = baseIncomeOf(data), likes = data.likes, best = data.bestOneIn }
	end
	return rows
end, DataService.isMemoryOnly)

-- income
task.spawn(function()
	while true do
		task.wait(GameData.TICK_SECONDS)
		for player, data in DataService.all() do
			if plotOf[player] then
				local income = incomeOf(player, data)
				data.coins += income
				Track.coins(player, income, "camp")
				data.playSeconds += GameData.TICK_SECONDS
				data.rushLeft = math.max(0, data.rushLeft - GameData.TICK_SECONDS)
				RewardService.tick(data, GameData.TICK_SECONDS)
				DropService.tick(player, data, GameData.TICK_SECONDS)
				StoreService.daily(player, data)
				if data.playSeconds % 60 < GameData.TICK_SECONDS then
					Track.flush(player, data.coins)
				end
				sendState(player)
			end
		end
	end
end)

----------------------------------------------------------------------------------------------------
-- Studio only: lets a playtest set up a situation (coins, bag) without grinding to it. Never exists in a live server.
----------------------------------------------------------------------------------------------------
if RunService:IsStudio() then
	local debug = Instance.new("BindableFunction")
	debug.Name = "Debug"
	debug.OnInvoke = function(player: Player, change)
		local data = DataService.get(player)
		if not data then
			return "no data"
		end
		if change.peek then -- a copy of one field of the save
			return data[change.peek]
		end
		if change.coins then
			data.coins = change.coins
		end
		for _, item in change.bag or {} do
			table.insert(data.bag, { p = item.p, v = item.v and GameData.variantIndex[item.v] })
		end
		for _, id in change.found or {} do
			data.found[id] = true
		end
		if change.find then
			local v = change.find.v and GameData.variantIndex[change.find.v]
			NotifyRemote:FireClient(player, { kind = "find", plant = change.find.p, variant = v, oneIn = GameData.oneIn(change.find.p, v), newSpecies = true, newVariant = false })
		end
		if change.feed then
			NotifyRemote:FireClient(player, { kind = "feed", who = "Tester", plant = change.feed.p, variant = change.feed.v and GameData.variantIndex[change.feed.v], oneIn = 4250 })
		end
		if change.animal then -- put one animal near the player
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			AnimalService.debugSpawn(change.animal.id, root.Position + (change.animal.offset or Vector3.new(0, 0, -20)))
		end
		if change.pen then
			data.pen = change.pen
			if plotOf[player] then
				renderPen(plotOf[player])
			end
		end
		if change.weapons then
			data.weapons = change.weapons
			giveWeapons(player)
		end
		if change.fishing then
			return tostring(FishingService.debug(player, change.fishing))
		end
		if change.render and plotOf[player] then -- draw the camp again after `set`
			renderPlot(plotOf[player])
		end
		if change.event then -- { event = "monsoon", seconds = 60 } or { event = "off" }
			forced = { event = GameData.eventById[change.event], ends = os.time() + (change.seconds or 60) }
			eventTick()
		end
		if change.act then -- press a button for them: { "LikeCamp", userId }
			actions[change.act[1]](player, data, change.act[2], change.act[3])
		end
		for key, value in change.set or {} do -- any field of the save
			data[key] = value
		end
		if change.receipt then
			return StoreService.debugReceipt(player, change.receipt.key, change.receipt.purchase)
		end
		if change.badges then -- what this save has earned
			return BadgeKeeper.earned(data)
		end
		if change.boards then
			BoardService.refresh()
		end
		if change.nearTree then
			local _, pos = TreeService.near(player.Character.HumanoidRootPart.Position)
			return tostring(pos)
		end
		if change.animalCount then
			local n, byZone = AnimalService.count()
			return n .. " in all, by ring " .. game:GetService("HttpService"):JSONEncode(byZone)
		end
		if change.friend then
			FriendService.debugLink(player, change.friend)
		end
		if change.fall then -- knocked out right here
			return tostring(DropService.fell(player, data, player.Character.HumanoidRootPart.Position - Vector3.new(0, 3, 0)))
		end
		if change.daily then
			-- e.g. { day = 2, ago = 1 }: day 2 was taken one day ago
			data.dailyDay = change.daily.day
			data.dailyLast = today() - change.daily.ago
		end
		if change.seen then
			data.seen = change.seen
			grantOffline(player, data)
		end
		sendState(player)
		return "coins " .. data.coins .. ", bag " .. #data.bag .. ", luck " .. data.luck .. ", beds " .. data.bedCount .. ", rebirth " .. data.rebirth .. ", saving " .. tostring(not DataService.isMemoryOnly())
	end
	debug.Parent = script
end
