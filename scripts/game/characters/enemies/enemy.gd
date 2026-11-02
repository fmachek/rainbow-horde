class_name Enemy
extends Character

signal target_changed(new_target: Character)
signal lost_target()

const AttackColor = ColorArea.AttackColor

@export var receiving_attack_color: AttackColor
@export var heal_pickup_drop_chance: float = 10.0

var target: Character: set = set_target

var heal_pickup_scene: PackedScene = preload("uid://o35uw6lj6k1s")

@onready var detection_area: Area2D = get_node("CharacterDetectionArea")
@onready var nav_agent: NavigationAgent2D = get_node("NavigationAgent2D")


func _ready() -> void:
	# Enemies are always on the enemy team
	# Changing it before super() so that the health bar can change
	# accordingly.
	team = Team.ENEMY
	super()
	target_changed.connect(_connect_target_signals)
	target_changed.connect(_check_target_existence)
	lost_target.connect(_stop_following_target)
	died.connect(_roll_for_heal_pickup)
	
	nav_agent.max_speed = movement_speed
	sprite.modulate = ColorArea.SPRITE_COLORS[receiving_attack_color]


func _physics_process(_delta: float) -> void:
	if is_instance_valid(target):
		nav_agent.target_position = target.global_position
		if nav_agent.is_navigation_finished():
			return
		var next_pos: Vector2 = nav_agent.get_next_path_position()
		var direction: Vector2 = global_position.direction_to(next_pos)
		var unsafe_velocity: Vector2 = direction * movement_speed
		nav_agent.velocity = unsafe_velocity
		# Now the nav agent will calculate a new safe velocity


func _scale_stats(new_level: int) -> void:
	var health_mult: float = Game.difficulty.enemy_health_multiplier
	health.maximum = (base_max_health + (base_max_health / 4) * pow(1.15, (new_level - 1))) * health_mult
	health.current = health.maximum
	var damage_mult: float = Game.difficulty.enemy_damage_multiplier
	damage.value = (base_damage + (base_damage / 4) * pow(1.05, (new_level - 1))) * damage_mult
	var speed_mult: float = Game.difficulty.enemy_speed_multiplier
	movement_speed *= speed_mult


func set_target(new_target: Character) -> void:
	if target == new_target:
		return
	target = new_target
	target_changed.emit(new_target)


func _connect_target_signals(new_target: Character) -> void:
	if is_instance_valid(new_target):
		new_target.died.connect(_find_new_target)


func _find_new_target() -> void:
	var bodies: Array[Node2D] = detection_area.get_overlapping_bodies()
	var closest_target: Character = null
	var shortest_distance: float = INT32_MAX
	for body: Node2D in bodies:
		if body is Character:
			if target:
				if body == target: # We don't want the current target
					continue
			if body.team != team:
				var distance: float = global_position.distance_to(body.global_position)
				if distance < shortest_distance:
					shortest_distance = distance
					closest_target = body
	target = closest_target


func _check_target_existence(new_target: Character) -> void:
	if not is_instance_valid(new_target):
		lost_target.emit()


func _stop_following_target() -> void:
	nav_agent.target_position = global_position
	nav_agent.velocity = Vector2.ZERO


func _on_character_detection_area_body_entered(body: Node2D) -> void:
	if body is not Character:
		return
	var character: Character = body
	if character.team == team:
		return
	target = character


func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
	move_and_slide()


func _roll_for_heal_pickup() -> void:
	var rand: float = randf_range(0.0, 100.0)
	if rand < heal_pickup_drop_chance:
		_drop_heal_pickup.call_deferred()


func _drop_heal_pickup() -> void:
	var pickup: Node2D = heal_pickup_scene.instantiate()
	pickup.global_position = global_position
	get_parent().add_child(pickup)
