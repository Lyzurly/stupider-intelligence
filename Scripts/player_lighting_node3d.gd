class_name Player_Lighting extends Node3D
static var ref: Player_Lighting
func _init() -> void:
	ref = self

@onready var _brain_color_light: DirectionalLight3D = %BrainColor_DirectionalLight3D
@onready var _main_spotlight: SpotLight3D = %MainSpot_SpotLight3D

func _ready() -> void:
	_ready_lighting()
	
func _ready_lighting() -> void:
	_brain_color_light.light_color = \
		Manage_PlayerLighting.ref.get_light_color(
			Manage_PlayerLighting.LIGHTS.BRAIN_COLOR)
	_main_spotlight.light_color = \
		Manage_PlayerLighting.ref.get_light_color(
			Manage_PlayerLighting.LIGHTS.MAIN_SPOT)

func refresh_lighting() -> void:
	_ready_lighting()
