class_name Interactable_Popout extends PanelContainer


@onready var _hover_zone: TextureRect = %MouseHover_TextureRect
@onready var _actual_popout: PanelContainer = %InteractPopoutActual_PanelContainer

@onready var _popout_list: ItemList = %InteractPopout_ItemList

var _popout_items: Array[int] = []
var _hovered_popout_item: int = -1
var _on_what: Maze_Interactable

func _ready() -> void:
	_ready_connections()
	_ready_list()

func _ready_connections() -> void:
	#_hover_zone.mouse_entered.connect(_on_mouse_entered)
	#_hover_zone.mouse_exited.connect(_on_mouse_exited)
	_popout_list.mouse_entered.connect(_on_popout_list_entered)
	_popout_list.mouse_exited.connect(_on_popout_list_exited)

func _ready_list() -> void:
	_popout_list.clear()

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
	#var base_rect: Rect2 = _actual_popout.get_rect()
	#var combined_rect: Rect2 = Rect2(
	#	base_rect.position,base_rect.size + _hover_zone.offset_transform_position)
	#if combined_rect.has_point(mouse_pos):
		#Log.pr("Mouse in combined_rect")
		#return
	#Log.pr("Mouse at",mouse_pos,"\n\tbut base box is",base_rect,"\n\twhile hover box is",hover_rect)
	Manage_Maze_Interactables.ref.set_current_popout(null)
	queue_free()

func _get_on_what() -> Maze_Interactable:
	return _on_what
func set_on_what(to:Maze_Interactable) -> void:
	_on_what = to

func update_items_array(with:int) -> void:
	_popout_items.append(with)

func get_item_list() -> ItemList:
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
	
#func _on_mouse_entered() -> void:
#	Log.pr("Popout hovered")
func _on_popout_list_entered() -> void:
	for item in _popout_items:
		_check_if_popout_item_hovered(item)

#func _on_mouse_exited() -> void:
#	Manage_Maze_Interactables.ref.set_current_popout(null)
#	queue_free()
func _on_popout_list_exited() -> void:
	pass
	#_show_popout_item_tooltip(_hovered_popout_item,false)
	
func _check_if_popout_item_hovered(which:int) -> bool:
	var yup:bool = false
	var itemrect: Rect2 = _popout_list.get_item_rect(which)
	var mouse_pos: Vector2 = _popout_list.get_local_mouse_position()
	if itemrect.has_point(mouse_pos):
		yup = true
		if _hovered_popout_item == which:
			return true
		Log.pr("Popout item",_popout_list.get_item_text(which),"is hovered!")
		_show_popout_item_tooltip(which,true)
	return yup

	
