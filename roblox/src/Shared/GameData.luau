-- Every number the game is tuned with lives here. Server and client both read it; only the server acts on it.
local GameData = {}

-- Color3 exists in Roblox; the plain-Luau unit tests run without it
local rgb = if Color3 then Color3.fromRGB else function(r, g, b)
	return { r, g, b }
end

GameData.TICK_SECONDS = 5 -- a plant's value is coins per tick
GameData.GATHER_RANGE = 16
GameData.BAG_MAX = 40
GameData.PLANTS_ON_MAP = 600 -- about one per 100 x 100 studs of land
GameData.REGROW_SECONDS = { 15, 45 }

GameData.BEDS_START = 8
GameData.BEDS_MAX = 12
GameData.BED_COSTS = { 1500, 5000, 15000, 40000 }

GameData.LUCK_MAX = 100 -- each level is +1% luck
GameData.LUCK_COST_BASE = 400
GameData.LUCK_COST_GROWTH = 1.12

-- Rebirth: give up coins and luck levels, keep the camp, earn more for good.
-- Paced by simulation (2,000 runs, one gather every 30 s): first rebirth at about 20 minutes, the 6th at about 5 hours.
GameData.REBIRTH_MAX = 18
GameData.REBIRTH_BASE = 40000
GameData.REBIRTH_GROWTH = 3.4
GameData.REBIRTH_INCOME = 0.5 -- +50% income per rebirth
GameData.REBIRTH_LUCK = 0.08 -- +8% luck per rebirth

GameData.OFFLINE_CAP_SECONDS = 12 * 3600
GameData.OFFLINE_RATE = 1 / 3

-- odds: chance that a plant growing back is of this tier, at luck x1
GameData.TIERS = {
	{ name = "Common", odds = 0.6969, color = rgb(112, 200, 255) },
	{ name = "Rare", odds = 0.21, color = rgb(255, 120, 190) },
	{ name = "Epic", odds = 0.065, color = rgb(176, 110, 255) },
	{ name = "Legendary", odds = 0.0168, color = rgb(255, 76, 76) },
	{ name = "Mythic", odds = 0.008, color = rgb(255, 160, 50) },
	{ name = "Astral", odds = 0.0024, color = rgb(255, 220, 90) },
	{ name = "God", odds = 0.0008, color = rgb(255, 255, 255) },
	{ name = "Singularity", odds = 0.0001, color = rgb(255, 80, 220) },
}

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
	{ id = "jade_vine", name = "Jade Vine", tier = 5, value = 255 },
	{ id = "nightlight_mushroom", name = "Night-light Mushroom", tier = 5, value = 300 },
	{ id = "dragons_blood_tree", name = "Dragon's Blood Tree", tier = 5, value = 345 },
	{ id = "corpse_flower", name = "Corpse Flower", tier = 6, value = 765 },
	{ id = "coco_de_mer", name = "Coco de Mer", tier = 6, value = 900 },
	{ id = "middlemist_red", name = "Middlemist Red", tier = 6, value = 1035 },
	{ id = "rafflesia", name = "Rafflesia", tier = 7, value = 2550 },
	{ id = "volcano_lotus", name = "Volcano Lotus", tier = 7, value = 3000 },
	{ id = "golden_bamboo", name = "Golden Bamboo", tier = 7, value = 3450 },
	{ id = "chrono_vine", name = "Chrono Vine", tier = 8, value = 10200 },
	{ id = "gravity_lily", name = "Gravity Lily", tier = 8, value = 12000 },
	{ id = "big_bang_seed", name = "Big Bang Seed", tier = 8, value = 13800 },
}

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
	local plant = GameData.plantById[item.p]
	return if plant then plant.value * GameData.variantMult(item.v) else 0
end

local function roundTo2(n: number): number
	local scale = 10 ^ math.max(0, math.floor(math.log10(n)) - 1)
	return math.round(n / scale) * scale
end

function GameData.rebirthCost(rebirths: number): number
	return roundTo2(GameData.REBIRTH_BASE * GameData.REBIRTH_GROWTH ^ rebirths)
end

function GameData.luckCost(level: number): number
	return roundTo2(GameData.LUCK_COST_BASE * GameData.LUCK_COST_GROWTH ^ level)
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

-- 1234567 -> "1,234,567". Used by both the server messages and the HUD so numbers read the same everywhere.
function GameData.commas(n: number): string
	local digits = string.format("%.0f", math.floor(n))
	local out = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

-- "1 in N" shown to players: tier odds times variant odds, both at luck x1
function GameData.oneIn(plantId: string, variantIndex: number?): number
	local plant = GameData.plantById[plantId]
	local n = 1 / GameData.TIERS[plant.tier].odds
	local variant = variantIndex and GameData.VARIANTS[variantIndex]
	return math.round(n * (if variant then variant.oneIn else 1))
end

return GameData
