extends HSplitContainer

#@onready var _opponent_maze: Hoverable_CanvasItem = %OpponentMazeRect_TextureRect
#@onready var _player_maze: Hoverable_CanvasItem = %PlayerMazeRect_TextureRect
#
#func _physics_process(_delta: float) -> void:
	#_physics_process_check_mouse_overlap()
#
#func _physics_process_check_mouse_overlap() -> void:
	#if Manage_Cursor.ref.is_inside_hoverable(_opponent_maze):
		#Manage_Cursor.ref.change_hover_state(
			#Manage_Cursor.HOVERING.OPPONENT_MAZE)
	#elif Manage_Cursor.ref.is_inside_hoverable(_player_maze):
		#Manage_Cursor.ref.change_hover_state(
			#Manage_Cursor.HOVERING.PLAYER_MAZE)
		#
