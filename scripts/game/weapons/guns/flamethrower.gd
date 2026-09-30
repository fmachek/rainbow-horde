class_name Flamethrower
extends Gun

@export var fire_ticks: int
@export var time_per_tick: float


func _perform_action() -> void:
	var random_angle: float = randf_range(
		-projectile_spread / 2,
		projectile_spread / 2
	)
	var direction: Vector2 = aim_direction.rotated(deg_to_rad(random_angle))
	var projectile: DoTProjectile = fire_projectile(direction)
	var fire_damage: int = base_damage / fire_ticks
	projectile.damage_per_tick = fire_damage
	projectile.tick_amount = fire_ticks
	projectile.time_per_tick = time_per_tick
