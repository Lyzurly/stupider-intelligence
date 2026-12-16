class_name Win_Area extends Action_Area

func _ready_instance() -> void:
	super._ready_instance()
	
func _ready_visibility() -> void:
	super._ready_visibility()

func _my_hover_state() -> Manage_Cursor.HOVERING:
	#super._my_hover_state()
	return Manage_Cursor.HOVERING.WIN_AREA_TILE

func _my_rectangle() -> Rect2:
	#super._my_rectangle()
	return %Rectangle_Sprite2D.get_rect()

func _physics_process_instance(_delta:float):
	super._physics_process_instance(_delta)
	
func _on_hovered_instance(indeed:bool) -> void:
	super._on_hovered_instance(indeed)

func get_placeable() -> Placeable_MazeIcon:
	#super.get_placeable()
	return _current_placeable
func set_placeable(to:Placeable_MazeIcon) -> void:
	super.set_placeable(to)
	
func get_my_center() -> Sprite2D:
	#super.get_my_center()
	return %Rectangle_Sprite2D
	
func highlight(indeed:bool) -> void:
	super.highlight(indeed)
	print(indeed,": highlighting a win area")
