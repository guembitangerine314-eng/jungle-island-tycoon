-- Hands out Roblox badges. What each one takes is in GameData.BADGES and is read from the save, so players who did it before a badge
-- existed get it on their next visit. A badge without an id yet is skipped.
local BadgeService = game:GetService("BadgeService")
local RunService = game:GetService("RunService")
local GameData = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("GameData"))

local BadgeKeeper = {}
local asking = {} -- [Player] = { [key] = when it may be tried again }

-- the badges this save has earned, by key
function BadgeKeeper.earned(data): { [string]: boolean }
	local out = {}
	for _, badge in GameData.BADGES do
		if badge.done(data) then
			out[badge.key] = true
		end
	end
	return out
end

function BadgeKeeper.check(player: Player, data)
	if RunService:IsStudio() then
		return -- Roblox gives no badges in Studio
	end
	for _, badge in GameData.BADGES do
		if badge.id > 0 and not data.badges[badge.key] and badge.done(data) then
			local mine = asking[player] or {}
			asking[player] = mine
			if os.clock() >= (mine[badge.key] or 0) then
				mine[badge.key] = os.clock() + 60 -- a failed try is repeated a minute later
				task.spawn(function()
					local ok = pcall(function()
						if not BadgeService:UserHasBadgeAsync(player.UserId, badge.id) then
							if not BadgeService:AwardBadgeAsync(player.UserId, badge.id) then
								error("not awarded")
							end
						end
					end)
					if ok then
						data.badges[badge.key] = true
					end
				end)
			end
		end
	end
end

function BadgeKeeper.forget(player: Player)
	asking[player] = nil
end

return BadgeKeeper
