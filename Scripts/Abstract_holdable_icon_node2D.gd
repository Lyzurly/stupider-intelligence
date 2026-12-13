@abstract class_name Holdable_Icon extends Node2D

@abstract func _my_animation_player() -> AnimationPlayer
@abstract func _my_idle_animation_name() -> String

var _is_indeed_visible:bool = false

func is_indeed_visible() -> bool:
	return _is_indeed_visible
func set_visibility(to:bool) -> void:
	_is_indeed_visible = to
	
func get_animation_player() -> AnimationPlayer:
	return _my_animation_player()
func get_idle_animation_name() -> String:
	return _my_idle_animation_name()
