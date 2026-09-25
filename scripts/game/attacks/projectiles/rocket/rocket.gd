class_name Rocket
extends Projectile

var explosion_effect_scene: PackedScene = preload("uid://bcu8v4yodummi")

var explosion_radius: float = 75.0

@onready var explosion_area: Area2D = get_node("ExplosionArea")


func _ready() -> void:
	super()
	hit_tile_map.connect(explode.unbind(1))
	exploded.connect(_trigger_aoe_explosion)
	exploded.connect(_spawn_explosion_effect)
	explosion_area.get_node("CollisionShape2D").shape.radius = explosion_radius


func _trigger_aoe_explosion() -> void:
	var bodies: Array[Node2D] = explosion_area.get_overlapping_bodies()
	for body: Node2D in bodies:
		if body is not Character:
			continue
		var character: Character = body
		if team == character.team:
			continue
		if character is Enemy:
			if attack_color != character.receiving_attack_color:
				continue
		character.take_damage(damage, crit_chance)


func _spawn_explosion_effect() -> void:
	var effect: ExplosionEffect = explosion_effect_scene.instantiate()
	effect.radius = explosion_radius
	effect.color = ColorArea.SPRITE_COLORS[attack_color]
	effect.global_position = global_position
	get_parent().add_child(effect)
