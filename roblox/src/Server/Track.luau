-- What happened, for the Creator Dashboard: where new players stop, where coins come from and go, what is bought and when.
-- Nothing in the game depends on it, so a failure here is silent.
local AnalyticsService = game:GetService("AnalyticsService")
local RunService = game:GetService("RunService")

local Track = {}
local pending = {} -- [Player] = { [flow .. source] = amount }: small sums are added up and sent once a minute

local function try(fn)
	if RunService:IsStudio() then
		return
	end
	task.spawn(function()
		pcall(fn)
	end)
end

function Track.step(player: Player, number: number, name: string)
	try(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, number, name)
	end)
end

-- coins in or out. `why`: gather, sell, camp, animal, crate, luck ...
function Track.coins(player: Player, amount: number, why: string)
	local mine = pending[player]
	if not mine then
		mine = {}
		pending[player] = mine
	end
	mine[why] = (mine[why] or 0) + amount
end

function Track.flush(player: Player, balance: number)
	local mine = pending[player]
	pending[player] = nil
	for why, amount in mine or {} do
		if math.abs(amount) >= 1 then
			try(function()
				AnalyticsService:LogEconomyEvent(player, if amount > 0 then Enum.AnalyticsEconomyFlowType.Source else Enum.AnalyticsEconomyFlowType.Sink,
					"Coins", math.abs(math.round(amount)), math.max(0, math.round(balance)), "Gameplay", why)
			end)
		end
	end
end

function Track.event(player: Player, name: string, value: number?)
	try(function()
		AnalyticsService:LogCustomEvent(player, name, value or 1)
	end)
end

function Track.forget(player: Player)
	pending[player] = nil
end

return Track
