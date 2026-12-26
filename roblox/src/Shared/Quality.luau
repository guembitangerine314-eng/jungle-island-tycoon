-- How much this device can draw: 3 a good computer, 2 a weak one or a good phone, 1 a weak phone.
-- Starts from what the device looks like, then follows the frame rate it really reaches.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local changed = Instance.new("BindableEvent")
local touch = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
local Quality = { level = if touch then 1 else 3, best = if touch then 2 else 3, changed = changed.Event, isLean = false }

local function set(level: number)
	if level ~= Quality.level then
		Quality.level = level
		changed:Fire(level)
	end
end

-- the last resort, for a device that cannot keep up even at level 1: sky and lighting are then the bigger half of the work
function Quality.lean()
	if Quality.isLean then
		return
	end
	Quality.isLean = true
	local Lighting = game:GetService("Lighting")
	Lighting.GlobalShadows = false
	for _, effect in Lighting:GetChildren() do
		if effect:IsA("SunRaysEffect") or effect:IsA("BloomEffect") then
			effect.Enabled = false
		end
	end
	local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if clouds then
		clouds.Enabled = false
	end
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
			if skip or away then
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
