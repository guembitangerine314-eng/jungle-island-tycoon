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
for _, luck in { 1, 1.25, 2, 3, 9 } do
	local p = Odds.tier(T, luck, nil)
	check("tiers sum to 1 at luck " .. luck, near(sum(p), 1))
	local L = math.min(3, luck)
	check("every tier above Common is exactly x" .. L, near(p[8] / T[8].odds, L) and near(p[2] / T[2].odds, L))
end
local ember = GameData.eventById.ember_night
local comet = GameData.eventById.comet_night
for _, luck in { 1, 2, 3 } do
	local p = Odds.tier(T, luck, ember)
	check("Ember Night lifts Legendary+ by exactly x6 at luck " .. luck, near(p[4] / T[4].odds / luck, 6) and near(p[8] / T[8].odds / luck, 6) and near(sum(p), 1))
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

check("costs: first rebirth 60,000, second 200,000", GameData.rebirthCost(0) == 60000 and GameData.rebirthCost(1) == 200000, GameData.rebirthCost(0) .. " " .. GameData.rebirthCost(1))
check("Gilded Coconut is 1 in " .. GameData.oneIn("coconut", GameData.variantIndex.gilded), GameData.oneIn("coconut", GameData.variantIndex.gilded) == 215)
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
	local sum = 0
	for _, o in GD.ANIMAL_ODDS do sum += o end
	assert(math.abs(sum - 1) < 1e-9, "animal odds sum " .. sum)
	assert(#GD.ANIMALS == 20 and #GD.ANIMAL_ODDS == #GD.TIERS)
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
	for _, item in GD.STORE do t[item.key] = item.text assert(item.kind == "pass" or item.kind == "product") end
	local function has(key, text) check("Store text: " .. key .. " says " .. text, t[key]:find(text, 1, true) ~= nil) end
	has("starter", GD.STARTER.pen .. " more pen slot") has("starter", GD.STARTER.rushes .. " Coin Rushes")
	has("double", "x" .. GD.DOUBLE_MULT) has("vip", "x" .. GD.VIP_MULT) has("auto", GD.AUTO_RANGE .. " studs")
	has("offline", GD.OFFLINE_CAP_PASS / 3600 .. " hours instead of " .. GD.OFFLINE_CAP_SECONDS / 3600)
	has("pen", "up to " .. GD.PEN_BUY_MAX) has("luck", "Luck x" .. GD.SERVER_LUCK_MULT) has("luck", GD.SERVER_LUCK_SECONDS / 60 .. " minutes")
	check("passes multiply: both is x2.4, none is x1", near(GD.passMult({ double = true, vip = true }), 2.4) and GD.passMult({}) == 1)
	check("pen slots: 6 to 12", GD.penSlots({}, 0) == 6 and GD.penSlots({ starter = true }, GD.PEN_BUY_MAX) == 12)
	for _, l in { 1, 1.7, 3.3 } do
		for _, e in { false, GD.eventById.monsoon, GD.eventById.comet_night } do
			local a, b = Odds.variant(V, l * 2, e or nil), Odds.tier(T, l * 2, e or nil)
			assert(near(sum(a), 1) and near(sum(b), 1))
		end
	end
end
print(if fails == 0 then "ALL PASSED, to the end" else fails .. " FAILED")
