@tool class_name StoryFlow_Box extends Node3D

@export var _ow: Manage_Overworld.OVERWORLDS
@export var _uw: Manage_Underworld.UNDERWORLDS
@export var _enviro_name: String = "Environment"
@export var _ow_name: String = "Overworld"
@export var _uw_name: String = "Underworld (Optional)"
@export var _fade_color: Color = Color(0x4fa5dbff)

@onready var _label_id: Label3D = %"Level-ID_Label3D"
@onready var _label_enviro: Label3D = %Enviro_Name_Label3D
@onready var _label_ow: Label3D = %OW_Name_Label3D
@onready var _label_uw: Label3D = %UW_Name_Label3D

@onready var _west_wall: MeshInstance3D = %"West-Wall_MeshInstance3D"
@onready var _north_wall: MeshInstance3D = %"North-Wall_MeshInstance3D"
@onready var _east_wall: MeshInstance3D = %"East-Wall_MeshInstance3D"
@onready var _south_wall: MeshInstance3D = %"South-Wall_MeshInstance3D"

const _WALL_MATERIAL = preload("uid://bfcsm034nifrl")
const _WALL_GRADIENT: GradientTexture2D = preload("uid://ddvmj6fs70dqk")

var _all_walls: Array[MeshInstance3D] = []

@onready var _player_seeker_area: Area3D = %PlayerSeeker_Area3D

func _ready() -> void:
	_ready_labels()
	_ready_materials()
	_ready_visibility()
	
	if Engine.is_editor_hint():
		return
	_ready_connections()
	_ready_ingame_labels()
	
func _ready_labels() -> void:
	_label_id.text = \
		Manage_Overworld.OVERWORLDS.find_key(_ow) \
			if _uw == Manage_Underworld.UNDERWORLDS.NONE \
			else \
		Manage_Underworld.UNDERWORLDS.find_key(_uw)
		
	_label_enviro.text = _enviro_name
	_label_ow.text = _ow_name
	
	if _uw == Manage_Underworld.UNDERWORLDS.NONE:
		_label_ow.render_priority = 2
		_label_ow.outline_render_priority = 1
		
		_label_uw.visible = false
		_label_uw.text = ""
		_label_uw.render_priority = -1
		_label_uw.outline_render_priority = -2
		
	else:
		_label_ow.render_priority = -1
		_label_ow.outline_render_priority = -2
		
		_label_uw.visible = true
		_label_uw.text = _uw_name
		_label_uw.render_priority = 2
		_label_uw.outline_render_priority = 1
	
func _ready_materials() -> void:
	var gradient_texture: GradientTexture2D = \
		_WALL_GRADIENT.duplicate()
	var gradient_itself: Gradient = gradient_texture.gradient.duplicate()
	gradient_itself.set_color(0,_fade_color)
	gradient_itself.set_offset(0,.0)
	gradient_itself.set_offset(1,1.)
	
	gradient_texture.gradient = gradient_itself
	
	var wall_material: StandardMaterial3D = _WALL_MATERIAL.duplicate()
	wall_material.albedo_texture = gradient_texture
	wall_material.uv1_scale = Vector3(1.,-.049,0.)
	wall_material.uv1_offset = Vector3(0.,0.4986,-.010)
	
	_all_walls = [_west_wall,_east_wall,_north_wall,_south_wall]
	for wall in _all_walls:
		wall.mesh.surface_set_material(0,wall_material)
	
func _ready_visibility() -> void:
	if not Engine.is_editor_hint():
		_east_wall.visible = false

func _ready_connections() -> void:
	_player_seeker_area.body_entered.connect(_on_player_seeker_body_entered)
	_player_seeker_area.body_exited.connect(_on_player_seeker_body_exited)

func _ready_ingame_labels() -> void:
	_label_enviro.visible = false
	_label_id.visible = false
	_label_ow.visible = false
	_label_uw.visible = false

func is_child_of_storyflow_canvas() -> bool:
	var it_is: bool = true
	it_is = true if get_node_or_null(get_parent().get_path()) else false
	it_is = get_parent() is StoryFlow_Canvas
	return it_is

func _on_player_seeker_body_entered(body:PhysicsBody3D) -> void:
	if not body is Player:
		return
	if not is_child_of_storyflow_canvas():
		return
	var canvas: StoryFlow_Canvas = get_parent()
	
	if _uw == Manage_Underworld.UNDERWORLDS.NONE:
		canvas.load_overworld(_ow,self)
		canvas.update_hud_base_labels(
			_label_id.text,_label_enviro.text,
			_label_ow.text,_label_uw.text)
	else:
		canvas.load_underworld(_uw,self)
		canvas.update_hud_base_labels(
			_label_id.text,_label_enviro.text,
			_label_ow.text,_label_uw.text)

func _on_player_seeker_body_exited(body:PhysicsBody3D) -> void:
	if not body is Player:
		return
	if not is_child_of_storyflow_canvas():
		return
	var canvas: StoryFlow_Canvas = get_parent()
	
	canvas.unload_worlds()
	canvas.update_hud_base_labels("","","","")
	
