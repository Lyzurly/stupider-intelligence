extends Node3D

@onready var _controls: Label3D = %Controls
#@onready var _nametag: Label3D = %Nametag

func _ready() -> void:
	_ready_labels()

func _ready_labels() -> void:
	_controls.text = \
		Manage_InputDisplay.ref.get_input_text_from_action("Action")
