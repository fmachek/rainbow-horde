extends Control

signal selected_reward(reward: Reward)
signal selected_all_rewards()

const WEAPON_REWARD_ELEMENT_SCENE: PackedScene = preload(
	"res://scenes/ui/reward_selection/weapon_reward_element.tscn"
)
const MODIFIER_REWARD_ELEMENT_SCENE: PackedScene = preload(
	"res://scenes/ui/reward_selection/modifier_reward_element.tscn"
)
const INFO_LABEL_TEXT: String = "You get a reward every %d kills."

var loaded_rewards: Array[Reward] = []
var reward_queue: Array[Array] = []

@onready var reward_container: HBoxContainer = %RewardContainer
@onready var info_label: Label = %InfoLabel


func _ready() -> void:
	SignalBus.generated_reward_options.connect(_on_generated_reward_options)
	selected_reward.connect(SignalBus.selected_reward.emit)
	selected_all_rewards.connect(SignalBus.selected_all_rewards.emit)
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


func select_reward(reward: Reward) -> void:
	if not reward in loaded_rewards:
		return
	selected_reward.emit(reward)
	for child in reward_container.get_children():
		child.queue_free()
	if not reward_queue.is_empty():
		load_rewards(reward_queue.pop_front())
	else:
		loaded_rewards.clear()
		hide()
		selected_all_rewards.emit()


func _on_generated_reward_options(options: Array[Reward]) -> void:
	if not loaded_rewards.is_empty():
		reward_queue.append(options)
	else:
		load_rewards(options)
		show()
