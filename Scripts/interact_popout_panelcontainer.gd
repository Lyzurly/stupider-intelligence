class_name Interactable_Popout extends PanelContainer


@onready var _hover_zone: TextureRect = %MouseHover_TextureRect
@onready var _actual_popout: PanelContainer = %InteractPopoutActual_PanelContainer
@onready var _popout_list: Interactable_PopoutList = %PopoutList_MarginContainer

var _hovered_popout_item: int = -1
var _on_what: Maze_Interactable

func _physics_process(_delta: float) -> void:
	var mouse_pos: Vector2 = get_local_mouse_position()
	var base_rect: Rect2 = _actual_popout.get_rect()
	var hover_rect: Rect2 = _hover_zone.get_rect()
	if base_rect.has_point(mouse_pos) or hover_rect.has_point(mouse_pos):
		return
	var current_hovered_interactable: Maze_Interactable = \
		Manage_Maze_Interactables.ref.get_hovered_interactable()
	if current_hovered_interactable \
	and current_hovered_interactable == _get_on_what():
		return
	#if Input.is_action_pressed("Action"):
	#	Log.pr("\n\tMouse pos",mouse_pos,"\n\tBase rect",base_rect,"\n\tHover rect",hover_rect)
	destroy_me()

func destroy_me() -> void:
	Manage_Maze_Interactables.ref.set_current_popout(null)
	queue_free()
	pass

func _get_on_what() -> Maze_Interactable:
	return _on_what
func set_on_what(to:Maze_Interactable) -> void:
	_on_what = to

func get_item_list() -> Interactable_PopoutList:
	return _popout_list
	
func _show_popout_item_tooltip(on:int,indeed:bool) -> void:
	if indeed:
		_hovered_popout_item = on
		#showactionstuff
	else:
		_hovered_popout_item = -1
		#unshowactionstuff
		
func _is_hovering_popout_item() -> bool:
	var yup:bool = _hovered_popout_item >= 0
	#if yup:
	#	Log.pr("Hovering item",_popout_list.get_item_text(_hovered_popout_item))
	return yup

	
