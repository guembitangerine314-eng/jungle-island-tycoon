-- Walk for a moment and you break into a run. How fast depends on the Speed a player has bought (the server's number).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameData"))
local player = Players.LocalPlayer

local WALK_FOR = 0.35 -- seconds of walking before the run
local moving, speed = 0, GameData.WALK_SPEED
local baseView = nil

RunService.Heartbeat:Connect(function(dt)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		moving = 0
		return
	end
	local run = player:GetAttribute("RunSpeed") or GameData.RUN_SPEED
	moving = if humanoid.MoveDirection.Magnitude > 0.1 then moving + dt else 0
	local want = if moving > WALK_FOR then run else GameData.WALK_SPEED
	-- up to speed in about a third of a second, back to a walk at once
	speed = if want > speed then math.min(want, speed + (run - GameData.WALK_SPEED) * dt * 3) else want
	if math.abs(humanoid.WalkSpeed - speed) > 0.05 then
		humanoid.WalkSpeed = speed
	end
	-- the view widens a little at a sprint, unless something else (a big find) is using the zoom
	local camera = workspace.CurrentCamera
	if camera then
		baseView = baseView or camera.FieldOfView
		local k = math.clamp((speed - GameData.WALK_SPEED) / 21, 0, 1)
		local view = baseView + 9 * k
		if math.abs(camera.FieldOfView - view) < 6 then
			camera.FieldOfView += (view - camera.FieldOfView) * math.min(1, dt * 6)
		end
	end
end)
