class_name Weapon
extends Node2D

#region signals
signal cooldown_started(duration: float)
signal cooldown_ended()
signal fired()
signal aim_direction_changed(new_direction: Vector2)
signal attack_color_changed(new_color: AttackColor)
signal mouse_pressed()
signal holder_changed(old_holder: Character, new_holder: Character)
signal paused_cooldown()
signal resumed_cooldown()
signal salvage_value_changed(new_value: int)
signal salvaged()
#endregion

#region constants
const Rarity = RarityManager.Rarity
const AttackColor = ColorArea.AttackColor
const DEFAULT_AIM_DIRECTION: Vector2 = Vector2(1, 0)
const MOUSE_HOVER_MODULATE: Color = Color(0.5, 0.5, 0.5, 1.0)
const NORMAL_MODULATE: Color = Color(1.0, 1.0, 1.0, 1.0)
const OUTSIDE_RANGE_MODULATE: Color = Color(0.844, 0.384, 0.311, 1.0)

const WEAPON_SCENE_UIDS: Dictionary[String, String] = {
	"Pistol": "uid://cvcvav5ijhmv0",
	"Rifle": "uid://rtdqfgrxepvw",
	"Shotgun": "uid://cwo4su5koaldv",
	"Rocket Launcher": "uid://ole6sglvmt68",
	"Machine Gun": "uid://c7681mhm3bcum",
	"Flamethrower": "uid://otcylbmbfw58"
}

const WEAPON_DATA: Dictionary[String, WeaponData] = {
	"Pistol": preload("res://resources/weapon_data/gun_data/pistol.tres"),
	"Rifle": preload("res://resources/weapon_data/gun_data/rifle.tres"),
	"Shotgun": preload("res://resources/weapon_data/gun_data/shotgun.tres"),
	"Rocket Launcher": preload("res://resources/weapon_data/gun_data/rocket_launcher.tres"),
	"Machine Gun": preload("res://resources/weapon_data/gun_data/machine_gun.tres"),
	"Flamethrower": preload("res://resources/weapon_data/gun_data/flamethrower.tres")
}

const WEAPON_REWARDS: Dictionary[String, WeaponReward] = {
	"Pistol": preload("res://resources/rewards/weapon_rewards/pistol_reward.tres"),
	"Rifle": preload("res://resources/rewards/weapon_rewards/rifle_reward.tres"),
	"Shotgun": preload("res://resources/rewards/weapon_rewards/shotgun_reward.tres"),
	"Rocket Launcher": preload("res://resources/rewards/weapon_rewards/rocket_launcher_reward.tres"),
	"Machine Gun": preload("res://resources/rewards/weapon_rewards/machine_gun_reward.tres"),
	"Flamethrower": preload("res://resources/rewards/weapon_rewards/flamethrower_reward.tres")
}

const BASE_RARITY_SALVAGE_VALUES: Dictionary[Rarity, int] = {
	Rarity.COMMON: 50,
	Rarity.UNCOMMON: 100,
	Rarity.RARE: 150,
	Rarity.EPIC: 200
}
#endregion

@export var weapon_data: WeaponData
@export var holder: Character: set = set_holder

# These stats are loaded from the weapon data.
# These can be modified directly while keeping the base data the same.
# The base weapon data should not change.
# In other words: weapon data is original weapon data, these variables are
# the ones actually used, as they can be modified.
var cooldown: float
var base_damage: int

var bonus_red_damage: int = 0
var bonus_blue_damage: int = 0
var bonus_green_damage: int = 0
var bonus_yellow_damage: int = 0

var crit_chance: int = 5

var aim_direction: Vector2 = DEFAULT_AIM_DIRECTION: set = set_aim_direction
var attack_color: AttackColor = AttackColor.NONE: set = set_attack_color
var team: Character.Team = Character.Team.PLAYER

var is_on_cooldown: bool = false

var salvage_value: int = 0: set = set_salvage_value

var _mouse_hovering: bool = false
var _player_within_range: bool = false
var _is_firing: bool = false
var _was_salvaged: bool = false

#region onready variables
@onready var modifiers: Node = get_node("Modifiers")
@onready var body: Node2D = get_node("Body")
@onready var sprite: Sprite2D = body.get_node("Sprite2D")
@onready var cooldown_timer: Timer = get_node("CooldownTimer")
@onready var pick_up_area: Area2D = get_node("PickUpArea")
@onready var pick_up_range_area: Area2D = get_node("PickUpRangeArea")
@onready var name_label: Label = get_node("NameLabel")
#endregion


func _ready() -> void:
	cooldown_started.connect(_on_cooldown_started)
	holder_changed.connect((func(): body.modulate = NORMAL_MODULATE).unbind(2))
	holder_changed.connect(name_label.hide.unbind(2))
	mouse_pressed.connect(SignalBus.weapon_pick_up_pressed.emit.bind(self))
	salvaged.connect(SignalBus.salvaged_weapon.emit.bind(self))
	fired.connect(start_cooldown)
	holder_changed.connect(_on_holder_changed)
	cooldown = weapon_data.base_cooldown
	base_damage = weapon_data.base_damage
	cooldown_timer.wait_time = cooldown
	name_label.text = weapon_data.name
	name_label.add_theme_color_override(
		"font_color",
		RarityManager.RARITY_COLORS[weapon_data.rarity]
	)
	salvage_value = BASE_RARITY_SALVAGE_VALUES[weapon_data.rarity]


func fire() -> bool:
	if is_on_cooldown or _is_firing:
		return false
	_is_firing = true
	await _perform_action()
	_is_firing = false
	fired.emit()
	return true


func start_cooldown() -> void:
	is_on_cooldown = true
	cooldown_started.emit(cooldown)


func end_cooldown() -> void:
	is_on_cooldown = false
	cooldown_ended.emit()


func apply_modifier(modifier: WeaponModifier) -> void:
	modifiers.add_child(modifier)
	modifier.apply(self)


func turn_to(direction: Vector2) -> void:
	body.look_at(global_position + direction)


func aim_at(target_pos: Vector2) -> void:
	aim_direction = body.global_position.direction_to(target_pos)
	turn_to(aim_direction)


func salvage() -> bool:
	if _was_salvaged:
		return false
	_was_salvaged = true
	salvaged.emit()
	queue_free()
	return true


func get_current_cooldown() -> float:
	return cooldown_timer.time_left


func get_current_color_bonus_damage() -> int:
	if attack_color == AttackColor.RED:
		return bonus_red_damage
	elif attack_color == AttackColor.GREEN:
		return bonus_green_damage
	elif attack_color == AttackColor.BLUE:
		return bonus_blue_damage
	elif attack_color == AttackColor.YELLOW:
		return bonus_yellow_damage
	return 0


#region setters
func set_aim_direction(new_direction: Vector2) -> void:
	if new_direction == Vector2.ZERO:
		new_direction = DEFAULT_AIM_DIRECTION
	aim_direction = new_direction
	aim_direction_changed.emit(new_direction)


func set_attack_color(new_color: AttackColor) -> void:
	if attack_color == new_color:
		return
	attack_color = new_color
	attack_color_changed.emit(new_color)


func set_holder(new_holder: Character) -> void:
	if holder == new_holder:
		return
	var old_holder = holder
	holder = new_holder
	holder_changed.emit(old_holder, new_holder)


func set_salvage_value(new_value: int) -> void:
	if salvage_value == new_value:
		return
	if new_value < 0:
		return
	salvage_value = new_value
	salvage_value_changed.emit(new_value)
#endregion


# Should be overridden by specific weapons.
func _perform_action() -> void:
	pass


func _on_cooldown_timer_timeout() -> void:
	end_cooldown()


func _on_cooldown_started(cd: float) -> void:
	cooldown_timer.start(cd)


func _on_holder_changed(_old: Character, new: Character) -> void:
	if new == null:
		if is_on_cooldown and not cooldown_timer.paused:
			cooldown_timer.paused = true
			paused_cooldown.emit()
	elif new != null and is_on_cooldown:
		if cooldown_timer.paused:
			cooldown_timer.paused = false
			resumed_cooldown.emit()


#region pickup methods
func _on_pick_up_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if _player_within_range:
				mouse_pressed.emit()


func _on_pick_up_area_mouse_entered() -> void:
	_mouse_hovering = true
	if _player_within_range:
		_highlight()
	else:
		_highlight_outside_range()


func _on_pick_up_area_mouse_exited() -> void:
	_mouse_hovering = false
	_hide_highlight()


func _highlight() -> void:
	if not is_instance_valid(holder):
		body.modulate = MOUSE_HOVER_MODULATE
		name_label.show()


func _hide_highlight() -> void:
	if not is_instance_valid(holder):
		body.modulate = NORMAL_MODULATE
		name_label.hide()


func _highlight_outside_range() -> void:
	if not is_instance_valid(holder):
		body.modulate = OUTSIDE_RANGE_MODULATE
		name_label.show()


func _on_pick_up_range_area_body_exited(body: Node2D) -> void:
	if body is PlayerCharacter:
		_player_within_range = false
		if _mouse_hovering:
			_highlight_outside_range()
		else:
			_hide_highlight()


func _on_pick_up_range_area_body_entered(body: Node2D) -> void:
	if body is PlayerCharacter:
		_player_within_range = true
		if _mouse_hovering:
			_highlight()
#endregion
