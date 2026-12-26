-- The owner's panel, for streams and update nights. It only appears if the server says this player is the owner, and the server
-- checks again on every press.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local Ui = require(Shared:WaitForChild("UiKit"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateRemote, ActionRemote = Remotes:WaitForChild("State"), Remotes:WaitForChild("Action")
local CENTRE = Enum.TextXAlignment.Center

local built = false
local function build()
	built = true
	local _, root = Ui.screen("Owner", 6)
	local open = Ui.chunky(root, UDim2.fromOffset(92, 38), UDim2.new(1, -108, 0, 330), Ui.INK, Color3.new(0, 0, 0))
	open.button.Name = "Open"
	Ui.label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 17, TextColor3 = Ui.PAPER, Text = "Owner", TextXAlignment = CENTRE }, open.button)
	Ui.onLayout(function(m)
		open.holder.Position = if m.compact then UDim2.fromOffset(12, 290) else UDim2.new(1, -108, 0, 330)
	end)
	local panel = Ui.paper({ Name = "Panel", Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }, root)
	local _, line, close = Ui.panelHead(panel, "Owner")
	line.Text = "Only you see this. Every press reaches real players."
	local body = Ui.scroller(panel, 74, 330)
	Ui.fitPanel(panel, 560, 410, body, 74, 4)
	local everywhere = false
	local scope = Ui.chunky(body, UDim2.new(1, -36, 0, 48), UDim2.fromOffset(18, 14), Ui.LEATHER, Ui.LEATHER_DARK)
	scope.button.Name = "Scope"
	local scopeText = Ui.label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 19, TextColor3 = Ui.PAPER, Text = "Where: this server", TextXAlignment = CENTRE }, scope.button)
	scope.button.MouseButton1Click:Connect(function()
		everywhere = not everywhere
		scopeText.Text = if everywhere then "Where: EVERY server" else "Where: this server"
		scope.button.BackgroundColor3 = if everywhere then Ui.STAMP else Ui.LEATHER
	end)
	local list = {}
	for _, event in GameData.EVENTS do
		table.insert(list, { "Start " .. event.name, "event:" .. event.id })
	end
	table.insert(list, { "Server Luck x2", "luck" })
	table.insert(list, { "Party Rush x2", "party" })
	table.insert(list, { "A Coin Rush for all", "gift" })
	for i, item in list do
		local b = Ui.chunky(body, UDim2.fromOffset(255, 52), UDim2.fromOffset(18 + ((i - 1) % 2) * 267, 76 + (i - 1) // 2 * 62), Ui.LEAF, Ui.LEAF_LIP)
		b.button.Name = item[2]
		Ui.label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 18, TextColor3 = Color3.new(1, 1, 1), Text = item[1], TextXAlignment = CENTRE }, b.button)
		b.button.MouseButton1Click:Connect(function()
			ActionRemote:FireServer("Owner", item[2], everywhere)
		end)
	end
	open.button.MouseButton1Click:Connect(function()
		panel.Visible = not panel.Visible
	end)
	close.MouseButton1Click:Connect(function()
		panel.Visible = false
	end)
	Ui.panel.Event:Connect(function()
		panel.Visible = false
	end)
end
StateRemote.OnClientEvent:Connect(function(state)
	if state.owner and not built then
		build()
	end
end)
