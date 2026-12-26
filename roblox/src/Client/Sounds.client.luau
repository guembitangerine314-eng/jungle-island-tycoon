-- Everything a player hears. Effects follow what the server reports and what the screens ask for (Ui.sound);
-- the island's own voice changes with the ring they stand in and the event overhead; now and then a quiet tune.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local Bank = require(Shared:WaitForChild("SoundBank"))
local Ui = require(Shared:WaitForChild("UiKit"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateRemote, NotifyRemote = Remotes:WaitForChild("State"), Remotes:WaitForChild("Notify")
local player = Players.LocalPlayer
local world = workspace:WaitForChild("World")
local HUB: Vector3 = world:GetAttribute("Hub") or Vector3.zero
local FLAT = Vector3.new(1, 0, 1)

local function groupOf(name: string, volume: number): SoundGroup
	local group = Instance.new("SoundGroup")
	group.Name = name
	group.Volume = volume
	group.Parent = SoundService
	return group
end
local effects, ambience, music = groupOf("Effects", 1), groupOf("Ambience", 1), groupOf("Music", 1)

local function idOf(entry): string
	local id = if type(entry.id) == "table" then entry.id[math.random(#entry.id)] else entry.id
	return "rbxassetid://" .. id
end
local lastPlayed = {}
-- plays an effect, flat in the ears or, with `at`, from a place in the world
local function play(name: string, at: Vector3?)
	local entry = Bank[name]
	local now = os.clock()
	if not entry or now - (lastPlayed[name] or -1) < 0.04 then
		return
	end
	lastPlayed[name] = now
	local sound = Instance.new("Sound")
	sound.SoundId = idOf(entry)
	sound.Volume = entry.volume
	sound.PlaybackSpeed = 0.96 + math.random() * 0.08
	sound.SoundGroup = effects
	if at then
		local place = Instance.new("Attachment")
		place.WorldPosition = at
		place.Parent = workspace.Terrain
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = 12
		sound.RollOffMaxDistance = entry.far or 120
		sound.Parent = place
		sound:Play()
		Debris:AddItem(place, 12)
	else
		sound.Parent = SoundService
		sound:Play()
		Debris:AddItem(sound, 12)
	end
end
-- the first press should not wait for a download
task.spawn(function()
	local list = {}
	for _, name in { "click", "pick", "plant", "coins", "step", "find", "swing", "hit" } do
		local entry = Bank[name]
		for _, id in if type(entry.id) == "table" then entry.id else { entry.id } do
			local sound = Instance.new("Sound")
			sound.SoundId = "rbxassetid://" .. id
			table.insert(list, sound)
		end
	end
	game:GetService("ContentProvider"):PreloadAsync(list)
end)

----------------------------------------------------------------------------------------------------
-- what the screens ask for
----------------------------------------------------------------------------------------------------
Ui.sound.Event:Connect(function(name: string)
	play(name)
end)
Ui.panel.Event:Connect(function()
	play("page")
end)

----------------------------------------------------------------------------------------------------
-- what happens
----------------------------------------------------------------------------------------------------
local function findSound(oneIn: number): string
	return if oneIn >= 5000 then "huge" elseif oneIn >= 500 then "epic" elseif oneIn >= 60 then "rare" else "find"
end
NotifyRemote.OnClientEvent:Connect(function(info)
	local kind = info.kind
	if kind == "find" then
		play("pick")
		if info.newSpecies or info.newVariant or info.oneIn >= 60 then
			task.delay(0.12, play, findSound(info.oneIn))
		end
	elseif kind == "planted" then
		play("plant")
	elseif kind == "sold" or kind == "offline" then
		play("coins")
	elseif kind == "rebirth" then
		play("rebirth")
	elseif kind == "hit" then
		play(if info.wood then "chop" else "hit", info.at)
	elseif kind == "felled" then
		play("fall", info.from)
		task.delay(1.05, play, "crash", info.from)
		if info.by == player.UserId then
			play("coins")
		end
	elseif kind == "bite" then
		play("bite")
	elseif kind == "hurt" then
		play("hurt")
	elseif kind == "died" then
		play("died")
	elseif kind == "crate" then
		play("flap")
		task.delay(0.5, play, "flap")
		task.delay(1.05, play, "gate")
		task.delay(2, play, "crate")
		task.delay(2.15, play, if info.tier >= 4 then "huge" elseif info.tier == 3 then "epic" elseif info.tier == 2 then "rare" else "find")
	elseif kind == "serverLuck" or kind == "partyRush" then
		play("rare")
	end
end)

-- the weapon in hand
local function watch(tool: Instance)
	if tool:IsA("Tool") and tool:GetAttribute("Weapon") and not tool:GetAttribute("Heard") then
		tool:SetAttribute("Heard", true)
		local last = 0
		tool.Activated:Connect(function()
			if tool:GetAttribute("Weapon") ~= "rod" and os.clock() - last >= (tool:GetAttribute("Cooldown") or 0.55) then
				last = os.clock()
				play("swing")
			end
		end)
	end
end
local function onCharacter(character: Model)
	character.ChildAdded:Connect(watch)
	for _, child in character:GetChildren() do
		watch(child)
	end
end
player.CharacterAdded:Connect(onCharacter)
if player.Character then
	onCharacter(player.Character)
end

-- a cast
task.spawn(function()
	local floats = workspace:WaitForChild("Floats", 30)
	if floats then
		floats.ChildAdded:Connect(function(float)
			task.wait()
			if float:GetAttribute("Owner") == player.UserId then
				play("reel")
				task.delay(0.35, play, "splash")
			end
		end)
	end
end)

-- an animal winding up to strike is heard before it lands
task.spawn(function()
	local animals = workspace:WaitForChild("Animals", 30)
	if not animals then
		return
	end
	local voiced = {}
	local function listen(part: Instance)
		if not part:IsA("BasePart") then
			return
		end
		part:GetAttributeChangedSignal("State"):Connect(function()
			if part:GetAttribute("State") ~= "windup" or os.clock() - (voiced[part] or -99) < 6 then
				return
			end
			voiced[part] = os.clock()
			local spec = GameData.animalById[part:GetAttribute("Species") or ""]
			if spec and spec.tier >= 3 then
				play(if spec.tier >= 6 then "roar" else "growl", part.Position)
			end
		end)
		part.Destroying:Once(function()
			voiced[part] = nil
		end)
	end
	animals.ChildAdded:Connect(listen)
	for _, part in animals:GetChildren() do
		listen(part)
	end
end)

----------------------------------------------------------------------------------------------------
-- the island's own voice
----------------------------------------------------------------------------------------------------
local loops = {}
for name, entry in Bank.loops do
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = idOf(entry)
	sound.Looped = true
	sound.Volume = 0
	sound.SoundGroup = ambience
	sound.Parent = SoundService
	loops[name] = { sound = sound, full = entry.volume, now = 0 }
end
local function fade(name: string, share: number)
	local loop = loops[name]
	local want = loop.full * share
	if math.abs(want - loop.now) < 0.004 then
		return
	end
	loop.now = want
	if want > 0 and not loop.sound.IsPlaying then
		loop.sound:Play()
	end
	local tween = TweenService:Create(loop.sound, TweenInfo.new(2.5), { Volume = want })
	tween.Completed:Connect(function()
		if loop.now == 0 then
			loop.sound:Pause()
		end
	end)
	tween:Play()
end
-- the waterfall, heard from where it stands
task.spawn(function()
	local marks = world:WaitForChild("Landmarks", 30)
	local falls = marks and marks:FindFirstChild("Waterfall")
	if falls then
		local place = Instance.new("Attachment")
		place.WorldPosition = (falls:GetAttribute("At") or falls:GetPivot().Position) + Vector3.new(0, 12, 0)
		place.Parent = workspace.Terrain
		local sound = Instance.new("Sound")
		sound.SoundId = idOf(Bank.waterfall)
		sound.Looped = true
		sound.Volume = Bank.waterfall.volume
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = 40
		sound.RollOffMaxDistance = Bank.waterfall.far
		sound.SoundGroup = ambience
		sound.Parent = place
		sound:Play()
	end
end)
task.spawn(function()
	local volcano = Vector3.new(610, 0, -570)
	local nextThunder = 0
	while true do
		local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local at = if body then body.Position else HUB
		local far = ((at - HUB) * FLAT).Magnitude
		local event = ReplicatedStorage:GetAttribute("Event") or ""
		local night = event == "ember_night" or event == "comet_night"
		local rain = event == "monsoon"
		local quiet = if rain then 0.45 else 1
		local deep = math.clamp((far - 500) / 500, 0, 1)
		fade("birds", if night then 0 else (1 - deep * 0.8) * quiet)
		fade("deep", if night then 0.3 * deep else deep * quiet)
		fade("frogs", if night then 1 else 0)
		fade("rain", if rain then 1 else 0)
		fade("rumble", math.max(math.clamp((far - 1350) / 250, 0, 1) * 0.6, 1 - math.clamp((((at - volcano) * FLAT).Magnitude - 150) / 350, 0, 1)))
		if rain and os.clock() > nextThunder then
			if nextThunder > 0 then
				play("thunder")
			end
			nextThunder = os.clock() + 18 + math.random() * 25
		end
		task.wait(1)
	end
end)

----------------------------------------------------------------------------------------------------
-- music, quiet, with long pauses
----------------------------------------------------------------------------------------------------
StateRemote.OnClientEvent:Connect(function(state)
	music.Volume = if state.musicOff then 0 else 1
	effects.Volume, ambience.Volume = if state.sfxOff then 0 else 1, if state.sfxOff then 0 else 1
end)
task.spawn(function()
	task.wait(4)
	local n = math.random(#Bank.music)
	while true do
		local entry = Bank.music[n]
		n = n % #Bank.music + 1
		local tune = Instance.new("Sound")
		tune.SoundId = "rbxassetid://" .. entry.id
		tune.Volume = 0
		tune.SoundGroup = music
		tune.Parent = SoundService
		tune:Play()
		TweenService:Create(tune, TweenInfo.new(3), { Volume = entry.volume }):Play()
		-- a tune that never loads must not hold up the next one
		local began = os.clock()
		while (tune.IsPlaying or not tune.IsLoaded) and os.clock() - began < 400 do
			if not tune.IsLoaded and os.clock() - began > 25 then
				break
			end
			task.wait(1)
		end
		tune:Destroy()
		task.wait(Bank.musicPause)
	end
end)
