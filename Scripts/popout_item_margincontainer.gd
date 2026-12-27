class_name Interactable_PopoutItem extends MarginContainer

signal pressed

@onready var _panel: PanelContainer = %PopoutItem_PanelContainer
@onready var _cursor: Label = %Cursor_Label
@onready var _text: Label = %Text_Label
@onready var _icon: TextureRect = %PopoutItemIcon_TextureRect

const _FLASH_TIMER_LENGTH: float = .66
var _focused:bool = false
var _ever_hovered:bool = false
var _hide_focus: bool = false

var _flash_timer:float = 0.
var _flash_on: bool =  true
var _my_list: Interactable_PopoutList

func _setup_connections() -> void:
	Manage_Input.ref.pressed_key.connect(_on_pressed_key)

func _on_pressed_key(_keycode:Key) -> void:
	_ever_hovered = false
	_hide_focus = false
	
func give_focus() -> void:
	grab_focus()
	
func press_me() -> void:
	pressed.emit()
	await get_tree().process_frame
	_my_list.get_my_popout().destroy_me()
	
func setup(
in_list:Interactable_PopoutList,
text:String,
icon:Texture2D,
pressed_callable:Callable) -> void:
	_setup_connections()
	_my_list = in_list
	_my_list.add_to_list(self)
	_text.text = text
	_icon.texture = icon
	pressed.connect(pressed_callable)

func get_my_index() -> int:
	var my_index: int = _my_list.get_list().find(self)
	return my_index
	
#func _draw() -> void:
#	var my_rect: Rect2 = _panel.get_rect()
#	draw_rect(my_rect,Color(1.0, 0.617, 0.0, 1.0),
#		true)
	
func is_hovered() -> bool:
	if has_focus():
		return true
	var my_rect: Rect2 = _panel.get_rect()
	var mouse_pos: Vector2 = get_local_mouse_position()
	var yup:bool = my_rect.has_point(mouse_pos)
	return yup

func _hover_fx(indeed:bool) -> void:
	var stylebox: StyleBox
	if indeed:
		stylebox = Manage_MenuBehavior.ref.get_menu_stylebox(
			Manage_MenuBehavior.MENU_STYLEBOXES.PANEL_HOVERED)
	else:
		stylebox = StyleBoxEmpty.new()
		
	_panel.add_theme_stylebox_override("panel",stylebox)
	
func _physics_process(delta: float) -> void:
	#queue_redraw()
	if is_hovered():
		_ever_hovered = true
		if _hide_focus:
			_cursor.modulate.a = 1.
			_hide_focus = false
		give_focus()
		_hover_fx(true)
	elif not is_hovered() and _focused and _ever_hovered:
		if not _hide_focus:
			_hide_focus = true
			_cursor.modulate.a = 0.
		_hover_fx(false)
	else:
		_cursor.modulate.a = 0.
		_hover_fx(false)
		
	if has_focus() and not _hide_focus:
		if not _focused:
			_focused = true
			_flash_timer = 0.
			_flash_on = true
			_cursor.modulate.a = 1.
		else: #Focused
			if _flash_timer < _FLASH_TIMER_LENGTH:
				_flash_timer += delta
			else:
				_flash_timer = 0.
				_flash_on = !_flash_on
			
				if _flash_on:
					_cursor.modulate.a = 1.
				else:
					_cursor.modulate.a = 0.
					
