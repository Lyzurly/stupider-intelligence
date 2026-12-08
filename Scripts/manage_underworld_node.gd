class_name Manage_Underworld extends Manage_World
static var ref: Manage_Underworld
func _init() -> void:
	ref = self

enum UNDERWORLDS {
	NONE,OW1_UW1,OW1_UW2
}
var _next: UNDERWORLDS = UNDERWORLDS.NONE
var _current: UNDERWORLDS = UNDERWORLDS.NONE

var _data: Dictionary[UNDERWORLDS,Dictionary] = {
	UNDERWORLDS.NONE:{},
	UNDERWORLDS.OW1_UW1:{
		Manage_Level.LEVEL_CONTENT.SCENE: preload("uid://wwln17hfavdv"),
		Manage_Level.LEVEL_CONTENT.ENVIRONMENT: preload("uid://c2ifkl0ktxr37"),
		Manage_Level.LEVEL_CONTENT.PLAYER_MAIN_SPOT_COLOR: Color(0x1a2eb0ff),
		Manage_Level.LEVEL_CONTENT.PLAYER_BRAIN_LIGHT_COLOR: Color(0xdb70adff)
	},
	UNDERWORLDS.OW1_UW2:{
		Manage_Level.LEVEL_CONTENT.SCENE: preload("uid://cw74gl6esrrrw"),
		Manage_Level.LEVEL_CONTENT.ENVIRONMENT: preload("uid://c2ifkl0ktxr37"),
		Manage_Level.LEVEL_CONTENT.PLAYER_MAIN_SPOT_COLOR: Color(0x1a2eb0ff),
		Manage_Level.LEVEL_CONTENT.PLAYER_BRAIN_LIGHT_COLOR: Color(0xdb70adff)
	},
}

func _ready_instance() -> void:
	pass

func _my_type() -> LEVEL_TYPES:
	return LEVEL_TYPES.UNDERWORLD
	
func try_switch(to:UNDERWORLDS) -> void:
	if not _next == UNDERWORLDS.NONE:
		return
	if _current == to:
		return
	_set_next(to)
	Manage_Walking.ref.change_state(
		Manage_Walking.STATES.UNDERWORLD)
func do_switch() -> void:
	_load_level(
		_data[_next][LEVEL_CONTENT.SCENE],
		_data[_next][LEVEL_CONTENT.ENVIRONMENT],
		_data[_next][LEVEL_CONTENT.PLAYER_MAIN_SPOT_COLOR],
		_data[_next][LEVEL_CONTENT.PLAYER_BRAIN_LIGHT_COLOR]
	)
	_set_current(_next)
	
func _set_next(to:UNDERWORLDS) -> void:
	_next = to

func get_current() -> UNDERWORLDS:
	return _current

func _set_current(to:UNDERWORLDS) -> void:
	_next = UNDERWORLDS.NONE
	_current = to
	
func get_environment(of:UNDERWORLDS) -> PackedScene:
	return _data[of][LEVEL_CONTENT.ENVIRONMENT]

func get_player_main_spot_color(of:UNDERWORLDS) -> Color:
	return _data[of][LEVEL_CONTENT.PLAYER_MAIN_SPOT_COLOR]

func get_player_brain_light_color(of:UNDERWORLDS) -> Color:
	return _data[of][LEVEL_CONTENT.PLAYER_BRAIN_LIGHT_COLOR]
	
