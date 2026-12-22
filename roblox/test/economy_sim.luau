-- How long to each rebirth, with plants, animals, crates and the rules in GameData. One simulated player who plays steadily.
local GD = require("../src/Shared/GameData")
local Odds = require("../src/Shared/Odds")
local RUNS, HOURS = 120, 24
local PLANT_S, HUNT_S = 30, 80 -- seconds per plant picked and planted, and per hunt with the walk back
local USE_ANIMALS = true
local function pickAnimal(dmg)
	-- meets animals by the spawn odds; walks past anything it cannot beat in 25 s of swinging
	for _ = 1, 3 do
		local t = Odds.pick(GD.ANIMAL_ODDS, math.random())
		local list = GD.animalsByTier[t]
		local a = list[math.random(#list)]
		if a.hp / dmg * 0.55 <= 25 then return a end
	end
	return nil
end
local FISH_S = 19 -- a catch, plus the walk to put it on a bed now and then
local EVENTS = true -- half-hour events, joined at a random minute
local function run(animals, fishing)
	local coins, luck, reb, t = 0, 0, 0, 0
	local bedCount, beds, pen, found, owned = GD.BEDS_START, {}, {}, {}, {}
	local marks, nextPlant, nextHunt, crates, spent = {}, 15, 240, 0, 0
	local firstAt = {}
	local clock = 1.8e9 + math.random(0, 1e6)
	local event = nil
	local function income()
		local sum = GD.penValue(pen)
		for _, v in beds do sum += v end
		return sum * GD.incomeMult(reb, found) * (event and event.income or 1)
	end
	while t < HOURS * 3600 do
		t += 5
		event = if EVENTS then (GD.eventAt(clock + t)) else nil
		coins += income()
		if fishing and t >= nextPlant then
			nextPlant = t + FISH_S
			local list = GD.fishByTier[Odds.pick(GD.FISH_ODDS, math.random())]
			local value = list[math.random(#list)].value
			if #beds < bedCount then table.insert(beds, value) else
				local lo = 1 for i, b in beds do if b < beds[lo] then lo = i end end
				if value > beds[lo] then beds[lo] = value end
			end
		elseif t >= nextPlant then
			nextPlant = t + (if event then PLANT_S / 2 else PLANT_S) -- event plants stand on the meadow, close to home
			local l = (1 + luck / 100) * (1 + GD.REBIRTH_LUCK * reb) * (event and event.luck or 1)
			local ti = Odds.pick(Odds.tier(GD.TIERS, l, event), math.random())
			-- a player with a map of 600 plants walks to the better of two
			ti = math.max(ti, Odds.pick(Odds.tier(GD.TIERS, l, event), math.random()))
			local list = GD.plantsByTier[ti]
			local pl = list[math.random(#list)]
			local v = Odds.pick(Odds.variant(GD.VARIANTS, l, event), math.random()) - 1
			local value = GD.itemValue({ p = pl.id, v = v > 0 and v or nil })
			found[pl.id] = true
			if #beds < bedCount then table.insert(beds, value) else
				local lo = 1 for i, b in beds do if b < beds[lo] then lo = i end end
				if value > beds[lo] then beds[lo] = value end
			end
		end
		if animals and t >= nextHunt then
			nextHunt = t + HUNT_S
			local tier, lv = GD.bestWeapon(owned)
			local a = pickAnimal(GD.weaponStats("sword", tier, lv).dmg)
			if a then
				coins += GD.KILL_COINS[a.tier]
				local slot = GD.penSlotFor(pen, GD.PEN_SLOTS, a.id)
				if slot then pen[slot] = a.id end
			end
		end
		-- spending: beds, a few luck levels, crates, then save for the rebirth
		local cost = GD.rebirthCost(reb)
		local bedCost = GD.BED_COSTS[bedCount - GD.BEDS_START + 1]
		if bedCost and bedCount < GD.BEDS_MAX and coins >= bedCost and bedCost < cost * 0.5 then coins -= bedCost bedCount += 1 end
		if coins >= GD.luckCost(luck) and GD.luckCost(luck) < cost * 0.03 and luck < GD.LUCK_MAX then coins -= GD.luckCost(luck) luck += 1 end
		if animals then
			for i = 3, 1, -1 do
				local c = GD.CRATES[i]
				if coins >= c.price and spent + c.price <= cost * 0.3 and GD.bestWeapon(owned) < 5 then
					coins -= c.price crates += 1 spent += c.price
					GD.grantWeapon(owned, Odds.pick(c.odds, math.random()))
					local b = GD.bestWeapon(owned) firstAt[b] = firstAt[b] or t
					break
				end
			end
		end
		if coins >= cost and reb < GD.REBIRTH_MAX then coins, luck, spent = 0, 0, 0 reb += 1 marks[reb] = t end
	end
	return marks, owned, crates, firstAt
end
local FISHING = false
for _, mode in { "plants", "all", "fish" } do
	local animals = mode ~= "plants"
	FISHING = mode == "fish"
	local times, firsts = {}, {}
	local tiers = { [0] = 0, 0, 0, 0, 0, 0 }
	for _ = 1, RUNS do
		local m, owned, _, first = run(animals, FISHING)
		for b, at in first do firsts[b] = firsts[b] or {} table.insert(firsts[b], at) end
		for r, at in m do times[r] = times[r] or {} table.insert(times[r], at) end
		tiers[(GD.bestWeapon(owned))] += 1
	end
	local line = {}
	for r = 1, 12 do
		if times[r] and #times[r] >= RUNS / 2 then table.sort(times[r]) table.insert(line, ("r%d %.0f min (%.0f-%.0f)"):format(r, times[r][math.ceil(RUNS / 2)] / 60, times[r][math.ceil(#times[r] * 0.1)] / 60, times[r][math.ceil(#times[r] * 0.9)] / 60)) end
	end
	print(({ plants = "plants only:", all = "plants, animals and crates:", fish = "fishing instead of plants, animals and crates:" })[mode], table.concat(line, ", "))
	if animals then
		local f = {}
		for b = 1, 5 do if firsts[b] then table.sort(firsts[b]) table.insert(f, ("%s in %d%% of runs, median %.0f min"):format(GD.WEAPON_TIERS[b].name, #firsts[b] / RUNS * 100, firsts[b][math.ceil(#firsts[b] / 2)] / 60)) end end
		print("first sword of each tier: " .. table.concat(f, "; "))
	end
	if animals then print("best sword after " .. HOURS .. " h, tiers 0-5: " .. tiers[0] .. "/" .. table.concat(tiers, "/")) end
end
