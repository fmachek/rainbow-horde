class_name PlayUI
extends Control

signal difficulty_changed(new_difficulty: GameDifficulty)

var difficulty_button_scene: PackedScene = preload(
	"res://scenes/ui/play_screen/difficulty_button.tscn"
)
var selected_difficulty: GameDifficulty = Game.difficulties[1]: set = set_difficulty

@onready var difficulty_container: VBoxContainer = %DifficultyContainer
@onready var difficulty_info_label: Label = %DifficultyInfoLabel
@onready var kill_count_label: Label = %KillCountLabel
@onready var start_button: Button = %StartButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	start_button.pressed.connect(
		func(): SignalBus.pressed_start_game.emit(selected_difficulty)
	)
	menu_button.pressed.connect(SignalBus.pressed_menu_button.emit)
	difficulty_changed.connect(load_difficulty_info)
	load_difficulties()
	load_difficulty_info(selected_difficulty)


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
	for difficulty: GameDifficulty in Game.difficulties:
		load_difficulty_element(difficulty)


func load_difficulty_info(diff: GameDifficulty) -> void:
	var label_text: String = "x%0.2f Enemy health\nx%0.2f Enemy damage\nx%0.2f Enemy movement speed" % \
			[diff.enemy_health_multiplier, diff.enemy_damage_multiplier, \
			diff.enemy_speed_multiplier] + "\nZones swap every %d seconds" % diff.zone_swap_time
	for extra_desc: String in diff.extra_descriptions:
		label_text += "\n" + extra_desc
	difficulty_info_label.text = label_text.strip_edges()
	var user_data: UserData = UserManager.user_data
	if user_data:
		if user_data.highscores:
			if diff in user_data.highscores.keys():
				var kill_count: int = user_data.highscores[diff]
				kill_count_label.text = "Highest kill count reached: %d" % kill_count


func load_difficulty_element(difficulty: GameDifficulty) -> void:
	var element: DifficultyButton = difficulty_button_scene.instantiate()
	element.difficulty = difficulty
	element.pressed.connect(set_difficulty.bind(difficulty))
	difficulty_changed.connect(element.handle_difficulty_change)
	difficulty_container.add_child(element)
	if difficulty == selected_difficulty:
		element.select.call_deferred()
