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
	_physics_process_track_direction()
	_physics_process_set_readiness()
	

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
		
	var mouse_velocity: Vector2 = Input.get_last_mouse_velocity()
	
	if abs(mouse_velocity.x) < 3. \
	or abs(mouse_velocity.y) < 3.:
		return
	
	if abs(mouse_velocity.x) > abs(mouse_velocity.y):
		if mouse_velocity.x > 0:
			_my_direction = \
				ActionPawn.DIRECTIONS.RIGHT
			self.rotation = deg_to_rad(90.)
		elif mouse_velocity.x < 0:
			_my_direction = \
				ActionPawn.DIRECTIONS.LEFT
			self.rotation = deg_to_rad(-90.)
	else:
		if mouse_velocity.y < 0:
			_my_direction = \
				ActionPawn.DIRECTIONS.UP
			self.rotation = deg_to_rad(0.)
		elif mouse_velocity.y > 0:
			_my_direction = \
				ActionPawn.DIRECTIONS.DOWN
			self.rotation = deg_to_rad(180.)

func _on_end_turn() -> void:
	if is_placed():
		return
	if get_who_controls_me() \
	== Battle_Maze_Container.WHO_CONTROLS.OPPONENT:
		return
	
	Manage_Ability_ProgramPath.ref.log_arrow(
		false,self)
	queue_free()

func _on_instance_hovered(indeed:bool) -> void:
	if not is_placed():
		return
	if not _hover_ready:
		return
		
	#TODO: I need you to make a hovered arrow be movable via arrow keys or clicking on the arrow while hovered
	#TODO: That should also work when in the preplacing state
	#TODO: NOTE that this is going to be a future skill upgrade
	#NOTE: Being in preplacing could be more clear somehow! Maybe actual words esp at the bottom in the gameplay menu instead of arrow count for a sec?
	
	if indeed:
		Manage_Ability_ProgramPath.ref.get_current_arrow().lock_use(true)
	else:
		Manage_Ability_ProgramPath.ref.get_current_arrow().lock_use(true)
	
	Manage_MazeActionIcons.ref.zoom_hover(
		true,self)
