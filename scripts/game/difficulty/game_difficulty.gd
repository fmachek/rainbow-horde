class_name GameDifficulty
extends Resource

const Rarity = RarityManager.Rarity

@export var name: String
@export var index: int
@export var color: Color

@export var enemy_health_multiplier: float
@export var enemy_damage_multiplier: float
@export var enemy_speed_multiplier: float

@export var zone_swap_time: float
@export var reward_rarity_thresholds: Dictionary[Rarity, float] = {
	Rarity.COMMON: 100.0,
	Rarity.UNCOMMON: 30.0,
	Rarity.RARE: 15.0,
	Rarity.EPIC: 5.0
}
@export var reward_choice_amount: int

@export var extra_descriptions: Array[String]
