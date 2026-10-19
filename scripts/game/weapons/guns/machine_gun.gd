class_name MachineGun
extends Gun

signal speed_debuff_changed(old_debuff: int, new_debuff: int)

@export var speed_debuff: int: set = set_speed_debuff


func _perform_action() -> void:
	fire_inaccurate_projectile(projectile_spread, aim_direction)


func set_speed_debuff(new_debuff: int) -> void:
	if new_debuff == speed_debuff:
		return
	var old_debuff: int = speed_debuff
	speed_debuff = new_debuff
	speed_debuff_changed.emit(old_debuff, new_debuff)


func _on_holder_changed(old_holder: Character, new_holder: Character) -> void:
	super(old_holder, new_holder)
	if is_instance_valid(new_holder):
		new_holder.movement_speed -= speed_debuff
	if is_instance_valid(old_holder):
		old_holder.movement_speed += speed_debuff


func _on_speed_debuff_changed(old_debuff: int, new_debuff: int) -> void:
	if is_instance_valid(holder):
		var difference: int = new_debuff - old_debuff
		holder.movement_speed -= difference
