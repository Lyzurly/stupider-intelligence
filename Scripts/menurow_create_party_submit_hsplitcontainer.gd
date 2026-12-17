extends HSplitContainer

@onready var _button_randomize: Button = %Randomize_Button
@onready var _button_start: Button = %StartGame_Button

func _ready() -> void:
	_ready_buttons()
	_ready_connections()
	
func _ready_buttons() -> void:
	_button_start.disabled = true
	
func _ready_connections() -> void:
	_button_randomize.pressed.connect(_on_randomize_pressed)
	_button_start.pressed.connect(_on_start_game_pressed)
	
	Manage_MenuBehavior.ref.a_create_party_property_was_set.connect(
		_on_a_create_party_property_set)
	
func _on_a_create_party_property_set() -> void:
	var can_start: bool = \
		Manage_Party.ref.all_classes_chosen() \
		and	Manage_Party.ref.all_names_set()
	
	if can_start:
		_button_start.disabled = false
	else:
		_button_start.disabled = true

func _on_randomize_pressed() -> void:
	Manage_Party.ref.randomize_party.emit()
	
func _on_start_game_pressed() -> void:
	Manage_Game.ref.change_state(
		Manage_Game.STATES.CINEMATIC)
