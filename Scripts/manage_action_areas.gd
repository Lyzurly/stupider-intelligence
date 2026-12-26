class_name Manage_Action_Areas extends Node
static var ref: Manage_Action_Areas
func _init() -> void:
	ref = self
	
signal action_area_hovered(which:Action_Area)

var _all_player_action_areas: Array[Action_Area] = []

var _current_hovered: Action_Area
var _previous_hovered: Action_Area

func _ready() -> void:
	_ready_connections()
	print("Action Areas manager is ready!")

func _ready_connections() -> void:
	Manage_Cursor.ref.hoverable_unhovered.connect(_on_hoverable_unhovered)
	
func log_player_action_area(which:Action_Area,indeed:bool=true) -> void:
	if indeed:
		_all_player_action_areas.append(which)
	else:
		_all_player_action_areas.erase(which)
func reset_player_action_area_log() -> void:
	_all_player_action_areas.clear()
	
func get_nearest_global_area(to:Vector2) -> Action_Area:
	var shortest_distance: float = 999999.
	var nearest_aa: Action_Area
	for aa in _all_player_action_areas:
		if not aa:
			continue
		var node: Node2D = aa.get_as_node()
		var distance: float = node.global_position.distance_to(to)
		if distance < shortest_distance:
			shortest_distance = distance
			nearest_aa = aa
		else:
			continue
	if nearest_aa:
		nearest_aa.highlight(true)
	return nearest_aa
	
func get_nearest_local_area(to:Vector2) -> Action_Area:
	var shortest_distance: float = 999999.
	var nearest_aa: Action_Area
	for aa in _all_player_action_areas:
		if not aa:
			continue
		var node: Node2D = aa.get_as_node()
		var distance: float = node.position.distance_to(to)
		if distance < shortest_distance:
			shortest_distance = distance
			nearest_aa = aa
		else:
			continue
	if nearest_aa:
		nearest_aa.highlight(true)
	return nearest_aa
	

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
		load("uid://dspubit0vhjg").instantiate() as Action_Area
	return aa

func _on_hoverable_unhovered(which:Hoverable_CanvasItem) -> void:
	if get_currently_hovered() == which:
		set_currently_hovered(null)
