-- The 24 plants. Each is up to three shapes from the art pack: K stems and leaves, B the flowers and fruit (N: the same in greys),
-- G what glows. A plant stands on the origin, y up; its pivot is the point on the ground under it.
-- PlantModels.build(plantId, variant?, scale) returns a Model whose PrimaryPart "Head" is an unseen anchor
-- above the plant, used for the name tag and the Pick prompt.
local MeshKit = require(script.Parent:WaitForChild("MeshKit"))
local PlantModels = {}

-- how each variant changes a plant. whole: the flowers take the variant's colour entirely; tint: only this much of it.
local VARIANT_LOOK = {
	dewy = { tint = 0.45, material = Enum.Material.Glass },
	gilded = { whole = true, material = Enum.Material.Foil },
	opal = { whole = true, material = Enum.Material.Glass, light = 1 },
	abyssal = { whole = true, material = Enum.Material.Foil, light = 1.4 },
	rainfed = { tint = 0.55, material = Enum.Material.Glass },
	emberlit = { whole = true, material = Enum.Material.SmoothPlastic, light = 1.2 },
	stardust = { whole = true, material = Enum.Material.Foil, light = 1 },
}
local WHITE = Color3.new(1, 1, 1)

local templates: { [string]: Model } = {}

local function template(plantId: string, whole: boolean): Model
	local key = plantId .. (if whole then "*" else "")
	local found = templates[key]
	if found then
		return found
	end
	local model = Instance.new("Model")
	model.Name = plantId
	local top = 1
	for _, group in { "K", if whole then "N" else "B", "G" } do
		local name = "p_" .. plantId .. group
		if MeshKit.has(name) then
			local part = MeshKit.clone(name)
			local centre = MeshKit.centre(name)
			part.Name = if group == "N" then "B" else group
			part.CFrame = CFrame.new(centre)
			part.CastShadow = false
			part.Parent = model
			top = math.max(top, centre.Y + part.Size.Y / 2)
		end
	end
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.one
	head.Transparency = 1
	head.Anchored = true
	head.CanCollide = false
	head.CanQuery = false
	head.CanTouch = false
	head.CastShadow = false
	head.CFrame = CFrame.new(0, top + 0.4, 0)
	head.PivotOffset = head.CFrame:Inverse() -- the model's pivot is the ground under the plant
	head.Parent = model
	model.PrimaryPart = head
	templates[key] = model
	return model
end

function PlantModels.has(plantId: string): boolean
	return MeshKit.has("p_" .. plantId .. "K") or MeshKit.has("p_" .. plantId .. "B")
end

function PlantModels.build(plantId: string, variant: { id: string, color: Color3 }?, scale: number?, glow: Color3?): Model
	local look = if variant then VARIANT_LOOK[variant.id] or { tint = 0.5, material = Enum.Material.SmoothPlastic } else nil
	local model = template(plantId, look ~= nil and look.whole == true):Clone()
	local shine = glow
	if variant and look then
		local flower, light = model:FindFirstChild("B") :: BasePart?, model:FindFirstChild("G") :: BasePart?
		local color = if look.whole then variant.color else WHITE:Lerp(variant.color, look.tint)
		if flower then
			flower.Color = color
			flower.Material = look.material
		end
		if light then
			light.Color = color
		end
		shine = if look.light then variant.color else nil
	end
	if shine then
		local lamp = Instance.new("PointLight")
		lamp.Color = shine
		lamp.Brightness = if look and look.light then look.light else 0.9
		lamp.Range = 10
		lamp.Parent = model.PrimaryPart
	end
	if scale and scale ~= 1 then
		model:ScaleTo(scale)
	end
	return model
end

return PlantModels
