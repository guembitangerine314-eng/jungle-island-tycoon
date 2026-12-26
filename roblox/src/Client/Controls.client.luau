-- Looking around on a computer, as in the web version of the game: move the mouse and the view turns.
-- L or a click of the wheel lets go of the mouse and takes it back, Left Alt lets go while it is held, V changes between first and
-- third person, C zooms in while it is held. An open panel, the chat and Roblox's own menu always get the mouse.
-- The keys that belong to a button are read by the script that draws the button.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Ui = require(Shared:WaitForChild("UiKit"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateRemote, ActionRemote = Remotes:WaitForChild("State"), Remotes:WaitForChild("Action")
local player = Players.LocalPlayer
local label, tween = Ui.label, Ui.tween
local CENTRE = Enum.TextXAlignment.Center

local _, root = Ui.screen("Controls", 4)
-- where a swing goes
local dot = Ui.make("Frame", { Name = "Dot", Size = UDim2.fromOffset(6, 6), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Visible = false }, root)
Ui.corner(dot, 6)
Ui.stroke(dot, Ui.OUTLINE, 1.5).Transparency = 0.3
local words = Ui.edge(label({ Name = "Words", Size = UDim2.fromOffset(700, 26), Position = UDim2.new(0.5, 0, 1, -128), AnchorPoint = Vector2.new(0.5, 1), Font = Ui.TITLE_FONT, TextSize = 19, Text = "", TextXAlignment = CENTRE, Visible = false }, root), 2.5)
local saying = 0
local function say(text: string, seconds: number)
	saying += 1
	local mine = saying
	words.Text, words.Visible = text, true
	task.delay(seconds, function()
		if saying == mine then
			words.Visible = false
		end
	end)
end

local wanted = true -- the switch in Settings, and L
local altHeld, zoomHeld = false, false
local function mouseAndKeys(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
end
local function playing(): boolean
	return player:GetAttribute("Playing") == true and next(Ui.open) == nil and UserInputService:GetFocusedTextBox() == nil and not GuiService.MenuIsOpen
end

local held = false -- is the mouse ours right now
RunService:BindToRenderStep("MouseLook", Enum.RenderPriority.Camera.Value + 1, function()
	local take = wanted and not altHeld and mouseAndKeys() and playing()
	if take then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	elseif held then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
	if take ~= held then
		held = take
		UserInputService.MouseIconEnabled = not take
		dot.Visible = take
	end
end)

local function switch()
	wanted = not wanted
	Ui.sound:Fire("click")
	say(if wanted then "Mouse look on.  L to let go of the mouse." else "Mouse look off.  Hold the right button to look, L to turn it back on.", 3)
	ActionRemote:FireServer("Toggle", "mouseFree")
end

-- first person and back. Only the limits move, for a moment, so the wheel works as always afterwards
local function changeView()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local near, far = player.CameraMinZoomDistance, player.CameraMaxZoomDistance
	if (camera.CFrame.Position - camera.Focus.Position).Magnitude > 1.2 then
		player.CameraMaxZoomDistance = 0.5
	else
		player.CameraMinZoomDistance = 13
	end
	task.wait(0.12)
	player.CameraMinZoomDistance, player.CameraMaxZoomDistance = near, far
end

local zoomFrom = nil
RunService:BindToRenderStep("Zoom", Enum.RenderPriority.Camera.Value + 2, function(dt: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	if zoomHeld and playing() then
		zoomFrom = zoomFrom or camera.FieldOfView
		camera.FieldOfView += (24 - camera.FieldOfView) * math.min(1, dt * 12)
	elseif zoomFrom then
		camera.FieldOfView += (zoomFrom - camera.FieldOfView) * math.min(1, dt * 14)
		if math.abs(zoomFrom - camera.FieldOfView) < 1 then
			zoomFrom = nil
		end
	end
end)

local busy = false
UserInputService.InputBegan:Connect(function(input, taken)
	if input.UserInputType == Enum.UserInputType.MouseButton3 then
		if playing() then
			switch()
		end
		return
	end
	if input.KeyCode == Enum.KeyCode.LeftAlt then
		altHeld = true
	end
	if taken or not playing() then
		return
	end
	if input.KeyCode == Enum.KeyCode.L then
		switch()
	elseif input.KeyCode == Enum.KeyCode.C then
		zoomHeld = true
	elseif input.KeyCode == Enum.KeyCode.V and not busy then
		busy = true
		changeView()
		busy = false
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.C then
		zoomHeld = false
	elseif input.KeyCode == Enum.KeyCode.LeftAlt then
		altHeld = false
	end
end)
UserInputService.WindowFocusReleased:Connect(function()
	altHeld, zoomHeld = false, false
end)

-- a swing goes where you look
local function watchTool(tool: Instance)
	if tool:IsA("Tool") and not tool:GetAttribute("Aimed") then
		tool:SetAttribute("Aimed", true)
		tool.Activated:Connect(function()
			local character, camera = player.Character, workspace.CurrentCamera
			local body = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if held and body and camera then
				local look = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
				if look.Magnitude > 0.05 then
					body.CFrame = CFrame.lookAt(body.Position, body.Position + look)
				end
			end
		end)
	end
end
local function watch(character: Model)
	character.ChildAdded:Connect(watchTool)
	for _, child in character:GetChildren() do
		watchTool(child)
	end
end
player.CharacterAdded:Connect(watch)
if player.Character then
	watch(player.Character)
end

local told = false
StateRemote.OnClientEvent:Connect(function(state)
	wanted = not state.mouseFree
	if not told and player:GetAttribute("Playing") and mouseAndKeys() then
		told = true
		say("Move the mouse to look.  <b>L</b> frees the mouse,  <b>V</b> first person,  <b>C</b> zoom", 9)
	end
end)
