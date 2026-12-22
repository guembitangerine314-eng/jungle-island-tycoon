-- The Supplies panel (weapons you own, three crates with their odds) and the parachute drop that opens a crate.
-- The server has already decided what is inside before the crate appears here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local WeaponModels = require(Shared:WaitForChild("WeaponModels"))
local Ui = require(Shared:WaitForChild("UiKit"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateRemote, NotifyRemote, ActionRemote = Remotes:WaitForChild("State"), Remotes:WaitForChild("Notify"), Remotes:WaitForChild("Action")

local make, label, paper, chunky, coin, corner, stroke, tween = Ui.make, Ui.label, Ui.paper, Ui.chunky, Ui.coin, Ui.corner, Ui.stroke, Ui.tween
local commas, onPaper, hex, rgb = GameData.commas, Ui.onPaper, Ui.hex, Ui.rgb
local CENTRE = Enum.TextXAlignment.Center
local TIERS = GameData.WEAPON_TIERS

local _, root = Ui.screen("Supplies", 6)
local state = nil
local kind = "sword"

local function percent(p: number): string
	local text = string.format("%.2f", p * 100):gsub("0+$", ""):gsub("%.$", "")
	return text .. "%"
end

local function picture(parent: Instance, weapon: string, tier: number, size: UDim2, position: UDim2)
	local view = make("ViewportFrame", { Size = size, Position = position, BackgroundTransparency = 1, Ambient = rgb(180, 180, 180), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -1, -1.4) }, parent)
	local model = WeaponModels.model(weapon, tier)
	model.Parent = view
	local cf, extent = model:GetBoundingBox()
	local camera = make("Camera", { FieldOfView = 30 }, view)
	view.CurrentCamera = camera
	-- seen from the flat side, leaning, so long blades fill the frame corner to corner
	local reach = math.max(extent.Y, extent.Z)
	camera.CFrame = CFrame.lookAt(cf.Position + Vector3.new(reach * 1.75, 0, 0), cf.Position) * CFrame.Angles(0, 0, math.rad(38))
	return view
end

----------------------------------------------------------------------------------------------------
-- the panel
----------------------------------------------------------------------------------------------------
local shade = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false }, root)
local panel = paper({ Name = "Panel", Size = UDim2.fromOffset(900, 664), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }, root)
local head = make("Frame", { Size = UDim2.new(1, 0, 0, 74), BackgroundColor3 = Ui.LEATHER, BorderSizePixel = 0 }, panel)
corner(head, 12)
make("Frame", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14), BackgroundColor3 = Ui.LEATHER, BorderSizePixel = 0 }, head)
label({ Size = UDim2.fromOffset(300, 36), Position = UDim2.fromOffset(22, 8), Font = Ui.TITLE_FONT, TextSize = 30, TextColor3 = Ui.PAPER, Text = "Supplies" }, head)
label({ Size = UDim2.fromOffset(560, 22), Position = UDim2.fromOffset(23, 44), TextSize = 16, TextColor3 = rgb(240, 220, 180), Text = "Pick swords, axes or rods, then a crate. A plane drops it with one inside." }, head)
local close = chunky(head, UDim2.fromOffset(92, 44), UDim2.new(1, -108, 0, 14), Ui.STAMP, rgb(130, 36, 26))
label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 20, TextColor3 = Color3.new(1, 1, 1), Text = "Close", TextXAlignment = CENTRE }, close.button)

local tabs = {}
for i, k in GameData.WEAPON_KINDS do
	local tab = chunky(panel, UDim2.fromOffset(112, 48), UDim2.fromOffset(18 + (i - 1) * 120, 86), Ui.IDLE, Ui.IDLE_LIP)
	label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 21, TextColor3 = Color3.new(1, 1, 1), Text = GameData.WEAPONS[k].label .. "s", TextXAlignment = CENTRE }, tab.button)
	tabs[k] = tab
end
local using = label({ Size = UDim2.fromOffset(496, 48), Position = UDim2.fromOffset(386, 84), TextSize = 16, TextWrapped = true, Text = "" }, panel)

-- five weapon cards
local rack = make("Frame", { Size = UDim2.fromOffset(864, 168), Position = UDim2.fromOffset(18, 146), BackgroundTransparency = 1 }, panel)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder }, rack)
local cards = {}
for tier = 1, #TIERS do
	local card = make("Frame", { Size = UDim2.fromOffset(165, 168), BackgroundColor3 = Ui.PAPER_DARK, BorderSizePixel = 0, LayoutOrder = tier }, rack)
	corner(card, 10)
	local views = {}
	for _, k in GameData.WEAPON_KINDS do
		views[k] = picture(card, k, tier, UDim2.fromOffset(110, 92), UDim2.new(0.5, -55, 0, 4))
	end
	cards[tier] = {
		card = card, views = views, edge = stroke(card, Ui.PAPER_EDGE, 2),
		name = label({ Size = UDim2.new(1, -8, 0, 18), Position = UDim2.fromOffset(4, 98), FontFace = Ui.BODY_HEAVY, TextSize = 15, TextXAlignment = CENTRE, Text = "" }, card),
		line = label({ Size = UDim2.new(1, -8, 0, 16), Position = UDim2.fromOffset(4, 118), TextSize = 14, TextXAlignment = CENTRE, Text = "" }, card),
		note = label({ Size = UDim2.new(1, -8, 0, 16), Position = UDim2.fromOffset(4, 138), TextSize = 13, TextColor3 = Ui.INK_SOFT, TextXAlignment = CENTRE, Text = "" }, card),
	}
end

-- three crates, each with its whole odds table in view
local crateCards = {}
for i, crate in GameData.CRATES do
	local card = make("Frame", { Size = UDim2.fromOffset(282, 284), Position = UDim2.fromOffset(18 + (i - 1) * 291, 326), BackgroundColor3 = rgb(250, 242, 220), BorderSizePixel = 0 }, panel)
	corner(card, 10)
	stroke(card, Ui.PAPER_EDGE, 2)
	label({ Size = UDim2.new(1, -28, 0, 28), Position = UDim2.fromOffset(14, 8), Font = Ui.TITLE_FONT, TextSize = 22, Text = crate.name }, card)
	for tier, odds in crate.odds do
		local y = 42 + (tier - 1) * 33
		local bar = make("Frame", { Size = UDim2.new(1, -28, 0, 28), Position = UDim2.fromOffset(14, y), BackgroundColor3 = Ui.PAPER_DARK, BorderSizePixel = 0 }, card)
		corner(bar, 6)
		if odds > 0 then
			-- the bar's length is the cube root of the chance, so the rare ones can still be seen
			local fill = make("Frame", { Size = UDim2.fromScale(math.max(0.03, odds ^ (1 / 3)), 1), BackgroundColor3 = TIERS[tier].color, BackgroundTransparency = 0.45, BorderSizePixel = 0 }, bar)
			corner(fill, 6)
		end
		label({ Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.fromOffset(10, 0), FontFace = Ui.BODY_HEAVY, TextSize = 15, Text = TIERS[tier].name, TextTransparency = if odds > 0 then 0 else 0.5 }, bar)
		label({ Size = UDim2.new(1, -10, 1, 0), FontFace = Ui.BODY_HEAVY, TextSize = 15, Text = if odds > 0 then percent(odds) else "None", TextTransparency = if odds > 0 then 0 else 0.5, TextXAlignment = Enum.TextXAlignment.Right }, bar)
	end
	local buy = chunky(card, UDim2.new(1, -28, 0, 58), UDim2.fromOffset(14, 214), Ui.IDLE, Ui.IDLE_LIP)
	coin(buy.button, 22, UDim2.new(0, 22, 0.5, 0), Vector2.new(0, 0.5))
	label({ Size = UDim2.new(1, -54, 1, 0), Position = UDim2.fromOffset(54, 0), Font = Ui.TITLE_FONT, TextSize = 22, TextColor3 = Color3.new(1, 1, 1), Text = commas(crate.price) }, buy.button)
	crateCards[i] = buy
end
local rules = label({ Size = UDim2.new(1, -40, 0, 34), Position = UDim2.new(0, 20, 1, -46), TextSize = 14, TextColor3 = Ui.INK_SOFT, TextWrapped = true, Text = "" }, panel)

local function refresh()
	if not state then
		return
	end
	local owned = state.weapons[kind]
	local best, bestLevel = GameData.bestWeapon(owned)
	local now = GameData.weaponStats(kind, best, bestLevel)
	using.Text = "In your hands: <b>" .. now.name .. (if bestLevel > 0 then " +" .. bestLevel else "") .. "</b>, " .. now.powerText .. (if kind == "axe" then ", " .. commas(now.chop) .. " to trees, wood sells for x" .. now.yield else "") .. ". You always carry your best."
	rules.Text = "Luck does not change these chances. One you already own sharpens it: +" .. math.round(GameData.sharpenStep(kind) * 100) .. "% " .. (if kind == "rod" then "bite chance" else "damage") .. ", up to " .. GameData.SHARPEN_MAX .. " times. After that you get " .. math.round(GameData.CRATE_REFUND * 100) .. "% of the crate's price back."
	for k, tab in tabs do
		tab.button.BackgroundColor3 = if k == kind then Ui.LEATHER else Ui.IDLE
		tab.holder.BackgroundColor3 = if k == kind then Ui.LEATHER_DARK else Ui.IDLE_LIP
	end
	for tier, c in cards do
		local level = owned[tostring(tier)]
		local stats = GameData.weaponStats(kind, tier, level or 0)
		local color = onPaper(TIERS[tier].color)
		for k, view in c.views do
			view.Visible = k == kind
			view.ImageColor3 = if level then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
			view.ImageTransparency = if level then 0 else 0.55
		end
		c.name.Text = stats.name
		c.name.TextColor3 = if level then color else Ui.INK_SOFT
		c.line.Text = if kind == "rod" then string.format("%.1f", stats.bite * 100):gsub("%.0$", "") .. "% bite chance" else stats.powerText
		c.note.Text = if not level then "Not owned" elseif level == 0 then "Owned" else "Sharpened " .. level .. " of " .. GameData.SHARPEN_MAX
		c.card.BackgroundColor3 = if level then rgb(250, 242, 220) else Ui.PAPER_DARK
		c.edge.Color = if tier == best then Ui.LEAF_LIP elseif level then color else Ui.PAPER_EDGE
		c.edge.Thickness = if tier == best then 4 else 2
	end
	for i, buy in crateCards do
		local can = state.coins >= GameData.CRATES[i].price
		buy.button.BackgroundColor3 = if can then Ui.LEAF else Ui.IDLE
		buy.holder.BackgroundColor3 = if can then Ui.LEAF_LIP else Ui.IDLE_LIP
	end
end

local function setOpen(open: boolean)
	shade.Visible = open
	panel.Visible = open
	if open then
		refresh()
	end
end
for k, tab in tabs do
	tab.button.MouseButton1Click:Connect(function()
		kind = k
		refresh()
	end)
end
close.button.MouseButton1Click:Connect(function()
	setOpen(false)
end)
shade.MouseButton1Click:Connect(function()
	setOpen(false)
end)
Ui.panel.Event:Connect(function(name: string)
	setOpen(name == "supplies" and not panel.Visible)
end)

local showing = false
local waitingSince = 0
local function order(i: number)
	if showing or os.clock() - waitingSince < 1 then
		return
	end
	waitingSince = os.clock()
	ActionRemote:FireServer("OpenCrate", kind, i)
end
for i, buy in crateCards do
	buy.button.MouseButton1Click:Connect(function()
		order(i)
	end)
end

----------------------------------------------------------------------------------------------------
-- the drop: a crate comes down on a parachute, lands, strains, and bursts open
----------------------------------------------------------------------------------------------------
local stage = make("TextButton", { Name = "Drop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(20, 26, 22), BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 30 }, root)

local function solid(parent: Instance, size: Vector3, color: Color3, material: Enum.Material, sphere: boolean?): Part
	local p = Instance.new("Part")
	p.Size = size
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if sphere then
		make("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, p)
	end
	p.Parent = parent
	return p
end

local function playDrop(info)
	local tier = TIERS[info.tier]
	local crate = GameData.CRATES[info.crate]
	stage.Visible = true
	panel.Visible = false
	tween(stage, 0.25, { BackgroundTransparency = 0.12 })

	local rays = make("Frame", { Size = UDim2.fromOffset(1700, 1700), Position = UDim2.fromScale(0.5, 0.42), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 31, Visible = false }, stage)
	for i = 0, 8 do
		make("Frame", { Size = UDim2.new(1, 0, 0, 54), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = i * 20, BackgroundColor3 = tier.color, BackgroundTransparency = 0.8, BorderSizePixel = 0, ZIndex = 31 }, rays)
	end
	local view = make("ViewportFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 32, Ambient = rgb(160, 160, 160), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -1.6, -1) }, stage)
	local camera = make("Camera", { FieldOfView = 40 }, view)
	-- 0: far enough back to see the whole parachute; 1: close on the crate, which sits above the result card
	local function frame(k: number)
		k = k * k * (3 - 2 * k)
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 7, 36):Lerp(Vector3.new(0, 4.4, 22), k), Vector3.new(0, 7, 0):Lerp(Vector3.new(0, 1.9, 0), k))
	end
	frame(0)
	view.CurrentCamera = camera

	-- six panels, so it can come apart; each remembers where it sits and which way it flies
	local WOOD = ({ rgb(170, 122, 74), rgb(106, 122, 84), rgb(96, 74, 60) })[info.crate]
	local STRAP = ({ rgb(92, 62, 38), rgb(224, 186, 80), rgb(150, 96, 240) })[info.crate]
	local box = {}
	for _, f in {
		{ V3 = Vector3.new(4, 4, 0.3), at = CFrame.new(0, 2, 1.85), out = Vector3.new(0.4, 1, 3) }, { V3 = Vector3.new(4, 4, 0.3), at = CFrame.new(0, 2, -1.85), out = Vector3.new(-0.4, 1, -3) },
		{ V3 = Vector3.new(0.3, 4, 3.4), at = CFrame.new(1.85, 2, 0), out = Vector3.new(3.4, 0.8, 0) }, { V3 = Vector3.new(0.3, 4, 3.4), at = CFrame.new(-1.85, 2, 0), out = Vector3.new(-3.4, 0.8, 0) },
		{ V3 = Vector3.new(4, 0.3, 4), at = CFrame.new(0, 4, 0), out = Vector3.new(0.6, 5, -0.6) }, { V3 = Vector3.new(3.8, 0.3, 3.8), at = CFrame.new(0, 0.15, 0), out = Vector3.new(0, -0.2, 0) },
	} do
		local list = { { part = solid(view, f.V3, WOOD, Enum.Material.WoodPlanks), offset = CFrame.new() } }
		if f.V3.Y > 1 then -- straps and corner boards on the four sides
			local wide = f.V3.X > 1
			for _, y in { -1.5, 1.5 } do
				table.insert(list, { part = solid(view, if wide then Vector3.new(4.1, 0.5, 0.4) else Vector3.new(0.4, 0.5, 3.5), STRAP, Enum.Material.Wood), offset = CFrame.new(0, y, 0) })
			end
		end
		table.insert(box, { parts = list, at = f.at, out = f.out })
	end
	local glow = solid(view, Vector3.new(3.2, 3.2, 3.2), tier.color, Enum.Material.Neon, true)
	-- the parachute
	local chute = {}
	for i = 0, 7 do
		local a = math.rad(i * 45)
		table.insert(chute, { part = solid(view, Vector3.new(3.4, 2.4, 3), if i % 2 == 0 then rgb(244, 232, 201) else Ui.STAMP, Enum.Material.Fabric, true), offset = CFrame.Angles(0, a, 0) * CFrame.new(1.9, 9.3, 0) * CFrame.Angles(0, 0, math.rad(-26)) })
		if i % 2 == 0 then
			local from, to = Vector3.new(math.cos(a) * 1.6, 4.1, math.sin(a) * 1.6), Vector3.new(math.cos(a) * 3, 8.7, math.sin(a) * 3)
			table.insert(chute, { part = solid(view, Vector3.new(0.07, 0.07, (to - from).Magnitude), rgb(230, 222, 200), Enum.Material.Fabric), offset = CFrame.lookAt((from + to) / 2, to) })
		end
	end
	local weapon = WeaponModels.model(info.weapon, info.tier)
	local wcf, wsize = weapon:GetBoundingBox()
	local fit = 5.6 / math.max(wsize.X, wsize.Y, wsize.Z)
	weapon:ScaleTo(fit)
	wcf = CFrame.new(wcf.Position * fit)

	local skip = false
	local tap = stage.MouseButton1Click:Connect(function()
		skip = true
	end)
	local function put(base: CFrame, burst: number)
		for i, side in box do
			local spin = CFrame.Angles(burst * 1.7 * (i % 2 * 2 - 1), burst * 1.1, burst * 0.9)
			local cf = base * (CFrame.new(side.out * burst * 2.4 + Vector3.new(0, -burst * burst * 4.5, 0)) * side.at * (if burst > 0 then spin else CFrame.new()))
			for _, p in side.parts do
				p.part.CFrame = cf * p.offset
				p.part.Transparency = math.clamp((burst - 0.55) * 2.4, 0, 1)
			end
		end
	end
	local function phase(seconds: number, step: (number, number) -> ())
		local t0 = os.clock()
		while not skip do
			local t = os.clock() - t0
			step(math.min(1, t / seconds), t)
			if t >= seconds then
				break
			end
			RunService.RenderStepped:Wait()
		end
	end

	-- 1. down it comes, swinging
	phase(1.05, function(k, t)
		local y = 11 * (1 - k) ^ 1.5
		frame(math.max(0, k * 2 - 1) * 0.35)
		local base = CFrame.new(0, y, 0) * CFrame.Angles(0, 0.5 + k * 0.4, math.sin(t * 5) * 0.12 * (1 - k))
		put(base, 0)
		glow.CFrame = base * CFrame.new(0, 2, 0)
		for _, c in chute do
			c.part.CFrame = base * c.offset
		end
	end)
	-- 2. the canopy drifts off; light in the weapon's colour leaks out, stronger with every jolt
	local rest = CFrame.Angles(0, 0.9, 0)
	phase(0.95, function(k, t)
		frame(0.35 + 0.65 * math.min(1, k * 1.6))
		local jolt = math.max(0, math.sin(t * 20)) * k
		local base = CFrame.new(0, jolt * 0.35, 0) * rest * CFrame.Angles(0, 0, math.sin(t * 34) * 0.07 * k)
		put(base, 0.045 * k)
		glow.Size = Vector3.one * (3.2 + k * 1.3)
		glow.CFrame = base * CFrame.new(0, 2, 0)
		for _, c in chute do
			c.part.CFrame = CFrame.new(k * k * 9, k * 2.5, -k * 3) * CFrame.Angles(0, 0, -k * 0.7) * rest * c.offset
			c.part.Transparency = k
		end
	end)
	for _, c in chute do
		c.part:Destroy()
	end
	-- 3. it bursts and the weapon rises
	frame(1)
	weapon.Parent = view
	rays.Visible = true
	stage.BackgroundColor3 = tier.color:Lerp(rgb(20, 26, 22), 0.72)
	local flash = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = tier.color:Lerp(Color3.new(1, 1, 1), 0.6), BackgroundTransparency = if skip then 1 else 0.15, BorderSizePixel = 0, ZIndex = 36 }, stage)
	tween(flash, 0.5, { BackgroundTransparency = 1 })
	skip = false
	local began = os.clock()
	local spin = RunService.RenderStepped:Connect(function()
		local t = os.clock() - began
		local k = math.min(1, t / 0.8)
		put(rest, 0.05 + k * 0.95)
		glow.Size = Vector3.one * math.max(0.05, 4.5 * (1 - k))
		local rise = 1 - (1 - math.min(1, t / 0.6)) ^ 3
		weapon:PivotTo(CFrame.new(0, 1 + rise * 2.4 + math.sin(t * 1.8) * 0.12, 1.5) * CFrame.Angles(0, t * 1.5 + 1.2, 0) * CFrame.Angles(0, 0, math.rad(18)) * CFrame.new(-wcf.Position))
		rays.Rotation = t * 16
	end)

	-- the card
	local card = paper({ Size = UDim2.fromOffset(560, 186), Position = UDim2.new(0.5, 0, 1, -26), AnchorPoint = Vector2.new(0.5, 1), ZIndex = 34 }, stage)
	local grow = make("UIScale", { Scale = 0.7 }, card)
	tween(grow, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	local name = GameData.WEAPONS[info.weapon][info.tier].name
	label({ Size = UDim2.new(1, 0, 0, 38), Position = UDim2.fromOffset(0, 10), Font = Ui.TITLE_FONT, TextSize = 34, TextColor3 = onPaper(tier.color), Text = name, TextXAlignment = CENTRE, ZIndex = 35 }, card)
	label({ Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 50), TextSize = 16, Text = tier.name .. "  " .. percent(info.odds) .. " in " .. GameData.withArticle(crate.name), TextColor3 = Ui.INK_SOFT, TextXAlignment = CENTRE, ZIndex = 35 }, card)
	local result
	if info.result == "new" then
		result = if info.better then "New. From <b>" .. info.before .. "</b> to <b>" .. info.after .. "</b>." else "New for your rack. The one in your hands is stronger."
	elseif info.result == "sharper" then
		result = "You own it already, so it is sharpened: <b>" .. info.level .. " of " .. GameData.SHARPEN_MAX .. "</b>, +" .. math.round(info.level * GameData.sharpenStep(info.weapon) * 100) .. "% " .. (if info.weapon == "rod" then "bite chance." else "damage.")
	else
		result = "It cannot get any sharper. You get <b>" .. commas(info.refund) .. "</b> coins back."
	end
	label({ Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 74), TextSize = 17, Text = result, TextXAlignment = CENTRE, ZIndex = 35 }, card)
	local again = chunky(card, UDim2.fromOffset(256, 58), UDim2.fromOffset(18, 112), Ui.LEAF, Ui.LEAF_LIP)
	coin(again.button, 20, UDim2.new(0, 18, 0.5, 0), Vector2.new(0, 0.5))
	label({ Size = UDim2.new(1, -46, 1, 0), Position = UDim2.fromOffset(46, 0), Font = Ui.TITLE_FONT, TextSize = 20, TextColor3 = Color3.new(1, 1, 1), Text = "Another  " .. commas(crate.price) }, again.button)
	local done = chunky(card, UDim2.fromOffset(256, 58), UDim2.fromOffset(286, 112), Ui.LEATHER, Ui.LEATHER_DARK)
	label({ Size = UDim2.fromScale(1, 1), Font = Ui.TITLE_FONT, TextSize = 20, TextColor3 = Ui.PAPER, Text = "Done", TextXAlignment = CENTRE }, done.button)
	for _, d in card:GetDescendants() do
		if d:IsA("GuiObject") and d.ZIndex < 35 then
			d.ZIndex = 35
		end
	end
	local canPay = state ~= nil and state.coins >= crate.price
	again.button.BackgroundColor3 = if canPay then Ui.LEAF else Ui.IDLE
	again.holder.BackgroundColor3 = if canPay then Ui.LEAF_LIP else Ui.IDLE_LIP

	local choice = nil
	again.button.MouseButton1Click:Connect(function()
		if state and state.coins >= crate.price then
			choice = "again"
		end
	end)
	done.button.MouseButton1Click:Connect(function()
		choice = "done"
	end)
	while not choice do
		task.wait()
	end
	spin:Disconnect()
	tap:Disconnect()
	stage:ClearAllChildren()
	stage.BackgroundColor3 = rgb(20, 26, 22)
	stage.BackgroundTransparency = 1
	stage.Visible = false
	return choice
end

NotifyRemote.OnClientEvent:Connect(function(info)
	if info.kind ~= "crate" or showing then
		return
	end
	showing = true
	local ok, choice = pcall(playDrop, info)
	if not ok then
		warn("crate drop failed: " .. tostring(choice))
		stage:ClearAllChildren()
		stage.Visible = false
	end
	showing = false
	panel.Visible = shade.Visible -- back to the shop, unless it was closed meanwhile
	refresh()
	if ok and choice == "again" then
		waitingSince = 0
		order(info.crate)
	end
end)

StateRemote.OnClientEvent:Connect(function(s)
	state = s
	if panel.Visible and not showing then
		refresh()
	end
end)
