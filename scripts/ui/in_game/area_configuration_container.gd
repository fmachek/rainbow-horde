class_name AreaConfigurationContainer
extends VBoxContainer

const AttackColor = ColorArea.AttackColor
const RECT_ALPHA: float = 0.5

@onready var rect_container: HBoxContainer = get_node("RectContainer")
@onready var zone_rect_1: TextureRect = rect_container.get_node("ZoneRect1")
@onready var zone_rect_2: TextureRect = rect_container.get_node("ZoneRect2")
@onready var zone_rect_3: TextureRect = rect_container.get_node("ZoneRect3")
@onready var zone_rect_4: TextureRect = rect_container.get_node("ZoneRect4")

@onready var zone_rects: Array[TextureRect] = [
	zone_rect_1,
	zone_rect_2,
	zone_rect_3,
	zone_rect_4
]


func _ready() -> void:
	SignalBus.area_configuration_generated.connect(_on_area_configuration_generated)


func _on_area_configuration_generated(configuration: Array[ColorArea]) -> void:
	for i in range(len(configuration)):
		var area: ColorArea = configuration.get(i)
		var attack_color: AttackColor = area.color
		var texture_color: Color = Color(
			ColorArea.SPRITE_COLORS[attack_color],
			RECT_ALPHA
		)
		var rect: TextureRect = zone_rects.get(i)
		rect.modulate = texture_color
