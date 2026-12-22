-- Run in Edit mode. Colours of the ground, the sea and the sky for the island. Safe to run again.
local Lighting = game:GetService("Lighting")
local terrain = workspace.Terrain

local colors = {
	Grass = Color3.fromRGB(126, 158, 70), -- open grassland, bamboo floor, plateau top
	LeafyGrass = Color3.fromRGB(62, 112, 48), -- jungle floor
	Sand = Color3.fromRGB(214, 196, 148),
	Mud = Color3.fromRGB(104, 86, 58),
	Ground = Color3.fromRGB(112, 88, 60), -- trails, lake beds
	Rock = Color3.fromRGB(122, 115, 104),
	Slate = Color3.fromRGB(96, 100, 108),
	Basalt = Color3.fromRGB(58, 54, 52),
	CrackedLava = Color3.fromRGB(255, 96, 32),
	Limestone = Color3.fromRGB(214, 202, 168),
}
for name, color in colors do
	terrain:SetMaterialColor(Enum.Material[name], color)
end
terrain.Decoration = true -- grass blades on Grass
terrain.WaterColor = Color3.fromRGB(38, 142, 160)
terrain.WaterTransparency = 0.82 -- clear enough to see the fish
terrain.WaterReflectance = 0.08
terrain.WaterWaveSize = 0.12
terrain.WaterWaveSpeed = 8

Lighting.ClockTime = 14.2
Lighting.GeographicLatitude = 8
Lighting.Brightness = 2.6
Lighting.Ambient = Color3.fromRGB(70, 84, 74)
Lighting.OutdoorAmbient = Color3.fromRGB(118, 132, 120)
Lighting.EnvironmentDiffuseScale = 1
Lighting.EnvironmentSpecularScale = 0.6
Lighting.GlobalShadows = true

local function one(className: string, parent: Instance, props)
	local inst = parent:FindFirstChildOfClass(className) or Instance.new(className)
	for key, value in props do
		(inst :: any)[key] = value
	end
	inst.Parent = parent
	return inst
end
-- humid air: distant hills fade into a green-blue haze
one("Atmosphere", Lighting, { Density = 0.2, Offset = 0.3, Color = Color3.fromRGB(204, 220, 214), Decay = Color3.fromRGB(120, 150, 140), Glare = 0.1, Haze = 0.9 })
one("ColorCorrectionEffect", Lighting, { Saturation = 0.12, Contrast = 0.06, TintColor = Color3.fromRGB(255, 252, 244) })
one("BloomEffect", Lighting, { Intensity = 0.25, Size = 24, Threshold = 1.4 })
one("SunRaysEffect", Lighting, { Intensity = 0.06, Spread = 0.7 })
return "look set"
