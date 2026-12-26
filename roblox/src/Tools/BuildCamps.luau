-- Run in Edit mode after BuildTerrain. Builds the hub and eight camps on stilts on the camp meadow.
-- Called with the meadow centre (x, z) and its ground height. It refuses to run in a place that has other work in it.
local HUB_X, HUB_Y, HUB_Z = ...
local Workspace = game:GetService("Workspace")

local allowed = { Camera = true, Terrain = true, Baseplate = true, SpawnLocation = true, World = true }
for _, child in Workspace:GetChildren() do
	if not allowed[child.Name] then
		error("This place is not empty (found Workspace." .. child.Name .. "). Open a new Baseplate for the tycoon.")
	end
end
for _, name in { "Baseplate", "SpawnLocation", "World" } do
	local old = Workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local PLOT_RING = 125
local DECK_HEIGHT = 5

local WOOD = Color3.fromRGB(150, 104, 62)
local WOOD_DARK = Color3.fromRGB(104, 70, 42)
local CANVAS = Color3.fromRGB(226, 214, 178)
local SOIL = Color3.fromRGB(104, 66, 38)

local function part(props, parent)
	local p = Instance.new(props.ClassName or "Part")
	props.ClassName = nil
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in props do
		p[key] = value
	end
	p.Parent = parent
	return p
end

local function disc(name, radius, thickness, topY, color, material, parent)
	return part({
		Name = name,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(thickness, radius * 2, radius * 2),
		CFrame = CFrame.new(0, topY - thickness / 2, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = material,
	}, parent)
end

local world = Instance.new("Folder")
world.Name = "World"

disc("Hub", 20, 1, 1, Color3.fromRGB(150, 150, 150), Enum.Material.Cobblestone, world)
local spawn = part({ ClassName = "SpawnLocation", Name = "HubSpawn", Size = Vector3.new(8, 1, 8), CFrame = CFrame.new(0, 1.5, 0), Transparency = 1, CanCollide = false, Neutral = true, Duration = 0 }, world)
for _, child in spawn:GetChildren() do
	child:Destroy() -- the default decal
end
world.Parent = Workspace
task.wait()

local plots = Instance.new("Folder")
plots.Name = "Plots"
plots.Parent = world

for i = 1, 8 do
	local angle = (i - 1) / 8 * math.pi * 2
	local center = Vector3.new(math.cos(angle) * PLOT_RING, 0, math.sin(angle) * PLOT_RING)
	-- local space: -Z looks at the hub (the front of the camp), +Y is up, origin on the ground under the deck's centre
	local base = CFrame.lookAt(center, Vector3.zero)
	local function at(x, y, z)
		return base * CFrame.new(x, y, z)
	end

	local plot = Instance.new("Model")
	plot.Name = "Plot" .. i

	local deck = part({ Name = "Deck", Size = Vector3.new(48, 1, 40), CFrame = at(0, DECK_HEIGHT - 0.5, 0), Color = WOOD, Material = Enum.Material.WoodPlanks }, plot)
	plot.PrimaryPart = deck
	-- nobody gets under the deck: they would be stuck there with the guide pointing up at the boards
	part({ Name = "Under", Size = Vector3.new(47.6, 14, 39.6), CFrame = at(0, DECK_HEIGHT - 8, 0), Transparency = 1, CanQuery = false, CanTouch = false, CastShadow = false }, plot)
	for _, x in { -22, 0, 22 } do
		for _, z in { -18, 18 } do
			part({ Name = "Stilt", Size = Vector3.new(1.6, DECK_HEIGHT - 1, 1.6), CFrame = at(x, (DECK_HEIGHT - 1) / 2, z), Color = WOOD_DARK, Material = Enum.Material.Wood }, plot)
		end
	end
	-- ramp from the ground up to the front edge
	local run = 16
	local length = math.sqrt(run * run + DECK_HEIGHT * DECK_HEIGHT)
	part({
		Name = "Ramp",
		Size = Vector3.new(12, 1, length),
		CFrame = at(0, DECK_HEIGHT / 2 - 0.45, -20 - run / 2) * CFrame.Angles(-math.atan2(DECK_HEIGHT, run), 0, 0),
		Color = WOOD,
		Material = Enum.Material.WoodPlanks,
	}, plot)
	-- rope rail posts round the edge (not across the ramp)
	for _, x in { -23, -11.5, 11.5, 23 } do
		for _, z in { -19, 19 } do
			if not (z == -19 and math.abs(x) < 12) then
				part({ Name = "Post", Size = Vector3.new(0.8, 3, 0.8), CFrame = at(x, DECK_HEIGHT + 1.5, z), Color = WOOD_DARK, Material = Enum.Material.Wood }, plot)
			end
		end
	end
	-- canvas tent at the back, two supply crates beside it
	for _, side in { -1, 1 } do
		part({ Name = "Tent", Size = Vector3.new(14, 0.4, 9), CFrame = at(-13 + side * 3, DECK_HEIGHT + 3.4, 13) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(math.rad(side * 50), 0, 0), Color = CANVAS, Material = Enum.Material.Fabric }, plot)
	end
	part({ Name = "Crate", Size = Vector3.new(4, 4, 4), CFrame = at(17, DECK_HEIGHT + 2, 15), Color = WOOD_DARK, Material = Enum.Material.WoodPlanks }, plot)
	part({ Name = "Crate", Size = Vector3.new(3, 3, 3), CFrame = at(21, DECK_HEIGHT + 1.5, 11) * CFrame.Angles(0, 0.4, 0), Color = WOOD, Material = Enum.Material.WoodPlanks }, plot)

	local beds = Instance.new("Folder")
	beds.Name = "Beds"
	beds.Parent = plot
	local n = 0
	for row = 0, 2 do
		for column = 0, 3 do
			n += 1
			local x, z = -15 + column * 10, -12 + row * 8
			part({ Name = "Planter", Size = Vector3.new(7.2, 1, 7.2), CFrame = at(x, DECK_HEIGHT + 0.5, z), Color = WOOD_DARK, Material = Enum.Material.Wood }, plot)
			part({ Name = "Bed" .. n, Size = Vector3.new(6, 0.6, 6), CFrame = at(x, DECK_HEIGHT + 1.1, z), Color = SOIL, Material = Enum.Material.Ground }, beds)
		end
	end

	part({ Name = "Spawn", Size = Vector3.new(4, 1, 4), CFrame = at(0, DECK_HEIGHT + 0.5, -16), Transparency = 1, CanCollide = false, CanQuery = false }, plot)
	part({ Name = "FirstPlant", Size = Vector3.new(1, 1, 1), CFrame = at(9, 0, -44), Transparency = 1, CanCollide = false, CanQuery = false }, plot)

	part({ Name = "SignPost", Size = Vector3.new(0.8, 7, 0.8), CFrame = at(-9, 3.5, -38), Color = WOOD_DARK, Material = Enum.Material.Wood }, plot)
	local board = part({ Name = "SignBoard", Size = Vector3.new(11, 3.4, 0.6), CFrame = at(-9, 7, -38), Color = WOOD, Material = Enum.Material.WoodPlanks }, plot)
	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Front
	face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	face.PixelsPerStud = 40
	face.Parent = board
	local label = Instance.new("TextLabel")
	label.Name = "SignText"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(251, 242, 210)
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = Color3.fromRGB(11, 26, 15)
	label.Text = "Empty camp"
	label.Parent = face
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0.05, 0), UDim.new(0.05, 0), UDim.new(0.12, 0), UDim.new(0.12, 0)
	pad.Parent = label

	plot.Parent = plots
	task.wait()
end

-- everything above was laid out around the origin on flat ground at y = 0; move it onto the meadow
local offset = Vector3.new(HUB_X, HUB_Y, HUB_Z)
for _, inst in world:GetDescendants() do
	if inst:IsA("BasePart") then
		inst.CFrame += offset
	end
end
world:SetAttribute("Hub", offset)
return "Camps built at " .. tostring(offset) .. ": 8 camps, " .. #world:GetDescendants() .. " instances"
