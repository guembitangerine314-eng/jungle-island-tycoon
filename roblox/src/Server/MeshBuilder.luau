--!native
--!optimize 2
-- The art of the game comes out of roblox/art as one pack. Uploaded, it is simply a folder of MeshParts in ReplicatedStorage.Meshes.
-- Until then the server makes that folder itself when it starts, from the pack in ServerStorage.MeshPack.
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Builder = {}

-- a pack is text: one line of JSON (the list), one line of base64 (the shapes, zstd)
function Builder.read(text: string)
	local cut = assert(text:find("\n"), "not a pack")
	local head = HttpService:JSONDecode(text:sub(1, cut - 1))
	local zipped = EncodingService:Base64Decode(buffer.fromstring((text:sub(cut + 1):gsub("%s", ""))))
	return head, EncodingService:DecompressBuffer(zipped, Enum.CompressionAlgorithm.Zstd)
end

-- one shape as an EditableMesh, its middle on the origin
function Builder.mesh(raw: buffer, at: number)
	local nv, nt = buffer.readu16(raw, at), buffer.readu16(raw, at + 2)
	local size = Vector3.new(buffer.readf32(raw, at + 16), buffer.readf32(raw, at + 20), buffer.readf32(raw, at + 24))
	local p, n, c = at + 28, at + 28 + nv * 6, at + 28 + nv * 9
	local f = c + nv * 3
	local positions, normals, colors, alphas = table.create(nv), table.create(nv), table.create(nv), table.create(nv, 1)
	for i = 0, nv - 1 do
		positions[i + 1] = Vector3.new(buffer.readu16(raw, p + i * 6) / 65535 - 0.5, buffer.readu16(raw, p + i * 6 + 2) / 65535 - 0.5, buffer.readu16(raw, p + i * 6 + 4) / 65535 - 0.5) * size
		normals[i + 1] = Vector3.new(buffer.readi8(raw, n + i * 3), buffer.readi8(raw, n + i * 3 + 1), buffer.readi8(raw, n + i * 3 + 2)).Unit
		colors[i + 1] = Color3.fromRGB(buffer.readu8(raw, c + i * 3), buffer.readu8(raw, c + i * 3 + 1), buffer.readu8(raw, c + i * 3 + 2))
	end
	local mesh = AssetService:CreateEditableMesh()
	local v = mesh:BatchAdd(Enum.MeshAttribute.Vertex, positions)
	local nn = mesh:BatchAdd(Enum.MeshAttribute.Normal, normals)
	local cc = mesh:BatchAdd(Enum.MeshAttribute.Color, colors, alphas)
	local faces, faceNormals, faceColors = table.create(nt), table.create(nt), table.create(nt)
	for i = 0, nt - 1 do
		local a, b, d = buffer.readu16(raw, f + i * 6) + 1, buffer.readu16(raw, f + i * 6 + 2) + 1, buffer.readu16(raw, f + i * 6 + 4) + 1
		faces[i + 1], faceNormals[i + 1], faceColors[i + 1] = { v[a], v[b], v[d] }, { nn[a], nn[b], nn[d] }, { cc[a], cc[b], cc[d] }
	end
	local ids = mesh:BatchAdd(Enum.MeshAttribute.Face, faces)
	mesh:BatchSetFaceAttributes(ids, faceNormals)
	mesh:BatchSetFaceAttributes(ids, faceColors)
	return mesh
end

function Builder.part(content: Content, entry): MeshPart
	local part = AssetService:CreateMeshPartAsync(content, { CollisionFidelity = if entry.h then Enum.CollisionFidelity.Hull else Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Automatic })
	part.Name = entry.n
	part.Size = Vector3.new(entry.s[1], entry.s[2], entry.s[3])
	part.Material = Enum.Material[entry.m or "Plaster"]
	part.Color = Color3.new(1, 1, 1)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = entry.t > 60
	part:SetAttribute("Centre", Vector3.new(entry.c[1], entry.c[2], entry.c[3]))
	if entry.h then
		part:SetAttribute("Solid", true)
	end
	return part
end

-- the shapes as parts that live as long as this server
function Builder.temporary(text: string, parent: Instance)
	local head, raw = Builder.read(text)
	local list = head.list
	parent:SetAttribute("Count", #list)
	-- most of the time goes into waiting for the engine, so many are on their way at once
	local taken, busy, slice = 0, 0, os.clock()
	local function work()
		while taken < #list do
			taken += 1
			local entry = list[taken]
			local mesh = Builder.mesh(raw, entry.o)
			local result, content = AssetService:CreateDataModelContentAsync(Content.fromObject(mesh))
			if result == Enum.CreateContentResult.Success then
				Builder.part(content, entry).Parent = parent
				mesh:Destroy()
			else
				warn("shape " .. entry.n .. " not made: " .. tostring(result))
			end
			if os.clock() - slice > 0.05 then
				task.wait()
				slice = os.clock()
			end
		end
		busy -= 1
	end
	for _ = 1, 32 do
		busy += 1
		task.spawn(work)
	end
	while busy > 0 do
		task.wait()
	end
	return #list
end

-- called once when the server starts
function Builder.start()
	local folder = ReplicatedStorage:FindFirstChild("Meshes")
	if folder and #folder:GetChildren() >= (folder:GetAttribute("Count") or math.huge) then
		return -- the uploaded art is in the place
	end
	local pack = game:GetService("ServerStorage"):FindFirstChild("MeshPack")
	assert(pack, "no art: neither ReplicatedStorage.Meshes nor ServerStorage.MeshPack")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Meshes"
		folder.Parent = ReplicatedStorage
	end
	folder:ClearAllChildren()
	local pieces = {}
	for i = 1, #pack:GetChildren() do
		table.insert(pieces, require(pack:FindFirstChild("Pack" .. i)))
	end
	local began = os.clock()
	local count = Builder.temporary(table.concat(pieces), folder)
	print(("[art] %d shapes made on the server in %.1f s; upload them before release"):format(count, os.clock() - began))
end

return Builder
