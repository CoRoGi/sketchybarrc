local settings = require("config.settings")

sbar.bar({
	topmost = "window",
	height = settings.dimens.graphics.bar.height,
	color = settings.colors.with_alpha(settings.colors.black, 0.5),
	-- color = settings.colors.transparent,
	-- notch_display_height = 105,
	border_color = settings.colors.with_alpha(settings.colors.tan, 0.5),
	padding_right = settings.dimens.padding.bar,
	padding_left = settings.dimens.padding.bar,
	margin = settings.dimens.padding.bar,
	corner_radius = settings.dimens.graphics.background.corner_radius,
	y_offset = settings.dimens.graphics.bar.offset,
	blur_radius = settings.dimens.graphics.blur_radius,
	border_width = 3,
	position = "left",
})
