-- The bag of a player who was knocked out in the wild. It lies where they fell for a few minutes, for them alone.
-- It is part of the save, and its time only runs while they are playing: a lost connection does not lose the bag.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameData"))

local DropService = {}
local folder = Instance.new("Folder")
folder.Name = "Dropped"
folder.Parent = workspace
local shown = {} -- [Player] = the satchel lying in the world
local hooks -- { changed(player), say(player, text, tone) }

local LEATHER, LEATHER_DARK, BRASS = Color3.fromRGB(132, 86, 48), Color3.fromRGB(84, 52, 28), Color3.fromRGB(246, 190, 56)

local function part(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.Leather
	p.Parent = parent
	return p
end

local function clear(player: Player)
	if shown[player] then
		shown[player]:Destroy()
		shown[player] = nil
	end
end

local function pickUp(player: Player, data)
	local dropped = data.dropped
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not dropped or not root or (root.Position - Vector3.new(dropped.x, dropped.y, dropped.z)).Magnitude > 22 then
		return
	end
	for _, item in dropped.items do
		table.insert(data.bag, item) -- over the bag's size if need be: nothing of theirs is refused
	end
	data.dropped = false
	clear(player)
	hooks.say(player, "You have your bag back, " .. #dropped.items .. (if #dropped.items == 1 then " thing" else " things") .. " and all.", "good")
	hooks.changed(player)
end

-- puts the satchel in the world if this player has one waiting (after a fall, or on coming back)
function DropService.show(player: Player, data)
	clear(player)
	local d = data.dropped
	if not d then
		return
	end
	local model = Instance.new("Model")
	model.Name = "Bag"
	model:SetAttribute("OwnerId", player.UserId)
	model:SetAttribute("Till", math.floor(workspace:GetServerTimeNow()) + d.left)
	local at = CFrame.new(d.x, d.y, d.z)
	local body = part(model, Vector3.new(2.2, 1.7, 1.1), at * CFrame.new(0, 0.85, 0) * CFrame.Angles(0, 0.5, 0.08), LEATHER)
	part(model, Vector3.new(2.3, 0.9, 1.25), at * CFrame.new(0, 1.45, 0) * CFrame.Angles(0, 0.5, 0.08), LEATHER_DARK)
	part(model, Vector3.new(0.4, 0.4, 0.2), at * CFrame.new(0.32, 1.05, 0.62) * CFrame.Angles(0, 0.5, 0), BRASS, Enum.Material.Metal)
	local beam = part(model, Vector3.new(60, 0.7, 0.7), at * CFrame.new(0, 33, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(255, 120, 90), Enum.Material.Neon)
	beam.Shape = Enum.PartType.Cylinder
	beam.Transparency = 0.5
	model.PrimaryPart = body
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Take your bag"
	prompt.ObjectText = player.DisplayName .. "'s bag"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 13
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.Parent = body
	prompt.Triggered:Connect(function(who)
		if who == player then
			pickUp(player, data)
		end
	end)
	model.Parent = folder
	shown[player] = model
end

-- everything in the bag stays behind. A second fall before fetching the first bag leaves it all at the new spot.
function DropService.fell(player: Player, data, at: Vector3): number
	local count = #data.bag
	if count == 0 then
		return 0
	end
	local items = data.bag
	if data.dropped then
		for _, item in data.dropped.items do
			table.insert(items, item)
		end
	end
	data.bag = {}
	data.dropped = { items = items, x = math.round(at.X), y = math.round(at.Y * 10) / 10, z = math.round(at.Z), left = GameData.DROP_SECONDS }
	DropService.show(player, data)
	return count
end

function DropService.forget(player: Player)
	clear(player)
end

-- every few seconds of play
function DropService.tick(player: Player, data, seconds: number)
	if not data.dropped then
		return
	end
	data.dropped.left -= seconds
	if data.dropped.left <= 0 then
		data.dropped = false
		clear(player)
		hooks.say(player, "The jungle has swallowed the bag you left behind.", "bad")
		hooks.changed(player)
	end
end

function DropService.start(callbacks)
	hooks = callbacks
end

return DropService
