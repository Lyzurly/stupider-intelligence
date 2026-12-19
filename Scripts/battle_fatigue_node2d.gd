class_name Battle_Fatigue extends Node2D

#@onready var _fatigue_polygon: Polygon2D = %Fatigue_Polygon2D

const _BASE_FATIGUE_START_POS_Y: float = 1880.
const _BASE_FATIGUE_END_POS_Y: float = 220.
const _BASE_FATIGUE_RATE: float = 6.
const _FATIGUE_DECREASE_SCENE: PackedScene = preload("uid://b7l24v55xn84y")
const _FATIGUE_INCREASE_SCENE: PackedScene = preload("uid://d4bdjm66xrfmp")

@onready var _updates_container: HFlowContainer = %FatigueUpdates_HFlowContainer
@onready var _subviewport_sprite: Sprite2D = %FatigueSubviewport_Sprite2D

@onready var _title_updates_animation_player: AnimationPlayer = %FatigueTitleUpdates_AnimationPlayer

var _who_controls_me: Battle_Maze_Container.WHO_CONTROLS = Battle_Maze_Container.WHO_CONTROLS.NONE

func _ready() -> void:
	_ready_position()
	_ready_who_controls()

func _ready_position() -> void:
	global_position.y = _BASE_FATIGUE_START_POS_Y
	
func _ready_who_controls() -> void:
	var owner_node: Node = get_owner()
	
	if owner_node is Battle_Maze_Container:
		_who_controls_me = owner_node.get_who_controls_me()

func _physics_process(delta: float) -> void:
	#_physics_process_check_for_overlap()
	if global_position.y <= _BASE_FATIGUE_END_POS_Y :
		return
	_physics_process_apply_base_fatigue(delta)

func does_overlap(with_what_where:Vector2) -> bool:
	var rect: Rect2 = _subviewport_sprite.get_rect()
	return rect.has_point(with_what_where)
	
func _physics_process_apply_base_fatigue(delta:float) -> void:
	#Log.pr(delta*_BASE_FATIGUE_RATE)
	global_position.y -= delta * _BASE_FATIGUE_RATE
	
func get_current_fatigue() -> float:
	var nonpos: float = global_position.y - _BASE_FATIGUE_START_POS_Y + _BASE_FATIGUE_END_POS_Y
	var timesten: float = nonpos * 10
	var rounded: float = snappedf(timesten,1)
	return rounded

func update_fatigue(by:float) -> void:
	Log.pr("Updating fatigue by",by,"from",get_current_fatigue(),"...")
	global_position.y -= by
	var number_update: Battle_Fatigue_UpdateAmount
	var animation_name: String
	if by < 0:
		number_update = _FATIGUE_DECREASE_SCENE.instantiate()
		animation_name = "decrease"
	elif by > 0:
		number_update = _FATIGUE_INCREASE_SCENE.instantiate()
		animation_name = "increase"
	_updates_container.add_child(number_update)
	number_update.update_amount(by)
	_title_updates_animation_player.play(animation_name)

	Log.pr("Updated fatigue by",by,"to",get_current_fatigue(),"!")
