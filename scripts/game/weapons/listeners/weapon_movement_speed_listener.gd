class_name WeaponMovementSpeedListener
extends WeaponListener

@export var movement_speed_mod: float
var _is_active: bool = false

@onready var _mod_timer: Timer = $ModTimer


func start_listening(weapon: Weapon) -> void:
	weapon.fired.connect(_modify_holder_movement_speed.bind(weapon))
	weapon.holder_changed.connect(
		func(old: Character, new: Character):
			_on_weapon_holder_changed(weapon, old, new)
	)
	_mod_timer.timeout.connect(_remove_mod.bind(weapon))


func _modify_holder_movement_speed(weapon: Weapon) -> void:
	var holder: Character = weapon.holder
	if not is_instance_valid(holder):
		return
	holder.movement_speed += movement_speed_mod
	_is_active = true
	var mod_duration: float = weapon.cooldown
	_mod_timer.start(mod_duration)


func _on_weapon_holder_changed(weapon: Weapon, old: Character, new: Character) -> void:
	if not is_instance_valid(new):
		if is_instance_valid(old) and _is_active:
			old.movement_speed -= movement_speed_mod
		_mod_timer.stop()
		_is_active = false


func _remove_mod(weapon: Weapon) -> void:
	var holder: Character = weapon.holder
	if not is_instance_valid(holder):
		return
	holder.movement_speed -= movement_speed_mod
	_is_active = false
