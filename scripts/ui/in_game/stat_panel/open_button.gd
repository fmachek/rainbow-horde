extends DefaultButton


func _on_stat_panel_opened() -> void:
	text = "Hide stats"


func _on_stat_panel_closed() -> void:
	text = "View stats"
	set_pressed_no_signal(false)
