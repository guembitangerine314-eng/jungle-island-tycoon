-- Every number the game is tuned with lives here. Server and client both read it; only the server acts on it.
local GameData = {}

-- Color3 exists in Roblox; the plain-Luau unit tests run without it
local rgb = if Color3 then Color3.fromRGB else function(r, g, b)
	return { r, g, b }
end

GameData.TICK_SECONDS = 5 -- a plant's value is coins per tick
GameData.GATHER_RANGE = 16
GameData.BAG_MAX = 40
GameData.REGROW_SECONDS = { 15, 45 }

GameData.BEDS_START = 8
GameData.BEDS_MAX = 12
GameData.BED_COSTS = { 1500, 5000, 15000, 40000 }

GameData.LUCK_MAX = 100 -- each level is +1% luck
GameData.LUCK_COST_BASE = 400
GameData.LUCK_COST_GROWTH = 1.12

-- everyone breaks into a run after a moment of walking. Each Speed level makes the run faster, and Rebirth never takes it away.
GameData.WALK_SPEED = 16
GameData.RUN_SPEED = 22
GameData.SPEED_STEP = 0.5
GameData.SPEED_MAX = 30
GameData.SPEED_COST_BASE = 300
GameData.SPEED_COST_GROWTH = 1.3
function GameData.runSpeed(level: number): number
	return GameData.RUN_SPEED + GameData.SPEED_STEP * level
end

-- Rebirth: give up coins and luck levels, keep the camp, earn more for good.
-- Paced by test/economy_sim.luau. A steady player on their own reaches the first Rebirth in about 8 minutes, the 5th in 45, the 10th in 6 hours.
GameData.REBIRTH_MAX = 18
GameData.REBIRTH_BASE = 40000
GameData.REBIRTH_GROWTH = 3.6
GameData.REBIRTH_INCOME = 0.5 -- +50% income per rebirth
GameData.REBIRTH_LUCK = 0.08 -- +8% luck per rebirth

GameData.OFFLINE_CAP_SECONDS = 12 * 3600
GameData.OFFLINE_RATE = 1 / 3

-- odds: chance that a plant growing back is of this tier, at Luck x1
GameData.TIERS = {
	{ name = "Common", odds = 0.71989, color = rgb(112, 200, 255) },
	{ name = "Rare", odds = 0.2, color = rgb(255, 120, 190) }, -- 1 in 5
	{ name = "Epic", odds = 0.0625, color = rgb(176, 110, 255) }, -- 1 in 16
	{ name = "Legendary", odds = 0.0125, color = rgb(255, 76, 76) }, -- 1 in 80
	{ name = "Mythic", odds = 0.004, color = rgb(255, 160, 50) }, -- 1 in 250
	{ name = "Astral", odds = 0.001, color = rgb(255, 220, 90) }, -- 1 in 1,000
	{ name = "God", odds = 0.0001, color = rgb(255, 255, 255) }, -- 1 in 10,000
	{ name = "Singularity", odds = 0.00001, color = rgb(255, 80, 220) }, -- 1 in 100,000
}

-- The island is rings around the camps. The further out, the luckier and the more dangerous.
-- luck: multiplies every player's Luck for plants there. plants, animals: how many live there at once (they grow back in the same ring).
-- animalOdds: the tier of each animal living there, the same for everyone.
GameData.ZONES = {
	{ id = "meadow", name = "Camp Meadow", from = 0, luck = 1, plants = 16, animals = 0, color = rgb(150, 200, 96) },
	{ id = "jungle", name = "Jungle", from = 215, luck = 1, plants = 170, animals = 44, color = rgb(64, 160, 70),
		animalOdds = { 0.68, 0.32, 0, 0, 0, 0, 0, 0 } },
	{ id = "deep", name = "Deep Jungle", from = 700, luck = 2, plants = 260, animals = 46, color = rgb(246, 190, 56),
		animalOdds = { 0.2, 0.42, 0.29, 0.09, 0, 0, 0, 0 } },
	{ id = "lost", name = "Lost Lands", from = 1400, luck = 4, plants = 330, animals = 44, color = rgb(196, 62, 44),
		animalOdds = { 0, 0.1, 0.36, 0.3, 0.18, 0.05, 0.0085, 0.0015 } },
}
function GameData.zoneAt(distance: number): number
	local at = 1
	for i, zone in GameData.ZONES do
		if distance >= zone.from then
			at = i
		end
	end
	return at
end
-- which rings a tier of animal lives in, in words
function GameData.homesOf(tier: number): string
	local names = {}
	for _, zone in GameData.ZONES do
		if zone.animalOdds and zone.animalOdds[tier] > 0 then
			table.insert(names, zone.name)
		end
	end
	return table.concat(names, ", ")
end

-- 24 plants, 3 per tier. No two earn the same. New ones are added here on Saturdays.
GameData.PLANTS = {
	{ id = "coconut", name = "Coconut", tier = 1, value = 4 },
	{ id = "wild_banana", name = "Wild Banana", tier = 1, value = 5 },
	{ id = "fiddlehead", name = "Fiddlehead Fern", tier = 1, value = 6 },
	{ id = "torch_ginger", name = "Torch Ginger", tier = 2, value = 12 },
	{ id = "cacao", name = "Cacao", tier = 2, value = 14 },
	{ id = "rambutan", name = "Rambutan", tier = 2, value = 16 },
	{ id = "durian", name = "Durian", tier = 3, value = 34 },
	{ id = "pitcher_plant", name = "Pitcher Plant", tier = 3, value = 40 },
	{ id = "dragon_fruit", name = "Dragon Fruit", tier = 3, value = 46 },
	{ id = "sacred_lotus", name = "Sacred Lotus", tier = 4, value = 94 },
	{ id = "ghost_orchid", name = "Ghost Orchid", tier = 4, value = 110 },
	{ id = "lions_mane", name = "Lion's Mane", tier = 4, value = 126 },
	{ id = "jade_vine", name = "Jade Vine", tier = 5, value = 340 },
	{ id = "nightlight_mushroom", name = "Night-light Mushroom", tier = 5, value = 400 },
	{ id = "dragons_blood_tree", name = "Dragon's Blood Tree", tier = 5, value = 460 },
	{ id = "corpse_flower", name = "Corpse Flower", tier = 6, value = 1360 },
	{ id = "coco_de_mer", name = "Coco de Mer", tier = 6, value = 1600 },
	{ id = "middlemist_red", name = "Middlemist Red", tier = 6, value = 1840 },
	{ id = "rafflesia", name = "Rafflesia", tier = 7, value = 7700 },
	{ id = "volcano_lotus", name = "Volcano Lotus", tier = 7, value = 9000 },
	{ id = "golden_bamboo", name = "Golden Bamboo", tier = 7, value = 10300 },
	{ id = "chrono_vine", name = "Chrono Vine", tier = 8, value = 46000 },
	{ id = "gravity_lily", name = "Gravity Lily", tier = 8, value = 54000 },
	{ id = "big_bang_seed", name = "Big Bang Seed", tier = 8, value = 62000 },
}

GameData.GROWN_NEWS = 6 -- the whole server is told when a plant of this tier or rarer has grown

-- A second roll on every gather. oneIn is at luck x1. `event` variants only roll while that event runs (week 4).
GameData.VARIANTS = {
	{ id = "dewy", name = "Dewy", mult = 2, oneIn = 25, color = rgb(210, 245, 255) },
	{ id = "gilded", name = "Gilded", mult = 5, oneIn = 150, color = rgb(255, 205, 60) },
	{ id = "opal", name = "Opal", mult = 20, oneIn = 2000, color = rgb(190, 255, 240) },
	{ id = "abyssal", name = "Abyssal", mult = 60, oneIn = 15000, color = rgb(110, 60, 220) },
	{ id = "rainfed", name = "Rainfed", mult = 3, oneIn = 10, color = rgb(110, 230, 255), event = "monsoon" },
	{ id = "emberlit", name = "Emberlit", mult = 6, oneIn = 14, color = rgb(255, 110, 60), event = "ember_night" },
	{ id = "stardust", name = "Stardust", mult = 10, oneIn = 18, color = rgb(160, 180, 255), event = "comet_night" },
}
GameData.FIRST_GATHER_VARIANT = "gilded" -- a new player's first gather is at least this

GameData.plantById = {}
GameData.plantsByTier = {}
for _, plant in GameData.PLANTS do
	GameData.plantById[plant.id] = plant
	GameData.plantsByTier[plant.tier] = GameData.plantsByTier[plant.tier] or {}
	table.insert(GameData.plantsByTier[plant.tier], plant)
end
GameData.variantIndex = {}
for i, variant in GameData.VARIANTS do
	GameData.variantIndex[variant.id] = i
end

function GameData.variantMult(variantIndex: number?): number
	local variant = variantIndex and GameData.VARIANTS[variantIndex]
	return if variant then variant.mult else 1
end

-- what one planted item earns per tick, before rebirth and passes
function GameData.itemValue(item): number
	local plant = GameData.itemById[item.p] -- a plant or a fish
	return if plant then plant.value * GameData.variantMult(item.v) else 0
end

local function roundTo2(n: number): number
	local scale = 10 ^ math.max(0, math.floor(math.log10(n)) - 1)
	return math.round(n / scale) * scale
end

function GameData.rebirthMult(rebirths: number): number
	return 1 + GameData.REBIRTH_INCOME * rebirths
end
function GameData.rebirthCost(rebirths: number): number
	return roundTo2(GameData.REBIRTH_BASE * GameData.REBIRTH_GROWTH ^ rebirths)
end

function GameData.luckCost(level: number): number
	return roundTo2(GameData.LUCK_COST_BASE * GameData.LUCK_COST_GROWTH ^ level)
end
function GameData.speedCost(level: number): number
	return roundTo2(GameData.SPEED_COST_BASE * GameData.SPEED_COST_GROWTH ^ level)
end

-- Anything in the bag that no bed needs can be sold for what it would have earned in this many ticks (three minutes).
GameData.SELL_TICKS = 36
function GameData.sellPrice(item, rebirth: number, found): number
	return math.round(GameData.itemValue(item) * GameData.SELL_TICKS * GameData.incomeMult(rebirth, found))
end

-- The best use of what a player owns: which bag items go on which beds, and which of the planted ones come off.
-- Returns { [bag index] = bed key }, { bed keys to empty first }, the bag indexes left over, and the gain in value.
function GameData.bestPlan(bag, beds, bedCount: number)
	local all = {}
	for i = 1, bedCount do
		local item = beds[tostring(i)]
		if item then
			table.insert(all, { value = GameData.itemValue(item), bed = i })
		end
	end
	for i, item in bag do
		table.insert(all, { value = GameData.itemValue(item), bag = i })
	end
	table.sort(all, function(a, b)
		if a.value ~= b.value then
			return a.value > b.value
		end
		return (a.bed or 1000 + (a.bag or 0)) < (b.bed or 1000 + (b.bag or 0)) -- on a tie, what is planted stays
	end)
	local keep, fromBag, gain = {}, {}, 0
	for rank, one in all do
		if rank <= bedCount then
			if one.bed then
				keep[one.bed] = true
			else
				table.insert(fromBag, one.bag)
				gain += one.value
			end
		elseif one.bed then
			gain -= one.value
		end
	end
	local free, off = {}, {}
	for i = 1, bedCount do
		if not keep[i] then
			table.insert(free, tostring(i))
			if beds[tostring(i)] then
				table.insert(off, tostring(i))
			end
		end
	end
	local put, used = {}, {}
	for n, index in fromBag do
		put[index] = free[n]
		used[index] = true
	end
	local rest = {}
	for i in bag do
		if not used[i] then
			table.insert(rest, i)
		end
	end
	return put, off, rest, gain
end

-- Index: finding every plant of a tier adds to camp income for good; the number of species found gives a title
GameData.TIER_SET_INCOME = 0.05 -- +5% per completed tier
GameData.TITLES = {
	{ at = 0, name = "Newcomer" },
	{ at = 3, name = "Forager" },
	{ at = 6, name = "Trailblazer" },
	{ at = 10, name = "Botanist" },
	{ at = 14, name = "Naturalist" },
	{ at = 18, name = "Jungle Sage" },
	{ at = 22, name = "Keeper of the Island" },
	{ at = 24, name = "Legend of the Island" },
}

function GameData.foundCount(found): number
	local n = 0
	for _, plant in GameData.PLANTS do
		if found[plant.id] then
			n += 1
		end
	end
	return n
end

function GameData.titleFor(count: number): string
	local title = GameData.TITLES[1].name
	for _, t in GameData.TITLES do
		if count >= t.at then
			title = t.name
		end
	end
	return title
end

-- how many tiers have every plant found
function GameData.tierSets(found): number
	local sets = 0
	for tierIndex in GameData.TIERS do
		local all = true
		for _, plant in GameData.plantsByTier[tierIndex] do
			if not found[plant.id] then
				all = false
				break
			end
		end
		if all then
			sets += 1
		end
	end
	return sets
end

-- everything that multiplies what a planted item earns
function GameData.incomeMult(rebirth: number, found): number
	return (1 + GameData.REBIRTH_INCOME * rebirth) * (1 + GameData.TIER_SET_INCOME * GameData.tierSets(found))
end

-- Seven-day visit rewards. A day is a UTC day. Miss a day and the run starts again at day 1.
-- Coin days pay that many minutes of the camp's own income (never less than `floor`), so they stay worth claiming.
GameData.DAILY = {
	{ minutes = 10, floor = 300 },
	{ minutes = 20, floor = 600 },
	{ tier = 2, variant = "dewy" },
	{ minutes = 30, floor = 1500 },
	{ tier = 3, variant = "gilded" },
	{ minutes = 60, floor = 4000 },
	{ tier = 4, variant = "gilded" },
}

-- which day's reward is up, and whether it can be taken now
function GameData.dailyNext(lastDay: number, lastClaim: number, today: number): (number, boolean)
	if lastClaim >= today then
		return math.max(lastDay, 1), false -- taken today (or the clock moved back): nothing to take
	end
	if lastClaim == today - 1 and lastDay >= 1 and lastDay < #GameData.DAILY then
		return lastDay + 1, true
	end
	return 1, true
end

function GameData.dailyCoins(day: number, incomePerTick: number): number
	local d = GameData.DAILY[day]
	return math.max(d.floor, math.floor(incomePerTick * d.minutes * 60 / GameData.TICK_SECONDS))
end

----------------------------------------------------------------------------------------------------
-- jungle events: every server starts the same one at :00 and :30 (UTC)
----------------------------------------------------------------------------------------------------
GameData.EVENT_PERIOD = 1800
GameData.EVENT_SECONDS = 600
GameData.EVENT_PLANTS = { 18, 6 } -- extra plants on the camp meadow: this many, plus this many per player. They wither when it ends.
-- weight: how many of every 11 slots it takes. luck, income, regrow: multipliers while it runs.
-- tierBoost from minTier up: how much likelier those plants are to grow. sure: extra plants guaranteed to be of minTier.
GameData.EVENTS = {
	{ id = "monsoon", name = "Monsoon", weight = 4, luck = 1.5, regrow = 3, color = rgb(90, 190, 230),
		text = "Luck x1.5. Picked plants grow back 3 times faster. Rainfed plants (x3): 1 in 10 at Luck x1." },
	{ id = "golden_hour", name = "Golden Hour", weight = 4, income = 2, variantBoost = { gilded = 12 }, color = rgb(255, 190, 60),
		text = "Camps earn x2. Gilded plants (x5) are 12 times likelier." },
	{ id = "ember_night", name = "Ember Night", weight = 2, tierBoost = 6, minTier = 4, sure = 2, color = rgb(255, 110, 60),
		text = "New plants are 6 times likelier to be Legendary or rarer. Emberlit plants (x6): 1 in 14 at Luck x1." },
	{ id = "comet_night", name = "Comet Night", weight = 1, tierBoost = 25, minTier = 6, sure = 1, color = rgb(150, 170, 255),
		text = "New plants are 25 times likelier to be Astral or rarer. Stardust plants (x10): 1 in 18 at Luck x1." },
}
GameData.eventById = {}
local EVENT_BAG = {}
for _, event in GameData.EVENTS do
	GameData.eventById[event.id] = event
	for _ = 1, event.weight do
		table.insert(EVENT_BAG, event)
	end
end

-- The event of a half-hour slot. Every 11 slots (5.5 hours) hold each event exactly as often as its weight, in an order
-- worked out from the slot number alone, so servers agree without talking to each other.
local orders = {} -- [cycle] = the order worked out for it
function GameData.eventOfSlot(slot: number)
	local size = #EVENT_BAG
	local cycle = slot // size
	if orders[cycle] then
		return orders[cycle][slot % size + 1]
	end
	local seed = (cycle * 48271 + 11) % 2147483647
	local function roll(n: number): number
		seed = seed * 48271 % 2147483647
		return seed % n + 1
	end
	local order
	for _ = 1, 500 do -- the same event twice in a row is dull: shuffle again
		order = table.clone(EVENT_BAG)
		for i = size, 2, -1 do
			local j = roll(i)
			order[i], order[j] = order[j], order[i]
		end
		local twice = false
		for i = 2, size do
			twice = twice or order[i] == order[i - 1]
		end
		if not twice then
			break
		end
	end
	orders[cycle] = order
	return order[slot % size + 1]
end

-- at a moment (unix seconds): the event running now and when it ends, then the next one and when it starts
function GameData.eventAt(now: number)
	local slot = now // GameData.EVENT_PERIOD
	local start = slot * GameData.EVENT_PERIOD
	local running = now - start < GameData.EVENT_SECONDS
	return if running then GameData.eventOfSlot(slot) else nil, start + GameData.EVENT_SECONDS, GameData.eventOfSlot(slot + 1), start + GameData.EVENT_PERIOD
end

----------------------------------------------------------------------------------------------------
-- visiting: one Like a day for each other camp; both players get a few minutes of their own camp income
----------------------------------------------------------------------------------------------------
GameData.LIKE_MINUTES = 3
GameData.LIKE_FLOOR = 100
function GameData.likeCoins(incomePerTick: number): number
	return math.max(GameData.LIKE_FLOOR, math.floor(incomePerTick * GameData.LIKE_MINUTES * 60 / GameData.TICK_SECONDS))
end

----------------------------------------------------------------------------------------------------
-- the Store: what Robux buys. Coins are never sold: crates are random and cost coins, so selling coins would sell the crates.
-- `id` is the pass or product number from the Creator Dashboard; 0 = not on sale yet. Prices are never written here:
-- the game reads them from Roblox. `plan` is only the price to type in when the item is created.
----------------------------------------------------------------------------------------------------
GameData.RUSH_MULT = 2 -- a Coin Rush doubles camp income
GameData.RUSH_SECONDS = 900
GameData.SERVER_LUCK_MULT = 2
GameData.LUCKY_MULT = 2 -- Lucky Charm; its upgrades go to `charm`
GameData.SWIFT_MULT, GameData.SWIFT2_MULT = 1.5, 2 -- Swift Boots, and the upgrade
-- `charm`: 0, 3 or 4, from the save. The upgrades only count together with the pass
function GameData.charmMult(passes, charm: number): number
	return if not passes.lucky then 1 else math.max(GameData.LUCKY_MULT, charm)
end
function GameData.swiftMult(passes, swift2: boolean): number
	return if not passes.swift then 1 elseif swift2 then GameData.SWIFT2_MULT else GameData.SWIFT_MULT
end
GameData.TRAILS = { -- colours from the player outwards
	trail_leaf = { rgb(214, 255, 120), rgb(70, 220, 90) }, trail_ember = { rgb(255, 236, 130), rgb(255, 70, 20) }, trail_star = { rgb(190, 230, 255), rgb(140, 70, 255) },
}
GameData.DOUBLE_MULT = 2
GameData.VIP_MULT = 1.2
GameData.AUTO_RANGE = 12 -- studs
GameData.OFFLINE_CAP_PASS = 24 * 3600
GameData.OFFLINE_RATE_PASS = 1 / 2
GameData.HOME_COOLDOWN_PASS = 60
GameData.PEN_BUY_MAX = 5
GameData.STARTER = { pen = 1, rushes = 3 }
-- The main offer is "all": six passes for the price of two. The passes one by one are priced as single things, so that it is plainly
-- the better buy. The Store adds up the real prices itself and says so only while it is true for that player.
GameData.STORE = {
	{ key = "all", kind = "pass", id = 0, plan = 599, name = "All-Access Pass", includes = { "double", "vip", "auto", "offline", "travel", "swift", "gilded" },
		text = "Seven passes in one, yours for good." },
	{ key = "starter", kind = "pass", id = 0, plan = 49, name = "Starter Pack",
		text = "1 more pen slot, 3 Coin Rushes and an expedition banner for your camp. One per player." },
	{ key = "double", kind = "pass", id = 0, plan = 299, name = "Double Income",
		text = "Your camp earns x2 for good, online and offline." },
	{ key = "vip", kind = "pass", id = 0, plan = 299, name = "VIP",
		text = "Your camp earns x1.2, a free Coin Rush every day you play, and VIP over your head and in chat." },
	{ key = "swift", kind = "pass", id = 0, plan = 199, name = "Swift Boots",
		text = "Run x1.5 as fast, for good, on top of every Speed you buy with coins." },
	{ key = "swift2", kind = "product", id = 0, plan = 249, name = "Swift Boots x2", needs = "swift",
		text = "Takes your Swift Boots from x1.5 to x2, for good." },
	-- changes odds, so it stays out of the All-Access Pass: that one can then be sold everywhere
	-- x2, then x3, then x4: each step is paid once and counts from ordinary Luck, so nobody pays for the same thing twice
	{ key = "lucky", kind = "pass", id = 0, plan = 499, name = "Lucky Charm", random = true,
		text = "Luck x2 for you, for good. Later you can raise it to x3 and x4." },
	{ key = "lucky3", of = "lucky", kind = "product", id = 0, plan = 799, name = "Lucky Charm x3", charm = 3, random = true },
	{ key = "lucky4", of = "lucky", kind = "product", id = 0, plan = 1299, name = "Lucky Charm x4", charm = 4, random = true },
	{ key = "auto", kind = "pass", id = 0, plan = 199, name = "Auto Gather",
		text = "Picks every plant within 12 studs of you as you walk. Turn it on and off here." },
	{ key = "offline", kind = "pass", id = 0, plan = 199, name = "Night Shift",
		text = "While you are away your camp earns 1/2 instead of 1/3, for up to 24 hours instead of 12." },
	{ key = "travel", kind = "pass", id = 0, plan = 99, name = "Fast Travel",
		text = "To Camp works every 1 minute instead of every 6." },
	{ key = "gilded", kind = "pass", id = 0, plan = 199, name = "Gilded Camp",
		text = "Gold rails, a marble deck and lanterns. Looks only. Turn it on and off here." },
	-- looks only: a ribbon of light behind the player that everyone sees
	{ key = "trail_leaf", kind = "pass", id = 0, plan = 79, name = "Firefly Trail", trail = true, look = true, text = "Green fireflies follow your steps. Looks only." },
	{ key = "trail_ember", kind = "pass", id = 0, plan = 149, name = "Ember Trail", trail = true, look = true, text = "You leave a ribbon of fire. Looks only." },
	{ key = "trail_star", kind = "pass", id = 0, plan = 249, name = "Stardust Trail", trail = true, look = true, text = "A comet tail in violet and blue. Looks only." },
	-- exactly what it says, nothing rolled. All of these also come out of the crates
	{ key = "set3", kind = "product", id = 0, plan = 399, name = "Jade Set", set = 3, text = "The Jade Greatblade, the Jade Crescent and the Jade Rod. All three, no luck involved." },
	{ key = "set4", kind = "product", id = 0, plan = 899, name = "Obsidian Set", set = 4, text = "The Obsidian Fang, the Obsidian Splitter and the Obsidian Rod. All three, no luck involved." },
	{ key = "set5", kind = "product", id = 0, plan = 1999, name = "Primal Set", set = 5, text = "The Primal Sunblade, the Primal Worldaxe and the Primal Rod: the best there is, no luck involved." },
	{ key = "gift", kind = "product", id = 0, plan = 49, name = "Gift: 3 Coin Rushes", label = "3 rushes", rushes = 3, hidden = true, text = "3 Coin Rushes for another player on this server. If they leave before it arrives, the rushes are yours." },
	-- products can be bought again and again. `more` is the bigger pack of the same thing, about a quarter cheaper; it shares the card.
	{ key = "rush", kind = "product", id = 0, plan = 49, name = "Coin Rushes", label = "3 rushes", rushes = 3, more = "rush12",
		text = "Each one makes your camp earn x2 for 15 minutes. Start them when you want." },
	{ key = "rush12", of = "rush", kind = "product", id = 0, plan = 149, name = "12 Coin Rushes", label = "12 rushes", rushes = 12 },
	{ key = "party", kind = "product", id = 0, plan = 79, name = "Party Rush", label = "15 min", seconds = 900, more = "party60",
		text = "Every camp on this server earns x2, yours too. Buying again adds the time on top." },
	{ key = "party60", of = "party", kind = "product", id = 0, plan = 239, name = "Party Rush, 1 hour", label = "1 hour", seconds = 3600 },
	{ key = "luck", kind = "product", id = 0, plan = 99, name = "Server Luck", label = "15 min", seconds = 900, more = "luck60", random = true, -- changes odds: full odds shown, hidden where restricted
		text = "Luck x2 for everyone on this server, for 15 minutes or 1 hour. Buying again adds the time on top." },
	{ key = "luck60", of = "luck", kind = "product", id = 0, plan = 299, name = "Server Luck, 1 hour", label = "1 hour", seconds = 3600, random = true },
	{ key = "pen", kind = "product", id = 0, plan = 99, name = "Pen Slot",
		text = "Room for 1 more animal in your pen, for good. You can buy up to 5." },
}
-- does this save hold a whole set already?
function GameData.hasSet(weapons, tier: number): boolean
	for _, kind in GameData.WEAPON_KINDS do
		if not weapons[kind][tostring(tier)] then
			return false
		end
	end
	return true
end
GameData.storeByKey = {}
for _, item in GameData.STORE do
	GameData.storeByKey[item.key] = item
end
GameData.OFFER_AFTER_SECONDS = 300 -- no purchase card before this much play, ever
GameData.MAIN_OFFER_AFTER_SECONDS = 900 -- the All-Access card, also at most once a visit and OFFER_MAX times in all
GameData.OFFER_MAX = 3 -- times the Starter Pack card is shown to one player, at most once a visit

-- what passes multiply camp income by
function GameData.passMult(passes): number
	return (if passes.double then GameData.DOUBLE_MULT else 1) * (if passes.vip then GameData.VIP_MULT else 1)
end
function GameData.penSlots(passes, bought: number): number
	return GameData.PEN_SLOTS + bought + (if passes.starter then GameData.STARTER.pen else 0)
end

----------------------------------------------------------------------------------------------------
-- playing together: every friend on the same server adds to your camp's income while you are both there
----------------------------------------------------------------------------------------------------
GameData.FRIEND_INCOME = 0.1
GameData.FRIEND_MAX = 5
function GameData.friendMult(friends: number): number
	return 1 + GameData.FRIEND_INCOME * math.min(friends, GameData.FRIEND_MAX)
end

----------------------------------------------------------------------------------------------------
-- playtime gifts: six a day (UTC), counted in minutes played that day. The last one comes at 45 minutes, and then that is it for today.
-- `income`: minutes of the camp's own income, never less than `floor`
----------------------------------------------------------------------------------------------------
GameData.GROUP_ID = 0 -- the Roblox group the game belongs to. Once set, members can take the gift below, once.
GameData.GROUP_GIFT = { rushes = 2 }
-- the next update, for the chip under the event clock. `at`: unix seconds; in the past = not shown
GameData.NEXT_UPDATE = { at = 0, text = "Update" }
GameData.GIFTS = {
	{ minutes = 2, income = 3, floor = 200 },
	{ minutes = 6, income = 5, floor = 800 },
	{ minutes = 12, rushes = 1 },
	{ minutes = 20, income = 10, floor = 3000 },
	{ minutes = 30, tier = 3, variant = "gilded" },
	{ minutes = 45, rushes = 2 },
}
function GameData.giftCoins(index: number, incomePerTick: number): number
	local gift = GameData.GIFTS[index]
	return math.max(gift.floor, math.floor(incomePerTick * gift.income * 60 / GameData.TICK_SECONDS))
end

----------------------------------------------------------------------------------------------------
-- the guide: one next thing to do. The server checks each step and pays for it; the HUD words it for the player's device.
----------------------------------------------------------------------------------------------------
GameData.GUIDE = {
	{ id = "pick", coins = 50, done = function(d) return d.gathers >= 1 end },
	{ id = "plant", coins = 100, done = function(d) return next(d.beds) ~= nil or d.gathers >= 4 end },
	{ id = "rare", coins = 250, done = function(d) return d.gathers >= 2 end }, -- an Epic plant comes up beside the camp. With these coins Luck can be bought at once
	{ id = "luck", coins = 150, done = function(d) return d.luck >= 1 or d.rebirth >= 1 end },
	{ id = "beds", coins = 300, done = function(d) return GameData.countOf(d.beds) >= 4 or d.rebirth >= 1 end },
	{ id = "speed", coins = 300, done = function(d) return d.speed >= 1 end },
	{ id = "deep", coins = 600, done = function(d) return d.deepFind or d.rebirth >= 1 end }, -- a Legendary plant of their own waits at the end of the trail
	{ id = "home", coins = 800, done = function(d) -- "To Camp" is free this once
		for _, item in d.beds do
			if GameData.plantById[item.p] and GameData.plantById[item.p].tier >= 4 then
				return true
			end
		end
		return d.rebirth >= 1
	end },
	{ id = "crate", coins = 700, done = function(d) return d.cratesOpened >= 1 end },
	{ id = "animal", coins = 1500, done = function(d) return next(d.pen) ~= nil end },
	{ id = "rebirth", rushes = 1, done = function(d) return d.rebirth >= 1 end },
	-- what else there is, once the island is familiar
	{ id = "fish", rushes = 1, done = function(d) return d.fishCaught >= 1 end },
	{ id = "lost", rushes = 1, done = function(d) return d.visited.lost == true end },
	{ id = "species", rushes = 1, done = function(d) return GameData.foundCount(d.found) >= 10 end },
}
GameData.FIRST_FIND_TIER = 3 -- the plant that comes up beside a new camp
GameData.DEEP_FIND_TIER = 4 -- and the one at the end of the first trail
GameData.GUIDE_FIRST = 11 -- the steps up to the first Rebirth; the rest are shown as goals

----------------------------------------------------------------------------------------------------
-- the glow of a player's rarest find, worn for everyone to see: stronger at each of these odds
----------------------------------------------------------------------------------------------------
GameData.AURA_AT = { 100, 1000, 10000, 100000, 1000000 }
function GameData.auraLevel(oneIn: number): number
	local level = 0
	for i, at in GameData.AURA_AT do
		if oneIn >= at then
			level = i
		end
	end
	return level
end

GameData.LAVA_DAMAGE = 20 -- every half second in the crater
GameData.STREAM_DAMAGE = 8 -- and in the lava running down the volcano

----------------------------------------------------------------------------------------------------
-- animals
----------------------------------------------------------------------------------------------------
GameData.ANIMAL_RESPAWN_SECONDS = { 20, 60 } -- which animals live where: see ZONES
GameData.NEWCOMER_PICKS = 12 -- until a player has picked this many plants, no animal hunts them and a knock-out costs them nothing
GameData.DROP_SECONDS = 300 -- a knocked-out player's bag lies where they fell for this long, for them alone
GameData.SAFE_RADIUS = 215 -- no animal enters the camp meadow
GameData.CARCASS_OWNER_SECONDS = 45 -- only the hunter can take it for this long
GameData.CARCASS_SECONDS = 120
GameData.PEN_SLOTS = 6
GameData.HOME_COOLDOWN = 360
-- one of these always lives in its ring. Beaten, it is back after `back` seconds, near `near`.
GameData.BOSS = { id = "trex", zone = 4, back = 600, name = "The T-Rex", near = { -430, -520 }, radius = 230 }
-- everyone who helped is paid. A tenth of its health earns the full coins and the Index entry; less earns less, but never under a tenth.
-- Whoever did the most may carry it home.
GameData.KILL_FULL_SHARE = 0.1
function GameData.killShare(dealt: number, health: number): number
	return math.clamp(dealt / (health * GameData.KILL_FULL_SHARE), 0.1, 1)
end
GameData.BOSS_CALL_SECONDS = 180 -- news of a fight with the T-Rex again only after this long without a hit
GameData.KILL_COINS = { 15, 45, 120, 350, 1000, 3000, 9000, 30000 }

-- mood: "flee" runs away, "calm" fights back when hit, "hunt" attacks on sight
-- r: body radius, run in studs/s (players run at 22 to 37), wind: seconds of warning before a strike
GameData.ANIMALS = {
	{ id = "junglefowl", name = "Red Junglefowl", tier = 1, value = 10, hp = 28, dmg = 0, mood = "flee", sense = 20, walk = 4, run = 16, r = 1.2 },
	{ id = "mousedeer", name = "Mouse-deer", tier = 1, value = 12, hp = 34, dmg = 0, mood = "flee", sense = 24, walk = 5, run = 17, r = 1.4 },
	{ id = "macaque", name = "Long-tailed Macaque", tier = 1, value = 13, hp = 42, dmg = 5, mood = "calm", sense = 0, walk = 5, run = 16, r = 1.4, range = 3, wind = 0.55 },
	{ id = "leopardcat", name = "Leopard Cat", tier = 1, value = 15, hp = 46, dmg = 6, mood = "calm", sense = 0, walk = 4, run = 17, r = 1.5, range = 3, wind = 0.55 },
	{ id = "capybara", name = "Capybara", tier = 2, value = 30, hp = 90, dmg = 0, mood = "flee", sense = 14, walk = 3, run = 15, r = 1.9 },
	{ id = "pangolin", name = "Sunda Pangolin", tier = 2, value = 36, hp = 130, dmg = 8, mood = "calm", sense = 0, walk = 3, run = 9, r = 1.8, range = 3, wind = 0.7 },
	{ id = "kingcobra", name = "King Cobra", tier = 2, value = 42, hp = 110, dmg = 12, mood = "hunt", sense = 24, walk = 3, run = 12, r = 1.6, range = 5, wind = 0.6 },
	{ id = "wildboar", name = "Wild Boar", tier = 3, value = 85, hp = 260, dmg = 14, mood = "hunt", sense = 34, walk = 4, run = 20, r = 2.3, range = 4, wind = 0.75 },
	{ id = "komodo", name = "Komodo Dragon", tier = 3, value = 100, hp = 320, dmg = 17, mood = "hunt", sense = 40, walk = 4, run = 17, r = 2.6, range = 4, wind = 0.6, ground = { "Sand", "Grass", "Basalt" } },
	{ id = "cloudedleopard", name = "Clouded Leopard", tier = 3, value = 115, hp = 290, dmg = 16, mood = "hunt", sense = 46, walk = 5, run = 23, r = 2.3, range = 5, wind = 0.6 },
	{ id = "orangutan", name = "Bornean Orangutan", tier = 4, value = 240, hp = 760, dmg = 24, mood = "calm", sense = 0, walk = 3, run = 16, r = 2.4, range = 5, wind = 0.7 },
	{ id = "saltcroc", name = "Saltwater Crocodile", tier = 4, value = 275, hp = 900, dmg = 28, mood = "hunt", sense = 42, walk = 3, run = 16, r = 4, range = 5, wind = 0.55, ground = { "Mud", "Sand" } },
	{ id = "blackpanther", name = "Black Panther", tier = 4, value = 310, hp = 820, dmg = 26, mood = "hunt", sense = 60, walk = 5, run = 25, r = 2.8, range = 6, wind = 0.55 },
	{ id = "elephant", name = "Asian Elephant", tier = 5, value = 640, hp = 2600, dmg = 40, mood = "calm", sense = 0, walk = 4, run = 18, r = 4.8, range = 6, wind = 0.9 },
	{ id = "rhino", name = "Sumatran Rhinoceros", tier = 5, value = 740, hp = 2300, dmg = 36, mood = "hunt", sense = 38, walk = 4, run = 22, r = 4, range = 6, wind = 0.85 },
	{ id = "tiger", name = "Tiger", tier = 5, value = 860, hp = 2000, dmg = 34, mood = "hunt", sense = 70, walk = 5, run = 26, r = 3.4, range = 7, wind = 0.55 },
	{ id = "mammoth", name = "Woolly Mammoth", tier = 6, value = 1900, hp = 6400, dmg = 48, mood = "calm", sense = 0, walk = 4, run = 18, r = 5.6, range = 7, wind = 0.95 },
	{ id = "titanoboa", name = "Titanoboa", tier = 6, value = 2600, hp = 5600, dmg = 44, mood = "hunt", sense = 48, walk = 4, run = 19, r = 4.5, range = 9, wind = 0.7, ground = { "Mud", "LeafyGrass" } },
	{ id = "trex", name = "Tyrannosaurus Rex", tier = 7, value = 7500, hp = 16000, dmg = 60, mood = "hunt", sense = 80, walk = 6, run = 27, r = 6, range = 9, wind = 0.85 },
	{ id = "brachiosaurus", name = "Brachiosaurus", tier = 8, value = 30000, hp = 42000, dmg = 75, mood = "calm", sense = 0, walk = 5, run = 17, r = 11, range = 10, wind = 1.2 },
}
GameData.animalById = {}
GameData.animalsByTier = {}
for tierIndex in GameData.TIERS do
	GameData.animalsByTier[tierIndex] = {}
end
for _, animal in GameData.ANIMALS do
	GameData.animalById[animal.id] = animal
	table.insert(GameData.animalsByTier[animal.tier], animal)
end

----------------------------------------------------------------------------------------------------
-- weapons and supply crates
----------------------------------------------------------------------------------------------------
-- Tier 0 is what everyone starts with. A higher tier always beats a lower one, even a fully sharpened one.
GameData.WEAPON_TIERS = {
	{ name = "Bronze", color = rgb(214, 140, 74) },
	{ name = "Steel", color = rgb(168, 190, 208) },
	{ name = "Jade", color = rgb(56, 200, 134) },
	{ name = "Obsidian", color = rgb(150, 96, 240) },
	{ name = "Primal", color = rgb(255, 146, 40) },
}
GameData.WEAPON_KINDS = { "sword", "axe", "rod" }
GameData.WEAPONS = {
	sword = {
		label = "Sword",
		cooldown = 0.55,
		[0] = { name = "Machete", dmg = 14, chop = 0, range = 7 },
		{ name = "Bronze Cutlass", dmg = 26, chop = 0, range = 7 },
		{ name = "Steel Saber", dmg = 60, chop = 0, range = 7.5 },
		{ name = "Jade Greatblade", dmg = 150, chop = 0, range = 8 },
		{ name = "Obsidian Fang", dmg = 380, chop = 0, range = 8.5 },
		{ name = "Primal Sunblade", dmg = 950, chop = 0, range = 9.5 },
	},
	-- axes hit animals for less, but only an axe fells trees; `yield` multiplies what the wood sells for
	axe = {
		label = "Axe",
		cooldown = 0.7,
		[0] = { name = "Hatchet", dmg = 9, chop = 14, range = 6.5, yield = 1 },
		{ name = "Bronze Axe", dmg = 17, chop = 28, range = 6.5, yield = 2 },
		{ name = "Steel Broadaxe", dmg = 40, chop = 60, range = 7, yield = 5 },
		{ name = "Jade Crescent", dmg = 98, chop = 130, range = 7.5, yield = 14 },
		{ name = "Obsidian Splitter", dmg = 250, chop = 260, range = 8, yield = 40 },
		{ name = "Primal Worldaxe", dmg = 620, chop = 600, range = 9, yield = 120 },
	},
	-- bite: the chance each second that a fish near the float goes for it. A rod never changes which fish live in the water.
	rod = {
		label = "Rod",
		cooldown = 0.5,
		sharpen = 0.02,
		[0] = { name = "Cane Rod", bite = 0.05 },
		{ name = "Bronze Rod", bite = 0.065 },
		{ name = "Steel Rod", bite = 0.085 },
		{ name = "Jade Rod", bite = 0.11 },
		{ name = "Obsidian Rod", bite = 0.14 },
		{ name = "Primal Rod", bite = 0.18 },
	},
}
GameData.SHARPEN_MAX = 10 -- a weapon you already own sharpens the one you have
GameData.SHARPEN_STEP = 0.05 -- +5% damage each time (rods: see their own `sharpen`)
GameData.CRATE_REFUND = 0.25 -- of the price, once it cannot get any sharper

-- Bought with coins only, and coins are never sold. Luck does not change these odds.
GameData.CRATES = {
	{ id = "field", name = "Field Crate", price = 1500, odds = { 0.78, 0.195, 0.0229, 0.002, 0.0001 } },
	{ id = "expedition", name = "Expedition Crate", price = 60000, odds = { 0.45, 0.42, 0.115, 0.014, 0.001 } },
	{ id = "lost", name = "Lost Crate", price = 5000000, odds = { 0, 0.4, 0.48, 0.11, 0.01 } },
}

-- `owned`: [tier as text] = how many times it has been sharpened. Returns the best weapon's tier and sharpening.
function GameData.bestWeapon(owned): (number, number)
	for tier = #GameData.WEAPON_TIERS, 1, -1 do
		local level = owned and owned[tostring(tier)]
		if level then
			return tier, level
		end
	end
	return 0, 0
end

function GameData.sharpenStep(kind: string): number
	return GameData.WEAPONS[kind].sharpen or GameData.SHARPEN_STEP
end

function GameData.weaponStats(kind: string, tier: number, level: number)
	local def = GameData.WEAPONS[kind]
	local w = def[tier]
	local mult = 1 + GameData.sharpenStep(kind) * level
	local stats = {
		kind = kind, tier = tier, level = level, name = w.name, cooldown = def.cooldown, range = w.range or 0,
		dmg = math.round((w.dmg or 0) * mult), chop = math.round((w.chop or 0) * mult), yield = w.yield or 0,
		bite = (w.bite or 0) * mult,
	}
	-- one number to compare two weapons of a kind by, and how it is written
	if kind == "rod" then
		stats.power = stats.bite
		stats.powerText = string.format("%.1f", stats.bite * 100):gsub("%.0$", "") .. "% bite chance a second"
	else
		stats.power = stats.dmg
		stats.powerText = GameData.commas(stats.dmg) .. " damage"
	end
	return stats
end

-- what a won weapon does to the collection: "new", "sharper" (with the new level) or "refund"
function GameData.grantWeapon(owned, tier: number): (string, number)
	local key = tostring(tier)
	local level = owned[key]
	if not level then
		owned[key] = 0
		return "new", 0
	elseif level < GameData.SHARPEN_MAX then
		owned[key] = level + 1
		return "sharper", level + 1
	end
	return "refund", level
end

----------------------------------------------------------------------------------------------------
-- fish
----------------------------------------------------------------------------------------------------
GameData.FISH_IN_WATER = 120
GameData.FISH_ODDS = { 0.62, 0.26, 0.08, 0.03, 0.0075, 0.002, 0.0004, 0.0001 } -- same for everyone, whatever the rod
GameData.FISH_NOTICE = 32 -- studs from the float at which a fish can go for it
GameData.CAST_RANGE = 26
GameData.BITE_WINDOW = 1.5 -- seconds to pull once the float goes under
GameData.FISH = {
	{ id = "climbingperch", name = "Climbing Perch", tier = 1, value = 8, r = 1, walk = 3 },
	{ id = "snakehead", name = "Striped Snakehead", tier = 1, value = 9, r = 1.3, walk = 3 },
	{ id = "gourami", name = "Giant Gourami", tier = 2, value = 22, r = 1.4, walk = 2.5 },
	{ id = "featherback", name = "Clown Featherback", tier = 2, value = 25, r = 1.6, walk = 3 },
	{ id = "arowana", name = "Asian Arowana", tier = 3, value = 62, r = 1.8, walk = 3.5 },
	{ id = "stingray", name = "Giant Freshwater Stingray", tier = 4, value = 170, r = 2.4, walk = 2.5 },
	{ id = "mekongcatfish", name = "Mekong Giant Catfish", tier = 5, value = 430, r = 2.8, walk = 2.5 },
	{ id = "coelacanth", name = "Coelacanth", tier = 6, value = 1400, r = 2.4, walk = 2.5 },
	{ id = "dunkleosteus", name = "Dunkleosteus", tier = 7, value = 5000, r = 3.4, walk = 3.5 },
	{ id = "leviathan", name = "Moonlit Leviathan", tier = 8, value = 20000, r = 3.6, walk = 4 },
}
GameData.fishById = {}
GameData.fishByTier = {}
for tierIndex in GameData.TIERS do
	GameData.fishByTier[tierIndex] = {}
end
for _, fish in GameData.FISH do
	GameData.fishById[fish.id] = fish
	table.insert(GameData.fishByTier[fish.tier], fish)
end
-- things that can sit in the bag or on a bed, and things that move about the island
GameData.itemById = {}
GameData.creatureById = {}
for _, plant in GameData.PLANTS do
	GameData.itemById[plant.id] = plant
end
for _, fish in GameData.FISH do
	GameData.itemById[fish.id] = fish
	GameData.creatureById[fish.id] = fish
end
for _, animal in GameData.ANIMALS do
	GameData.creatureById[animal.id] = animal
end

-- trees an axe can fell: health and what the wood sells for (times the axe's yield and the camp's income bonus)
GameData.TREES = {
	-- radius: of the trunk at chest height, before the tree's own scale
	CanopyTree = { hp = 60, coins = 14, radius = 1.7 },
	EmergentTree = { hp = 150, coins = 40, radius = 3.4 },
	UnderstoryTree = { hp = 28, coins = 6, radius = 0.8 },
	Palm = { hp = 36, coins = 9, radius = 0.9 },
	Bamboo = { hp = 28, coins = 7, radius = 1.9 },
	Acacia = { hp = 44, coins = 11, radius = 1.1 },
	Mangrove = { hp = 40, coins = 10, radius = 2.4 },
	Pine = { hp = 44, coins = 11, radius = 0.9 },
}
GameData.TREE_REGROW_SECONDS = { 70, 130 }

function GameData.withArticle(name: string): string
	return (if name:match("^[AEIOUaeiou]") then "an " else "a ") .. name
end

function GameData.countOf(map): number
	local n = 0
	for _ in map do
		n += 1
	end
	return n
end

function GameData.penValue(pen): number
	local sum = 0
	for _, id in pen do
		local animal = GameData.animalById[id]
		if animal then
			sum += animal.value
		end
	end
	return sum
end

-- where a new animal goes: the first empty slot, or the slot of the weakest one if the new one earns more. nil = no place
function GameData.penSlotFor(pen, slots: number, id: string): (string?, string?)
	local weakest, weakestValue = nil, math.huge
	for i = 1, slots do
		local key = tostring(i)
		local there = pen[key]
		if not there then
			return key, nil
		end
		local value = GameData.animalById[there].value
		if value < weakestValue then
			weakest, weakestValue = key, value
		end
	end
	if weakest and GameData.animalById[id].value > weakestValue then
		return weakest, pen[weakest]
	end
	return nil, nil
end

-- 1234567 -> "1,234,567". Used by both the server messages and the HUD so numbers read the same everywhere.
function GameData.commas(n: number): string
	local digits = string.format("%.0f", math.floor(n))
	local out = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

-- big sums, short enough for a button: 950,000 stays as it is, 12,345,678 becomes 12.3M
local SUFFIX = { "M", "B", "T", "Qa", "Qi", "Sx" }
function GameData.short(n: number): string
	if n < 1e6 then
		return GameData.commas(n)
	end
	local step, v = 1, n / 1e6
	while v >= 1000 and step < #SUFFIX do
		step, v = step + 1, v / 1000
	end
	local digits = if v >= 100 then 0 elseif v >= 10 then 1 else 2
	local scale = 10 ^ digits
	return string.format("%." .. digits .. "f", math.floor(v * scale + 1e-9) / scale) .. SUFFIX[step]
end

-- "1 in N" shown to players: tier odds times variant odds, both at luck x1
function GameData.oneIn(plantId: string, variantIndex: number?): number
	local fish = GameData.fishById[plantId]
	if fish then
		return math.round(1 / GameData.FISH_ODDS[fish.tier])
	end
	local plant = GameData.plantById[plantId]
	local n = 1 / GameData.TIERS[plant.tier].odds
	local variant = variantIndex and GameData.VARIANTS[variantIndex]
	return math.round(n * (if variant then variant.oneIn else 1))
end

----------------------------------------------------------------------------------------------------
-- Roblox badges. `id`: filled in once the badge has been made on the Creator Dashboard. `done` reads the save.
----------------------------------------------------------------------------------------------------
GameData.BADGES = {
	{ key = "lost", id = 0, name = "Lost Lands", text = "Reach the Lost Lands.", done = function(d) return d.visited.lost == true end },
	{ key = "legendary", id = 0, name = "Legendary Find", text = "Find a Legendary plant or better.", done = function(d)
		for id in d.found do
			if GameData.plantById[id] and GameData.plantById[id].tier >= 4 then
				return true
			end
		end
		return false
	end },
	{ key = "rebirth", id = 0, name = "Born Again", text = "Rebirth for the first time.", done = function(d) return d.rebirth >= 1 end },
	{ key = "trex", id = 0, name = "T-Rex Down", text = "Beat the T-Rex, alone or with others.", done = function(d) return d.foundAnimals[GameData.BOSS.id] == true end },
	{ key = "index", id = 0, name = "Full Index", text = "Find every plant, animal and fish.", done = function(d)
		if GameData.foundCount(d.found) < #GameData.PLANTS then
			return false
		end
		for _, animal in GameData.ANIMALS do
			if not d.foundAnimals[animal.id] then
				return false
			end
		end
		for _, fish in GameData.FISH do
			if not d.foundFish[fish.id] then
				return false
			end
		end
		return true
	end },
}

return GameData
