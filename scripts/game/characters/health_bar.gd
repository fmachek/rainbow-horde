class_name HealthBar
extends ProgressBar

const GREEN_FILL: StyleBoxFlat = preload(
	"res://styles/health_bar/green_health_bar_fill.tres"
)
const RED_FILL: StyleBoxFlat = preload(
	"res://styles/health_bar/red_health_bar_fill.tres"
)


func update_value(new_value: int) -> void:
	value = new_value


func update_max_value(new_value: int) -> void:
	max_value = new_value


func set_fill_to_green() -> void:
	add_theme_stylebox_override("fill", GREEN_FILL)


func set_fill_to_red() -> void:
	add_theme_stylebox_override("fill", RED_FILL)
