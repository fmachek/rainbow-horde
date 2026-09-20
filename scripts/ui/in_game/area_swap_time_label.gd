class_name AreaSwapTimeLabel
extends Label

const PRIMARY_FONT_COLOR: Color = Color.WHITE
const SECONDARY_FONT_COLOR: Color = Color(1.0, 0.5, 0.0, 1.0)
const COLOR_CHANGE_THRESHOLD: float = 5.0


func _ready() -> void:
	SignalBus.time_until_color_area_swap_changed.connect(update_text)
	SignalBus.time_until_color_area_swap_changed.connect(update_font_color)


func update_text(new_seconds: int) -> void:
	text = str(new_seconds)
	if new_seconds > 1:
		text += " seconds"
	else:
		text += " second"


func update_font_color(new_seconds: float) -> void:
	if new_seconds <= COLOR_CHANGE_THRESHOLD:
		add_theme_color_override("font_color", SECONDARY_FONT_COLOR)
	else:
		add_theme_color_override("font_color", PRIMARY_FONT_COLOR)
