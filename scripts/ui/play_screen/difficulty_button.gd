class_name DifficultyButton
extends Button

var difficulty: GameDifficulty

@onready var highlight: Panel = %SelectionHighlight


func _ready() -> void:
	if not difficulty:
		return
	load_difficulty(difficulty)


func load_difficulty(diff: GameDifficulty) -> void:
	text = diff.name
	tooltip_text = "x%0.2f Enemy health\nx%0.2f Enemy damage\nx%0.2f Enemy movement speed" % \
			[diff.enemy_health_multiplier, diff.enemy_damage_multiplier, \
			diff.enemy_speed_multiplier] + "\nZones swap every %d seconds" % diff.zone_swap_time \
			+ "\n" + diff.extra_description
	set_font_color(diff.color)
	highlight.get_theme_stylebox("panel").border_color = diff.color


func set_font_color(color: Color) -> void:
	add_theme_color_override("font_color", color)
	add_theme_color_override("font_focus_color", color)
	add_theme_color_override("font_pressed_color", color)
	add_theme_color_override("font_hover_color", color)
	add_theme_color_override("font_hover_pressed_color", color)


func handle_difficulty_change(new_diff: GameDifficulty) -> void:
	if new_diff == difficulty:
		select()
	else:
		unselect()


func select() -> void:
	highlight.show()


func unselect() -> void:
	highlight.hide()
