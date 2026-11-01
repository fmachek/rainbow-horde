extends PanelContainer

signal opened()
signal closed()

var label_scene: PackedScene = preload("uid://bm6v5e4kjmna2")

@onready var stat_name_column: VBoxContainer = %StatNameColumn
@onready var stat_value_column: VBoxContainer = %StatValueColumn


func _ready() -> void:
	SignalBus.player_character_ready.connect(_on_player_character_ready)


func load_player_stat(stat: CharacterStat) -> void:
	var is_percentage_based: bool = stat.is_percentage_based
	var name_label := label_scene.instantiate()
	name_label.text = stat.stat_name
	stat_name_column.add_child(name_label)
	var value_label := label_scene.instantiate()
	update_stat_value_label(value_label, stat)
	stat.value_changed.connect(
		(func(): update_stat_value_label(value_label, stat)).unbind(1)
	)
	stat_value_column.add_child(value_label)


func load_player_health(health: Health) -> void:
	var name_label := label_scene.instantiate()
	name_label.text = "Health"
	stat_name_column.add_child(name_label)
	var value_label := label_scene.instantiate()
	update_health_value_label(value_label, health)
	health.maximum_changed.connect(
		(func(): update_health_value_label(value_label, health)).unbind(1)
	)
	stat_value_column.add_child(value_label)


func update_stat_value_label(label: Label, stat: CharacterStat) -> void:
	var text: String = str(stat.value)
	if stat.is_percentage_based:
		text += "%"
	label.text = text


func update_health_value_label(label: Label, health: Health) -> void:
	label.text = str(health.maximum)


func open() -> void:
	show()
	opened.emit()


func close() -> void:
	hide()
	closed.emit()


func _on_player_character_ready(plr: PlayerCharacter) -> void:
	var stats_node: Node = plr.stats
	var stats: Array[Node] = stats_node.get_children()
	for stat in stats:
		if stat is CharacterStat:
			load_player_stat(stat)
		elif stat is Health:
			load_player_health(stat)


func _on_close_button_pressed() -> void:
	close()


func _on_open_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		open()
	else:
		close()
