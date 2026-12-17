class_name Manage_Debug extends Node
static var ref: Manage_Debug
func _init() -> void:
	ref = self
	if not OS.is_debug_build():
		queue_free()

var _debug_new_game:bool = false

func _ready() -> void:
	_ready_connections()

func _ready_connections() -> void:
	Manage_Input.ref.pressed_key.connect(_on_pressed_key)

func _on_pressed_key(pressed: Key) -> void:
	#if pressed == KEY_B:
		#Manage_Battle.ref.change_state(
			#Manage_Battle.STATES.INTRO)
	if pressed == KEY_BACKSLASH:
		Manage_Overworld.ref.try_switch(
			Manage_Overworld.OVERWORLDS.STORYFLOW)
	elif pressed == KEY_QUOTELEFT \
	and not Manage_Menus.ref.is_state(
	Manage_Menus.STATES.CREATE_PARTY):
		Manage_Party.ref.include_debug_classes()

func get_debug_new_game() -> bool:
	return _debug_new_game
func _set_debug_new_game(to:bool) -> void:
	_debug_new_game = to
