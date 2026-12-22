-- Run in Edit mode. Writes the island from the baked data (roblox/terrain/band_XX.txt) into Roblox Terrain.
-- Returns a function: build(baseUrl, firstBand, lastBand). Each band is 32 rows of 1152 columns, 4 studs per column.
-- One web-prototype unit is one stud, sea level is y = 0.
local HttpService = game:GetService("HttpService")
local terrain = workspace.Terrain

local NC, ROWS, STEP, HALF = 1152, 32, 4, 2304
local FLOOR = -48 -- bottom of the solid ground
local CHUNK = 128 -- columns per write
local OFF, BASE = 35, 90
-- Measured in Studio: a cell filled to fraction f shows its surface at bottom + (f + 0.5) * 4, so heights are written half a cell low.
local SURFACE_BIAS = 2

local MATERIALS = {
	[0] = Enum.Material.Grass,
	Enum.Material.LeafyGrass,
	Enum.Material.Sand,
	Enum.Material.Mud,
	Enum.Material.Ground,
	Enum.Material.Rock,
	Enum.Material.Basalt,
	Enum.Material.CrackedLava,
	Enum.Material.Slate,
	Enum.Material.Limestone,
	Enum.Material.Sandstone,
}
local AIR, WATER, ROCK = Enum.Material.Air, Enum.Material.Water, Enum.Material.Rock

local function writeBand(band: number, data: string): number
	assert(#data == ROWS * NC * 4, "band " .. band .. " has the wrong size: " .. #data)
	local z0 = -HALF + band * ROWS * STEP
	local written = 0
	for i0 = 0, NC - 1, CHUNK do
		-- heights and materials of this chunk, and how tall it has to be
		local heights, mats = table.create(CHUNK * ROWS), table.create(CHUNK * ROWS)
		local top = 0
		for j = 0, ROWS - 1 do
			local o = (j * NC + i0) * 4
			for i = 0, CHUNK - 1 do
				local a, b, m = string.byte(data, o + 1, o + 3)
				local h = ((a - OFF) * BASE + (b - OFF)) / 16 - 64
				local k = i * ROWS + j + 1
				heights[k] = h
				mats[k] = MATERIALS[m - OFF]
				if h > top then
					top = h
				end
				o += 4
			end
		end
		local ny = math.ceil((top - FLOOR) / STEP) + 1
		local materials, occupancy = table.create(CHUNK), table.create(CHUNK)
		for i = 1, CHUNK do
			local mx, ox = table.create(ny), table.create(ny)
			for y = 1, ny do
				mx[y] = table.create(ROWS, AIR)
				ox[y] = table.create(ROWS, 0)
			end
			for j = 1, ROWS do
				local k = (i - 1) * ROWS + j
				local h, mat = heights[k], mats[k]
				for y = 1, ny do
					local bottom = FLOOR + (y - 1) * STEP
					local fill = (h - SURFACE_BIAS - bottom) / STEP
					if fill >= 1 then
						-- the surface material goes two cells deep, rock below that
						mx[y][j] = if h - bottom > 12 then ROCK else mat
						ox[y][j] = 1
					elseif fill > 0.02 then
						mx[y][j] = mat
						ox[y][j] = fill
					elseif bottom < 0 then
						mx[y][j] = WATER
						ox[y][j] = 1
					end
				end
			end
			materials[i], occupancy[i] = mx, ox
		end
		local x0 = -HALF + i0 * STEP
		local region = Region3.new(Vector3.new(x0, FLOOR, z0), Vector3.new(x0 + CHUNK * STEP, FLOOR + ny * STEP, z0 + ROWS * STEP))
		terrain:WriteVoxels(region, STEP, materials, occupancy)
		written += CHUNK * ROWS * ny
		task.wait()
	end
	return written
end

return function(baseUrl: string, firstBand: number, lastBand: number): string
	local total = 0
	for band = firstBand, lastBand do
		local data = HttpService:GetAsync(baseUrl .. string.format("band_%02d.txt", band))
		total += writeBand(band, data)
	end
	return ("bands %d-%d written, %d voxels"):format(firstBand, lastBand, total)
end
