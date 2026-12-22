-- The three boards at the hub: highest camp income, most Liked camps, rarest find. Best 10 of everyone who has ever played.
-- Scores go to OrderedDataStores. Without saving (an unpublished place in Studio) the boards show this server's players.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameData"))

local BoardService = {}

local ROWS = 10
local REFRESH_SECONDS = 120
local BOARDS = {
	{ id = "Income", score = "income", store = "Board_Income_v1", show = function(n) return GameData.commas(n) .. " / 5 s" end },
	{ id = "Likes", score = "likes", store = "Board_Likes_v1", show = function(n) return GameData.commas(n) end },
	{ id = "Best", score = "best", store = "Board_Best_v1", show = function(n) return "1 in " .. GameData.commas(n) end },
}
local folder: Instance? = nil
local collect
local memoryOnly
local names = {} -- [userId] = name
local sent = {} -- [store .. userId] = the last score written

local function nameOf(userId: number): string
	local here = Players:GetPlayerByUserId(userId)
	if here then
		names[userId] = here.DisplayName
	end
	if not names[userId] then
		local ok, name = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		if not ok then
			return "Explorer" -- the web lookup failed; asked again next time
		end
		names[userId] = name
	end
	return names[userId]
end

local function draw(board, list: { { userId: number, score: number } }, everyone: boolean)
	local model = folder and folder:FindFirstChild(board.id)
	if not model then
		return
	end
	for _, gui in model.Board:GetChildren() do
		if gui:IsA("SurfaceGui") then
			gui.Scope.Text = if everyone then "All servers" else "This server"
			for i = 1, ROWS do
				local row, entry = gui.Rows["Row" .. i], list[i]
				row.PlayerName.Text = if entry then nameOf(entry.userId) else ""
				row.Score.Text = if entry then board.show(entry.score) else ""
				row.Place.Text = if entry then tostring(i) else ""
			end
		end
	end
end

function BoardService.refresh()
	local mine = collect()
	for _, board in BOARDS do
		local list = {}
		local everyone = false
		if not memoryOnly() then
			local ok, err = pcall(function()
				local store = DataStoreService:GetOrderedDataStore(board.store)
				for player, row in mine do
					local key, score = tostring(player.UserId), math.floor(row[board.score])
					-- the rarest find and Likes only go up; income is whatever it is now
					if score > 0 and sent[board.store .. key] ~= score then
						store:SetAsync(key, score)
						sent[board.store .. key] = score
					end
				end
				for _, entry in store:GetSortedAsync(false, ROWS):GetCurrentPage() do
					table.insert(list, { userId = tonumber(entry.key), score = entry.value })
				end
			end)
			everyone = ok
			if not ok then
				warn("[BoardService] " .. board.id .. ": " .. tostring(err))
				table.clear(list)
			end
		end
		if not everyone then
			for player, row in mine do
				if row[board.score] > 0 then
					table.insert(list, { userId = player.UserId, score = math.floor(row[board.score]) })
				end
			end
			table.sort(list, function(a, b)
				return a.score > b.score
			end)
		end
		draw(board, list, everyone)
	end
end

function BoardService.start(world: Instance, rows, isMemoryOnly)
	folder = world:FindFirstChild("Boards")
	collect, memoryOnly = rows, isMemoryOnly
	if not folder then
		return
	end
	task.spawn(function()
		task.wait(8)
		while true do
			BoardService.refresh()
			-- with nothing saved, this server's own numbers can be shown as often as we like
			task.wait(if memoryOnly() then 15 else REFRESH_SECONDS)
		end
	end)
end

return BoardService
