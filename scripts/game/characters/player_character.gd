class_name PlayerCharacter
extends Character

signal attack_color_changed(new_color: AttackColor)
signal equipped_weapon(new_weapon: Weapon)
signal dropped_weapon(drop: Weapon)

const AttackColor = ColorArea.AttackColor

var attack_color := AttackColor.NONE: set = set_attack_color

var _is_holding_shoot_input: bool = false

@onready var color_detection_area: Area2D = get_node("ColorDetectionArea")
@onready var color_particles: CPUParticles2D = get_node("ColorParticles")
@onready var color_sprite: Sprite2D = get_node("ColorSprite")
@onready var hand: Node2D = get_node("Hand")
@onready var weapon: Weapon = hand.get_node("Pistol")


func _ready() -> void:
	super()
	SignalBus.weapon_pick_up_pressed.connect(_on_weapon_pick_up_pressed)
	level_changed.connect(SignalBus.player_level_changed.emit)
	level.current_xp_changed.connect(SignalBus.player_current_xp_changed.emit)
	level.required_xp_changed.connect(SignalBus.player_required_xp_changed.emit)
	level.gained_xp.connect(SignalBus.player_gained_xp.emit)
	died.connect(SignalBus.player_died.emit)
	critical_chance_changed.connect(_update_weapon_crit_chance)
	attack_color_changed.connect(_update_weapon_attack_color)
	attack_color_changed.connect(_update_color_particles)
	attack_color_changed.connect(_update_color_sprite)
	_update_weapon_crit_chance(crit_chance.value)
	SignalBus.player_character_ready.emit(self)


func _physics_process(_delta: float):
	_update_weapon_direction()
	get_input()
	move_and_slide()
	if _is_holding_shoot_input:
		if not Input.is_action_pressed("shoot"):
			_is_holding_shoot_input = false
			return
		if is_instance_valid(weapon):
			_update_weapon_direction()
			weapon.fire()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.is_action_pressed("shoot") and not _is_holding_shoot_input and weapon:
			_is_holding_shoot_input = true
			if is_instance_valid(weapon):
				_update_weapon_direction()
				weapon.fire()
		elif event.is_action_released("shoot") and _is_holding_shoot_input:
			_is_holding_shoot_input = false
		elif event.is_action_pressed("drop_weapon"):
			drop_weapon()


func get_input() -> void:
	var input_direction = Input.get_vector("left", "right", "up", "down")
	velocity = input_direction * movement_speed


func equip_weapon(new_weapon: Weapon) -> void:
	if weapon:
		return
	if weapon == new_weapon: # Weapon is already equipped
		return
	if new_weapon.get_parent():
		new_weapon.reparent.call_deferred(hand)
	else:
		hand.add_child(new_weapon)
	new_weapon.global_position = hand.global_position
	new_weapon.holder = self
	new_weapon.attack_color = attack_color
	weapon = new_weapon
	equipped_weapon.emit(new_weapon)


func drop_weapon() -> void:
	if not is_instance_valid(weapon):
		return
	hand.remove_child(weapon)
	weapon.holder = null
	weapon.global_position = hand.global_position
	var old_weapon: Weapon = weapon
	weapon = null
	dropped_weapon.emit(old_weapon)


func set_attack_color(new_color: AttackColor) -> void:
	attack_color = new_color
	attack_color_changed.emit(new_color)


func _update_color_particles(new_attack_color: AttackColor) -> void:
	if new_attack_color == AttackColor.NONE:
		color_particles.color = Color.TRANSPARENT
		color_particles.emitting = false
		return
	var particle_color: Color = ColorArea.SPRITE_COLORS[new_attack_color]
	color_particles.color = particle_color
	color_particles.emitting = true


func _update_color_sprite(new_attack_color: AttackColor) -> void:
	if new_attack_color == AttackColor.NONE:
		color_sprite.modulate = Color.TRANSPARENT
		return
	var color: Color = ColorArea.SPRITE_COLORS[new_attack_color]
	color_sprite.modulate = color


func _update_weapon_direction() -> void:
	if is_instance_valid(weapon):
		weapon.aim_at(get_global_mouse_position())


func _update_weapon_attack_color(new_color: AttackColor) -> void:
	if is_instance_valid(weapon):
		weapon.attack_color = new_color


func _update_weapon_crit_chance(new_chance: int) -> void:
	if is_instance_valid(weapon):
		weapon.crit_chance = new_chance


func _on_color_detection_area_entered(area: Area2D) -> void:
	if not area is ColorArea:
		return
	var color_area: ColorArea = area
	attack_color = color_area.color


func _on_color_detection_area_exited(area: Area2D) -> void:
	if not area is ColorArea:
		return
	var color_area: ColorArea = area
	if color_area.color == attack_color:
		attack_color = AttackColor.NONE
		var areas: Array[Area2D] = color_detection_area.get_overlapping_areas()
		for overlapping_area: Area2D in areas:
			if overlapping_area is ColorArea:
				attack_color = overlapping_area.color


func _on_weapon_pick_up_pressed(pressed_weapon: Weapon) -> void:
	if pressed_weapon == weapon:
		return
	equip_weapon(pressed_weapon)
