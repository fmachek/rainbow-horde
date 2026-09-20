extends VBoxContainer

@onready var level_label: Label = get_node("LevelLabel")


func _ready() -> void:
	SignalBus.player_character_ready.connect(_on_player_character_ready)
	SignalBus.player_level_changed.connect(_update_level_label)


func _update_level_label(new_level: int) -> void:
	level_label.text = "Level " + str(new_level)


func _on_player_character_ready(player: PlayerCharacter) -> void:
	_update_level_label(player.level.current_level)
