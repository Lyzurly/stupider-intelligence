@abstract class_name Manage_Ability extends Node

@abstract func _ready_instance() -> void
@abstract func _physics_process_instance(delta:float) -> void

@abstract func _my_ability() -> Manage_Abilities.ABILITIES

@abstract func _on_instance_ability_chosen(
	which:Manage_Abilities.ABILITIES,
	of:Manage_Party.CLASSES
	) -> void
@abstract func _on_instance_end_turn() -> void
@abstract func _on_instance_battle_ended() -> void
@abstract func _on_instance_is_doing() -> void
@abstract func _on_instance_is_not_doing() -> void
@abstract func _update_instance_limit(any_left:bool) -> void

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
	
func update_limit(by:float) -> void:
	var previous: float = Manage_Abilities.ref.get_current_limit()
	Manage_Abilities.ref.set_current_limit(
		previous + by
		)
	#print(name,"'s limit count changed from ",str(previous)," to ",str(Manage_Abilities.ref.get_current_limit()),"...")
	
	var any_left:bool = false
	if Manage_Abilities.ref.get_current_limit() \
	<= 0:
		any_left = false
		Manage_Abilities.ref.end_turn.emit()
	else:
		any_left = true
	_update_instance_limit(any_left)
	
func get_ability() -> Manage_Abilities.ABILITIES:
	return _my_ability()

func _on_ability_chosen(
	which:Manage_Abilities.ABILITIES,
	of:Manage_Party.CLASSES
	) -> void:
		if Manage_Abilities.ref.get_current() == get_ability():
			Manage_Abilities.ref.set_current_manager(self)
		_on_instance_ability_chosen(which,of)
		
func _on_end_turn() -> void:
	if Manage_Abilities.ref.get_current_manager() == self:
		Manage_Abilities.ref.set_current_manager(null)
	_on_instance_end_turn()

func _on_battle_ended() -> void:
	_on_instance_battle_ended()
	
func _on_is_doing() -> void:
	_on_instance_is_doing()
func _on_is_not_doing() -> void:
	_on_instance_is_not_doing()
