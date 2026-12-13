extends Holdable_Icon

func _my_animation_player() -> AnimationPlayer:
	return %Box_Sprite_AnimationPlayer

func _my_idle_animation_name() -> String:
	return "fade_out"
