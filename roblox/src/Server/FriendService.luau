-- How many of a player's Roblox friends are on this server. Asked once per pair when someone joins.
local Players = game:GetService("Players")

local FriendService = {}
local pairs_ = {} -- [Player] = { [Player] = true }
local onChange

local function areFriends(a: Player, b: Player): boolean
	for try = 1, 3 do
		local ok, result = pcall(function()
			return a:IsFriendsWithAsync(b.UserId)
		end)
		if ok then
			return result == true
		end
		task.wait(try)
	end
	return false
end

local function link(a: Player, b: Player)
	pairs_[a] = pairs_[a] or {}
	pairs_[b] = pairs_[b] or {}
	pairs_[a][b] = true
	pairs_[b][a] = true
	onChange(a)
	onChange(b)
end

function FriendService.count(player: Player): number
	local n = 0
	for _ in pairs_[player] or {} do
		n += 1
	end
	return n
end

function FriendService.joined(player: Player)
	for _, other in Players:GetPlayers() do
		if other ~= player and other.UserId > 0 and player.UserId > 0 then
			task.spawn(function()
				if areFriends(player, other) and player.Parent and other.Parent then
					link(player, other)
				end
			end)
		end
	end
end

function FriendService.left(player: Player)
	for other in pairs_[player] or {} do
		if pairs_[other] then
			pairs_[other][player] = nil
			onChange(other)
		end
	end
	pairs_[player] = nil
end

-- Studio tests: the test players are nobody's friends
function FriendService.debugLink(a: Player, b: Player)
	link(a, b)
end

function FriendService.start(changed)
	onChange = changed
end

return FriendService
