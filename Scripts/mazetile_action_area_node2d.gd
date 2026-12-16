class_name Action_Area extends Hoverable_CanvasItem

var _current_placeable:Placeable_MazeIcon = null

func _ready_instance() -> void:
	_ready_log()
	_ready_visibility()
	
func _ready_log() -> void:
	if _who_controls_me == Battle_Maze_Container.WHO_CONTROLS.PLAYER:
		Manage_Action_Areas.ref.log_player_action_area(self)

func _ready_visibility() -> void:
	if not Engine.is_editor_hint():
		modulate.a = 0.

func _my_hover_state() -> Manage_Cursor.HOVERING:
	return Manage_Cursor.HOVERING.ACTION_AREA_TILE

func _my_rectangle() -> Rect2:
	return %Rectangle_Sprite2D.get_rect()

func _physics_process_instance(_delta:float):
	pass
	
func _on_hovered_instance(indeed:bool) -> void:
	highlight(indeed)

func get_placeable() -> Placeable_MazeIcon:
	return _current_placeable
func set_placeable(to:Placeable_MazeIcon) -> void:
	_current_placeable = to
	
func get_my_center() -> Sprite2D:
	return %Rectangle_Sprite2D
	
func highlight(indeed:bool) -> void:
	print(indeed,": highlighting an action area")
	if indeed:
		if Manage_Abilities.ref.get_current_manager():
			if false:
				pass
			#elif Manage_Ability_Navigate.ref.is_doing():
				#pass
			elif Manage_Abilities.ref.get_current_manager().is_doing():
				#Log.pr("don't show")
				return
		modulate.a = .78
	else:
		modulate.a = 0.
