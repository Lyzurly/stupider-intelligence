class_name Manage_Ability_ProgramPath extends Manage_Ability
static var ref: Manage_Ability_ProgramPath
func _init() -> void:
	ref = self
	
signal programming(arrow:Programmed_Arrow)

const _PROGRAM_ARROW: PackedScene = preload("uid://b3c4jeosh1njc")
var _current_arrow: Programmed_Arrow

var _programming_ready: bool = false

var _all_arrows: Array[Programmed_Arrow] = []

func _my_ability() -> Manage_Abilities.ABILITIES:
	return Manage_Abilities.ABILITIES.Program_Path

func _ready_instance() -> void:
	pass
	
func _physics_process_instance(_delta:float) -> void:
	Manage_Maze_Interactables.ref.update_interactable_hover_state(
		Manage_Maze_Interactables.LOGS.ARROWS)
	
func get_current_arrow() -> Programmed_Arrow:
	return _current_arrow
	
func get_arrows() -> Array[Programmed_Arrow]:
	return _all_arrows
func log_arrow(indeed:bool,arrow:Programmed_Arrow) -> void:
	if indeed:
		_all_arrows.append(arrow)
	else:
		_all_arrows.erase(arrow)
		
func _reset_arrows_log() -> void:
	_all_arrows.clear()

func is_hovering_an_arrow() -> bool:
	var hovered_interactable: Maze_Interactable = \
		Manage_Maze_Interactables.ref.get_hovered_interactable()
		
	return true if hovered_interactable is Programmed_Arrow else false
	
func remove_arrow() -> void:
	var hovered_arrow: Programmed_Arrow = \
		Manage_Maze_Interactables.ref.get_hovered_interactable()
	if hovered_arrow.is_pre_placed():
		return
	print("REMOVING AN ARROW (",hovered_arrow,")")
	Manage_Maze_Interactables.ref.set_hovered_interactable(false,hovered_arrow)
	Manage_Maze_Interactables.ref.log_interactable(
		false,hovered_arrow,Manage_Maze_Interactables.LOGS.ARROWS)

	hovered_arrow.queue_free()
	update_limit(1)

func _update_instance_limit(_any_left:bool) -> void:
	pass
	#if any_left:
		#print("Giving the player another arrow...")
		#Manage_Ability_ProgramPath.ref.give_player_an_arrow()
	
func get_readiness() -> bool:
	return _programming_ready
func set_readiness(indeed:bool) -> void:
	if indeed:
		await get_tree().process_frame
		_programming_ready = true
	else:
		_programming_ready = false
	print("It is ",indeed," that programming is ready!")
	
func give_player_an_arrow() -> Programmed_Arrow:
	var arrow: Programmed_Arrow = \
		_PROGRAM_ARROW.instantiate()
		
	_current_arrow = arrow
	
	programming.emit(arrow)
	return arrow
	
func _on_instance_ability_chosen(
ability:Manage_Abilities.ABILITIES,
_of_class:Manage_Party.CLASSES
) -> void:
	if ability == Manage_Abilities.ABILITIES.Program_Path:
		change_state(true)

func _on_instance_is_doing() -> void:
	give_player_an_arrow()
	
func _on_instance_is_not_doing() -> void:
	_current_arrow = null

func _on_instance_battle_ended() -> void:
	_reset_arrows_log()

func _on_instance_end_turn() -> void:
	if not _is_doing:
		return
	print("Programming complete!")
	Manage_Ability_ProgramPath.ref.change_state(false)
	Manage_Abilities.ref.ability_ended.emit(
		Manage_Abilities.ABILITIES.Program_Path)
