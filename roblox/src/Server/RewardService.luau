-- Playtime gifts (six a day) and codes. What each gift holds is in GameData.GIFTS; the codes are only here, on the server.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameData"))

local RewardService = {}

-- Give these out on YouTube, Instagram and the game page. `till`: unix seconds after which a code stops working (nil = never).
-- Codes only ever hold Coin Rushes and coins, never anything random.
local CODES = {
	JUNGLE = { rushes = 1 },
	RELEASE = { rushes = 2, coins = 1000 },
}

local function today(): number
	return math.floor(os.time() / 86400)
end

local function freshDay(data)
	if data.giftDay ~= today() then
		data.giftDay = today()
		data.giftSeconds = 0
		data.giftTaken = 0
	end
end

-- time played today
function RewardService.tick(data, seconds: number)
	freshDay(data)
	data.giftSeconds += seconds
end

-- what the Rewards panel shows. `income`: the camp's ordinary income per tick
function RewardService.state(data, income: number)
	freshDay(data)
	local gifts = {}
	for i, gift in GameData.GIFTS do
		gifts[i] = {
			coins = if gift.income then GameData.giftCoins(i, income) else nil,
			rushes = gift.rushes,
			text = if gift.tier then GameData.VARIANTS[GameData.variantIndex[gift.variant]].name .. " " .. GameData.TIERS[gift.tier].name .. " plant" else nil,
			taken = i <= data.giftTaken,
			wait = math.max(0, gift.minutes * 60 - data.giftSeconds),
		}
	end
	return gifts
end

-- the next gift in line, if its time has come. Returns the gift, or nil and why not.
function RewardService.take(data): (any, string?)
	freshDay(data)
	local index = data.giftTaken + 1
	local gift = GameData.GIFTS[index]
	if not gift then
		return nil, "That was the last gift for today. Come back tomorrow for six more."
	end
	if data.giftSeconds < gift.minutes * 60 then
		return nil, "This gift opens after " .. gift.minutes .. " minutes of play today."
	end
	if gift.tier and #data.bag >= GameData.BAG_MAX then
		return nil, "Your bag is full. Plant or sell something first, then take the gift."
	end
	data.giftTaken = index
	return gift, nil
end

function RewardService.redeem(data, text): (any, string?)
	if type(text) ~= "string" or #text > 30 then
		return nil, "That code does not exist."
	end
	local key = text:upper():gsub("%s", "")
	local code = CODES[key]
	if not code then
		return nil, "That code does not exist."
	end
	if data.codes[key] then
		return nil, "You have used this code already."
	end
	if code.till and os.time() > code.till then
		return nil, "This code has run out."
	end
	data.codes[key] = true
	return code, nil
end

return RewardService
