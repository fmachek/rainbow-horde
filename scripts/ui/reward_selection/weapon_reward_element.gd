class_name WeaponRewardElement
extends PanelContainer

signal selected()

const FALLBACK_TEXT: String = "You already own this weapon. If you select it, " + \
		"you will gain %d XP instead."
const DAMAGE_TEXT: String = "Base damage: %d"
const COOLDOWN_TEXT: String = "Cooldown: %0.2f sec"

var weapon_reward: WeaponReward

#region onready variables
@onready var name_label: Label = %WeaponNameLabel
@onready var icon: TextureRect = %WeaponIcon
@onready var description_label: Label = %WeaponDescriptionLabel
@onready var damage_label: Label = %DamageLabel
@onready var cooldown_label: Label = %CooldownLabel
@onready var fallback_label: Label = %FallbackLabel
@onready var select_button: Button = %SelectButton
#endregion


func _ready() -> void:
	if not weapon_reward:
		return
	load_weapon_reward(weapon_reward)
	if Game.is_weapon_unlocked(weapon_reward.weapon_data):
		show_fallback()


func load_weapon_reward(reward: WeaponReward) -> void:
	var weapon_data: WeaponData = reward.weapon_data
	name_label.text = weapon_data.name
	icon.texture = weapon_data.icon
	description_label.text = weapon_data.description
	var rarity_color: Color = Weapon.RARITY_COLORS[weapon_data.rarity]
	name_label.add_theme_color_override("font_color", rarity_color)
	get_theme_stylebox("panel").bg_color = Color(rarity_color, 0.1)
	damage_label.text = DAMAGE_TEXT % weapon_data.base_damage
	cooldown_label.text = COOLDOWN_TEXT % weapon_data.base_cooldown


func show_fallback() -> void:
	fallback_label.text = FALLBACK_TEXT % weapon_reward.fallback_xp
	fallback_label.show()


func _on_select_button_pressed() -> void:
	selected.emit()


func _on_enable_timer_timeout() -> void:
	select_button.disabled = false
	select_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
