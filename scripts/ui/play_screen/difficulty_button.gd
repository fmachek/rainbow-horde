class_name DifficultyButton
extends DefaultButton

var difficulty: GameDifficulty

@onready var highlight: Panel = %SelectionHighlight


func _ready() -> void:
	if not difficulty:
		return
	load_difficulty(difficulty)


func load_difficulty(diff: GameDifficulty) -> void:
	text = diff.name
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
