class_name MainMenu
extends Control

@onready var start_button: Button = %StartButton
@onready var exit_button: Button = %ExitButton
@onready var version_label: Label = %VersionLabel


func _ready() -> void:
	start_button.pressed.connect(SignalBus.pressed_start_game.emit)
	exit_button.pressed.connect(SignalBus.pressed_exit_game.emit)
	update_version_label()


func update_version_label() -> void:
	var version: String = ProjectSettings.get_setting("application/config/version")
	if version == null or version.is_empty():
		print("Game doesn't have its version set. Hiding version label.")
		version_label.queue_free()
		return
	var version_text: String = "v%s" % version
	print("Game version is %s." % version_text)
	version_label.text = version_text
