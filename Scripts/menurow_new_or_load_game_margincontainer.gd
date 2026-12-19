extends HSplitContainer

@onready var _new_game_button: Button = %NewGame_Button
@onready var _subviewport_container: SubViewportContainer = %SubViewportContainer
@onready var _subviewport: SubViewport = %SubViewport

var _debug_start:bool = false

func _ready() -> void:
	_ready_debug()
	_ready_focus()
	_ready_connections()
	_ready_subviewport()

func _ready_debug() -> void:
	if is_instance_valid(Manage_Debug.ref):
		_debug_start = Manage_Debug.ref.get_debug_new_game()
		
func _ready_focus() -> void:
	_new_game_button.grab_focus(true)

func _ready_connections() -> void:
	_new_game_button.pressed.connect(_on_pressed_new_game)
	
func _ready_subviewport() -> void:
	if not _subviewport:
		return
	_subviewport_container.size = size
	_subviewport.size = size
	
func _on_pressed_new_game() -> void:
	if _debug_start:
		Manage_Menus.ref.change_state(
			Manage_Menus.STATES.CREATE_PARTY)
	else:
		Manage_Game.ref.change_state(
			Manage_Game.STATES.CINEMATIC)
