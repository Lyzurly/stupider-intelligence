@abstract class_name Maze_Interactable extends Maze_Object
## Subclass of abstract [Maze_Object].
 
@abstract func _ready_instance() -> void
@abstract func _physics_process_instance(delta:float) -> void
@abstract func _my_log_type() -> Manage_Maze_Interactables.LOGS
@abstract func _my_sprite() -> Sprite2D
@abstract func _on_instance_hovered(indeed:bool) -> void
 
@onready var _sprite: Sprite2D

var _is_hovered: bool = false
 
func _ready_subclass() -> void:
	#_ready_debug()
	_ready_sprite()
	_ready_logs()
	_ready_instance()

func _ready_debug() -> void:
	print("Maze_Interactable ",self.name," is at ",
	self.global_position," globally, and ",self.position," locally. It's sprite rectangle is ",_sprite.get_rect())

func _ready_sprite() -> void:
	_sprite = _my_sprite()	

func _ready_logs() -> void:
	if not is_belonging_to_player():
		print(self.name," belongs to the opponent!")
		return
	Manage_Maze_Interactables.ref.log_interactable(
		true,self,_my_log_type())

func _physics_process_subclass(delta: float) -> void:
	if not is_belonging_to_player():
		return
	_physics_process_instance(delta)
	
func _physics_process_check_subclass_hoverstate() -> void:
	if not Manage_Cursor.ref.is_hover_state(
		Manage_Cursor.HOVERING.ACTION_AREA_TILE
	):
		return
	if _is_hovered:
		var mouse_pos: Vector2 = \
			get_local_mouse_position()
		if not _sprite.get_rect().has_point(mouse_pos):
			_is_hovered = false
			_on_hovered(false)
			print("Maze_Interactable ",self.name," is no longer hovered!")
			
func _on_hovered(indeed:bool) -> void:
	if not is_belonging_to_player():
		return
	#print(indeed, ": Hovering interactable ",self)
	_on_instance_hovered(indeed)

func get_sprite() -> Sprite2D:
	return _sprite
	
func set_as_hovered(indeed:bool) -> void:
	if not is_belonging_to_player():
		return
	_is_hovered = indeed
	_on_hovered(indeed)

func is_hovered() -> bool:
	return _is_hovered
	
func _zoom_hover(zoom_in:bool) -> void:
	Manage_Ability_ProgramPath.ref.get_current_arrow().visible = \
		false if zoom_in else true
	self.modulate = \
		Color(18.892, 18.892, 18.892, 1.0) if zoom_in else Color(1.0, 1.0, 1.0, 1.0)
	self.scale = \
		Vector2(1.3,1.3) if zoom_in else Vector2(1.,1.)
