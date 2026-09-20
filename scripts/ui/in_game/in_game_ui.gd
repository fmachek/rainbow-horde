extends Control

const LEVEL_UP_LABEL_SCENE: PackedScene = preload(
	"res://scenes/ui/in_game/level_up_label.tscn"
)
const LEVEL_UP_TWEEN_TRAVEL := Vector2(0.0, -50.0)
const LEVEL_UP_TWEEN_DURATION: float = 2.0


func _ready() -> void:
	SignalBus.player_level_changed.connect(
		(func(): _spawn_level_up_label("Level up!")).unbind(1)
	)
	SignalBus.player_gained_xp.connect(
		func(amount: int): _spawn_level_up_label("+%d XP" % amount)
	)


func _spawn_level_up_label(text: String) -> void:
	var label: Label = LEVEL_UP_LABEL_SCENE.instantiate()
	label.text = text
	label.global_position = %XPBar.global_position + (%XPBar.size / 2) + \
			 Vector2(randf_range(-75.0, 75.0), randf_range(-25.0, 0.0))
	add_child(label)
	var pos_tween: Tween = label.create_tween()
	var final_pos: Vector2 = label.global_position + LEVEL_UP_TWEEN_TRAVEL
	pos_tween.tween_property(label, "global_position", final_pos, LEVEL_UP_TWEEN_DURATION)
	var alpha_tween: Tween = label.create_tween()
	var final_alpha: float = 0.0
	alpha_tween.tween_property(label, "modulate:a", final_alpha, LEVEL_UP_TWEEN_DURATION)
	alpha_tween.tween_callback(label.queue_free)
