class_name Programmed_Arrow extends Maze_Interactable

const _DIR_SWITCH_SENSITIVTY: bool = 6.

@onready var _pawn_seeker_area: Area2D = %PawnSeeker_Area2D
@onready var _arrow_sprites: Node2D = %ArrowSprites
@onready var _prearrow_sprites: Node2D = %PreArrowSprites

var _is_pre_placed: bool = false
var _is_placed: bool = false
var _my_direction: ActionPawn.DIRECTIONS

func _my_log_type() -> Manage_Maze_Interactables.LOGS:
	return Manage_Maze_Interactables.LOGS.ARROWS
func _my_sprite() -> Sprite2D:
	return %Size_Sprite2D

func _ready_instance() -> void:
	_ready_connections()
	_ready_action_area()
	_ready_logging()
	_ready_give_to_cursor()
	
func _ready_connections() -> void:
	Manage_Abilities.ref.end_turn.connect(_on_end_turn)

func _ready_action_area() -> void:
	Manage_Cursor.ref.action_area_highlight(false)

func _ready_logging() -> void:
	Manage_Ability_ProgramPath.ref.log_arrow(
		true,self)
		
func _ready_give_to_cursor() -> void:
	if is_placed():
		return
	#if not Manage_Cursor.ref.is_carrying():
		#Manage_Cursor.ref.set_what_to_carry(true,self)

func is_pre_placed() -> bool:
	return _is_pre_placed
func is_placed() -> bool:
	return _is_placed 

func place_me(indeed:bool) -> void:
	assert(not is_placed(),"WHOA whoa why we able to place a placed arrow lmao")
	if indeed:
		print("Trying to place ",name,"...")
	else:
		print("Trying to UNPLACE ",name,"...")
	if not visible:
		return
	if is_pre_placed():
		if indeed: ## Action1
			print(name," is pre-placed; Placing!")
			_is_pre_placed = false
			_is_placed = true
			#Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			Manage_Cursor.ref.lock(false,_get_as_node())
			Manage_Ability_ProgramPath.ref.update_arrow_limit(-1)
		else: ## Action2
			print(name," is pre-placed; Un-Pre-Placing!")
			_is_pre_placed = false
			_arrow_sprites.visible = false
			_prearrow_sprites.visible = true
			#Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			Manage_Cursor.ref.lock(false,_get_as_node())
			
	else: ## Neither placed not pre-placed
		if indeed:
			print(name,"is not pre-placed; Pre-Placing!")
			#Input.mouse_mode = Input.MOU SE_MODE_CAPTURED
			Manage_Cursor.ref.lock(true,_get_as_node())
			_is_pre_placed = true
			_arrow_sprites.visible = true
			_prearrow_sprites.visible = false
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			Manage_Cursor.ref.action_area_highlight(false)
		else: ## Try removing a placed arrow
			pass
			#Manage_Ability_ProgramPath.ref.remove_arrow()
			
func get_my_area() -> Area2D:
	return _pawn_seeker_area
	
func get_my_direction() -> ActionPawn.DIRECTIONS:
	return _my_direction
	
func _physics_process_instance(_delta: float) -> void:
	_physics_process_handle_visibility()
	_physics_process_track_direction()
	_physics_process_set_readiness()
	
func _physics_process_handle_visibility() -> void:
	if is_placed():
		return
	if Manage_Cursor.ref.is_hover_state(
	Manage_Cursor.HOVERING.ACTION_AREA_TILE):
		visible = true
		if not is_pre_placed():
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		self.position = \
			Manage_Cursor.ref.get_hovered_item().global_position
	else:
		if is_pre_placed():
			return
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		visible = false

func _physics_process_set_readiness() -> void:
	if Manage_Ability_ProgramPath.ref.get_current_arrow() == self \
	and not is_placed() \
	and not Manage_Ability_ProgramPath.ref.get_readiness():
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
	_zoom_hover(indeed)
