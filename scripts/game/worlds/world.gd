class_name World
extends Node2D

const DMG_LABEL_SCENE: PackedScene = preload(
	"res://scenes/ui/world_labels/damage_label.tscn"
)
const DAMAGE_LABEL_POS_VARIATION: float = 30.0


func _ready() -> void:
	SignalBus.character_took_damage.connect(_on_character_took_damage)
	SignalBus.player_healed.connect(_on_player_healed)
	SignalBus.player_died.connect(pause.call_deferred)
	SignalBus.projectile_spawned.connect(add_child.call_deferred)
	SignalBus.generated_reward_options.connect(pause.unbind(1).call_deferred)
	SignalBus.selected_reward.connect(resume.unbind(2))


func pause() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED


func resume() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func spawn_damage_label(character: Character) -> DamageLabel:
	var label: DamageLabel = DMG_LABEL_SCENE.instantiate()
	var pos_x: float = character.global_position.x + \
			randf_range(-DAMAGE_LABEL_POS_VARIATION, DAMAGE_LABEL_POS_VARIATION)
	var pos_y: float = character.global_position.y + \
			randf_range(-DAMAGE_LABEL_POS_VARIATION, DAMAGE_LABEL_POS_VARIATION)
	label.global_position = Vector2(pos_x, pos_y)
	add_child(label)
	return label


func _on_character_took_damage(amount: int, is_crit: bool, character: Character) -> void:
	if character.displays_damage_taken:
		var label: DamageLabel = spawn_damage_label(character)
		label.display_damage_taken(amount, is_crit, character)


func _on_player_healed(amount: int, player: PlayerCharacter) -> void:
	var label: DamageLabel = spawn_damage_label(player)
	label.display_heal(amount)


func _on_enemy_spawner_spawned_enemy(enemy: Enemy) -> void:
	add_child(enemy)


func _on_player_character_dropped_weapon(drop: Weapon) -> void:
	add_child(drop)
