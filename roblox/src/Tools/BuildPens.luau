-- Run in Edit mode after BuildCamps. Adds an animal pen on the ground behind every camp deck. Safe to run again.
-- Twelve slots (4 x 3; everyone starts with six) inside a log fence, open in the middle of the side that faces the deck.
local plots = workspace:WaitForChild("World"):WaitForChild("Plots")
local WOOD, WOOD_DARK = Color3.fromRGB(150, 104, 62), Color3.fromRGB(104, 70, 42)
local DECK_TOP = 5
local FRONT, BACK, HALF = 24, 74, 34 -- in the deck's own space: +Z is behind the camp

local count = 0
for _, plot in plots:GetChildren() do
	local old = plot:FindFirstChild("Pen")
	if old then
		old:Destroy()
	end
	local pen = Instance.new("Model")
	pen.Name = "Pen"
	local ground = plot.Deck.CFrame * CFrame.new(0, 0.5 - DECK_TOP, 0)
	local function part(name, size, cf, color, material, solid)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = ground * cf
		p.Color = color
		p.Material = material
		p.Anchored = true
		p.CanCollide = solid
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = pen
		return p
	end
	local function rail(x0, z0, x1, z1)
		local a, b = Vector3.new(x0, 0, z0), Vector3.new(x1, 0, z1)
		local length = (b - a).Magnitude
		for _, y in { 1.5, 3.1 } do
			local mid = (a + b) / 2 + Vector3.new(0, y, 0)
			part("Rail", Vector3.new(0.5, 0.5, length), CFrame.lookAt(mid, b + Vector3.new(0, y, 0)), WOOD, Enum.Material.Wood, true)
		end
		local posts = math.max(1, math.round(length / 8.6))
		for i = 0, posts do
			local p = a:Lerp(b, i / posts)
			part("Post", Vector3.new(1, 4.4, 1), CFrame.new(p + Vector3.new(0, 2.2, 0)), WOOD_DARK, Enum.Material.Wood, true)
		end
	end
	rail(-HALF, FRONT, -6, FRONT)
	rail(6, FRONT, HALF, FRONT)
	rail(-HALF, FRONT, -HALF, BACK)
	rail(HALF, FRONT, HALF, BACK)
	rail(-HALF, BACK, HALF, BACK)
	local floor = part("Straw", Vector3.new(HALF * 2 - 2, 0.12, BACK - FRONT - 2), CFrame.new(0, 0.06, (FRONT + BACK) / 2), Color3.fromRGB(188, 160, 92), Enum.Material.Ground, false)
	floor.CanQuery = false
	-- the gate post carries the prompt
	part("Gate", Vector3.new(1.4, 5.4, 1.4), CFrame.new(6, 2.7, FRONT), WOOD_DARK, Enum.Material.Wood, true)
	for row = 0, 2 do
		for column = 0, 3 do
			count += 1
			local slot = part("Slot" .. (row * 4 + column + 1), Vector3.new(1, 0.2, 1), CFrame.new(-25.5 + column * 17, 0.1, FRONT + 9 + row * 16), WOOD, Enum.Material.Wood, false)
			slot.Transparency = 1
			slot.CanQuery = false
		end
	end
	pen.Parent = plot
end
return count .. " pen slots built behind " .. #plots:GetChildren() .. " camps"
