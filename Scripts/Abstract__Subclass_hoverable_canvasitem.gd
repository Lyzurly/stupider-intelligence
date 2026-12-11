@abstract class_name Hoverable_CanvasItem extends Maze_Object
## Subclass of abstract [Maze_Object].

@abstract func _ready_instance() -> void
@abstract func _physics_process_instance(delta:float)
@abstract func _my_hover_state() -> Manage_Cursor.HOVERING
@abstract func _my_rectangle() -> Rect2

func _ready_subclass():
	_ready_instance()

func _physics_process_subclass(delta: float) -> void:
	_physics_process_instance(delta)
	
func _physics_process_check_subclass_hoverstate() -> void:
	if Manage_Cursor.ref.is_inside_hoverable(self):
		#print("hoverstatecheck on ",self)
		Manage_Cursor.ref.change_hover_state(
			_my_hover_state(),self)

func get_my_hover_state() -> Manage_Cursor.HOVERING:
	#if not is_belonging_to_player():
		#return Manage_Cursor.HOVERING.NOTHING
	return _my_hover_state()
func get_my_rectangle() -> Rect2:
	if not is_belonging_to_player():
		return Rect2(Vector2.ZERO,Vector2.ZERO)
	return _my_rectangle()
