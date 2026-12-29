class_name StoryFlow_Canvas extends Level

#region NOTE Currently has no subsubclass ===============
func _ready_subclass() -> void:
	_ready_instance()
#endregion ----------------------------------------------

@onready var _hud: StoryFlow_HUD = %StoryFlow_HUD_CanvasLayer

var _current_ow: Manage_Overworld.OVERWORLDS = Manage_Overworld.OVERWORLDS.NONE
var _current_uw: Manage_Underworld.UNDERWORLDS = Manage_Underworld.UNDERWORLDS.NONE
var _current_enviro: Level_Environment

func _my_character_animation_event_triggers() -> Dictionary[Manage_Events.EVENTS,Dictionary]:
	return {}
	
func _ready_instance() -> void:
	pass
	
func unload_worlds() -> void:
	_remove_environment_if_needed()
	_current_ow = Manage_Overworld.OVERWORLDS.NONE
	_current_uw = Manage_Underworld.UNDERWORLDS.NONE
	
func load_overworld(
ow:Manage_Overworld.OVERWORLDS,
my_box:StoryFlow_Box
) -> void:
	if _current_ow == ow:
		return
	_current_ow = ow
	var enviro_scene: PackedScene = Manage_Overworld.ref.get_environment(ow)
	var player_main_spot_color: Color = \
		Manage_Overworld.ref.get_player_main_spot_color(ow)
	var player_brain_light_color: Color = \
		Manage_Overworld.ref.get_player_brain_light_color(ow)
	_add_environment(enviro_scene,my_box)
	_add_lighting(
		player_main_spot_color,
		player_brain_light_color
		)
		
func load_underworld(
uw:Manage_Underworld.UNDERWORLDS,
my_box:StoryFlow_Box
) -> void:
	if _current_uw == uw:
		return
	_current_uw = uw
	var enviro_scene: PackedScene = Manage_Underworld.ref.get_environment(uw)
	var player_main_spot_color: Color = \
		Manage_Underworld.ref.get_player_main_spot_color(uw)
	var player_brain_light_color: Color = \
		Manage_Underworld.ref.get_player_brain_light_color(uw)
	_add_environment(enviro_scene,my_box)
	_add_lighting(
		player_main_spot_color,
		player_brain_light_color
		)

func _add_environment(
enviro_scene:PackedScene,
my_box:StoryFlow_Box
) -> void:
	var enviro: Level_Environment = enviro_scene.instantiate()
	_remove_environment_if_needed()
	_current_enviro = enviro
	add_child(enviro)
	enviro.global_position = my_box.global_position

func _add_lighting(
main_spot_color:Color,
brain_light_color:Color,
) -> void:
	Manage_PlayerLighting.ref.set_light_color(
		Manage_PlayerLighting.LIGHTS.MAIN_SPOT,
		main_spot_color)
	Manage_PlayerLighting.ref.set_light_color(
		Manage_PlayerLighting.LIGHTS.BRAIN_COLOR,
		brain_light_color)
	Player_Lighting.ref.refresh_lighting()
	
func _remove_environment_if_needed() -> void:
	if _current_enviro:
		_current_enviro.queue_free()

func update_hud_base_labels(
id:String,
enviro:String,
ow:String,
uw:String
) -> void:
	_hud.set_base_labels(id,enviro,ow,uw)
