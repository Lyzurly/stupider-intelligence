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
	_ready_visibilities()

func _ready_connections() -> void:
	Manage_Battle.ref.battle_ended.connect(_on_battle_ended)

func _ready_visibilities() -> void:
	_popout_canvas.visible = false
	

func get_current_interactable() -> Maze_Interactable:
	return _current_interactable
func set_current_interactable(to:Maze_Interactable,indeed:bool) -> void:
	if indeed and _current_interactable == to:
		return
	#Log.pr("Popout will react to",to,"being set as the current interactable",indeed)
	## Clear previous interactable
	if _current_interactable:
		_current_interactable = null
		open_interactable_popup(_current_interactable,false)
		Log.pr("New interactable",to,"set to",false)
	## Activate new interactable
	if indeed:
		_current_interactable = to
		_last_interactable = _current_interactable
		#if _current_interactable is Placeable_MazeIcon:
		#	_current_interactable.set_hover_readiness(false)
		Log.pr("New interactable",to,"set to",true)
		Log.pr("Stack:")
		print_stack()
		Log.pr("End Stack.")
		open_interactable_popup(to,true)
	#else:
	#	open_interactable_popup(to,false)
	#	Log.pr("POPOUT DEBUG;",_current_interactable,"became current via",indeed)
	#Log.pr("Popout knows the current interactable is now",_current_interactable,"!")
func get_last_popout() -> Interactable_Popout:
	return _last_popout
func get_current_popout() -> Interactable_Popout:
	return _current_popout
func _set_current_popout(to:Interactable_Popout,indeed:bool) -> void:
	if _current_popout == to:
		if not indeed:
			Log.pr("Setting current popout to",null)
			_last_popout = _current_popout
			_current_popout = null
		return
	Log.pr("Setting current popout to",to)
	_current_popout = to

func open_interactable_popup(on_what:Maze_Interactable,indeed:bool) -> void:
	var current_popout: Interactable_Popout = get_current_popout()
	if current_popout:
		if indeed:
			pass
			#Log.pr("Preventing a duplicate popout!")
		else:
			#Log.pr("Closing popout",current_popout(),"; stack:")
			var interactable: Maze_Interactable = current_popout.get_on_what()
			_set_current_popout(current_popout,false)
			Log.pr("Stack:")
			print_stack()
			Log.pr("End Stack.")
			interactable.set_as_hovered(false)
			current_popout.reset(true)
			set_current_interactable(interactable,false)
		return
	var popout: Interactable_Popout = \
		_POPOUT_SCENE.instantiate()
	Log.pr("Creating a new popout",popout,"...")
	Log.pr("Stack:")
	print_stack()
	Log.pr("End Stack.")
	_popout_canvas.add_child(popout)
	_popout_canvas.visible = indeed
	_set_current_popout(popout,true)
	#Log.pr("Popout canvas visibility is",_popout_canvas.visible,"for popout",popout)
	var mouse_pos: Vector2 = popout.get_global_mouse_position()
	popout.global_position = mouse_pos
	popout.set_on_what(on_what,true)
	if indeed:
		var popout_list:ItemList = \
			popout.get_item_list()
		if on_what is Programmed_Arrow:
			popout.update_items_array(
				popout_list.add_item(
					"Make a bug",_BUG_SMALL,true)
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
