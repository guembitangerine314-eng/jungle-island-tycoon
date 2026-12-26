-- Buttons only the game's owner gets: start a jungle event, Server Luck, a Party Rush or a Coin Rush for everyone, on this
-- server or on all of them at once. Meant for live streams and update nights. Who the owner is is checked here, by account
-- number, on every press; a client saying so means nothing.
local MessagingService = game:GetService("MessagingService")
local OwnerService = {}

local OWNERS = { [8726688684] = true }
local TOPIC = "OwnerPress"
local EVENT_SECONDS = 600
local hooks
local lastPress = 0

function OwnerService.isOwner(player: Player): boolean
	return OWNERS[player.UserId] == true
end

local function apply(what: string, who: string)
	local event = what:match("^event:(.+)$")
	if event then
		hooks.event(event, EVENT_SECONDS)
	elseif what == "luck" then
		hooks.luck(who)
	elseif what == "party" then
		hooks.party(who)
	elseif what == "gift" then
		hooks.gift(who)
	end
	hooks.refresh()
end

function OwnerService.press(player: Player, what, everywhere: boolean)
	if not OwnerService.isOwner(player) or type(what) ~= "string" or os.clock() - lastPress < 1 then
		return
	end
	lastPress = os.clock()
	if everywhere then
		local ok, err = pcall(function()
			MessagingService:PublishAsync(TOPIC, { what = what, who = player.DisplayName })
		end)
		if ok then
			hooks.say(player, "Sent to every server.", "good")
			return -- it comes back to this server too
		end
		hooks.say(player, "Could not reach the other servers (" .. tostring(err) .. "). Started here only.", "bad")
	end
	apply(what, player.DisplayName)
end

function OwnerService.start(callbacks)
	hooks = callbacks
	task.spawn(function()
		local ok, err = pcall(function()
			MessagingService:SubscribeAsync(TOPIC, function(message)
				local data = message.Data
				if type(data) == "table" and type(data.what) == "string" then
					apply(data.what, tostring(data.who))
				end
			end)
		end)
		if not ok and not game:GetService("RunService"):IsStudio() then
			warn("[OwnerService] not listening to other servers: " .. tostring(err))
		end
	end)
end

return OwnerService
