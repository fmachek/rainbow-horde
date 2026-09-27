class_name Projectile
extends Node2D
## Represents a projectile which travels in a direction.
##
## The projectile travels in a [member direction] at a certain [member speed].
## When a body enters the projectile's [Area2D], the [signal hit_character] or
## [signal hit_tile_map] signal is emitted, based on the type of body.[br][br]
## The class contains the [method deal_damage] method. However, nothing triggers
## it by default. The signals must be connected to it in specific projectile classes
## extending this one. This allows the specific projectiles to have different behavior.
## Perhaps not all projectiles should deal damage. The signals can also be connected to
## other methods, for example [method explode].[br][br]
## When creating a projectile, these properties should be set to ensure it behaves
## correctly: [member team], [member speed], [member damage], [member crit_chance],
## [member direction] and [member size].

#region signals
## Emitted when [member size] changes.
signal size_changed(new_size: Vector2)
## Emitted when [member speed] changes.
signal speed_changed(new_speed: float)
## Emitted when [member direction] changes.
signal direction_changed(new_direction: Vector2)
## Emitted when [member damage] changes.
signal damage_changed(new_damage: int)
## Emitted when [member crit_chance] changes.
signal crit_chance_changed(new_chance: int)
## Emitted when a [Character] collision is detected.
signal hit_character(character: Character)
## Emitted when a [TileMap] collision is detected.
signal hit_tile_map(tile_map: TileMap)
## Emitted when [member is_active] is set to [code]true[/code].
signal became_active()
## Emitted when [member is_active] is set to [code]false[/code].
signal became_inactive()
## Emitted when exploding.
signal exploded()
signal _current_collisions_changed(new_amount: int)
#endregion

#region variables
## Says if the projectile is active. If a projectile is inactive, it can no longer
## deal damage, travel etc.
var is_active: bool = true: set = set_active
## This variable should be set to a [enum Character.Team] based on which teams
## can be hit. For example, if the player fires a projectile, this variable should be
## set to [enum Character.Team.PLAYER]. In this case, all other teams could be hit.
var team: Character.Team = Character.Team.ENEMY
var attack_color := ColorArea.AttackColor.NONE
## Travel speed of the projectile, cannot be negative.
var speed: float = 1000.0: set = set_speed
## Damage dealt by the projectile, cannot be negative.
var damage: int = 20.0: set = set_damage
var damage_multiplier: float = 1.0
## Chance to deal critical damage, cannot be negative.
var crit_chance: int = 5: set = set_crit_chance
## Direction in which the projectile is traveling.
var direction: Vector2 = Vector2(0, 1): set = set_direction
## Size of the projectile. When it changes, the [CollisionShape2D] shape is
## updated to match it.
var size: Vector2 = Vector2(24, 10): set = set_size
## Amount of [Character] collisions the projectile can handle before exploding.
var max_collisions: int = 1

var _current_collisions: int = 0: set = _set_current_collisions
var _can_deal_damage: bool = true
var _characters_hit: Array[Character]
#endregion

@onready var _area: Area2D = get_node("Area2D")
@onready var _col_shape: CollisionShape2D = _area.get_node("CollisionShape2D")
@onready var _sprite: Sprite2D = get_node("Sprite2D")


func _ready() -> void:
	size_changed.connect(_update_shape)
	direction_changed.connect(func(dir: Vector2): look_at(global_position + dir))
	_area.body_entered.connect(_on_body_entered)
	exploded.connect(disable_area.call_deferred)
	_current_collisions_changed.connect(_on_current_collisions_changed)
	_update_shape(size)
	look_at(global_position + direction)
	_sprite.modulate = ColorArea.SPRITE_COLORS[attack_color]


func _physics_process(delta: float) -> void:
	if is_active:
		global_position += direction * speed * delta


## Deals damage to a [Character].
func deal_damage(character: Character) -> void:
	if not is_active:
		return
	if not _can_deal_damage:
		return
	var final_damage: int = damage * damage_multiplier
	character.take_damage(final_damage, crit_chance)


## Explodes, becoming inactive and emitting [signal exploded].
func explode() -> void:
	if not is_active:
		return
	is_active = false
	_can_deal_damage = false
	exploded.emit()
	
	# For now, queue free - might be deleted later
	queue_free()


## Makes the [Area2D] unmonitorable and stops it from monitoring.
func disable_area() -> void:
	if not is_instance_valid(_area):
		return
	_area.monitorable = false
	_area.monitoring = false


#region setters
func set_size(new_size: Vector2) -> void:
	if new_size.x <= 0 or new_size.y <= 0:
		return
	size = new_size
	size_changed.emit(new_size)


func set_speed(new_speed: float) -> void:
	if new_speed < 0:
		return
	speed = new_speed
	speed_changed.emit(new_speed)


func set_damage(new_damage: int) -> void:
	if new_damage < 0:
		return
	damage = new_damage
	damage_changed.emit(new_damage)


func set_crit_chance(new_chance: int) -> void:
	if new_chance < 0:
		return
	crit_chance = new_chance
	crit_chance_changed.emit(new_chance)


func set_direction(new_direction: Vector2) -> void:
	direction = new_direction
	direction_changed.emit(new_direction)


func set_active(value: bool) -> void:
	is_active = value
	if value:
		became_active.emit()
	else:
		became_inactive.emit()


func _set_current_collisions(new_amount: int) -> void:
	if new_amount < 0:
		return
	_current_collisions = new_amount
	_current_collisions_changed.emit(new_amount)
#endregion


func _update_shape(new_shape_size: Vector2) -> void:
	if not is_instance_valid(_col_shape):
		return
	if not _col_shape.shape:
		return
	if not _col_shape.shape is RectangleShape2D:
		_col_shape.shape = RectangleShape2D.new()
	var shape: RectangleShape2D = _col_shape.shape
	shape.size = new_shape_size


func _on_body_entered(body: Node2D) -> void:
	if not is_active:
		return
	if body is Character:
		if not body.is_dead:
			_handle_character_hit(body)
	elif body is TileMapLayer:
		_handle_tile_map_hit(body)


func _handle_character_hit(character: Character) -> void:
	if not is_active:
		return
	if team == character.team:
		return
	if _current_collisions == max_collisions:
		return
	if character in _characters_hit:
		return
	if character is Enemy:
		if attack_color != character.receiving_attack_color:
			return
	_characters_hit.append(character)
	hit_character.emit(character)
	_current_collisions += 1


func _handle_tile_map_hit(tile_map: TileMapLayer) -> void:
	if not is_active:
		return
	hit_tile_map.emit(tile_map)


func _on_current_collisions_changed(new_amount: float) -> void:
	if new_amount >= max_collisions:
		_can_deal_damage = false
		explode.call_deferred()
