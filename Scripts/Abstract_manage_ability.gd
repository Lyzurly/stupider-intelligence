@abstract class_name Manage_Ability extends Node

@abstract func _ready_instance() -> void
@abstract func _physics_process_instance(delta:float) -> void

@abstract func _on_instance_ability_chosen(
	which:Manage_Abilities.ABILITIES,
	of:Manage_Party.CLASSES
	) -> void
@abstract func _on_instance_end_turn()
@abstract func _on_instance_battle_ended()
@abstract func _on_instance_is_doing()
@abstract func _on_instance_is_not_doing()

const _BATTLE_MAZE_ACTION_AREA_SCENE: PackedScene = preload("uid://dspubit0vhjg")

var _is_doing: bool = false

func change_state(indeed_doing:bool) -> void:
	_is_doing = indeed_doing
	if _is_doing:
		_on_is_doing()
	else:
		_on_is_not_doing()

func is_doing() -> bool:
	return _is_doing
	
func _ready() -> void:
	_ready_connections()
	_ready_instance()

func _ready_connections() -> void:
	Manage_Abilities.ref.ability_chosen.connect(_on_ability_chosen)
	Manage_Abilities.ref.end_turn.connect(_on_end_turn)
	Manage_Battle.ref.battle_ended.connect(_on_battle_ended)

func _physics_process(delta: float) -> void:
	if not is_doing():
		return
	if not Manage_PlayerActionPawn.ref.get_current_action_pawn():
		return
	_physics_process_instance(delta)

func _on_ability_chosen(
	which:Manage_Abilities.ABILITIES,
	of:Manage_Party.CLASSES
	) -> void:
		_on_instance_ability_chosen(which,of)
		
func _on_end_turn() -> void:
	_on_instance_end_turn()

func _on_battle_ended() -> void:
	_on_instance_battle_ended()
	
func _on_is_doing() -> void:
	_on_instance_is_doing()
func _on_is_not_doing() -> void:
	_on_instance_is_not_doing()
