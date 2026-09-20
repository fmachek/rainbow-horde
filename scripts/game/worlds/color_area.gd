class_name ColorArea
extends Area2D

enum AttackColor {
	RED,
	GREEN,
	BLUE,
	YELLOW,
	NONE
}

const SPRITE_ALPHA: float = 0.125

const SPRITE_COLORS: Dictionary[AttackColor, Color] = {
	AttackColor.RED: Color.RED,
	AttackColor.GREEN: Color.GREEN,
	AttackColor.BLUE: Color.BLUE,
	AttackColor.YELLOW: Color.YELLOW,
	AttackColor.NONE: Color.WHITE
}

@export var color: AttackColor = AttackColor.RED

@onready var sprite: Sprite2D = get_node("Sprite2D")


func _ready() -> void:
	sprite.modulate.a = SPRITE_ALPHA
	sprite.self_modulate = SPRITE_COLORS[color]
