class_name Flamethrower
extends Gun

@export var fire_ticks: int
@export var time_per_tick: float


func _perform_action() -> void:
	var projectile: DoTProjectile = fire_inaccurate_projectile(projectile_spread, aim_direction)
	var fire_damage: int = base_damage / fire_ticks
	var bonus_color_damage: int = get_current_color_bonus_damage()
	var bonus_color_tick_damage: int = bonus_color_damage / fire_ticks
	projectile.damage_per_tick = fire_damage + bonus_color_tick_damage
	projectile.tick_amount = fire_ticks
	projectile.time_per_tick = time_per_tick
