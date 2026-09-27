class_name ListeningModifier
extends WeaponModifier

@export var weapon_listener_scene: PackedScene


func apply_special(weapon: Weapon) -> void:
	var listener: WeaponListener = weapon_listener_scene.instantiate()
	listener.connect_to_weapon(weapon)
