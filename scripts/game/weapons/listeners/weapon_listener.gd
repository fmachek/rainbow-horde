@abstract class_name WeaponListener
extends Node


func connect_to_weapon(weapon: Weapon) -> void:
	weapon.add_child(self)
	start_listening(weapon)


@abstract func start_listening(weapon: Weapon) -> void
