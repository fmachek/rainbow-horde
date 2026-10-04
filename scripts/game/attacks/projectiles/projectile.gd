class_name Projectile
extends Node2D

#region signals
signal size_changed(new_size: Vector2)
signal speed_changed(new_speed: float)
signal direction_changed(new_direction: Vector2)
signal damage_changed(new_damage: int)
signal crit_chance_changed(new_chance: int)
signal hit_character(character: Character)
signal hit_tile_map(tile_map: TileMap)
signal became_active()
signal became_inactive()
signal exploded()
signal _current_collisions_changed(new_amount: int)
#endregion

#region variables
@export var size: Vector2 = Vector2(24, 10): set = set_size

var is_active: bool = true: set = set_active
var team: Character.Team = Character.Team.ENEMY
var attack_color := ColorArea.AttackColor.NONE
var speed: float = 1000.0: set = set_speed
var damage: int = 20.0: set = set_damage
var damage_multiplier: float = 1.0
var crit_chance: int = 5: set = set_crit_chance
var direction: Vector2 = Vector2(0, 1): set = set_direction
var max_collisions: int = 1

var _current_collisions: int = 0: set = _set_current_collisions
var _can_deal_damage: bool = true
var _characters_hit: Array[Character]
#endregion

@onready var _sprite: Sprite2D = get_node("Sprite2D")
@onready var _shape_cast: ShapeCast2D = get_node("ShapeCast2D")


func _ready() -> void:
	size_changed.connect(_update_shape)
	direction_changed.connect(func(dir: Vector2): look_at(global_position + dir))
	exploded.connect(disable_shape_cast)
	_current_collisions_changed.connect(_on_current_collisions_changed)
	_update_shape(size)
	look_at(global_position + direction)
	_sprite.modulate = ColorArea.SPRITE_COLORS[attack_color]


func _physics_process(delta: float) -> void:
	if is_active:
		var target_pos: Vector2 = position + direction * speed * delta
		_shape_cast.target_position = _shape_cast.to_local(target_pos)
		_shape_cast.force_shapecast_update()
		if _shape_cast.is_colliding():
			var collider = _shape_cast.get_collider(0)
			if collider is Character:
				var handled: bool = _handle_character_hit(collider)
				if handled:
					return
			elif collider is TileMapLayer:
				_handle_tile_map_hit(collider)
				return
		position = target_pos


func deal_damage(character: Character) -> void:
	if not is_active:
		return
	if not _can_deal_damage:
		return
	var final_damage: int = damage * damage_multiplier
	character.take_damage(final_damage, crit_chance)


func explode() -> void:
	if not is_active:
		return
	is_active = false
	_can_deal_damage = false
	exploded.emit()
	
	# For now, queue free - might be deleted later
	queue_free()


func disable_shape_cast() -> void:
	if not is_instance_valid(_shape_cast):
		return
	_shape_cast.enabled = false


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
	if not is_instance_valid(_shape_cast):
		return
	if not _shape_cast.shape:
		return
	if not _shape_cast.shape is RectangleShape2D:
		_shape_cast.shape = RectangleShape2D.new()
	var shape: RectangleShape2D = _shape_cast.shape
	shape.size = new_shape_size


func _on_body_entered(body: Node2D) -> void:
	if not is_active:
		return
	if body is Character:
		if not body.is_dead:
			_handle_character_hit(body)
	elif body is TileMapLayer:
		_handle_tile_map_hit(body)


func _handle_character_hit(character: Character) -> bool:
	if not is_active:
		return false
	if team == character.team:
		return false
	if _current_collisions == max_collisions:
		return false
	if character in _characters_hit:
		return false
	if character is Enemy:
		if attack_color != character.receiving_attack_color:
			return false
	_characters_hit.append(character)
	hit_character.emit(character)
	_current_collisions += 1
	return true


func _handle_tile_map_hit(tile_map: TileMapLayer) -> void:
	if not is_active:
		return
	hit_tile_map.emit(tile_map)


func _on_current_collisions_changed(new_amount: float) -> void:
	if new_amount >= max_collisions:
		_can_deal_damage = false
		explode.call_deferred()
