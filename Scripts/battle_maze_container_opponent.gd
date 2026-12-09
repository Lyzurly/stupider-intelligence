class_name Battle_Maze_Container_Opponent extends Battle_Maze_Container
	
func _ready_instance() -> void:
	pass

func get_who_controls_me() -> WHO_CONTROLS:
	return WHO_CONTROLS.OPPONENT
