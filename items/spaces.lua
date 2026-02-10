local constants = require("constants")
local settings = require("config.settings")

local spaces = {}

local swapWatcher = sbar.add("item", {
	drawing = false,
	updates = true,
})

local currentWorkspaceWatcher = sbar.add("item", {
	drawing = false,
	updates = true,
})

local windowWatcher = sbar.add("item", {
	drawing = false,
	updates = true,
})

local cmd = [[
(aerospace list-workspaces --all --format '%{workspace}' && \
 aerospace list-windows --all --format '%{workspace}%{app-name}') |
  sort -k1,1n |
  awk '
    /^[0-9]+$/ {
        if (!seen[$0]++) print   # keep the first pure number only
        next
    }
    {
        if (match($0, /^([0-9]+)/)) {
            num  = substr($0, RSTART, RLENGTH)
            name = substr($0, RLENGTH+1)
        } else {
            num  = ""
            name = $0
        }

        cnt[name]++
        print $0 cnt[name]
    }
  '
]]

-- https://www.nerdfonts.com/cheat-sheet
local spaceConfigs = {
	["1"] = { icon = "", name = "" },
	["2"] = { icon = "", name = "" },
	["3"] = { icon = "", name = "" },
	["4"] = { icon = "", name = "" },
	["5"] = { icon = "", name = "" },
	["6"] = { icon = "", name = "" },
	["7"] = { icon = "", name = "" },
	["8"] = { icon = "", name = "" },
	["9"] = { icon = "", name = "" },
	["10"] = { icon = "", name = "" },
}

local tempSpaces = {
	["1"] = { icon = "", name = "" },
	["2"] = { icon = "", name = "" },
	["3"] = { icon = "", name = "" },
	["4"] = { icon = "", name = "" },
	["5"] = { icon = "", name = "" },
	["6"] = { icon = "", name = "" },
	["7"] = { icon = "", name = "" },
	["8"] = { icon = "", name = "" },
	["9"] = { icon = "", name = "" },
	["10"] = { icon = "", name = "" },
}

local function splitLeadingNumber(s)
	local numStr, rest = s:match("^(%d+)(.*)$")
	-- In our use‑case every entry starts with a digit, but we guard anyway.
	if not numStr then
		error("String does not start with a number: " .. tostring(s))
	end
	return tonumber(numStr), rest
end

local function numericPrefixComparator(a, b)
	local aNum, aRest = splitLeadingNumber(a)
	local bNum, bRest = splitLeadingNumber(b)

	if aNum ~= bNum then
		-- Different numeric prefixes → sort by numeric value
		return aNum < bNum
	else
		-- Same numeric prefix:
		--   * If one of them has no suffix (pure number) it should come first.
		--   * Otherwise fall back to normal lexical order so "1iTerm2" < "1Zebra".
		if aRest == "" and bRest ~= "" then
			return true -- a (pure number) < b (has suffix)
		elseif aRest ~= "" and bRest == "" then
			return false -- a (has suffix) > b (pure number)
		else
			-- Both have suffixes (or both are pure numbers).  Lexicographic tie‑breaker.
			return a < b
		end
	end
end

local function selectCurrentWorkspace(focusedWorkspaceName)
	for sid, item in pairs(spaces) do
		if item ~= nil then
			if #string.sub(sid, 12, -1) == 1 then
				local isSelected = sid == constants.items.SPACES .. "." .. focusedWorkspaceName

				sbar.animate("linear", 50, function()
					item:set({
						icon = {
							-- string = isSelected and focusedWorkspaceName,
							color = isSelected and settings.colors.with_alpha(settings.colors.green, 0.5)
								or settings.colors.with_alpha(settings.colors.magenta, 0.4),
						},
						label = {

							color = isSelected and settings.colors.with_alpha(settings.colors.orange, 0.6)
								or settings.colors.with_alpha(settings.colors.dark_blue, 0.7),
						},
						background = {
							padding_left = 5,
							color = isSelected and settings.colors.with_alpha(settings.colors.tan, 0.3)
								or settings.colors.with_alpha(settings.colors.black, 0.9),
							border_color = isSelected and settings.colors.with_alpha(settings.colors.magenta, 0.0)
								or settings.colors.with_alpha(settings.colors.cyan, 0.9),
							border_width = isSelected and 2 or 0,
						},
					})
				end)
			else
				local isSelected = sid == constants.items.SPACES .. "." .. focusedWorkspaceName
				sbar.animate("linear", 50, function()
					item:set({
						icon = {
							-- string = isSelected and focusedWorkspaceName,
							color = isSelected and settings.colors.with_alpha(settings.colors.cyan, 0.7)
								or settings.colors.with_alpha(settings.colors.tan, 0.6),
						},
						label = {

							color = isSelected and settings.colors.with_alpha(settings.colors.orange, 0.6)
								or settings.colors.with_alpha(settings.colors.dark_blue, 0.7),
						},
						background = {
							color = isSelected and settings.colors.with_alpha(settings.colors.dark_blue, 0.0)
								or settings.colors.with_alpha(settings.colors.other_purple, 0.0),
							border_color = isSelected and settings.colors.with_alpha(settings.colors.magenta, 0.5)
								or settings.colors.with_alpha(settings.colors.cyan, 0.0),
							border_width = isSelected and 2 or 2,
						},
					})
				end)
			end
		end
	end
end

local function findAndSelectCurrentWorkspace()
	sbar.exec(constants.aerospace.GET_CURRENT_WORKSPACE, function(focusedWorkspaceOutput)
		local focusedWorkspaceName = focusedWorkspaceOutput:match("[^\r\n]+")
		selectCurrentWorkspace(focusedWorkspaceName)
	end)
end

local function addWorkspaceItem(workspaceName)
	local spaceName = constants.items.SPACES .. "." .. workspaceName
	local spaceConfig = spaceConfigs[workspaceName]

	if #workspaceName == 1 then
		spaces[spaceName] = sbar.add("item", spaceName, {
			scroll_texts = "on",
			label = {
				width = "dynamic",
				padding_left = 0,
				padding_right = 0,
				string = "",
				-- font = settings.fonts.icons(12.0),
			},
			icon = {
				string = workspaceName,
				y_offset = 2,
				padding_right = 10,
				color = settings.colors.blue,
				font = {
					style = settings.fonts.styles["bold"],
				},
			},
			-- background = {
			-- 	color = settings.colors.transparent,
			-- 	corner_radius = 1,
			-- 	padding_left = 0,
			-- 	padding_right = 0,
			-- },
			click_script = "aerospace workspace " .. workspaceName,
		})
	else
		local substring = string.sub(workspaceName, 2, -2)
		spaces[spaceName] = sbar.add("item", spaceName, {
			scroll_texts = "on",
			label = {
				width = "dynamic",
				padding_left = 0,
				padding_right = 0,
				string = "",
				font = settings.fonts.icons(12.0),
			},
			icon = {
				string = settings.icons.apps[substring] or settings.icons.apps["default"],
				y_offset = 0,
				padding_right = 8,
				color = settings.colors.blue,
				font = settings.fonts.icons(12.0),
			},
			-- background = {
			-- 	color = settings.colors.transparent,
			-- 	corner_radius = 1,
			-- 	padding_left = 0,
			-- 	padding_right = 0,
			-- },
			click_script = "aerospace workspace " .. workspaceName,
		})
	end

	spaces[spaceName]:subscribe("mouse.entered", function(env)
		sbar.animate("tanh", 30, function()
			spaces[spaceName]:set({ label = { width = "dynamic" } })
		end)
	end)

	sbar.add("item", spaceName .. ".padding", {
		width = 0,
	})
end

local function getWorkspaceWindows(workspaceName)
	sbar.exec(
		"aerospace list-windows --workspace "
			.. workspaceName
			.. " | awk -F '|' '{gsub(/^ +| +$/, \"\", $2); print $2}' ",
		function(windows)
			for window in windows:gmatch("[^\r\n]+") do
				spaceConfigs[workspaceName].icon = spaceConfigs[workspaceName].icon
					.. workspaceName
					.. settings.icons.apps[window]
					.. " "
			end
			local keys = {}
			for key in pairs(spaceConfigs) do
				table.insert(keys, key)
				for word in spaceConfigs[workspaceName].icon:gmatch("%S+") do
					-- Call the user‑provided function.  We assume it is already in scope.
					table.insert(keys, word)
				end
			end
			table.sort(
				keys,
				-- function(a, b)
				-- 	return tonumber(a) < tonumber(b)
				-- end
				function(a, b)
					return tonumber(a:match("^.")) < tonumber(b:match("^."))
				end
			)
			addWorkspaceItems(keys)
		end
	)
end

local function updateWorkspaceWindows(workspaceName, focusedWorkspace)
	-- sbar.exec(
	-- 	"aerospace list-windows --workspace "
	-- 		.. workspaceName
	-- 		.. " | awk -F '|' '{gsub(/^ +| +$/, \"\", $2); print $2}' ",
	-- 	function(windows)
	-- 		for window in windows:gmatch("[^\r\n]+") do
	-- 			tempSpaces[workspaceName].icon = tempSpaces[workspaceName].icon
	-- 				.. workspaceName
	-- 				.. settings.icons.apps[window]
	-- 				.. " "
	-- 		end
	-- 		local keys = {}
	-- 		for key in pairs(tempSpaces) do
	-- 			table.insert(keys, key)
	-- 			for word in tempSpaces[key].icon:gmatch("%S+") do
	-- 				-- Call the user‑provided function.  We assume it is already in scope.
	-- 				table.insert(keys, word)
	-- 			end
	-- 			table.sort(keys, function(a, b)
	-- 				return tonumber(a:match("^.")) < tonumber(b:match("^."))
	-- 			end)
	-- 		end
	-- 		for sid, key in ipairs(keys) do
	-- 			local spaceName = constants.items.SPACES .. "." .. key
	-- 			sbar.animate("circ", 30, function()
	-- 				if tempSpaces[key].icon == "" then
	-- 					spaces[spaceName]:set({
	-- 						width = 0,
	-- 						padding_right = 0,
	-- 						padding_left = 0,
	-- 						icon = { string = "", padding_right = 0 },
	-- 						label = { string = "", padding_right = 0 },
	-- 						background = { padding_right = 0 },
	-- 					})
	-- 				else
	-- 					spaces[spaceName]:set({
	-- 						width = "dynamic",
	-- 						-- padding_right = 2,
	-- 						icon = { string = key, padding_right = 8 },
	-- 						label = { string = "", width = "dynamic", padding_right = 8 },
	-- 						background = { padding_right = 0 },
	-- 						y_offset = 80,
	-- 					})
	-- 					spaces[spaceName]:set({
	-- 						y_offset = 0,
	-- 					})
	-- 					-- for word in tempSpaces[key].icon:gmatch("%S+") do
	-- 					-- 	spaces[constants.items.SPACES .. "." .. word]:set({
	-- 					-- 		width = "dynamic",
	-- 					-- 		-- padding_right = 2,
	-- 					-- 		icon = { string = key, padding_right = 8 },
	-- 					-- 		label = { string = word, width = "dynamic", padding_right = 8 },
	-- 					-- 		background = { padding_right = 0 },
	-- 					-- 	})
	-- 					-- 	spaces[constants.items.SPACES .. "." .. word]:set({
	-- 					-- 		y_offset = 0,
	-- 					-- 	})
	-- 					-- end
	-- 				end
	-- 			end)
	-- 			-- if tempSpaces[key].icon == "" then
	-- 			-- 	spaces[spaceName]:set({
	-- 			-- 		width = 0,
	-- 			-- 		icon = { string = "" },
	-- 			-- 		label = { string = "" },
	-- 			-- 	})
	-- 			-- end
	-- 		end
	-- 	end
	-- )
end

local function createWorkspaces()
	sbar.exec(cmd, function(workspacesOutput)
		local keys = {}
		for workspaceName in workspacesOutput:gmatch("[^\r\n]+") do
			table.insert(keys, workspaceName)
			-- getWorkspaceWindows(workspaceName)
		end
		-- table.sort(keys, function(a, b)
		-- 	return tonumber(a) < tonumber(b)
		-- end)
		for _, key in ipairs(keys) do
			addWorkspaceItem(key)
		end

		findAndSelectCurrentWorkspace()

		local spaceBracket = sbar.add("bracket", "spaceBracket", { "/" .. constants.items.SPACES .. "\\..*/" }, {
			updates = true,
			drawing = true,
			padding_right = 0,
			background = {
				color = settings.colors.blue,
				drawing = true,
				border_color = settings.colors.with_alpha(settings.colors.dark_blue, 0.7),
				border_width = 2,
				corner_radius = 36,
			},
		})
	end)
end

swapWatcher:subscribe(constants.events.SWAP_MENU_AND_SPACES, function(env)
	local isShowingSpaces = env.isShowingMenu == "off" and true or false
	sbar.set("/" .. constants.items.SPACES .. "\\..*/", { drawing = isShowingSpaces })
end)

currentWorkspaceWatcher:subscribe(constants.events.AEROSPACE_WORKSPACE_CHANGED, function(env)
	-- selectCurrentWorkspace(env.FOCUSED_WORKSPACE)
end)

windowWatcher:subscribe(constants.events.UPDATE_WINDOWS, function(env)
	sbar.animate("circ", 30, function()
		-- sbar.set("/" .. constants.items.SPACES .. "\\..\\{2,\\}/", {
		-- 	icon = { color = settings.colors.with_alpha(settings.colors.orange, 0.3), font = { size = 0.1 } },
		-- 	background = { height = 1 },
		-- })
		sbar.bar({ height = 0 })
		sbar.bar({ height = 66 })
	end)
	sbar.remove("/" .. constants.items.SPACES .. "\\..*/")
	createWorkspaces()
	-- sbar.exec(cmd, function(workspacesOutput)
	-- 	local keys = {}
	-- 	for workspaceName in workspacesOutput:gmatch("[^\r\n]+") do
	-- 		table.insert(keys, workspaceName)
	-- 		-- getWorkspaceWindows(workspaceName)
	-- 	end
	-- 	-- table.sort(keys, function(a, b)
	-- 	-- 	return tonumber(a) < tonumber(b)
	-- 	-- end)
	-- 	for _, key in ipairs(keys) do
	-- 		local spaceName = constants.items.SPACES .. "." .. key
	-- 		if spaces[spaceName] == nil and #key > 1 then
	-- 			local substring = string.sub(key, 2, -2)
	-- 			addWorkspaceItem(key)
	-- 			sbar.move()
	-- 		end
	-- 	end
	-- 	-- sbar.animate("tanh", 60, function()
	-- 	-- 	sbar.set("/" .. constants.items.SPACES .. "\\..\\{2,\\}/", {
	-- 	-- 		icon = {
	-- 	-- 			color = settings.colors.with_alpha(settings.colors.orange, 0.3),
	-- 	-- 			font = settings.fonts.icons(0.1),
	-- 	-- 		},
	-- 	-- 		background = { height = 1 },
	-- 	-- 	})
	-- 	-- 	-- sbar.remove("/" .. constants.items.SPACES .. "\\..\\{2,\\}/")
	-- 	-- end)
	--
	-- findAndSelectCurrentWorkspace()
	--
	-- 	-- local spaceBracket = sbar.add("bracket", { "/" .. constants.items.SPACES .. "\\..*/" }, {
	-- 	-- 	updates = true,
	-- 	-- 	drawing = true,
	-- 	-- 	background = {
	-- 	-- 		color = settings.colors.bg1,
	-- 	-- 		drawing = true,
	-- 	-- 		height = 30,
	-- 	-- 		width = 30,
	-- 	-- 		border_color = settings.colors.blue,
	-- 	-- 		border_radius = 8,
	-- 	-- 	},
	-- 	-- })
	-- end)
	-- sbar.exec(constants.aerospace.LIST_ALL_WORKSPACES, function(workspacesOutput)
	-- 	tempSpaces = {
	-- 		["1"] = { icon = "", name = "" },
	-- 		["2"] = { icon = "", name = "" },
	-- 		["3"] = { icon = "", name = "" },
	-- 		["4"] = { icon = "", name = "" },
	-- 		["5"] = { icon = "", name = "" },
	-- 		["6"] = { icon = "", name = "" },
	-- 		["7"] = { icon = "", name = "" },
	-- 		["8"] = { icon = "", name = "" },
	-- 		["9"] = { icon = "", name = "" },
	-- 		["10"] = { icon = "", name = "" },
	-- 	}
	-- 	for workspaceName in workspacesOutput:gmatch("[^\r\n]+") do
	-- 		updateWorkspaceWindows(workspaceName, env.FOCUSED_WORKSPACE)
	-- 	end
	-- end)
	-- spaceBracket:set({
	-- 	background = {
	-- 		color = settings.colors.bg1,
	-- 		drawing = true,
	-- 		height = 30,
	-- 		width = 30,
	-- 		border_color = settings.colors.blue,
	-- 		border_radius = 8,
	-- 	},
	-- })
end)

createWorkspaces()
