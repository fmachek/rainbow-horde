class_name RocketLauncherFireListener
extends WeaponListener

@export var projectile_listener_scene: PackedScene

var ground_fire_scene_uid: String
var rocket_damage_divisor: int
var fire_time_per_tick: float
var fire_total_ticks: int


func start_listening(weapon: Weapon) -> void:
	if weapon is not RocketLauncher:
		return
	weapon.fired_projectile.connect(_add_projectile_listener)


func _add_projectile_listener(rocket: Rocket) -> void:
	var listener: RocketFireListener = projectile_listener_scene.instantiate()
	listener.ground_fire_scene_uid = ground_fire_scene_uid
	listener.ground_fire_scene_uid = ground_fire_scene_uid
	listener.fire_time_per_tick = fire_time_per_tick
	listener.fire_total_ticks = fire_total_ticks
	listener.connect_to_projectile(rocket)
