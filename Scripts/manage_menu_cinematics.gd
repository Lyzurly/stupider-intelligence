class_name Manage_Menu_Cinematics extends Manage_Level
static var ref: Manage_Menu_Cinematics
func _init() -> void:
	ref = self

var _previous: Manage_Cinematics.CINEMATICS = Manage_Cinematics.CINEMATICS.NONE
var _current: Manage_Cinematics.CINEMATICS = Manage_Cinematics.CINEMATICS.NONE

func _ready_instance() -> void:
	print("Menu cinematic level manager is ready!")

func _my_type() -> LEVEL_TYPES:
	return LEVEL_TYPES.MENU_CINEMATIC

func switch(to:Manage_Cinematics.CINEMATICS) -> void:
	#breakpoint
	if get_current() == to:
		return
		
	var data: Dictionary[Manage_Cinematics.CINEMATICS,Dictionary] = \
		Manage_Cinematics.ref.get_data()
		
	_set_previous(get_current())
	set_current(to)
	
	_load_level(
		data[to][LEVEL_CONTENT.SCENE],
		data[to][LEVEL_CONTENT.ENVIRONMENT],
	)
	
func get_current() -> Manage_Cinematics.CINEMATICS:
	return _current
func get_previous() -> Manage_Cinematics.CINEMATICS:
	return _previous

func set_current(to:Manage_Cinematics.CINEMATICS) -> void:
	_current = to
func _set_previous(to:Manage_Cinematics.CINEMATICS) -> void:
	_previous = to
