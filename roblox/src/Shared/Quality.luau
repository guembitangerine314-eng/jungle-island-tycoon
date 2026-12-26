-- How much this device can draw: 3 a good computer, 2 a weak one or a good phone, 1 a weak phone.
-- Starts from what the device looks like, then follows the frame rate it really reaches.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local changed = Instance.new("BindableEvent")
local touch = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
local START, BEST = if touch then 1 else 3, if touch then 2 else 3
local Quality = { level = START, best = BEST, changed = changed.Event, isLean = false, held = false }

local function set(level: number)
	if level ~= Quality.level then
		Quality.level = level
		changed:Fire(level)
	end
end

-- the last resort, for a device that cannot keep up even at level 1: sky and lighting are then the bigger half of the work
local function setLean(lean: boolean)
	if Quality.isLean == lean then
		return
	end
	Quality.isLean = lean
	local Lighting = game:GetService("Lighting")
	Lighting.GlobalShadows = not lean
	for _, effect in Lighting:GetChildren() do
		if effect:IsA("SunRaysEffect") or effect:IsA("BloomEffect") then
			effect.Enabled = not lean
		end
	end
	local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if clouds then
		clouds.Enabled = not lean
	end
end
function Quality.lean()
	setLean(true)
end

-- the player's own choice in Settings: everything at its lightest, and it stays there. Off: back to following the frame rate
function Quality.hold(low: boolean)
	if low == Quality.held then
		return
	end
	Quality.held = low
	setLean(low)
	Quality.best = BEST
	set(if low then 1 else START)
end

local forced = workspace:GetAttribute("TestQuality") -- Studio: hold one level while looking at it
if forced then
	Quality.level = forced
else
	task.spawn(function()
		task.wait(12) -- the first seconds are spent loading
		local good, bad = 0, 0
		local away = false -- a window in the background draws slowly on purpose: that says nothing about the device
		UserInputService.WindowFocusReleased:Connect(function()
			away = true
		end)
		UserInputService.WindowFocused:Connect(function()
			away = false
		end)
		while true do
			local skip = away
			local frames, start = 0, os.clock()
			local count = RunService.RenderStepped:Connect(function()
				frames += 1
			end)
			task.wait(3)
			count:Disconnect()
			local fps = frames / (os.clock() - start)
			if skip or away or Quality.held then
				good, bad = 0, 0
				continue
			end
			bad = if fps < 44 then bad + 1 else 0
			good = if fps > 56 then good + 1 else 0
			if bad >= 2 and Quality.level > 1 then
				bad = 0
				Quality.best = Quality.level - 1 -- it could not hold that level: do not climb back
				set(Quality.level - 1)
			elseif bad >= 3 then
				Quality.lean()
			elseif good >= 7 and Quality.level < Quality.best then
				good = 0
				set(Quality.level + 1)
			end
		end
	end)
end

return Quality
