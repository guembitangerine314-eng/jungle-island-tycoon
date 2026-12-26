-- run: ./luau test/odds_test.luau   (plain Luau, no Roblox)
local GameData = require("../src/Shared/GameData")
local Odds = require("../src/Shared/Odds")
local fails = 0
local function check(name, ok, detail)
	if not ok then fails += 1 end
	print((ok and "ok   " or "FAIL ") .. name .. (detail and ("  " .. detail) or ""))
end
local function sum(t) local s = 0 for _, v in t do s += v end return s end
local function near(a, b, tol) return math.abs(a - b) <= (tol or 1e-9) end
local T, V = GameData.TIERS, GameData.VARIANTS

check("tier odds in the data add up to 1", near(sum((function() local o = {} for i, t in T do o[i] = t.odds end return o end)()), 1))
for _, luck in { 1, 1.25, 2, 3, 9, 16, 40 } do
	local p = Odds.tier(T, luck, nil)
	check("tiers sum to 1 at luck " .. luck, near(sum(p), 1) and math.min(table.unpack(p)) >= 0)
	check("the four rarest tiers are exactly x" .. luck, near(p[8] / T[8].odds, luck) and near(p[7] / T[7].odds, luck) and near(p[6] / T[6].odds, luck) and near(p[5] / T[5].odds, luck))
end
do -- what the top gains comes off the bottom, one tier after the other
	local p = Odds.tier(T, 9, nil)
	check("at Luck x9 Common is gone, Rare is what is left", p[1] == 0 and near(p[3], 0.0625 * 9) and p[2] < 0.2 * 9 and p[2] > 0)
	local last = 0
	for luck = 1, 60 do
		local q, mean = Odds.tier(T, luck, nil), 0
		for i, c in q do mean += c * i end
		assert(mean >= last - 1e-12, "more luck gave worse plants at x" .. luck)
		last = mean
	end
	check("more Luck never gives worse plants", true)
end
local ember = GameData.eventById.ember_night
local comet = GameData.eventById.comet_night
for _, luck in { 1, 2, 3 } do
	local p = Odds.tier(T, luck, ember)
	check("Ember Night lifts Legendary+ by exactly x6 at luck " .. luck, near(p[4] / T[4].odds / luck, 6) and near(p[8] / T[8].odds / luck, 6) and near(sum(p), 1) and near(p[3] / T[3].odds / luck, 1))
	p = Odds.tier(T, luck, comet)
	check("Comet Night lifts Astral+ by exactly x25 at luck " .. luck, near(p[6] / T[6].odds / luck, 25) and near(sum(p), 1))
end
local huge = Odds.tier(T, 3, { id = "x", tierBoost = 500, minTier = 4 })
check("an absurd boost still sums to 1 with nothing negative", near(sum(huge), 1) and huge[1] >= 0 and huge[2] >= 0)

local v1 = Odds.variant(V, 1, nil)
check("variants sum to 1", near(sum(v1), 1))
check("event variants are 0 outside their event", v1[GameData.variantIndex.rainfed + 1] == 0 and v1[GameData.variantIndex.emberlit + 1] == 0)
check("Abyssal is 1 in 15,000 at luck 1", near(v1[GameData.variantIndex.abyssal + 1], 1 / 15000))
local v2 = Odds.variant(V, 2, GameData.eventById.monsoon)
check("Rainfed only during Monsoon", v2[GameData.variantIndex.rainfed + 1] > 0.15 and near(sum(v2), 1))
local golden = Odds.variant(V, 1, GameData.eventById.golden_hour)
check("Golden Hour makes Gilded about 12x likelier", near(golden[GameData.variantIndex.gilded + 1] / v1[GameData.variantIndex.gilded + 1], 12, 0.01))

-- the dice match the table: 400,000 rolls each
local function sample(chances, n)
	local counts = table.create(#chances, 0)
	math.randomseed(7)
	local rnd = math.random
	for _ = 1, n do local i = Odds.pick(chances, rnd()) counts[i] += 1 end
	local worst = 0
	for i, c in chances do
		local sd = math.sqrt(math.max(1e-12, c * (1 - c) / n))
		worst = math.max(worst, math.abs(counts[i] / n - c) / math.max(sd, 1 / n))
	end
	return worst
end
check("tier rolls match the table", sample(Odds.tier(T, 1.5, ember), 400000) < 4.5)
check("variant rolls match the table", sample(Odds.variant(V, 1.5, GameData.eventById.monsoon), 400000) < 4.5)

check("costs: first rebirth 40,000, second 140,000", GameData.rebirthCost(0) == 40000 and GameData.rebirthCost(1) == 140000, GameData.rebirthCost(0) .. " " .. GameData.rebirthCost(1))
check("Gilded Coconut is 1 in " .. GameData.oneIn("coconut", GameData.variantIndex.gilded), GameData.oneIn("coconut", GameData.variantIndex.gilded) == math.round(150 / T[1].odds))
local seen = {}
local dup = false
for _, pl in GameData.PLANTS do if seen[pl.value] then dup = true end seen[pl.value] = true end
check("no two plants earn the same", not dup)
print(fails == 0 and "ALL PASSED" or (fails .. " FAILED"))

-- number formatting
do
	local GD = require("../src/Shared/GameData")
	local cases = { {0,"0"}, {999,"999"}, {1000,"1,000"}, {140000,"140,000"}, {1234567,"1,234,567"}, {3112464960,"3,112,464,960"}, {1e15,"1,000,000,000,000,000"}, {12.9,"12"} }
	for _, c in cases do
		assert(GD.commas(c[1]) == c[2], "commas(" .. c[1] .. ") gave " .. GD.commas(c[1]))
	end
	print("commas: " .. #cases .. " cases ok")
end

-- index titles and tier sets
do
	local GD = require("../src/Shared/GameData")
	assert(GD.titleFor(0) == "Newcomer" and GD.titleFor(2) == "Newcomer" and GD.titleFor(3) == "Forager" and GD.titleFor(24) == "Legend of the Island")
	local found = {}
	assert(GD.tierSets(found) == 0 and GD.incomeMult(0, found) == 1)
	found.coconut, found.wild_banana = true, true
	assert(GD.tierSets(found) == 0 and GD.foundCount(found) == 2)
	found.fiddlehead = true
	assert(GD.tierSets(found) == 1)
	assert(math.abs(GD.incomeMult(2, found) - 2 * 1.05) < 1e-9)
	for _, p in GD.PLANTS do found[p.id] = true end
	assert(GD.tierSets(found) == 8 and GD.foundCount(found) == 24)
	found.not_a_plant = true
	assert(GD.foundCount(found) == 24)
	print("index: titles, sets and income multiplier ok")
end

-- seven-day visit rewards
do
	local GD = require("../src/Shared/GameData")
	local function eq(a, b, c, d, what) assert(a == c and b == d, what .. ": got " .. tostring(a) .. ", " .. tostring(b)) end
	local d, can = GD.dailyNext(0, 0, 20000) eq(d, can, 1, true, "first ever visit")
	d, can = GD.dailyNext(1, 20000, 20000) eq(d, can, 1, false, "same day again")
	d, can = GD.dailyNext(1, 20000, 20001) eq(d, can, 2, true, "next day")
	d, can = GD.dailyNext(3, 20000, 20002) eq(d, can, 1, true, "missed a day")
	d, can = GD.dailyNext(7, 20000, 20001) eq(d, can, 1, true, "after day 7 the run starts again")
	d, can = GD.dailyNext(7, 20000, 20000) eq(d, can, 7, false, "day 7 claimed today")
	d, can = GD.dailyNext(2, 20005, 20001) eq(d, can, 2, false, "clock went backwards")
	assert(GD.dailyCoins(1, 0) == 300 and GD.dailyCoins(1, 100) == 12000 and GD.dailyCoins(6, 2) == 4000 and GD.dailyCoins(6, 10) == 7200)
	local plants = 0
	for _, r in GD.DAILY do if r.tier then plants += 1 assert(GD.variantIndex[r.variant] and GD.plantsByTier[r.tier]) end end
	assert(#GD.DAILY == 7 and plants == 3)
	print("daily: 7 cases, coin amounts and plant days ok")
end

-- events
do
	local counts, twice, orders = {}, 0, {}
	for cycle = 40000, 40099 do
		local mine, text = {}, ""
		for k = 0, 10 do
			local slot = cycle * 11 + k
			local e = GameData.eventOfSlot(slot)
			mine[e.id] = (mine[e.id] or 0) + 1
			text = text .. e.id:sub(1, 1)
			if k > 0 and GameData.eventOfSlot(slot - 1) == e then twice += 1 end
		end
		orders[text] = true
		for _, e in GameData.EVENTS do if mine[e.id] ~= e.weight then counts.bad = true end end
	end
	local n = 0 for _ in orders do n += 1 end
	check("every 11 slots hold each event as often as its weight", not counts.bad)
	check("no event twice in a row inside a cycle", twice == 0)
	check("the order changes from cycle to cycle", n > 60, n .. " different of 100")
	local t = 1800 * 1000000
	local now, ends, nextUp, nextAt = GameData.eventAt(t + 599)
	check("an event runs for ten minutes from :00 and :30", now == GameData.eventOfSlot(1000000) and ends == t + 600 and nextAt == t + 1800 and nextUp == GameData.eventOfSlot(1000001) and GameData.eventAt(t + 600) == nil)
	for _, e in GameData.EVENTS do
		for _, v in GameData.VARIANTS do if v.event == e.id then assert(e.text:find(v.name) and e.text:find("1 in " .. v.oneIn) and e.text:find("x" .. v.mult), e.id .. " text does not match " .. v.name) end end
		if e.tierBoost then assert(e.text:find(e.tierBoost .. " times") and e.text:find(GameData.TIERS[e.minTier].name)) end
		if e.variantBoost then assert(e.text:find(e.variantBoost.gilded .. " times")) end
		if e.luck then assert(e.text:find("Luck x" .. e.luck)) end
		if e.income then assert(e.text:find("earn x" .. e.income)) end
	end
	check("the words on screen match the numbers", true)
end
-- animals
do
	local GD = require("../src/Shared/GameData")
	local lives = {}
	for _, zone in GD.ZONES do
		if zone.animalOdds then
			local sum = 0
			for t, o in zone.animalOdds do sum += o if o > 0 then lives[t] = true end end
			assert(math.abs(sum - 1) < 1e-9 and #zone.animalOdds == #GD.TIERS, zone.id .. " animal odds sum " .. sum)
		end
	end
	for t = 1, #GD.TIERS do assert(lives[t], "no ring has animals of tier " .. t) end
	assert(#GD.ANIMALS == 20 and GD.homesOf(1) == "Jungle, Deep Jungle" and GD.homesOf(8) == "Lost Lands", GD.homesOf(1))
	local seen, top = {}, 0
	for t = 1, 8 do
		assert(#GD.animalsByTier[t] > 0, "empty tier " .. t)
		local best = 0
		for _, a in GD.animalsByTier[t] do
			assert(not seen[a.value], "same value twice: " .. a.id) seen[a.value] = true
			assert(a.value > top, a.id .. " earns no more than a lower tier")
			best = math.max(best, a.value)
			assert(a.mood == "flee" or (a.dmg > 0 and a.range and a.wind), a.id .. " cannot fight")
		end
		top = best
	end
	local pen = {}
	assert(GD.penSlotFor(pen, 2, "tiger") == "1")
	pen["1"], pen["2"] = "junglefowl", "tiger"
	local slot, out = GD.penSlotFor(pen, 2, "wildboar")
	assert(slot == "1" and out == "junglefowl")
	pen["1"] = "wildboar"
	assert(GD.penSlotFor(pen, 2, "capybara") == nil)
	assert(GD.penValue(pen) == 85 + 860)
	print("animals: 20 species, odds, values and pen rules ok")
end

-- weapons and crates
do
	local GD = require("../src/Shared/GameData")
	local Odds = require("../src/Shared/Odds")
	for _, c in GD.CRATES do
		local sum = 0
		for _, o in c.odds do sum += o end
		assert(#c.odds == 5 and math.abs(sum - 1) < 1e-9, c.id .. " odds sum " .. sum)
		local n, got = 400000, { 0, 0, 0, 0, 0 }
		for _ = 1, n do got[Odds.pick(c.odds, math.random())] += 1 end
		for t = 1, 5 do
			local sd = math.sqrt(math.max(c.odds[t] * (1 - c.odds[t]), 1e-9) / n)
			assert(math.abs(got[t] / n - c.odds[t]) < 5 * sd + 1e-5, c.id .. " tier " .. t .. " came " .. got[t] / n)
		end
	end
	for _, kind in GD.WEAPON_KINDS do
		for t = 0, 4 do
			local top, nxt = GD.weaponStats(kind, t, GD.SHARPEN_MAX), GD.weaponStats(kind, t + 1, 0)
			assert(nxt.power > top.power, kind .. " tier " .. t + 1 .. " is no better than a sharpened " .. t)
		end
	end
	local owned = {}
	assert(GD.bestWeapon(owned) == 0 and GD.bestWeapon(nil) == 0)
	assert(GD.grantWeapon(owned, 1) == "new")
	for i = 1, GD.SHARPEN_MAX do local what, lv = GD.grantWeapon(owned, 1) assert(what == "sharper" and lv == i) end
	assert(GD.grantWeapon(owned, 1) == "refund" and owned["1"] == 10)
	GD.grantWeapon(owned, 3)
	local t, lv = GD.bestWeapon(owned)
	assert(t == 3 and lv == 0)
	print("weapons: crate odds match 400,000 rolls each, tiers and sharpening ok")
end

-- fish
do
	local GD = require("../src/Shared/GameData")
	local sum = 0
	for _, o in GD.FISH_ODDS do sum += o end
	assert(math.abs(sum - 1) < 1e-9 and #GD.FISH == 10, "fish odds sum " .. sum)
	-- the rule for the whole game: nothing in a tier earns the same as anything else in it, and income stays in the tier's order
	for t = 1, 8 do
		local seen = {}
		for _, list in { GD.plantsByTier[t], GD.animalsByTier[t], GD.fishByTier[t] } do
			assert(#list > 0, "nothing of a kind in tier " .. t)
			for _, x in list do assert(not seen[x.value], x.id .. " earns the same as another in its tier") seen[x.value] = true end
		end
	end
	assert(GD.oneIn("arowana") == 13 and GD.oneIn("leviathan") == 10000 and GD.itemValue({ p = "arowana" }) == 62)
	assert(GD.weaponStats("rod", 1, 0).powerText == "6.5% bite chance a second", GD.weaponStats("rod", 1, 0).powerText)
	print("fish: 10 species, odds and values ok")
end
-- the Store: every number in the words is the number in the code
do
	local GD = GameData
	local t = {}
	for _, item in GD.STORE do t[item.key] = item.text assert((item.kind == "pass" or item.kind == "product") and (item.text or item.of) and item.plan > 0) end
	local function has(key, text) check("Store text: " .. key .. " says " .. text, t[key]:find(text, 1, true) ~= nil) end
	has("starter", GD.STARTER.pen .. " more pen slot") has("starter", GD.STARTER.rushes .. " Coin Rushes")
	has("double", "x" .. GD.DOUBLE_MULT) has("vip", "x" .. GD.VIP_MULT) has("auto", GD.AUTO_RANGE .. " studs")
	has("offline", GD.OFFLINE_CAP_PASS / 3600 .. " hours instead of " .. GD.OFFLINE_CAP_SECONDS / 3600)
	has("offline", "1/" .. 1 / GD.OFFLINE_RATE_PASS .. " instead of 1/" .. math.round(1 / GD.OFFLINE_RATE))
	has("travel", "every " .. GD.HOME_COOLDOWN_PASS / 60 .. " minute instead of every " .. GD.HOME_COOLDOWN / 60)
	has("rush", "x" .. GD.RUSH_MULT) has("rush", GD.RUSH_SECONDS / 60 .. " minutes") has("party", "x" .. GD.RUSH_MULT)
	for _, item in GD.STORE do
		if item.rushes then check("label of " .. item.key, item.label == item.rushes .. " rushes") end
		if item.seconds then check("label of " .. item.key, item.label == (if item.seconds >= 3600 then item.seconds / 3600 .. " hour" else item.seconds / 60 .. " min")) end
		if item.more then
			local big = GD.storeByKey[item.more]
			local times = (big.rushes or big.seconds) / (item.rushes or item.seconds)
			local off = 1 - big.plan / (item.plan * times)
			check("the bigger " .. item.key .. " is 20 to 30% cheaper", big.of == item.key and off >= 0.2 and off <= 0.3, math.floor(off * 100 + 0.5) .. "%")
		end
	end
	has("pen", "up to " .. GD.PEN_BUY_MAX) has("luck", "Luck x" .. GD.SERVER_LUCK_MULT) has("lucky", "Luck x" .. GD.LUCKY_MULT) has("swift", "x" .. GD.SWIFT_MULT) has("luck", GD.storeByKey.luck.seconds / 60 .. " minutes or 1 hour")
	check("passes multiply: both is x2.4, none is x1", near(GD.passMult({ double = true, vip = true }), 2.4) and GD.passMult({}) == 1)
	check("pen slots: 6 to 12", GD.penSlots({}, 0) == 6 and GD.penSlots({ starter = true }, GD.PEN_BUY_MAX) == 12)
	for _, l in { 1, 1.7, 3.3 } do
		for _, e in { false, GD.eventById.monsoon, GD.eventById.comet_night } do
			local a, b = Odds.variant(V, l * 2, e or nil), Odds.tier(T, l * 2, e or nil)
			assert(near(sum(a), 1) and near(sum(b), 1))
		end
	end
end
-- rings, running, selling, the best plan for the beds
do
	local GD = GameData
	check("rings: 0 is the meadow, 215 the jungle, 1,400 the Lost Lands", GD.zoneAt(0) == 1 and GD.zoneAt(214.9) == 1 and GD.zoneAt(215) == 2 and GD.zoneAt(700) == 3 and GD.zoneAt(1400) == 4 and GD.zoneAt(9e9) == 4)
	check("Speed: 22 to 37, faster than everything but what is worth fearing", GD.runSpeed(0) == 22 and GD.runSpeed(GD.SPEED_MAX) == 37)
	local item = { p = "durian", v = GD.variantIndex.gilded } -- 34 x5
	check("a sale pays three minutes of the plant's income", GD.sellPrice(item, 0, {}) == 34 * 5 * 36 and GD.sellPrice(item, 2, {}) == 34 * 5 * 36 * 2)
	local bag = { { p = "coconut" }, { p = "durian" }, { p = "cacao" } }
	local put, off, rest, gain = GD.bestPlan(bag, { ["1"] = { p = "wild_banana" }, ["2"] = { p = "coconut" } }, 3)
	-- three beds, best three of 5, 4, 4, 34, 14: durian, cacao, banana. The planted coconut comes off.
	check("best plan: the better plants go in, the weakest comes out", put[2] ~= nil and put[3] ~= nil and put[1] == nil and #off == 1 and off[1] == "2" and #rest == 1 and rest[1] == 1 and gain == 34 + 14 - 4, tostring(gain))
	put, off, rest, gain = GD.bestPlan({ { p = "coconut" } }, { ["1"] = { p = "coconut" } }, 1)
	check("on a tie nothing moves", next(put) == nil and #off == 0 and #rest == 1 and gain == 0)
	local twice, beds = {}, {}
	math.randomseed(3)
	for _ = 1, 300 do -- never worse, never loses or doubles a plant
		bag, beds = {}, {}
		local n = math.random(1, 12)
		for i = 1, math.random(0, 20) do bag[i] = { p = GD.PLANTS[math.random(#GD.PLANTS)].id, v = if math.random() < 0.3 then math.random(4) else nil } end
		for i = 1, n do if math.random() < 0.6 then beds[tostring(i)] = { p = GD.PLANTS[math.random(#GD.PLANTS)].id } end end
		put, off, rest, gain = GD.bestPlan(bag, beds, n)
		local used = {}
		for _, key in put do assert(not used[key]) used[key] = true assert(tonumber(key) <= n) end
		for _, key in off do assert(beds[key] and used[key], "a bed was emptied and left empty") end
		for key in used do assert(not beds[key] or table.find(off, key), "planted on top of a plant") end
		assert(GD.countOf(put) + #rest == #bag and gain >= 0)
	end
	check("300 random camps: nothing lost, nothing doubled, income never falls", true)
end
-- the guide and the gifts
do
	local GD = GameData
	local fresh = { gathers = 0, beds = {}, luck = 0, rebirth = 0, speed = 0, visited = {}, cratesOpened = 0, pen = {}, fishCaught = 0, found = {} }
	for i, step in GD.GUIDE do assert(not step.done(fresh), step.id .. " is done before it began") assert(step.coins or step.rushes, step.id .. " pays nothing") assert(i > 1 or step.id == "pick") end
	local paid = 0
	for i = 1, GD.GUIDE_FIRST do paid += GD.GUIDE[i].coins or 0 end
	check("the guide pays " .. paid .. " coins up to the first Rebirth: help, not the way there", paid < GD.rebirthCost(0) * 0.12)
	local last = 0
	for _, g in GD.GIFTS do assert(g.minutes > last) last = g.minutes end
	check("gifts: six a day, the last at 45 minutes", #GD.GIFTS == 6 and last == 45 and GD.giftCoins(1, 0) == 200 and GD.giftCoins(1, 100) == 3600)
	check("friends: +10% each, five at most", near(GD.friendMult(0), 1) and near(GD.friendMult(3), 1.3) and near(GD.friendMult(9), 1.5))
	check("the glow grows at 100, 1,000 and so on", GD.auraLevel(99) == 0 and GD.auraLevel(100) == 1 and GD.auraLevel(5e6) == 5)
end
-- short numbers
do
	local GD = GameData
	local cases = { { 0, "0" }, { 999999, "999,999" }, { 1e6, "1.00M" }, { 1234567, "1.23M" }, { 12345678, "12.3M" }, { 123456789, "123M" }, { 999999999, "999M" }, { 1e9, "1.00B" }, { 2.5e12, "2.50T" }, { 7e15, "7.00Qa" } }
	for _, c in cases do assert(GD.short(c[1]) == c[2], "short(" .. c[1] .. ") gave " .. GD.short(c[1])) end
	check("short numbers: " .. #cases .. " cases", true)
end
-- the map: every row in order, every way dry and connected
do
	local Map = require("../src/Shared/MapData")
	local rows, bad = 0, 0
	for line in (Map.map .. "\n"):gmatch("(.-)\n") do
		rows += 1
		local before = -1
		for a, b in line:gmatch("(.)(.)[%d%.]") do
			local x = (string.byte(a) - 48) * 64 + string.byte(b) - 48
			if x <= before or x > Map.COLUMNS then bad += 1 end
			before = x
		end
	end
	check("the map has its " .. Map.ROWS .. " rows, each left to right", bad == 0 and rows == Map.ROWS + 1, rows .. " rows, " .. bad .. " out of order")
	for _, way in { Map.toDeep, Map.toLost } do
		assert(#way % 3 == 0)
		for i = 4, #way, 3 do assert(way[i + 1] > 0.3 and math.sqrt((way[i] - way[i - 3]) ^ 2 + (way[i + 2] - way[i - 1]) ^ 2) < 40, "a gap or water at " .. way[i]) end
	end
	local function d(x, z) return math.sqrt((x - 407.36) ^ 2 + (z - 941.1) ^ 2) end
	check("the lights end inside their rings", d(Map.toDeep[#Map.toDeep - 2], Map.toDeep[#Map.toDeep]) >= 700 and d(Map.toLost[#Map.toLost - 2], Map.toLost[#Map.toLost]) >= 1400)
end
print(if fails == 0 then "ALL PASSED, to the end" else fails .. " FAILED")
