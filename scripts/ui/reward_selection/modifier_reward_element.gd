class_name ModifierRewardElement
extends PanelContainer

signal selected(is_fallback: bool)

var modifier_reward: ModifierReward

@onready var modifier_name_label: Label = %ModifierNameLabel
@onready var weapon_name_label: Label = %WeaponNameLabel
@onready var weapon_icon: TextureRect = %WeaponIcon
@onready var rarity_border: Panel = %IconRarityBorder
@onready var description_label: Label = %DescriptionLabel
@onready var stat_mod_label: Label = %StatModLabel
@onready var unique_label: Label = %UniqueLabel
@onready var select_button: Button = %SelectButton
@onready var salvage_button: Button = %SalvageButton


func _ready() -> void:
	if not modifier_reward:
		return
	load_modifier_reward(modifier_reward)
	salvage_button.text = "Salvage for %d XP" % modifier_reward.fallback_xp


func load_modifier_reward(reward: ModifierReward) -> void:
	var modifier_data: WeaponModifierData = reward.modifier_data
	modifier_name_label.text = modifier_data.modifier_name
	var weapon_data: WeaponData = modifier_data.target_weapon_data
	weapon_name_label.text = "Modifier for " + weapon_data.name
	weapon_icon.texture = weapon_data.icon
	var reward_rarity_color: Color = RarityManager.RARITY_COLORS[reward.rarity]
	var weapon_rarity_color: Color = RarityManager.RARITY_COLORS[weapon_data.rarity]
	rarity_border.get_theme_stylebox("panel").border_color = weapon_rarity_color
	modifier_name_label.add_theme_color_override("font_color", reward_rarity_color)
	get_theme_stylebox("panel").bg_color = Color(reward_rarity_color, 0.1)
	for target_var: String in modifier_data.variable_modifications.keys():
		var mod: float = modifier_data.variable_modifications[target_var]
		if mod > 0:
			stat_mod_label.text += "+"
		stat_mod_label.text += str(mod) + " " + get_variable_name(target_var) + "\n"
	if stat_mod_label.text.ends_with("\n"):
		stat_mod_label.text = stat_mod_label.text.erase(len(stat_mod_label.text) - 1)
	if modifier_data.is_unique:
		unique_label.show()
	if not modifier_data.description.is_empty():
		description_label.text = modifier_data.description
		description_label.show()
	if modifier_data.variable_modifications.is_empty():
		stat_mod_label.hide()


func get_variable_name(target_var: String) -> String:
	var words: PackedStringArray = target_var.split("_")
	var output: String = ""
	for i in range(len(words)):
		var word: String = words[i]
		if i == 0:
			word = word.capitalize()
		output += word + " "
	return output.strip_edges()


func _on_select_button_pressed() -> void:
	selected.emit(false)


func _on_salvage_button_pressed() -> void:
	selected.emit(true)


func enable_buttons() -> void:
	select_button.disabled = false
	select_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	salvage_button.disabled = false
	salvage_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
