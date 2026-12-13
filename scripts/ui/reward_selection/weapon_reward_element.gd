class_name WeaponRewardElement
extends PanelContainer

signal selected(is_fallback: bool)

#region constants
const FALLBACK_TEXT: String = "You already own this weapon. You can only salvage " + \
		"it for %d XP."
const DAMAGE_TEXT: String = "Base damage: %d"
const COOLDOWN_TEXT: String = "Cooldown: %0.2f sec"
const BONUS_DAMAGE_TEXT: String = "Original base damage was %d." + \
		" %d damage was added based on your kill count."
#endregion

var weapon_reward: WeaponReward
var can_select: bool = true

#region onready variables
@onready var name_label: Label = %WeaponNameLabel
@onready var icon: TextureRect = %WeaponIcon
@onready var rarity_border: Panel = %IconRarityBorder
@onready var description_label: Label = %WeaponDescriptionLabel
@onready var damage_label: Label = %DamageLabel
@onready var cooldown_label: Label = %CooldownLabel
@onready var extra_stat_label: Label = %ExtraStatLabel
@onready var bonus_damage_label: Label = %BonusDamageLabel
@onready var fallback_label: Label = %FallbackLabel
@onready var select_button: Button = %SelectButton
@onready var salvage_button: Button = %SalvageButton
#endregion


func _ready() -> void:
	if not weapon_reward:
		return
	load_weapon_reward(weapon_reward)
	if Game.is_weapon_unlocked(weapon_reward.weapon_data):
		can_select = false
		show_fallback()
	salvage_button.text = "Salvage for %d XP" % weapon_reward.fallback_xp


func load_weapon_reward(reward: WeaponReward) -> void:
	var weapon_data: WeaponData = reward.weapon_data
	name_label.text = weapon_data.name
	icon.texture = weapon_data.icon
	description_label.text = weapon_data.description
	var rarity_color: Color = RarityManager.RARITY_COLORS[reward.rarity]
	name_label.add_theme_color_override("font_color", rarity_color)
	rarity_border.get_theme_stylebox("panel").border_color = rarity_color
	get_theme_stylebox("panel").bg_color = Color(rarity_color, 0.1)
	var damage_after_bonus: int = weapon_data.base_damage * reward.base_damage_multiplier
	damage_label.text = DAMAGE_TEXT % (damage_after_bonus)
	cooldown_label.text = COOLDOWN_TEXT % weapon_data.base_cooldown
	if reward.base_damage_multiplier != 1.0:
		var bonus_damage: int = damage_after_bonus - weapon_data.base_damage
		if bonus_damage > 0:
			bonus_damage_label.text = BONUS_DAMAGE_TEXT % [weapon_data.base_damage, bonus_damage]
			bonus_damage_label.show()
	if weapon_data is GunData:
		var proj_amount: int = weapon_data.projectile_amount
		var proj_string: String
		if proj_amount == 1:
			proj_string = "%d projectile per cast"
		else:
			proj_string = "%d projectiles per cast"
		extra_stat_label.text = proj_string % weapon_data.projectile_amount
		extra_stat_label.show()
		var max_ammo: int = weapon_data.max_ammo
		var reload_time: float = weapon_data.reload_time
		if max_ammo > 0 and reload_time > 0.0:
			extra_stat_label.text += ("\n%d max ammo" % max_ammo) + \
					"\n" + str(reload_time) + " sec reload"


func show_fallback() -> void:
	fallback_label.text = FALLBACK_TEXT % weapon_reward.fallback_xp
	fallback_label.show()


func _on_select_button_pressed() -> void:
	selected.emit(false)


func _on_salvage_button_pressed() -> void:
	selected.emit(true)


func _on_enable_timer_timeout() -> void:
	if can_select:
		select_button.disabled = false
		select_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	salvage_button.disabled = false
	salvage_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
