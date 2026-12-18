class_name ActionPawn extends CharacterBody2D

@onready var _pawn_sprite_animation_player: AnimationPlayer = %PawnSprite_AnimationPlayer

@onready var _ray_back: RayCast2D = %RayCast_Back
@onready var _ray_forward: RayCast2D = %RayCast_Forward
@onready var _ray_left: RayCast2D = %RayCast_Left
@onready var _ray_right: RayCast2D = %RayCast_Right

@onready var _boost_timer: Timer = %Boost_Timer
@onready var _center_overlap_area: Area2D = %Center_Overlap_Area2D

@onready var _sprite: Node2D = %Sprites_Node2D
@onready var _rotator_sprite: Node2D = %RotatorSprite_STRETCHED_Node2D
@onready var _vert_flipper_sprite: Node2D = %Vert_FlipperSprite_STRETCHED_Node2D
@onready var _horiz_flipper_sprite: Node2D = %Horiz_FlipperSprite_STRETCHED_Node2D

@onready var _nav_agent: NavigationAgent2D = %NavigationAgent2D

var _previous_direction: DIRECTIONS
var _current_direction: DIRECTIONS = DIRECTIONS.UP
enum DIRECTIONS {
	UP,DOWN,LEFT,RIGHT
}
@onready var _debug_label: Label = %Debug_Label

const _speed_boost_duration: float = 1.

const _SPEED_BOOSTED = 170.
const _SPEED = 50.0
var _speed = _SPEED

var _opponent_ai_timer: Timer

const _JUMP_VELOCITY = -400.0

var _who_controls_me: Battle_Maze_Container.WHO_CONTROLS = \
	Battle_Maze_Container.WHO_CONTROLS.NONE
	
var _seen_action_area: Action_Area

const _APPROX_TARGET_DISTANCE: float = .1
var _is_wandering: bool = true
var _current_target: Vector2 = Vector2.ZERO
var _next_nav_pos: Vector2 = Vector2.ZERO

var _is_atop_arrow:bool = false

func _ready() -> void:
	_ready_who_controls()
	_ready_timers()
	_ready_connections()
	_ready_start_pos()
	print("action pawn ready")

func _ready_who_controls() -> void:
	var owner_node: Node = get_owner()
	
	if owner_node is Battle_Maze_Container:
		_who_controls_me = owner_node.get_who_controls_me()
		if _who_controls_me == Battle_Maze_Container.WHO_CONTROLS.PLAYER:
			Manage_PlayerActionPawn.ref.set_current_action_pawn(
				self)

func _ready_timers() -> void:
	_boost_timer.one_shot = true
	if _who_controls_me == Battle_Maze_Container.WHO_CONTROLS.OPPONENT:
		_opponent_ai_timer = Timer.new() 
		add_child(_opponent_ai_timer)
		_opponent_ai_timer.start(7)
		_opponent_ai_timer.timeout.connect(_on_ai_timer_timeout)
		
func _ready_connections() -> void:
	if _who_controls_me == Battle_Maze_Container.WHO_CONTROLS.OPPONENT:
		return
	Manage_Abilities.ref.ability_chosen.connect(
		_on_ability_chosen)
	Manage_Abilities.ref.ability_ended.connect(
		_on_ability_ended)
		
	_boost_timer.timeout.connect(_on_boost_timeout)
	_center_overlap_area.area_entered.connect(
		_on_area_entered)
		
func _ready_start_pos() -> void:
	var start_pos: Vector2 = \
		Manage_PlayerActionPawn.ref.get_current_maze_entrance_pos()
		
	global_position = start_pos

func destroy() -> void:
	queue_free()

func get_who_controls_me() -> Battle_Maze_Container.WHO_CONTROLS:
	return _who_controls_me

func _set_current_direction(to:DIRECTIONS) -> void:
	_previous_direction = _current_direction
	_current_direction = to
func get_current_direction() -> DIRECTIONS:
	return _current_direction
func _get_previous_direction() -> DIRECTIONS:
	return _previous_direction
	
func _set_seen_action_area(to:Action_Area) -> void:
	_seen_action_area = to
func _get_seen_action_area() -> Action_Area:
	return _seen_action_area

func _boost_speed(indeed:bool,nocap:bool=false) -> void:
	if indeed:
		_speed = _SPEED_BOOSTED
		if nocap:
			_boost_timer.stop()
		else:
			_boost_timer.start(_speed_boost_duration)
	else:
		_speed = _SPEED

func _physics_process(delta: float) -> void:
	#if _who_controls_me == Battle_Maze_Container.WHO_CONTROLS.OPPONENT:
		#return
		
	_physics_process_player_nav(delta)
	
	#if Manage_PlayerActionPawn.ref.is_state(
	#Manage_PlayerActionPawn.STATES.Brute_Force_Solver) \
	#or Manage_PlayerActionPawn.ref.is_state(
	#Manage_PlayerActionPawn.STATES.A_Star_Solver):
		#_physics_process_auto_nav(delta)
		##global_position = _nav_agent.target_position
		
		#_update_next_nav_pos()
	#elif not Manage_PlayerActionPawn.ref.is_state(
	#Manage_PlayerActionPawn.STATES.Brute_Force_Solver) \
	#or not Manage_PlayerActionPawn.ref.is_state(
	#Manage_PlayerActionPawn.STATES.A_Star_Solver):
		#_physics_process_player_nav(delta)
		
var _movement_tween: Tween
var _navigate_ready:bool = true

func _handle_movement(to:Vector2) -> void:
	if not _navigate_ready:
		return
	_navigate_ready = false
	print("nav")
	
	if _movement_tween:
		_movement_tween.kill()
		
	var distance = global_position.distance_to(to)
	var tween_time: float = distance / _speed
	
	_movement_tween = create_tween()
	_on_movement_tween_started()
	if not _movement_tween.finished.is_connected(_on_movement_tween_finished):
		_movement_tween.finished.connect(_on_movement_tween_finished)
	_movement_tween.tween_property(self,"global_position",to,tween_time)

func _on_movement_tween_started() -> void:	
	if get_who_controls_me() == Battle_Maze_Container.WHO_CONTROLS.PLAYER:
		print("MOVDEBUG: move started going ",DIRECTIONS.find_key(get_current_direction()))
		
func _on_movement_tween_finished() -> void:
	_navigate_ready = true
	if get_who_controls_me() == Battle_Maze_Container.WHO_CONTROLS.PLAYER:
		Manage_PlayerActionPawn.ref.player_action_pawn_landed.emit(
			global_position)
		
		#print("MOVDEBUG: move ended going ",DIRECTIONS.find_key(get_current_direction()))
		if _get_seen_action_area() is Win_Area:
			Manage_Battle.ref.change_state(
				Manage_Battle.STATES.WON)
		elif Manage_PlayerActionPawn.ref.is_state(
		Manage_PlayerActionPawn.STATES.Navigate):
			Manage_Ability_Navigate.ref.on_meter_walked()
		
	else: ## Opponent
		Manage_OpponentActionPawn.ref.opponent_action_pawn_landed.emit(
			global_position)
			
		if _get_seen_action_area() is Win_Area:
			Manage_Battle.ref.change_state(
				Manage_Battle.STATES.LOST)
	

#var _current_sprite_facing: _SPRITE_FACINGS = _SPRITE_FACINGS.VERT_FLIPPER
enum _SPRITE_FACINGS{
	ROTATOR,
	HORIZ_FLIPPER,
	VERT_FLIPPER
	}
func _face_sprite(to: _SPRITE_FACINGS) -> void:
	match to:
		_SPRITE_FACINGS.ROTATOR:
			_rotator_sprite.show()
			_horiz_flipper_sprite.hide()
			_vert_flipper_sprite.hide()
		_SPRITE_FACINGS.HORIZ_FLIPPER:
			_rotator_sprite.hide()
			_horiz_flipper_sprite.show()
			_vert_flipper_sprite.hide()
		_SPRITE_FACINGS.VERT_FLIPPER:
			_rotator_sprite.hide()
			_horiz_flipper_sprite.hide()
			_vert_flipper_sprite.show()
			

func _rotate_sprite(to:DIRECTIONS) -> void:
	match to:
		DIRECTIONS.UP:
			match _get_previous_direction():
				DIRECTIONS.LEFT:
					_face_sprite(_SPRITE_FACINGS.ROTATOR)
					_pawn_sprite_animation_player.play_backwards("up-to-left")
				DIRECTIONS.RIGHT:
					_face_sprite(_SPRITE_FACINGS.ROTATOR)
					_pawn_sprite_animation_player.play_backwards("up-to-right")
				DIRECTIONS.DOWN:
					_face_sprite(_SPRITE_FACINGS.VERT_FLIPPER)
					_pawn_sprite_animation_player.play_backwards("up-to-down")
		DIRECTIONS.DOWN:
			match _get_previous_direction():
				DIRECTIONS.LEFT:
					_face_sprite(_SPRITE_FACINGS.ROTATOR)
					_pawn_sprite_animation_player.play("left-to-down")
				DIRECTIONS.RIGHT:
					_face_sprite(_SPRITE_FACINGS.ROTATOR)
					_pawn_sprite_animation_player.play("right-to-down")
				DIRECTIONS.UP:
					_face_sprite(_SPRITE_FACINGS.VERT_FLIPPER)
					_pawn_sprite_animation_player.play("up-to-down")
		DIRECTIONS.LEFT:
			match _get_previous_direction():
				DIRECTIONS.RIGHT:
					_face_sprite(_SPRITE_FACINGS.HORIZ_FLIPPER)
					_pawn_sprite_animation_player.play("right-to-left")
				DIRECTIONS.DOWN:
					_face_sprite(_SPRITE_FACINGS.ROTATOR)
					_pawn_sprite_animation_player.play_backwards("left-to-down")
				DIRECTIONS.UP:
					_face_sprite(_SPRITE_FACINGS.ROTATOR)
					_pawn_sprite_animation_player.play("up-to-left")
		DIRECTIONS.RIGHT:
			match _get_previous_direction():
				DIRECTIONS.LEFT:
					_face_sprite(_SPRITE_FACINGS.HORIZ_FLIPPER)
					_pawn_sprite_animation_player.play_backwards("right-to-left")
				DIRECTIONS.DOWN:
					_face_sprite(_SPRITE_FACINGS.ROTATOR)
					_pawn_sprite_animation_player.play_backwards("right-to-down")
				DIRECTIONS.UP:
					_face_sprite(_SPRITE_FACINGS.ROTATOR)
					_pawn_sprite_animation_player.play("up-to-right")
					
var _hitting_wall_up: bool = false
var _hitting_wall_down: bool = false
var _hitting_wall_left: bool = false
var _hitting_wall_right: bool = false

func _has_hit_wall() -> bool:
	#if not _navigate_ready:
		#return false
	#_hitting_wall_up = false
	#_hitting_wall_down = false
	#_hitting_wall_left = false
	#_hitting_wall_right = false
	if is_atop_arrow():
		#Log.pr("Atop arrow!")
		if not is_atop_arrow().get_my_direction() == get_current_direction():
			return false
	#print("wall check")
	_hitting_wall_up = \
		get_current_direction() == DIRECTIONS.UP \
		and not _ray_forward.is_colliding()
	_hitting_wall_down = \
		get_current_direction() == DIRECTIONS.DOWN \
		and not _ray_back.is_colliding()
	_hitting_wall_left = \
		get_current_direction() == DIRECTIONS.LEFT \
		and not _ray_left.is_colliding()
	_hitting_wall_right = \
		get_current_direction() == DIRECTIONS.RIGHT \
		and not _ray_right.is_colliding()
	return _hitting_wall_up or _hitting_wall_down or _hitting_wall_left or _hitting_wall_right

func _physics_process_player_nav(delta: float) -> void:
	#_nav_agent.target_position = global_position
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	var direction: Vector2
	
	if _who_controls_me == \
	Battle_Maze_Container.WHO_CONTROLS.OPPONENT:
		direction = _get_ai_direction() 
		#print("ai direction is ",direction)
	elif _who_controls_me == \
	Battle_Maze_Container.WHO_CONTROLS.PLAYER:
		#print("player pawn in control")
		if Manage_PlayerActionPawn.ref.is_state(
		Manage_PlayerActionPawn.STATES.Navigate):
			#print("manual navving")
			var input_dir: Vector2 = \
				Input.get_vector(
					"Left", "Right", "Forward", "Backward"
				).normalized()
			Manage_Input.ref.navigate(input_dir)
			var managed_input_dir: Vector2 = \
				Manage_Input.ref.get_managed_navigation_input_dir()
				
			direction = managed_input_dir
		
		elif Manage_PlayerActionPawn.ref.is_state(
		Manage_PlayerActionPawn.STATES.Auto_Navigate):
			if _has_hit_wall():
				Manage_Ability_AutoNavigate.ref.on_wall_hit(true)
				velocity = Vector2.ZERO
				return
			var wherego: DIRECTIONS
			if is_atop_arrow():
				#Log.pr("ATOP ARROW BABY [b]HELL YEAH")
				wherego = is_atop_arrow().get_my_direction()
				_rotate_sprite(wherego)
			else:
				wherego = get_current_direction()
				
			if wherego == DIRECTIONS.UP:
				direction = Vector2(0,-1)
			elif wherego == DIRECTIONS.DOWN:
				direction = Vector2(0,1)
			elif wherego == DIRECTIONS.LEFT:
				direction = Vector2(-1,0)
			elif wherego == DIRECTIONS.RIGHT:
				direction = Vector2(1,0)
			#else:
				#_move_if_atop_an_arrow()
			
		var area2d: Area2D
		if not is_equal_approx(direction.x,0) \
	 	and not is_equal_approx(direction.y,0):
			_rotate_sprite(get_current_direction())
			match get_current_direction():
				DIRECTIONS.UP:
					#_sprite.global_rotation = deg_to_rad(0.)
					area2d = _ray_forward.get_collider()
				DIRECTIONS.DOWN:
					#_sprite.global_rotation = deg_to_rad(180.)
					area2d = _ray_back.get_collider()
				DIRECTIONS.LEFT:
					#_sprite.global_rotation = deg_to_rad(-90.)
					area2d = _ray_left.get_collider()
				DIRECTIONS.RIGHT:
					#_sprite.global_rotation = deg_to_rad(90.)
					area2d = _ray_right.get_collider()
					
			if area2d:
				_handle_movement(area2d.global_position)
			velocity = Vector2.ZERO
			return
			
		elif _ray_forward.is_colliding() \
		and direction == Vector2(0,-1):
			_set_current_direction(DIRECTIONS.UP)
			_rotate_sprite(DIRECTIONS.UP)
			#_sprite.global_rotation = deg_to_rad(0.)
			area2d = _ray_forward.get_collider()
		elif _ray_back.is_colliding() \
		and direction == Vector2(0,1):
			_set_current_direction(DIRECTIONS.DOWN) 
			_rotate_sprite(DIRECTIONS.DOWN)
			#_sprite.global_rotation = deg_to_rad(180.)
			area2d = _ray_back.get_collider()
		elif _ray_left.is_colliding() \
		and direction == Vector2(-1,0):
			_set_current_direction(DIRECTIONS.LEFT)
			_rotate_sprite(DIRECTIONS.LEFT)
			#_sprite.global_rotation = deg_to_rad(-90.)
			area2d = _ray_left.get_collider()
		elif _ray_right.is_colliding() \
		and direction == Vector2(1,0):
			_set_current_direction(DIRECTIONS.RIGHT)
			_rotate_sprite(DIRECTIONS.RIGHT)
			#_sprite.global_rotation = deg_to_rad(90.)
			area2d = _ray_right.get_collider()
		else:
			#Log.pr("I hit wall")
			pass
			
		
		if area2d:
			_set_seen_action_area(area2d.get_parent())
			_handle_movement(area2d.global_position)
		#if managed_input_dir:
			#_move_timer += delta
		#
		#if not _move_timer >= _MOVE_TIME:
			#velocity = Vector2.ZERO
			#return
		#if area2d:
			#global_position = lerp(global_position,area2d.global_position,.5	)
		#
		#_move_timer = 0
		
			#global_position = area2d.global_position
			#global_position = \
				#global_position.move_toward(area2d.global_position,delta)
		
		#var aa: Action_Area = \
			#Manage_Action_Areas.ref.get_nearest_global_area(global_position)
		##aa.highlight(true)
		#
		#var aa_node: Node2D = aa.get_as_node()
		#
		#global_position = aa_node.global_position
		#
		#_debug_label.text = \
			#"\npawn\ng: " + str(global_position) \
			#+ "\nactiontile\ng: " + str(aa_node.global_position)
			
		velocity = Vector2.ZERO
		return
	
		#_speed = _speed * 1.4
		
		#print("PlayerActionPawn moving: ",direction)
	if not get_who_controls_me() \
	== Battle_Maze_Container.WHO_CONTROLS.OPPONENT:
		return
	if direction:
		velocity.x = direction.x * _speed
		velocity.y = direction.y * _speed
		
		if velocity.x < 0:
			_sprite.global_rotation = deg_to_rad(-90.)
			_set_current_direction(DIRECTIONS.LEFT)
		elif velocity.x > 0:
			_sprite.global_rotation = deg_to_rad(90.)
			_set_current_direction(DIRECTIONS.RIGHT)
		elif velocity.y < 0:
			_sprite.global_rotation = deg_to_rad(0.)
			_set_current_direction(DIRECTIONS.UP)
		elif velocity.y > 0:
			_sprite.global_rotation = deg_to_rad(180.)
			_set_current_direction(DIRECTIONS.DOWN) 
				
	else:
		velocity.x = move_toward(velocity.x, 0, _speed)
		velocity.y = move_toward(velocity.y, 0, _speed)

	move_and_slide()
	
func is_atop_arrow() -> Programmed_Arrow:
	var aa: Action_Area = \
		Manage_Action_Areas.ref.get_nearest_global_area(global_position)
	if aa.get_placeable():
		if aa.get_placeable() is Programmed_Arrow:
			var arrow: Programmed_Arrow = aa.get_placeable()
			return arrow
	return null
	#return _is_atop_arrow
#func _move_if_atop_an_arrow() -> void: 
	#var arrow_area: Area2D = null
	#for arrow in Manage_Ability_ProgramPath.ref.get_arrows():
		#arrow_area = arrow.get_my_area()
		#if _center_overlap_area.overlaps_area(
		#arrow_area):
			#break
		#else:
			#continue
	#if arrow_area:
		#_is_atop_arrow = true
		#_on_area_entered(arrow_area)
		

func get_current_velocity() -> Vector2:
	return velocity
	
func _on_area_entered(area:Area2D) -> void:
	if not area.get_parent() is Programmed_Arrow:
		return
	
	var arrow: Programmed_Arrow = area.get_parent()
	
	if not arrow.is_placed():
		return
	
	if Manage_PlayerActionPawn.ref.is_state(
	Manage_PlayerActionPawn.STATES.Navigate):
		if Manage_Abilities.ref.get_current_class() == \
		Manage_Party.CLASSES.Legend:
			_boost_speed(true,true)
		else:
			_boost_speed(true)
	elif Manage_PlayerActionPawn.ref.is_state(
	Manage_PlayerActionPawn.STATES.Auto_Navigate):
		_set_current_direction(
		arrow.get_my_direction())
	_is_atop_arrow = false

func _on_ability_chosen(
which:Manage_Abilities.ABILITIES,
of_class:Manage_Party.CLASSES
) -> void:
	match which:
		Manage_Abilities.ABILITIES.Navigate:
			Manage_PlayerActionPawn.ref.change_state(
			Manage_PlayerActionPawn.STATES.Navigate)
			if of_class == Manage_Party.CLASSES.Legend:
				_boost_speed(true,true)
		Manage_Abilities.ABILITIES.Auto_Navigate:
			Manage_PlayerActionPawn.ref.change_state(
			Manage_PlayerActionPawn.STATES.Auto_Navigate)
		#Manage_Abilities.ABILITIES.Brute_Force_Solver:
			#Manage_PlayerActionPawn.ref.change_state(
			#Manage_PlayerActionPawn.STATES.Brute_Force_Solver)
		#Manage_Abilities.ABILITIES.A_Star_Solver:
			#Manage_PlayerActionPawn.ref.change_state(
			#Manage_PlayerActionPawn.STATES.A_Star_Solver)
			
func _on_ability_ended(_which:Manage_Abilities.ABILITIES) -> void:
		Manage_PlayerActionPawn.ref.change_state(
			Manage_PlayerActionPawn.STATES.NONE)

func _physics_process_auto_nav(_delta:float) -> void:
	_follow_next_point()
	
# Functions responsible for calculating waypoints, setting the Navigation Agent target, and following the path.
#-------------------------------------------------------------------------------
#region Core Navigation Logic 
func _update_next_nav_pos() -> void:
	var next_waypoint: Vector2 = _get_next_waypoint()
	if next_waypoint == Vector2.ZERO:
		push_warning(
		"Can't update next waypoint, it is invalid!")
		return
		
	_current_target = _get_next_waypoint()
	if _next_nav_pos == _current_target:
		#print.fancy("New waypoint abandoned!")
		pass
	else:
		_next_nav_pos = _current_target
		_nav_agent.target_position = _next_nav_pos

func _get_next_waypoint() -> Vector2:
	var next_waypoint: Vector2
	#print.fancy("Getting next waypoint...")

	var rand_roll_position: Vector2 = Vector2(
		randf_range(-.75, .75),    
		randf_range(-7., -2.6)    
	)
	next_waypoint = rand_roll_position
	
	#print.fancy("Next waypoint chosen:",next_waypoint,"!")
	return next_waypoint
	
func _on_journey_begin() -> void:
	print("it begin")
	move_and_slide()
	_update_next_nav_pos()
	
func _follow_next_point() -> void:
	var position_to_follow: Vector2 = Vector2.ZERO # Initialize to avoid uninitialized read
	if NavigationServer2D.map_get_iteration_id(_nav_agent.get_navigation_map()) == 0:
		#print.fancy("No nav map found!")
		_update_next_nav_pos()
		return

	var nav_finished: bool = _nav_agent.is_navigation_finished()
	var targ_reached: bool = _nav_agent.is_target_reached()

	if nav_finished and _is_wandering and not targ_reached:
		_on_journey_begin()
		_is_wandering = false

	# Use _nav_agent.get_next_path_position() for movement and rotation
	var next_path_position: Vector2 = _nav_agent.get_next_path_position()
	var final_path_position: Vector2 = _nav_agent.get_final_position()
	
	# Condition 1: Reached the final target (use final_path_position for distance)
	var distance_to_final_path_pos: float = global_position.distance_to(final_path_position)
	if distance_to_final_path_pos < _APPROX_TARGET_DISTANCE:
		#_on_journey_begin() 
		
		print("ACTION PAWN AUTO MOVE STOPPED at ", _nav_agent.target_position)
		# Collapse agent path to current position to prevent residual nudges
		_nav_agent.target_position = global_position
		
		move_and_slide()
		_is_wandering = false
		return # Return immediately to stop movement calculations
	
	# Condition 2: Continue walking towards the next point
	if not next_path_position.is_equal_approx(global_position):
		position_to_follow = next_path_position

	# Condition 3: Apply movement based on position_to_follow
	# Ensure movement is only calculated if a valid position_to_follow was set (i.e., we are still navigating)
	if not position_to_follow == Vector2.ZERO:
		var distance_to_next_path_pos: float = global_position.distance_to(position_to_follow)
		
		#Safety net that ensures cat doesn't accidentally try to move toward a point that’s effectively “reached.”
		if distance_to_next_path_pos > _APPROX_TARGET_DISTANCE:
			print("distance to next greater than approx target distance")
			#var new_velocity: Vector2 = global_position.direction_to(position_to_follow) * _speed
			move_and_slide()
			
	# navigation is done but the cat isn't sitting yet
	else:
		print("nav done but not fully stopped")
		move_and_slide()

func _on_boost_timeout() -> void:
	_boost_speed(false)
	
func _on_ai_timer_timeout() -> void:
	var rand4: int = randi_range(0,3)
	match rand4:
		0:
			_ai_direction_string = "...wait a minute, no..."
			_ai_direction = Vector2.ZERO
		1:
			_ai_direction_string = "forward"
			_ai_direction = Vector2(0.,-1)
		2:
			_ai_direction_string = "right"
			_ai_direction = Vector2(1.,0)
		3:
			_ai_direction_string = "left"
			_ai_direction = Vector2(-1.,0.)
			
	_opponent_ai_timer.start(randf_range(1.,8.))
	Battle_Menu.ref.ai_chat_begins(_ai_direction_string)
			

var _ai_direction_string: String = "forward"
var _ai_direction: Vector2 = Vector2(0.,-1)
	
func _get_ai_direction() -> Vector2:
	return _ai_direction
func _set_ai_direction(to:Vector2) -> void:
	_ai_direction = to
