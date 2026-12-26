-- The odds maths, kept free of game state so it can be unit tested and shown to players exactly as rolled.
-- Roblox requires paid luck boosts to show real numbers before purchase: the store reads these same functions.
local Odds = {}

Odds.VARIANT_CAP = 0.5 -- no single variant can pass 50%

-- Chance of each tier for a plant growing back.
-- Every tier above the first is multiplied by luck; an event multiplies its own tiers again (event.tierBoost from event.minTier up).
-- The chances are filled in from the rarest tier down. What luck adds at the top is taken away at the bottom: Common gives way
-- first, then Rare, then Epic. So the multiplier on the rare tiers is always the real one, however lucky a player gets.
function Odds.tier(tiers, luck: number, event)
	luck = math.max(luck, 0)
	local p = table.create(#tiers, 0)
	local left = 1
	for k = #tiers, 2, -1 do
		local boost = if event ~= nil and event.tierBoost ~= nil and k >= event.minTier then event.tierBoost else 1
		p[k] = math.min(left, tiers[k].odds * luck * boost)
		left -= p[k]
	end
	p[1] = math.max(0, left)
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
