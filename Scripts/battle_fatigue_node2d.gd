class_name Battle_Fatigue extends Node2D

#@onready var _fatigue_polygon: Polygon2D = %Fatigue_Polygon2D

const _BASE_FATIGUE_RATE: float = 6.

var _who_controls_me: Battle_Maze_Container.WHO_CONTROLS = Battle_Maze_Container.WHO_CONTROLS.NONE

func _ready() -> void:
	_ready_who_controls()

func _ready_who_controls() -> void:
	var owner_node: Node = get_owner()
	
	if owner_node is Battle_Maze_Container:
		_who_controls_me = owner_node.get_who_controls_me()

func _physics_process(delta: float) -> void:
	if global_position.y == 0 : return
	_physics_process_apply_base_fatigue(delta)

func _physics_process_apply_base_fatigue(delta:float) -> void:
	global_position.y -= delta * _BASE_FATIGUE_RATE
