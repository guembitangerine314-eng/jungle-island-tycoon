-- How fast a steady player gets on, with the rules in GameData: trips out to pick, planting the best, selling the rest,
-- hunting, crates, upgrades, events, gifts and guide rewards. Run: ./luau test/economy_sim.luau
local GD = require("../src/Shared/GameData")
local Odds = require("../src/Shared/Odds")
local RUNS, HOURS = 60, 30
local PICK_S = { 8, 8, 9, 10 } -- seconds from one plant to the next, in each ring
local AWAY = { 0, 200, 800, 1550 } -- studs from camp to where the picking starts

local function run(opt)
	local coins, luck, speed, reb, t = 0, 0, 0, 0, 0
	local bedCount, beds, pen, found, owned, bag = GD.BEDS_START, {}, {}, {}, {}, {}
	local marks, spent, crates = {}, 0, 0
	local clock = 1.8e9 + math.random(0, 1e6)
	local rushLeft, rushes, homeAt, gift = 0, 0, 0, 1
	local nextRex = 0
	local passes = opt.passes or {}
	local stats = { picks = 0, sold = 0, earned = 0, firstTier = {}, ko = 0, zone = { 0, 0, 0, 0 } }
	local function camp()
		local sum = GD.penValue(pen)
		for _, item in beds do sum += GD.itemValue(item) end
		return sum * GD.incomeMult(reb, found) * GD.passMult(passes)
	end
	local base = 0
	local function pass(dt)
		local event = GD.eventAt(clock + t)
		local inc = base * (event and event.income or 1) * (rushLeft > 0 and GD.RUSH_MULT or 1) * GD.friendMult(opt.friends or 0)
		coins += inc * dt / GD.TICK_SECONDS
		stats.earned += inc * dt / GD.TICK_SECONDS
		rushLeft = math.max(0, rushLeft - dt)
		t += dt
		if rushLeft == 0 and rushes > 0 then rushes -= 1 rushLeft = GD.RUSH_SECONDS end
		local g = GD.GIFTS[gift]
		if g and t >= g.minutes * 60 then
			if g.income then coins += GD.giftCoins(gift, base) elseif g.rushes then rushes += g.rushes end
			gift += 1
		end
	end
	local function pick(zone, forceTier, forceVariant)
		local event = GD.eventAt(clock + t)
		local l = (1 + luck / 100) * (1 + GD.REBIRTH_LUCK * reb) * (event and event.luck or 1) * GD.ZONES[zone].luck * (opt.luck or 1)
		local tier = forceTier or Odds.pick(Odds.tier(GD.TIERS, l, event), math.random())
		if not forceTier then tier = math.max(tier, Odds.pick(Odds.tier(GD.TIERS, l, event), math.random())) end -- walks to the better of two
		local list = GD.plantsByTier[tier]
		local plant = list[math.random(#list)]
		local v = forceVariant or Odds.pick(Odds.variant(GD.VARIANTS, l, event), math.random()) - 1
		found[plant.id] = true
		stats.firstTier[tier] = stats.firstTier[tier] or t
		stats.picks += 1
		table.insert(bag, { p = plant.id, v = v > 0 and v or nil })
	end
	local function home()
		local put, off, rest = GD.bestPlan(bag, beds, bedCount)
		local left = {}
		for _, i in rest do table.insert(left, bag[i]) end
		for _, key in off do table.insert(left, beds[key]) beds[key] = nil end
		for i, key in put do beds[key] = bag[i] end
		for _, item in left do local c = GD.sellPrice(item, reb, found) coins += c stats.sold += c end
		bag = {}
		base = camp()
	end
	local function spend()
		while true do
			local cost = GD.rebirthCost(reb)
			if reb < GD.REBIRTH_MAX and coins >= cost then
				coins, luck, spent = 0, 0, 0
				reb += 1 marks[reb] = t base = camp()
				if reb == 1 then rushes += 1 end
			else
				local did = false
				local bedCost = GD.BED_COSTS[bedCount - GD.BEDS_START + 1]
				if bedCount < GD.BEDS_MAX and bedCost and coins >= bedCost and bedCost < cost * 0.4 then coins -= bedCost bedCount += 1 did = true end
				if luck < GD.LUCK_MAX and coins >= GD.luckCost(luck) and GD.luckCost(luck) < cost * 0.03 then coins -= GD.luckCost(luck) luck += 1 did = true end
				if speed < GD.SPEED_MAX and coins >= GD.speedCost(speed) and GD.speedCost(speed) < cost * 0.05 then coins -= GD.speedCost(speed) speed += 1 did = true end
				if t > 240 then
					for i = 3, 1, -1 do
						local c = GD.CRATES[i]
						if coins >= c.price and spent + c.price <= cost * 0.3 and GD.bestWeapon(owned) < 5 then
							coins -= c.price crates += 1 spent += c.price
							GD.grantWeapon(owned, Odds.pick(c.odds, math.random()))
							did = true
							break
						end
					end
				end
				if not did then return end
			end
		end
	end
	-- the guided first minute
	pass(15) pick(1, 1, GD.variantIndex.gilded) coins += 50
	pass(8) home() coins += 100
	pass(12) pick(1, 3) coins += 250 pass(8) home() coins += 150
	pass(55) pick(3, 4) coins += 600 pass(8) home() coins += 900 -- the Legendary at the end of the first trail
	local bonus = 2500 -- the rest of the guide's coins, spread over the first trips
	while t < HOURS * 3600 do
		spend()
		local sword = GD.bestWeapon(owned)
		local zone = 2
		if speed >= 2 and t > 200 then zone = 3 end
		if speed >= 9 and sword >= 2 or speed >= 16 then zone = 4 end
		stats.zone[zone] += 1
		local v = GD.runSpeed(speed) * 0.8
		local n = if t < 150 then 5 elseif t < 600 then 14 else 34
		pass(AWAY[zone] / v)
		for _ = 1, n do pass(PICK_S[zone]) pick(zone) end
		-- a hunt on the way, against something it can beat in 25 s of swinging
		if t > 300 then
			local dmg = GD.weaponStats("sword", GD.bestWeapon(owned)).dmg
			for _ = 1, 3 do
				local list = GD.animalsByTier[Odds.pick(GD.ZONES[zone].animalOdds, math.random())]
				local a = list[math.random(#list)]
				if a.hp / dmg * 0.55 <= 25 then
					pass(a.hp / dmg * 0.55 + 14)
					coins += GD.KILL_COINS[a.tier]
					local slot = GD.penSlotFor(pen, GD.penSlots(passes, 0), a.id)
					if slot then pen[slot] = a.id end
					break
				end
			end
		end
		-- the T-Rex that always lives in the Lost Lands: worth it once it falls within 75 s; somebody else has it every third time
		if zone == 4 and t >= nextRex then
			local rex = GD.animalById[GD.BOSS.id]
			local seconds = rex.hp / GD.weaponStats("sword", GD.bestWeapon(owned)).dmg * 0.55
			if seconds <= 75 then
				pass(seconds * 1.3 + 25)
				coins += GD.KILL_COINS[rex.tier]
				stats.rex = (stats.rex or 0) + 1
				local slot = GD.penSlotFor(pen, GD.penSlots(passes, 0), rex.id)
				if slot then pen[slot] = rex.id end
				nextRex = t + GD.BOSS.back * 1.5
			end
		end
		local risk = ({ 0, 0.01, 0.1, 0.2 })[zone] * (if speed >= 16 then 0.5 else 1)
		if math.random() < risk then stats.ko += 1 pass(80) end -- back for the bag
		if t >= homeAt then homeAt = t + (if passes.travel then GD.HOME_COOLDOWN_PASS else GD.HOME_COOLDOWN) pass(3) else pass(AWAY[zone] / v) end
		pass(6)
		home()
		if bonus > 0 then local b = math.min(bonus, 700) coins += b bonus -= b end
	end
	return marks, stats, base, beds
end

local function median(list) table.sort(list) return list[math.ceil(#list / 2)] end
local function clockText(s) return if s < 5400 then ("%.0f min"):format(s / 60) else ("%.1f h"):format(s / 3600) end
math.randomseed(11)
for _, case in {
	{ "no purchases, alone", {} },
	{ "no purchases, two friends on", { friends = 2 } },
	{ "Double Income and VIP", { passes = { double = true, vip = true } } },
} do
	local times, tiers, picks, ko, soldShare = {}, {}, {}, {}, {}
	for _ = 1, RUNS do
		local m, s = run(case[2])
		for r, at in m do times[r] = times[r] or {} table.insert(times[r], at) end
		for tier, at in s.firstTier do tiers[tier] = tiers[tier] or {} table.insert(tiers[tier], at) end
		table.insert(picks, s.picks) table.insert(ko, s.ko) table.insert(soldShare, s.sold / (s.sold + s.earned))
	end
	local line = {}
	for r = 1, GD.REBIRTH_MAX do if times[r] and #times[r] >= RUNS / 2 then table.insert(line, "r" .. r .. " " .. clockText(median(times[r]))) end end
	print(case[1] .. ": " .. table.concat(line, ", "))
	line = {}
	for tier = 3, 8 do if tiers[tier] then table.insert(line, ("%s %s (%d%%)"):format(GD.TIERS[tier].name, clockText(median(tiers[tier])), #tiers[tier] / RUNS * 100)) end end
	print("   first " .. table.concat(line, ", first ") .. ("; %d picks and %d knock-outs in %d h; %.0f%% of coins from selling"):format(median(picks), median(ko), HOURS, median(soldShare) * 100))
end
