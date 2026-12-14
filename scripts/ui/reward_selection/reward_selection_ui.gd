extends Control

signal accepted_rewards()
signal selected_reward(reward: Reward, is_fallback: bool)
signal animation_finished()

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
const REWARD_SLIDE_TIME: float = 0.2
const REWARD_FADE_TIME: float = 0.2
const BG_ALPHA: float = 0.9
const BG_ALPHA_TRANS_TIME: float = 0.25
#endregion

var loaded_rewards: Array[Reward] = []
var _is_animation_waiting: bool = false
var _bg_rect_tween: Tween
var _label_container_tween: Tween

@onready var bg_rect: ColorRect = $BackgroundRect
@onready var reward_container: HBoxContainer = %RewardContainer
@onready var info_label: Label = %InfoLabel
@onready var label_container: VBoxContainer = %LabelContainer


func _ready() -> void:
	SignalBus.rewards_waiting_changed.connect(_on_rewards_waiting_changed)
	SignalBus.generated_reward_options.connect(_on_generated_reward_options)
	accepted_rewards.connect(SignalBus.reward_ui_accepted.emit)
	selected_reward.connect(SignalBus.selected_reward.emit)
	info_label.text = INFO_LABEL_TEXT % Game.REWARD_KILL_REQ
	animation_finished.connect(_play_label_container_animation)


func _process(_delta: float) -> void:
	if _is_animation_waiting:
		_is_animation_waiting = false
		modulate.a = 1.0
		_play_reward_animation()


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
	animation_finished.connect(element.enable_buttons)


func load_modifier_option(option: ModifierReward) -> void:
	var element: ModifierRewardElement = MODIFIER_REWARD_ELEMENT_SCENE.instantiate()
	element.modifier_reward = option
	reward_container.add_child(element)
	element.selected.connect(select_reward.bind(option))
	animation_finished.connect(element.enable_buttons)


func load_xp_option(option: Reward) -> void:
	var element: XPRewardElement = XP_REWARD_ELEMENT_SCENE.instantiate()
	element.reward = option
	reward_container.add_child(element)
	element.selected.connect(select_reward.bind(false, option))
	animation_finished.connect(element.enable_select_button)


func select_reward(is_fallback: bool, reward: Reward) -> void:
	if not reward in loaded_rewards:
		return
	for child in reward_container.get_children():
		child.queue_free()
	loaded_rewards.clear()
	hide()
	label_container.modulate.a = 0.0
	selected_reward.emit(reward, is_fallback)


func _on_generated_reward_options(options: Array[Reward]) -> void:
	if not loaded_rewards.is_empty():
		return
	load_rewards(options)
	if _bg_rect_tween:
		_bg_rect_tween.kill()
	bg_rect.modulate.a = 0.0
	var tween: Tween = bg_rect.create_tween()
	tween.tween_property(bg_rect, "modulate:a", BG_ALPHA, BG_ALPHA_TRANS_TIME)
	modulate.a = 0.0
	show()
	_is_animation_waiting = true


func _on_rewards_waiting_changed(old_value: int, new_value: int) -> void:
	if new_value > old_value:
		if loaded_rewards.is_empty():
			accepted_rewards.emit()


func _play_reward_animation() -> void:
	var children: Array[Node] = reward_container.get_children()
	var amount: int = len(children)
	var i: int = 0
	var original_positions: Dictionary[Node, Vector2] = {}
	for container in children:
		var pos: Vector2 = container.global_position
		original_positions[container] = pos
		var new_pos: Vector2 = pos + Vector2(0, 550)
		container.global_position = new_pos
	for container in children:
		var original_pos: Vector2 = original_positions[container]
		var tween: Tween = container.create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_BACK)
		tween.tween_property(
			container,
			"global_position",
			original_pos,
			REWARD_SLIDE_TIME
		)
		container.modulate.a = 0.0
		var tween_2: Tween = container.create_tween()
		tween_2.tween_property(container, "modulate:a", 1.0, REWARD_FADE_TIME)
		await tween.finished and tween_2.finished
		i += 1
		if i == amount:
			animation_finished.emit()
			break


func _play_label_container_animation() -> void:
	if _label_container_tween:
		_label_container_tween.kill()
	_label_container_tween = label_container.create_tween()
	label_container.modulate.a = 0.0
	_label_container_tween.tween_property(label_container, "modulate:a", 1.0, 0.2)
