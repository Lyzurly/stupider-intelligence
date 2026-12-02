class_name Bug extends Maze_Interactable

func _ready_instance() -> void:
	pass
	
func _my_log_type() -> Manage_Maze_Interactables.LOGS:
	return Manage_Maze_Interactables.LOGS.BUGS

func _my_sprite() -> Sprite2D:
	return %Bug_Sprite2D

func _on_instance_hovered(_indeed:bool) -> void:
	pass
