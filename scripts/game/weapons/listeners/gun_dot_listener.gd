class_name GunDoTListener
extends WeaponListener

@export var projectile_dot_listener_scene: PackedScene


func start_listening(weapon: Weapon) -> void:
	if weapon is not Gun:
		return
	weapon.fired_projectile.connect(_add_dot_listener_to_projectile)


func _add_dot_listener_to_projectile(projectile: Projectile) -> void:
	var listener: ProjectileDoTListener = projectile_dot_listener_scene.instantiate()
	listener.connect_to_projectile(projectile)
