class_name Manage_Dialogue extends Node
static var ref: Manage_Dialogue
func _init() -> void:
	ref = self
	
var _current_name: String = ""
var _current_dialogue: Array[String] = []
	

func start_dialogue(who:String,what:Array[String]) -> void:
	if not Manage_Game.ref.is_state(Manage_Game.STATES.WALKING):
		return
	Manage_Walking.ref.change_state(Manage_Walking.STATES.CUTSCENE)
	
	_current_name = who
	_current_dialogue = what
	
	Manage_MenuBehavior.ref.create_new_menu(
		Manage_MenuBehavior.BG_SCENES.HIDDEN,
		Manage_MenuBehavior.ROW_SCENES.HIDDEN,
		Manage_MenuBehavior.ROW_SCENES.HIDDEN,
		Manage_MenuBehavior.ROW_SCENES.HIDDEN,
		Manage_MenuBehavior.ROW_SCENES.DIALOGUE,
	)
	Manage_MenuBehavior.ref.show_if_needed()

func end_dialogue() -> void:
	if _current_dialogue.size() == 1:
		Manage_MenuBehavior.ref.destroy_menu()
		Manage_MenuBehavior.ref.hide_if_needed()
		_current_dialogue.clear()
		_current_name = ""
		Manage_Walking.ref.change_to_previous()
	elif _current_dialogue.size() > 1:
		_current_dialogue.pop_front()
		start_dialogue(_current_name,_current_dialogue)

func get_current_name() -> String:
	return _current_name
	
func get_current_dialogue() -> Array[String]:
	return _current_dialogue
