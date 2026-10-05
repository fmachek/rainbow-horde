extends Control

signal accepted_rewards()
signal selected_reward(reward: Reward, is_fallback: bool)

#region constants
const WEAPON_REWARD_ELEMENT_SCENE: PackedScene = preload(
	"res://scenes/ui/reward_selection/weapon_reward_element.tscn"
)
const MODIFIER_REWARD_ELEMENT_SCENE: PackedScene = preload(
	"res://scenes/ui/reward_selection/modifier_reward_element.tscn"
)
const XP_REWARD_ELEMENT_SCENE: PackedScene = preload(
	"res://scenes/ui/reward_selection/xp_reward_element.tscn"
)
const INFO_LABEL_TEXT: String = "You get a reward every %d kills."
#endregion

var loaded_rewards: Array[Reward] = []

@onready var reward_container: HBoxContainer = %RewardContainer
@onready var info_label: Label = %InfoLabel


func _ready() -> void:
	SignalBus.rewards_waiting_changed.connect(_on_rewards_waiting_changed)
	SignalBus.generated_reward_options.connect(_on_generated_reward_options)
	accepted_rewards.connect(SignalBus.reward_ui_accepted.emit)
	selected_reward.connect(SignalBus.selected_reward.emit)
	info_label.text = INFO_LABEL_TEXT % Game.REWARD_KILL_REQ


func load_rewards(options: Array[Reward]) -> void:
	for option: Reward in options:
		load_option(option)
	loaded_rewards.append_array(options)


func load_option(option: Reward) -> void:
	if option is WeaponReward:
		load_weapon_option(option)
	elif option is ModifierReward:
		load_modifier_option(option)
	else:
		load_xp_option(option)


func load_weapon_option(option: WeaponReward) -> void:
	var element: WeaponRewardElement = WEAPON_REWARD_ELEMENT_SCENE.instantiate()
	element.weapon_reward = option
	reward_container.add_child(element)
	element.selected.connect(select_reward.bind(option))


func load_modifier_option(option: ModifierReward) -> void:
	var element: ModifierRewardElement = MODIFIER_REWARD_ELEMENT_SCENE.instantiate()
	element.modifier_reward = option
	reward_container.add_child(element)
	element.selected.connect(select_reward.bind(option))


func load_xp_option(option: Reward) -> void:
	var element: XPRewardElement = XP_REWARD_ELEMENT_SCENE.instantiate()
	element.reward = option
	reward_container.add_child(element)
	element.selected.connect(select_reward.bind(false, option))


func select_reward(is_fallback: bool, reward: Reward) -> void:
	if not reward in loaded_rewards:
		return
	for child in reward_container.get_children():
		child.queue_free()
	loaded_rewards.clear()
	hide()
	selected_reward.emit(reward, is_fallback)


func _on_generated_reward_options(options: Array[Reward]) -> void:
	if not loaded_rewards.is_empty():
		return
	load_rewards(options)
	show()


func _on_rewards_waiting_changed(old_value: int, new_value: int) -> void:
	if new_value > old_value:
		if loaded_rewards.is_empty():
			accepted_rewards.emit()
