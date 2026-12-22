class_name Manage_Maze_Interactables extends Node
static var ref: Manage_Maze_Interactables
func _init() -> void:
	ref = self
	
const _BUG_SMALL: CompressedTexture2D = preload("uid://hy8kafyialon")

enum LOGS {
	BUGS,
	ARROWS
	}
@onready var _popout_canvas: CanvasLayer = %InteractPopout_CanvasLayer
@onready var _popout_list: ItemList = %IteractPopout_ItemList


var _all_bugs: Array[Maze_Interactable] = []
var _all_arrows: Array[Maze_Interactable] = []

var _hovered_interactable: Maze_Interactable
var _current_interactable: Maze_Interactable
var _mouse_pos: Vector2  

func _ready() -> void:
	_ready_connections()
	_ready_visibilities()

func _ready_connections() -> void:
	Manage_Battle.ref.battle_ended.connect(_on_battle_ended)

func _ready_visibilities() -> void:
	_popout_canvas.visible = false
	
func get_current_interactable() -> Maze_Interactable:
	return _current_interactable
func set_current_interactable(to:Maze_Interactable,indeed:bool) -> void:
	if _current_interactable:
		_current_interactable = null
		open_interactable_popup(_current_interactable,false)
	if indeed:
		_current_interactable = to
		open_interactable_popup(to,indeed)
	
func open_interactable_popup(on_what:Maze_Interactable,indeed:bool) -> void:
	_popout_canvas.visible = indeed
	var mouse_pos: Vector2 = _popout_list.get_global_mouse_position()
	_popout_list.global_position = mouse_pos
	if indeed:
		if on_what is Programmed_Arrow:
			_popout_list.add_item("Make a bug",_BUG_SMALL,true)
			_popout_list.add_item("Cancel",null,true)
	else:
		_popout_list.clear()
	
func update_interactable_hover_state(of_type:LOGS) -> void:
	var the_log: Array[Maze_Interactable] = get_log(of_type)
	for interactable:Maze_Interactable in the_log:
		if not interactable:
			continue
		_mouse_pos = interactable.get_local_mouse_position()

		if interactable.get_size_sprite().get_rect().has_point(_mouse_pos):
			#print("INTERACTABLE ",interactable.name," FOUND BY MOUSE")
			set_hovered_interactable(true,interactable)
			interactable.set_as_hovered(true)
		elif not interactable.get_size_sprite().get_rect().has_point(_mouse_pos) \
		and interactable.is_hovered():
			print("It's OVER: INTERACTABLE ",interactable.name," LOST BY MOUSE")
			set_hovered_interactable(false,interactable)
			interactable.set_as_hovered(false)

func get_log(which:LOGS) -> Array[Maze_Interactable]:
	match which:
		LOGS.BUGS:
			return _all_bugs
		LOGS.ARROWS:
			return _all_arrows
	return []

func log_interactable(
indeed:bool,
which:Maze_Interactable,
to:LOGS,
) -> void:
	if indeed:
		get_log(to).append(which)
	else:
		get_log(to).erase(which)

func reset_log(which:LOGS) -> void:	
	get_log(which).clear()

func set_hovered_interactable(
indeed:bool,
to:Maze_Interactable
) -> void:
	if indeed:
		_hovered_interactable = to
	else: # unset it if currently seen one matches
		if _hovered_interactable == to:
			_hovered_interactable = null
		else: # this is not the one to unset
			pass
			#push_error("Whoa how'd interactable get unset if it isn't real??")

func get_hovered_interactable() -> Maze_Interactable:
	return _hovered_interactable

func _on_battle_ended() -> void:
	set_hovered_interactable(false,get_hovered_interactable())
