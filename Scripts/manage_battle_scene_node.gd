class_name Manage_BattleScene extends Manage_Level
static var ref: Manage_BattleScene
func _init() -> void:
	ref = self

signal mazes_generated

@warning_ignore_start("unused_signal")
signal a_nav_poly_ready(nav_poly:Polygon2D)
@warning_ignore_restore("unused_signal")

const _BATTLE_CONTAINER_SCENE: PackedScene = preload("uid://d2672tsns0pfy")
const _BATTLE_MAZE_CANVASLAYER_SCENE: PackedScene = preload("uid://bdbb2t05dc1t0")
const _BATTLE_MENU_CANVASLAYER_SCENE: PackedScene = preload("uid://dhswb6bqy7pko")

var _current_scene: PackedScene
var _current_maze_canvaslayer: CanvasLayer
var _current_menu_canvaslayer: CanvasLayer

func _ready_instance() -> void:
	pass

func _my_type() -> LEVEL_TYPES:
	return LEVEL_TYPES.BATTLE_SCENE
	
func destroy_battle_canvaslayers() -> void:
	assert(
		_current_maze_canvaslayer \
		and _current_menu_canvaslayer,
	"Whoa um ok so why we destroyin nuffin m8"
		)
	_current_maze_canvaslayer.queue_free()
	_current_menu_canvaslayer.queue_free()
	_current_maze_canvaslayer = null
	_current_menu_canvaslayer = null

func switch() -> void:
	var current: PackedScene = \
		_BATTLE_CONTAINER_SCENE
	var enviro: PackedScene = \
		Manage_Environment.ref.get_current_scene()
	
	_load_level(
		current,
		enviro
	)
	
	_set_current_scene(current)
	
	_current_menu_canvaslayer = \
		Manage_Instantiation.ref.instantiate_something(
			_BATTLE_MENU_CANVASLAYER_SCENE,
			Manage_Instantiation.INSTANCES.BATTLE_MENU)
	
	if _current_menu_canvaslayer:
		add_child(_current_menu_canvaslayer)

func get_current_scene() -> PackedScene:
	return _current_scene

func load_maze_canvaslayer() -> void:
	Manage_BattleMaze.ref.generate_mazes()
	_current_maze_canvaslayer = \
		Manage_Instantiation.ref.instantiate_something(
			_BATTLE_MAZE_CANVASLAYER_SCENE)
	add_child(_current_maze_canvaslayer)
	
	await get_tree().process_frame
	mazes_generated.emit()
	

func _set_current_scene(to:PackedScene) -> void:
	_current_scene = to
