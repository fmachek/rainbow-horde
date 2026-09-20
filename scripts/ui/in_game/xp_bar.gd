class_name XPBar
extends MarginContainer

const XP_LABEL_TEXT: String = "%d/%d XP"

var _current_xp: int
var _required_xp: int

@onready var bar: ProgressBar = %ProgressBar
@onready var xp_label: Label = %XPLabel


func _ready() -> void:
	SignalBus.player_character_ready.connect(_on_player_character_ready)
	SignalBus.player_current_xp_changed.connect(_on_player_current_xp_changed)
	SignalBus.player_required_xp_changed.connect(_on_player_required_xp_changed)


func _on_player_current_xp_changed(new_xp: int) -> void:
	_current_xp = new_xp
	xp_label.text = XP_LABEL_TEXT % [new_xp, _required_xp]
	bar.value = new_xp


func _on_player_required_xp_changed(new_xp: int) -> void:
	_required_xp = new_xp
	xp_label.text = XP_LABEL_TEXT % [_current_xp, new_xp]
	bar.max_value = new_xp


func _on_player_character_ready(player: PlayerCharacter) -> void:
	xp_label.text = XP_LABEL_TEXT % [player.level.current_xp, player.level.required_xp]
	bar.max_value = player.level.required_xp
	bar.value = player.level.current_xp
	_current_xp = player.level.current_xp
	_required_xp = player.level.required_xp
