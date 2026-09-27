class_name ProjectileDoTListener
extends ProjectileListener

@export var dot_scene: PackedScene


func start_listening(projectile: Projectile) -> void:
	projectile.hit_character.connect(apply_dot)


func apply_dot(character: Character) -> void:
	var dot: DamageOverTimeEffect = dot_scene.instantiate()
	dot.crit_chance = projectile.crit_chance
	dot.damage_multiplier = projectile.damage_multiplier
	character.apply_dot(dot)
