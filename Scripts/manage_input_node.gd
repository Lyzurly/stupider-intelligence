class_name Manage_Input extends Node
static var ref: Manage_Input
func _init() -> void:
	ref = self

signal pressed_key(keycode:Key)
signal moved_mouse()

signal walking_action_pressed	

signal skip_begun
signal skip_confirmed
signal skip_cancelled

signal advance_cutscene_stage

var _last_input: INPUTS = INPUTS.NONE
enum INPUTS {
	NONE,
	KEYBOARD,
	MOUSE,
	JOYPAD
}

const _CUTSCENE_END_DELAY_LENGTH: float = 1.3
var _delaying_for_cutscene:bool = false

var _walking_input_dir: Vector2
var _navigating_input_dir: Vector2
var _programming_input_dir: Vector2
var _skip_label: Label

#region "Camera" rotation ======================
const _ROT_MIN: float = -45.
const _ROT_MAX: float = 315
var _rot_amount: float = 0. # dir represented by lerp b/n -1 to 1
#endregion -------------------------------------

var _skip_confirmed: bool = false
var _holding_skip: bool = false
var _hold_skip_progress: float = 0.
const _SKIP_HOLD_LENGTH: float = 1.

func _physics_process(delta: float) -> void:
	if _holding_skip:
		_hold_skip_progress += delta
		var progress_countdown: float = \
			_SKIP_HOLD_LENGTH - _hold_skip_progress
		
		var skip_countdown: String = "%1.1f" % progress_countdown
		if _skip_label:
			_skip_label.text = "Hold to skip in ... " + skip_countdown
			
		if _hold_skip_progress >= _SKIP_HOLD_LENGTH:
			print("Skip confirmed! (Text was on label ",_skip_label,")")
			Manage_Cinematics.ref.set_skip_desirability()
			skip_confirmed.emit()
			_skip_confirmed = true
			_skip_label.text = "Skip in progress..."
			_hold_skip_progress = 0.
			_holding_skip = false
			_skip_label = null

func get_last_input_type() -> INPUTS:
	return _last_input
func _set_which_input_type(event:InputEvent) -> void:
	if event is InputEventMouseButton:
		#print("mouse")
		_last_input = INPUTS.MOUSE
	elif event is InputEventJoypadButton \
	or event is InputEventJoypadMotion:
		#print("joypad")
		_last_input = INPUTS.JOYPAD
	elif event is InputEventKey:
		#print("key")
		_last_input = INPUTS.KEYBOARD
	elif abs(Input.get_last_mouse_velocity().x) > 10. \
	or abs(Input.get_last_mouse_velocity().y) < 10.:
		#print("mouse")
		_last_input = INPUTS.MOUSE
			
func _input(event: InputEvent) -> void:
	_set_which_input_type(event)
	if is_delaying_for_cutscene() \
	or is_walking():
		return
		
	_input_pressed_key(event)
	
	if Input.is_action_just_pressed("Clockwise") \
	or Input.is_action_just_pressed("CounterClockwise"):
		#_set_new_level_rotation()
		pass
	elif Input.is_action_just_pressed("Pause"):
		_handle_pause()
	
	#print("Input is happening...", event)
	if Input.is_action_just_pressed("Action"):
		print("Action pressed...")
		if Manage_Walking.ref.is_state(
		Manage_Walking.STATES.OVERWORLD) \
		or Manage_Walking.ref.is_state(
		Manage_Walking.STATES.UNDERWORLD):
			walking_action_pressed.emit()
		elif Manage_Game.ref.is_state(Manage_Game.STATES.BATTLE):
			if _can_select_popout_item():
				_select_popout_item()
			elif _can_place_arrow():
				_place_arrow(true)
			elif _can_interact_with_an_arrow():
				_interact_with_arrow(true)
			elif _can_uninteract_with_arrow():
				_interact_with_arrow(false)
			elif Manage_Ability_FightBug.ref.is_hovering_a_bug():
				_fight_a_bug()
		elif Manage_Walking.ref.is_state(Manage_Walking.STATES.CUTSCENE):
			_advance_stage_if_ready()
		#elif some other action action
		#elif some other action action
	elif Input.is_action_just_pressed("Action2"):
		if Manage_Game.ref.is_state(Manage_Game.STATES.BATTLE):
			if _can_place_arrow():
				_place_arrow(false)
			elif _can_uninteract_with_arrow():
				_interact_with_arrow(false)
		
	if Input.is_action_just_pressed("Skip") \
	and Manage_Game.ref.is_state(Manage_Game.STATES.CINEMATIC) \
	and not _skip_confirmed:
		print("Skip initiated!")
		skip_begun.emit()
		_holding_skip = true
	
	if Input.is_action_just_released("Skip") \
	and _holding_skip and not _skip_confirmed:
		print("Skip cancelled! (Text was on label ",_skip_label,")")
		skip_cancelled.emit()
		_hold_skip_progress = 0.
		_holding_skip = false
		_skip_label = null

#region Input device detection ==========================
func _input_pressed_key(event:InputEvent) -> void:
	if event is InputEventKey \
	and not _doing_text_entry():
		pressed_key.emit(event.keycode)
func _input_moved_mouse(event:InputEvent) -> void:
	if event is InputEventMouseMotion:
		moved_mouse.emit()
#endregion -----------------------------------------

#region State checkers =============================
func _doing_text_entry() -> bool:
	return \
	Manage_Menus.ref.is_state(
	Manage_Menus.STATES.CREATE_PARTY)

func _is_walking_overworld_underworld() -> bool:
	return \
	Manage_Walking.ref.is_state(
	Manage_Walking.STATES.OVERWORLD) \
	or Manage_Walking.ref.is_state(
	Manage_Walking.STATES.UNDERWORLD)

func _is_paused() -> bool:
	return \
	Manage_Menus.ref.is_state(
	Manage_Menus.STATES.PAUSE)
	
func _is_battle_gameplay() -> bool:
	return Manage_Battle.ref.is_state(
	Manage_Battle.STATES.GAMEPLAY)
	
#endregion ------------------------------------------

#region Menu inputs =================================
func _handle_pause() -> void:
	if _is_walking_overworld_underworld() \
	or _is_paused():
		Manage_Menus.ref.change_state(Manage_Menus.STATES.PAUSE)
#endregion -----------------------------------------

#region Cinematics ========================
func show_skip_info(on_what:Label) -> void:
	print("Skip info will show on ",_skip_label)
	_skip_label = on_what
	
#endregion --------------------------------

#region Cutscenes ========================
func _advance_stage_if_ready() -> void:
	advance_cutscene_stage.emit()
func is_delaying_for_cutscene() -> bool:
	return _delaying_for_cutscene
func cutscene_end_delay() -> void:
	_delaying_for_cutscene = true
	var timer: Timer = Timer.new()
	add_child(timer)
	timer.one_shot = true
	timer.start(_CUTSCENE_END_DELAY_LENGTH)
	if not timer.timeout.is_connected(_on_cutscene_end_delay_timeout.bind(timer)):
		timer.timeout.connect(_on_cutscene_end_delay_timeout.bind(timer))
func _on_cutscene_end_delay_timeout(timer:Timer) -> void:
	_delaying_for_cutscene = false
	timer.queue_free()
	
	
#endregion --------------------------------


func _can_select_popout_item() -> bool:
	return Manage_Maze_Interactables.ref.has_opened_popout()
func _select_popout_item() -> void:
	var array: Array[Interactable_PopoutItem] = Manage_Maze_Interactables.ref.get_current_popout().get_item_list().get_list()
	
	for item in array:
		if item.is_hovered():
			item.press_me()

#region Ability: Programming =======================
func _is_programming() -> bool:
	var arrow: Programmed_Arrow = Manage_Ability_ProgramPath.ref.get_current_arrow()
	if arrow \
	and Manage_Ability_ProgramPath.ref.is_doing() \
	and Manage_Ability_ProgramPath.ref.get_readiness() \
	and _is_battle_gameplay():
		#Log.pr("INPUTARROW: is currently programming yes")
		return true
	#Log.pr("INPUTARROW: is NOT currently programming no")
	return false

func _can_place_arrow() -> bool:
	var held_arrow: Programmed_Arrow = Manage_Ability_ProgramPath.ref.get_current_arrow()
	if _is_programming() and held_arrow.is_placeable() \
	and not Manage_Maze_Interactables.ref.has_opened_popout():
		#Log.pr("INPUTARROW: can place arrow yes")
		return true
	#Log.pr("INPUTARROW: can NOT place arrow no")
	return false

#func _can_cycle_through_arrows() -> bool:
#	if _is_programming():
#		if Manage_Ability_ProgramPath.ref.get_current_arrow(). 

func _cycle_through_arrows() -> void:
	pass
	
func _can_interact_with_an_arrow() -> bool:
	#Log.pr("INPUTARROW: Arrow interact intiated...")
	var held_arrow: Programmed_Arrow = Manage_Ability_ProgramPath.ref.get_current_arrow()
	var hovered_area: Action_Area = Manage_Action_Areas.ref.get_currently_hovered()
	if not hovered_area:
		return false
	var hovered_arrow: Programmed_Arrow = hovered_area.get_placeable()
	if not hovered_arrow:
		return false
	if _is_programming() and not held_arrow.is_placeable() and hovered_arrow.is_interact_ready():
		#Log.pr("INPUTARROW: can interact with placed arrow yes")
		return true
	#Log.pr("INPUTARROW: can NOT interact with placed arrow no")
	#Log.pr("INPUTARROW: Is interact ready?",hovered_arrow.is_interact_ready())
	return false
func _can_uninteract_with_arrow(is_action_2:bool=false) -> bool:
	var hovered_arrow: Programmed_Arrow = Manage_Maze_Interactables.ref.get_current_interactable()
	if not hovered_arrow:
		return false
	if _is_programming() and hovered_arrow.is_interacting():
		if is_action_2 or not hovered_arrow.is_hovered():
			return true
	return false
	
func _interact_with_arrow(indeed:bool) -> void:
	var arrow: Programmed_Arrow = \
		Manage_Ability_ProgramPath.ref.get_current_arrow()
	if arrow.is_placed():
		arrow.interact(indeed)
		#arrow.set_as_hovered(indeed)
	
func _place_arrow(indeed:bool) -> void:
	if not Manage_Cursor.ref.is_hover_state(
	Manage_Cursor.HOVERING.ACTION_AREA_TILE):
		return
	if indeed:
		Log.pr("Arrow placement attempted...")
		var arrow: Programmed_Arrow = \
			Manage_Ability_ProgramPath.ref.get_current_arrow()
		if arrow.is_placed():
			return
		Manage_Ability_ProgramPath.ref.set_readiness(false)
	
		Manage_MazeActionIcons.ref.place_held_placeable(arrow,true)
		print("Input tried placing arrow ",arrow,"!")
	else:
		print("Input tried UNplacing arrow ",null,"!")
		return

func program_arrow(input_dir:Vector2) -> void:
	if not Manage_Ability_ProgramPath.ref.get_current_arrow():
		return
	if not Manage_Ability_ProgramPath.ref.get_current_arrow().is_pre_placed():
		return
	_programming_input_dir = input_dir
func get_managed_programming_input_dir() -> Vector2:
	return _programming_input_dir

#endregion -----------------------------------------

func _fight_a_bug() -> void:
	print("Input manager is allowing a bug fight...")
	Manage_Ability_FightBug.ref.fight_bug()

func navigate(input_dir:Vector2) -> void:
	if not Manage_Abilities.ref.get_current() == Manage_Abilities.ABILITIES.Navigate:
		return
	_navigating_input_dir = input_dir
func get_managed_navigation_input_dir() -> Vector2:
	return _navigating_input_dir

#region Walking Over/Underworld inputs ==============
func is_walking() -> bool:
	return \
	_is_walking_overworld_underworld() \
	and not _walking_input_dir == Vector2.ZERO
	
func walk(input_dir:Vector2) -> void:
	if not _is_walking_overworld_underworld():
		return
	_walking_input_dir = input_dir
func get_managed_walking_input_dir() -> Vector2:
	return _walking_input_dir

func _set_new_level_rotation() -> void:
	var clamprot: float = 0.
	if not _is_walking_overworld_underworld():
		return
		
	if Input.is_action_just_pressed("Clockwise"):
			_rot_amount = 1.
	elif Input.is_action_just_pressed("CounterClockwise"):
			_rot_amount = -1.
	else:
		return
	
	clamprot = clamp(
			Level_Container.ref.get_level_rotation().y \
									+ _rot_amount,
			_ROT_MIN,_ROT_MAX)
	
	if clamprot < _ROT_MIN:
		clamprot = _ROT_MAX
	elif clamprot > _ROT_MAX:
		clamprot = _ROT_MIN 
	
	Level_Container.ref.input_rotation(clamprot)
#endregion --------------------------------------------
