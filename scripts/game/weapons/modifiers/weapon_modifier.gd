class_name WeaponModifier
extends Node

const MODIFIER_REWARDS: Dictionary[String, Array] = {
	"Pistol": [
		preload("uid://dq5kcm1k4j7iy"), # damage
		preload("uid://cgmehqky8owrv"), # projectile speed
		preload("uid://sjnpmas58i3v"), # pierce
		preload("uid://dvmwjd5mqtlb6"), # cooldown decrease
		preload("uid://cxjt0tdgy7uv"), # bleed
		preload("uid://cihnxlkiu8uax"), # ammo
		preload("uid://du1qneso8sjqr"), # reload
	],
	"Rifle": [
		preload("uid://bx0d4a3xkamvc"), # damage
		preload("uid://biir88dj23qer"), # fire rate
		preload("uid://brhjoegaqoh22"), # projectile speed
		preload("uid://y18rf8m77yy8"), # pierce
		preload("uid://gybn8gpkpx3l"), # cooldown decrease
		preload("uid://mgwbhy1bv3ch"), # bleed
		preload("uid://e083d1nhafk3"), # spread decrease
		preload("uid://hw4a2y6j04gl"), # projectile amount
		preload("uid://d4brjyab1tc7l"), # ammo
		preload("uid://b5j0l7xneengv"), # reload
	],
	"Shotgun": [
		preload("uid://dhnyet7jf3ih3"), # damage
		preload("uid://djmfqvqmjj5kp"), # projectile amount + spread,
		preload("uid://cb5rbquu3gsfr"), # pierce
		preload("uid://bmseweynxv81c"), # cooldown decrease
		preload("uid://12w5hdcbh3da"), # bleed
		preload("uid://d4emmu1l77pkq"), # ammo
		preload("uid://dop11pyrwwhlf"), # reload
	],
	"Rocket Launcher": [
		preload("uid://boo4fwjbr70a5"), # damage
		preload("uid://c8kkwrm7bjgy6"), # explosion radius
		preload("uid://cdjf08qg5ptge"), # projectile speed
		preload("uid://owmlqg28oeyb"), # cooldown decrease
	],
	"Machine Gun": [
		preload("uid://5y23mu7chlol"), # damage
		preload("uid://due8poqiufy8g"), # projectile speed
		preload("uid://cuvgvlbwwaevt"), # pierce
		preload("uid://jdh7ed5wqbbs"), # cooldown decrease
		preload("uid://dejf6qrsekv5o"), # bleed
		preload("uid://dvnr3nxa3kvbd"), # ammo
		preload("uid://bdnsawa1ba3lu"), # reload
	],
	"Flamethrower": [
		preload("uid://dd63hislr2tu5"), # damage
		preload("uid://duh0qjyj8gc1u"), # cooldown decrease
		preload("uid://dkc7a7kmucv8a"), # pierce
		preload("uid://cbs7ss6tp0sla"), # spread decrease
		preload("uid://drecg7r5lf2m4"), # ammo
		preload("uid://dotuxg3ww6fj1"), # reload
	]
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
		if weapon.get(variable_name) == null:
			return
		var modification: float = var_mods[variable_name]
		weapon.set(variable_name, weapon.get(variable_name) + modification)


func apply_special(_weapon: Weapon) -> void:
	pass
