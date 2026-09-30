class_name DoTParticles
extends CPUParticles2D

var dot: DamageOverTimeEffect


func _ready() -> void:
	if not is_instance_valid(dot):
		queue_free()
	dot.ended.connect(func(): emitting = false)


func _on_finished() -> void:
	queue_free()
