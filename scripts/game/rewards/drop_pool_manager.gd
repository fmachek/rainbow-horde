class_name DropPoolManager
extends Node

const Rarity = RarityManager.Rarity
const XP_REWARDS: Dictionary[Rarity, Reward] = {
	Rarity.COMMON: preload("uid://t0u3j48e5006"),
	Rarity.UNCOMMON: preload("uid://dfslim0gsj07n"),
	Rarity.RARE: preload("uid://bn33kmbnn1gf6"),
	Rarity.EPIC: preload("uid://dfbwx4ykyoojk")
}

@export var game: Game

var drop_pool: Dictionary[Rarity, Array] = {
	Rarity.COMMON: [],
	Rarity.UNCOMMON: [],
	Rarity.RARE: [],
	Rarity.EPIC: [],
}


func _ready() -> void:
	SignalBus.salvaged_weapon.connect(_on_salvaged_weapon)
	generate_initial_drop_pool.call_deferred()


func generate_initial_drop_pool() -> void:
	var weapon_rewards: Array[WeaponReward] = Weapon.WEAPON_REWARDS.values()
	for weapon_reward: WeaponReward in weapon_rewards:
		var reward_array: Array = drop_pool[weapon_reward.rarity]
		reward_array.append(weapon_reward)
		var data: WeaponData = weapon_reward.weapon_data
		if Game.is_weapon_unlocked(data):
			add_modifier_rewards_for_weapon(data)


func add_modifier_rewards_for_weapon(weapon_data: WeaponData) -> void:
	var weapon_name: String = weapon_data.name
	var modifier_rewards: Array = WeaponModifier.MODIFIER_REWARDS[weapon_name]
	for reward: ModifierReward in modifier_rewards:
		var rarity: Rarity = reward.rarity
		var reward_array: Array = drop_pool[rarity]
		reward_array.append(reward)


func generate_reward_options(amount: int) -> Array[Reward]:
	var chosen_options: Array[Reward] = []
	for i in range(amount):
		var rand: float = randf_range(0.0, 100.0)
		var rarity_thresholds: Array[float] = game.reward_rarity_thresholds.values()
		rarity_thresholds.sort()
		for threshold: float in rarity_thresholds:
			if rand < threshold or threshold == 100.0:
				var rarity: Rarity = game.reward_rarity_thresholds.find_key(threshold)
				var rarity_pool: Array = drop_pool[rarity].duplicate(true)
				for chosen_option: Reward in chosen_options:
					if chosen_option in rarity_pool:
						rarity_pool.erase(chosen_option)
				if not rarity_pool.is_empty():
					var reward: Reward = rarity_pool.pick_random()
					chosen_options.append(reward)
					if reward is WeaponReward:
						buff_weapon_reward_damage(reward)
				else:
					# Fallback XP reward for the rarity (empty pool)
					var fallback_reward: Reward = XP_REWARDS[rarity]
					chosen_options.append(fallback_reward)
				break
	return chosen_options


func buff_weapon_reward_damage(reward: WeaponReward) -> void:
	var kill_count: int = game.kill_count
	reward.base_damage_multiplier = 1.0 + (0.25 * (float(kill_count) / 20.0))


func _on_game_unlocked_weapon(weapon: Weapon) -> void:
	add_modifier_rewards_for_weapon(weapon.weapon_data)


func _on_game_unlocked_unique_weapon_modifier_reward(reward: ModifierReward) -> void:
	var rarity: Rarity = reward.rarity
	var rarity_pool: Array = drop_pool[rarity]
	if reward in rarity_pool:
		rarity_pool.erase(reward)


func _on_salvaged_weapon(weapon: Weapon) -> void:
	var weapon_data: WeaponData = weapon.weapon_data
	for rarity: Rarity in drop_pool:
		var rarity_pool: Array = drop_pool[rarity]
		var new_pool: Array[Reward] = []
		for reward: Reward in rarity_pool:
			if reward is ModifierReward:
				if reward.modifier_data.target_weapon_data != weapon_data:
					new_pool.append(reward)
			else:
				new_pool.append(reward)
		drop_pool[rarity] = new_pool
