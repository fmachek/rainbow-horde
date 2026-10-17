class_name XPRewardElement
extends PanelContainer

signal selected()

var reward: Reward

@onready var xp_label: Label = %XPLabel
@onready var select_button: Button = %SelectButton


func _ready() -> void:
	if not reward:
		return
	load_reward(reward)


func load_reward(reward: Reward) -> void:
	var reward_rarity_color: Color = RarityManager.RARITY_COLORS[reward.rarity]
	get_theme_stylebox("panel").bg_color = Color(reward_rarity_color, 0.1)
	xp_label.text = "+%d XP" % reward.fallback_xp


func _on_select_button_pressed() -> void:
	selected.emit()


func _on_enable_timer_timeout() -> void:
	select_button.disabled = false
	select_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
