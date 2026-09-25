extends VBoxContainer

@onready var info_label: Label = get_node("InfoLabel")
@onready var fade_timer: Timer = get_node("FadeTimer")


func _ready() -> void:
	SignalBus.rush_started.connect(_on_rush_started)


func _on_rush_started(duration: float) -> void:
	info_label.text = "Enemies spawn faster for %d seconds!" % duration
	fade_timer.start()
	modulate.a = 1.0
	show()
	_tween_scale()


func _tween_scale() -> void:
	scale = Vector2(1.5, 1.5)
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ONE, 0.15)


func _on_fade_timer_timeout() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	tween.tween_callback(hide)
