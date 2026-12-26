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
	First = game:GetService("ReplicatedFirst"),
}
-- Roblox has its own mouse lock on Left Shift; Client/Controls does that job here
game:GetService("StarterPlayer").EnableMouseLockOption = false
local report = {}
for _, item in {
	{ "Shared", "GameData" }, { "Shared", "Odds" }, { "Shared", "PlantModels" }, { "Shared", "AnimalModels" }, { "Shared", "WeaponModels" }, { "Shared", "UiArt1" }, { "Shared", "UiArt" }, { "Shared", "UiKit" }, { "Shared", "MapData" }, { "Shared", "MapArt1" }, { "Shared", "MapArt2" }, { "Shared", "MapArt3" }, { "Shared", "MapArt" }, { "Shared", "Lava" }, { "Shared", "SoundBank" },
	{ "Shared", "ForestData" }, { "Shared", "AnimalData" }, { "Shared", "Forest" }, { "Shared", "MeshKit" }, { "Shared", "Quality" }, { "Shared", "Eye" }, { "Shared", "Intro" }, { "Server", "MeshBuilder" },
	{ "Server", "DataService" }, { "Server", "AnimalService" }, { "Server", "TreeService" }, { "Server", "FishingService" }, { "Server", "BoardService" }, { "Server", "StoreService" }, { "Server", "DropService" }, { "Server", "FriendService" }, { "Server", "RewardService" },
	{ "Server", "OwnerService" }, { "Server", "Track" }, { "Server", "BadgeKeeper" }, { "Server", "GameServer", "server", "Script" },
	{ "Client", "Hud", "client", "LocalScript" }, { "Client", "Animals", "client", "LocalScript" }, { "Client", "Supplies", "client", "LocalScript" },
	{ "Client", "Camps", "client", "LocalScript" }, { "Client", "Events", "client", "LocalScript" }, { "Client", "Store", "client", "LocalScript" },
	{ "Client", "Rewards", "client", "LocalScript" }, { "Client", "Guide", "client", "LocalScript" }, { "Client", "Owner", "client", "LocalScript" }, { "Client", "Map", "client", "LocalScript" }, { "Client", "Runner", "client", "LocalScript" }, { "Client", "Controls", "client", "LocalScript" }, { "Client", "Combat", "client", "LocalScript" },
	{ "Client", "Auras", "client", "LocalScript" }, { "Client", "Sounds", "client", "LocalScript" }, { "Client", "Settings", "client", "LocalScript" }, { "Client", "ChatTag", "client", "LocalScript" }, { "Client", "Forest", "client", "LocalScript" }, { "Client", "Undergrowth", "client", "LocalScript" }, { "Client", "Life", "client", "LocalScript" }, { "Client", "Scenery", "client", "LocalScript" }, { "First", "LoadingArt" }, { "First", "Loading", "client", "LocalScript" },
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
-- the art pack, cut into pieces a script can hold; not needed once the art has been uploaded (Tools/UploadArt)
local storage = game:GetService("ServerStorage")
local pack = storage:FindFirstChild("MeshPack")
if pack then
	pack:Destroy()
end
local meshes = game:GetService("ReplicatedStorage"):FindFirstChild("Meshes")
local text = HttpService:GetAsync(root .. "art/pack.txt")
if not meshes or meshes:GetAttribute("Pack") ~= #text then
	pack = Instance.new("Folder")
	pack.Name = "MeshPack"
	for i = 1, math.ceil(#text / 180000) do
		local piece = Instance.new("ModuleScript")
		piece.Name = "Pack" .. i
		piece.Source = "return [==[" .. (if text:sub((i - 1) * 180000 + 1, (i - 1) * 180000 + 1) == "\n" then "\n" else "") .. text:sub((i - 1) * 180000 + 1, i * 180000) .. "]==]"
		piece.Parent = pack
	end
	pack.Parent = storage
	table.insert(report, "art pack " .. #text)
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
