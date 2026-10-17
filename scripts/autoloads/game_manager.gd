# GameManager autoload
extends Node

var _last_difficulty: GameDifficulty


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SignalBus.pressed_play.connect(switch_to_play_ui)
	SignalBus.pressed_start_game.connect(start_game)
	SignalBus.pressed_exit_game.connect(exit_game)
	SignalBus.pressed_menu_button.connect(switch_to_menu)
	SignalBus.pressed_restart.connect(
		func(): start_game(_last_difficulty)
	)
	SignalBus.death_fade_in_finished.connect(switch_to_menu)


func start_game(difficulty: GameDifficulty) -> void:
	print("Player pressed Start game.")
	get_tree().paused = false
	var game: Game = load("res://scenes/game/game.tscn").instantiate()
	game.difficulty = difficulty
	get_tree().change_scene_to_node(game)
	_last_difficulty = difficulty


func exit_game() -> void:
	print("Player pressed Exit game.")
	get_tree().quit()


func switch_to_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")


func switch_to_play_ui() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/play_screen/play_ui.tscn")
