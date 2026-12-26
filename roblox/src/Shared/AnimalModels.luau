-- The animals as jointed shapes. Built on each player's own device: the server only sends where an animal is.
-- An animal stands on the origin, faces -Z, y up. AnimalModels.build(id) returns a rig:
--   { model, parts = { { part, rest, joint } }, joints = { [name] = { pivot, kind, phase, amp, turn } }, height, length }
-- AnimalModels.pose(rig, base, joints) places every part for one frame.
local MeshKit = require(script.Parent:WaitForChild("MeshKit"))
local AnimalData = require(script.Parent:WaitForChild("AnimalData"))
local AnimalModels = {}

function AnimalModels.has(id: string): boolean
	return AnimalData[id] ~= nil
end

function AnimalModels.length(id: string): number
	return (AnimalData[id] or AnimalData.capybara).length
end

function AnimalModels.build(id: string, scale: number?)
	local data = AnimalData[id] or AnimalData.capybara
	local k = scale or 1
	local model = Instance.new("Model")
	model.Name = id
	local rig = { model = model, parts = {}, joints = {}, ready = {}, height = data.height * k, length = data.length * k }
	for name, j in data.joints do
		local seg = j[4] == "seg"
		rig.joints[name] = { pivot = CFrame.new(j[1] * k, j[2] * k, j[3] * k), kind = j[4], phase = j[5], amp = if seg then j[6] * k else j[6], turn = j[7] / k }
	end
	for _, p in data.parts do
		local part = MeshKit.clone(p[1])
		local s = p[6] * k
		if s ~= 1 then
			part.Size *= s
		end
		part.CastShadow = part.Size.Magnitude > 2.5
		local rest = CFrame.new(Vector3.new(p[3], p[4], p[5]) * k + MeshKit.centre(p[1]) * s)
		part.CFrame = rest
		part.Parent = model
		-- `inner`: the same place, seen from its joint
		local joint = p[2] and rig.joints[p[2]]
		table.insert(rig.parts, { part = part, rest = rest, joint = p[2] or nil, inner = if joint then joint.pivot:Inverse() * rest else rest })
	end
	return rig
end

-- `base`: the ground point under the animal, facing its way. `moves`: [joint name] = CFrame applied at the joint.
function AnimalModels.pose(rig, base: CFrame, moves: { [string]: CFrame }?, partsOut: { BasePart }?, framesOut: { CFrame }?)
	local ready = rig.ready
	if moves then
		for name, joint in rig.joints do
			local m = moves[name]
			ready[name] = if m then base * joint.pivot * m else base * joint.pivot
		end
	end
	for _, entry in rig.parts do
		local cf = if moves and entry.joint then ready[entry.joint] * entry.inner else base * entry.rest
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
	local function own(p: BasePart)
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Parent = model
	end
	local frame = MeshKit.clone("w_Tank")
	frame.CFrame = CFrame.new(MeshKit.centre("w_Tank"))
	own(frame)
	local water = Instance.new("Part")
	water.Name = "Water"
	water.Size = Vector3.new(5.1, 2.5, 2.9)
	water.CFrame = CFrame.new(0, 1.9, 0)
	water.Color = Color3.fromRGB(96, 200, 226)
	water.Material = Enum.Material.Glass
	water.Transparency = 0.68
	own(water)
	local rig = AnimalModels.build(id)
	local fit = math.min(4.2 / rig.length, 1.9 / rig.height, 1.4)
	rig.model:Destroy()
	rig = AnimalModels.build(id, fit)
	AnimalModels.pose(rig, CFrame.new(0, 1.9 - rig.height / 2, 0) * CFrame.Angles(0, math.pi / 2, 0))
	for _, entry in rig.parts do
		own(entry.part)
	end
	rig.model:Destroy()
	local top = Instance.new("Part")
	top.Name = "Head"
	top.Size = Vector3.one
	top.Transparency = 1
	top.CFrame = CFrame.new(0, 3.6, 0)
	own(top)
	top.PivotOffset = top.CFrame:Inverse()
	model.PrimaryPart = top
	return model
end

return AnimalModels
