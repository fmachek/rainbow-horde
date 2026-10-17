class_name WeaponData
extends Resource

const Rarity = RarityManager.Rarity

@export var name: String
@export var description: String
@export var rarity: Rarity
@export var icon: Texture

@export var base_cooldown: float
@export var base_damage: int


func _to_string() -> String:
	var output: String = ("Weapon data: {name: %s, description: \"%s\", " + \
			"rarity: %s, cooldown: %f, damage: %d}") % \
			[name, description, Rarity.find_key(rarity), base_cooldown, base_damage]
	return output
