-- Felling trees with an axe. The forest is only a list of numbers here (Shared/Forest): a grid of where trees stand
-- and the health of the few that have been hit. Every player's device draws the trees and hides the felled ones,
-- which are named in the attribute "Felled" on the workspace.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local Forest = require(Shared:WaitForChild("Forest"))

local TreeService = {}
local grid = {} -- [Forest.key] = { index, ... }
local hurt = {} -- [index] = health left, only for trees that have been hit
local down = {} -- [index] = true while felled
local rng = Random.new()
local trees
local onFelled

local function tell()
	local list = {}
	for i in down do
		table.insert(list, i)
	end
	table.sort(list)
	workspace:SetAttribute("Felled", table.concat(list, ","))
end

function TreeService.start(felled)
	onFelled = felled
	trees = Forest.load()
	for i = 1, trees.count do
		if GameData.TREES[trees.kind[i]] then
			local k = Forest.key(trees.x[i], trees.z[i])
			grid[k] = grid[k] or {}
			table.insert(grid[k], i)
		end
	end
	tell()
end

local function positionOf(i: number): Vector3
	return Vector3.new(trees.x[i], trees.y[i], trees.z[i])
end

-- one chop at the tree in front of the player; returns true if a tree was hit
function TreeService.chop(player: Player, root: BasePart, weapon): boolean
	if weapon.chop <= 0 or not trees then
		return false
	end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.05 then look.Unit else Vector3.zAxis
	local here = root.Position
	local best, bestGap = nil, weapon.range
	local seen = {}
	for dx = -1, 1 do
		for dz = -1, 1 do
			local k = Forest.key(here.X + dx * 24, here.Z + dz * 24)
			if not seen[k] then
				seen[k] = true
				for _, i in grid[k] or {} do
					local to = Vector3.new(trees.x[i] - here.X, 0, trees.z[i] - here.Z)
					local gap = to.Magnitude - GameData.TREES[trees.kind[i]].radius * trees.scale[i]
					if gap < bestGap and not down[i] and math.abs(here.Y - trees.y[i]) < 14 and (to.Magnitude < 1 or look:Dot(to.Unit) > 0.35) then
						best, bestGap = i, gap
					end
				end
			end
		end
	end
	if not best then
		return false
	end
	local spec = GameData.TREES[trees.kind[best]]
	hurt[best] = (hurt[best] or spec.hp) - weapon.chop
	local felled = hurt[best] <= 0
	if felled then
		hurt[best] = nil
		down[best] = true
		tell()
		task.delay(rng:NextNumber(GameData.TREE_REGROW_SECONDS[1], GameData.TREE_REGROW_SECONDS[2]), function()
			down[best] = nil
			tell()
		end)
	end
	onFelled(player, best, { pos = positionOf(best), spec = spec }, weapon, felled)
	return true
end

function TreeService.near(position: Vector3): (number?, Vector3?)
	local best, dist = nil, math.huge
	for _, list in grid do
		for _, i in list do
			local d = (positionOf(i) - position).Magnitude
			if d < dist and not down[i] then
				best, dist = i, d
			end
		end
	end
	return best, best and positionOf(best)
end

return TreeService
