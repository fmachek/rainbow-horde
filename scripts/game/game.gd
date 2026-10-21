class_name Game
extends Node2D

#region signals
signal paused_game()
signal resumed_game()
signal kill_count_changed(new_kill_count: int)
signal rewards_waiting_changed(old_amount: int, new_amount: int)
signal reward_kill_count_reached(new_kill_count: int)
signal generated_reward_options(options: Array[Reward])
signal unlocked_weapon(weapon: Weapon)
#endregion

#region constants
const Rarity = RarityManager.Rarity
const REWARD_KILL_REQ: int = 10
const REWARD_AMOUNT: int = 1
const XP_REWARDS: Dictionary[Rarity, Reward] = {
	Rarity.COMMON: preload("uid://t0u3j48e5006"),
	Rarity.UNCOMMON: preload("uid://dfslim0gsj07n"),
	Rarity.RARE: preload("uid://bn33kmbnn1gf6"),
	Rarity.EPIC: preload("uid://dfbwx4ykyoojk")
}
#endregion

#region static vars
static var unlocked_weapons: Array[Weapon] = []
static var unlocked_modifiers: Array[WeaponModifier] = []
static var unlocked_unique_modifier_data: Array[WeaponModifierData] = []
static var difficulty: GameDifficulty = preload("res://resources/difficulty/normal.tres")
static var difficulties: Array[GameDifficulty] = [
	preload("res://resources/difficulty/easy.tres"),
	preload("res://resources/difficulty/normal.tres"),
	preload("res://resources/difficulty/hard.tres")
]
#endregion

var kill_count: int = 0: set = set_kill_count
var rewards_waiting: int = 0: set = set_rewards_waiting
var options_per_reward: int
var reward_rarity_thresholds: Dictionary[Rarity, float]

# Disabled when the player dies
var _handles_pause_key: bool = true

@onready var world: Node2D = get_node("World")
@onready var player_character: PlayerCharacter = world.get_node("PlayerCharacter")


static func is_weapon_unlocked(weapon_data: WeaponData) -> bool:
	for weapon: Weapon in unlocked_weapons:
		if weapon.weapon_data == weapon_data:
			return true
	return false


func _ready() -> void:
	SignalBus.pressed_resume.connect(resume)
	SignalBus.character_died.connect(_on_character_died)
	SignalBus.player_died.connect(disable_key_pausing)
	SignalBus.player_died.connect(_on_player_died)
	SignalBus.selected_reward.connect(give_reward)
	SignalBus.selected_reward.connect(_generate_waiting_reward.unbind(2))
	SignalBus.reward_ui_accepted.connect(_generate_waiting_reward)
	rewards_waiting_changed.connect(SignalBus.rewards_waiting_changed.emit)
	generated_reward_options.connect(SignalBus.generated_reward_options.emit)
	unlocked_weapon.connect(SignalBus.unlocked_weapon.emit)
	paused_game.connect(SignalBus.paused_game.emit)
	resumed_game.connect(SignalBus.resumed_game.emit)
	kill_count_changed.connect(SignalBus.kill_count_changed.emit)
	kill_count_changed.connect(_on_kill_count_changed)
	unlocked_weapons.clear()
	unlocked_modifiers.clear()
	unlocked_unique_modifier_data.clear()
	reward_rarity_thresholds = difficulty.reward_rarity_thresholds
	options_per_reward = difficulty.reward_choice_amount
	if player_character.weapon:
		unlocked_weapons.append(player_character.weapon)
	kill_count_changed.emit(kill_count) # For UI to detect


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("pause"):
			_handle_pause_key()


func pause() -> void:
	get_tree().paused = true
	print("Paused game via Game instance.")
	paused_game.emit()


func resume() -> void:
	get_tree().paused = false
	print("Resumed game via Game instance.")
	resumed_game.emit()


# This method could probably be split up...
func generate_rewards() -> void:
	var reward_pool: Array[Reward] = []
	reward_pool.append_array(Weapon.WEAPON_REWARDS.values())
	var unlocked_weapon_names: Array[String] = []
	for weapon: Weapon in unlocked_weapons:
		unlocked_weapon_names.append(weapon.weapon_data.name)
	for weapon_name: String in WeaponModifier.MODIFIER_REWARDS.keys():
		if weapon_name in unlocked_weapon_names:
			var modifier_rewards: Array = WeaponModifier.MODIFIER_REWARDS[weapon_name]
			for reward: ModifierReward in modifier_rewards:
				var modifier_data: WeaponModifierData = reward.modifier_data
				if modifier_data.is_unique:
					if modifier_data in unlocked_unique_modifier_data:
						continue
				reward_pool.append(reward)
	var selected_rewards: Array[Reward] = []
	for i in range(options_per_reward):
		if reward_pool.is_empty():
			break
		var rand: float = randf_range(0.0, 100.0)
		var rarity_thresholds: Array[float] = reward_rarity_thresholds.values()
		rarity_thresholds.sort()
		for threshold: float in rarity_thresholds:
			if rand < threshold or threshold == 100.0:
				var rarity: Rarity = reward_rarity_thresholds.find_key(threshold)
				var rarity_pool: Array[Reward] = []
				for reward: Reward in reward_pool:
					if reward.rarity == rarity:
						rarity_pool.append(reward)
				if not rarity_pool.is_empty():
					var reward: Reward = rarity_pool.pick_random()
					reward_pool.erase(reward)
					selected_rewards.append(reward)
					if reward is WeaponReward:
						reward.base_damage_multiplier = 1.0 + (0.25 * (float(kill_count) / 20.0))
				else:
					# Fallback XP reward for the rarity (empty pool)
					var fallback_reward: Reward = XP_REWARDS[rarity]
					selected_rewards.append(fallback_reward)
				break
	if len(selected_rewards) > 0:
		generated_reward_options.emit(selected_rewards)


func give_reward(reward: Reward, is_fallback: bool) -> void:
	if is_fallback:
		give_xp_reward(reward)
	elif reward is WeaponReward:
		give_weapon_reward(reward)
	elif reward is ModifierReward:
		give_modifier_reward(reward)
	else:
		give_xp_reward(reward)


func give_weapon_reward(reward: WeaponReward) -> void:
	var weapon_data: WeaponData = reward.weapon_data
	if is_weapon_unlocked(weapon_data):
		give_xp_reward(reward)
		return
	var weapon_scene_uid: String = Weapon.WEAPON_SCENE_UIDS[weapon_data.name]
	var weapon_scene: PackedScene = load(weapon_scene_uid)
	var weapon: Weapon = weapon_scene.instantiate()
	(func(): weapon.base_damage *= reward.base_damage_multiplier).call_deferred()
	unlocked_weapons.append(weapon)
	unlocked_weapon.emit(weapon)
	if is_instance_valid(player_character):
		player_character.drop_weapon()
		player_character.equip_weapon(weapon)


func give_modifier_reward(reward: ModifierReward) -> void:
	var modifier_data: WeaponModifierData = reward.modifier_data
	var target_weapon_data: WeaponData = modifier_data.target_weapon_data
	for weapon: Weapon in unlocked_weapons:
		if weapon.weapon_data == target_weapon_data:
			var modifier_scene: PackedScene = load(modifier_data.modifier_scene_uid)
			var modifier: WeaponModifier = modifier_scene.instantiate()
			weapon.apply_modifier(modifier)
			unlocked_modifiers.append(modifier)
			if modifier_data.is_unique:
				unlocked_unique_modifier_data.append(modifier_data)
			return


func give_xp_reward(reward: Reward) -> void:
	var xp: int = reward.fallback_xp
	player_character.level.current_xp += xp


func set_kill_count(new_count: int) -> void:
	if kill_count == new_count:
		return
	kill_count = new_count
	kill_count_changed.emit(new_count)


func set_rewards_waiting(new_amount: int) -> void:
	if rewards_waiting == new_amount:
		return
	if new_amount < 0:
		return
	var old_amount: int = rewards_waiting
	rewards_waiting = new_amount
	rewards_waiting_changed.emit(old_amount, new_amount)


func disable_key_pausing() -> void:
	_handles_pause_key = false


func _handle_pause_key() -> void:
	if not _handles_pause_key:
		return
	if get_tree().paused:
		resume()
	else:
		pause()


func _on_character_died(character: Character) -> void:
	if character.adds_to_kill_count:
		kill_count += 1


func _on_kill_count_changed(new_kill_count: int) -> void:
	if new_kill_count == 0:
		return
	if new_kill_count % REWARD_KILL_REQ == 0 and not player_character.is_dead:
		reward_kill_count_reached.emit(new_kill_count)
		rewards_waiting += REWARD_AMOUNT


func _generate_waiting_reward() -> void:
	if rewards_waiting > 0:
		rewards_waiting -= 1
		generate_rewards()


func _on_player_died() -> void:
	UserManager.save_kill_count(difficulty, kill_count)
