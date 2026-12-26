-- Run in a playtest, in the Server context, with one player in the game. Plays through everything that moves coins or items and
-- checks the sums. Uses the Studio-only Debug hook, so it can never run on a live server.
local Players = game:GetService("Players")
local player = Players:GetPlayers()[1]
local GameData = require(game:GetService("ReplicatedStorage").Shared.GameData)
local debug = game:GetService("ServerScriptService").Server.GameServer.Debug
local lines, fails = {}, 0
local function check(name: string, ok: boolean, detail: any?)
	if not ok then
		fails += 1
	end
	table.insert(lines, (if ok then "ok   " else "FAIL ") .. name .. (if detail ~= nil then "  [" .. tostring(detail) .. "]" else ""))
end
local function peek(field: string)
	return debug:Invoke(player, { peek = field })
end
local function act(...)
	debug:Invoke(player, { act = { ... } })
end
local function set(fields)
	debug:Invoke(player, { set = fields })
end
local function home()
	for _, plot in workspace.World.Plots:GetChildren() do
		if plot:GetAttribute("OwnerId") == player.UserId then
			player.Character:PivotTo(plot:FindFirstChild("Spawn", true).CFrame + Vector3.new(0, 4, 0))
			return plot
		end
	end
	return nil
end
local function near(a: number, b: number, slack: number)
	return math.abs(a - b) <= slack
end
local none = { passes = {}, rushLeft = 0, rebirth = 0, luck = 0, speed = 0, bag = {}, beds = {}, bedCount = 8, pen = {}, found = {}, gathers = 30, guide = 99, dropped = false, coins = 0, codes = {}, giftDay = 0, giftTaken = 0, giftSeconds = 0, dailyDay = 0, dailyLast = 0, rushes = 0, visited = { meadow = true }, receipts = {}, penBought = 0, bestOneIn = 0, bestFind = false }
debug:Invoke(player, { event = "off", seconds = 600 }) -- a real Golden Hour would double the income below
set(none)
home()
task.wait(1)

-- planting and selling
local six = {}
for i = 3, 8 do
	six[tostring(i)] = { p = "sacred_lotus" }
end
debug:Invoke(player, { bag = { { p = "coconut" }, { p = "durian", v = "gilded" }, { p = "cacao" }, { p = "coconut" } }, set = { beds = six } })
act("PlantBest")
local beds = peek("beds")
check("Plant best fills the two free beds with the two best", GameData.countOf(beds) == 8 and (beds["1"].p == "durian" or beds["2"].p == "durian") and (beds["1"].p == "cacao" or beds["2"].p == "cacao") and #peek("bag") == 2)
local before = peek("coins")
act("SellRest")
check("Sell pays 36 ticks of each plant", near(peek("coins") - before, 2 * 4 * GameData.SELL_TICKS, 200) and #peek("bag") == 0, peek("coins") - before)
debug:Invoke(player, { bag = { { p = "lions_mane" } } })
before = peek("coins")
act("SellRest")
check("something better than a planted one is never sold", #peek("bag") == 1 and peek("coins") - before < 400)
act("PlantBest")
beds = peek("beds")
local bag = peek("bag")
check("the weaker plant comes back to the bag", #bag == 1 and bag[1].p == "cacao")

-- away from camp the camp buttons do nothing
player.Character:PivotTo(CFrame.new(407, 12, 941))
task.wait(0.5)
act("SellRest")
check("no selling from the middle of the meadow", #peek("bag") == 1)

-- upgrades
set({ coins = 1000, speed = 0, luck = 0 })
act("BuySpeed")
check("Speed costs 300 and takes the run to 22.5", peek("speed") == 1 and near(peek("coins"), 700, 200) and player:GetAttribute("RunSpeed") == 22.5, player:GetAttribute("RunSpeed"))
act("BuyLuck")
check("Luck costs 400", peek("luck") == 1 and near(peek("coins"), 300, 200))
act("BuyLuck")
check("no Luck on credit", peek("luck") == 1)

-- gifts
set({ giftDay = math.floor(os.time() / 86400), giftSeconds = 100, giftTaken = 0, coins = 0, rushes = 0, bag = {} })
act("TakeGift")
check("the first gift waits for its two minutes", peek("giftTaken") == 0)
set({ giftSeconds = 46 * 60 })
for _ = 1, 8 do
	act("TakeGift")
end
check("six gifts and no more", peek("giftTaken") == 6 and peek("rushes") == 3 and #peek("bag") == 1, "rushes " .. peek("rushes") .. ", plants " .. #peek("bag"))
bag = peek("bag")
check("the 30 minute gift is a Gilded Epic plant, and no record", GameData.plantById[bag[1].p].tier == 3 and bag[1].v == GameData.variantIndex.gilded and peek("bestOneIn") == 0, peek("bestOneIn"))

-- codes
set({ rushes = 0, codes = {} })
act("Code", " jungle ")
task.wait(1.1)
act("Code", "JUNGLE")
task.wait(1.1)
act("Code", "nonsense")
task.wait(1.1)
act("Code", { "table" })
check("a code works once, in any spelling", peek("rushes") == 1, peek("rushes"))

-- daily
set({ dailyDay = 0, dailyLast = 0, coins = 0 })
act("ClaimDaily")
act("ClaimDaily")
check("one daily reward a day", peek("dailyDay") == 1 and peek("coins") > 0)

-- Rebirth
set({ coins = 40000, luck = 9, speed = 5, rebirth = 0 })
local bedsBefore = GameData.countOf(peek("beds"))
act("Rebirth")
check("Rebirth takes coins and Luck, leaves the camp and Speed", peek("rebirth") == 1 and peek("luck") == 0 and peek("speed") == 5 and GameData.countOf(peek("beds")) == bedsBefore and peek("coins") < 1500, peek("coins"))

-- the bag that stays behind
player.Character:PivotTo(CFrame.new(110, 18, 809))
task.wait(1.5) -- long enough for the server to see them in the Jungle, on safe ground
set({ bag = { { p = "durian" }, { p = "cacao" } }, gathers = 30 })
player.Character.Humanoid.Health = 0
task.wait(1)
local dropped = peek("dropped")
check("knocked out in the wild: the bag stays there", #peek("bag") == 0 and type(dropped) == "table" and #dropped.items == 2 and #workspace.Dropped:GetChildren() == 1)
task.wait(5)
check("back at camp within five seconds", player.Character ~= nil and player.Character:FindFirstChild("Humanoid") ~= nil and player.Character.Humanoid.Health > 0)
if type(dropped) == "table" then
	player.Character:PivotTo(CFrame.new(dropped.x, dropped.y + 4, dropped.z))
	task.wait(1)
	check("the bag can still be fetched", workspace.Dropped:FindFirstChild("Bag") ~= nil)
end
set({ bag = {}, dropped = false })
home()
task.wait(0.5)
player.Character:PivotTo(CFrame.new(407, 12, 941))
task.wait(1)
set({ bag = { { p = "durian" } } })
player.Character.Humanoid.Health = 0
task.wait(1)
check("knocked out on the meadow: nothing is lost", #peek("bag") == 1 and peek("dropped") == false)
task.wait(5)

-- the Store
set({ rushes = 0, penBought = 0, receipts = {}, passes = {}, rushLeft = 0 })
for _ = 1, 2 do
	debug:Invoke(player, { receipt = { key = "rush", purchase = "test-1" } })
end
check("one receipt pays once: 3 Coin Rushes", peek("rushes") == 3, peek("rushes"))
debug:Invoke(player, { receipt = { key = "pen", purchase = "test-2" } })
check("a pen slot", peek("penBought") == 1)
debug:Invoke(player, { receipt = { key = "party", purchase = "test-3" } })
local ends = game:GetService("ReplicatedStorage"):GetAttribute("PartyEnds") or 0
check("a Party Rush runs 15 minutes", near(ends - os.time(), 900, 3), ends - os.time())
act("UseRush")
check("a Coin Rush starts", peek("rushes") == 2 and peek("rushLeft") > 880)
local all = 1
do
	local sum = 0
	for _, item in peek("beds") do
		sum += GameData.itemValue(item)
	end
	all = sum * GameData.incomeMult(peek("rebirth"), peek("found"))
end
check("income: Rebirth x Party Rush x Coin Rush", near(player:GetAttribute("Income"), all * 4, 1), player:GetAttribute("Income") .. " = " .. all .. " x4")
set({ passes = { double = true, vip = true } })
task.wait(5.2)
check("and x2.4 with Double Income and VIP", near(player:GetAttribute("Income"), all * 4 * 2.4, 2), player:GetAttribute("Income"))
set({ passes = {}, rushLeft = 0 })
local bundle = 0
for _, key in GameData.storeByKey.all.includes do
	bundle += GameData.storeByKey[key].plan
end
check("the All-Access Pass costs about half of its passes", GameData.storeByKey.all.plan < bundle * 0.55, GameData.storeByKey.all.plan .. " of " .. bundle)
act("Buy", "all") -- in Studio nothing is charged
local has = 0
for _, key in GameData.storeByKey.all.includes do
	has += if peek("passes")[key] then 1 else 0
end
check("and it gives every one of them", has == #GameData.storeByKey.all.includes, has)
check("but not the Lucky Charm", peek("passes").lucky == nil)
set({ passes = {}, rushLeft = 0, speed = 4 })
task.wait(1.2)
local ran = player:GetAttribute("RunSpeed")
set({ passes = { swift = true } })
task.wait(1.2)
check("Swift Boots: x1.5", near(player:GetAttribute("RunSpeed"), ran * 1.5, 0.01), ran .. " to " .. player:GetAttribute("RunSpeed"))
set({ passes = {}, rushLeft = 0, speed = 0 })

-- the switches
set({ musicOff = false, sfxOff = false, lowGfx = false })
for _, field in { "musicOff", "sfxOff", "lowGfx" } do
	act("Toggle", field)
end
check("Settings are kept", peek("musicOff") and peek("sfxOff") and peek("lowGfx"))
local rebirths = peek("rebirth")
act("Toggle", "rebirth")
act("Toggle", 5)
check("Settings change nothing else", peek("rebirth") == rebirths)
set({ musicOff = false, sfxOff = false, lowGfx = false })

-- badges, and pay for helping
local function earned(fields)
	set(fields)
	local n = 0
	local got = debug:Invoke(player, { badges = true })
	for _ in got do
		n += 1
	end
	return got, n
end
local keepFound, keepVisited = peek("found"), peek("visited")
local _, none0 = earned({ found = { coconut = true }, visited = { meadow = true }, rebirth = 0, foundAnimals = {}, foundFish = {} })
check("a new save has earned no badge", none0 == 0, none0)
local every, animals, fish = {}, {}, {}
for _, p in GameData.PLANTS do every[p.id] = true end
for _, a in GameData.ANIMALS do animals[a.id] = true end
for _, f in GameData.FISH do fish[f.id] = true end
local got, n = earned({ found = every, foundAnimals = animals })
check("a full Index without the fish is not full", not got.index and got.legendary and got.trex, n)
_, n = earned({ foundFish = fish, visited = { meadow = true, lost = true }, rebirth = 1 })
check("all five badges", n == 5, n)
set({ found = keepFound, visited = keepVisited, rebirth = rebirths, foundAnimals = {}, foundFish = {} })
check("pay for helping: full from a tenth, never under a tenth", GameData.killShare(1600, 16000) == 1 and GameData.killShare(800, 16000) == 0.5 and GameData.killShare(1, 16000) == 0.1)

-- away
set({ coins = 0 })
debug:Invoke(player, { seen = os.time() - 30 * 3600 })
local ordinary = all / GameData.TICK_SECONDS * 3600 * 12 / 3
check("30 hours away: 12 hours at a third", near(peek("coins"), ordinary, ordinary * 0.02 + 400), peek("coins") .. " of " .. math.floor(ordinary))
set({ coins = 0, passes = { offline = true } })
debug:Invoke(player, { seen = os.time() - 30 * 3600 })
check("with Night Shift: 24 hours at a half", near(peek("coins"), ordinary * 3, ordinary * 0.06 + 400), peek("coins") .. " of " .. math.floor(ordinary * 3))
set({ passes = {} })
set(none)
home()
return (if fails == 0 then "ALL PASSED" else fails .. " FAILED") .. "\n" .. table.concat(lines, "\n")
