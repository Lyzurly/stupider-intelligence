extends Holdable_Icon

func _my_animation_player() -> AnimationPlayer:
	return %Crosshair_AnimationPlayer

func _my_idle_animation_name() -> String:
	return "pulse"

func animation_debug_called_by_animation() -> void:
	print("crosshair pulse animation start")
