class_name Action_Area extends Hoverable_CanvasItem

func _ready_instance() -> void:
	_ready_visibility()

func _ready_visibility() -> void:
	if not Engine.is_editor_hint():
		modulate.a = 0.

func _my_hover_state() -> Manage_Cursor.HOVERING:
	return Manage_Cursor.HOVERING.ACTION_AREA_TILE

func _my_rectangle() -> Rect2:
	return %Box_Sprite2D.get_rect()

func _physics_process_instance(_delta:float):
	pass
	
func highlight(indeed:bool) -> void:
	print(indeed,": highlighting an action area")
	if indeed:
		if Manage_Ability_ProgramPath.ref.is_doing():
			return
		modulate.a = .78
	else:
		modulate.a = 0.
	modulate.a = .78 if indeed else 0.
