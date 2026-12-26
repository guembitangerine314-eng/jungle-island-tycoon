-- Run in Edit mode after BuildCamps. Three leaderboards round the hub, each readable from both sides. Safe to run again.
local world = workspace:WaitForChild("World")
local HUB: Vector3 = world:GetAttribute("Hub")
local old = world:FindFirstChild("Boards")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "Boards"

local WOOD, WOOD_DARK = Color3.fromRGB(150, 104, 62), Color3.fromRGB(104, 70, 42)
local PAPER, PAPER_DARK, INK, INK_SOFT = Color3.fromRGB(244, 232, 201), Color3.fromRGB(228, 211, 170), Color3.fromRGB(46, 34, 24), Color3.fromRGB(112, 92, 68)
local LEATHER = Color3.fromRGB(118, 76, 42)
local BODY = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)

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
local function text(props, parent: Instance)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.FontFace = BODY
	t.TextColor3 = INK
	t.Text = ""
	for key, value in props do
		(t :: any)[key] = value
	end
	t.Parent = parent
	return t
end

local function face(board: BasePart, side: Enum.NormalId, title: string)
	local gui = Instance.new("SurfaceGui")
	gui.Name = side.Name
	gui.Face = side
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.6
	gui.MaxDistance = 140
	local sheet = Instance.new("Frame")
	sheet.Name = "Sheet"
	sheet.Size = UDim2.fromScale(1, 1)
	sheet.BackgroundColor3 = PAPER
	sheet.BorderSizePixel = 0
	sheet.Parent = gui
	local head = Instance.new("Frame")
	head.Name = "Head"
	head.Size = UDim2.new(1, 0, 0, 72)
	head.BackgroundColor3 = LEATHER
	head.BorderSizePixel = 0
	head.Parent = gui
	text({ Name = "Title", Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(20, 0), Font = Enum.Font.FredokaOne, TextSize = 40, TextColor3 = PAPER, Text = title, TextXAlignment = Enum.TextXAlignment.Left }, head)
	text({ Name = "Scope", Size = UDim2.new(1, -40, 0, 26), Position = UDim2.new(0, 20, 1, -32), TextSize = 20, TextColor3 = INK_SOFT, Text = "", TextXAlignment = Enum.TextXAlignment.Right }, gui)
	local rows = Instance.new("Frame")
	rows.Name = "Rows"
	rows.Size = UDim2.new(1, -32, 0, 360)
	rows.Position = UDim2.fromOffset(16, 82)
	rows.BackgroundTransparency = 1
	rows.Parent = gui
	for i = 1, 10 do
		local row = Instance.new("Frame")
		row.Name = "Row" .. i
		row.Size = UDim2.new(1, 0, 0, 34)
		row.Position = UDim2.fromOffset(0, (i - 1) * 36)
		row.BackgroundColor3 = PAPER_DARK
		row.BackgroundTransparency = if i % 2 == 1 then 0.2 else 1
		row.BorderSizePixel = 0
		row.Parent = rows
		text({ Name = "Place", Size = UDim2.new(0, 44, 1, 0), Position = UDim2.fromOffset(4, 0), Font = Enum.Font.FredokaOne, TextSize = 24, TextColor3 = if i <= 3 then Color3.fromRGB(176, 120, 22) else INK_SOFT }, row)
		text({ Name = "PlayerName", Size = UDim2.new(0.55, -44, 1, 0), Position = UDim2.fromOffset(52, 0), TextSize = 24, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, row)
		text({ Name = "Score", Size = UDim2.new(0.45, -12, 1, 0), Position = UDim2.fromScale(0.55, 0), TextSize = 24, TextXAlignment = Enum.TextXAlignment.Right }, row)
	end
	gui.Parent = board
end

-- halfway between the paths to the camps, so no board blocks the view of one
for i, b in { { "Income", "Highest Camp Income" }, { "Likes", "Most Liked Camps" }, { "Best", "Rarest Find" } } do
	local angle = math.rad(({ 67.5, 247.5, 337.5 })[i])
	local at = HUB + Vector3.new(math.cos(angle), 0, math.sin(angle)) * 25
	local base = CFrame.lookAt(at, HUB)
	local m = Instance.new("Model")
	m.Name = b[1]
	local board = part({ Name = "Board", Size = Vector3.new(14, 12, 0.6), CFrame = base * CFrame.new(0, 9, 0), Color = WOOD, Material = Enum.Material.WoodPlanks }, m)
	m.PrimaryPart = board
	for _, x in { -7.5, 7.5 } do
		part({ Name = "Post", Size = Vector3.new(1, 17, 1), CFrame = base * CFrame.new(x, 7.5, 0), Color = WOOD_DARK, Material = Enum.Material.Wood }, m)
	end
	part({ Name = "Beam", Size = Vector3.new(17, 0.9, 1.2), CFrame = base * CFrame.new(0, 15.6, 0), Color = WOOD_DARK, Material = Enum.Material.Wood }, m)
	face(board, Enum.NormalId.Front, b[2])
	face(board, Enum.NormalId.Back, b[2])
	m.Parent = folder
end
folder.Parent = world
return "3 boards at the hub"
