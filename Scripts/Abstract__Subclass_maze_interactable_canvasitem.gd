@abstract class_name Maze_Interactable extends Maze_Object
## Subclass of abstract [Maze_Object].
 
@abstract func _ready_instance() -> void
@abstract func _ready_subsubclass() -> void
@abstract func _physics_process_instance(delta:float) -> void
@abstract func _my_log_type() -> Manage_Maze_Interactables.LOGS
@abstract func _my_sprite() -> Node2D
@abstract func _my_size_sprite() -> Sprite2D
@abstract func _on_subclass_hovered(indeed:bool) -> void
@abstract func _on_instance_hovered(indeed:bool) -> void
@abstract func _on_subclass_interacted_with(indeed:bool) -> void
@abstract func _on_instance_interacted_with(indeed:bool) -> void
 
@onready var _size_sprite: Sprite2D

var _is_hovered: bool = false
var _is_interacting: bool = false
var _interact_ready:bool = false
 
func _ready_subclass() -> void:
	#_ready_debug()
	_ready_sprite()
	_ready_logs()
	_ready_subsubclass()

func _ready_debug() -> void:
	print("Maze_Interactable ",self.name," is at ",
	self.global_position," globally, and ",self.position," locally. It's sprite rectangle is ",_size_sprite.get_rect())

func _ready_sprite() -> void:
	_size_sprite = _my_size_sprite()	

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
		if not _size_sprite.get_rect().has_point(mouse_pos):
			_is_hovered = false
			_on_hovered(false)
			Manage_Maze_Interactables.ref.set_hovered_interactable(false,self)
			print("Maze_Interactable ",self.name," is no longer hovered!")

#TODO: Consider making these exclusive states? Hover too idk?
func is_interact_ready() -> bool:
	return _interact_ready
func _set_interact_readiness(indeed:bool) -> void:
	#Log.pr("Interact readiness of",self.name,"is",indeed,"!")
	if indeed: _interact_ready = true
	else: _interact_ready = false
	
func _on_hovered(indeed:bool) -> void:
	if not is_belonging_to_player():
		return
	#print(indeed, ": Hovering interactable ",self)
	_on_subclass_hovered(indeed)
	
func interact(indeed:bool) -> void:
	_is_interacting = indeed
	_on_subclass_interacted_with(indeed)

func get_sprite() -> Node2D:
	return _my_sprite()
func get_size_sprite() -> Sprite2D:
	return _size_sprite
	
func set_as_hovered(indeed:bool) -> void:
	if not is_belonging_to_player():
		return
	if Manage_Maze_Interactables.ref.get_current_popout():
		return
	_is_hovered = indeed
	_on_hovered(indeed)

func is_hovered() -> bool:
	return _is_hovered
func is_interacting() -> bool:
	return _is_interacting
