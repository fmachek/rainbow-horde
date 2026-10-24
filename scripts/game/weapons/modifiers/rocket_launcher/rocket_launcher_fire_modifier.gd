extends ListeningModifier

@export var ground_fire_scene_uid: String
@export var rocket_damage_divisor: int
@export var fire_time_per_tick: float
@export var fire_total_ticks: int


func apply_special(weapon: Weapon) -> void:
	var listener: WeaponListener = weapon_listener_scene.instantiate()
	listener.connect_to_weapon(weapon)
	listener.ground_fire_scene_uid = ground_fire_scene_uid
	listener.rocket_damage_divisor = rocket_damage_divisor
	listener.fire_time_per_tick = fire_time_per_tick
	listener.fire_total_ticks = fire_total_ticks
