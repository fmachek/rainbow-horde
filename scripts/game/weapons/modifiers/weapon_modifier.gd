class_name WeaponModifier
extends Node

const MODIFIER_REWARDS: Dictionary[String, Array] = {
	"Pistol": [preload("uid://dq5kcm1k4j7iy"), preload("uid://cgmehqky8owrv")],
	"Shotgun": [preload("uid://dhnyet7jf3ih3"), preload("uid://djmfqvqmjj5kp")]
}

@export var modifier_data: WeaponModifierData


func apply(weapon: Weapon) -> void:
	apply_variable_modifications(weapon)
	apply_special(weapon)


func apply_variable_modifications(weapon: Weapon) -> void:
	if not weapon.weapon_data == modifier_data.target_weapon_data:
		return
	var var_mods: Dictionary[String, float] = modifier_data.variable_modifications
	for variable_name: String in var_mods.keys():
		if not weapon.get(variable_name):
			return
		var modification: float = var_mods[variable_name]
		weapon.set(variable_name, weapon.get(variable_name) + modification)


func apply_special(_weapon: Weapon) -> void:
	pass
