extends Battle_Maze_Template

func _my_type() -> Manage_BattleMaze.TEMPLATES:
	return Manage_BattleMaze.TEMPLATES.T1

func _my_rectangle() -> Rect2:
	return %T1Size_Sprite2D.get_rect()
	
func _my_hover_state() -> Manage_Cursor.HOVERING:
	match get_who_controls_me():
		Battle_Maze_Container.WHO_CONTROLS.PLAYER:
			return Manage_Cursor.HOVERING.PLAYER_MAZE
		Battle_Maze_Container.WHO_CONTROLS.OPPONENT:
			return Manage_Cursor.HOVERING.OPPONENT_MAZE
	return Manage_Cursor.HOVERING.NOTHING
	
func _physics_process_instance(_delta:float):
	pass
	
