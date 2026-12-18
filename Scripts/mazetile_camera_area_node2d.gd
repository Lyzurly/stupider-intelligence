@abstract class_name Maze_Camera_Area extends Node2D

@abstract func _ready_instance() -> void
@abstract func _my_segment_tier() -> int

func _ready() -> void:
	_ready_visibility()
	_ready_connections()
	
func _ready_visibility() -> void:
	if not Engine.is_editor_hint():
		modulate.a = 0.

func _ready_connections() -> void:
		Manage_PlayerActionPawn.ref.player_action_pawn_landed.connect(
			_on_player_action_pawn_landed)
			
		Manage_OpponentActionPawn.ref.opponent_action_pawn_landed.connect(
			_on_opponent_action_pawn_landed)

func _on_player_action_pawn_landed(where:Vector2) -> void:
	if where.is_equal_approx(global_position):
		Manage_PlayerActionPawn.ref.player_action_pawn_in_new_segment.emit(_my_segment_tier())
func _on_opponent_action_pawn_landed(where:Vector2) -> void:
	if where.is_equal_approx(global_position):
		Manage_OpponentActionPawn.ref.opponent_action_pawn_in_new_segment.emit(_my_segment_tier())
		
