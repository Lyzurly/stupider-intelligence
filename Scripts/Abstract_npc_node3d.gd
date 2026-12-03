@tool @abstract class_name NPC extends Node3D

const _NAMETAG_SHOW_ALPHA: float = 1.
const _NAMETAG_HIDE_ALPHA: float = .3

const _CONTROLS_SHOW_ALPHA: float = .7
const _CONTROLS_HIDE_ALPHA: float = .0

@onready var _controls: Label3D = $NPC_Package/Controls
@onready var _nametag: Label3D = $NPC_Package/Nametag

#@onready var _mesh: Node3D = %npc_mesh
#@onready var _light1: DirectionalLight3D = %Light1_DirectionalLight3D
@onready var _area: Area3D = %npc_area

@abstract func _ready_instance() -> void
@abstract func _make_it_a_tool_script() -> void
@abstract func _my_name() -> String
@abstract func _my_dialogue() -> Array[String]
@abstract func _on_walking_action_pressed_instance() -> void
@abstract func _on_body_entered_instance(body:PhysicsBody3D) -> void
@abstract func _on_body_exited_instance(body:PhysicsBody3D) -> void

#var _dialogue_data: Dictionary[Manage_Overworld.OVERWORLDS,Dictionary] = {
	#Manage_Overworld.OVERWORLDS.OW1: {
		#Manage_Underworld.UNDERWORLDS.NONE: {
			#Manage_Events.EVENTS.OW1_TALKED_TO_MANAGER:{
				#true:"",
				#false:""
			#}
		#},
		#Manage_Underworld.UNDERWORLDS.OW1_UW1: {
			#
		#},
		#Manage_Underworld.UNDERWORLDS.OW1_UW2: {
			#
		#},
	#}
#}
var _player_entered: bool = false

func _ready() -> void:
	if Engine.is_editor_hint():
		_ready_name()
	else:
		_ready_connections()
		_ready_name()
		_ready_instance()
	
func _ready_connections() -> void:
	Manage_Input.ref.walking_action_pressed.connect(_on_walking_action_pressed)
	_area.body_entered.connect(_on_body_entered)
	_area.body_exited.connect(_on_body_exited)
	
func _ready_name() -> void:
	_nametag.text = _my_name()
	_nametag.modulate.a = _NAMETAG_HIDE_ALPHA
	
func _physics_process(_delta: float) -> void:
	if _player_is_overlapping():
		if Manage_Input.ref.is_walking():
			_show_controls(false)
		elif Manage_Input.ref.is_delaying_for_cutscene():
			_show_controls(false)
		else:
			_show_controls(true)
			
func _player_is_overlapping() -> bool:
	var indeed:bool = false
	for node3d in _area.get_overlapping_bodies():
		if node3d is Player:
			indeed = true
			break
	return indeed
	
func _on_walking_action_pressed() -> void:
	if _player_entered:
		print("dialogue started on ",self)
		Manage_Dialogue.ref.start_dialogue(
			_my_name(),_my_dialogue()
		)
		_show_controls(false)
	_on_walking_action_pressed_instance()
	
func _on_body_entered(body:PhysicsBody3D) -> void:
	if body is Player:
		print("player entered ",self)
		_player_entered = true
		_show_nametag(true)
		_on_body_entered_instance(body)
	
func _on_body_exited(body:PhysicsBody3D) -> void:
	if body is Player:
		print("player exited ",self)
		_player_entered = false
		_show_nametag(false)
		_on_body_exited_instance(body)

func _show_controls(indeed:bool) -> void:
	_controls.modulate.a = _CONTROLS_SHOW_ALPHA if indeed else _CONTROLS_HIDE_ALPHA
	
func _show_nametag(indeed:bool) -> void:
	_nametag.modulate.a = _NAMETAG_SHOW_ALPHA if indeed else _NAMETAG_HIDE_ALPHA
