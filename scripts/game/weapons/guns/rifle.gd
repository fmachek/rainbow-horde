class_name Rifle
extends Gun

@export var fire_rate: int = 1

@onready var fire_timer: Timer = $FireTimer


func _perform_action() -> void:
	var fire_time: float = 1.0 / fire_rate
	var amount: int
	if current_ammo >= projectile_amount:
		amount = projectile_amount
	else:
		amount = current_ammo
	var spread: float = projectile_spread
	fire_timer.wait_time = fire_time
	for i in range(amount):
		if not is_instance_valid(holder):
			return
		fire_inaccurate_projectile(spread, aim_direction)
		if i < amount - 1:
			fire_timer.start()
			await fire_timer.timeout


func _on_holder_changed(_old_holder: Character, new_holder: Character) -> void:
	super(_old_holder, new_holder)
	if not new_holder:
		await fire_timer.tree_entered
		fire_timer.stop()
		fire_timer.timeout.emit()
