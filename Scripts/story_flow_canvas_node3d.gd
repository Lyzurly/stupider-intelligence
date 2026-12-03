class_name StoryFlow_Canvas extends Node3D

var _current_ow: Manage_Overworld.OVERWORLDS
var _current_uw: Manage_Underworld.UNDERWORLDS
var _current_enviro: Level_Environment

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
	_current_enviro.queue_free()
	_current_enviro = enviro
	add_child(enviro)
