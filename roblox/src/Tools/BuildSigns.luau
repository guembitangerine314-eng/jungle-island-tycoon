-- Run in Edit mode after BuildLandmarks. Signposts where the way of lights leaves the meadow and where each outer ring begins,
-- and spray for the waterfall. Safe to run again.
local world = workspace:WaitForChild("World")
local old = world:FindFirstChild("Signs")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "Signs"
folder.Parent = world

local WOOD, WOOD_DARK = Color3.fromRGB(150, 104, 62), Color3.fromRGB(104, 70, 42)
local PAPER, INK = Color3.fromRGB(244, 232, 201), Color3.fromRGB(46, 34, 24)
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = { workspace.Terrain }
rayParams.IgnoreWater = true

local function part(props, parent: Instance)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for key, value in props do
		(p :: any)[key] = value
	end
	p.Parent = parent
	return p
end
-- a post with a board on it. `from`: where people come from, so the board faces them. `band`: the ring's colour
local function sign(name: string, x: number, z: number, from: Vector3, title: string, line: string, band: Color3)
	local hit = workspace:Raycast(Vector3.new(x, 500, z), Vector3.new(0, -600, 0), rayParams)
	local ground = if hit then hit.Position else Vector3.new(x, 0, z)
	local m = Instance.new("Model")
	m.Name = name
	local base = CFrame.lookAt(ground, Vector3.new(from.X, ground.Y, from.Z)) -- front towards the reader
	for _, side in { -1, 1 } do
		part({ Name = "Post", Size = Vector3.new(0.9, 12, 0.9), CFrame = base * CFrame.new(side * 5.2, 5, 0) * CFrame.Angles(0, 0, math.rad(side * 2)), Color = WOOD_DARK, Material = Enum.Material.Wood }, m)
	end
	local board = part({ Name = "Board", Size = Vector3.new(13, 5.4, 0.6), CFrame = base * CFrame.new(0, 7.2, -0.6), Color = WOOD, Material = Enum.Material.WoodPlanks }, m)
	part({ Name = "Cap", Size = Vector3.new(14, 0.6, 1.4), CFrame = base * CFrame.new(0, 10.2, -0.5), Color = WOOD_DARK, Material = Enum.Material.Wood }, m)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.LightInfluence = 0.6
		gui.MaxDistance = 260
		local sheet = Instance.new("Frame")
		sheet.Size = UDim2.new(1, -28, 1, -28)
		sheet.Position = UDim2.fromOffset(14, 14)
		sheet.BackgroundColor3 = PAPER
		sheet.BorderSizePixel = 0
		sheet.Parent = gui
		local strip = Instance.new("Frame")
		strip.Size = UDim2.new(1, 0, 0, 14)
		strip.BackgroundColor3 = band
		strip.BorderSizePixel = 0
		strip.Parent = sheet
		for i, words in { title, line } do
			local t = Instance.new("TextLabel")
			t.BackgroundTransparency = 1
			t.Size = UDim2.new(1, 0, 0, if i == 1 then 80 else 66)
			t.Position = UDim2.fromOffset(0, if i == 1 then 24 else 102)
			t.Font = Enum.Font.FredokaOne
			t.TextSize = if i == 1 then 84 else 46
			t.TextColor3 = if i == 1 then INK else band:Lerp(Color3.new(0, 0, 0), 0.45)
			t.Text = words
			t.Parent = sheet
		end
		gui.Parent = board
	end
	m.PrimaryPart = board
	m.Parent = folder
	return m
end
local HUB: Vector3 = world:GetAttribute("Hub")
local GameData = require(game:GetService("ReplicatedStorage").Shared.GameData)
local deep, lost = GameData.ZONES[3], GameData.ZONES[4]
-- beside the way of lights, not on it
sign("ToDeep", 214, 836, HUB, deep.name, "Follow the path.  Luck x" .. deep.luck, deep.color)
sign("Deep", 14, 352, Vector3.new(-18, 0, 454), deep.name, "Luck x" .. deep.luck, deep.color)
sign("Lost", -14, -404, Vector3.new(-30, 0, -322), lost.name, "Luck x" .. lost.luck, lost.color)

-- spray on the steep stretches of the waterfall, mist where it lands
local falls = world:FindFirstChild("Landmarks") and world.Landmarks:FindFirstChild("Waterfall")
local count = 0
if falls then
	local lowest: BasePart? = nil
	for _, p in falls:GetDescendants() do
		if p:IsA("ParticleEmitter") and (p.Name == "Spray" or p.Name == "Mist") then
			p:Destroy()
		end
	end
	for _, p in falls:GetChildren() do
		if p:IsA("BasePart") and p.Name == "Foam" then
			local look = p.CFrame.LookVector
			if math.abs(look.Y) > 0.5 then
				-- the ribbon runs along its Z axis; Front points on down the stream
				local spray = Instance.new("ParticleEmitter")
				spray.Name = "Spray"
				spray.Texture = "rbxasset://textures/particles/smoke_main.dds"
				spray.Color = ColorSequence.new(Color3.fromRGB(240, 250, 252))
				spray.LightInfluence, spray.LightEmission = 0.6, 0.25
				spray.EmissionDirection = if look.Y < 0 then Enum.NormalId.Front else Enum.NormalId.Back
				spray.Speed = NumberRange.new(22, 30)
				spray.Lifetime = NumberRange.new(0.5, 0.9)
				spray.Rate = math.clamp(p.Size.Z * 0.9, 6, 30)
				spray.SpreadAngle = Vector2.new(6, 6)
				spray.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 3.4) })
				spray.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.45), NumberSequenceKeypoint.new(1, 1) })
				spray.Parent = p
				count += 1
				local low = p.Position.Y - p.Size.Z / 2 * math.abs(look.Y)
				if not lowest or low < lowest.Position.Y - lowest.Size.Z / 2 * math.abs(lowest.CFrame.LookVector.Y) then
					lowest = p
				end
			end
		end
	end
	if lowest then
		local mist = Instance.new("ParticleEmitter")
		mist.Name = "Mist"
		mist.Texture = "rbxasset://textures/particles/smoke_main.dds"
		mist.Color = ColorSequence.new(Color3.fromRGB(236, 246, 250))
		mist.LightInfluence, mist.LightEmission = 0.7, 0.2
		mist.Speed = NumberRange.new(2, 5)
		mist.EmissionDirection = Enum.NormalId.Top
		mist.SpreadAngle = Vector2.new(70, 70)
		mist.Lifetime = NumberRange.new(2, 3.5)
		mist.Rate = 14
		mist.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 4), NumberSequenceKeypoint.new(1, 13) })
		mist.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.72), NumberSequenceKeypoint.new(1, 1) })
		local place = Instance.new("Attachment")
		place.Name = "Foot"
		mist.Parent = lowest
		count += 1
	end
end
return "signs: 3, waterfall emitters: " .. count
