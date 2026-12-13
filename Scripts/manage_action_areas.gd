class_name Manage_Action_Areas extends Node
static var ref: Manage_Action_Areas
func _init() -> void:
	ref = self
	
signal action_area_hovered(which:Action_Area)
	
const _ACTION_AREA_SCENE: PackedScene = preload("uid://dspubit0vhjg")

var _current_hovered: Action_Area
var _previous_hovered: Action_Area

func _ready() -> void:
	_ready_connections()

func _ready_connections() -> void:
	Manage_Cursor.ref.hoverable_unhovered.connect(_on_hoverable_unhovered)

func get_currently_hovered() -> Action_Area:
	return _current_hovered
func set_currently_hovered(which:Action_Area) -> void:
	if get_currently_hovered() == which:
		return
	_set_previously_hovered(_current_hovered)
	_current_hovered = which
	if not _current_hovered:
		return
	_current_hovered.on_hovered(true)
	action_area_hovered.emit(_current_hovered)
	Manage_MazeActionIcons.ref.held_icons_visibility(
		true,_current_hovered)
	
func get_previously_hovered() -> Action_Area:
	return _previous_hovered
func _set_previously_hovered(to:Action_Area) -> void:
	_previous_hovered = to
	
func create_new_action_area() -> Action_Area:
	var aa: Action_Area = \
		_ACTION_AREA_SCENE.instantiate() as Action_Area
	return aa

func _on_hoverable_unhovered(which:Hoverable_CanvasItem) -> void:
	if get_currently_hovered() == which:
		set_currently_hovered(null)
