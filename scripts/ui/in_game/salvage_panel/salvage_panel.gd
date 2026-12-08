extends PanelContainer

signal opened()
signal closed()

var weapon_container_scene: PackedScene = preload("uid://dt52y8a0u8tfc")

@onready var weapon_list: VBoxContainer = %WeaponList


func _ready() -> void:
	SignalBus.player_character_ready.connect(_on_plr_ready.call_deferred)
	SignalBus.unlocked_weapon.connect(load_weapon)


func load_weapon(weapon: Weapon) -> WeaponContainer:
	var container: WeaponContainer = weapon_container_scene.instantiate()
	container.weapon = weapon
	weapon_list.add_child(container)
	return container


func open() -> void:
	show()
	opened.emit()


func close() -> void:
	hide()
	closed.emit()


func _on_plr_ready(plr: PlayerCharacter) -> void:
	if is_instance_valid(plr.weapon):
		var container: WeaponContainer = load_weapon(plr.weapon)
		container.equipped_label.show()


func _on_close_button_pressed() -> void:
	close()


func _on_open_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		open()
	else:
		close()
