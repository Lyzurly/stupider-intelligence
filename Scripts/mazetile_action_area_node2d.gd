class_name Action_Area extends Hoverable_CanvasItem

var _current_placeable:Placeable_MazeIcon = null

func _ready_instance() -> void:
	_ready_visibility()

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
	
func highlight(indeed:bool) -> void:
	print(indeed,": highlighting an action area")
	if indeed:
		if Manage_Abilities.ref.get_current_manager() \
		and Manage_Abilities.ref.get_current_manager().is_doing():
			Log.pr("don't show")
			return
		modulate.a = .78
	else:
		modulate.a = 0.
