class_name PlayUI
extends Control

signal difficulty_changed(new_difficulty: GameDifficulty)

var difficulty_button_scene: PackedScene = preload(
	"res://scenes/ui/play_screen/difficulty_button.tscn"
)
var difficulties: Array[GameDifficulty] = [
	preload("res://resources/difficulty/easy.tres"),
	preload("res://resources/difficulty/normal.tres"),
	preload("res://resources/difficulty/hard.tres")
]
var selected_difficulty: GameDifficulty = difficulties[1]: set = set_difficulty

@onready var difficulty_container: HBoxContainer = %DifficultyContainer
@onready var start_button: Button = %StartButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	start_button.pressed.connect(
		func(): SignalBus.pressed_start_game.emit(selected_difficulty)
	)
	menu_button.pressed.connect(SignalBus.pressed_menu_button.emit)
	load_difficulties()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_pressed() and event.keycode == KEY_ESCAPE:
			SignalBus.pressed_menu_button.emit()


func set_difficulty(difficulty: GameDifficulty) -> void:
	if difficulty == selected_difficulty:
		return
	selected_difficulty = difficulty
	difficulty_changed.emit(difficulty)


func load_difficulties() -> void:
	for difficulty: GameDifficulty in difficulties:
		load_difficulty_element(difficulty)


func load_difficulty_element(difficulty: GameDifficulty) -> void:
	var element: DifficultyButton = difficulty_button_scene.instantiate()
	element.difficulty = difficulty
	element.pressed.connect(set_difficulty.bind(difficulty))
	difficulty_changed.connect(element.handle_difficulty_change)
	difficulty_container.add_child(element)
	if difficulty == selected_difficulty:
		element.select.call_deferred()
