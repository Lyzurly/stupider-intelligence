class_name Manage_PlayerActionPawn extends Node
static var ref: Manage_PlayerActionPawn
func _init() -> void:
	ref = self

@warning_ignore_start("unused_signal")
signal player_action_pawn_landed(at:Vector2)
signal player_action_pawn_in_new_segment(segment_tier:int)
@warning_ignore_restore("unused_signal")

const _template1_entrance_pos: Vector2 = Vector2(-21,215.)
const _template2_entrance_pos: Vector2 = Vector2(120.,215.)

var _state: STATES = STATES.NONE
enum STATES{
	NONE,
	Navigate,
	Auto_Navigate,
	#Brute_Force_Solver,
	#A_Star_Solver,
	}

var _current_maze_entrance_pos: Vector2 = \
	Vector2(-100000,-100000)
	
var _current_action_pawn: ActionPawn
	
func _ready() -> void:
	_ready_connections()

func _ready_connections() -> void:
	Manage_Battle.ref.battle_ended.connect(
		_on_battle_ended)

func _on_battle_ended() -> void:
	destroy_current_action_pawn()

func destroy_current_action_pawn() -> void:
	_current_action_pawn.destroy()
	set_current_action_pawn(null)
func set_current_action_pawn(pawn:ActionPawn) -> void:
	_current_action_pawn = pawn
func get_current_action_pawn() -> ActionPawn:
	return _current_action_pawn
	
func get_current_maze_entrance_pos() -> Vector2:
	return _current_maze_entrance_pos
func set_current_maze_entrance_pos(
template:Manage_BattleMaze.TEMPLATES
) -> void:
	match template:
		Manage_BattleMaze.TEMPLATES.T1:
			_current_maze_entrance_pos = _template1_entrance_pos
		Manage_BattleMaze.TEMPLATES.T2:
			_current_maze_entrance_pos = _template2_entrance_pos
	
func is_state(which:STATES) -> bool:
	return which == _state

func change_state(to:STATES) -> bool:
	var change_approved: bool = true
	
	if _state == to:
		change_approved = false
		
	match to:
		STATES.NONE:
			change_approved = _check_none()
		STATES.Navigate:
			change_approved = _check_navigate()
		STATES.Auto_Navigate:
			change_approved = _check_auto_navigate()
		#STATES.Brute_Force_Solver:
			#change_approved = _check_brute_force_solver()
		#STATES.A_Star_Solver:
			#change_approved = _check_a_star_solver()
			
	print("\n")
	print_rich("\t\t[font_size=20][b]ACTION PAWN (PLAYER) STATE CHANGE ----->")
	
	if change_approved:
		match to:
			STATES.NONE:
				_on_none()
			STATES.Navigate:
				_on_navigate()
			STATES.Auto_Navigate:
				_on_auto_navigate()
			#STATES.Brute_Force_Solver:
				#_on_brute_force_solver()
			#STATES.A_Star_Solver:
				#_on_a_star_solver()
		_state = to
		
		print_rich("\t\t\t[font_size=20][color=c7b456ff](CURRENT) : [b]",STATES.find_key(_state))
		
	if not change_approved:
		print_rich("\t\t[font_size=20][color=de4545ff](REJECTED) : ",STATES.find_key(_state))
	
	print_rich("\t\t[font_size=20][b]<----- ACTION PAWN (PLAYER) STATE CHANGE")
	print("\n")

	return change_approved
		
func _check_none() -> bool:
	return true
func _on_none() -> void:
	pass

func _check_navigate() -> bool:
	return true
func _on_navigate() -> void:
	pass

func _check_auto_navigate() -> bool:
	return true
func _on_auto_navigate() -> void:
	pass
	
func _check_brute_force_solver() -> bool:
	return true
func _on_brute_force_solver() -> void:
	pass

func _check_a_star_solver() -> bool:
	return true
func _on_a_star_solver() -> void:
	pass

func _check_lost() -> bool:
	return true
func _on_lost() -> void:
	pass
