class_name Level
extends Node

signal current_level_changed(new_level: int)
signal current_xp_changed(new_xp: int)
signal required_xp_changed(new_xp: int)
signal gained_xp(xp: int)

const XP_REQ_MULTIPLIER: float = 1.2

@export var current_level: int = 1: set = set_current_level
@export var current_xp: int = 0: set = set_current_xp
@export var required_xp: int = 100: set = set_required_xp


func set_current_level(new_value: int) -> void:
	if current_level == new_value:
		return
	if new_value < 1:
		return
	current_level = new_value
	current_level_changed.emit(current_level)


func set_current_xp(new_value: int) -> void:
	if current_xp == new_value:
		return
	if new_value < 0:
		return
	var original_new_value: int = new_value
	if new_value > current_xp:
		while new_value >= required_xp:
			new_value -= required_xp
			current_level += 1
			required_xp *= XP_REQ_MULTIPLIER
	var old_value: int = current_xp
	current_xp = new_value
	current_xp_changed.emit(new_value)
	if old_value < original_new_value:
		gained_xp.emit(original_new_value - old_value)


func set_required_xp(new_xp: int) -> void:
	if new_xp == required_xp:
		return
	if new_xp < 1:
		return
	required_xp = new_xp
	required_xp_changed.emit(new_xp)
