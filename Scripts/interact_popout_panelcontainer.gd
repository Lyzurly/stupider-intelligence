class_name Interactable_Popout extends PanelContainer

@onready var _popout_hoverzone: PanelContainer = %InteractPopoutHoverZone_PanelContainer

@onready var _popout_list: ItemList = %InteractPopout_ItemList

var _popout_items: Array[int] = []

var _hovered_popout_item: int = -1
var _on_what:Maze_Interactable

func _ready() -> void:
	_ready_connections()
	_ready_list()

func _ready_connections() -> void:
	_popout_list.mouse_entered.connect(_on_popout_entered)
	_popout_list.mouse_exited.connect(_on_popout_exited)

func _ready_list() -> void:
	_popout_list.clear()

func _physics_process(_delta: float) -> void:
	var current_interactable: Maze_Interactable = \
		Manage_Maze_Interactables.ref.get_current_interactable()
	if not _check_if_popout_list_hovered() \
	and current_interactable == get_on_what():
		#Log.pr("Unhovering popout list...")
		pass
		_on_popout_exited()
		Manage_Maze_Interactables.ref.open_interactable_popup(
			current_interactable,false)
		#Manage_Maze_Interactables.ref.set_current_interactable(
		#	current_interactable,false)
	if _is_hovering_popout_item():
		if not _check_if_popout_item_hovered(_hovered_popout_item):
			Log.pr("Checking for a new popout item...")
			_on_popout_exited()
			_on_popout_entered()
	#		Log.pr("Hoverzone of Popout elif happening with last as",_last_interactable,"and current as",_current_interactable)
	#		
	#		_last_interactable.set_as_hovered(false)
	#		_last_interactable.interact(false)
	#		_last_interactable = null

func get_on_what() -> Maze_Interactable:
	return _on_what
func set_on_what(on_what:Maze_Interactable,indeed:bool) -> void:
	if _on_what == on_what:
		if not indeed:
			Log.pr("Setting what has a popout to",null)
			_on_what = null
		return
	Log.pr("Setting what has a popout to",on_what)
	_on_what = on_what

func update_items_array(with:int) -> void:
	_popout_items.append(with)
func reset(and_destroy:bool) -> void:
	_popout_list.clear()
	_popout_items.clear()
	if and_destroy:
		queue_free()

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

func _on_popout_entered() -> void:
	for item in _popout_items:
		_check_if_popout_item_hovered(item)
		
func _on_popout_exited() -> void:
	_show_popout_item_tooltip(_hovered_popout_item,false)
	


func _check_if_popout_list_hovered() -> bool:
	var mouse_pos: Vector2 = _popout_hoverzone.get_local_mouse_position()
	var yup:bool = false
	var hoverzone_rect: Rect2 = _popout_hoverzone.get_rect()
	yup = hoverzone_rect.has_point(mouse_pos)
	#if yup or Manage_Maze_Interactables.ref.get_current_popout():
	#	Log.pr("Hoverzone of Popout hovered",yup,"\n\tat",mouse_pos,"in",hoverzone_rect)
	return yup
	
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

	
