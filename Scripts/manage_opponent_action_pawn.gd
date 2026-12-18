class_name Manage_OpponentActionPawn extends Node
static var ref: Manage_OpponentActionPawn
func _init() -> void:
	ref = self

@warning_ignore_start("unused_signal")
signal opponent_action_pawn_landed(at:Vector2)
signal opponent_action_pawn_in_new_segment(segment_tier:int)
@warning_ignore_restore("unused_signal")
