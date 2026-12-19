extends MarginContainer

var _focused:bool = false
var _button:Button

func _ready() -> void:
	_ready_button()

func _ready_button() -> void:
	_button = find_child("*_Button")
	
func _physics_process(_delta: float) -> void:
	if has_focus():
		if not _focused:
			_focused = true
			offset_transform_scale = Vector2(1.3,1.3)
	else:
		if _focused:
			_focused = false
			offset_transform_scale = Vector2(1.,1.)
