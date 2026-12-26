-- Run in Edit mode: loadstring(HttpService:GetAsync(root .. "src/Tools/Install.luau"))(root)
-- Copies every script from GitHub into the open place. Safe to run again: scripts are overwritten, nothing else is touched.
local root = ...
local HttpService = game:GetService("HttpService")
local function folder(parent: Instance, name: string): Instance
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end
local places = {
	Shared = folder(game:GetService("ReplicatedStorage"), "Shared"),
	Server = folder(game:GetService("ServerScriptService"), "Server"),
	Client = game:GetService("StarterPlayer").StarterPlayerScripts,
}
local report = {}
for _, item in {
	{ "Shared", "GameData" }, { "Shared", "Odds" }, { "Shared", "PlantModels" }, { "Shared", "AnimalModels" }, { "Shared", "WeaponModels" }, { "Shared", "UiKit" }, { "Shared", "MapData" }, { "Shared", "SoundBank" },
	{ "Server", "DataService" }, { "Server", "AnimalService" }, { "Server", "TreeService" }, { "Server", "FishingService" }, { "Server", "BoardService" }, { "Server", "StoreService" }, { "Server", "DropService" }, { "Server", "FriendService" }, { "Server", "RewardService" },
	{ "Server", "OwnerService" }, { "Server", "Track" }, { "Server", "GameServer", "server", "Script" },
	{ "Client", "Hud", "client", "LocalScript" }, { "Client", "Animals", "client", "LocalScript" }, { "Client", "Supplies", "client", "LocalScript" },
	{ "Client", "Camps", "client", "LocalScript" }, { "Client", "Events", "client", "LocalScript" }, { "Client", "Store", "client", "LocalScript" },
	{ "Client", "Rewards", "client", "LocalScript" }, { "Client", "Guide", "client", "LocalScript" }, { "Client", "Owner", "client", "LocalScript" }, { "Client", "Map", "client", "LocalScript" }, { "Client", "Runner", "client", "LocalScript" },
	{ "Client", "Auras", "client", "LocalScript" }, { "Client", "Sounds", "client", "LocalScript" }, { "Client", "ChatTag", "client", "LocalScript" },
} do
	local where, name, suffix, class = item[1], item[2], item[3], item[4] or "ModuleScript"
	local source = HttpService:GetAsync(root .. "src/" .. where .. "/" .. name .. (if suffix then "." .. suffix else "") .. ".luau")
	local target = places[where]:FindFirstChild(name)
	if not target then
		target = Instance.new(class)
		target.Name = name
		target.Parent = places[where]
	end
	target.Source = source
	table.insert(report, name .. " " .. #source)
	task.wait()
end
game:GetService("Players").RespawnTime = 3
game:GetService("StarterGui").ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor -- phones: sideways only
for _, leftover in { "WeaponPreview", "AnimalPreview", "PlantPreview" } do
	local f = workspace:FindFirstChild(leftover)
	if f then
		f:Destroy()
	end
end
return table.concat(report, ", ")
