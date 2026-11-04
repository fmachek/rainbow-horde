extends Node2D

const SPRITE_Y_MOVEMENT: float = 30.0
const SPRITE_MOVEMENT_DURATION: float = 1.0
const PICKUP_Y_MOVEMENT: float = -30.0
const PICKUP_TWEEN_DURATION: float = 0.2

@export var heal_percentage: int = 25

var _was_picked_up: bool = false
var _sprite_pos_tween: Tween

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	# Initial animation start - half constants
	_move_sprite(-SPRITE_Y_MOVEMENT / 2, SPRITE_MOVEMENT_DURATION / 2)


func heal_player(plr: PlayerCharacter) -> void:
	plr.heal((float(plr.health.maximum) / 100.0) * heal_percentage)


func _move_sprite(y_movement: float, duration: float) -> void:
	if _sprite_pos_tween:
		_sprite_pos_tween.kill()
	_sprite_pos_tween = sprite.create_tween()
	_sprite_pos_tween.set_ease(Tween.EASE_IN_OUT)
	_sprite_pos_tween.set_trans(Tween.TRANS_SINE)
	var target_pos: Vector2 = sprite.position + Vector2(0, y_movement)
	_sprite_pos_tween.tween_property(sprite, "position", target_pos, duration)
	if y_movement < 0:
		_sprite_pos_tween.tween_callback(
			_move_sprite.bind(SPRITE_Y_MOVEMENT, SPRITE_MOVEMENT_DURATION)
		)
	elif y_movement > 0:
		_sprite_pos_tween.tween_callback(
			_move_sprite.bind(-SPRITE_Y_MOVEMENT, SPRITE_MOVEMENT_DURATION)
		)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if _was_picked_up:
		return
	if not body is PlayerCharacter:
		return
	_was_picked_up = true
	heal_player(body)
	_play_pickup_tween()
	z_as_relative = false
	z_index = 11


func _play_pickup_tween() -> void:
	if _sprite_pos_tween:
		_sprite_pos_tween.kill()
	_sprite_pos_tween = sprite.create_tween()
	_sprite_pos_tween.tween_property(
		sprite,
		"position",
		sprite.position + Vector2(0, PICKUP_Y_MOVEMENT),
		PICKUP_TWEEN_DURATION
	)
	_sprite_pos_tween.tween_callback(queue_free)
	var _fade_tween: Tween = sprite.create_tween()
	_fade_tween.tween_property(sprite, "modulate:a", 0.0, PICKUP_TWEEN_DURATION)
