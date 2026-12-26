-- The camps, the hub and the signposts as players see them. The server's plain blocks stay what you stand on and bump into;
-- this draws the real thing in their place, on this device only: everything near you, only the big pieces further away.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local MeshKit = require(Shared:WaitForChild("MeshKit"))
local Quality = require(Shared:WaitForChild("Quality"))
local Eye = require(Shared:WaitForChild("Eye"))

MeshKit.wait()
local rgb = Color3.fromRGB
local M = Enum.Material
local V3, CF = Vector3.new, CFrame.new
local NEAR = { 70, 120, 175 } -- how close to a camp its small things appear, by quality level
local DECK = 5

local stage = Instance.new("Folder")
stage.Name = "Scenery"
stage.Parent = workspace
local world = workspace:WaitForChild("World")
local HUB = world:GetAttribute("Hub") :: Vector3

-- one shape, standing on `at`. `scale`: a number or a Vector3
local function put(parent: Instance, name: string, at: CFrame, scale: any, props: any?): MeshPart
	local part = MeshKit.clone(name)
	local middle = part:GetAttribute("Centre") :: Vector3
	scale = scale or 1
	part.Size *= scale
	part.CFrame = at * CF(middle * scale)
	part.CastShadow = false
	for key, value in props or {} do
		(part :: any)[key] = value
	end
	part.Parent = parent
	return part
end
local SOLID = { CanCollide = true }
-- a plain block hidden inside a shape: it throws the shadow, for a hundredth of the work
local function core(parent: Instance, at: CFrame, size: Vector3, color: Color3?)
	local part = Instance.new("Part")
	part.Name = "Core"
	part.Size = size
	part.CFrame = at
	part.Color = color or rgb(52, 36, 26)
	part.Material = M.SmoothPlastic
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
	part.Parent = parent
	return part
end

----------------------------------------------------------------------------------------------------
-- flames and lamps
----------------------------------------------------------------------------------------------------
local FIRE = rgb(255, 160, 74)
local function lamp(part: BasePart, range: number, power: number): PointLight
	local light = Instance.new("PointLight")
	light.Color = FIRE
	light.Range = range
	light.Brightness = power
	light.Enabled = false
	light.Parent = part
	return light
end
local function sparks(part: BasePart, rate: number)
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(rgb(255, 214, 110), rgb(255, 92, 30))
	e.LightEmission = 1
	e.LightInfluence = 0
	e.Brightness = 3
	e.Size = NumberSequence.new(0.16, 0.05)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.2), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(0.8, 1.7)
	e.Speed = NumberRange.new(2, 5)
	e.SpreadAngle = Vector2.new(22, 22)
	e.Acceleration = V3(0.6, 1.5, 0.3)
	e.Rate = rate
	e.Parent = part
end

----------------------------------------------------------------------------------------------------
-- a camp
----------------------------------------------------------------------------------------------------
local GOLD, MARBLE, MARBLE_DARK = rgb(255, 200, 74), rgb(252, 248, 240), rgb(206, 196, 180)
local GILT = {
	Deck = { MARBLE, M.Marble }, Ramp = { MARBLE, M.Marble }, Planter = { MARBLE_DARK, M.Marble }, Pillar = { MARBLE_DARK, M.Marble },
	Post = { GOLD, M.Metal }, Rope = { GOLD, M.Metal }, Rail = { GOLD, M.Metal }, Fence = { GOLD, M.Metal }, Sign = { GOLD, M.Metal },
}
local HIDE = { Planter = true, Stilt = true, Post = true, Tent = true, SignPost = true, SignBoard = true, Rail = true, Gate = true }
local UNDER = rgb(58, 40, 28) -- what shows between the boards

local camps = {}
local function restyle(block: Instance)
	if not block:IsA("BasePart") then
		return
	end
	if block.Name == "Deck" or block.Name == "Ramp" then
		block.Color, block.Material = UNDER, M.Wood
	elseif block.Name == "Crate" then
		block.Color, block.Material = UNDER, M.SmoothPlastic
		block:SetAttribute("Full", block:GetAttribute("Full") or block.Size)
		block.Size = block:GetAttribute("Full") * 0.88 -- inside the boards
	elseif HIDE[block.Name] or block.Name:match("^Bed%d+$") then
		block.LocalTransparencyModifier = 1
		block.CastShadow = false
	end
end

local function drawBed(camp, bed: BasePart)
	local index = tonumber(bed.Name:match("%d+")) :: number
	if camp.lids[index] then
		camp.lids[index]:Destroy()
		camp.lids[index] = nil
	end
	if bed:GetAttribute("Locked") then
		camp.lids[index] = put(camp.far, "cLocked", bed.CFrame * CF(0, -1.1, 0), 1)
	end
end

local function build(camp)
	local plot = camp.plot
	local deck = plot:FindFirstChild("Deck") :: BasePart?
	if camp.far then
		camp.far:Destroy()
		camp.near:Destroy()
	end
	camp.far, camp.near, camp.lids, camp.flames, camp.lights = Instance.new("Folder"), Instance.new("Folder"), {}, {}, {}
	if not deck then
		return
	end
	local ground = deck.CFrame * CF(0, 0.5 - DECK, 0)
	camp.at = ground.Position
	local gilded = plot:GetAttribute("Gilded") == true
	local function piece(parent: Instance, name: string, at: CFrame, scale: any, props: any?)
		local look = gilded and GILT[name]
		local part = put(parent, "c" .. name .. (if look then "N" else ""), at, scale, props)
		if look then
			part.Color, part.Material = look[1], look[2]
		end
		return part
	end
	local function flame(parent: Instance, name: string, at: CFrame, scale: number, range: number, power: number, rate: number)
		local part = put(parent, name, at, scale)
		table.insert(camp.flames, { part, part.CFrame, math.random() * 60 })
		table.insert(camp.lights, { lamp(part, range, power), power })
		if rate > 0 then
			sparks(part, rate)
		end
	end
	local far, near = camp.far, camp.near
	-- what you see from anywhere on the meadow
	piece(far, "Deck", ground * CF(0, DECK, 0), 1)
	for _, block in plot:GetChildren() do
		if block:IsA("BasePart") then
			if block.Name == "Ramp" then
				piece(far, "Ramp", block.CFrame * CF(0, 0.5, 0), 1)
			elseif block.Name == "Stilt" then
				piece(far, "Pillar", block.CFrame * CF(0, -block.Size.Y / 2, 0), 1)
			elseif block.Name == "Planter" then
				piece(far, "Planter", block.CFrame * CF(0, -0.5, 0), 1)
				put(far, "cSoil", block.CFrame * CF(0, -0.5, 0), 1)
			elseif block.Name == "Crate" then
				local full = (block:GetAttribute("Full") or block.Size).Y
				put(far, "cCrate", block.CFrame * CF(0, -full / 2, 0), full / 4)
			elseif block.Name == "SignBoard" then
				piece(far, "Sign", block.CFrame, 1)
				core(far, block.CFrame * CF(0, 0, 0.08), V3(10.6, 3, 0.12))
			end
		end
	end
	local tent = ground * CF(-14, DECK + 0.05, 13.4)
	put(far, "cTent", tent, 0.84)
	for _, side in { -1, 1 } do
		core(far, tent * CF(side * 2.1, 2.7, 0) * CFrame.Angles(0, 0, side * -0.873), V3(7, 0.05, 10.2), rgb(214, 198, 158))
	end
	local pen = plot:FindFirstChild("Pen")
	for _, block in if pen then pen:GetChildren() else {} do
		if block.Name == "Post" or block.Name == "Gate" then
			piece(far, "Fence", block.CFrame * CF(0, -block.Size.Y / 2, 0), block.Size.Y / 4.4)
		elseif block.Name == "Rail" then
			piece(far, "Rail", block.CFrame, V3(1, 1, block.Size.Z))
		end
	end
	for _, bed in plot.Beds:GetChildren() do
		if bed:IsA("BasePart") then
			drawBed(camp, bed)
		end
	end
	for _, x in { -8, 8 } do
		put(far, "cTorch", ground * CF(x, DECK, -19), 1)
		core(far, ground * CF(x, DECK + 3, -19), V3(0.22, 6, 0.22))
		flame(far, "cTorchG", ground * CF(x, DECK, -19), 1, 20, 1.6, 5)
	end
	-- what you see when you are there
	local function rope(x0: number, z0: number, x1: number, z1: number)
		local a, b = (ground * CF(x0, DECK + 2.8, z0)).Position, (ground * CF(x1, DECK + 2.8, z1)).Position
		piece(near, "Rope", CFrame.lookAt((a + b) / 2, b), V3(1, 0.9, (b - a).Magnitude))
	end
	for _, side in { -1, 1 } do
		local x = side * 23
		for i, z in { -19, -6.3, 6.3, 19 } do
			piece(near, "Post", ground * CF(x, DECK, z), 1)
			if i > 1 then
				rope(x, ({ -19, -6.3, 6.3 })[i - 1], x, z)
			end
		end
		rope(x, -19, side * 8, -19)
		piece(near, "Post", ground * CF(side * 10, DECK, 19), 1)
		rope(x, 19, side * 10, 19)
		-- a lamp on each corner
		for _, z in { -19, 19 } do
			put(near, "cLantern", ground * CF(x, DECK + 3.45, z), 1)
			flame(near, "cLanternG", ground * CF(x, DECK + 3.45, z), 1, 14, 1.1, 0)
		end
		put(near, "cPot", ground * CF(side * 12, DECK, -17.7) * CFrame.Angles(0, side, 0), 0.95)
		core(near, ground * CF(side * 12, DECK + 0.8, -17.7), V3(1.1, 1.3, 1.1))
		local hay = ground * CF(side * 37.6, 0, 60) * CFrame.Angles(0, math.pi / 2 + side * 0.12, 0) -- outside the fence: big animals fill the pen
		put(near, "cHay", hay, 1, SOLID)
		core(near, hay * CF(0, 1.1, 0), V3(3.4, 1.5, 1.5))
	end
	for _, b in { { 12.4, 16.2, 0.9 }, { 21, 16.8, 0.8 } } do
		put(near, "cBarrel", ground * CF(b[1], DECK, b[2]) * CFrame.Angles(0, b[1], 0), b[3], SOLID)
		core(near, ground * CF(b[1], DECK + 1.4 * b[3], b[2]), V3(1.6, 2.7, 1.6) * b[3])
	end
	put(near, "cTable", ground * CF(5.6, DECK, 15.4), 0.95, SOLID)
	core(near, ground * CF(5.6, DECK + 2.47, 15.4), V3(5, 0.14, 2.5))
	put(near, "cTrough", ground * CF(0, 0, 71), 1, SOLID)
	core(near, ground * CF(0, 0.75, 71), V3(6, 1, 1.5))
	put(near, "cFire", ground * CF(17.5, 0.1, -29.5), 1)
	flame(near, "cFireG", ground * CF(17.5, 0.1, -29.5), 1, 30, 2.2, 14)
	camp.flags = put(near, "cFlags", ground * CF(0, DECK + 6.4, -19), V3(0.66, 0.9, 1))
	camp.flagsAt = camp.flags.CFrame

	far.Parent = stage
	camp.shown = nil
end

local function follow(plot: Instance)
	local camp = { plot = plot, dirty = true }
	table.insert(camps, camp)
	for _, block in plot:GetDescendants() do
		restyle(block)
	end
	plot.DescendantAdded:Connect(function(block)
		restyle(block)
		if block:IsA("BasePart") and (block.Name == "Deck" or HIDE[block.Name] or block.Name == "Ramp" or block.Name:match("^Bed")) then
			camp.dirty = true -- streamed in again
		end
	end)
	plot.DescendantRemoving:Connect(function(block)
		if block.Name == "Deck" then
			camp.dirty = true
		end
	end)
	plot:GetAttributeChangedSignal("Gilded"):Connect(function()
		camp.dirty = true
	end)
	local beds = plot:WaitForChild("Beds")
	local function watch(bed: Instance)
		if bed:IsA("BasePart") then
			bed:GetAttributeChangedSignal("Locked"):Connect(function()
				if camp.far and not camp.dirty then
					drawBed(camp, bed)
				end
			end)
		end
	end
	beds.ChildAdded:Connect(watch)
	for _, bed in beds:GetChildren() do
		watch(bed)
	end
end
local plots = world:WaitForChild("Plots")
for _, plot in plots:GetChildren() do
	task.spawn(follow, plot)
end
plots.ChildAdded:Connect(follow)

----------------------------------------------------------------------------------------------------
-- the hub, the boards and the signposts
----------------------------------------------------------------------------------------------------
local function dress(holder: Instance, name: string, shape: string, hide)
	local function one(model: Instance)
		task.spawn(function()
			local board = model:WaitForChild("Board", 60)
			if not board then
				return
			end
			local function clean(block: Instance)
				if block:IsA("BasePart") and hide[block.Name] then
					block.LocalTransparencyModifier = 1
					block.CastShadow = false
				end
			end
			for _, block in model:GetChildren() do
				clean(block)
			end
			model.ChildAdded:Connect(clean)
			put(stage, shape, (board :: BasePart).CFrame, 1) -- the board itself throws the shadow
		end)
	end
	holder.ChildAdded:Connect(one)
	for _, model in holder:GetChildren() do
		one(model)
	end
end
task.spawn(function()
	dress(world:WaitForChild("Boards"), "Boards", "cBoard", { Post = true, Beam = true })
	dress(world:WaitForChild("Signs"), "Signs", "cWay", { Post = true, Cap = true })
end)
task.spawn(function()
	local disc = world:WaitForChild("Hub", 60)
	if disc then
		disc.Color, disc.Material = rgb(84, 80, 66), M.SmoothPlastic
	end
end)
put(stage, "cHub", CF(HUB + V3(0, 1, 0)), 1)

-- the home tree: in flower all year, the one thing in the jungle that is this colour, so you can always find the way back
local TREE = 1.55
local tree = CF(HUB + V3(0, 1, 0)) * CFrame.Angles(0, 0.6, 0)
put(stage, "BlossomT", tree * CF(0, -0.6, 0), TREE)
put(stage, "BlossomS", tree * CF(0, -0.6, 0), TREE, { CastShadow = true, Color = rgb(255, 150, 220) })
local crown = put(stage, "BlossomC", tree * CF(0, -0.6, 0), TREE, { Color = rgb(255, 162, 206) })
local trunk = Instance.new("Part")
trunk.Name = "HomeTrunk"
trunk.Shape = Enum.PartType.Cylinder
trunk.Size = V3(24, 5, 5)
trunk.CFrame = tree * CF(0, 12, 0) * CFrame.Angles(0, 0, math.pi / 2)
trunk.Transparency = 1
trunk.Anchored = true
trunk.CanQuery = false
trunk.Parent = stage
-- petals: pale leaves turning down from the crown
local petals = {}
local petalMiddle = MeshKit.centre("uLeaf")
for i = 1, 22 do
	local p = put(stage, "uLeaf", CF(0, 30000, 0), 0.62, { Color = if i % 3 == 0 then rgb(255, 214, 230) else rgb(255, 160, 202) })
	petals[i] = { p, math.random() * 40, math.random() * math.pi * 2, 4 + math.sqrt(math.random()) * 17 }
end
-- lamps hanging in the home tree
local hubLights = {}
for i = 0, 5 do
	local a = i / 6 * math.pi * 2 + 0.3
	local top = crown.Position.Y - crown.Size.Y * 0.36
	local r = 10 + (i % 2) * 3.5
	local at = CF(HUB.X + math.cos(a) * r, top - 6 - (i % 3) * 1.6, HUB.Z + math.sin(a) * r)
	put(stage, "cLantern", at, 1.5)
	local glow = put(stage, "cLanternG", at, 1.5)
	put(stage, "cRopeN", at * CF(0, 6.4, 0) * CFrame.Angles(math.pi / 2, 0, 0), V3(0.5, 0.05, 9), { Color = rgb(150, 122, 78) })
	table.insert(hubLights, { lamp(glow, 22, 1.5), 1.5 })
end

----------------------------------------------------------------------------------------------------
-- the sea beyond the edge of the map, so the horizon is water and not the end of the world
----------------------------------------------------------------------------------------------------
local EDGE, WIDE = 2304, 6144
for _, side in { { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } } do
	local slab = Instance.new("Part")
	slab.Name = "FarSea"
	slab.Anchored = true
	slab.CanCollide, slab.CanQuery, slab.CanTouch, slab.CastShadow = false, false, false, false
	slab.Material = M.SmoothPlastic
	slab.Color = rgb(40, 176, 200)
	slab.Reflectance = 0.12
	slab.Size = V3(2048, 1, 2048)
	-- the two long sides also fill the corners
	local along = if side[1] == 0 then EDGE * 2 + WIDE * 2 else EDGE * 2
	slab.CFrame = CF(side[1] * (EDGE + WIDE / 2), -1.4, side[2] * (EDGE + WIDE / 2)) * CFrame.Angles(0, if side[1] == 0 then 0 else math.pi / 2, 0)
	local mesh = Instance.new("BlockMesh")
	mesh.Scale = V3(along / 2048, 1, WIDE / 2048)
	mesh.Parent = slab
	slab.Parent = stage
end

----------------------------------------------------------------------------------------------------
-- the waterfall and the volcano: drawn whatever the distance, so they can be seen from the whole island
----------------------------------------------------------------------------------------------------
local FALL, FALL_WAY = V3(-286.9, 0, -305.9), V3(0.9112, 0, 0.4119)
local ACROSS = V3(-FALL_WAY.Z, 0, FALL_WAY.X)
local fall = put(stage, "cFall", CF(FALL), 1, { Transparency = 0.06 })
local strands = put(stage, "cStrands", CF(FALL), 1, { Transparency = 0.45 })
local fallAt, strandsAt = fall.CFrame, strands.CFrame
local foam = put(stage, "cFoam", CF(FALL), 1)
local rainbow = put(stage, "cRainbow", CF(FALL), 1, { Transparency = 0.86 })
local foamAt = foam.CFrame
local running = {} -- the moving water: puffs of foam running down two bands
do
	local anchor = Instance.new("Part")
	anchor.Name = "Falls"
	anchor.Size = Vector3.one
	anchor.CFrame = CF(FALL)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.CastShadow = false, false, false, false
	anchor.Parent = stage
	-- { along the way, height } from the lip to the lake
	local line = { { -64, 100 }, { -36, 90 }, { -15, 72.5 }, { 3.6, 0 } }
	local pins = {}
	for i, p in line do
		local at = FALL + FALL_WAY * p[1] + V3(0, p[2], 0)
		local q = line[i + 1] or line[i - 1]
		local ahead = (FALL_WAY * (q[1] - p[1]) + V3(0, q[2] - p[2], 0)).Unit * (if line[i + 1] then 1 else -1)
		local pin = Instance.new("Attachment")
		pin.Parent = anchor
		pin.WorldCFrame = CFrame.fromMatrix(at, ahead, ACROSS, ahead:Cross(ACROSS))
		pins[i] = pin
	end
	for i = 1, #pins - 1 do
		local length = (pins[i + 1].WorldPosition - pins[i].WorldPosition).Magnitude
		for layer = 1, 2 do
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1 = pins[i], pins[i + 1]
			beam.Texture = "rbxasset://textures/particles/smoke_main.dds"
			beam.TextureMode = Enum.TextureMode.Wrap
			beam.TextureLength = if layer == 1 then 21 else 13
			beam.TextureSpeed = (if layer == 1 then 1.5 else 2.7) * (if i == #pins - 1 then 1 else 0.6)
			beam.Width0 = ({ 15, 19, 24 })[i] * (if layer == 1 then 1 else 0.62)
			beam.Width1 = ({ 19, 24, 32 })[i] * (if layer == 1 then 1 else 0.62)
			beam.Segments = math.max(1, length // 12)
			beam.CurveSize0, beam.CurveSize1 = 0, 0
			beam.FaceCamera = false
			beam.LightEmission, beam.LightInfluence = 0.5, 0.6
			beam.Color = ColorSequence.new(rgb(244, 252, 255))
			beam.Transparency = NumberSequence.new(if layer == 1 then 0.12 else 0.3)
			beam.ZOffset = layer * 0.2
			beam.Parent = anchor
			table.insert(running, beam)
		end
	end
	local spray = Instance.new("ParticleEmitter")
	spray.Texture = "rbxasset://textures/particles/smoke_main.dds"
	spray.Color = ColorSequence.new(rgb(240, 250, 255))
	spray.LightInfluence, spray.LightEmission = 0.6, 0.35
	spray.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 4), NumberSequenceKeypoint.new(1, 17) })
	spray.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.18, 0.5), NumberSequenceKeypoint.new(1, 1) })
	spray.Lifetime = NumberRange.new(2.2, 3.8)
	spray.Speed = NumberRange.new(4, 10)
	spray.SpreadAngle = Vector2.new(48, 48)
	spray.Acceleration = V3(1.4, -0.6, 0.6)
	spray.Rotation = NumberRange.new(0, 360)
	spray.Rate = 20
	local basin = anchor:Clone()
	basin:ClearAllChildren()
	basin.Name = "Basin"
	basin.Size = V3(9, 1, 30)
	basin.CFrame = CFrame.lookAt(FALL + FALL_WAY * 4 + V3(0, 1, 0), FALL + FALL_WAY * 4 + V3(0, 1, 0) + ACROSS)
	basin.Parent = stage
	spray.Parent = basin
	table.insert(running, spray)
end
local PIT = V3(610, 0, -570)
local lava = put(stage, "cLava", CF(PIT), 1)
local lavaAt = lava.CFrame
put(stage, "cLake", CF(PIT + V3(0, 215.35, 0)), 1)
do
	local vent = Instance.new("Part")
	vent.Name = "Vent"
	vent.Size = V3(40, 1, 40)
	vent.CFrame = CF(PIT + V3(0, 223, 0))
	vent.Transparency = 1
	vent.Anchored = true
	vent.CanCollide, vent.CanQuery, vent.CanTouch, vent.CastShadow = false, false, false, false
	vent.Parent = stage
	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(255, 132, 62)), ColorSequenceKeypoint.new(0.12, rgb(120, 92, 84)), ColorSequenceKeypoint.new(1, rgb(196, 190, 186)) })
	smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 18), NumberSequenceKeypoint.new(0.5, 58), NumberSequenceKeypoint.new(1, 96) })
	smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.08, 0.3), NumberSequenceKeypoint.new(0.7, 0.6), NumberSequenceKeypoint.new(1, 1) })
	smoke.Lifetime = NumberRange.new(17, 23)
	smoke.Rate = 2.4
	smoke.Speed = NumberRange.new(13, 18)
	smoke.SpreadAngle = Vector2.new(8, 8)
	smoke.Acceleration = V3(3.5, 0, 1.2) -- the wind leans it east
	smoke.Rotation = NumberRange.new(0, 360)
	smoke.RotSpeed = NumberRange.new(-8, 8)
	smoke.LightInfluence = 0.8
	smoke.Parent = vent
end

----------------------------------------------------------------------------------------------------
-- the Forgotten Temple, the shipwreck and the rowing boat
----------------------------------------------------------------------------------------------------
local TEMPLE = CF(-570, 96, -455)
put(stage, "cTemple", TEMPLE, 1)
put(stage, "cIdol", TEMPLE * CF(0, 21.8, 0), 1, { Color = rgb(255, 214, 110) })
put(stage, "cIdolG", TEMPLE * CF(0, 21.8, 0), 1)
local hearths = {} -- { flame, its frame, seed, light }
for _, at in { V3(6.2, 10.3, 52), V3(-6.2, 10.3, 52), V3(17.5, 15.1, 17.5), V3(-17.5, 15.1, 17.5), V3(17.5, 15.1, -17.5), V3(-17.5, 15.1, -17.5) } do
	put(stage, "cBrazier", TEMPLE * CF(at), 1)
	local flame = put(stage, "cBrazierG", TEMPLE * CF(at), 1)
	sparks(flame, 9)
	table.insert(hearths, { flame, flame.CFrame, at.X + at.Z, lamp(flame, 30, 2) })
end
put(stage, "cWreck", CF(-779.114, 4.805, 77.911) * CFrame.Angles(0.3, 0.7, 0.06) * CF(0, 4.5, 0), 1, { CastShadow = true })
put(stage, "cChest", CF(-767.68, 9.4, 85.28) * CFrame.Angles(0, 0.4 + math.pi, 0), 1.1, { CastShadow = true })
local boat = put(stage, "cRowboat", CF(488.64, 0.95, 1226.3) * CFrame.Angles(0, -0.951, 0), 1, { CastShadow = true })
local boatAt = boat.CFrame

-- the server's plain blocks of all these: hidden, or kept as the dark inside the stonework
task.spawn(function()
	local landmarks = world:WaitForChild("Landmarks")
	local laid = {}
	local function once(block: BasePart): boolean
		local key = tostring(block.Position)
		local new = not laid[key]
		laid[key] = true
		return new
	end
	local function hide(block: BasePart)
		block.LocalTransparencyModifier = 1
		block.CastShadow = false
	end
	local function like(size: Vector3, x: number, y: number, z: number): boolean
		return (size - V3(x, y, z)).Magnitude < 0.05
	end
	local function clean(block: Instance)
		local model = block.Parent
		if not model or not block:IsA("Part") then
			return
		end
		local size = block.Size
		if model.Name == "Waterfall" then
			if block.Name == "Water" or block.Name == "Foam" then
				hide(block)
			end
		elseif model.Name == "VolcanoCrater" then
			if block.Material == M.Neon then
				hide(block)
			end
		elseif model.Name == "Shipwreck" then
			hide(block)
		elseif model.Name == "Dock" then
			if like(size, 11, 1.5, 4.2) or like(size, 11.6, 0.5, 0.5) or like(size, 1.2, 0.4, 4) then
				hide(block)
			end
		elseif model.Name == "Temple" then
			if block.Shape == Enum.PartType.Cylinder then
				hide(block)
				if size.Y > 3 and once(block) then
					put(stage, "cColumn", block.CFrame * CF(-size.X / 2, 0, 0) * CFrame.Angles(0, 0, -math.pi / 2), V3(1, size.X / 9, 1), { CastShadow = true })
				end
			elseif like(size, 4.4, 1, 4.4) then
				hide(block)
				if once(block) then
					put(stage, "cPlinth", block.CFrame * CF(0, -0.5, 0), 1)
				end
			elseif like(size, 2.6, 2.4, 2.6) then
				hide(block)
				if once(block) then
					put(stage, "cRubble", block.CFrame, 1, { CastShadow = true })
				end
			elseif block.Material == M.Grass or block.Material == M.Foil then
				hide(block)
			elseif block.Material == M.Cobblestone then
				block.Color, block.Material = rgb(58, 56, 46), M.SmoothPlastic
			end
		end
	end
	landmarks.DescendantAdded:Connect(clean)
	for _, block in landmarks:GetDescendants() do
		clean(block)
	end
end)

----------------------------------------------------------------------------------------------------
local moved, frames = {}, {}
local nextLook, nextDance = 0, 0
local lifted, risen, beat = 0, 0, 0
local dark = false
RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local now = os.clock()
	local eye = camera.CFrame.Position
	if now > nextLook then
		nextLook = now + 0.3
		local reach = NEAR[Quality.level]
		dark = Lighting.ClockTime < 6.4 or Lighting.ClockTime > 17.6
		local built = false
		for _, camp in camps do
			if camp.dirty and not built then
				built = true -- one camp at a time
				camp.dirty = false
				build(camp)
			end
			if camp.at then
				local d = (camp.at - eye).Magnitude
				local close = d < reach + (if camp.shown then 12 else 0)
				if close ~= camp.shown then
					camp.shown = close
					camp.near.Parent = if close then stage else nil
				end
				camp.close = d < 150
				for _, light in camp.lights do
					light[1].Enabled = dark and close
				end
			end
		end
		for _, light in hubLights do
			light[1].Enabled = dark and (HUB - eye).Magnitude < 260
		end
		for _, h in hearths do
			h[4].Enabled = dark and (TEMPLE.Position - eye).Magnitude < 300
		end
		local wet = (FALL - eye).Magnitude < 420
		-- far ground is drawn in big rough triangles: lift both sights clear of it
		local clear = math.round(math.clamp(((FALL - eye).Magnitude - 380) / 300, 0, 1) * 14) / 2
		local rise = math.round(math.clamp(((PIT - eye).Magnitude - 520) / 400, 0, 1) * 12) / 2
		if clear ~= lifted then
			lifted = clear
			fall.CFrame, strands.CFrame = fallAt + FALL_WAY * clear, strandsAt + FALL_WAY * clear
		end
		if rise ~= risen then
			risen = rise
			lava.CFrame = lavaAt + V3(0, rise, 0)
		end
		for _, r in running do
			r.Enabled = wet
		end
		if (PIT - eye).Magnitude < 1300 then
			local heat = 0.9 + 0.1 * math.sin(now * 1.4)
			lava.Color = Color3.new(1, heat, heat)
		end
		rainbow.Transparency = if dark or ReplicatedStorage:GetAttribute("Event") == "monsoon" then 1 else 0.86
	end
	if now < nextDance then
		return
	end
	nextDance = now + 1 / 32
	Eye.update()
	beat += 1
	table.clear(moved)
	table.clear(frames)
	for n, camp in camps do
		-- flames across the meadow flicker a third as often
		if camp.close and camp.flames and (camp.shown and (camp.at - eye).Magnitude < 62 or (beat + (tonumber(n) or 0)) % 3 == 0) and Eye.sees(camp.at, 34) then
			for _, f in camp.flames do
				local t = now * 9 + f[3]
				table.insert(moved, f[1])
				table.insert(frames, f[2] * CFrame.Angles(math.sin(t * 1.3) * 0.07, now * 2 + f[3], math.sin(t) * 0.07) * CF(0, math.sin(t * 1.7) * 0.05, 0))
			end
			if camp.shown and camp.flags then
				table.insert(moved, camp.flags)
				table.insert(frames, camp.flagsAt * CF(0, 0.8, 0) * CFrame.Angles(math.sin(now * 2.1) * 0.12 + math.sin(now * 3.7) * 0.05, 0, 0) * CF(0, -0.8, 0))
			end
			if dark then
				for i, light in camp.lights do
					light[1].Brightness = light[2] * (0.88 + 0.12 * math.sin(now * 11 + i * 2.3) * math.sin(now * 5.1 + i))
				end
			end
		end
	end
	if (HUB - eye).Magnitude < 170 and Eye.sees(HUB + V3(0, 14, 0), 24) then
		local top = crown.Position.Y - 2
		local half = (HUB - eye).Magnitude > 48
		for i, p in petals do
			if half and (i + beat) % 2 == 0 then
				continue
			end
			local t = now * 0.115 + p[2]
			local fall = t % 1
			local a = p[3] + math.floor(t) * 2.4 + fall * 1.5
			local y = top + (HUB.Y + 1.1 - top) * fall
			local r = p[4] * (0.75 + fall * 0.4)
			table.insert(moved, p[1])
			table.insert(frames, CF(HUB.X + math.cos(a) * r, y, HUB.Z + math.sin(a) * r) * CFrame.Angles(math.sin(now * 1.9 + p[2]) * 0.9, now + p[2], math.cos(now * 2.3 + p[2]) * 0.9) * CF(petalMiddle * 0.62))
		end
	end
	if (TEMPLE.Position - eye).Magnitude < 260 and Eye.sees(TEMPLE.Position, 45) then
		for _, h in hearths do
			local t = now * 8 + h[3]
			table.insert(moved, h[1])
			table.insert(frames, h[2] * CFrame.Angles(math.sin(t * 1.3) * 0.06, now * 1.7 + h[3], math.sin(t) * 0.06))
		end
	end
	if (boatAt.Position - eye).Magnitude < 180 and Eye.sees(boatAt.Position, 10) then
		table.insert(moved, boat)
		table.insert(frames, boatAt * CF(0, math.sin(now * 0.9) * 0.16, 0) * CFrame.Angles(math.sin(now * 0.8) * 0.035, 0, math.sin(now * 0.63) * 0.02))
	end
	if (FALL - eye).Magnitude < 300 and Eye.sees(FALL, 50) then
		table.insert(moved, foam)
		table.insert(frames, foamAt * CF(math.sin(now * 1.3) * 0.5, math.sin(now * 2.6) * 0.28 - 0.1, math.cos(now * 1.1) * 0.5))
	end
	if #moved > 0 then
		workspace:BulkMoveTo(moved, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)
