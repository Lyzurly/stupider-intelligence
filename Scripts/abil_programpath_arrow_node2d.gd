class_name Programmed_Arrow extends Placeable_MazeIcon

enum ICONS {
	NONE,
	ARROWS,
	BUG,
}

const _DIR_SWITCH_SENSITIVTY: bool = 6.

@onready var _pawn_seeker_area: Area2D = %PawnSeeker_Area2D

var _my_direction: ActionPawn.DIRECTIONS

func _my_log_type() -> Manage_Maze_Interactables.LOGS:
	return Manage_Maze_Interactables.LOGS.ARROWS
func _my_sprite() -> Node2D:
	return %ArrowSprites
func _my_size_sprite() -> Sprite2D:
	return %Size_Sprite2D

func _ready_instance() -> void:
	_ready_visibility()
	_ready_connections()
	_ready_logging()
	_ready_give_to_cursor()
	
func _ready_visibility() -> void:
	visible = false
	
func _ready_connections() -> void:
	Manage_Abilities.ref.end_turn.connect(_on_end_turn)

func _ready_logging() -> void:
	Manage_Ability_ProgramPath.ref.log_arrow(
		true,self)
		
func _ready_give_to_cursor() -> void:
	if is_placed():
		return
	#if not Manage_Cursor.ref.is_carrying():
		#Manage_Cursor.ref.set_what_to_carry(true,self)
		
func get_my_area() -> Area2D:
	return _pawn_seeker_area
	
func get_my_direction() -> ActionPawn.DIRECTIONS:
	return _my_direction

func _physics_process_instance(_delta: float) -> void:
	_physics_process_check_fatigued()
	_physics_process_track_direction()
	_physics_process_set_readiness()

func _physics_process_check_fatigued() -> void:
	var fatigue: Battle_Fatigue
	if get_who_controls_me() == Battle_Maze_Container.WHO_CONTROLS.PLAYER:
		fatigue = Battle_Maze_Container_Player.ref.get_my_fatigue_node()
	elif get_who_controls_me() == Battle_Maze_Container.WHO_CONTROLS.OPPONENT:
		fatigue = Battle_Maze_Container_Opponent.ref.get_my_fatigue_node()
	if fatigue.does_overlap(get_as_node().global_position):
		pass

func _physics_process_set_readiness() -> void:
	if Manage_Ability_ProgramPath.ref.get_current_arrow() == self \
	and not Manage_Ability_ProgramPath.ref.get_readiness():
		if not is_placed() or not is_pre_placed():
			Manage_Ability_ProgramPath.ref.set_readiness(true)
	
func _physics_process_track_direction() -> void:
	if is_placed():
		return
	if not is_pre_placed():
		return
	
	var input_dir: Vector2 = \
		Input.get_vector(
			"Left","Right","Forward","Backward"
		).normalized()
	
	Manage_Input.ref.program_arrow(input_dir)
	
	var managed_input_dir: Vector2 = \
		Manage_Input.ref.get_managed_programming_input_dir()
	
	if Manage_Input.ref.get_last_input_type() \
	== Manage_Input.INPUTS.KEYBOARD \
	or Manage_Input.ref.get_last_input_type() \
	== Manage_Input.INPUTS.JOYPAD:
		if not managed_input_dir:
			return
		if managed_input_dir.is_equal_approx(Vector2(-1.,0.)):
			_face_dir(ActionPawn.DIRECTIONS.LEFT)
		elif managed_input_dir.is_equal_approx(Vector2(0.,-1.)):
			_face_dir(ActionPawn.DIRECTIONS.UP)
		elif managed_input_dir.is_equal_approx(Vector2(1.,0.)):
			_face_dir(ActionPawn.DIRECTIONS.RIGHT)
		elif managed_input_dir.is_equal_approx(Vector2(0.,1.)):
			_face_dir(ActionPawn.DIRECTIONS.DOWN)
			
	elif Manage_Input.ref.get_last_input_type() \
	== Manage_Input.INPUTS.MOUSE:
		var mouse_pos: Vector2 = get_global_mouse_position()
		var me: Node2D = get_as_node()
		me.look_at(mouse_pos)
		var rot_wrapped: float = \
			wrap(rad_to_deg(
				me.rotation),-180.,180.
				)
		if rot_wrapped < -135. or rot_wrapped > 135.:
			_face_dir(ActionPawn.DIRECTIONS.LEFT)
		elif rot_wrapped > -135. and rot_wrapped < -45.:
			_face_dir(ActionPawn.DIRECTIONS.UP)
		elif rot_wrapped > -45 and rot_wrapped < 46.:
			_face_dir(ActionPawn.DIRECTIONS.RIGHT)
		elif rot_wrapped > 45. and rot_wrapped < 135.:
			_face_dir(ActionPawn.DIRECTIONS.DOWN)

func _face_dir(which:ActionPawn.DIRECTIONS) -> void:
	var rot_snapped: float
	match which:
		ActionPawn.DIRECTIONS.LEFT:
			rot_snapped = -180.
			_my_direction = \
				ActionPawn.DIRECTIONS.LEFT
		ActionPawn.DIRECTIONS.UP:
			rot_snapped = -90.
			_my_direction = \
				ActionPawn.DIRECTIONS.UP
		ActionPawn.DIRECTIONS.RIGHT:
			rot_snapped = 0.
			_my_direction = \
				ActionPawn.DIRECTIONS.RIGHT
		ActionPawn.DIRECTIONS.DOWN:
			rot_snapped = 90.
			_my_direction = \
				ActionPawn.DIRECTIONS.DOWN
			
	var me: Node2D = get_as_node()
	me.rotation = deg_to_rad(rot_snapped)
	
func _on_end_turn() -> void:
	if is_placed():
		return
	if get_who_controls_me() \
	== Battle_Maze_Container.WHO_CONTROLS.OPPONENT:
		return
	
	Manage_Ability_ProgramPath.ref.log_arrow(
		false,self)
	queue_free()

## Whether or not we can interact with a placed arrow, and if so, how do we know its interactable?
func _on_instance_hovered(indeed:bool) -> void:
	var held_arrow:Programmed_Arrow = Manage_Ability_ProgramPath.ref.get_current_arrow()
	if not held_arrow:
		return
	if held_arrow.is_pre_placed():
		return
	if not is_placed():
		return
	if not _hover_ready:
		return
	var popout: Interactable_Popout = \
		Manage_Maze_Interactables.ref.get_current_popout()
	if popout:
		var interactable: Maze_Interactable = \
			popout.get_on_what()
		if not indeed:
			Log.pr("Considering blocking the",indeed,"hover on",self,"if the popout's from",interactable,"...")
		if interactable == self:
			if not indeed:
				Log.pr("Blocking the",indeed,"hover on",self)
			return
		else:
			Log.pr("Hover on",self,"via popout",popout,"is allowed during",indeed,"! That popout is on",Interactable_Popout)
			Manage_Maze_Interactables.ref.open_interactable_popup(self,true)
		
	#TODO: I need you to make a hovered arrow be movable via arrow keys or clicking on the arrow while hovered
	#TODO: That should also work when in the preplacing state
	#TODO: NOTE that this is going to be a future skill upgrade
	#NOTE: Being in preplacing could be more clear somehow! Maybe actual words esp at the bottom in the gameplay menu instead of arrow count for a sec?
	
	var arrow: Programmed_Arrow = \
		Manage_Ability_ProgramPath.ref.get_current_arrow()
	arrow.lock_currently_held_placeable(indeed)
	_set_interact_readiness(indeed)
	Manage_MazeActionIcons.ref.zoom_hover(
			indeed,self)
	if is_interact_ready():
		_on_instance_interacted_with(true)
	#else:
	#	_on_instance_interacted_with(false)
		
func _on_instance_interacted_with(indeed:bool) -> void:
	#Log.pr("POPOUT DEBUG; interacting with",self,"stack:")
	#print_stack()
	Manage_Maze_Interactables.ref.set_current_interactable(self,indeed)
