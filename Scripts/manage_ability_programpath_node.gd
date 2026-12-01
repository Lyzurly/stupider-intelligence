class_name Manage_Ability_ProgramPath extends Node
static var ref: Manage_Ability_ProgramPath
func _init() -> void:
	ref = self
	
signal programming(arrow:Programmed_Arrow)

const _PROGRAM_ARROW: PackedScene = preload("uid://b3c4jeosh1njc")
var _current_arrow: Programmed_Arrow

var _is_programming: bool = false
var _programming_ready: bool = false

var _all_arrows: Array[Programmed_Arrow] = []

func _ready() -> void:
	_ready_connections()

func _ready_connections() -> void:
	Manage_Abilities.ref.ability_chosen.connect(_on_ability_chosen)
	Manage_Battle.ref.battle_ended.connect(_on_battle_ended)
	
func get_current_arrow() -> Programmed_Arrow:
	return _current_arrow

func change_state(indeed_programming:bool) -> void:
	_is_programming = indeed_programming
	if _is_programming:
		_on_is_programming()
	else:
		_on_is_not_programming()

func is_programming() -> bool:
	return _is_programming
	
func get_arrows() -> Array[Programmed_Arrow]:
	return _all_arrows
func log_arrow(indeed:bool,arrow:Programmed_Arrow) -> void:
	if indeed:
		_all_arrows.append(arrow)
	else:
		_all_arrows.erase(arrow)
		
func _reset_arrows_log() -> void:
	_all_arrows.clear()

func get_readiness() -> bool:
	return _programming_ready
func set_readiness(indeed:bool) -> void:
	if indeed:
		await get_tree().process_frame
		_programming_ready = true
	else:
		_programming_ready = false
	print("It is ",indeed," that programming is ready!")
	
func give_player_an_arrow() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	var arrow: Programmed_Arrow = \
		_PROGRAM_ARROW.instantiate()
		
	_current_arrow = arrow
	
	programming.emit(arrow)
	
func _on_ability_chosen(ability:Manage_Abilities.ABILITIES) -> void:
	if ability == Manage_Abilities.ABILITIES.Program_Path:
		change_state(true)

func _on_is_programming() -> void:
	give_player_an_arrow()
	
func _on_is_not_programming() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	_current_arrow = null

func _on_battle_ended() -> void:
	_reset_arrows_log()
