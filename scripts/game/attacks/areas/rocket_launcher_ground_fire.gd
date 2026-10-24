class_name RocketLauncherGroundFire
extends DamageArea

@onready var particles: CPUParticles2D = $FireParticles


func _ready() -> void:
	super()
	particles.emission_sphere_radius = radius
	particles.color = Color(ColorArea.SPRITE_COLORS[color], 0.4)
