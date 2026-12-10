@abstract class_name Hoverable_CanvasItem extends CanvasItem

@abstract func _physics_process_instance(delta:float)
@abstract func _my_hover_state() -> Manage_Cursor.HOVERING
@abstract func _my_rectangle() -> Rect2

func _physics_process(_delta: float) -> void:
	if Manage_Cursor.ref.is_inside_hoverable(self):
		Manage_Cursor.ref.change_hover_state(
			_my_hover_state(),self)
	_physics_process_instance(_delta)

func get_my_hover_state() -> Manage_Cursor.HOVERING:
	return _my_hover_state()
func get_my_rectangle() -> Rect2:
	return _my_rectangle()
