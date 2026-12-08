class_name Manage_PlayerLighting extends Node
static var ref: Manage_PlayerLighting
func _init() -> void:
	ref = self
	
enum LIGHTS {
	BRAIN_COLOR,MAIN_SPOT,
}

var _data: Dictionary[LIGHTS,Color] = {
	LIGHTS.BRAIN_COLOR: Color(),
	LIGHTS.MAIN_SPOT: Color()
	}
	
func get_light_color(which:LIGHTS) -> Color:
	return _data[which]

func set_light_color(
which: LIGHTS,
to:Color
) -> void:
	_data[which] = to
			
