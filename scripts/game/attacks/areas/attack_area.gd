@abstract class_name AttackArea
extends Node2D

signal radius_changed(new_radius: float)

const AttackColor = ColorArea.AttackColor
const Team = Character.Team

var team: Team = Team.ENEMY
var radius: float: set = set_radius
var color: AttackColor = AttackColor.NONE

@onready var area: Area2D = get_node("Area2D")
@onready var col_shape: CollisionShape2D = area.get_node("CollisionShape2D")


func _ready() -> void:
	radius_changed.connect(_update_shape)
	radius_changed.connect(queue_redraw)
	_update_shape(radius)


func _draw() -> void:
	draw_circle(
		Vector2.ZERO,
		radius,
		Color(ColorArea.SPRITE_COLORS[color], 0.2)
	)


func set_radius(new_radius: float) -> void:
	if radius == new_radius:
		return
	if new_radius <= 0.0:
		return
	radius = new_radius
	radius_changed.emit(new_radius)


func _update_shape(new_radius: float) -> void:
	if is_instance_valid(col_shape):
		col_shape.shape.radius = new_radius
