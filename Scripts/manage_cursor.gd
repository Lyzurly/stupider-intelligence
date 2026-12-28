class_name Manage_Cursor extends Node
static var ref: Manage_Cursor
func _init() -> void:
	ref = self
	
signal hoverable_unhovered(which:Hoverable_CanvasItem)
	
var _currently_via: Hoverable_CanvasItem = null
var _previously_via: Hoverable_CanvasItem = null
var _currently_hovering: HOVERING = HOVERING.NOTHING	
var _previously_hovering: HOVERING = HOVERING.NOTHING
enum HOVERING {
	NOTHING,
	LOWER_BATTLE_MENU,
	OPPONENT_MAZE,
	PLAYER_MAZE,
	ACTION_AREA_TILE,
	WIN_AREA_TILE,
	}

var _is_locked: bool = false
var _locked_pos: Vector2 = Vector2.ZERO
var _carrying_what: CanvasItem

func _physics_process(_delta:float) -> void:
	_physics_process_monitor_hover_state()
	#_physics_process_keep_carrying()

func _physics_process_monitor_hover_state() -> void:
	if not _currently_via:
		return
	var via_untyped: Variant = _currently_via
	if via_untyped is Programmed_Arrow:
		if via_untyped.is_pre_placed():
			return
	if not is_inside_hoverable(_currently_via):
		
		#region Debug for mouse, delete later ==========================================
		#var mouse_position: Vector2 = _currently_via.get_local_mouse_position()
		#var _currently_via_rect: Rect2 = \
			#_currently_via.get_my_rectangle()
		#var abs_rect: Rect2 = \
			#Rect2(
				#_currently_via_rect.position,
				#_currently_via_rect.size
				#)
		#print("\n",_currently_via.name, "is not seen by mouse based on these values:")
		#print(_currently_via.name,"\n",abs_rect,"\nat ",mouse_position,"?")
		#endregion --------------------------------------------------------------------
		
		change_hover_state(HOVERING.NOTHING,null)

#func _physics_process_keep_carrying() -> void:
	#if is_carrying():
		#var what: CanvasItem = get_what_is_carried()
		#what.global_position = what.get_global_mouse_position()
func is_locked() -> bool:
	return _is_locked
func lock(
indeed:bool,
by:Node2D ##Determines the stored mouse position
) -> void:
	print("Cursor lock state is: ",indeed)
	_is_locked = indeed
	if indeed:
		_locked_pos = by.get_global_mouse_position()
	else:
		_locked_pos = Vector2.ZERO

func is_hover_state(which:HOVERING) -> bool:
	return _currently_hovering == which
func change_hover_state(to:HOVERING,via:Hoverable_CanvasItem) -> void:
	var change_approved: bool = false if is_locked() else true
	if not change_approved:
		return
		
	match to:
		HOVERING.NOTHING:
			change_approved = _check_nothing()
		HOVERING.LOWER_BATTLE_MENU:
			change_approved = _check_lower_battle_menu()
		HOVERING.OPPONENT_MAZE:
			change_approved = _check_opponent_maze()
		HOVERING.PLAYER_MAZE:
			change_approved = _check_player_maze()
		HOVERING.ACTION_AREA_TILE, \
		HOVERING.WIN_AREA_TILE:
			change_approved = _check_action_area_tile()
	
	if change_approved:
		print("\n")
		print_rich("\t\t[font_size=20][b]CURSOR STATE CHANGE ----->")
		_previously_via = _currently_via
		set_hovered_item(via)
		match to:
			HOVERING.NOTHING:
				_on_nothing()
			HOVERING.LOWER_BATTLE_MENU:
				_on_lower_battle_menu()
			HOVERING.OPPONENT_MAZE:
				_on_opponent_maze()
			HOVERING.PLAYER_MAZE:
				_on_player_maze()
			HOVERING.ACTION_AREA_TILE, \
			HOVERING.WIN_AREA_TILE:
				_on_action_area_tile(_currently_via)

		_previously_hovering = _currently_hovering
		_currently_hovering = to
		
		print_rich("\t\t\t[font_size=20][color=c7b456ff](CURRENT) : [b]",HOVERING.find_key(_currently_hovering))
		
		print_rich("\t\t\t\t[font_size=20][i] VIA [b]",_currently_via)
		
		print_rich("\t\t[font_size=20][b]<----- CURSOR STATE CHANGE")
		print("\n")
		
		match _previously_hovering:
			HOVERING.NOTHING:
				_on_previously_nothing()
			HOVERING.LOWER_BATTLE_MENU:
				_on_previously_lower_battle_menu()
			HOVERING.OPPONENT_MAZE:
				_on_previously_opponent_maze()
			HOVERING.PLAYER_MAZE:
				_on_previously_player_maze()
			HOVERING.ACTION_AREA_TILE, \
			HOVERING.WIN_AREA_TILE:
				_on_previously_action_area_tile(_previously_via)

func set_hovered_item(to:Hoverable_CanvasItem) -> void:
	_currently_via = to

func get_hovered_item() -> Hoverable_CanvasItem:
	return _currently_via

func is_hovered_via(what:Hoverable_CanvasItem) -> bool:
	return _currently_via == what
		
func is_carrying() -> bool:
	return is_instance_valid(_carrying_what)
	
func get_what_is_carried() -> CanvasItem:
	return _carrying_what
	
func set_what_to_carry(indeed:bool,what:CanvasItem) -> void:
	if indeed:
		_carrying_what = what 
	else:
		if what == _carrying_what:
			_carrying_what = null

func is_inside_hoverable(hoverable:Hoverable_CanvasItem) -> bool:
	var mouse_position: Vector2 = hoverable.get_local_mouse_position()
	
	var hoverable_rect: Rect2 = \
		hoverable.get_my_rectangle()
	var abs_rect: Rect2 = \
		Rect2(
			hoverable_rect.position,
			hoverable_rect.size
			)
		
	#print("\n",hoverable.name,"\n",abs_rect,"\nat ",mouse_position,"?")
	return abs_rect.has_point(mouse_position)
	
	

func _check_nothing() -> bool:
	if is_hover_state(HOVERING.NOTHING):
		return false
	return true
func _on_nothing() -> void:
	set_hovered_item(null)
	Manage_MazeActionIcons.ref.held_icons_visibility(false)
	hoverable_unhovered.emit(_previously_via)
func _on_previously_nothing() -> void:
	pass

func _check_lower_battle_menu() -> bool:
	if is_hover_state(HOVERING.LOWER_BATTLE_MENU):
		return false
	return true
func _on_lower_battle_menu() -> void:
	pass
func _on_previously_lower_battle_menu() -> void:
	pass
	
func _check_opponent_maze() -> bool:
	if is_hover_state(HOVERING.OPPONENT_MAZE):
		return false
	return true
func _on_opponent_maze() -> void:
	pass
func _on_previously_opponent_maze() -> void:
	pass
	
func _check_player_maze() -> bool:
	if is_hover_state(HOVERING.PLAYER_MAZE):
		return false
	return true
func _on_player_maze() -> void:
	pass
func _on_previously_player_maze() -> void:
	pass

func _check_action_area_tile() -> bool:
	if is_hover_state(HOVERING.ACTION_AREA_TILE) \
	or is_hover_state(HOVERING.WIN_AREA_TILE):
		
		##WARNING: This is a bit of a copout when things aren't working
		#if not _currently_via:
		#	return false
		
		if is_hovered_via(_currently_via):
			##NOTE: Getting an error here?
			##NOTE: You might be destroying the maze before switching from Action Area state.
			return false
	
	if Manage_Maze_Interactables.ref.get_current_popout():
		#Log.pr("Action Area hover DENIED due to popout")
		return false
	return true
func _on_action_area_tile(
via:Hoverable_CanvasItem
) -> void:
	print("Action area tile hovered")
	var action_area:Action_Area = via as Action_Area
	Manage_Action_Areas.ref.set_currently_hovered(
		action_area)
func _on_previously_action_area_tile(
via:Hoverable_CanvasItem
) -> void:
	print("Action area tile UNHOVERED")
	var action_area:Action_Area = via as Action_Area
	action_area.highlight(false)

#region State-specific public funcs ========
func action_area_highlight(indeed:bool) -> void:
	if not is_hover_state(HOVERING.ACTION_AREA_TILE) or \
	not is_hover_state(HOVERING.WIN_AREA_TILE):
		return
	if _currently_via is Action_Area:
		_currently_via.highlight(indeed)
#endregion ---------------------------------
