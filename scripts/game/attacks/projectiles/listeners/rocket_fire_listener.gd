class_name RocketFireListener
extends ProjectileListener

var ground_fire_scene_uid: String
var rocket_damage_divisor: int
var fire_time_per_tick: float
var fire_total_ticks: int


func start_listening(proj: Projectile) -> void:
	if proj is not Rocket:
		return
	var rocket: Rocket = proj
	rocket.exploded.connect(spawn_ground_fire.bind(rocket))


func spawn_ground_fire(rocket: Rocket) -> void:
	var ground_fire: RocketLauncherGroundFire = load(ground_fire_scene_uid).instantiate()
	ground_fire.crit_chance = rocket.crit_chance
	ground_fire.damage_per_tick = (rocket.damage * rocket.damage_multiplier) / rocket_damage_divisor
	ground_fire.time_per_tick = fire_time_per_tick
	ground_fire.radius = rocket.explosion_radius
	ground_fire.total_ticks = fire_total_ticks
	ground_fire.color = rocket.attack_color
	ground_fire.team = rocket.team
	ground_fire.global_position = rocket.global_position
	rocket.get_parent().add_child.call_deferred(ground_fire)
