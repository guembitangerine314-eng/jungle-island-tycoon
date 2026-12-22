-- Run in Edit mode after BuildTerrain. Plants the island from roblox/terrain/trees.txt (kind,x,y,z,rotation,scale per line).
-- Every tree is a clone of one of a few hand-shaped templates, so the whole forest is only a handful of shapes for the engine.
local HttpService = game:GetService("HttpService")
local url = ...

local world = workspace:WaitForChild("World")
local old = world:FindFirstChild("Trees")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "Trees"
folder.Parent = world

local BARK = Color3.fromRGB(96, 72, 50)
local BARK_PALE = Color3.fromRGB(150, 132, 104)
local LEAVES = { Color3.fromRGB(52, 110, 46), Color3.fromRGB(66, 128, 52), Color3.fromRGB(42, 94, 44), Color3.fromRGB(84, 140, 58) }

local function trunk(model, height, radius, cf, color)
	local p = Instance.new("Part")
	p.Name = "Trunk"
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(height, radius * 2, radius * 2)
	p.CFrame = cf * CFrame.new(0, height / 2, 0) * CFrame.Angles(0, 0, math.rad(90))
	p.Color = color or BARK
	p.Material = Enum.Material.Wood
	p.Anchored = true
	p.CastShadow = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = model
	return p
end
local function blob(model, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = "Leaves"
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.LeafyGrass
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	p.Parent = model
	return p
end
local function model(name)
	local m = Instance.new("Model")
	m.Name = name
	return m
end
local O = CFrame.new()

local templates = {}
-- 0 canopy tree: straight trunk, wide layered crown
do
	local m = model("CanopyTree")
	m.PrimaryPart = trunk(m, 30, 1.7, O)
	blob(m, Vector3.new(26, 11, 26), CFrame.new(0, 31, 0), LEAVES[1])
	blob(m, Vector3.new(17, 9, 18), CFrame.new(6, 36, -3), LEAVES[2])
	blob(m, Vector3.new(15, 8, 15), CFrame.new(-7, 35, 5), LEAVES[3])
	templates[0] = m
end
-- 1 emergent: a giant that stands above the canopy, pale buttressed trunk
do
	local m = model("EmergentTree")
	m.PrimaryPart = trunk(m, 54, 2.6, O, BARK_PALE)
	trunk(m, 9, 1.3, CFrame.new(2.2, 0, 0) * CFrame.Angles(0, 0, math.rad(14)), BARK_PALE)
	trunk(m, 9, 1.3, CFrame.new(-1.4, 0, 1.9) * CFrame.Angles(math.rad(12), 0, math.rad(-10)), BARK_PALE)
	blob(m, Vector3.new(36, 10, 34), CFrame.new(0, 55, 0), LEAVES[3])
	blob(m, Vector3.new(22, 9, 22), CFrame.new(-4, 61, 3), LEAVES[1])
	templates[1] = m
end
-- 2 understory tree
do
	local m = model("UnderstoryTree")
	m.PrimaryPart = trunk(m, 12, 0.8, O)
	blob(m, Vector3.new(12, 8, 12), CFrame.new(0, 14, 0), LEAVES[4])
	blob(m, Vector3.new(8, 6, 8), CFrame.new(3, 17, 2), LEAVES[2])
	templates[2] = m
end
-- 3 palm: leaning trunk, drooping fronds
do
	local m = model("Palm")
	local lean = CFrame.Angles(0, 0, math.rad(-9))
	m.PrimaryPart = trunk(m, 24, 0.75, lean, BARK_PALE)
	local top = lean * CFrame.new(0, 24, 0)
	for i = 0, 5 do
		local f = top * CFrame.Angles(0, math.rad(i * 60 + 10), 0) * CFrame.Angles(0, 0, math.rad(-24)) * CFrame.new(6.5, 0, 0)
		blob(m, Vector3.new(14, 1.1, 4.2), f, LEAVES[(i % 2 == 0) and 2 or 4])
	end
	blob(m, Vector3.new(3, 3, 3), top, Color3.fromRGB(96, 74, 46), Enum.Material.Wood)
	templates[3] = m
end
-- 4 bamboo clump
do
	local m = model("Bamboo")
	local green = Color3.fromRGB(128, 164, 72)
	local stems = { { 0, 0, 30, 0, 0 }, { 1.6, 0.8, 26, 5, 3 }, { -1.2, 1.5, 28, -4, 6 }, { 0.6, -1.7, 22, 3, -7 }, { -1.8, -0.9, 24, -6, -3 } }
	for i, s in stems do
		local cf = CFrame.new(s[1], 0, s[2]) * CFrame.Angles(math.rad(s[5]), 0, math.rad(s[4]))
		local p = trunk(m, s[3], 0.45, cf, green)
		p.Material = Enum.Material.SmoothPlastic
		if i == 1 then
			m.PrimaryPart = p
		end
	end
	blob(m, Vector3.new(11, 9, 11), CFrame.new(0, 25, 0), Color3.fromRGB(110, 156, 62))
	templates[4] = m
end
-- 5 acacia: short trunk, flat umbrella crown
do
	local m = model("Acacia")
	m.PrimaryPart = trunk(m, 13, 1, O)
	blob(m, Vector3.new(28, 5, 26), CFrame.new(0, 15, 0), Color3.fromRGB(112, 140, 58))
	blob(m, Vector3.new(16, 4, 15), CFrame.new(5, 17.5, -2), Color3.fromRGB(126, 150, 64))
	templates[5] = m
end
-- 6 mangrove: stilt roots in the water
do
	local m = model("Mangrove")
	m.PrimaryPart = trunk(m, 11, 0.8, CFrame.new(0, 3, 0))
	for i = 0, 3 do
		trunk(m, 6.5, 0.35, CFrame.Angles(0, math.rad(i * 90 + 20), 0) * CFrame.new(2.6, -1.5, 0) * CFrame.Angles(0, 0, math.rad(34)))
	end
	blob(m, Vector3.new(15, 8, 15), CFrame.new(0, 15, 0), Color3.fromRGB(58, 104, 60))
	templates[6] = m
end
-- 7 bush
do
	local m = model("Bush")
	m.PrimaryPart = blob(m, Vector3.new(8, 5, 8), CFrame.new(0, 1.6, 0), LEAVES[2])
	templates[7] = m
end
-- 8 highland pine: stacked tiers
do
	local m = model("Pine")
	local dark = Color3.fromRGB(40, 84, 58)
	m.PrimaryPart = trunk(m, 22, 0.9, O)
	blob(m, Vector3.new(14, 7, 14), CFrame.new(0, 9, 0), dark)
	blob(m, Vector3.new(10, 7, 10), CFrame.new(0, 15, 0), dark)
	blob(m, Vector3.new(6, 8, 6), CFrame.new(0, 21, 0), Color3.fromRGB(50, 96, 64))
	templates[8] = m
end
-- 9 boulder
do
	local m = model("Boulder")
	local p = blob(m, Vector3.new(9, 6, 8), CFrame.new(0, 1.4, 0) * CFrame.Angles(0.2, 0, 0.15), Color3.fromRGB(120, 114, 104), Enum.Material.Slate)
	p.CanCollide = true
	p.CanQuery = true
	m.PrimaryPart = p
	templates[9] = m
end

-- each template was shaped standing on the origin; make that point its pivot so it can be set down on the ground
for _, template in templates do
	template.PrimaryPart.PivotOffset = template.PrimaryPart.CFrame:Inverse()
end

local data = HttpService:GetAsync(url)
local count, parts = 0, 0
local rng = Random.new(11)
for line in data:gmatch("[^\n]+") do
	local kind, x, y, z, rot, scale = line:match("^(%d+),([%-%d%.]+),([%-%d%.]+),([%-%d%.]+),(%d+),([%d%.]+)$")
	local template = templates[tonumber(kind)]
	if template then
		local tree = template:Clone()
		tree:ScaleTo(tonumber(scale))
		-- sink the base a little so nothing floats on a slope
		tree:PivotTo(CFrame.new(tonumber(x), tonumber(y) - 1.2, tonumber(z)) * CFrame.Angles(0, math.rad(tonumber(rot)), 0))
		-- a slight shift of green per tree keeps the canopy from looking stamped
		local shift = rng:NextNumber(-0.035, 0.035)
		for _, p in tree:GetChildren() do
			if p.Name == "Leaves" and p.Material == Enum.Material.LeafyGrass then
				local h, s, v = p.Color:ToHSV()
				p.Color = Color3.fromHSV(math.clamp(h + shift * 0.5, 0, 1), s, math.clamp(v + shift * 2, 0, 1))
			end
		end
		tree.Parent = folder
		count += 1
		parts += #tree:GetChildren()
		if count % 150 == 0 then
			task.wait()
		end
	end
end
return ("%d trees and rocks placed, %d parts"):format(count, parts)
