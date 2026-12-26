-- Run in Edit mode. Reads the art made in roblox/art (a pack: one JSON line, one line of base64 zstd) and returns
-- { [name] = MeshPart }, each standing where it was modelled: its centre is kept in the attribute "Centre".
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local HttpService = game:GetService("HttpService")

local Import = {}

function Import.read(text: string)
	local cut = assert(text:find("\n"), "not a pack")
	local head = HttpService:JSONDecode(text:sub(1, cut - 1))
	local zipped = EncodingService:Base64Decode(buffer.fromstring((text:sub(cut + 1):gsub("%s", ""))))
	return head, EncodingService:DecompressBuffer(zipped, Enum.CompressionAlgorithm.Zstd)
end

-- one shape out of the pack as an EditableMesh, centred on the origin
function Import.mesh(raw: buffer, at: number)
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

function Import.part(content: Content, entry): MeshPart
	local part = AssetService:CreateMeshPartAsync(content, { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Automatic })
	part.Name = entry.n
	part.Size = Vector3.new(entry.s[1], entry.s[2], entry.s[3])
	part.Material = Enum.Material.SmoothPlastic
	part.Color = Color3.new(1, 1, 1)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part:SetAttribute("Centre", Vector3.new(entry.c[1], entry.c[2], entry.c[3]))
	return part
end

-- every shape of the pack as a part that lives only as long as this Studio session (for looking at before the art is uploaded)
function Import.preview(text: string, only: { [string]: boolean }?)
	local head, raw = Import.read(text)
	local parts = {}
	for i, entry in head.list do
		if not only or only[entry.n] then
			parts[entry.n] = Import.part(Content.fromObject(Import.mesh(raw, entry.o)), entry)
		end
		if i % 10 == 0 then
			task.wait()
		end
	end
	return parts
end

return Import
