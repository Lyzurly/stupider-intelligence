class_name Programmed_Arrow extends Node2D

const _DIR_SWITCH_SENSITIVTY: bool = 6.

@onready var _pawn_seeker_area: Area2D = %PawnSeeker_Area2D

var _who_controls_me: Battle_Maze_Container.WHO_CONTROLS
var _is_placed: bool = false
var _my_direction: ActionPawn.DIRECTIONS

func _ready() -> void:
	_ready_connections()
	_ready_logging()
	_ready_give_to_cursor()
	
func _ready_connections() -> void:
	Manage_Abilities.ref.end_turn.connect(_on_end_turn)

func _ready_logging() -> void:
	Manage_Ability_ProgramPath.ref.log_arrow(
		true,self)
		
func _ready_give_to_cursor() -> void:
	if is_placed():
		return
	if not Manage_Cursor.ref.is_carrying():
		Manage_Cursor.ref.set_what_to_carry(true,self)
		
func _get_who_controls() -> Battle_Maze_Container.WHO_CONTROLS:
	return _who_controls_me
#func set_who_controls(who:Battle_Maze_Container.WHO_CONTROLS) -> void:
	#_who_controls_me = who

func is_placed() -> bool:
	return _is_placed 

func place_me() -> void:
	if Manage_Cursor.ref.is_carrying() \
	and Manage_Cursor.ref.get_what_is_carried() == self:
		_is_placed = true
		Manage_Cursor.ref.set_what_to_carry(false,self)
	
func get_my_area() -> Area2D:
	return _pawn_seeker_area
	
func get_my_direction() -> ActionPawn.DIRECTIONS:
	return _my_direction
	
func _physics_process(_delta: float) -> void:
	_physics_process_handle_visibility()
	_physics_process_track_direction()
	_physics_process_set_readiness()
	
func _physics_process_handle_visibility() -> void:
	if is_placed():
		return
	if Manage_Cursor.ref.is_hover_state(
	Manage_Cursor.HOVERING.PLAYER_MAZE):
		visible = true
	else:
		visible = false

func _physics_process_set_readiness() -> void:
	if Manage_Ability_ProgramPath.ref.get_current_arrow() == self \
	and not is_placed() \
	and not Manage_Ability_ProgramPath.ref.get_readiness():
		Manage_Ability_ProgramPath.ref.set_readiness(true)
	
func _physics_process_track_direction() -> void:
	if is_placed():
		return
		
	var mouse_velocity: Vector2 = Input.get_last_mouse_velocity()
	
	if abs(mouse_velocity.x) < 6. \
	or abs(mouse_velocity.y) < 6.:
		return	
	
	if abs(mouse_velocity.x) > abs(mouse_velocity.y):
		if mouse_velocity.x > 0:
			_my_direction = \
				ActionPawn.DIRECTIONS.RIGHT
			rotation = deg_to_rad(90.)
		elif mouse_velocity.x < 0:
			_my_direction = \
				ActionPawn.DIRECTIONS.LEFT
			rotation = deg_to_rad(-90.)
	else:
		if mouse_velocity.y < 0:
			_my_direction = \
				ActionPawn.DIRECTIONS.UP
			rotation = deg_to_rad(0.)
		elif mouse_velocity.y > 0:
			_my_direction = \
				ActionPawn.DIRECTIONS.DOWN
			rotation = deg_to_rad(180.)

func _on_end_turn() -> void:
	if is_placed():
		return
	if _get_who_controls() \
	== Battle_Maze_Container.WHO_CONTROLS.OPPONENT:
		return
	
	Manage_Ability_ProgramPath.ref.log_arrow(
		false,self)
	queue_free()
