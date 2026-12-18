class_name Camera_Battle_Subviewport extends Camera2D

const _DEFAULT_LERP_SPEED: float = 1.
const _LOW_LERP_SPEED: float = .01

const _TIER_1_SEG_POS_Y: float = 170.
const _TIER_2_SEG_POS_Y: float = -310.
const _TIER_3_SEG_POS_Y: float = -742.

var _lerp_speed: float = _DEFAULT_LERP_SPEED

@onready var _action_pawn: ActionPawn = %ActionPawn_CharacterBody2D

func _ready() -> void:
	_move_to_tier(1)
	_ready_connections()

func _ready_connections() -> void:
	Manage_PlayerActionPawn.ref.player_action_pawn_in_new_segment.connect(
		_on_player_action_pawn_in_new_segment)
	Manage_OpponentActionPawn.ref.opponent_action_pawn_in_new_segment.connect(
		_on_opponent_action_pawn_in_new_segment)

#func _physics_process(_delta: float) -> void:
#	_physics_process_follow_pawn()
#
#func _physics_process_follow_pawn() -> void:
#	if not is_instance_valid(_action_pawn):
#		return
#	var pawn_pos: Vector2 = \
#		_action_pawn.global_position
#		
#	global_position.y = lerp(global_position.y,pawn_pos.y,_lerp_speed)

func _move_to_tier(tier:int) -> void:
	var to:float
	match tier:
		1: to = _TIER_1_SEG_POS_Y
		2: to = _TIER_2_SEG_POS_Y
		3: to = _TIER_3_SEG_POS_Y
	var tween: Tween = create_tween()
	tween.tween_property(
		self,"global_position:y",to,_lerp_speed)

func _on_player_action_pawn_in_new_segment(
tier:int
) -> void:
	if _action_pawn.get_who_controls_me() \
	== Battle_Maze_Container.WHO_CONTROLS.PLAYER:
		_move_to_tier(tier)
	
func _on_opponent_action_pawn_in_new_segment(
tier:int
) -> void:
	if _action_pawn.get_who_controls_me() \
	== Battle_Maze_Container.WHO_CONTROLS.OPPONENT:
		_move_to_tier(tier)
	
