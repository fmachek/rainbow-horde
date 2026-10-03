class_name MainMenu
extends Control

@onready var start_button: Button = %StartButton
@onready var exit_button: Button = %ExitButton
@onready var version_label: Label = %VersionLabel
@onready var pre_release_label: Label = %PreReleaseLabel


func _ready() -> void:
	start_button.pressed.connect(SignalBus.pressed_start_game.emit)
	exit_button.pressed.connect(SignalBus.pressed_exit_game.emit)
	update_version_label()


func update_version_label() -> void:
	var version: String = ProjectSettings.get_setting("application/config/version")
	if version == null or version.is_empty():
		pre_release_label.queue_free()
		version_label.queue_free()
		return
	var version_text: String = "v%s" % version
	version_label.text = version_text
	
	if version.begins_with("0"):
		pre_release_label.show()
	else:
		pre_release_label.queue_free()
