-- Player saves. One key per player ("User_<UserId>"), loaded once on join and held in memory while they play.
-- A lock in the save stops two servers writing the same player at once (rejoining fast, teleports).
-- A player whose save cannot be read is never given a blank one to play on: that would overwrite their real progress.
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameData"))

local DataService = {}

local STORE_NAME = "PlayerData_v1"
local LOCK_SECONDS = 600
local AUTOSAVE_SECONDS = 120

local profiles = {} -- [Player] = data
local leaving = {} -- [Player] = true once their last save has begun
local memoryOnly = false -- Studio without API access: play works, nothing is kept
local store = nil
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)
	if ok then
		store = result
	else
		memoryOnly = true
	end
end

local function newProfile()
	return {
		v = 1,
		coins = 0,
		bag = {}, -- list of { p = plantId, v = variantIndex or nil }
		beds = {}, -- ["1".."12"] = { p, v }  (string keys: a list with gaps does not survive saving)
		bedCount = GameData.BEDS_START,
		luck = 0,
		speed = 0, -- Speed levels; Rebirth keeps them
		rebirth = 0,
		gathers = 0,
		found = {}, -- [plantId] = true
		foundVariants = {}, -- [plantId] = { [variantId] = true }
		bestOneIn = 0,
		bestFind = false, -- { p, v } of the rarest find: the glow a player wears
		auraOff = false,
		musicOff = false,
		sfxOff = false,
		lowGfx = false,
		mouseFree = false, -- mouse look is switched off
		badges = {}, -- [badge key] = true: badges Roblox has given them
		guide = 1, -- the next step of GameData.GUIDE
		deepFind = false, -- they have picked the Legendary plant at the end of the first trail
		introSeen = false,
		visited = {}, -- [zone id] = true
		dropped = false, -- { items, x, y, z, left }: the bag of a player who was knocked out, until they fetch it
		seen = 0, -- os.time() of the last save, for offline income
		playSeconds = 0,
		receipts = {}, -- the last purchase ids already granted, so a repeated receipt never pays twice
		passes = {}, -- [store key] = true: passes owned, as Roblox last told us
		starterGiven = false,
		penBought = 0,
		rushes = 0, -- Coin Rushes in hand
		rushLeft = 0, -- seconds left on the running one
		vipDay = 0, -- the UTC day of the last free VIP Coin Rush
		autoOff = false,
		gildedOff = false,
		charm = 0, -- 3 or 4 once the Lucky Charm is raised
		swift2 = false,
		trail = "", -- the trail being worn
		mainOffers = 0, -- the same for the All-Access card
		offers = 0, -- times the Starter Pack card has been shown
		pen = {}, -- ["1".."6"] = animal id
		foundAnimals = {}, -- [animal id] = true
		kills = 0,
		weapons = { sword = {}, axe = {}, rod = {} }, -- [kind][tier as text] = times sharpened
		cratesOpened = 0,
		treesFelled = 0,
		foundFish = {}, -- [fish id] = true
		fishCaught = 0,
		indexSeen = false,
		giftDay = 0, -- the UTC day the two lines below belong to
		giftSeconds = 0, -- seconds played that day
		giftTaken = 0, -- how many of that day's gifts are taken
		codes = {}, -- [code] = true: codes already used
		groupGift = false, -- the gift for joining the group, once
		dailyDay = 0, -- the last visit reward taken (1..7)
		dailyLast = 0, -- the UTC day number it was taken on
		likes = 0, -- Likes this camp has been given, ever
		likedDay = 0, -- the UTC day the list below belongs to
		liked = {}, -- [UserId as text] = true: camps Liked on that day
	}
end

local function fillMissing(data)
	for key, value in newProfile() do
		if data[key] == nil then
			data[key] = value
		end
	end
	return data
end

local function lockedElsewhere(data): boolean
	local lock = data and data.lock
	return lock ~= nil and lock.job ~= game.JobId and os.time() - lock.t < LOCK_SECONDS
end

local function useMemory(reason: string)
	if not memoryOnly then
		memoryOnly = true
		warn("[DataService] Saving is off for this session (" .. reason .. "). Progress will not be kept.")
	end
end

-- Returns the player's data, or nil if it could not be loaded safely.
function DataService.load(player: Player)
	local key = "User_" .. player.UserId
	if memoryOnly then
		profiles[player] = newProfile()
		return profiles[player]
	end
	for attempt = 1, 4 do
		local busy = false
		local ok, result = pcall(function()
			return store:UpdateAsync(key, function(old)
				if lockedElsewhere(old) then
					busy = true
					return nil -- leave it untouched
				end
				local data = fillMissing(old or newProfile())
				data.lock = { job = game.JobId, t = os.time() }
				return data, { player.UserId }
			end)
		end)
		if not player.Parent then
			return nil
		end
		if ok and result then
			profiles[player] = result
			return result
		elseif not ok and RunService:IsStudio() then
			useMemory(tostring(result))
			profiles[player] = newProfile()
			return profiles[player]
		end
		-- another server is still saving this player, or the service hiccuped: wait and try again
		task.wait(if busy then 5 else 2 * attempt)
	end
	return nil
end

function DataService.get(player: Player)
	return profiles[player]
end

function DataService.all()
	return profiles
end

function DataService.isMemoryOnly(): boolean
	return memoryOnly
end

-- release = true when the player is leaving: the lock is dropped so another server can load them at once.
function DataService.save(player: Player, release: boolean?): boolean
	local data = profiles[player]
	if not data or (leaving[player] and not release) then
		return false
	end
	data.seen = os.time()
	if memoryOnly then
		return true
	end
	local userId = player.UserId
	local written = false
	local ok, err = pcall(function()
		store:UpdateAsync("User_" .. userId, function(old)
			written = not lockedElsewhere(old)
			if not written then
				return nil -- another server owns this save now; never write over it
			end
			data.lock = if release then nil else { job = game.JobId, t = os.time() }
			return data, { userId }
		end)
	end)
	if not ok then
		warn("[DataService] save failed for " .. userId .. ": " .. tostring(err))
	end
	return ok and written
end

function DataService.release(player: Player)
	leaving[player] = true
	DataService.save(player, true)
	profiles[player] = nil
	leaving[player] = nil
end

task.spawn(function()
	while true do
		task.wait(AUTOSAVE_SECONDS)
		for player in profiles do
			task.spawn(DataService.save, player, false)
			task.wait(0.5) -- spread the writes
		end
	end
end)

game:BindToClose(function()
	local waiting = 0
	for player in profiles do
		waiting += 1
		task.spawn(function()
			DataService.save(player, true)
			waiting -= 1
		end)
	end
	local deadline = os.clock() + 25
	while waiting > 0 and os.clock() < deadline do
		task.wait(0.1)
	end
end)

return DataService
