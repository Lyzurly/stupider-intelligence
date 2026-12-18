@abstract class_name Battle_Maze_Container extends Node2D

enum WHO_CONTROLS {NONE,PLAYER,OPPONENT}

@abstract func _ready_instance() -> void
@abstract func get_who_controls_me() -> WHO_CONTROLS

var _fatigue_node: Battle_Fatigue


func _ready() -> void:
	_ready_battle_fatigue()
	_ready_instance()
	
func _ready_battle_fatigue() -> void:
	if is_instance_valid(%Fatigue_Node2D):
		_fatigue_node = %Fatigue_Node2D

func get_my_fatigue_node() -> Battle_Fatigue:
	if not _fatigue_node:
		return null
	return _fatigue_node
