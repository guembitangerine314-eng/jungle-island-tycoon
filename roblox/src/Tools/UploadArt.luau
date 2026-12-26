-- Run in Edit mode, in the published place, once the user has allowed uploading: turns the art pack into real mesh assets owned by
-- the game's owner and puts them in ReplicatedStorage.Meshes. Safe to run again: shapes that have not changed are kept, so an
-- update only uploads what is new. Progress: ServerStorage attribute "Upload". Returns a line about what it did.
local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Builder = require(game:GetService("ServerScriptService").Server.MeshBuilder:Clone())
local limit = ... -- how many at most this time (for a first try); nil = all

local pack = assert(ServerStorage:FindFirstChild("MeshPack"), "no art pack: run Install first")
local pieces = {}
for i = 1, #pack:GetChildren() do
	table.insert(pieces, require(pack:FindFirstChild("Pack" .. i)))
end
local text = table.concat(pieces)
local head, raw = Builder.read(text)
local folder = ReplicatedStorage:FindFirstChild("Meshes")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "Meshes"
	folder.Parent = ReplicatedStorage
end

local wanted, queue = {}, {}
for _, entry in head.list do
	wanted[entry.n] = true
	local have = folder:FindFirstChild(entry.n)
	if not have or have:GetAttribute("Key") ~= entry.k then
		table.insert(queue, entry)
	end
end
for _, part in folder:GetChildren() do
	if not wanted[part.Name] then
		part:Destroy()
	end
end
local total, done, failed, stopped = #queue, 0, {}, nil
local function upload(entry): boolean
	local mesh = Builder.mesh(raw, entry.o)
	for try = 1, 8 do
		local ok, result = pcall(function()
			return AssetService:CreatePlatformContentAsync(mesh, Enum.AssetType.Mesh, { Name = "Jungle " .. entry.n })
		end)
		if ok and typeof(result) == "Content" then
			local part = Builder.part(result, entry)
			part:SetAttribute("Key", entry.k)
			local old = folder:FindFirstChild(entry.n)
			if old then
				old:Destroy()
			end
			part.Parent = folder
			mesh:Destroy()
			return true
		end
		local code = if type(result) == "table" then tostring(result.Code) else tostring(result)
		if code:find("RateLimited") then
			task.wait((type(result) == "table" and tonumber(result.RetryAfter) or 10) + math.random())
		elseif code:find("NotAllowed") then
			stopped = "not allowed: the owner has to allow uploading assets first" -- never tried another way round
			break
		else
			task.wait(2 * try)
			if try == 8 then
				failed[entry.n] = code
			end
		end
	end
	mesh:Destroy()
	return false
end
local nextOne = 0
local busy = 0
for _ = 1, 4 do
	busy += 1
	task.spawn(function()
		while nextOne < #queue and not stopped and not (limit and done >= limit) do
			nextOne += 1
			if upload(queue[nextOne]) then
				done += 1
			end
			ServerStorage:SetAttribute("Upload", done .. " of " .. total)
		end
		busy -= 1
	end)
end
while busy > 0 do
	task.wait(0.2)
end
local complete = #folder:GetChildren() == #head.list and not stopped and next(failed) == nil
if complete then
	folder:SetAttribute("Count", #head.list)
	folder:SetAttribute("Pack", #text) -- Install sees that this pack is already uploaded
	pack:Destroy()
end
local bad = {}
for name, why in failed do
	table.insert(bad, name .. " (" .. why .. ")")
end
return ("uploaded %d of %d%s%s%s"):format(done, total, if complete then ", complete" else "", if stopped then "; stopped, " .. stopped else "", if #bad > 0 then "; failed: " .. table.concat(bad, ", ") else "")
