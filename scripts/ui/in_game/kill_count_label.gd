class_name KillCountLabel
extends Label


func _ready() -> void:
	SignalBus.kill_count_changed.connect(_on_kill_count_changed)


func _on_kill_count_changed(new_kill_count: int) -> void:
	text = str(new_kill_count)
