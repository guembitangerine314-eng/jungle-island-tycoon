-- Run in Edit mode after BuildTrees and BuildSigns. Turns the way of lights into a trodden path: bare earth underfoot, and no tree,
-- bush or root standing in it or in front of a signpost. Safe to run again (what is gone stays gone).
local MapData = require(game:GetService("ReplicatedStorage").Shared.MapData:Clone())
local terrain = workspace.Terrain
local world = workspace:WaitForChild("World")
local FLAT = Vector3.new(1, 0, 1)
local HALF = 5 -- studs of bare earth either side of the middle
local points = {}
for _, way in { MapData.toDeep, MapData.toLost } do
	for i = 1, #way, 3 do
		local p = Vector3.new(way[i], way[i + 1], way[i + 2])
		if #points == 0 or (p - points[#points]).Magnitude > 6 then
			table.insert(points, p)
		end
	end
end
local HUB: Vector3 = world:GetAttribute("Hub")

-- trees off the path and out of the view of the signs
local signs = {}
for _, s in world.Signs:GetChildren() do
	table.insert(signs, s.PrimaryPart)
end
local function blocks(at: Vector3): boolean
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		local ab, ap = (b - a) * FLAT, (at - a) * FLAT
		local t = math.clamp(ap:Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
		if (ap - ab * t).Magnitude < 9 then
			return true
		end
	end
	for _, board in signs do
		local rel = board.CFrame:PointToObjectSpace(Vector3.new(at.X, board.Position.Y, at.Z))
		-- in front: a widening lane 60 studs long; behind: only what touches it
		if (rel.Z < 2 and rel.Z > -60 and math.abs(rel.X) < 11 - rel.Z * 0.12) or (rel.Z >= 2 and rel.Z < 9 and math.abs(rel.X) < 10) then
			return true
		end
	end
	return false
end
local gone = 0
for i, tree in world.Trees:GetChildren() do
	if blocks(tree:GetPivot().Position) then
		tree:Destroy()
		gone += 1
	end
	if i % 1500 == 0 then
		task.wait()
	end
end

-- bare earth, voxel by voxel: only the grassy top layers change, and the edge is a little ragged
local GRASS = { [Enum.Material.LeafyGrass] = true, [Enum.Material.Grass] = true }
local rng = Random.new(5)
local painted = 0
for i = 2, #points do
	local a, b = points[i - 1], points[i]
	local length = ((b - a) * FLAT).Magnitude
	for d = 0, length, 4 do
		local p = a:Lerp(b, d / math.max(length, 1e-6))
		if ((p - HUB) * FLAT).Magnitude > 60 then -- the camps' own ground stays as it is
			local region = Region3.new(p - Vector3.new(8, 14, 8), p + Vector3.new(8, 14, 8)):ExpandToGrid(4)
			local materials, occupancy = terrain:ReadVoxels(region, 4)
			local corner = region.CFrame.Position - region.Size / 2
			local size = materials.Size
			local changed = false
			for x = 1, size.X do
				for z = 1, size.Z do
					local at = Vector3.new(corner.X + (x - 0.5) * 4, 0, corner.Z + (z - 0.5) * 4)
					if ((at - p) * FLAT).Magnitude < HALF + rng:NextNumber(-1, 1) then
						for y = 1, size.Y do
							if GRASS[materials[x][y][z]] then
								materials[x][y][z] = Enum.Material.Ground
								changed = true
								painted += 1
							end
						end
					end
				end
			end
			if changed then
				terrain:WriteVoxels(region, 4, materials, occupancy)
			end
		end
	end
	if i % 8 == 0 then
		task.wait()
	end
end
return "trees removed: " .. gone .. ", voxels painted: " .. painted
