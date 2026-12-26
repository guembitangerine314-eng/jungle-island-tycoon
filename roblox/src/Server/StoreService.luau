-- Everything bought with Robux is checked and handed out here.
-- Products: Roblox sends a receipt, possibly more than once and possibly days later. The purchase id is written into the player's
-- save together with what was bought, and Roblox is told "granted" only after that save has gone through.
-- Passes: ownership is asked from Roblox when a player joins and after a purchase. The client's word is never taken for it.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GameData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameData"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local Track = require(script.Parent:WaitForChild("Track"))

local StoreService = {}
local RECEIPTS_KEPT = 200
local restricted = {} -- [Player] = true: paid odds are not allowed for them. Unknown counts as restricted.
local hooks
local giftFor = {} -- [Player] = the UserId their next gift is for

local byProduct, byPass = {}, {}
for _, item in GameData.STORE do
	if item.id > 0 then
		(if item.kind == "product" then byProduct else byPass)[item.id] = item
	end
end

function StoreService.isRestricted(player: Player): boolean
	return restricted[player] ~= false
end

local function giveStarter(data)
	if data.passes.starter and not data.starterGiven then
		data.starterGiven = true
		data.rushes += GameData.STARTER.rushes
	end
end

-- the All-Access Pass is every pass it includes
local function unpackPasses(data)
	for _, item in GameData.STORE do
		if item.includes and data.passes[item.key] then
			for _, key in item.includes do
				data.passes[key] = true
			end
		end
	end
end

-- hands over one product. Never waits: it runs between reading a receipt and saving it.
local function grant(player: Player, data, item)
	if item.key == "gift" then
		-- bought for someone else; if that player has gone, the buyer keeps it
		local friend = giftFor[player] and Players:GetPlayerByUserId(giftFor[player])
		local theirs = friend and friend ~= player and DataService.get(friend)
		giftFor[player] = nil
		if friend and theirs then
			theirs.rushes += item.rushes
			hooks.say(friend, player.DisplayName .. " gave you " .. item.rushes .. " Coin Rushes! Start one from the Store.", "good")
			hooks.say(player, "Your gift is with " .. friend.DisplayName .. ". Thank you!", "good")
			hooks.changed(friend, theirs)
			task.spawn(DataService.save, friend)
		else
			data.rushes += item.rushes
			hooks.say(player, "They have left, so the " .. item.rushes .. " Coin Rushes are yours.", "good")
		end
	elseif item.charm then
		data.charm = math.max(data.charm, item.charm)
		hooks.say(player, "Your Lucky Charm is now x" .. data.charm .. ", for good.", "good")
	elseif item.key == "swift2" then
		data.swift2 = true
		hooks.say(player, "Your Swift Boots are now x" .. GameData.SWIFT2_MULT .. ", for good.", "good")
	elseif item.set then
		for _, kind in GameData.WEAPON_KINDS do
			GameData.grantWeapon(data.weapons[kind], item.set)
		end
		hooks.say(player, "The " .. item.name .. " is yours: sword, axe and rod.", "good")
		hooks.weapons(player)
	elseif item.key == "pen" then
		if data.penBought < GameData.PEN_BUY_MAX then
			data.penBought += 1
			hooks.say(player, "Your pen has room for " .. GameData.penSlots(data.passes, data.penBought) .. " animals now.", "good")
		else
			-- two purchases crossed at the limit: nobody pays for nothing
			data.rushes += 3
			hooks.say(player, "Your pen cannot get any bigger, so you get 3 Coin Rushes instead.", "good")
		end
	elseif item.key == "luck" or item.of == "luck" then
		hooks.serverLuck(player, item.seconds)
	elseif item.key == "party" or item.of == "party" then
		hooks.partyRush(player, item.seconds)
	elseif item.rushes then
		data.rushes += item.rushes
		hooks.say(player, item.rushes .. " Coin Rushes are yours. Start one from the Store when you want.", "good")
	else
		error("no way to grant " .. item.key)
	end
end

local function handle(userId: number, item, purchaseId: string): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(userId)
	local data = player and DataService.get(player)
	if not player or not data or not item then
		return Enum.ProductPurchaseDecision.NotProcessedYet -- they left, or are still loading: Roblox asks again
	end
	if not table.find(data.receipts, purchaseId) then
		local ok, err = pcall(grant, player, data, item)
		if not ok then
			warn("[StoreService] " .. item.key .. ": " .. tostring(err))
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		table.insert(data.receipts, purchaseId)
		Track.event(player, "Bought_" .. item.key)
		while #data.receipts > RECEIPTS_KEPT do
			table.remove(data.receipts, 1)
		end
		hooks.changed(player, data)
	end
	if not DataService.save(player) then
		return Enum.ProductPurchaseDecision.NotProcessedYet -- it is in their hands but not on disk: asked again, not paid out again
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

local function passOwned(player: Player, data, item)
	if data.passes[item.key] then
		return
	end
	data.passes[item.key] = true
	unpackPasses(data)
	giveStarter(data)
	Track.event(player, "Bought_" .. item.key)
	hooks.say(player, item.name .. " is yours. Thank you for supporting the island.", "good")
	hooks.changed(player, data)
	DataService.save(player)
end

local function owns(player: Player, item, tries: number): boolean?
	for i = 1, tries do
		local ok, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(player.UserId, item.id)
		end)
		if ok then
			return result
		end
		task.wait(i)
	end
	return nil -- Roblox did not answer: keep what the save says
end

function StoreService.load(player: Player, data)
	local ok, policy = pcall(function()
		return PolicyService:GetPolicyInfoForPlayerAsync(player)
	end)
	restricted[player] = not ok or policy.ArePaidRandomItemsRestricted == true
	for _, item in GameData.STORE do
		if item.kind == "pass" and item.id > 0 then
			local has = owns(player, item, 3)
			if has ~= nil then
				data.passes[item.key] = if has then true else nil
			end
		end
	end
	unpackPasses(data) -- after the loop: it clears passes not bought on their own
	giveStarter(data)
	if player.Parent and DataService.get(player) == data then
		hooks.changed(player, data)
	end
end

function StoreService.forget(player: Player)
	restricted[player] = nil
	giftFor[player] = nil
end

-- the free Coin Rush VIPs get on each day they play
function StoreService.daily(player: Player, data)
	local today = math.floor(os.time() / 86400)
	if data.passes.vip and data.vipDay ~= today then
		data.vipDay = today
		data.rushes += 1
		hooks.say(player, "VIP: here is today's free Coin Rush. Start it from the Store.", "good")
	end
end

function StoreService.buy(player: Player, data, key, friendId)
	local item = type(key) == "string" and GameData.storeByKey[key]
	if not item then
		return
	end
	if item.kind == "pass" and data.passes[key] then
		return
	end
	-- upgrades are only sold to those they do something for
	if (item.charm and (not data.passes.lucky or math.max(2, data.charm) ~= item.charm - 1)) or (item.key == "swift2" and (not data.passes.swift or data.swift2)) then
		return
	end
	if item.set and GameData.hasSet(data.weapons, item.set) then
		return
	end
	if item.key == "gift" then
		local friend = type(friendId) == "number" and Players:GetPlayerByUserId(friendId)
		if not friend or friend == player or not DataService.get(friend) then
			return
		end
		giftFor[player] = friendId
	end
	if item.includes then
		local all = true
		for _, one in item.includes do
			all = all and data.passes[one] == true
		end
		if all then
			return -- nothing left in it for them
		end
	end
	if key == "pen" and data.penBought >= GameData.PEN_BUY_MAX then
		hooks.say(player, "Your pen is as big as it gets.")
		return
	end
	if item.random and StoreService.isRestricted(player) then
		hooks.say(player, "This item is not available for your account or region.", "bad")
		return
	end
	Track.event(player, "Asked_" .. item.key)
	if item.id == 0 then
		if RunService:IsStudio() then
			-- nothing is charged: a made-up purchase that goes the same way as a real one
			if item.kind == "pass" then
				passOwned(player, data, item)
			else
				handle(player.UserId, item, "studio-" .. game:GetService("HttpService"):GenerateGUID(false))
			end
		else
			hooks.say(player, item.name .. " is not on sale yet.")
		end
		return
	end
	if item.kind == "pass" then
		MarketplaceService:PromptGamePassPurchase(player, item.id)
	else
		MarketplaceService:PromptProductPurchase(player, item.id)
	end
end

function StoreService.start(callbacks)
	hooks = callbacks
	MarketplaceService.ProcessReceipt = function(receipt)
		return handle(receipt.PlayerId, byProduct[receipt.ProductId], tostring(receipt.PurchaseId))
	end
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		local item = byPass[passId]
		local data = DataService.get(player)
		if not purchased or not item or not data then
			return
		end
		-- this event can be faked by a cheating client, so ask Roblox itself. It can take a few seconds to know.
		for _ = 1, 10 do
			if owns(player, item, 1) then
				if DataService.get(player) == data then
					passOwned(player, data, item)
				end
				return
			end
			task.wait(2)
		end
		hooks.say(player, "Roblox is still confirming your purchase. If " .. item.name .. " is not here in a minute, join again.")
	end)
end

-- Studio only: the same purchase id twice, a full pen, a player who is gone
function StoreService.debugReceipt(player: Player, key: string, purchaseId: string): string
	return handle(if key == "gone" then 1 else player.UserId, GameData.storeByKey[if key == "gone" then "pen" else key], purchaseId).Name
end

return StoreService
