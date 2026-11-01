class_name WeaponContainer
extends HBoxContainer

var weapon: Weapon

@onready var icon_rect: TextureRect = %IconRect
@onready var name_label: Label = %NameLabel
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


func load_weapon(wp: Weapon) -> void:
	var wp_data: WeaponData = wp.weapon_data
	icon_rect.texture = wp_data.icon
	name_label.text = wp_data.name
	var rarity_color: Color = RarityManager.RARITY_COLORS[wp_data.rarity]
	name_label.add_theme_color_override("font_color", rarity_color)
	_update_salvage_value_button(wp.salvage_value)


func _update_salvage_value_button(new_value: int) -> void:
	salvage_button.text = "Salvage for %d XP" % new_value
