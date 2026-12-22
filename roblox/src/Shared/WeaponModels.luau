-- Swords and axes as shapes. The same pieces make the tool in a player's hand (server) and the picture in the shop (client).
-- Held upright: the grip is at the origin, +Y runs up the weapon, -Z is the cutting edge.
local GameData = require(script.Parent:WaitForChild("GameData"))
local WeaponModels = {}

local rgb = Color3.fromRGB
local V = Vector3.new
local at = CFrame.new
local METAL, FOIL, NEON, WOOD = Enum.Material.Metal, Enum.Material.Foil, Enum.Material.Neon, Enum.Material.Wood
local SMOOTH, GLASS, FABRIC, SLATE = Enum.Material.SmoothPlastic, Enum.Material.Glass, Enum.Material.Fabric, Enum.Material.Slate

local function rot(x: number, y: number?, z: number?): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
end

local function block(list, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material)
	table.insert(list, { shape = "block", size = size, cf = cf, color = color, material = material })
end
local function ball(list, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material)
	table.insert(list, { shape = "ball", size = size, cf = cf, color = color, material = material })
end
local function rod(list, height: number, radius: number, cf: CFrame, color: Color3, material: Enum.Material)
	table.insert(list, { shape = "rod", size = V(height, radius * 2, radius * 2), cf = cf * rot(0, 0, 90), color = color, material = material })
end

-- A blade as a chain of short pieces, each turned a little from the last, narrowing to a point.
local function blade(list, o)
	local cf = at(0, o.from, 0)
	local n = o.pieces
	local step = o.length / n
	for i = 1, n do
		local t = (i - 0.5) / n
		local width = o.width + (o.tip - o.width) * t ^ (o.taper or 1.6)
		cf *= rot(-(o.curve or 0) / n)
		local mid = cf * at(0, step / 2, 0)
		block(list, V(o.thick, step * 1.12, width), mid, o.color, o.material)
		if o.edge then
			block(list, V(o.thick * 0.55, step * 1.12, width * 0.24), mid * at(0, 0, -width * 0.5), o.edge, o.edgeMaterial or o.material)
		end
		if o.core then
			block(list, V(o.thick * 1.3, step * 1.1, width * 0.16), mid * at(0, 0, width * 0.1), o.core, o.coreMaterial or o.material)
		end
		if o.teeth and i % 2 == 0 and i < n then
			block(list, V(o.thick * 0.9, step * 0.7, width * 0.5), mid * at(0, 0, width * 0.42) * rot(38), o.color, o.material)
		end
		cf *= at(0, step, 0)
	end
	block(list, V(o.thick, o.tip * 0.72, o.tip * 0.72), cf * rot(45), o.edge or o.color, o.edgeMaterial or o.material)
	return cf
end

-- An axe head: a fan of plates around a point on the shaft
local function axeHead(list, o)
	for _, side in if o.double then { 1, -1 } else { 1 } do
		for i = -o.spread, o.spread do
			local a = i * o.angle
			local base = at(0, o.y, 0) * (if side == 1 then CFrame.new() else rot(0, 180))
			local cf = base * rot(a) * at(0, 0, -o.reach / 2)
			local fall = 1 - math.abs(i) / (o.spread + 1) * 0.12
			block(list, V(o.thick, o.plate, o.reach * fall), cf, o.color, o.material)
			block(list, V(o.thick * 0.6, o.plate * 1.25, o.reach * 0.2), base * rot(a) * at(0, 0, -o.reach * fall), o.edge, o.edgeMaterial or o.material)
		end
	end
	block(list, V(o.thick * 2, o.plate * 1.9, 0.5), at(0, o.y, 0), o.hub or o.color, o.material)
end

local STEEL, DARK_STEEL = rgb(196, 204, 212), rgb(74, 78, 86)
local GOLD, LEATHER = rgb(244, 190, 66), rgb(98, 62, 36)

local shapes = { sword = {}, axe = {}, rod = {} }

shapes.sword[0] = function(list) -- Machete
	block(list, V(0.28, 1.1, 0.34), at(0, 0, 0), LEATHER, WOOD)
	block(list, V(0.34, 0.18, 0.7), at(0, 0.62, 0), DARK_STEEL, METAL)
	block(list, V(0.12, 2.5, 0.5), at(0, 1.9, -0.04), rgb(188, 194, 200), METAL)
	block(list, V(0.12, 0.7, 0.44), at(0, 3.2, -0.04), rgb(188, 194, 200), METAL)
	block(list, V(0.12, 0.42, 0.42), at(0, 3.5, 0.0) * rot(45), rgb(188, 194, 200), METAL)
end
shapes.sword[1] = function(list) -- Bronze Cutlass: broad, curved, with a basket guard
	local bronze, light = rgb(186, 112, 52), rgb(236, 172, 96)
	block(list, V(0.28, 1.1, 0.34), at(0, 0, 0), LEATHER, FABRIC)
	block(list, V(0.4, 0.2, 1.0), at(0, 0.62, 0), bronze, METAL)
	block(list, V(0.16, 1.2, 0.14), at(0, 0.05, -0.52), bronze, METAL)
	block(list, V(0.16, 0.14, 0.6), at(0, -0.56, -0.26), bronze, METAL)
	ball(list, V(0.42, 0.42, 0.42), at(0, -0.62, 0), light, METAL)
	blade(list, { from = 0.7, length = 3, pieces = 6, width = 0.56, tip = 0.42, curve = 26, thick = 0.13, color = bronze, edge = light, material = METAL })
end
shapes.sword[2] = function(list) -- Steel Saber: long and slim, a blue-grey fuller
	block(list, V(0.26, 1.2, 0.32), at(0, 0, 0), rgb(40, 52, 78), FABRIC)
	for i = -1, 1 do
		block(list, V(0.3, 0.07, 0.36), at(0, i * 0.34, 0), STEEL, METAL)
	end
	block(list, V(0.36, 0.18, 1.3), at(0, 0.68, 0), STEEL, METAL)
	ball(list, V(0.34, 0.34, 0.34), at(0, 0.68, -0.68), STEEL, METAL)
	ball(list, V(0.34, 0.34, 0.34), at(0, 0.68, 0.68), STEEL, METAL)
	ball(list, V(0.4, 0.4, 0.4), at(0, -0.7, 0), rgb(70, 130, 220), GLASS)
	blade(list, { from = 0.76, length = 3.9, pieces = 7, width = 0.44, tip = 0.22, curve = 18, thick = 0.12, color = STEEL, edge = rgb(236, 242, 248), core = rgb(96, 120, 160), material = METAL })
end
shapes.sword[3] = function(list) -- Jade Greatblade: a wide leaf of green stone in a gold mount
	local jade, pale = rgb(34, 156, 104), rgb(140, 240, 190)
	block(list, V(0.32, 1.4, 0.38), at(0, 0, 0), rgb(54, 36, 28), FABRIC)
	block(list, V(0.44, 0.26, 1.7), at(0, 0.8, 0), GOLD, FOIL)
	block(list, V(0.36, 0.5, 0.3), at(0, 1.0, -0.86) * rot(-24), GOLD, FOIL)
	block(list, V(0.36, 0.5, 0.3), at(0, 1.0, 0.86) * rot(24), GOLD, FOIL)
	ball(list, V(0.56, 0.56, 0.56), at(0, 0.84, 0), pale, NEON)
	ball(list, V(0.5, 0.5, 0.5), at(0, -0.84, 0), GOLD, FOIL)
	blade(list, { from = 0.95, length = 4.3, pieces = 7, width = 1.0, tip = 0.4, taper = 2.6, thick = 0.18, color = jade, edge = pale, core = GOLD, coreMaterial = FOIL, material = GLASS })
end
shapes.sword[4] = function(list) -- Obsidian Fang: black glass with a saw back and a violet edge
	local black, violet = rgb(30, 24, 42), rgb(168, 92, 255)
	block(list, V(0.32, 1.4, 0.38), at(0, 0, 0), rgb(62, 34, 84), FABRIC)
	for _, s in { -1, 1 } do
		block(list, V(0.32, 0.3, 1.0), at(0, 0.86, 0.46 * s) * rot(-26 * s), black, SLATE)
		block(list, V(0.22, 0.5, 0.24), at(0, 1.2, 0.94 * s) * rot(-14 * s), violet, NEON)
	end
	ball(list, V(0.5, 0.5, 0.5), at(0, 0.86, 0), violet, NEON)
	block(list, V(0.34, 0.5, 0.34), at(0, -0.88, 0) * rot(45), black, SLATE)
	blade(list, { from = 1.0, length = 4.6, pieces = 8, width = 0.86, tip = 0.34, curve = 20, thick = 0.18, color = black, edge = violet, edgeMaterial = NEON, material = GLASS, teeth = true })
end
shapes.sword[5] = function(list) -- Primal Sunblade: a sun for a guard and a burning core
	local fire, hot = rgb(255, 128, 28), rgb(255, 226, 130)
	block(list, V(0.34, 1.6, 0.4), at(0, 0, 0), rgb(120, 34, 22), FABRIC)
	for i = -2, 2 do
		block(list, V(0.4, 0.08, 0.46), at(0, i * 0.3, 0), GOLD, FOIL)
	end
	for i = 0, 11 do
		local a = i * 30
		block(list, V(0.22, if i % 3 == 0 then 0.95 else 0.6, 0.24), at(0, 1.25, 0) * rot(a) * at(0, 0.85, 0), if i % 2 == 0 then GOLD else fire, if i % 2 == 0 then FOIL else NEON)
	end
	ball(list, V(0.6, 1.3, 1.3), at(0, 1.25, 0), GOLD, FOIL)
	ball(list, V(0.72, 0.8, 0.8), at(0, 1.25, 0), hot, NEON)
	ball(list, V(0.6, 0.6, 0.6), at(0, -1, 0), fire, NEON)
	blade(list, { from = 1.9, length = 5, pieces = 8, width = 0.96, tip = 0.44, taper = 2.2, thick = 0.2, color = GOLD, edge = fire, edgeMaterial = NEON, core = hot, coreMaterial = NEON, material = FOIL })
end

shapes.axe[0] = function(list) -- Hatchet
	rod(list, 3, 0.14, at(0, 0.9, 0), rgb(132, 90, 52), WOOD)
	axeHead(list, { y = 2.1, spread = 1, angle = 16, reach = 0.8, plate = 0.4, thick = 0.18, color = rgb(120, 124, 130), edge = rgb(206, 212, 218), material = METAL })
end
shapes.axe[1] = function(list) -- Bronze Axe
	rod(list, 3.4, 0.15, at(0, 1.0, 0), LEATHER, WOOD)
	axeHead(list, { y = 2.4, spread = 2, angle = 14, reach = 1.05, plate = 0.4, thick = 0.2, color = rgb(186, 112, 52), edge = rgb(240, 180, 106), material = METAL })
	ball(list, V(0.4, 0.4, 0.4), at(0, 2.86, 0), rgb(236, 172, 96), METAL)
end
shapes.axe[2] = function(list) -- Steel Broadaxe
	rod(list, 3.8, 0.15, at(0, 1.15, 0), rgb(58, 62, 74), WOOD)
	block(list, V(0.34, 0.9, 0.34), at(0, 0, 0), rgb(40, 52, 78), FABRIC)
	axeHead(list, { y = 2.7, spread = 3, angle = 13, reach = 1.3, plate = 0.4, thick = 0.2, color = STEEL, edge = rgb(240, 246, 250), hub = DARK_STEEL, material = METAL })
	block(list, V(0.2, 0.3, 0.9), at(0, 2.7, 0.6), DARK_STEEL, METAL)
end
shapes.axe[3] = function(list) -- Jade Crescent: two moons of jade
	rod(list, 4.2, 0.16, at(0, 1.3, 0), rgb(54, 36, 28), WOOD)
	for _, y in { -0.6, 0.6, 2.2, 3.7 } do
		rod(list, 0.16, 0.22, at(0, y, 0), GOLD, FOIL)
	end
	axeHead(list, { y = 3.0, spread = 3, angle = 14, reach = 1.4, plate = 0.44, thick = 0.2, color = rgb(34, 156, 104), edge = rgb(150, 245, 200), hub = GOLD, material = GLASS, double = true })
	ball(list, V(0.5, 0.6, 0.5), at(0, 3.0, 0), rgb(140, 240, 190), NEON)
end
shapes.axe[4] = function(list) -- Obsidian Splitter
	local black, violet = rgb(30, 24, 42), rgb(168, 92, 255)
	rod(list, 4.6, 0.17, at(0, 1.45, 0), rgb(48, 38, 62), WOOD)
	axeHead(list, { y = 3.3, spread = 3, angle = 15, reach = 1.6, plate = 0.5, thick = 0.24, color = black, edge = violet, edgeMaterial = NEON, material = GLASS, double = true })
	block(list, V(0.26, 1.1, 0.4), at(0, 4.2, 0), black, SLATE)
	block(list, V(0.2, 0.5, 0.28), at(0, 4.85, 0) * rot(45), violet, NEON)
	ball(list, V(0.6, 0.6, 0.6), at(0, 3.3, 0), violet, NEON)
end
shapes.axe[5] = function(list) -- Primal Worldaxe
	local fire, hot = rgb(255, 128, 28), rgb(255, 226, 130)
	rod(list, 5, 0.18, at(0, 1.6, 0), rgb(120, 34, 22), WOOD)
	for i = 0, 5 do
		rod(list, 0.12, 0.25, at(0, -0.7 + i * 0.7, 0), GOLD, FOIL)
	end
	axeHead(list, { y = 3.7, spread = 4, angle = 14, reach = 1.85, plate = 0.5, thick = 0.26, color = GOLD, edge = fire, edgeMaterial = NEON, material = FOIL, double = true })
	for i = 0, 7 do
		block(list, V(0.34, 0.6, 0.16), at(0, 3.7, 0) * rot(i * 45) * at(0, 0.55, 0), if i % 2 == 0 then hot else fire, NEON)
	end
	ball(list, V(0.8, 0.8, 0.8), at(0, 3.7, 0), hot, NEON)
end

-- Rods: a pole that thins and bends forward, rings along it, a reel by the grip. The line leaves from ROD_TIP.
local ROD_PIECES, ROD_STEP, ROD_BEND = 6, 1.15, 5
local function rodSpine(i: number): CFrame
	local cf = at(0, 0.6, 0)
	for _ = 1, i do
		cf *= at(0, ROD_STEP, 0) * rot(-ROD_BEND)
	end
	return cf
end
WeaponModels.ROD_TIP = rodSpine(ROD_PIECES).Position
local function pole(list, o)
	rod(list, 1.7, 0.17, at(0, -0.1, 0), o.grip, FABRIC)
	ball(list, V(0.4, 0.4, 0.4), at(0, -1, 0), o.trim, o.trimMaterial)
	for i = 0, ROD_PIECES - 1 do
		local radius = 0.12 - i * 0.015
		rod(list, ROD_STEP * 1.06, radius, rodSpine(i) * at(0, ROD_STEP / 2, 0), if i % 2 == 0 then o.color else (o.color2 or o.color), o.material)
		block(list, V(radius * 2.6, 0.12, radius * 2.6 + 0.12), rodSpine(i + 1), o.trim, o.trimMaterial)
	end
	-- the reel hangs in front of the grip
	rod(list, 0.34, 0.36, at(0, 0.35, -0.42) * rot(0, 0, 90), o.trim, o.trimMaterial)
	rod(list, 0.4, 0.2, at(0, 0.35, -0.42) * rot(0, 0, 90), o.reel, o.reelMaterial or METAL)
	block(list, V(0.12, 0.12, 0.4), at(0.26, 0.35, -0.62), o.trim, o.trimMaterial)
	if o.gem then
		for i = 1, 5, 2 do
			ball(list, V(0.24, 0.24, 0.24), rodSpine(i) * at(0, 0, 0.12), o.gem, NEON)
		end
	end
end
shapes.rod[0] = function(list)
	pole(list, { grip = rgb(120, 84, 50), color = rgb(196, 168, 104), color2 = rgb(176, 146, 84), material = WOOD, trim = rgb(110, 78, 46), trimMaterial = WOOD, reel = rgb(150, 110, 66), reelMaterial = WOOD })
end
shapes.rod[1] = function(list)
	pole(list, { grip = LEATHER, color = rgb(120, 74, 40), material = WOOD, trim = rgb(214, 140, 74), trimMaterial = METAL, reel = rgb(240, 180, 106) })
end
shapes.rod[2] = function(list)
	pole(list, { grip = rgb(40, 52, 78), color = STEEL, color2 = rgb(120, 140, 172), material = METAL, trim = rgb(236, 242, 248), trimMaterial = METAL, reel = rgb(70, 130, 220) })
end
shapes.rod[3] = function(list)
	pole(list, { grip = rgb(54, 36, 28), color = rgb(34, 156, 104), color2 = rgb(70, 196, 140), material = GLASS, trim = GOLD, trimMaterial = FOIL, reel = rgb(140, 240, 190), reelMaterial = NEON })
end
shapes.rod[4] = function(list)
	pole(list, { grip = rgb(62, 34, 84), color = rgb(30, 24, 42), color2 = rgb(54, 40, 78), material = GLASS, trim = rgb(168, 92, 255), trimMaterial = NEON, reel = rgb(30, 24, 42), reelMaterial = SLATE })
end
shapes.rod[5] = function(list)
	pole(list, { grip = rgb(120, 34, 22), color = GOLD, color2 = rgb(255, 160, 50), material = FOIL, trim = rgb(255, 128, 28), trimMaterial = NEON, reel = rgb(255, 226, 130), reelMaterial = NEON, gem = rgb(255, 240, 180) })
end

local function makePart(piece): Part
	local p = Instance.new("Part")
	p.Size = piece.size
	p.CFrame = piece.cf
	p.Color = piece.color
	p.Material = piece.material
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if piece.shape == "rod" then
		p.Shape = Enum.PartType.Cylinder
	elseif piece.shape == "ball" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end
	return p
end

local function pieces(kind: string, tier: number)
	local list = {}
	shapes[kind][tier](list)
	return list
end

-- the thing a player holds
function WeaponModels.tool(stats): Tool
	local tool = Instance.new("Tool")
	tool.Name = stats.name
	tool.CanBeDropped = false
	tool.ToolTip = stats.name .. (if stats.level > 0 then " +" .. stats.level else "") .. ", " .. stats.powerText
	tool:SetAttribute("Weapon", stats.kind)
	tool:SetAttribute("Cooldown", stats.cooldown)
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = V(0.3, 1, 0.3)
	handle.Transparency = 1
	handle.CanCollide = false
	handle.CanQuery = false
	handle.CanTouch = false
	handle.Massless = true
	handle.Parent = tool
	for _, piece in pieces(stats.kind, stats.tier) do
		local p = makePart(piece)
		p.Massless = true
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = handle, p
		weld.Parent = p
		p.Parent = tool
	end
	if stats.kind == "rod" then
		local tip = Instance.new("Attachment")
		tip.Name = "Tip"
		tip.Position = WeaponModels.ROD_TIP
		tip.Parent = handle
	end
	if stats.tier >= 4 then
		local light = Instance.new("PointLight")
		light.Color = GameData.WEAPON_TIERS[stats.tier].color
		light.Brightness = 1.2
		light.Range = 9
		light.Parent = handle
	end
	return tool
end

-- a still model for pictures: anchored, grip at the pivot
function WeaponModels.model(kind: string, tier: number): Model
	local model = Instance.new("Model")
	model.Name = kind .. tier
	for _, piece in pieces(kind, tier) do
		local p = makePart(piece)
		p.Anchored = true
		p.Parent = model
	end
	model.WorldPivot = CFrame.new()
	return model
end

return WeaponModels
