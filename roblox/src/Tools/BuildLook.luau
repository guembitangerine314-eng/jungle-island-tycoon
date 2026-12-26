-- Run in Edit mode. Colours of the ground, the sea and the sky for the island. Safe to run again.
local Lighting = game:GetService("Lighting")
local terrain = workspace.Terrain

local colors = {
	Grass = Color3.fromRGB(106, 148, 62), -- open grassland, bamboo floor, plateau top
	LeafyGrass = Color3.fromRGB(96, 148, 58), -- jungle floor
	Sand = Color3.fromRGB(238, 216, 164),
	Mud = Color3.fromRGB(122, 92, 60),
	Ground = Color3.fromRGB(142, 108, 70), -- trails, lake beds
	Rock = Color3.fromRGB(160, 144, 122),
	Slate = Color3.fromRGB(162, 150, 132),
	Basalt = Color3.fromRGB(78, 70, 68),
	CrackedLava = Color3.fromRGB(255, 96, 32),
	Limestone = Color3.fromRGB(226, 210, 174),
}
for name, color in colors do
	terrain:SetMaterialColor(Enum.Material[name], color)
end
terrain.Decoration = false -- Client/Undergrowth draws the grass; the engine's own took up to a million triangles a frame, most of it shadow
terrain.WaterColor = Color3.fromRGB(16, 108, 132) -- the engine draws it far brighter than this
terrain.WaterTransparency = 0.66 -- clear enough to see the fish
terrain.WaterReflectance = 0.14
terrain.WaterWaveSize = 0.14
terrain.WaterWaveSpeed = 9

Lighting.LightingStyle = Enum.LightingStyle.Realistic
Lighting.PrioritizeLightingQuality = false -- weak devices keep their view distance and give up light quality first
Lighting.GlobalShadows = true
Lighting.ClockTime = 15.1
Lighting.GeographicLatitude = 24
Lighting.Brightness = 3
Lighting.Ambient = Color3.fromRGB(84, 96, 92)
Lighting.OutdoorAmbient = Color3.fromRGB(126, 142, 146)
Lighting.EnvironmentDiffuseScale = 1
Lighting.EnvironmentSpecularScale = 0.5
Lighting.ExposureCompensation = 0.1

local function one(className: string, parent: Instance, props)
	local inst = parent:FindFirstChildOfClass(className) or Instance.new(className)
	for key, value in props do
		(inst :: any)[key] = value
	end
	inst.Parent = parent
	return inst
end
-- sea air: far hills turn pale blue, the sky stays deep
one("Atmosphere", Lighting, { Density = 0.27, Offset = 0.12, Color = Color3.fromRGB(204, 226, 240), Decay = Color3.fromRGB(112, 152, 178), Glare = 0.25, Haze = 1.5 })
one("Clouds", terrain, { Cover = 0.56, Density = 0.42, Color = Color3.fromRGB(255, 255, 255), Enabled = true })
one("ColorCorrectionEffect", Lighting, { Saturation = 0.2, Contrast = 0.09, Brightness = 0.01, TintColor = Color3.fromRGB(255, 250, 240) })
one("BloomEffect", Lighting, { Intensity = 0.5, Size = 30, Threshold = 1.25 })
one("SunRaysEffect", Lighting, { Intensity = 0.09, Spread = 0.8 })
local blur = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
if blur then
	blur:Destroy()
end

-- how much of the island a device holds at once
workspace.StreamingTargetRadius = 400
workspace.StreamOutBehavior = Enum.StreamOutBehavior.Opportunistic
return "look set"
