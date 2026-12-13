@abstract class_name Battle_Maze_Template extends TileMapLayer

@abstract func _my_type() -> Manage_BattleMaze.TEMPLATES

const _POS_BASE: Vector2 = Vector2(-192.,-1536.)
const _POS_T2_INWARD: Vector2 = Vector2(-192.,-2400)
const _POS_T2_OUTWARD: Vector2 = Vector2(-192.,-576)
const _POS_T2_UNIQUE: Vector2 = Vector2(-192.,-1536)

var _current_seg_inward: Node2D
var _current_seg_outward: Node2D
var _current_seg_unique: Node2D
@onready var _template_t1: Battle_Maze_Template = %BattleMazeTemplate_T1_TileMapLayer
@onready var _template_t2: Battle_Maze_Template = %BattleMazeTemplate_T2_TileMapLayer

var _who_controls_me: Battle_Maze_Container.WHO_CONTROLS = \
	Battle_Maze_Container.WHO_CONTROLS.NONE

func get_who_controls_me() -> Battle_Maze_Container.WHO_CONTROLS:
	return _who_controls_me
func _set_who_controls(to:Battle_Maze_Container.WHO_CONTROLS) -> void:
	_who_controls_me = to

func _ready() -> void:
	_ready_who_controls()
	_ready_segments()
	#add_to_group(_NAV_REGION_SOURCE_GROUP)

func _ready_who_controls() -> void:
	assert(
		get_owner().get_owner() is Battle_Maze_Container,
		"Whoa uh um so this Battle Maze Generator can't find its player/opponent controlled Battle Maze Container yikes")
	#print_rich("\n[font_size=30]Generator owner is ",get_owner()," whose owner is ",get_owner().get_owner(),"\n")
	var controlled_container: Battle_Maze_Container = \
		get_owner().get_owner()
	_set_who_controls(
		controlled_container.get_who_controls_me()
	)
	Manage_BattleScene.ref.set_current_maze_template(
		get_who_controls_me(),
		self
	)

func _ready_segments() -> void:
	var inward_scene: PackedScene = \
		Manage_BattleMaze.ref.get_inward_segment()
	_current_seg_inward = \
		Manage_Instantiation.ref.instantiate_something(
			inward_scene) as Node2D

	var outward_scene: PackedScene = \
		Manage_BattleMaze.ref.get_outward_segment()
	_current_seg_outward = \
		Manage_Instantiation.ref.instantiate_something(
			outward_scene) as Node2D
		
	var unique_scene: PackedScene = \
		Manage_BattleMaze.ref.get_unique_segment()
	_current_seg_unique = \
		Manage_Instantiation.ref.instantiate_something(
			unique_scene) as Node2D
	
	match Manage_BattleMaze.ref.get_current_template_type():
		Manage_BattleMaze.TEMPLATES.T1:
			_template_t2.queue_free()
			Manage_PlayerActionPawn.ref.set_current_maze_entrance_pos(
				Manage_BattleMaze.TEMPLATES.T1)
			print("Template 1 chosen")
		Manage_BattleMaze.TEMPLATES.T2:
			_template_t1.queue_free()
			Manage_PlayerActionPawn.ref.set_current_maze_entrance_pos(
				Manage_BattleMaze.TEMPLATES.T2)
			print("Template 2 chosen")
	
	add_child(_current_seg_inward)
	add_child(_current_seg_outward)
	add_child(_current_seg_unique)
	
	_place_segments()

func _place_segments() -> void:
	var pos_inward: Vector2
	var pos_outward: Vector2
	var pos_unique: Vector2
	
	match _my_type():
		Manage_BattleMaze.TEMPLATES.T1:
			pos_inward = _POS_BASE
			pos_outward = _POS_BASE
			pos_unique = _POS_BASE
		Manage_BattleMaze.TEMPLATES.T2:
			pos_inward = _POS_T2_INWARD
			pos_outward = _POS_T2_OUTWARD
			pos_unique = _POS_T2_UNIQUE
		
	_current_seg_inward.global_position = pos_inward
	_current_seg_outward.global_position = pos_outward
	_current_seg_unique.global_position = pos_unique
	

	print("MAZE SEGMENTS CREATED on ",self)
