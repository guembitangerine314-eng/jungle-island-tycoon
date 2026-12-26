-- Where every tree, bush and rock of the island stands. The server only keeps the numbers (to fell trees);
-- each player's device draws them (Client/Forest). Nothing of the forest is sent over the network.
local EncodingService = game:GetService("EncodingService")
local data = require(script.Parent:WaitForChild("ForestData"))

local Forest = { CELL = 96, HALF = 2304 }
Forest.KINDS = { "CanopyTree", "EmergentTree", "UnderstoryTree", "Palm", "Bamboo", "Acacia", "Mangrove", "Bush", "Pine", "Boulder" }

local loaded = nil
-- lists side by side: loaded.kind[i], .x[i], .y[i], .z[i], .turn[i] (radians), .scale[i]
function Forest.load()
	if loaded then
		return loaded
	end
	local raw = EncodingService:DecompressBuffer(EncodingService:Base64Decode(buffer.fromstring(data.data)), Enum.CompressionAlgorithm.Zstd)
	local n = data.count
	local f = { count = n, kind = table.create(n), x = table.create(n), y = table.create(n), z = table.create(n), turn = table.create(n), scale = table.create(n) }
	for i = 1, n do
		local o = (i - 1) * 9
		f.kind[i] = Forest.KINDS[buffer.readu8(raw, o) + 1]
		f.x[i] = buffer.readi16(raw, o + 1) / 14
		f.z[i] = buffer.readi16(raw, o + 3) / 14
		f.y[i] = buffer.readi16(raw, o + 5) / 32
		f.turn[i] = buffer.readu8(raw, o + 7) / 256 * math.pi * 2
		f.scale[i] = buffer.readu8(raw, o + 8) / 255 * 2 + 0.4
	end
	loaded = f
	return f
end

function Forest.key(x: number, z: number): number
	return math.floor((x + Forest.HALF) / Forest.CELL) * 64 + math.floor((z + Forest.HALF) / Forest.CELL)
end

return Forest
