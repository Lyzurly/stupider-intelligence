class_name Manage_MenuBehavior extends Node
static var ref: Manage_MenuBehavior
func _init() -> void:
	ref = self

@warning_ignore_start("unused_signal")
signal a_create_party_property_was_set
@warning_ignore_restore("unused_signal")

const _MAZE_BG_SHADER: ShaderMaterial = preload("uid://8f64jro13hwe")

const _MENU_PANEL_HOVERED: StyleBoxFlat = preload("uid://dqd7nxk1xpr6g")
const _MENU_PANEL_SELECTED: StyleBoxFlat = preload("uid://dqd7nxk1xpr6g")

enum MENU_STYLEBOXES {
	PANEL_HOVERED,
	PANEL_SELECTED
}
	
enum BG_SCENES {
	NONE,
	HIDDEN,
	GENERIC,
	CINEMATICS
}

## To add new rows:
## Duplicate the generic menurow scene. Style it as desired.
## Add and name a new ROW_SCENE enum, and create a corresponding entry in the other places here that make sense.
## Copy the UID of the new menurow scene you made, and add it to the PackedScene constant.
## Wherever the menu is created (via the create_new_menu function), just add the new ROW_SCENES enum as the row to instantiate.
enum ROW_SCENES {
	NONE,
	HIDDEN,
	GENERIC,
	GAME_TITLE,
	NEW_OR_LOAD_GAME,
	PROMO_LINKS,
	CREATE_PARTY_TITLE,
	CREATE_PARTY_ROW1,
	CREATE_PARTY_ROW2,
	CREATE_PARTY_SUBMIT,
	DIALOGUE,
	}

const _ROW_SCENE_GENERIC: PackedScene = preload("uid://g61yy80letg6")
const _ROW_SCENE_GAME_TITLE: PackedScene = preload("uid://dhx1qxrs00be4")
const _ROW_SCENE_NEW_OR_LOAD_GAME: PackedScene = preload("uid://dl2uv1stbq2ss")
const _ROW_SCENE_PROMO_LINKS: PackedScene = preload("uid://bi567i7nr4pns")
const _ROW_SCENE_CREATE_PARTY_TITLE: PackedScene = preload("uid://cdkpycrb43jjr")
const _ROW_SCENE_CREATE_PARTY_ROW1: PackedScene = preload("uid://datdbl873yss3")
const _ROW_SCENE_CREATE_PARTY_ROW2: PackedScene = preload("uid://bgoigumxme0pk")
const _ROW_SCENE_CREATE_PARTY_SUBMIT: PackedScene = preload("uid://bc65ipkw17pjw")
const _ROW_SCENE_DIALOGUE: PackedScene = preload("uid://bli5it2n6g023")
	
@onready var _canvas_layer: CanvasLayer = %Menus_CanvasLayer

@onready var _bg_container: PanelContainer = %BG_PanelContainer
@onready var _bg_menu_cine_overlay_container: PanelContainer = %BG_MenuCineOverlay_PanelContainer

@onready var _main_container: PanelContainer = %Main_PanelContainer
@onready var _row1_container: PanelContainer = %Row1_PanelContainer
@onready var _row2_container: PanelContainer = %Row2_PanelContainer
@onready var _row3_container: PanelContainer = %Row3_PanelContainer
@onready var _row4_container: PanelContainer = %Row4_PanelContainer

var _row_scene_data: Dictionary[ROW_SCENES,PackedScene] = {
	ROW_SCENES.NONE: null,
	ROW_SCENES.GENERIC: _ROW_SCENE_GENERIC,
	ROW_SCENES.GAME_TITLE: _ROW_SCENE_GAME_TITLE,
	ROW_SCENES.NEW_OR_LOAD_GAME: _ROW_SCENE_NEW_OR_LOAD_GAME,
	ROW_SCENES.PROMO_LINKS: _ROW_SCENE_PROMO_LINKS,
	ROW_SCENES.CREATE_PARTY_TITLE: _ROW_SCENE_CREATE_PARTY_TITLE,
	ROW_SCENES.CREATE_PARTY_ROW1: _ROW_SCENE_CREATE_PARTY_ROW1,
	ROW_SCENES.CREATE_PARTY_ROW2: _ROW_SCENE_CREATE_PARTY_ROW2,
	ROW_SCENES.CREATE_PARTY_SUBMIT: _ROW_SCENE_CREATE_PARTY_SUBMIT,
	ROW_SCENES.DIALOGUE: _ROW_SCENE_DIALOGUE,
	}

var _current_row_nodes: Array[Control] = []

func get_menu_stylebox(which:MENU_STYLEBOXES) -> StyleBox:
	match which:
		MENU_STYLEBOXES.PANEL_HOVERED:
			return _MENU_PANEL_HOVERED
		MENU_STYLEBOXES.PANEL_SELECTED:
			return _MENU_PANEL_SELECTED
		_:
			return StyleBoxEmpty.new()

func create_new_menu(
bg:BG_SCENES=BG_SCENES.GENERIC,
row1:ROW_SCENES=ROW_SCENES.NONE,
row2:ROW_SCENES=ROW_SCENES.NONE,
row3:ROW_SCENES=ROW_SCENES.NONE,
row4:ROW_SCENES=ROW_SCENES.NONE,
row1_bg:bool=true,
row2_bg:bool=true,
row3_bg:bool=true,
row4_bg:bool=true,
) -> void:
	destroy_menu()
	_create_bg(bg)
	
	if not row1 == ROW_SCENES.NONE:
		if row1 == ROW_SCENES.HIDDEN:
			row_visibility(false,_row1_container)
		else:
			row_visibility(true,_row1_container)
			var row1_node: Control = \
				Manage_Instantiation.ref.instantiate_something(
					_row_scene_data[row1])
			_row1_container.add_child(row1_node)
			_current_row_nodes.append(row1_node)
			if row1_bg:
				_row1_container.material = _MAZE_BG_SHADER
				_row1_container.self_modulate.a = 1.
			else:
				_row1_container.material = null
				_row1_container.self_modulate.a = 0.
	
	if not row2 == ROW_SCENES.NONE:
		if row2 == ROW_SCENES.HIDDEN:
			row_visibility(false,_row2_container)
		else:
			row_visibility(true,_row2_container)
			var row2_node: Control = \
				Manage_Instantiation.ref.instantiate_something(
					_row_scene_data[row2])
			_row2_container.add_child(row2_node)
			_current_row_nodes.append(row2_node)
			if row2_bg:
				_row2_container.material = _MAZE_BG_SHADER
				_row2_container.self_modulate.a = 1.
			else:
				_row2_container.material = null
				_row2_container.self_modulate.a = 0.
				
	
	if not row3 == ROW_SCENES.NONE:
		if row3 == ROW_SCENES.HIDDEN:
			row_visibility(false,_row3_container)
		else:
			row_visibility(true,_row3_container)
			var row3_node: Control = \
				Manage_Instantiation.ref.instantiate_something(
					_row_scene_data[row3])
			_row3_container.add_child(row3_node)
			_current_row_nodes.append(row3_node)
			if row3_bg:
				_row3_container.material = _MAZE_BG_SHADER
				_row3_container.self_modulate.a = 1.
			else:
				_row3_container.material = null
				_row3_container.self_modulate.a = 0.
	
	if not row4 == ROW_SCENES.NONE:
		if row4 == ROW_SCENES.HIDDEN:
			row_visibility(false,_row4_container)
		else:
			row_visibility(true,_row4_container)
			var row4_node: Control = \
				Manage_Instantiation.ref.instantiate_something(
					_row_scene_data[row4])
			_row4_container.add_child(row4_node)
			_current_row_nodes.append(row4_node)
			if row4_bg:
				_row4_container.material = _MAZE_BG_SHADER
				_row4_container.self_modulate.a = 1.
			else:
				_row4_container.material = null
				_row4_container.self_modulate.a = 0.

func _create_bg(which:BG_SCENES) -> void:
	match which:
		BG_SCENES.NONE:
			_main_container.material = null
			_bg_container.visible = true
			_main_container.self_modulate.a = 1.
			_bg_menu_cine_overlay_container.visible = false
		BG_SCENES.HIDDEN:
			_main_container.material = null
			_bg_container.visible = false
			_main_container.self_modulate.a = 0.
			_bg_menu_cine_overlay_container.visible = false
		BG_SCENES.GENERIC:
			_main_container.material = _MAZE_BG_SHADER
			_main_container.self_modulate.a = 1.
			_bg_container.visible = true
			_bg_menu_cine_overlay_container.visible = false
		BG_SCENES.CINEMATICS:
			_main_container.material = null
			_bg_container.visible = false
			_main_container.self_modulate.a = 0.
			_bg_menu_cine_overlay_container.visible = true
			#Manage_Cinematics.ref.

func row_visibility(
indeed:bool,
row_container:PanelContainer
) -> void:
	row_container.modulate.a = 1. if indeed else 0.
		
func destroy_menu() -> void:
	for row_node in _current_row_nodes:
		if not row_node:
			continue
		row_node.queue_free()

func show_if_needed() -> void:
	if not _canvas_layer.visible:
		_canvas_layer.visible = true
func hide_if_needed() -> void:
	if _canvas_layer.visible:
		_canvas_layer.visible = false
