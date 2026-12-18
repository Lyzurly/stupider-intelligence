@abstract class_name Battle_Maze_Container extends Node2D

enum WHO_CONTROLS {NONE,PLAYER,OPPONENT}

@abstract func _ready_instance() -> void
@abstract func get_who_controls_me() -> WHO_CONTROLS

@onready var _fatigue_node: Battle_Fatigue = %Fatigue_Node2D


func _ready() -> void:
	_ready_instance()

func get_my_fatigue_node() -> Battle_Fatigue:
	return _fatigue_node
