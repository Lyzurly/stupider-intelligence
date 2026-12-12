class_name Programmed_Arrow extends Maze_Interactable

const _DIR_SWITCH_SENSITIVTY: bool = 6.

@onready var _pawn_seeker_area: Area2D = %PawnSeeker_Area2D
@onready var _arrow_sprites: Node2D = %ArrowSprites
@onready var _prearrow_sprites: Node2D = %PreArrowSprites
@onready var _box_sprite: Sprite2D = %Box_Sprite2D
@onready var _crosshair_animation_player: AnimationPlayer = %Crosshair_AnimationPlayer

var _current_pos: Vector2 = Vector2.ZERO

var _tween_box_sprite: Tween
var _tween_arrow_sprites: Tween
var _tween_arrow_sprites_on_stamp: Tween

var _is_pre_placed: bool = false
var _is_placed: bool = false
var _hover_ready:bool = false

var _my_direction: ActionPawn.DIRECTIONS

func _my_log_type() -> Manage_Maze_Interactables.LOGS:
	return Manage_Maze_Interactables.LOGS.ARROWS
func _my_sprite() -> Sprite2D:
	return %Size_Sprite2D

func _ready_instance() -> void:
	_ready_connections()
	_ready_logging()
	_ready_give_to_cursor()
	
func _ready_connections() -> void:
	Manage_Abilities.ref.end_turn.connect(_on_end_turn)
	Manage_Cursor.ref.action_area_hovered.connect(_on_action_area_hovered)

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
			_arrow_sprites_on_stamp()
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
			_arrow_sprites_visibility(true)
			#Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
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
			pass
			#Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		var new_pos: Vector2 = Manage_Cursor.ref.get_hovered_item().global_position
		if new_pos == _current_pos:
			_box_sprite_visibility(false)
		else:
			_box_sprite_visibility(true)
			_current_pos = new_pos
			self.position = _current_pos
		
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

func _box_sprite_visibility(indeed:bool) -> void:
	if indeed:
		if _tween_box_sprite:
			_tween_box_sprite.kill()
		_box_sprite.modulate.a = 1.
		_prearrow_sprites.set_scale(Vector2(1.2,1.2))
		_crosshair_animation_player.stop()
		_crosshair_animation_player.play("pulse")
		return
	if _tween_box_sprite and _tween_box_sprite.is_running():
		return
	elif not indeed and is_equal_approx(_box_sprite.modulate.a,0.):
		return
	else:
		if _tween_box_sprite:
			_tween_box_sprite.kill()
		_tween_box_sprite = create_tween()
	#print("PROGARROW: Changing box visibility (",indeed,")...")
	#var alphaval: float = 1. if indeed else 0.
	#var visspeed: float = .05 if indeed else 1.
	#var easetype: Tween.EaseType = Tween.EASE_IN if indeed else Tween.EASE_OUT
	_tween_box_sprite.parallel().tween_property(_box_sprite,"modulate:a",0.,.45
		).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	_tween_box_sprite.parallel().tween_property(_prearrow_sprites,"scale",Vector2(1.,1.),.2
		).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)

func _arrow_sprites_visibility(indeed:bool) -> void:
	if not indeed:
		return
	#print("PROGARROW: Arrow sprite pulse")
	_arrow_sprites.set_scale(Vector2(1.3,1.3))
	if _tween_arrow_sprites:
		_tween_arrow_sprites.kill()
	_tween_arrow_sprites = create_tween()
	_tween_arrow_sprites.parallel().tween_property(_arrow_sprites,"scale",Vector2(1.,1.),.3
		).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)

func _arrow_sprites_on_stamp() -> void:
	_arrow_sprites.set_modulate(Color(18.892, 18.892, 18.892, 1.0))
	_arrow_sprites.set_scale(Vector2(.4,.4))
	if _tween_arrow_sprites_on_stamp:
		_tween_arrow_sprites_on_stamp.kill()
	_tween_arrow_sprites_on_stamp = create_tween()
	_tween_arrow_sprites_on_stamp.parallel().tween_property(_arrow_sprites,"modulate",Color(1.0, 1.0, 1.0, 1.0),.3
		).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
	_tween_arrow_sprites_on_stamp.parallel().tween_property(_arrow_sprites,"scale",Vector2(1.,1.),.6
		).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)

func _on_end_turn() -> void:
	if is_placed():
		return
	if get_who_controls_me() \
	== Battle_Maze_Container.WHO_CONTROLS.OPPONENT:
		return
	
	Manage_Ability_ProgramPath.ref.log_arrow(
		false,self)
	queue_free()

func _on_action_area_hovered(_which:Action_Area) -> void:
	if not is_placed():
		if _prearrow_sprites.visible:
			return
		else:
			_prearrow_sprites.visible = true
		return
	if _hover_ready:
		return
	_hover_ready = true

func _on_instance_hovered(indeed:bool) -> void:
	if not is_placed():
		return
	if not _hover_ready:
		return
	#TODO: Instead of hiding have it be zooming again
	#TODO: BUT CRITICALLY,
	#TODO: I need you to make a hovered arrow be movable via arrow keys or clicking on the arrow while hovered
	#TODO: That should also work when in the preplacing state
	#NOTE: Being in preplacing could be more clear somehow! Maybe actual words esp at the bottom in the gameplay menu instead of arrow count for a sec?
	Manage_Ability_ProgramPath.ref.get_current_arrow().hide()

	#_zoom_hover(indeed)
