local settings = require("config.settings")

local apple = sbar.add("item", "apple", {
	icon = {
		string = settings.icons.text.apple,
		color = settings.colors.with_alpha(settings.colors.tan, 0.6),
		y_offset = 2,
	},
	label = { drawing = false },
	background = {
		color = settings.colors.with_alpha(settings.colors.other_purple, 0.0),
		corner_radius = 1,
		padding_left = 1,
		padding_right = 0,
	},
	click_script = "$CONFIG_DIR/items/menus/bin/menus -s 0",
})

sbar.add("item", "applespacer", {
	scroll_texts = true,
	position = "left",
	y_offset = 70,
	padding_left = 10,
	padding_right = 10,
	icon = {},
	label = {
		y_offset = 1,
		padding_left = -22,
		padding_right = 0,
		string = "───────",
		width = "dynamic",
		color = settings.colors.with_alpha(settings.colors.magenta, 0.4),
		max_chars = 10,
		scroll_duration = 90,
		font = settings.fonts["spacer"],
	},
	-- icon = {
	-- 	string = icon,
	-- 	padding_left = 15,
	-- 	font = settings.fonts.icons(),
	-- 	width = 0,
	-- },
	-- background = {
	-- 	color = settings.colors.with_alpha(settings.colors.black, 0.9),
	-- 	drawing = true,
	-- 	height = 0,
	-- 	-- border_color = settings.colors.with_alpha(settings.colors.dark_blue, 0.6),
	-- 	border_width = 0,
	-- 	corner_radius = 36,
	-- },
	-- click_script = "aerospace focus --window-id " .. windowId,
})
