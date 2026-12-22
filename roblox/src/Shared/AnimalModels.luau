-- The 20 animals as jointed shapes. Built on each player's own device: the server only sends where an animal is.
-- An animal stands on the origin, faces -Z, y up. AnimalModels.build(id) returns a rig:
--   { model, parts = { { part, rest, joint } }, joints = { [name] = { pivot, kind, phase, amp } }, height, length }
-- AnimalModels.pose(rig, base, joints) places every part for one frame.
local AnimalModels = {}

local rgb = Color3.fromRGB
local V = Vector3.new
local at = CFrame.new
local NEON_MATERIAL = Enum.Material.Neon
local BLACK, WHITE, IVORY = rgb(24, 22, 22), rgb(244, 240, 230), rgb(236, 224, 192)

local function rot(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local function newRig(id: string)
	local model = Instance.new("Model")
	model.Name = id
	return { model = model, parts = {}, joints = {}, height = 0, length = 0 }
end

local function joint(rig, name: string, pivot: CFrame, kind: string, phase: number?, amp: number?)
	rig.joints[name] = { pivot = pivot, kind = kind, phase = phase or 0, amp = amp or 1 }
	return name
end

local function add(rig, p: BasePart, cf: CFrame, color: Color3, jointName: string?, material: Enum.Material?)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = p.Size.Magnitude > 3
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CFrame = cf
	p.Parent = rig.model
	table.insert(rig.parts, { part = p, rest = cf, joint = jointName })
	return p
end
local function blob(rig, size: Vector3, cf: CFrame, color: Color3, jointName: string?, material: Enum.Material?)
	local p = Instance.new("Part")
	p.Size = size
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return add(rig, p, cf, color, jointName, material)
end
-- a cylinder from a to b
local function limb(rig, a: Vector3, b: Vector3, radius: number, color: Color3, jointName: string?)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Cylinder
	p.Size = V((b - a).Magnitude, radius * 2, radius * 2)
	local dir = (b - a).Unit
	local up = if math.abs(dir.Y) > 0.95 then Vector3.xAxis else Vector3.yAxis
	return add(rig, p, CFrame.lookAt((a + b) / 2, b, up) * CFrame.Angles(0, math.pi / 2, 0), color, jointName)
end
local function cone(rig, size: Vector3, cf: CFrame, color: Color3, jointName: string?)
	-- a tapered ellipsoid stands in for horns, claws and teeth
	return blob(rig, size, cf, color, jointName)
end

local function eyes(rig, centre: Vector3, spread: number, size: number, color: Color3?, jointName: string)
	for _, s in { -1, 1 } do
		blob(rig, V(size, size, size), at(centre + V(spread * s, 0, 0)), color or BLACK, jointName)
	end
end

-- Four-legged animals. Lengths in studs before the animal's own scale.
local function quad(rig, o)
	local legs, len, w, h = o.legs, o.len, o.w, o.h
	local mid = legs + h / 2
	blob(rig, V(w, h, len), at(0, mid, 0), o.color)
	blob(rig, V(w * 1.06, h * 1.08, len * 0.56), at(0, mid + h * 0.05, -len * 0.24), o.color)
	blob(rig, V(w * 1.04, h * 1.04, len * 0.52), at(0, mid + h * 0.02, len * 0.25), o.color)
	if o.belly then
		blob(rig, V(w * 0.86, h * 0.7, len * 0.86), at(0, mid - h * 0.2, 0), o.belly)
	end
	local hip = legs + h * 0.35
	for i, c in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		local x, z = c[1] * w * (o.stance or 0.34), c[2] * len * 0.33
		local name = joint(rig, "leg" .. i, at(x, hip, z), "leg", if i == 1 or i == 4 then 0 else math.pi)
		local splay = (o.splay or 0) * c[1]
		limb(rig, V(x, hip, z), V(x + splay, 0.1, z), o.legR, o.legColor or o.color, name)
		blob(rig, V(o.legR * 2.5, o.legR * 1.3, o.legR * 3), at(x + splay, o.legR * 0.55, z - o.legR * 0.5), o.footColor or o.legColor or o.color, name)
	end
	-- head on a neck
	local neckBase = V(0, legs + h * 0.78, -len * 0.42)
	local head = neckBase + V(0, o.headUp or h * 0.35, -(o.headOut or len * 0.22))
	joint(rig, "head", CFrame.new(neckBase), "head")
	limb(rig, neckBase, head, o.neckR or w * 0.26, o.color, "head")
	local hs = o.head
	blob(rig, hs, CFrame.new(head), o.headColor or o.color, "head")
	if o.snout then
		blob(rig, o.snout, CFrame.new(head + V(0, -hs.Y * 0.14, -hs.Z * 0.42 - o.snout.Z * 0.2)), o.snoutColor or o.belly or o.color, "head")
		blob(rig, V(o.snout.X * 0.4, o.snout.Y * 0.3, o.snout.Z * 0.22), CFrame.new(head + V(0, hs.Y * 0.02, -hs.Z * 0.42 - o.snout.Z * 0.66)), BLACK, "head")
	end
	eyes(rig, head + V(0, hs.Y * 0.18, -hs.Z * 0.34), hs.X * 0.36, hs.X * 0.17, o.eye, "head")
	if o.ears then
		for _, s in { -1, 1 } do
			local e = o.ears
			blob(rig, e, CFrame.new(head + V(hs.X * 0.4 * s, hs.Y * 0.46, hs.Z * 0.1)) * rot(0, 0, -14 * s), o.earColor or o.color, "head")
		end
	end
	if o.tail and o.tail > 0 then
		local tb = V(0, legs + h * 0.72, len * 0.46)
		joint(rig, "tail", CFrame.new(tb), "tail")
		local m = tb + V(0, -o.tail * (o.tailDrop or 0.35), o.tail * 0.55)
		local e = m + V(0, o.tail * (o.tailCurl or 0.05), o.tail * 0.5)
		limb(rig, tb, m, o.tailR or 0.16, o.color, "tail")
		limb(rig, m, e, (o.tailR or 0.16) * 0.8, o.color, "tail")
		if o.tailTip then
			blob(rig, V(1, 1, 1.5) * (o.tailR or 0.16) * 3, CFrame.new(e), o.tailTip, "tail")
		end
	end
	rig.height = math.max(legs + h, head.Y + hs.Y / 2)
	rig.length = len + hs.Z
	return { head = head, mid = mid, neckBase = neckBase }
end

local function stripes(rig, o, color: Color3, count: number)
	for i = 1, count do
		local z = -o.len * 0.4 + o.len * 0.8 * (i - 1) / (count - 1)
		local f = math.sqrt(math.max(0.2, 1 - (z / (o.len * 0.56)) ^ 2))
		blob(rig, V(o.w * 1.1 * f, o.h * 0.9 * f, o.len * 0.035), at(0, o.legs + o.h * 0.68, z), color)
	end
end
local function spots(rig, o, color: Color3, count: number, size: number)
	local rng = Random.new(7)
	for i = 1, count do
		local z = rng:NextNumber(-0.42, 0.42) * o.len
		local a = rng:NextNumber(-78, 78)
		local f = math.sqrt(math.max(0.2, 1 - (z / (o.len * 0.56)) ^ 2))
		local cf = at(0, o.legs + o.h / 2, z) * rot(0, 0, a) * at(0, o.h * 0.53 * f, 0)
		-- the body is an ellipse in cross-section: pull side spots to its real width
		local p = cf.Position
		p = V(p.X * (o.w / o.h), p.Y, p.Z)
		blob(rig, V(size, size * 0.35, size), CFrame.new(p) * rot(0, 0, a), color)
	end
end
local function crest(rig, o, color: Color3, size: Vector3, count: number)
	for i = 1, count do
		local z = -o.len * 0.4 + o.len * 0.75 * (i - 1) / (count - 1)
		blob(rig, size, at(0, o.legs + o.h * 1.02, z), color)
	end
end

-- A snake: a chain of segments that ripple; the front rises when `hood` is given
local function snake(rig, o)
	local n = o.segments
	for i = 1, n do
		local t = (i - 1) / (n - 1)
		local r = o.r * (if t < 0.12 then 0.75 elseif t > 0.6 then 1 - (t - 0.6) * 2 else 1)
		local name = joint(rig, "seg" .. i, CFrame.new(), "seg", i * 0.62, o.r * 1.5 * math.min(1, t * 3))
		local z = o.r * 1.35 * (i - n * 0.35)
		blob(rig, V(r * 2, r * 1.8, o.r * 2.6), at(0, r * 0.9, z), if i % 2 == 0 then o.color else o.color2, name)
	end
	local z0 = o.r * 1.35 * (1 - n * 0.35)
	local rise = o.rise
	joint(rig, "head", at(0, o.r, z0), "head")
	limb(rig, V(0, o.r * 0.8, z0), V(0, rise, z0 - o.r * 0.9), o.r * 0.82, o.color, "head")
	local head = V(0, rise + o.r * 0.3, z0 - o.r * 1.8)
	blob(rig, V(o.r * 1.9, o.r * 1.2, o.r * 2.7), CFrame.new(head), o.color, "head")
	if o.hood then
		blob(rig, V(o.r * 4.4, o.r * 3.6, o.r * 0.8), at(0, rise - o.r * 0.6, z0 - o.r * 0.7), o.hood, "head")
		blob(rig, V(o.r * 3, o.r * 2.6, o.r * 0.6), at(0, rise - o.r * 0.6, z0 - o.r * 1.0), o.color2, "head")
	end
	eyes(rig, head + V(0, o.r * 0.3, -o.r * 0.7), o.r * 0.72, o.r * 0.34, o.eye, "head")
	limb(rig, head + V(0, -o.r * 0.2, -o.r * 1.2), head + V(0, -o.r * 0.25, -o.r * 2.1), o.r * 0.08, rgb(210, 40, 50), "head")
	rig.height = rise + o.r
	rig.length = o.r * 1.35 * n
end

local shapes: { [string]: (any) -> () } = {}

---------------------------------------------------------------- Common
function shapes.junglefowl(rig)
	local red, gold, teal = rgb(150, 44, 26), rgb(230, 140, 44), rgb(26, 84, 72)
	for i, s in { -1, 1 } do
		local name = joint(rig, "leg" .. i, at(0.28 * s, 1.1, 0), "leg", if i == 1 then 0 else math.pi)
		limb(rig, V(0.28 * s, 1.1, 0), V(0.28 * s, 0.1, 0), 0.09, rgb(120, 116, 104), name)
		blob(rig, V(0.4, 0.14, 0.7), at(0.28 * s, 0.08, -0.12), rgb(120, 116, 104), name)
	end
	blob(rig, V(1.2, 1.3, 1.9), at(0, 1.6, 0) * rot(-12, 0, 0), red)
	for _, s in { -1, 1 } do
		blob(rig, V(0.3, 0.9, 1.5), at(0.56 * s, 1.65, 0.12), teal)
	end
	joint(rig, "head", at(0, 1.9, -0.6), "head")
	limb(rig, V(0, 1.8, -0.55), V(0, 2.7, -0.95), 0.32, gold, "head")
	blob(rig, V(0.62, 0.66, 0.72), at(0, 2.85, -1), gold, "head")
	blob(rig, V(0.12, 0.6, 0.8), at(0, 3.2, -0.98), rgb(220, 36, 40), "head")
	blob(rig, V(0.16, 0.4, 0.2), at(0, 2.5, -1.3), rgb(220, 36, 40), "head")
	blob(rig, V(0.2, 0.18, 0.44), at(0, 2.82, -1.42), rgb(240, 200, 90), "head")
	eyes(rig, V(0, 2.92, -1.2), 0.26, 0.13, nil, "head")
	joint(rig, "tail", at(0, 1.9, 0.7), "tail")
	for i = -1, 1 do
		blob(rig, V(0.2, 2, 0.6), at(0.2 * i, 2.5, 1.2) * rot(38, 0, i * 8), if i == 0 then BLACK else teal, "tail")
	end
	rig.height, rig.length = 3.5, 3
end
function shapes.mousedeer(rig)
	local o = { legs = 1.5, len = 2.6, w = 1.1, h = 1.2, color = rgb(158, 98, 54), belly = rgb(238, 224, 200), legR = 0.11, head = V(0.75, 0.8, 1), snout = V(0.4, 0.42, 0.6), ears = V(0.3, 0.6, 0.16), tail = 0.5, tailTip = WHITE, headUp = 0.9, headOut = 0.55, neckR = 0.28 }
	quad(rig, o)
	spots(rig, o, rgb(232, 206, 168), 10, 0.18)
end
function shapes.macaque(rig)
	local o = { legs = 1.35, len = 2.2, w = 1.15, h = 1.2, color = rgb(136, 118, 92), belly = rgb(206, 194, 172), legR = 0.17, head = V(1.05, 1.05, 1), snout = V(0.62, 0.56, 0.5), snoutColor = rgb(222, 176, 146), ears = V(0.4, 0.42, 0.16), earColor = rgb(222, 176, 146), tail = 2.6, tailR = 0.1, tailDrop = -0.2, tailCurl = 0.5, headUp = 0.6, headOut = 0.3 }
	local q = quad(rig, o)
	blob(rig, V(0.7, 0.3, 0.7), CFrame.new(q.head + V(0, 0.5, 0.05)), rgb(104, 88, 66), "head")
end
function shapes.leopardcat(rig)
	local o = { legs = 1.1, len = 2.6, w = 1, h = 1.05, color = rgb(214, 164, 96), belly = rgb(244, 234, 214), legR = 0.16, head = V(0.95, 0.85, 0.9), snout = V(0.5, 0.42, 0.36), ears = V(0.32, 0.5, 0.14), eye = rgb(150, 190, 70), tail = 1.7, tailR = 0.13, tailTip = BLACK, headUp = 0.4, headOut = 0.5 }
	quad(rig, o)
	spots(rig, o, rgb(74, 48, 26), 18, 0.26)
end

---------------------------------------------------------------- Rare
function shapes.pangolin(rig)
	local o = { legs = 0.7, len = 3.2, w = 1.5, h = 1.4, color = rgb(134, 104, 70), legR = 0.24, head = V(0.7, 0.65, 1), snout = V(0.36, 0.34, 0.8), snoutColor = rgb(214, 180, 150), tail = 2.8, tailR = 0.42, tailDrop = 0.12, headUp = -0.15, headOut = 0.6 }
	quad(rig, o)
	for row = 0, 5 do -- overlapping plates
		local z = -1.3 + row * 0.52
		for i = -2, 2 do
			local cf = at(0, 1.35, z) * rot(0, 0, i * 34) * at(0, 0.78, 0) * rot(18, 0, 0)
			blob(rig, V(0.62, 0.16, 0.74), cf, if (row + i) % 2 == 0 then rgb(170, 136, 92) else rgb(112, 84, 54))
		end
	end
end
function shapes.capybara(rig)
	quad(rig, { legs = 0.9, len = 3.6, w = 1.9, h = 1.8, color = rgb(150, 104, 62), belly = rgb(176, 130, 84), legR = 0.24, head = V(1.15, 1.15, 1.5), snout = V(1, 0.95, 0.8), snoutColor = rgb(120, 80, 50), ears = V(0.28, 0.34, 0.16), headUp = 0.4, headOut = 0.7, neckR = 0.62 })
end
function shapes.kingcobra(rig)
	snake(rig, { segments = 15, r = 0.34, rise = 2.5, color = rgb(66, 62, 40), color2 = rgb(200, 184, 120), hood = rgb(84, 76, 46), eye = rgb(240, 180, 40) })
end

---------------------------------------------------------------- Epic
function shapes.wildboar(rig)
	local o = { legs = 1.2, len = 4, w = 1.9, h = 2.1, color = rgb(76, 62, 52), legR = 0.24, head = V(1.3, 1.35, 1.7), snout = V(0.72, 0.72, 0.9), snoutColor = rgb(120, 94, 80), ears = V(0.4, 0.7, 0.18), tail = 0.9, tailR = 0.08, headUp = -0.2, headOut = 0.9, neckR = 0.8 }
	local q = quad(rig, o)
	for _, s in { -1, 1 } do
		cone(rig, V(0.2, 0.8, 0.2), CFrame.new(q.head + V(0.42 * s, -0.12, -1.3)) * rot(-20, 0, -18 * s), IVORY, "head")
	end
	crest(rig, o, rgb(42, 34, 30), V(0.24, 0.7, 0.6), 7)
end
function shapes.cloudedleopard(rig)
	local o = { legs = 1.6, len = 4.2, w = 1.5, h = 1.6, color = rgb(196, 168, 120), belly = rgb(240, 230, 208), legR = 0.26, head = V(1.3, 1.15, 1.25), snout = V(0.75, 0.6, 0.55), ears = V(0.36, 0.42, 0.16), eye = rgb(220, 190, 80), tail = 3.4, tailR = 0.2, tailTip = BLACK, headUp = 0.45, headOut = 0.75 }
	quad(rig, o)
	spots(rig, o, rgb(86, 68, 46), 14, 0.75)
end
function shapes.komodo(rig)
	local o = { legs = 0.8, len = 5, w = 1.8, h = 1.3, color = rgb(104, 98, 80), belly = rgb(146, 136, 108), legR = 0.27, splay = 0.55, stance = 0.44, head = V(1.05, 0.8, 1.5), snout = V(0.8, 0.5, 0.9), snoutColor = rgb(120, 112, 90), eye = rgb(230, 170, 60), tail = 4.6, tailR = 0.36, tailDrop = 0.1, headUp = 0.35, headOut = 1.1, neckR = 0.48 }
	local q = quad(rig, o)
	limb(rig, q.head + V(0, -0.2, -1.2), q.head + V(0, -0.24, -2.2), 0.05, rgb(230, 170, 90), "head")
	crest(rig, o, rgb(78, 72, 58), V(0.3, 0.24, 0.6), 7)
end

---------------------------------------------------------------- Legendary
function shapes.orangutan(rig)
	local fur = rgb(188, 84, 32)
	local o = { legs = 1.7, len = 3, w = 2.5, h = 2.6, color = fur, legR = 0.44, head = V(1.9, 2, 1.6), snout = V(1.1, 0.95, 0.7), snoutColor = rgb(92, 68, 58), footColor = rgb(80, 58, 48), headUp = 1.0, headOut = 0.6, neckR = 0.75, stance = 0.46 }
	local q = quad(rig, o)
	for _, s in { -1, 1 } do -- the big male's cheek pads
		blob(rig, V(0.5, 1.5, 1), CFrame.new(q.head + V(0.95 * s, -0.05, -0.35)), rgb(84, 62, 54), "head")
	end
	blob(rig, V(2.2, 1.8, 0.9), at(0, 2.2, -1.2), rgb(210, 106, 46))
end
function shapes.saltcroc(rig)
	local o = { legs = 0.75, len = 7.4, w = 2.5, h = 1.5, color = rgb(82, 92, 62), belly = rgb(196, 190, 146), legR = 0.36, splay = 0.8, stance = 0.44, head = V(1.7, 0.95, 2), snout = V(1.25, 0.55, 3), snoutColor = rgb(92, 102, 70), eye = rgb(240, 210, 60), tail = 6.4, tailR = 0.5, tailDrop = 0.06, headUp = 0.05, headOut = 1.6, neckR = 0.62 }
	local q = quad(rig, o)
	crest(rig, o, rgb(58, 66, 44), V(0.4, 0.5, 0.7), 9)
	for i = 0, 5 do
		for _, s in { -1, 1 } do
			cone(rig, V(0.13, 0.34, 0.13), CFrame.new(q.head + V(0.5 * s, -0.34, -1.1 - i * 0.36)), WHITE, "head")
		end
	end
end
function shapes.blackpanther(rig)
	quad(rig, { legs = 2, len = 5.2, w = 1.8, h = 1.9, color = rgb(30, 30, 38), belly = rgb(44, 44, 54), legR = 0.32, head = V(1.55, 1.4, 1.5), snout = V(0.9, 0.75, 0.6), snoutColor = rgb(46, 46, 56), ears = V(0.42, 0.44, 0.18), eye = rgb(250, 214, 60), tail = 4, tailR = 0.19, headUp = 0.4, headOut = 1 })
end

---------------------------------------------------------------- Mythic
function shapes.tiger(rig)
	local orange = rgb(230, 126, 38)
	local o = { legs = 2.4, len = 6.4, w = 2.3, h = 2.4, color = orange, belly = rgb(248, 238, 220), legR = 0.42, head = V(2, 1.8, 1.8), snout = V(1.2, 0.95, 0.75), snoutColor = WHITE, ears = V(0.52, 0.55, 0.22), eye = rgb(250, 220, 90), tail = 4.4, tailR = 0.24, tailTip = BLACK, headUp = 0.55, headOut = 1.1 }
	local q = quad(rig, o)
	stripes(rig, o, BLACK, 9)
	for i = -1, 1 do
		blob(rig, V(0.9, 0.12, 0.14), CFrame.new(q.head + V(0, 0.82 - math.abs(i) * 0.08, -0.25 + i * 0.32)), BLACK, "head")
	end
end
function shapes.rhino(rig)
	local grey = rgb(124, 116, 110)
	local o = { legs = 2, len = 7, w = 3.3, h = 3.4, color = grey, belly = rgb(104, 98, 94), legR = 0.62, head = V(1.8, 1.8, 2.8), snout = V(1.3, 1.3, 1.4), snoutColor = grey, ears = V(0.4, 0.8, 0.24), tail = 1.5, tailR = 0.12, tailDrop = 0.7, headUp = -0.5, headOut = 1.8, neckR = 1.1 }
	local q = quad(rig, o)
	cone(rig, V(0.62, 2.2, 0.7), CFrame.new(q.head + V(0, 1.2, -1.75)) * rot(-22, 0, 0), IVORY, "head")
	cone(rig, V(0.5, 1.1, 0.6), CFrame.new(q.head + V(0, 1.15, -0.8)) * rot(-14, 0, 0), IVORY, "head")
	for _, z in { -1.7, 1.5 } do -- the armour folds
		blob(rig, V(3.55, 3.6, 0.35), at(0, 3.75, z), rgb(100, 94, 90))
	end
end

local function trunked(rig, o)
	local q = quad(rig, o)
	-- a trunk in three pieces, and tusks
	local a = q.head + V(0, -0.5 * o.k, -1.1 * o.k)
	local b = a + V(0, -1.6 * o.k, -0.7 * o.k)
	local c = b + V(0, -1.5 * o.k, -0.05 * o.k)
	local d = c + V(0, -0.5 * o.k, -0.7 * o.k)
	limb(rig, a, b, 0.5 * o.k, o.color, "head")
	limb(rig, b, c, 0.4 * o.k, o.color, "head")
	limb(rig, c, d, 0.3 * o.k, o.color, "head")
	for _, s in { -1, 1 } do
		local t0 = q.head + V(0.75 * s * o.k, -0.8 * o.k, -0.9 * o.k)
		local t1 = t0 + V(0.25 * s * o.k, -0.9 * o.tusk, -1.1 * o.tusk)
		local t2 = t1 + V(-0.1 * s * o.k, 0.25 * o.tusk, -1.1 * o.tusk)
		limb(rig, t0, t1, 0.17 * o.k, IVORY, "head")
		limb(rig, t1, t2, 0.12 * o.k, IVORY, "head")
	end
	return q
end
function shapes.elephant(rig)
	local grey = rgb(128, 126, 130)
	local o = { k = 1.1, tusk = 1.2, legs = 3.6, len = 8, w = 4.4, h = 4.6, color = grey, legR = 0.85, head = V(3, 3.2, 2.8), tail = 2.6, tailR = 0.13, tailDrop = 0.8, tailTip = BLACK, headUp = 0.9, headOut = 1.7, neckR = 1.4 }
	local q = trunked(rig, o)
	for _, s in { -1, 1 } do
		blob(rig, V(0.4, 3, 2.5), CFrame.new(q.head + V(1.75 * s, 0, 0.5)) * rot(0, 24 * s, 0), rgb(146, 138, 140), "head")
	end
end

---------------------------------------------------------------- Astral
function shapes.mammoth(rig)
	local fur = rgb(104, 66, 38)
	local o = { k = 1.35, tusk = 2.3, legs = 4, len = 9.4, w = 5.4, h = 5.8, color = fur, belly = rgb(74, 46, 26), legR = 1, footColor = rgb(80, 62, 48), head = V(3.8, 4.4, 3.4), tail = 2, tailR = 0.2, tailDrop = 0.8, headUp = 1.8, headOut = 1.9, neckR = 1.9 }
	local q = trunked(rig, o)
	blob(rig, V(2.6, 1.6, 2.2), CFrame.new(q.head + V(0, 2.1, 0.2)), rgb(74, 46, 26), "head")
	blob(rig, V(4, 2.6, 4), at(0, 9.6, -2), rgb(88, 54, 30)) -- the shoulder hump
	for i = 0, 7 do -- the shaggy skirt
		local s = if i % 2 == 0 then -1 else 1
		blob(rig, V(0.7, 3.2, 1.9), at(2.3 * s, 4.4, -3 + math.floor(i / 2) * 2), rgb(74, 46, 26))
	end
	for _, s in { -1, 1 } do
		blob(rig, V(0.4, 1.6, 1.2), CFrame.new(q.head + V(2 * s, 0, 0.6)), fur, "head")
	end
end
function shapes.titanoboa(rig)
	snake(rig, { segments = 22, r = 1.25, rise = 3.6, color = rgb(78, 88, 48), color2 = rgb(150, 126, 62), eye = rgb(255, 120, 40) })
end

---------------------------------------------------------------- God
function shapes.trex(rig)
	local skin, under = rgb(94, 104, 62), rgb(186, 172, 122)
	for i, s in { -1, 1 } do
		local name = joint(rig, "leg" .. i, at(1.5 * s, 7, 0.6), "leg", if i == 1 then 0 else math.pi)
		blob(rig, V(2, 4.6, 3), at(1.55 * s, 5.8, 0.5) * rot(14, 0, 0), skin, name)
		limb(rig, V(1.55 * s, 4.4, 1.1), V(1.55 * s, 1, 0.4), 0.55, skin, name)
		blob(rig, V(1.7, 0.8, 2.8), at(1.55 * s, 0.45, -0.3), skin, name)
		for c = -1, 1 do
			cone(rig, V(0.3, 0.34, 0.8), at((1.55 * s) + c * 0.5, 0.3, -1.6), IVORY, name)
		end
	end
	blob(rig, V(3.6, 4.4, 8), at(0, 8, 0) * rot(8, 0, 0), skin)
	blob(rig, V(2.9, 3.2, 6.4), at(0, 7.2, -0.6) * rot(8, 0, 0), under)
	joint(rig, "tail", at(0, 7.8, 3.4), "tail")
	for i = 0, 4 do
		blob(rig, V(2.7 - i * 0.48, 2.7 - i * 0.48, 3.6), at(0, 7.7 - i * 0.25, 4.4 + i * 2), skin, "tail")
	end
	joint(rig, "head", at(0, 9.4, -3.4), "head")
	limb(rig, V(0, 9, -3), V(0, 11.8, -5), 1.4, skin, "head")
	blob(rig, V(2.7, 2.5, 3.2), at(0, 12.4, -5.8), skin, "head")
	blob(rig, V(2.1, 1.5, 3.8), at(0, 12.5, -8), skin, "head")
	blob(rig, V(1.8, 0.8, 3.6), at(0, 11.1, -7.6) * rot(-10, 0, 0), under, "head")
	for i = 0, 5 do
		for _, s in { -1, 1 } do
			cone(rig, V(0.22, 0.66, 0.22), at(0.78 * s, 11.75, -6.8 - i * 0.48), WHITE, "head")
		end
	end
	for _, s in { -1, 1 } do
		blob(rig, V(0.5, 0.5, 1), at(0.95 * s, 13.4, -6.6), rgb(70, 78, 46), "head")
		limb(rig, V(1.4 * s, 7.8, -3.4), V(1.5 * s, 6.8, -4.3), 0.28, skin)
		limb(rig, V(1.5 * s, 6.8, -4.3), V(1.4 * s, 6.5, -5), 0.18, skin)
	end
	eyes(rig, V(0, 13, -6.9), 1.08, 0.42, rgb(255, 170, 30), "head")
	for i = 0, 6 do
		blob(rig, V(0.4, 0.9, 1), at(0, 10.2 - i * 0.14, -3 + i * 1.1), rgb(68, 76, 44))
	end
	rig.height, rig.length = 14, 24
end

---------------------------------------------------------------- Singularity
function shapes.brachiosaurus(rig)
	local skin, under = rgb(98, 122, 132), rgb(176, 190, 180)
	local o = { legs = 9, len = 17, w = 8, h = 8.6, color = skin, belly = under, legR = 1.7, head = V(2.2, 2.2, 3), headUp = 0, headOut = 0, neckR = 0.1, tail = 0 }
	-- body and legs from the shared builder; its head is moved to the end of the long neck below
	local before = #rig.parts
	quad(rig, o)
	for i = #rig.parts, before + 1, -1 do
		if rig.parts[i].joint == "head" then
			rig.parts[i].part:Destroy()
			table.remove(rig.parts, i)
		end
	end
	joint(rig, "head", at(0, 16, -7), "head")
	local prev = V(0, 15.5, -6)
	for i = 1, 6 do
		local nextPoint = V(0, 15.5 + i * 3.4, -6 - i * 1.7)
		limb(rig, prev, nextPoint, 2.3 - i * 0.24, skin, "head")
		blob(rig, V(1, 1, 1) * (4.6 - i * 0.46), CFrame.new(nextPoint), skin, "head")
		prev = nextPoint
	end
	blob(rig, V(3, 2.9, 4), CFrame.new(prev + V(0, 0.8, -1.4)), skin, "head")
	blob(rig, V(2.3, 1.6, 3), CFrame.new(prev + V(0, 0.2, -3.4)), under, "head")
	blob(rig, V(1.6, 1.6, 1.8), CFrame.new(prev + V(0, 2.3, -1.2)), skin, "head")
	eyes(rig, prev + V(0, 1.3, -2.4), 1.35, 0.5, rgb(255, 80, 220), "head")
	joint(rig, "tail", at(0, 14, 7.6), "tail")
	for i = 0, 6 do
		blob(rig, V(5 - i * 0.65, 4.6 - i * 0.6, 4.4), at(0, 13.4 - i * 1.1, 8.4 + i * 2.7), skin, "tail")
	end
	for i = 0, 8 do -- a line of lights along the back marks the island's rarest animal
		blob(rig, V(1, 1, 1), at(0, 18.1 - math.abs(i - 4) * 0.35, -6 + i * 1.6), rgb(255, 80, 220), nil, Enum.Material.Neon)
	end
	rig.height, rig.length = 38, 44
end

---------------------------------------------------------------- Fish: they face -Z too, belly at y = 0
local function fish(rig, o)
	local h, w, len = o.h, o.w, o.len
	local y = h / 2 + (o.lift or 0)
	blob(rig, V(w, h, len), at(0, y, 0), o.color, nil, o.material)
	blob(rig, V(w * 0.96, h * 0.6, len * 0.92), at(0, y - h * 0.17, 0), o.belly or o.color)
	-- the back half swings with the tail
	joint(rig, "tail", at(0, y, len * 0.3), "fin")
	blob(rig, V(w * 0.6, h * 0.5, len * 0.42), at(0, y, len * 0.42), o.color, "tail", o.material)
	for _, s in { -1, 1 } do
		blob(rig, V(w * 0.14, h * (o.tailH or 0.62), len * 0.26), at(0, y + s * h * (o.tailH or 0.62) * 0.36, len * 0.64) * rot(-36 * s, 0, 0), o.fin, "tail")
	end
	if o.dorsal then
		blob(rig, V(w * 0.13, o.dorsal, len * (o.dorsalLen or 0.4)), at(0, y + h * 0.48, len * (o.dorsalAt or 0.02)), o.fin)
	end
	if o.anal then
		blob(rig, V(w * 0.13, o.anal, len * (o.analLen or 0.36)), at(0, y - h * 0.44, len * 0.16), o.fin)
	end
	for i, s in { -1, 1 } do
		local name = joint(rig, "side" .. i, at(w * 0.42 * s, y - h * 0.14, -len * 0.18), "paddle", if s == 1 then 0 else math.pi, s)
		blob(rig, V(len * 0.2, h * 0.08, len * 0.13), at((w * 0.42 + len * 0.08) * s, y - h * 0.18, -len * 0.14) * rot(0, -28 * s, -24 * s), o.fin, name)
	end
	eyes(rig, V(0, y + h * 0.12, -len * 0.38), w * 0.34, math.max(0.12, h * (o.eyeSize or 0.13)), o.eye or BLACK, nil :: any)
	blob(rig, V(w * 0.5, h * 0.1, len * 0.08), at(0, y - h * 0.08, -len * 0.48), o.mouth or rgb(60, 44, 40))
	rig.height, rig.length = h + (o.lift or 0) + (o.dorsal or 0) * 0.5, len * 1.5
	return y
end
function shapes.climbingperch(rig)
	fish(rig, { len = 1.9, h = 0.85, w = 0.5, color = rgb(122, 124, 70), belly = rgb(206, 196, 140), fin = rgb(96, 88, 48), dorsal = 0.42, dorsalLen = 0.66, anal = 0.3, eye = rgb(220, 90, 40) })
end
function shapes.snakehead(rig)
	local y = fish(rig, { len = 3, h = 0.72, w = 0.62, color = rgb(74, 62, 44), belly = rgb(214, 204, 176), fin = rgb(58, 48, 36), dorsal = 0.36, dorsalLen = 0.7, dorsalAt = 0.1, anal = 0.28, analLen = 0.5 })
	for i = 0, 6 do
		blob(rig, V(0.6, 0.36, 0.14), at(0, y + 0.06, -0.8 + i * 0.32) * rot(24, 0, 0), rgb(40, 32, 24))
	end
end
function shapes.gourami(rig)
	local y = fish(rig, { len = 2.5, h = 1.6, w = 0.6, color = rgb(196, 176, 128), belly = rgb(232, 218, 180), fin = rgb(222, 150, 74), dorsal = 0.6, dorsalLen = 0.5, dorsalAt = 0.12, anal = 0.7, analLen = 0.55 })
	for i = 0, 3 do
		blob(rig, V(0.62, 1.2, 0.1), at(0, y, -0.5 + i * 0.36), rgb(150, 126, 84))
	end
	for _, s in { -1, 1 } do -- the long feelers
		limb(rig, V(0.12 * s, 0.4, -0.7), V(0.3 * s, -0.1, 0.5), 0.03, rgb(222, 150, 74))
	end
end
function shapes.featherback(rig)
	local y = fish(rig, { len = 3, h = 1.45, w = 0.42, color = rgb(188, 192, 200), belly = rgb(222, 224, 230), fin = rgb(120, 124, 136), anal = 0.55, analLen = 0.9, tailH = 0.4, material = Enum.Material.Metal })
	for i = 0, 4 do
		for _, s in { -1, 1 } do
			blob(rig, V(0.06, 0.34, 0.34), at(0.19 * s, y - 0.16, -0.3 + i * 0.38), rgb(236, 238, 242))
			blob(rig, V(0.08, 0.24, 0.24), at(0.19 * s, y - 0.16, -0.3 + i * 0.38), rgb(34, 34, 42))
		end
	end
end
function shapes.arowana(rig)
	local y = fish(rig, { len = 3.9, h = 1.15, w = 0.62, color = rgb(214, 64, 34), belly = rgb(250, 176, 70), fin = rgb(190, 34, 30), dorsal = 0.5, dorsalLen = 0.26, dorsalAt = 0.3, anal = 0.56, analLen = 0.34, eye = rgb(255, 236, 160) })
	for row = 0, 1 do -- big gold scales
		for i = 0, 6 do
			for _, s in { -1, 1 } do
				blob(rig, V(0.12, 0.36, 0.42), at(0.27 * s, y + 0.2 - row * 0.36, -0.95 + i * 0.38 + row * 0.18), if (i + row) % 2 == 0 then rgb(255, 190, 84) else rgb(236, 110, 46), nil, Enum.Material.Foil)
			end
		end
	end
	for _, s in { -1, 1 } do
		limb(rig, V(0.1 * s, y - 0.2, -1.9), V(0.16 * s, y - 0.1, -2.4), 0.04, rgb(250, 176, 70))
	end
end
function shapes.stingray(rig)
	local skin = rgb(134, 104, 74)
	blob(rig, V(4.4, 0.6, 4.6), at(0, 0.4, 0), skin)
	blob(rig, V(4.2, 0.36, 4.4), at(0, 0.22, 0), rgb(236, 226, 206))
	blob(rig, V(1.5, 0.9, 2.4), at(0, 0.62, -0.3), rgb(116, 88, 62))
	for i, s in { -1, 1 } do
		local name = joint(rig, "side" .. i, at(1.5 * s, 0.4, 0), "paddle", if s == 1 then 0 else math.pi, s)
		blob(rig, V(1.8, 0.24, 3.4), at(2.1 * s, 0.4, 0.1), skin, name)
	end
	eyes(rig, V(0, 1.0, -0.95), 0.46, 0.3, rgb(240, 200, 90), nil :: any)
	joint(rig, "tail", at(0, 0.45, 2), "fin")
	limb(rig, V(0, 0.45, 2), V(0, 0.5, 4.4), 0.14, rgb(100, 76, 54), "tail")
	limb(rig, V(0, 0.5, 4.4), V(0, 0.55, 6.6), 0.07, rgb(80, 60, 44), "tail")
	cone(rig, V(0.12, 0.5, 0.9), at(0, 0.78, 3.6) * rot(28, 0, 0), IVORY, "tail")
	rig.height, rig.length = 1.2, 9
end
function shapes.mekongcatfish(rig)
	local y = fish(rig, { len = 6.6, h = 1.9, w = 1.7, color = rgb(104, 118, 134), belly = rgb(226, 226, 220), fin = rgb(74, 84, 98), dorsal = 0.9, dorsalLen = 0.16, dorsalAt = -0.08, anal = 0.6, analLen = 0.3, eyeSize = 0.1 })
	blob(rig, V(1.9, 1.1, 1.8), at(0, y - 0.1, -2.5), rgb(112, 126, 142))
	for _, s in { -1, 1 } do
		limb(rig, V(0.4 * s, y - 0.1, -2.9), V(1.2 * s, y - 0.5, -4), 0.07, rgb(74, 84, 98))
		limb(rig, V(0.25 * s, y - 0.3, -2.9), V(0.55 * s, y - 0.9, -3.7), 0.06, rgb(74, 84, 98))
	end
end
function shapes.coelacanth(rig)
	local blue = rgb(52, 74, 132)
	local y = fish(rig, { len = 5, h = 1.8, w = 1.2, color = blue, belly = rgb(78, 104, 164), fin = rgb(36, 52, 98), dorsal = 0.9, dorsalLen = 0.2, dorsalAt = -0.08, eye = rgb(190, 255, 200), eyeSize = 0.17, tailH = 0.8 })
	for _, f in { { 0.4, -1.1 }, { 0.36, 0.6 } } do -- fins on stalks, like little legs
		for _, s in { -1, 1 } do
			limb(rig, V(f[1] * 0.6 * s, y - 0.35, f[2]), V((f[1] + 0.36) * s, y - 1, f[2] + 0.4), 0.17, blue)
			blob(rig, V(0.8, 0.2, 1), at((f[1] + 0.5) * s, y - 1.04, f[2] + 0.6) * rot(0, 0, -30 * s), rgb(36, 52, 98))
		end
	end
	local rng = Random.new(5)
	for _ = 1, 16 do
		local s = if rng:NextNumber() < 0.5 then -1 else 1
		local z = rng:NextNumber(-1.7, 1.6)
		local k = math.sqrt(math.max(0.15, 1 - (z / 2.5) ^ 2))
		blob(rig, V(0.1, 0.24, 0.3), at(0.56 * s * k, y + rng:NextNumber(-0.4, 0.5) * k, z), rgb(222, 232, 246))
	end
end
function shapes.dunkleosteus(rig)
	local plate, dark = rgb(122, 112, 92), rgb(84, 76, 62)
	local y = fish(rig, { len = 8.4, h = 2.9, w = 2.5, color = rgb(92, 104, 108), belly = rgb(186, 184, 168), fin = rgb(66, 74, 80), dorsal = 1.1, dorsalLen = 0.24, dorsalAt = 0.12, eyeSize = 0.01 })
	blob(rig, V(2.9, 3.2, 3.2), at(0, y + 0.1, -2.6), plate, nil, Enum.Material.Slate) -- the armoured head
	blob(rig, V(2.7, 1.2, 2.6), at(0, y - 1.1, -3) * rot(-10, 0, 0), dark, nil, Enum.Material.Slate)
	for i = -1, 1 do
		blob(rig, V(3, 0.24, 0.5), at(0, y + 1.2 - math.abs(i) * 0.2, -2.6 + i * 0.9), dark)
	end
	for _, s in { -1, 1 } do -- blades of bone instead of teeth
		cone(rig, V(0.4, 1.3, 0.5), at(0.6 * s, y - 0.7, -3.95) * rot(-8, 0, 0), IVORY)
		cone(rig, V(0.4, 1, 0.5), at(0.62 * s, y - 1.25, -4) * rot(170, 0, 0), IVORY)
		blob(rig, V(0.3, 0.8, 0.8), at(1.22 * s, y + 0.6, -3.1), dark)
		blob(rig, V(0.34, 0.46, 0.46), at(1.3 * s, y + 0.6, -3.14), rgb(255, 170, 40))
	end
end
function shapes.leviathan(rig)
	local deep, glow = rgb(34, 40, 92), rgb(150, 220, 255)
	for i = 1, 16 do
		local t = (i - 1) / 15
		local r = 1.15 * (if t < 0.1 then 0.85 else 1 - t * 0.78)
		local name = joint(rig, "seg" .. i, CFrame.new(), "seg", i * 0.5, 0.95 * math.min(1, t * 2.5))
		local z = -4.6 + i * 1.15
		blob(rig, V(r * 1.7, r * 2, 1.9), at(0, 1.4, z), if i % 2 == 0 then deep else rgb(48, 58, 124), name)
		blob(rig, V(0.12, r * 1.3, 1.3), at(0, 1.4 + r * 1.25, z), rgb(96, 110, 220), name)
		for _, s in { -1, 1 } do
			blob(rig, V(0.2, 0.3, 0.3), at(r * 0.84 * s, 1.4, z), glow, name, NEON_MATERIAL)
		end
	end
	joint(rig, "head", at(0, 1.4, -3.6), "head")
	blob(rig, V(2.1, 1.9, 3), at(0, 1.5, -4.8), deep, "head")
	blob(rig, V(1.6, 0.7, 2.3), at(0, 0.75, -5.2) * rot(-8, 0, 0), rgb(48, 58, 124), "head")
	eyes(rig, V(0, 1.9, -5.4), 0.8, 0.5, glow, "head")
	for _, s in { -1, 1 } do
		blob(rig, V(0.2, 2, 0.7), at(0.9 * s, 2.4, -3.8) * rot(34, 0, -24 * s), rgb(96, 110, 220), "head")
		for i = 0, 3 do
			cone(rig, V(0.14, 0.44, 0.14), at(0.55 * s, 0.98, -5 - i * 0.36), WHITE, "head")
		end
	end
	blob(rig, V(0.9, 0.9, 0.9), at(0, 3.2, -5.9), rgb(230, 244, 255), "head", NEON_MATERIAL) -- the moon it carries
	limb(rig, V(0, 2.2, -4.9), V(0, 3, -5.7), 0.07, deep, "head")
	rig.height, rig.length = 3.6, 20
end

----------------------------------------------------------------------------------------------------
function AnimalModels.has(id: string): boolean
	return shapes[id] ~= nil
end

function AnimalModels.build(id: string, scale: number?)
	local rig = newRig(id)
	local shape = shapes[id]
	if shape then
		shape(rig)
	else
		quad(rig, { legs = 1.5, len = 3, w = 1.4, h = 1.5, color = rgb(150, 150, 150), legR = 0.2, head = V(1, 1, 1) })
	end
	local k = scale or 1
	if k ~= 1 then
		for _, entry in rig.parts do
			entry.part.Size *= k
			entry.rest = CFrame.new(entry.rest.Position * k) * entry.rest.Rotation
		end
		for _, j in rig.joints do
			j.pivot = CFrame.new(j.pivot.Position * k) * j.pivot.Rotation
			if j.kind == "seg" then
				j.amp *= k
			end
		end
		rig.height *= k
		rig.length *= k
	end
	return rig
end

-- `base`: the ground point under the animal, facing its way. `moves`: [joint name] = CFrame applied at the joint.
function AnimalModels.pose(rig, base: CFrame, moves: { [string]: CFrame }?, partsOut: { BasePart }?, framesOut: { CFrame }?)
	local ready = {}
	for name, j in rig.joints do
		local m = moves and moves[name]
		if m then
			ready[name] = base * j.pivot * m * j.pivot:Inverse()
		end
	end
	for _, entry in rig.parts do
		local cf = (ready[entry.joint] or base) * entry.rest
		if partsOut and framesOut then
			table.insert(partsOut, entry.part)
			table.insert(framesOut, cf)
		else
			entry.part.CFrame = cf
		end
	end
end

-- a fish on show at a camp: a glass tank standing on the bed. Pivot on the ground, unseen PrimaryPart "Head" on top.
function AnimalModels.tank(id: string): Model
	local model = Instance.new("Model")
	model.Name = id
	local function part(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, transparency: number)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material
		p.Transparency = transparency
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end
	local wood = rgb(96, 64, 40)
	part("Base", V(5.6, 0.5, 3.4), at(0, 0.25, 0), wood, Enum.Material.Wood, 0)
	part("Gravel", V(5.1, 0.25, 2.9), at(0, 0.62, 0), rgb(206, 186, 140), Enum.Material.Sand, 0)
	part("Water", V(5.1, 2.5, 2.9), at(0, 1.9, 0), rgb(96, 190, 220), Enum.Material.Glass, 0.62)
	for _, x in { -2.6, 2.6 } do
		for _, z in { -1.5, 1.5 } do
			part("Post", V(0.22, 2.9, 0.22), at(x, 1.95, z), wood, Enum.Material.Wood, 0)
		end
	end
	part("Rim", V(5.5, 0.2, 0.24), at(0, 3.3, 1.5), wood, Enum.Material.Wood, 0)
	part("Rim", V(5.5, 0.2, 0.24), at(0, 3.3, -1.5), wood, Enum.Material.Wood, 0)
	local rig = AnimalModels.build(id)
	local fit = math.min(4.2 / rig.length, 1.9 / rig.height, 1.4)
	rig.model:Destroy()
	rig = AnimalModels.build(id, fit)
	AnimalModels.pose(rig, at(0, 1.9 - rig.height / 2, 0) * rot(0, 90, 0))
	for _, entry in rig.parts do
		entry.part.Parent = model
	end
	rig.model:Destroy()
	local top = part("Head", V(1, 1, 1), at(0, 3.6, 0), wood, Enum.Material.Wood, 1)
	top.PivotOffset = top.CFrame:Inverse()
	model.PrimaryPart = top
	return model
end

return AnimalModels
