@abstract class_name Maze_Object extends CanvasItem

@abstract func _ready_subclass() -> void
@abstract func _physics_process_subclass(delta:float) -> void
@abstract func _physics_process_check_subclass_hoverstate() -> void

var _who_controls_me: Battle_Maze_Container.WHO_CONTROLS = \
	Battle_Maze_Container.WHO_CONTROLS.NONE
	
func _ready() -> void:
	_ready_who_controls()
	_ready_subclass()
	
func _ready_who_controls() -> void:
	if is_class("Control"):
		## Excludes the TextureRect overlays, which aren't technically children of the maze itself
		return
	assert(
		 _ready_get_who_controls_me(),
		"Okay lmao um so this interacatable can't find who controls it so um..."
	)
	_set_who_controls(
		_ready_get_who_controls_me())
		
func _ready_get_who_controls_me() -> Battle_Maze_Container.WHO_CONTROLS:
	var parent: Variant = get_parent().get_parent().get_parent().get_parent()
	if self is Win_Area:
		## Win Areas, while Action Areas, are stamped onto Template TileMapLayers and are therefore one level higher than typical Action Areas.
		var altparent: Variant = get_parent().get_parent().get_parent()
		if altparent is Battle_Maze_Container:
			parent = altparent
	elif not parent is TileMapLayer:
		## Programmed Arrows are not children of Battle_Maze_Template unlike most Maze_Objects.
		var altparent: Variant = get_parent()
		if altparent is Battle_Maze_Container:
			parent = altparent
		
	return parent.get_who_controls_me()
		
func _physics_process(delta: float) -> void:
	if not is_belonging_to_player():
		return
	_physics_process_check_hoverstate()
	_physics_process_subclass(delta)

func _physics_process_check_hoverstate() -> void:
	_physics_process_check_subclass_hoverstate()

func is_belonging_to_player() -> bool:
	#print("checking player belonging")
	var who_controls: Battle_Maze_Container.WHO_CONTROLS = \
		get_who_controls_me()
	var player_controls:bool = \
		who_controls \
		== Battle_Maze_Container.WHO_CONTROLS.PLAYER
	#if player_controls:
		#print("Player controls ",self.name)
	return player_controls

func get_who_controls_me() -> Battle_Maze_Container.WHO_CONTROLS:
	return _who_controls_me
func _set_who_controls(
to:Battle_Maze_Container.WHO_CONTROLS
) -> void:
	_who_controls_me = to

func get_as_node() -> Node2D:
	var me: Variant = self
	var me_node: Node2D = me as Node2D
	return me_node
