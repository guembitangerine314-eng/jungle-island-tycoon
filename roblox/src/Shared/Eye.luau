-- What this player's camera can see. Things outside the picture, or tiny in it, need not move every frame.
local Eye = { at = Vector3.zero, look = Vector3.zAxis, slope = 2, jumped = 0 }

-- call it once at the start of a frame's work
function Eye.update(): boolean
	local camera = workspace.CurrentCamera
	if not camera then
		return false
	end
	local frame, view = camera.CFrame, camera.ViewportSize
	if (frame.Position - Eye.at).Magnitude > 45 then
		Eye.jumped = os.clock() -- a teleport: everything has to be looked at again
	end
	Eye.at, Eye.look = frame.Position, frame.LookVector
	-- how fast the picture widens with distance, out to its corners
	Eye.slope = math.tan(math.rad(camera.FieldOfView / 2)) * math.sqrt(1 + (view.X / math.max(view.Y, 1)) ^ 2)
	return true
end

-- is any part of a ball of radius r round p in the picture?
function Eye.sees(p: Vector3, r: number): boolean
	local rel = p - Eye.at
	local along = rel:Dot(Eye.look)
	if along < -r then
		return false
	end
	local side = math.sqrt(math.max(rel:Dot(rel) - along * along, 0))
	return side < math.max(along, 0) * Eye.slope + r * 1.6
end

return Eye
