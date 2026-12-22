-- Felling trees with an axe. The forest is thousands of plain models; this keeps a grid of where they stand
-- and the health of the few that have been hit.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameData"))

local TreeService = {}
local CELL = 24
local grid = {} -- ["x,z"] = { tree, ... }
local info = {} -- [tree] = { pos, radius, hp, spec }
local rng = Random.new()
local folder: Instance
local onFelled

local function key(x: number, z: number): string
	return math.floor(x / CELL) .. "," .. math.floor(z / CELL)
end

function TreeService.start(trees: Instance, felled)
	folder = trees
	onFelled = felled
	task.spawn(function()
		for i, tree in trees:GetChildren() do
			local spec = GameData.TREES[tree.Name]
			if spec and tree:IsA("Model") then
				local pos = tree:GetPivot().Position
				local trunk = tree.PrimaryPart
				local k = key(pos.X, pos.Z)
				grid[k] = grid[k] or {}
				table.insert(grid[k], tree)
				info[tree] = { pos = pos, radius = if trunk then math.min(trunk.Size.Y, trunk.Size.Z) / 2 else 1, spec = spec, hp = spec.hp }
			end
			if i % 1500 == 0 then
				task.wait()
			end
		end
	end)
end

-- one chop at the tree in front of the player; returns true if a tree was hit
function TreeService.chop(player: Player, root: BasePart, weapon): boolean
	if weapon.chop <= 0 then
		return false
	end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.05 then look.Unit else Vector3.zAxis
	local best, bestGap = nil, weapon.range
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, tree in grid[key(root.Position.X + dx * CELL, root.Position.Z + dz * CELL)] or {} do
				local t = info[tree]
				if tree.Parent and t.hp > 0 then
					local to = (t.pos - root.Position) * Vector3.new(1, 0, 1)
					local gap = to.Magnitude - t.radius
					if gap < bestGap and math.abs(root.Position.Y - t.pos.Y) < 14 and (to.Magnitude < 1 or look:Dot(to.Unit) > 0.35) then
						best, bestGap = tree, gap
					end
				end
			end
		end
	end
	if not best then
		return false
	end
	local t = info[best]
	t.hp -= weapon.chop
	local felled = t.hp <= 0
	onFelled(player, best, t, weapon, felled)
	if felled then
		task.delay(1.6, function()
			best.Parent = nil -- every device has watched it fall by now
		end)
		task.delay(rng:NextNumber(GameData.TREE_REGROW_SECONDS[1], GameData.TREE_REGROW_SECONDS[2]), function()
			t.hp = t.spec.hp
			best.Parent = folder
		end)
	end
	return true
end

function TreeService.near(position: Vector3): (Instance?, Vector3?)
	local best, dist = nil, math.huge
	for tree, t in info do
		local d = (t.pos - position).Magnitude
		if d < dist and tree.Parent then
			best, dist = tree, d
		end
	end
	return best, best and info[best].pos
end

return TreeService
