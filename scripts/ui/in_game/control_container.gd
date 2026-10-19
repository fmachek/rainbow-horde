extends HBoxContainer

@onready var shoot_control: VBoxContainer = $ShootControl
@onready var drop_control: VBoxContainer = $DropControl
@onready var reload_control: VBoxContainer = $ReloadControl


func _ready() -> void:
	SignalBus.player_character_ready.connect(_on_plr_ready)


func _on_plr_ready(plr: PlayerCharacter) -> void:
	plr.equipped_weapon.connect(_on_plr_equipped_weapon)
	plr.dropped_weapon.connect(_on_plr_dropped_weapon.unbind(1))


func _on_plr_equipped_weapon(weapon: Weapon) -> void:
	shoot_control.show()
	drop_control.show()
	if weapon is Gun:
		if weapon.max_ammo > 0 and weapon.reload_time > 0.0:
			reload_control.show()
			return
	reload_control.hide()


func _on_plr_dropped_weapon() -> void:
	shoot_control.hide()
	drop_control.hide()
	reload_control.hide()
