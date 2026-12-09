class_name Manage_Ability_Navigate extends Manage_Ability
static var ref: Manage_Ability_Navigate
func _init() -> void:
	ref = self

const _DELTA_DESCALAR: float = .0035
	
var _navigation_time: float = 0.

func _ready_instance() -> void:
	pass
	
func _physics_process_instance(delta: float) -> void:
	_check_velocity(delta)

func _on_instance_ability_chosen(
ability:Manage_Abilities.ABILITIES,
_of_class:Manage_Party.CLASSES
) -> void:
	if ability == Manage_Abilities.ABILITIES.Navigate:
		change_state(true)
	

func _check_velocity(delta:float) -> void:
	var pawn: ActionPawn = Manage_PlayerActionPawn.ref.get_current_action_pawn()
	var pawn_velocity: Vector2 = pawn.get_current_velocity()
	if not pawn_velocity.is_equal_approx(Vector2.ZERO):
		print("Navigating... ")
		_navigation_time += delta * _DELTA_DESCALAR
		var limit: float = Manage_Abilities.ref.get_current_limit()
		Manage_Abilities.ref.set_current_limit(
			limit - _navigation_time
			)
		
		if limit <= 0.:
			_on_end_turn()

func _on_instance_is_doing() -> void:
	pass
	
func _on_instance_is_not_doing() -> void:
	_navigation_time = 0.
	Manage_Abilities.ref.ability_ended.emit(
		Manage_Abilities.ABILITIES.Navigate)

func _on_instance_end_turn() -> void:
	if not is_doing():
		return
	print("Navigating complete!")
	change_state(false)

func _on_instance_battle_ended() -> void:
	pass
