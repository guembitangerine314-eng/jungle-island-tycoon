-- Swords, axes and rods. The same shapes make the tool in a player's hand (server) and the picture in the shop (client).
-- Held upright: the grip is at the origin, +Y runs up the weapon, -Z is the cutting edge. Each weapon is up to three shapes
-- from the art pack: M metal or stone, K the grip, G what glows.
local GameData = require(script.Parent:WaitForChild("GameData"))
local MeshKit = require(script.Parent:WaitForChild("MeshKit"))
local WeaponModels = {}

local V = Vector3.new

-- a rod bends forward a little at every joint; the line leaves from its tip
local ROD_PIECES, ROD_STEP, ROD_BEND = 6, 1.15, math.rad(5)
do
	local cf = CFrame.new(0, 0.6, 0)
	for _ = 1, ROD_PIECES do
		cf *= CFrame.new(0, ROD_STEP, 0) * CFrame.Angles(-ROD_BEND, 0, 0)
	end
	WeaponModels.ROD_TIP = cf.Position
end

local function pieces(kind: string, tier: number): { MeshPart }
	local list = {}
	for _, group in { "M", "K", "G" } do
		local name = "w_" .. kind .. tier .. group
		if MeshKit.has(name) then
			local part = MeshKit.clone(name)
			part.Name = group
			part.CFrame = CFrame.new(MeshKit.centre(name))
			part.CastShadow = false
			table.insert(list, part)
		end
	end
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
	for _, p in pieces(stats.kind, stats.tier) do
		p.Anchored = false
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
	for _, p in pieces(kind, tier) do
		p.Parent = model
	end
	model.WorldPivot = CFrame.new()
	return model
end

return WeaponModels
