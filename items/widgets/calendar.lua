local constants = require("constants")
local settings = require("config.settings")

local calendarMonth = sbar.add("item", constants.items.CALENDAR .. "month", {
	position = "left",
	update_freq = 1,
	color = settings.colors.blue,
	padding_right = 10,
	icon = {
		padding_left = 0,
		padding_right = 0,
	},
	font = {
		size = 10.0,
	},
	background = {
		-- color = settings.colors.with_alpha(settings.colors.purple, 0.5),
		corner_radius = 1,
		padding_right = 5,
	},
})

local calendarDay = sbar.add("item", constants.items.CALENDAR .. "day", {
	position = "left",
	update_freq = 1,
	color = settings.colors.blue,
	padding_right = 10,
	icon = {
		padding_left = 0,
		padding_right = 0,
	},
	font = {
		size = 10.0,
	},
	background = {
		-- color = settings.colors.with_alpha(settings.colors.purple, 0.5),
		corner_radius = 1,
		padding_right = 5,
	},
})

local calendarTime = sbar.add("item", constants.items.CALENDAR .. "time", {
	position = "left",
	update_freq = 1,
	color = settings.colors.blue,
	padding_right = 10,
	icon = {
		padding_left = 0,
		padding_right = 0,
	},
	font = {
		size = 10.0,
	},
	background = {
		-- color = settings.colors.with_alpha(settings.colors.purple, 0.5),
		corner_radius = 1,
		padding_right = 5,
	},
})

calendarMonth:subscribe({ "forced", "routine", "system_woke" }, function(env)
	calendarMonth:set({
		label = {
			string = os.date("%a"),
			color = settings.colors.with_alpha(settings.colors.tan, 0.7),
			padding_right = 5,
			font = {
				size = 12.0,
			},
		},
		-- background = {
		-- 	color = settings.colors.with_alpha(settings.colors.other_purple, 0.8),
		-- 	corner_radius = 1,
		-- },
	})
end)

calendarDay:subscribe({ "forced", "routine", "system_woke" }, function(env)
	calendarDay:set({
		label = {
			string = os.date("%d %b"),
			color = settings.colors.with_alpha(settings.colors.tan, 0.7),
			padding_right = 5,
			font = {
				size = 12.0,
			},
		},
		-- background = {
		-- 	color = settings.colors.with_alpha(settings.colors.other_purple, 0.8),
		-- 	corner_radius = 1,
		-- },
	})
end)

calendarTime:subscribe({ "forced", "routine", "system_woke" }, function(env)
	calendarTime:set({
		label = {
			string = os.date("%H:%M"),
			color = settings.colors.with_alpha(settings.colors.orange, 0.9),
			padding_right = 5,
			font = {
				size = 14.0,
				style = "bold",
			},
		},
		-- background = {
		-- 	color = settings.colors.with_alpha(settings.colors.other_purple, 0.8),
		-- 	corner_radius = 1,
		-- },
	})
end)

calendarMonth:subscribe("mouse.clicked", function(env)
	sbar.exec("open -a 'Calendar'")
end)
