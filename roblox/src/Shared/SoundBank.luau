-- Every sound in the game. Effects and loops: Pro Sound Effects library; music: APM library. Both are on the Roblox Creator Store,
-- free to use in any experience. `id` can be a list: one of them is picked at random each time, so repeats do not grate.
return {
	-- buttons and panels
	click = { id = 9119717523, volume = 0.35 },
	page = { id = { 9118835414, 9118835420 }, volume = 0.35 },
	pop = { id = 9120442210, volume = 0.3 },
	-- the camp
	pick = { id = { 9114518386, 9114518233, 9114517229 }, volume = 0.6 },
	plant = { id = { 9114083746, 9114083260 }, volume = 0.5 },
	coins = { id = { 9113849445, 9113849492 }, volume = 0.55 },
	gate = { id = 9113265573, volume = 0.5 },
	-- good news, from small to huge
	step = { id = 9126073001, volume = 0.35 },
	find = { id = 9126073318, volume = 0.35 },
	rare = { id = 9116394876, volume = 0.6 },
	epic = { id = 9116394756, volume = 0.75 },
	huge = { id = 9119447936, volume = 0.8 },
	rebirth = { id = 9125635426, volume = 0.7 },
	-- tools
	swing = { id = { 9120972321, 9120972444 }, volume = 0.35 },
	hit = { id = { 9113502506, 9113518407 }, volume = 0.6, far = 90 },
	chop = { id = { 9120808574, 9120811299, 9120809592 }, volume = 0.6, far = 110 },
	fall = { id = 9113582462, volume = 0.9, far = 220 },
	crash = { id = 9120961746, volume = 0.6, far = 240 },
	reel = { id = 9114452629, volume = 0.4 },
	splash = { id = 9119293555, volume = 0.4, far = 90 },
	bite = { id = { 9117947974, 9117946641 }, volume = 0.7 },
	flap = { id = { 9113819190, 9113820124 }, volume = 0.45 },
	crate = { id = { 9126242455, 9126242263 }, volume = 0.6 },
	-- trouble
	hurt = { id = 9113534108, volume = 0.7 },
	died = { id = 9116418035, volume = 0.5 },
	growl = { id = { 9120788137, 9116303194 }, volume = 0.7, far = 140 },
	roar = { id = { 9113980319, 9113985604 }, volume = 0.9, far = 260 },
	thunder = { id = { 9120018172, 9120018216 }, volume = 0.45 },
	-- the island's own voice: loops that fade into each other
	loops = {
		birds = { id = 9112804953, volume = 0.22 },
		deep = { id = 9112831058, volume = 0.26 },
		rumble = { id = 9112775901, volume = 0.3 },
		frogs = { id = 9112808138, volume = 0.24 },
		rain = { id = 9112856553, volume = 0.3 },
	},
	waterfall = { id = 9116496316, volume = 0.9, far = 330 },
	-- two quiet tunes with a long pause between them
	music = {
		{ id = 1837465295, volume = 0.16 }, -- Marimba Paradise, The Box
		{ id = 9047880522, volume = 0.18 }, -- Morning Spirit (Marimba Only), Victor Galey
	},
	musicPause = 50, -- seconds
}
