local constants = require("constants")
local settings = require("config.settings")

local frontApps = {}

-- local frontBracket = sbar.add("bracket", frontApps, {
-- 	background = {
-- 		drawing = true,
-- 		color = settings.colors.bg1,
-- 	},
-- })
-- sbar.add(
-- 	"bracket",
-- 	constants.items.FRONT_APPS,
-- 	{},
-- 	{ position = "center", background = { color = settings.colors.bg1 } }
-- )

local frontAppWatcher = sbar.add("item", {
	drawing = false,
	updates = true,
})

local function selectFocusedWindow(frontAppName)
	for appName, app in pairs(frontApps) do
		local isSelected = appName == frontAppName
		local color = isSelected and settings.colors.with_alpha(settings.colors.tan, 0.7)
			or settings.colors.with_alpha(settings.colors.orange, 0.6)
		local background_border = isSelected and settings.colors.with_alpha(settings.colors.dark_blue, 0.7)
			or settings.colors.with_alpha(settings.colors.transparent, 0.5)
		sbar.animate("linear", 75, function()
			app:set({
				label = { color = color },
				icon = { color = color },
				background = {
					border_color = background_border,
				},
			})
		end)
	end
end

local function updateWindows(windows)
	sbar.remove("/" .. constants.items.FRONT_APPS .. "\\.*/")

	sbar.add("item", constants.items.FRONT_APPS .. "." .. math.random(1, 1000), {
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

	frontApps = {}
	local foundWindows = string.gmatch(windows, "[^\n]+")
	for window in foundWindows do
		local parsedWindow = {}
		for key, value in string.gmatch(window, "(%w+)=([%w%s]+)") do
			parsedWindow[key] = value
		end

		local windowId = parsedWindow["id"]
		local windowName = parsedWindow["name"]
		local icon = settings.icons.apps[windowName] or settings.icons.apps["default"]

		frontApps[windowName] = sbar.add("item", constants.items.FRONT_APPS .. "." .. "active", {
			scroll_texts = true,
			position = "left",
			y_offset = 70,
			padding_left = 10,
			icon = {},
			label = {
				y_offset = 1,
				padding_left = -20,
				padding_right = 0,
				string = "Space #" .. windowId,
				width = "dynamic",
				max_chars = 10,
				scroll_duration = 90,
				font = {
					size = 10.0,
				},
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

		sbar.add("item", constants.items.FRONT_APPS .. "." .. windowId .. math.random(1, 1000), {
			position = "left",
			-- y_offset = 70,
			-- padding_left = 40,
			label = {
				y_offset = 1,
				padding_left = 15,
				padding_right = 15,
				string = "",
			},
			icon = {
				string = icon,
				padding_left = 7,
				padding_right = -7,
				font = settings.fonts.icons(),
				color = settings.colors.with_alpha(settings.colors.orange, 0.8),
				align = "left",
				width = 0,
			},
			background = {
				color = settings.colors.with_alpha(settings.colors.black, 0.9),
				drawing = true,
				height = 35,
				width = 20,
				padding_left = 15,
				padding_right = 15,
				border_color = settings.colors.with_alpha(settings.colors.dark_blue, 0.0),
				border_width = 0,
				corner_radius = 36,
			},
			click_script = "aerospace focus --window-id " .. windowId,
		})

		sbar.set(constants.items.FRONT_APPS .. "." .. windowName, {
			y_offset = 0,
			scroll_texts = true,
			label = {
				string = windowName,
				width = "dynamic",
				max_chars = 10,
			},
			-- icon = {
			-- 	string = icon,
			-- 	width = 30,
			-- },
		})
		frontApps[windowName]:subscribe(constants.events.FRONT_APP_SWITCHED, function(env)
			selectFocusedWindow(env.INFO)
		end)
	end

	sbar.add("item", constants.items.FRONT_APPS .. "." .. math.random(1, 1000), {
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
			max_chars = 10,
			color = settings.colors.with_alpha(settings.colors.magenta, 0.4),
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

	sbar.exec(constants.aerospace.GET_CURRENT_WINDOW, function(frontAppName)
		selectFocusedWindow(frontAppName:gsub("[\n\r]", ""))
	end)
end

local function getWindows()
	sbar.exec(constants.aerospace.LIST_WINDOWS, updateWindows)
end

frontAppWatcher:subscribe(constants.events.UPDATE_WINDOWS, function()
	getWindows()
end)

getWindows()
