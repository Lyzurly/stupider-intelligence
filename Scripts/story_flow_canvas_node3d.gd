class_name StoryFlow_Canvas extends Level

@onready var _hud: StoryFlow_HUD = %StoryFlow_HUD_CanvasLayer

var _current_ow: Manage_Overworld.OVERWORLDS = Manage_Overworld.OVERWORLDS.NONE
var _current_uw: Manage_Underworld.UNDERWORLDS = Manage_Underworld.UNDERWORLDS.NONE
var _current_enviro: Level_Environment

func unload_worlds() -> void:
	_remove_environment_if_needed()
	_current_ow = Manage_Overworld.OVERWORLDS.NONE
	_current_uw = Manage_Underworld.UNDERWORLDS.NONE
	
func load_overworld(ow:Manage_Overworld.OVERWORLDS) -> void:
	if _current_ow == ow:
		return
	_current_ow = ow
	var enviro_scene: PackedScene = Manage_Overworld.ref.get_environment(ow)
	_add_environment(enviro_scene)
func load_underworld(uw:Manage_Underworld.UNDERWORLDS) -> void:
	if _current_uw == uw:
		return
	_current_uw = uw
	var enviro_scene: PackedScene = Manage_Underworld.ref.get_environment(uw)
	_add_environment(enviro_scene)

func _add_environment(enviro_scene:PackedScene) -> void:
	var enviro: Level_Environment = enviro_scene.instantiate()
	_remove_environment_if_needed()
	_current_enviro = enviro
	add_child(enviro)
	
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
