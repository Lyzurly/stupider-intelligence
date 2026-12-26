class_name Manage_Maze_Interactables extends Node
static var ref: Manage_Maze_Interactables
func _init() -> void:
	ref = self
	
const _POPOUT_SCENE: PackedScene = preload("uid://bspk4u1slpc43")
	
const _BUG_SMALL: CompressedTexture2D = preload("uid://hy8kafyialon")
const _X_SMALL: CompressedTexture2D = preload("uid://5ilf4avu0oxe")

enum LOGS {
	BUGS,
	ARROWS
	}

@onready var _popout_canvas: CanvasLayer = %InteractPopout_CanvasLayer

var _last_popout: Interactable_Popout
var _current_popout: Interactable_Popout

var _all_bugs: Array[Maze_Interactable] = []
var _all_arrows: Array[Maze_Interactable] = []

var _hovered_interactable: Maze_Interactable
var _last_interactable: Maze_Interactable
var _current_interactable: Maze_Interactable
var _mouse_pos: Vector2  

func _ready() -> void:
	_ready_connections()
	
func _ready_connections() -> void:
	Manage_Battle.ref.battle_ended.connect(_on_battle_ended)
	

func get_current_interactable() -> Maze_Interactable:
	return _current_interactable
func set_current_interactable(to:Maze_Interactable,indeed:bool) -> void:
	if indeed and _current_interactable == to:
		return
	## Clear previous interactable
	if _current_interactable:
		_current_interactable = null
		Log.pr("Old interactable",to,"reverted to",false)
	## Activate new interactable
	if indeed:
		_current_interactable = to
		_last_interactable = _current_interactable
		Log.pr("New interactable",to,"set to",true,", opening a popout...")
		_open_new_popout(_current_interactable)

func get_current_popout() -> Interactable_Popout:
	return _current_popout
func set_current_popout(to:Interactable_Popout) -> void:
	_current_popout = to
	if _current_popout == null:
		get_current_interactable().interact(false)
		set_current_interactable(get_current_interactable(),false)
	
func has_opened_popout() -> bool:
	return not get_current_popout() == null
	
func _open_new_popout(on:Maze_Interactable) -> void:
	if get_current_popout():
		return
	Log.pr("New popout being created for",on)
	var popout: Interactable_Popout = \
		_POPOUT_SCENE.instantiate()
	_popout_canvas.add_child(popout)
	var mouse_pos: Vector2 = popout.get_global_mouse_position() - Vector2(24,12)
	popout.global_position = mouse_pos
	set_current_popout(popout)
	popout.set_on_what(on)
	var popout_list:ItemList = \
			popout.get_item_list()
	if on is Programmed_Arrow:
		popout.update_items_array(
			popout_list.add_item(
				"Report as bug",_BUG_SMALL,true)
			)
	popout.update_items_array(
		popout_list.add_item(
			"Cancel",_X_SMALL,true)
		)
		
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
			#print("It's OVER: INTERACTABLE ",interactable.name," LOST BY MOUSE")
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
		#if _hovered_interactable is Placeable_MazeIcon:
		#	set_current_interactable(_hovered_interactable,true)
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
