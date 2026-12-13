class_name WeaponContainer
extends HBoxContainer

var weapon: Weapon

@onready var icon_rect: TextureRect = %IconRect
@onready var icon_rarity_border: Panel = %IconRarityBorder
@onready var name_label: Label = %NameLabel
@onready var equipped_label: Label = %EquippedLabel
@onready var salvage_button: Button = %SalvageButton


func _ready() -> void:
	if not is_instance_valid(weapon):
		return
	load_weapon(weapon)
	salvage_button.pressed.connect(
		SignalBus.pressed_salvage_weapon.emit.bind(weapon)
	)
	weapon.salvage_value_changed.connect(_update_salvage_value_button)
	weapon.salvaged.connect(queue_free)
	SignalBus.salvaged_weapon.connect(_check_unlocked_weapon_amount.unbind(1))
	SignalBus.unlocked_weapon.connect(_check_unlocked_weapon_amount.unbind(1))
	SignalBus.player_equipped_weapon.connect(_on_plr_equipped_weapon)
	SignalBus.player_dropped_weapon.connect(_on_plr_dropped_weapon)
	_check_unlocked_weapon_amount.call_deferred()


func load_weapon(wp: Weapon) -> void:
	var wp_data: WeaponData = wp.weapon_data
	icon_rect.texture = wp_data.icon
	name_label.text = wp_data.name
	var rarity_color: Color = RarityManager.RARITY_COLORS[wp_data.rarity]
	name_label.add_theme_color_override("font_color", rarity_color)
	icon_rarity_border.get_theme_stylebox("panel").border_color = rarity_color
	_update_salvage_value_button(wp.salvage_value)


func _update_salvage_value_button(new_value: int) -> void:
	salvage_button.text = "Salvage for %d XP" % new_value


func _check_unlocked_weapon_amount() -> void:
	if len(Game.unlocked_weapons) > 1:
		salvage_button.disabled = false
		salvage_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	else:
		salvage_button.disabled = true
		salvage_button.mouse_default_cursor_shape = Control.CURSOR_ARROW


func _on_plr_equipped_weapon(wpn: Weapon) -> void:
	if wpn == weapon:
		equipped_label.show()
	else:
		equipped_label.hide()


func _on_plr_dropped_weapon(wpn: Weapon) -> void:
	if wpn == weapon:
		equipped_label.hide()
