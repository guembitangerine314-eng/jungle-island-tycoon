-- The odds maths, kept free of game state so it can be unit tested and shown to players exactly as rolled.
-- Roblox requires paid luck boosts to show real numbers before purchase: the store reads these same functions.
local Odds = {}

Odds.TIER_LUCK_CAP = 3 -- plant tiers stop improving past x3 luck
Odds.VARIANT_CAP = 0.5 -- no single variant can pass 50%

-- Chance of each tier for a plant growing back.
-- Every tier above the first is multiplied by luck; an event multiplies its own tiers again (event.tierBoost from event.minTier up).
-- The first tier gives way. If that is not enough, the tiers the event does not lift give way next,
-- so an event's stated multiplier is always the real one.
function Odds.tier(tiers, luck: number, event)
	luck = math.clamp(luck, 0, Odds.TIER_LUCK_CAP)
	local p = table.create(#tiers, 0)
	local lifted, rest = 0, 0
	local function isLifted(k: number): boolean
		return event ~= nil and event.tierBoost ~= nil and k >= event.minTier
	end
	for k = 2, #tiers do
		p[k] = tiers[k].odds * luck * (if isLifted(k) then event.tierBoost else 1)
		if isLifted(k) then
			lifted += p[k]
		else
			rest += p[k]
		end
	end
	if lifted > 1 then
		for k = 2, #tiers do
			p[k] = if isLifted(k) then p[k] / lifted else 0
		end
		lifted, rest = 1, 0
	elseif lifted + rest > 1 then
		local squeeze = (1 - lifted) / rest
		for k = 2, #tiers do
			if not isLifted(k) then
				p[k] *= squeeze
			end
		end
		rest *= squeeze
	end
	p[1] = math.max(0, 1 - lifted - rest)
	return p
end

-- Chance of each variant on one gather. Index 1 is "no variant", index i + 1 is variants[i].
-- Each variant rolls on its own and the one with the biggest multiplier wins.
function Odds.variant(variants, luck: number, event)
	local order = table.create(#variants)
	for i = 1, #variants do
		order[i] = i
	end
	table.sort(order, function(a, b)
		return variants[a].mult > variants[b].mult
	end)
	local out = table.create(#variants + 1, 0)
	local none = 1
	for _, i in order do
		local variant = variants[i]
		local base: number? = nil
		if variant.event then
			if event and event.id == variant.event then
				base = 1 / variant.oneIn
			end
		else
			local boost = event and event.variantBoost and event.variantBoost[variant.id] or 1
			base = boost / variant.oneIn
		end
		if base then
			local chance = math.min(Odds.VARIANT_CAP, base * luck)
			out[i + 1] = none * chance
			none *= 1 - chance
		end
	end
	out[1] = none
	return out
end

-- Picks an index from a list of chances that add up to 1. u is a random number in [0, 1).
function Odds.pick(chances, u: number): number
	for i = #chances, 2, -1 do
		if u < chances[i] then
			return i
		end
		u -= chances[i]
	end
	return 1
end

return Odds
