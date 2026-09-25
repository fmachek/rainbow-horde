class_name RocketLauncher
extends Gun

@export var explosion_radius: float


func _ready() -> void:
	super()
	fired_projectile.connect(_change_rocket_explosion_radius)


func _change_rocket_explosion_radius(projectile: Projectile) -> void:
	if projectile is not Rocket:
		return
	var rocket: Rocket = projectile
	rocket.explosion_radius = explosion_radius
