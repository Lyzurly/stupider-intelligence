class_name Manage_Overworld extends Manage_World
static var ref: Manage_Overworld
func _init() -> void:
	ref = self

enum OVERWORLDS {
	NONE,STORYFLOW,
	OW1,OW2,OW3,OW4,OW5}
var _next: OVERWORLDS = OVERWORLDS.NONE
var _current: OVERWORLDS = OVERWORLDS.NONE
var _previous: OVERWORLDS = OVERWORLDS.NONE

var _data: Dictionary[OVERWORLDS,Dictionary] = {
	OVERWORLDS.NONE:{},
	OVERWORLDS.STORYFLOW:{
		Manage_Level.LEVEL_CONTENT.SCENE: preload("uid://dojhser75oygt"),
		Manage_Level.LEVEL_CONTENT.ENVIRONMENT: preload("uid://db746e1lj0nha"),
		Manage_Level.LEVEL_CONTENT.PLAYER_MAIN_SPOT_COLOR: Color(0x364445ff),
		Manage_Level.LEVEL_CONTENT.PLAYER_BRAIN_LIGHT_COLOR: Color(0xdb70adff)
		},
	OVERWORLDS.OW1:{
		Manage_Level.LEVEL_CONTENT.SCENE: preload("uid://cw74gl6esrrrw"),
		Manage_Level.LEVEL_CONTENT.ENVIRONMENT: preload("uid://c2ifkl0ktxr37"),
		Manage_Level.LEVEL_CONTENT.PLAYER_MAIN_SPOT_COLOR: Color(0x1a2eb0ff),
		Manage_Level.LEVEL_CONTENT.PLAYER_BRAIN_LIGHT_COLOR: Color(0xdb70adff)
	},
	OVERWORLDS.OW2:{
		Manage_Level.LEVEL_CONTENT.SCENE: preload("uid://cw74gl6esrrrw"),
		Manage_Level.LEVEL_CONTENT.ENVIRONMENT: preload("uid://d1jwibgil1eeh"),
		Manage_Level.LEVEL_CONTENT.PLAYER_MAIN_SPOT_COLOR: Color(0x364445ff),
		Manage_Level.LEVEL_CONTENT.PLAYER_BRAIN_LIGHT_COLOR: Color(0xdb70adff)
	},
	OVERWORLDS.OW3:{
		Manage_Level.LEVEL_CONTENT.SCENE: preload("uid://cw74gl6esrrrw"),
		Manage_Level.LEVEL_CONTENT.ENVIRONMENT: preload("uid://7wq1ynucwryt"),
		Manage_Level.LEVEL_CONTENT.PLAYER_MAIN_SPOT_COLOR: Color(0x04191aff),
		Manage_Level.LEVEL_CONTENT.PLAYER_BRAIN_LIGHT_COLOR: Color(0xdb70adff)
	},
	OVERWORLDS.OW4:{
		Manage_Level.LEVEL_CONTENT.SCENE: preload("uid://cw74gl6esrrrw"),
		Manage_Level.LEVEL_CONTENT.ENVIRONMENT: preload("uid://cnm5yt6strlkn"),
		Manage_Level.LEVEL_CONTENT.PLAYER_MAIN_SPOT_COLOR: Color(0x1a2eb0ff),
		Manage_Level.LEVEL_CONTENT.PLAYER_BRAIN_LIGHT_COLOR: Color(0xdb70adff)
	},
	OVERWORLDS.OW5:{
		Manage_Level.LEVEL_CONTENT.SCENE: preload("uid://cw74gl6esrrrw"),
		Manage_Level.LEVEL_CONTENT.ENVIRONMENT: preload("uid://dsvi7knyt542x"),
		Manage_Level.LEVEL_CONTENT.PLAYER_MAIN_SPOT_COLOR: Color(0x1a2eb0ff),
		Manage_Level.LEVEL_CONTENT.PLAYER_BRAIN_LIGHT_COLOR: Color(0xdb70adff)
	},
}

func _ready_instance() -> void:
	pass
	
func _my_type() -> LEVEL_TYPES:
	return LEVEL_TYPES.OVERWORLD

func try_switch(to:OVERWORLDS) -> void:
	if not _next == OVERWORLDS.NONE:
		return
	if _current == to \
	and Manage_Game.ref.is_state(
	Manage_Game.STATES.WALKING):
		return
	_set_next(to)
	Manage_Walking.ref.change_state(
		Manage_Walking.STATES.OVERWORLD)
func do_switch() -> void:
	_load_level(
		_data[_next][LEVEL_CONTENT.SCENE],
		_data[_next][LEVEL_CONTENT.ENVIRONMENT],
		_data[_next][LEVEL_CONTENT.PLAYER_MAIN_SPOT_COLOR],
		_data[_next][LEVEL_CONTENT.PLAYER_BRAIN_LIGHT_COLOR]
	)
	_set_current(_next)
	
func _set_next(to:OVERWORLDS) -> void:
	_next = to
	
func get_current() -> OVERWORLDS:
	return _current

func get_previous() -> OVERWORLDS:
	assert(_previous == OVERWORLDS.NONE,
		"Wow um u tryna switch to previous but aint no previous lmao WOT")
	return _previous
	
func _set_current(to:OVERWORLDS) -> void:
	_next = OVERWORLDS.NONE
	_previous = _current
	_current = to
	
func get_environment(of:OVERWORLDS) -> PackedScene:
	return _data[of][LEVEL_CONTENT.ENVIRONMENT]

func get_player_main_spot_color(of:OVERWORLDS) -> Color:
	return _data[of][LEVEL_CONTENT.PLAYER_MAIN_SPOT_COLOR]

func get_player_brain_light_color(of:OVERWORLDS) -> Color:
	return _data[of][LEVEL_CONTENT.PLAYER_BRAIN_LIGHT_COLOR]
