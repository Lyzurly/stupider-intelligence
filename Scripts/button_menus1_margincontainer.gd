extends MarginContainer

const _TEXT_ARROW: String = ">"
const _FLASH_TIMER_LENGTH: float = .66
var _original_text: String
var _focused_text: String
var _focused:bool = false
var _ever_hovered:bool = false
var _hide_focus: bool = false
var _button:Button
var _shadow:Label
var _flash_timer:float = 0.
var _flash_on: bool =  true

func _ready() -> void:
	_ready_button()
	_ready_text()
	_ready_connections()

func _ready_button() -> void:
	_button = find_child("*_Button",true)
	_button.offset_transform_enabled = true
	
	if not _button.icon:
		_shadow = find_child("Shadow_*",true)
	
	#print("Found button ",_button)
	
func _ready_text() -> void:
	_original_text = _button.text
	_focused_text = _TEXT_ARROW + _original_text.right(-1)

func _ready_connections() -> void:
	Manage_Input.ref.pressed_key.connect(_on_pressed_key)

func _on_pressed_key(_keycode:Key) -> void:
	_ever_hovered = false
	_hide_focus = false

func _physics_process(delta: float) -> void:
	if _button.is_hovered():
		_ever_hovered = true
		_hide_focus = false
		_button.grab_focus()
	elif not _button.is_hovered() and _focused and _ever_hovered:
		_hide_focus = true
	if _button.has_focus() and not _hide_focus:
		if not _focused:
			_focused = true
			if _button.icon:
				_button.offset_transform_scale = Vector2(1.7,1.7)
			else: # Just text
				_flash_timer = 0.
				_flash_on = true
				_button.text = _focused_text
				_shadow.text = _focused_text
		else: #Focused
			if _button.icon:
				_button.get_parent().z_index = 0.
			else:
				#_button.z_index = 0
				pass
			if not _shadow:
				return
			if _flash_timer < _FLASH_TIMER_LENGTH:
				_flash_timer += delta
			else:
				_flash_timer = 0.
				_flash_on = !_flash_on
			
			if _flash_on:
				_button.text = _focused_text
				_shadow.text = _focused_text
			else:
				_button.text = _original_text
				_shadow.text = _original_text
				
	else:
		if _button.icon:
			_button.get_parent().z_index = -10
		if _focused:
			_focused = false
			_flash_timer = 0.
			_flash_on = false
			if _button.icon:
				_button.offset_transform_scale = Vector2(1.,1.)
			else: # Just text
				_button.text = _original_text
				_shadow.text = _original_text

#func _show_fx(indeed:bool) -> void:
	
