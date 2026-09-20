# GameManager autoload
extends Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SignalBus.pressed_start_game.connect(start_game)
	SignalBus.pressed_exit_game.connect(exit_game)
	SignalBus.pressed_menu_button.connect(switch_to_menu)
	SignalBus.pressed_restart.connect(start_game)
	SignalBus.death_fade_in_finished.connect(switch_to_menu)


func start_game() -> void:
	print("Player pressed Start game.")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/game/game.tscn")


func exit_game() -> void:
	print("Player pressed Exit game.")
	get_tree().quit()


func switch_to_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
