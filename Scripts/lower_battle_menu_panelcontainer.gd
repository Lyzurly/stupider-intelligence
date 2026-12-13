extends Hoverable_CanvasItem

func _ready_instance() -> void:
	pass

func _my_hover_state() -> Manage_Cursor.HOVERING:
	return Manage_Cursor.HOVERING.LOWER_BATTLE_MENU
	
func _my_rectangle() -> Rect2:
	return Rect2(Vector2.ZERO, self.size)
	
func _physics_process_instance(_delta:float):
	pass

func _on_hovered_instance(indeed:bool) -> void:
	Log.pr(indeed,": Lower battle menu hovered!")
