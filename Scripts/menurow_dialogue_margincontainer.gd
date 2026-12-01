extends MarginContainer


@onready var _label_name: Label = %Label_Name
@onready var _label_dialogue: Label = %Label_Dialogue
@onready var _continue_button: Button = %Continue_Button

var tween: Tween

func _ready() -> void:
	_ready_buttons()
	_ready_connections()
	_ready_dialogue()
	_animate_dialogue()

func _ready_buttons() -> void:
	_continue_button.disabled = true
	_continue_button.text =  "Continue " \
	+ Manage_InputDisplay.ref.get_input_text_from_action("Action")

func _ready_connections() -> void:
	_continue_button.pressed.connect(_on_continue_pressed)
	Manage_Input.ref.advance_cutscene_stage.connect(_on_advance_cutscene_stage)
	
func _ready_dialogue() -> void:
	_label_name.text = Manage_Dialogue.ref.get_current_name()
	_label_dialogue.visible_ratio = 0.
	_label_dialogue.text = Manage_Dialogue.ref.get_current_dialogue()[0]

func _physics_process(_delta: float) -> void:
	if get_node_or_null(_label_dialogue.get_path()):
		if _label_dialogue.visible_ratio >= 1.:
			_continue_button.disabled = false

func _animate_dialogue() -> void:
	tween = create_tween()
	tween.tween_property(_label_dialogue,"visible_ratio",1.,2.).from(0.)

func _on_continue_pressed() -> void:
	Manage_Dialogue.ref.end_dialogue()

func _on_advance_cutscene_stage() -> void:
	if _continue_button.disabled:
		if tween:
			tween.kill()
		_label_dialogue.visible_ratio = 1.
	else:
		_on_continue_pressed()
