class_name Bug extends Maze_Interactable

#region NOTE Currently has no subsubclass ===============
func _ready_subsubclass() -> void:
	_ready_instance()
func _on_subclass_hovered(indeed:bool) -> void:
	_on_instance_hovered(indeed)
func _on_subclass_interacted_with(indeed:bool) -> void:
	_on_instance_interacted_with(indeed)
#endregion ----------------------------------------------

func _ready_instance() -> void:
	pass
	
func _physics_process_instance(_delta:float) -> void:
	pass
	
func _my_log_type() -> Manage_Maze_Interactables.LOGS:
	return Manage_Maze_Interactables.LOGS.BUGS
func _my_sprite() -> Node2D:
	return %Bug_Sprite2D
func _my_size_sprite() -> Sprite2D:
	return %Bug_Sprite2D

func _on_instance_hovered(indeed:bool) -> void:
	print(indeed,": Battle bug ",self.name," is hovered")
	var animation: Maze_Interactable_Animation = \
		%Maze_Interactable_Animation_Node2D
	animation.play_animation(
		indeed,
		Maze_Interactable_Animation.ANIMATIONS.hoverpulse)
		
func _on_instance_interacted_with(_indeed:bool) -> void:
	pass
