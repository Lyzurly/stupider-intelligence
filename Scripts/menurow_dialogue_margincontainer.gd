extends MarginContainer


@onready var _label_name: Label = %Label_Name
@onready var _label_dialogue: Label = %Label_Dialogue
@onready var _continue_button: Button = %Continue_Button

func _ready() -> void:
	_ready_connections()
	_ready_dialogue()

func _ready_connections() -> void:
	_continue_button.pressed.connect(_on_continue_pressed)
	
func _ready_dialogue() -> void:
	_label_name.text = Manage_Dialogue.ref.get_current_name()
	_label_dialogue.text = Manage_Dialogue.ref.get_current_dialogue()[0]
	
func _on_continue_pressed() -> void:
	Manage_Dialogue.ref.end_dialogue()
