class_name Player_Lighting extends Node3D
static var ref: Player_Lighting
func _init() -> void:
	ref = self
	
enum LIGHTS {
	BRAIN_COLOR,MAIN_SPOT,
}

@onready var _brain_color: DirectionalLight3D = %BrainColor_DirectionalLight3D

@onready var _main_spotlight: SpotLight3D = %MainSpot_SpotLight3D

func change_light_color(
which: LIGHTS,
to:Color
) -> void:
	var light_to_change: Light3D
	
	match which:
		LIGHTS.BRAIN_COLOR:
			light_to_change = _brain_color
		LIGHTS.MAIN_SPOT:
			light_to_change = _main_spotlight
	
	light_to_change.light_color = to
			
