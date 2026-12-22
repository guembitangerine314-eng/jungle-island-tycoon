-- The 24 plants as shapes. Each plant is built once from simple parts, then cloned.
-- A plant stands on the origin, y up; its pivot is the point on the ground under it.
-- PlantModels.build(plantId, variantId?, scale) returns a Model whose PrimaryPart "Head" is an unseen anchor
-- above the plant, used for the name tag and the Pick prompt.
local PlantModels = {}

local rgb = Color3.fromRGB
local GREEN, DARK, LIME = rgb(72, 146, 62), rgb(44, 104, 52), rgb(120, 180, 70)
local BARK, PALE = rgb(110, 78, 48), rgb(168, 150, 118)
local SMOOTH = Enum.Material.SmoothPlastic

type Builder = {
	model: Model,
	top: number,
}

local function base(b: Builder, p: BasePart, cf: CFrame, color: Color3, material: Enum.Material?, keep: boolean?)
	p.CFrame = cf
	p.Color = color
	p.Material = material or SMOOTH
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if keep or color == GREEN or color == DARK or color == LIME or material == Enum.Material.LeafyGrass then
		p:SetAttribute("Keep", true) -- stems, bark and plain leaves keep their colour when a variant tints the plant
	end
	p.Parent = b.model
	local half = p.Size / 2
	local topY = cf.Position.Y + math.abs(cf.RightVector.Y) * half.X + math.abs(cf.UpVector.Y) * half.Y + math.abs(cf.LookVector.Y) * half.Z
	if topY > b.top then
		b.top = topY
	end
	return p
end

-- an upright cylinder: `height` tall, standing on `cf`
local function stem(b: Builder, height: number, radius: number, cf: CFrame, color: Color3?, material: Enum.Material?, keep: boolean?)
	local p = Instance.new("Part")
	p.Name = "Stem"
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(height, radius * 2, radius * 2)
	return base(b, p, cf * CFrame.new(0, height / 2, 0) * CFrame.Angles(0, 0, math.rad(90)), color or GREEN, material, keep ~= false)
end

-- an ellipsoid
local function blob(b: Builder, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, keep: boolean?)
	local p = Instance.new("Part")
	p.Name = "Blob"
	p.Size = size
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return base(b, p, cf, color, material, keep)
end

local function block(b: Builder, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, keep: boolean?)
	local p = Instance.new("Part")
	p.Name = "Block"
	p.Size = size
	return base(b, p, cf, color, material, keep)
end

-- `count` ellipsoids around the y axis at height `y`, `radius` out, tipped outward by `tilt` degrees
local function ring(b: Builder, count: number, size: Vector3, y: number, radius: number, tilt: number, color: Color3, material: Enum.Material?, turn: number?)
	for i = 0, count - 1 do
		local cf = CFrame.new(0, y, 0) * CFrame.Angles(0, math.rad(i * 360 / count + (turn or 0)), 0) * CFrame.new(radius, 0, 0) * CFrame.Angles(0, 0, math.rad(-tilt))
		blob(b, size, cf, color, material)
	end
end

local at = CFrame.new
local function lean(x: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), 0, math.rad(z))
end
local V = Vector3.new
local NEON = Enum.Material.Neon

local shapes: { [string]: (Builder) -> () } = {}

function shapes.coconut(b)
	stem(b, 3.2, 0.32, lean(0, -8), PALE, Enum.Material.Wood)
	local top = lean(0, -8) * at(0, 3.2, 0)
	for i = 0, 5 do
		blob(b, V(4.2, 0.3, 1.2), top * CFrame.Angles(0, math.rad(i * 60), 0) * CFrame.Angles(0, 0, math.rad(-22)) * at(2, 0, 0), i % 2 == 0 and GREEN or LIME)
	end
	for i = 0, 2 do
		blob(b, V(0.95, 1.05, 0.95), top * CFrame.Angles(0, math.rad(i * 120 + 30), 0) * at(0.55, -0.55, 0), rgb(120, 86, 48))
	end
end

function shapes.wild_banana(b)
	stem(b, 3, 0.38, at(0, 0, 0), rgb(150, 176, 84))
	for i = 0, 3 do
		blob(b, V(1.5, 4.2, 0.22), at(0, 3, 0) * CFrame.Angles(0, math.rad(i * 90 + 20), 0) * CFrame.Angles(0, 0, math.rad(-38)) * at(0, 1.8, 0), i % 2 == 0 and GREEN or LIME)
	end
	blob(b, V(1, 1.5, 1), at(0.9, 2.3, 0.3) * lean(0, -20), rgb(240, 208, 60))
	blob(b, V(0.6, 0.9, 0.6), at(1.25, 1.3, 0.4), rgb(120, 40, 80))
end

function shapes.fiddlehead(b)
	for i, s in { { 0, 0, 3.0 }, { 14, 120, 2.3 }, { 16, 240, 1.8 } } do
		local cf = CFrame.Angles(0, math.rad(s[2]), 0) * lean(s[1], 0)
		stem(b, s[3], 0.16, cf, GREEN, nil, false)
		local tip = cf * at(0, s[3], 0)
		blob(b, V(0.95, 0.95, 0.45), tip * at(0.3, 0.15, 0), DARK)
		blob(b, V(0.5, 0.5, 0.5), tip * at(0.36, 0.1, 0), LIME)
		if i == 1 then
			ring(b, 5, V(1.3, 0.12, 0.5), 0.5, 0.8, 20, GREEN)
		end
	end
end

function shapes.torch_ginger(b)
	stem(b, 4, 0.16, at(0, 0, 0), rgb(150, 60, 70))
	blob(b, V(1.2, 1.7, 1.2), at(0, 4.7, 0), rgb(236, 70, 96))
	ring(b, 8, V(1.2, 0.22, 0.6), 4.05, 0.75, -28, rgb(250, 130, 150))
	ring(b, 6, V(0.7, 0.2, 0.45), 4.6, 0.55, 30, rgb(255, 170, 180), nil, 30)
	blob(b, V(0.8, 3.4, 0.16), at(1, 1.6, 0.4) * lean(0, -24), GREEN)
	blob(b, V(0.8, 3, 0.16), at(-0.9, 1.4, -0.5) * lean(0, 26), DARK)
end

function shapes.cacao(b)
	stem(b, 3.2, 0.3, at(0, 0, 0), BARK, Enum.Material.Wood)
	blob(b, V(3.4, 1.9, 3.4), at(0, 3.8, 0), DARK, Enum.Material.LeafyGrass)
	blob(b, V(2.2, 1.4, 2.2), at(0.6, 4.5, -0.3), GREEN, Enum.Material.LeafyGrass)
	blob(b, V(0.55, 1.1, 0.55), at(0.45, 1.9, 0), rgb(232, 150, 40))
	blob(b, V(0.5, 1, 0.5), at(-0.42, 1.3, 0.15), rgb(214, 196, 60))
	blob(b, V(0.5, 1, 0.5), at(0.1, 2.5, -0.44), rgb(140, 44, 40))
end

function shapes.rambutan(b)
	stem(b, 2.6, 0.26, at(0, 0, 0), BARK, Enum.Material.Wood)
	blob(b, V(3.2, 2, 3.2), at(0, 3.4, 0), DARK, Enum.Material.LeafyGrass)
	for i = 0, 5 do
		local cf = CFrame.Angles(0, math.rad(i * 60 + 15), 0) * at(1.15, 2.7 + (i % 2) * 0.35, 0)
		blob(b, V(0.72, 0.72, 0.72), cf, rgb(214, 40, 52), Enum.Material.Pebble)
	end
end

function shapes.durian(b)
	stem(b, 3.2, 0.3, at(0, 0, 0), BARK, Enum.Material.Wood)
	blob(b, V(3.6, 1.9, 3.6), at(0, 4, 0), DARK, Enum.Material.LeafyGrass)
	blob(b, V(1.4, 1.7, 1.4), at(1, 2.1, 0.2), rgb(150, 160, 70), Enum.Material.Pebble)
	blob(b, V(1.2, 1.5, 1.2), at(-0.9, 1.7, -0.5), rgb(136, 150, 62), Enum.Material.Pebble)
	stem(b, 0.9, 0.06, at(1, 2.9, 0.2), BARK)
	stem(b, 1.4, 0.06, at(-0.9, 2.4, -0.5), BARK)
end

function shapes.pitcher_plant(b)
	stem(b, 3.6, 0.12, lean(6, -10), DARK)
	for _, s in { { 0.9, 2.6, 0, 1 }, { -0.8, 1.7, 0.6, 0.85 }, { 0.2, 1, -0.9, 0.7 } } do
		local k = s[4]
		blob(b, V(0.9 * k, 1.9 * k, 0.9 * k), at(s[1], s[2], s[3]), rgb(150, 170, 70))
		blob(b, V(0.8 * k, 0.5 * k, 0.8 * k), at(s[1], s[2] + 0.8 * k, s[3]), rgb(170, 50, 50))
		blob(b, V(1 * k, 0.14, 0.8 * k), at(s[1] + 0.3 * k, s[2] + 1.25 * k, s[3]) * lean(0, 30), rgb(190, 60, 56))
	end
	ring(b, 4, V(1.6, 0.12, 0.6), 0.4, 0.9, 12, GREEN)
end

function shapes.dragon_fruit(b)
	stem(b, 2.8, 0.26, at(0, 0, 0), rgb(96, 120, 70))
	for i = 0, 5 do
		blob(b, V(0.55, 2.6, 0.55), at(0, 2.8, 0) * CFrame.Angles(0, math.rad(i * 60), 0) * CFrame.Angles(0, 0, math.rad(-115)) * at(0, 1.1, 0), i % 2 == 0 and GREEN or rgb(88, 150, 80))
	end
	for i = 0, 2 do
		local cf = CFrame.Angles(0, math.rad(i * 120 + 30), 0) * at(1.5, 2.1, 0)
		blob(b, V(0.9, 1.15, 0.9), cf, rgb(226, 40, 130))
		blob(b, V(0.4, 0.5, 0.4), cf * at(0.2, -0.6, 0), LIME)
	end
end

function shapes.sacred_lotus(b)
	blob(b, V(3.6, 0.16, 3.6), at(0, 0.2, 0), rgb(60, 130, 70), nil, true)
	blob(b, V(2.2, 0.14, 2.2), at(1.6, 0.3, 1.2), rgb(72, 146, 80), nil, true)
	stem(b, 2.6, 0.1, at(0, 0, 0), GREEN)
	ring(b, 8, V(0.26, 1.5, 0.7), 3.1, 0.62, 34, rgb(246, 150, 190))
	ring(b, 6, V(0.22, 1.3, 0.6), 3.25, 0.3, 14, rgb(255, 200, 220), nil, 30)
	blob(b, V(0.6, 0.5, 0.6), at(0, 2.9, 0), rgb(240, 210, 80))
end

function shapes.ghost_orchid(b)
	local white = rgb(244, 250, 244)
	stem(b, 3.4, 0.07, lean(-8, 10), rgb(110, 130, 110))
	local c = lean(-8, 10) * at(0, 3.4, 0)
	blob(b, V(0.5, 0.6, 0.5), c, white)
	blob(b, V(0.26, 1.1, 0.14), c * at(0, 0.7, 0), white)
	blob(b, V(1.2, 0.24, 0.14), c * at(0.7, 0.25, 0) * lean(0, 20), white)
	blob(b, V(1.2, 0.24, 0.14), c * at(-0.7, 0.25, 0) * lean(0, -20), white)
	blob(b, V(0.14, 2.2, 0.14), c * at(0.5, -1.1, 0) * lean(0, 22), white)
	blob(b, V(0.14, 2.2, 0.14), c * at(-0.5, -1.1, 0) * lean(0, -22), white)
	blob(b, V(0.4, 0.6, 0.3), c * at(0, -0.4, 0.15), rgb(214, 240, 214))
	ring(b, 5, V(1.5, 0.1, 0.12), 0.15, 0.7, 4, rgb(120, 140, 120))
end

function shapes.lions_mane(b)
	local log = Instance.new("Part")
	log.Name = "Stem"
	log.Shape = Enum.PartType.Cylinder
	log.Size = V(3.6, 1.3, 1.3)
	base(b, log, at(0, 0.65, 0), BARK, Enum.Material.Wood, true)
	local cream = rgb(246, 236, 210)
	blob(b, V(2.1, 1.7, 2.1), at(0, 2.3, 0), cream)
	ring(b, 12, V(0.28, 1.3, 0.28), 1.75, 0.8, -10, rgb(238, 226, 196))
	ring(b, 7, V(0.26, 1.1, 0.26), 1.6, 0.42, -6, cream, nil, 20)
end

function shapes.jade_vine(b)
	local jade = rgb(40, 214, 180)
	stem(b, 4.6, 0.14, at(-1.5, 0, 0) * lean(0, -16), DARK)
	stem(b, 4.6, 0.14, at(1.5, 0, 0) * lean(0, 16), DARK)
	blob(b, V(1.8, 0.5, 1), at(0, 4.5, 0), GREEN)
	for i = 0, 7 do
		local y = 4.1 - i * 0.42
		blob(b, V(0.34, 0.8, 0.5), at((i % 2 == 0) and 0.22 or -0.22, y, 0) * lean(0, (i % 2 == 0) and -35 or 35), jade)
	end
	blob(b, V(0.3, 0.5, 0.3), at(0, 0.6, 0), rgb(90, 240, 210))
end

function shapes.nightlight_mushroom(b)
	local glow = rgb(140, 255, 130)
	for _, s in { { 0, 0, 2.4, 1.5 }, { 0.9, 0.4, 1.5, 1.1 }, { -0.8, 0.6, 1.8, 1.2 }, { 0.3, -0.9, 1, 0.9 }, { -0.6, -0.7, 0.7, 0.7 } } do
		stem(b, s[3], 0.11, at(s[1], 0, s[2]), rgb(226, 240, 220), nil, false)
		blob(b, V(s[4], s[4] * 0.45, s[4]), at(s[1], s[3] + 0.1, s[2]), glow, NEON)
	end
	blob(b, V(2.6, 0.5, 2.2), at(0, 0.2, 0), rgb(70, 60, 50), Enum.Material.Slate, true)
end

function shapes.dragons_blood_tree(b)
	stem(b, 3.4, 0.5, at(0, 0, 0), rgb(150, 146, 138), Enum.Material.Slate)
	for i = 0, 6 do
		stem(b, 2.2, 0.16, at(0, 3.2, 0) * CFrame.Angles(0, math.rad(i * 51), 0) * lean(0, -52), rgb(140, 136, 128))
	end
	blob(b, V(6, 1.5, 6), at(0, 5, 0), rgb(40, 98, 56), Enum.Material.LeafyGrass)
	blob(b, V(0.3, 1.3, 0.2), at(0.46, 1.6, 0), rgb(170, 20, 30))
	blob(b, V(0.22, 0.8, 0.2), at(-0.3, 2.3, 0.38), rgb(170, 20, 30))
end

function shapes.corpse_flower(b)
	ring(b, 9, V(0.3, 2.2, 1.5), 1.3, 1.05, 30, rgb(120, 24, 50))
	ring(b, 9, V(0.2, 1.8, 1.3), 1.2, 0.8, 22, rgb(150, 170, 90), nil, 20)
	blob(b, V(0.9, 5.6, 0.9), at(0, 3.4, 0), rgb(214, 196, 120))
	blob(b, V(1.6, 0.8, 1.6), at(0, 0.4, 0), rgb(100, 120, 60))
end

function shapes.coco_de_mer(b)
	stem(b, 3.6, 0.2, at(-0.2, 0, -0.9) * lean(10, 0), PALE, Enum.Material.Wood)
	for i = -1, 1 do
		blob(b, V(3, 3.2, 0.2), at(-0.2 + i * 1.5, 4.2, -1.7) * lean(-18, i * -28), i == 0 and GREEN or DARK)
	end
	blob(b, V(1.7, 2.2, 1.5), at(-0.75, 1.1, 0.5) * lean(0, 10), rgb(84, 56, 36))
	blob(b, V(1.7, 2.2, 1.5), at(0.75, 1.1, 0.5) * lean(0, -10), rgb(84, 56, 36))
	blob(b, V(0.5, 1.3, 1.2), at(0, 1.4, 0.5), rgb(60, 40, 28))
end

function shapes.middlemist_red(b)
	stem(b, 1.2, 0.2, at(0, 0, 0), BARK)
	blob(b, V(3.4, 2.6, 3.4), at(0, 2.2, 0), rgb(34, 92, 50), Enum.Material.LeafyGrass)
	for _, s in { { 1.2, 2.9, 0.6 }, { -1.1, 2.5, 0.9 }, { 0.1, 3.5, -0.2 }, { -0.5, 2.3, -1.4 }, { 1, 1.9, -1 } } do
		local cf = at(s[1], s[2], s[3])
		blob(b, V(1.1, 0.7, 1.1), cf, rgb(232, 52, 110))
		blob(b, V(0.75, 0.75, 0.75), cf * at(0, 0.12, 0), rgb(250, 96, 150))
		blob(b, V(0.36, 0.5, 0.36), cf * at(0, 0.3, 0), rgb(255, 150, 190))
	end
end

function shapes.rafflesia(b)
	local red = rgb(190, 50, 36)
	for i = 0, 4 do
		local cf = CFrame.Angles(0, math.rad(i * 72), 0) * at(2, 0.55, 0) * lean(0, 0) * CFrame.Angles(0, 0, math.rad(10))
		blob(b, V(2.6, 0.6, 2.2), cf, red, Enum.Material.Pebble)
		blob(b, V(0.5, 0.3, 0.5), cf * at(0.4, 0.26, 0.5), rgb(250, 220, 190))
		blob(b, V(0.4, 0.3, 0.4), cf * at(-0.3, 0.27, -0.4), rgb(250, 220, 190))
	end
	blob(b, V(2.4, 1.3, 2.4), at(0, 0.8, 0), rgb(150, 36, 30))
	blob(b, V(1.5, 0.7, 1.5), at(0, 1.25, 0), rgb(50, 12, 14))
	ring(b, 7, V(0.14, 0.5, 0.14), 1.5, 0.35, 0, rgb(220, 120, 60))
end

function shapes.volcano_lotus(b)
	blob(b, V(3, 1.2, 2.8), at(0, 0.5, 0), rgb(48, 44, 44), Enum.Material.Basalt, true)
	blob(b, V(1.4, 0.3, 0.5), at(0.5, 1.05, 0.6), rgb(255, 110, 30), NEON, true)
	blob(b, V(0.4, 0.3, 1.2), at(-0.8, 0.95, -0.3), rgb(255, 110, 30), NEON, true)
	ring(b, 8, V(0.28, 1.6, 0.8), 2, 0.7, 40, rgb(255, 96, 30), NEON)
	ring(b, 6, V(0.24, 1.4, 0.6), 2.2, 0.32, 16, rgb(255, 196, 60), NEON, 30)
	blob(b, V(0.6, 0.6, 0.6), at(0, 1.9, 0), rgb(255, 240, 180), NEON)
end

function shapes.golden_bamboo(b)
	local gold = rgb(240, 190, 50)
	for _, s in { { 0, 0, 6.6, 2 }, { 0.7, 0.4, 5.4, -4 }, { -0.6, 0.6, 5.9, 5 }, { 0.3, -0.7, 4.6, -6 }, { -0.7, -0.4, 5, 7 } } do
		local cf = at(s[1], 0, s[2]) * lean(s[4], s[4] * 0.6)
		stem(b, s[3], 0.2, cf, gold, Enum.Material.Foil, false)
		for n = 1, 3 do
			blob(b, V(0.52, 0.14, 0.52), cf * at(0, s[3] * n / 4, 0), rgb(200, 150, 30), Enum.Material.Foil)
		end
		blob(b, V(1.5, 0.14, 0.5), cf * at(0.6, s[3] - 0.4, 0) * lean(0, -30), rgb(214, 220, 90))
		blob(b, V(1.5, 0.14, 0.5), cf * at(-0.6, s[3] - 1, 0.1) * lean(0, 30), rgb(250, 226, 110))
	end
end

function shapes.chrono_vine(b)
	local teal, gold = rgb(70, 240, 230), rgb(250, 206, 80)
	stem(b, 3, 0.12, at(0, 0, 0), rgb(40, 90, 100))
	for i = 0, 13 do
		local a = math.rad(i * 52)
		blob(b, V(0.36, 0.36, 0.36), at(math.cos(a) * 0.55, 0.3 + i * 0.2, math.sin(a) * 0.55), teal, NEON)
	end
	-- the dial
	for i = 0, 11 do
		local a = math.rad(i * 30)
		block(b, V(0.16, (i % 3 == 0) and 0.6 or 0.34, 0.16), at(math.sin(a) * 1.5, 4.6 + math.cos(a) * 1.5, 0) * CFrame.Angles(0, 0, -a), gold, Enum.Material.Foil)
	end
	block(b, V(0.12, 1.2, 0.1), at(0, 5.1, 0), gold, Enum.Material.Foil)
	block(b, V(0.12, 0.8, 0.1), at(0.33, 4.8, 0) * CFrame.Angles(0, 0, math.rad(-65)), gold, Enum.Material.Foil)
	blob(b, V(0.4, 0.4, 0.4), at(0, 4.6, 0), teal, NEON)
end

function shapes.gravity_lily(b)
	local violet = rgb(170, 110, 255)
	for _, s in { { 0, 0.9, 0, 1.6 }, { 1.4, 1.5, 0.5, 0.8 }, { -1.2, 0.6, -0.8, 0.9 }, { 0.4, 2, -1.3, 0.5 } } do
		blob(b, V(s[4], s[4] * 0.7, s[4] * 0.9), at(s[1], s[2], s[3]) * lean(s[1] * 20, s[3] * 20), rgb(96, 92, 108), Enum.Material.Slate, true)
	end
	stem(b, 2.4, 0.09, at(0, 1.2, 0) * lean(6, -6), rgb(120, 110, 170))
	ring(b, 6, V(0.24, 1.6, 0.7), 4.1, 0.6, 46, violet, NEON)
	ring(b, 6, V(0.18, 1.1, 0.4), 4.3, 0.26, 16, rgb(220, 190, 255), NEON, 30)
	for i = 0, 2 do
		local a = math.rad(i * 120)
		blob(b, V(0.34, 0.34, 0.34), at(math.cos(a) * 1.3, 5 + i * 0.35, math.sin(a) * 1.3), rgb(230, 210, 255), NEON)
	end
end

function shapes.big_bang_seed(b)
	local shell = rgb(30, 22, 48)
	ring(b, 6, V(1.4, 0.7, 1.1), 0.3, 1.5, -14, rgb(52, 46, 60), Enum.Material.Slate)
	blob(b, V(1.7, 1.7, 1.7), at(0, 3.4, 0), rgb(255, 244, 200), NEON)
	for i = 0, 5 do
		local cf = at(0, 3.4, 0) * CFrame.Angles(math.rad(i * 37), math.rad(i * 60), 0) * at(1.5, 0, 0)
		blob(b, V(0.5, 1.1, 0.9), cf, shell, Enum.Material.Slate)
	end
	for i = 0, 11 do
		local a = math.rad(i * 30)
		blob(b, V(0.22, 0.22, 0.22), at(0, 3.4, 0) * lean(24, 12) * at(math.cos(a) * 2.3, 0, math.sin(a) * 2.3), rgb(255, 90, 220), NEON)
		blob(b, V(0.18, 0.18, 0.18), at(0, 3.4, 0) * lean(-30, 40) * at(math.cos(a) * 2.8, 0, math.sin(a) * 2.8), rgb(90, 230, 255), NEON)
	end
end

-- how each variant changes a plant: how far its colours move to the variant colour, and what it is made of
local VARIANT_LOOK = {
	dewy = { mix = 0.35, material = Enum.Material.Glass },
	gilded = { mix = 0.8, material = Enum.Material.Foil },
	opal = { mix = 0.6, material = Enum.Material.Glass, light = 1 },
	abyssal = { mix = 0.75, material = Enum.Material.Foil, light = 1.4 },
	rainfed = { mix = 0.45, material = Enum.Material.Glass },
	emberlit = { mix = 0.6, material = SMOOTH, light = 1.2 },
	stardust = { mix = 0.55, material = Enum.Material.Foil, light = 1 },
}

local templates: { [string]: Model } = {}

local function template(plantId: string): Model
	local found = templates[plantId]
	if found then
		return found
	end
	local b: Builder = { model = Instance.new("Model"), top = 0 }
	b.model.Name = plantId
	local shape = shapes[plantId]
	if shape then
		shape(b)
	else
		-- a plant added to the data before it has a shape still shows up
		stem(b, 2.2, 0.25, CFrame.new())
		blob(b, Vector3.new(1.8, 1.8, 1.8), CFrame.new(0, 2.8, 0), Color3.new(1, 1, 1))
	end
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1, 1, 1)
	head.Transparency = 1
	head.Anchored = true
	head.CanCollide = false
	head.CanQuery = false
	head.CanTouch = false
	head.CastShadow = false
	head.CFrame = CFrame.new(0, b.top + 0.4, 0)
	head.PivotOffset = head.CFrame:Inverse() -- the model's pivot is the ground under the plant
	head.Parent = b.model
	b.model.PrimaryPart = head
	templates[plantId] = b.model
	return b.model
end

function PlantModels.has(plantId: string): boolean
	return shapes[plantId] ~= nil
end

function PlantModels.build(plantId: string, variant: { id: string, color: Color3 }?, scale: number?, glow: Color3?): Model
	local model = template(plantId):Clone()
	if variant then
		local look = VARIANT_LOOK[variant.id] or { mix = 0.5, material = SMOOTH }
		for _, p in model:GetChildren() do
			if p:IsA("BasePart") and p.Name ~= "Head" and not p:GetAttribute("Keep") then
				p.Color = p.Color:Lerp(variant.color, look.mix)
				if p.Material ~= Enum.Material.Neon then
					p.Material = look.material
				end
			end
		end
		if look.light then
			local light = Instance.new("PointLight")
			light.Color = variant.color
			light.Brightness = look.light
			light.Range = 10
			light.Parent = model.PrimaryPart
		end
	elseif glow then
		local light = Instance.new("PointLight")
		light.Color = glow
		light.Brightness = 0.9
		light.Range = 9
		light.Parent = model.PrimaryPart
	end
	if scale and scale ~= 1 then
		model:ScaleTo(scale)
	end
	return model
end

return PlantModels
