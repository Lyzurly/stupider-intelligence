class_name Manage_Ability_AutoNavigate extends Manage_Ability
static var ref: Manage_Ability_AutoNavigate
func _init() -> void:
	ref = self
	
func _my_ability() -> Manage_Abilities.ABILITIES:
	return Manage_Abilities.ABILITIES.Auto_Navigate

func _ready_instance() -> void:
	pass

func _physics_process_instance(_delta: float) -> void:
	_check_velocity()
	
func _on_instance_ability_chosen(
ability:Manage_Abilities.ABILITIES,
_of_class:Manage_Party.CLASSES
) -> void:
	if ability == Manage_Abilities.ABILITIES.Auto_Navigate:
		change_state(true)

func _check_velocity() -> void:
	#print("Checking velocity...")
	var pawn: ActionPawn = Manage_PlayerActionPawn.ref.get_current_action_pawn()
	var pawn_velocity: Vector2 = pawn.get_current_velocity()
	
	if pawn_velocity.is_equal_approx(Vector2.ZERO) \
	and not Manage_PlayerActionPawn.ref.get_current_action_pawn(
	).is_atop_arrow():
		_on_end_turn()
	else:
		pass
		#print("AutoNavigating with velocity of ",pawn_velocity,"...")

func _on_instance_is_doing() -> void:
	pass
	
func _on_instance_is_not_doing() -> void:
	Manage_Abilities.ref.ability_ended.emit(
		Manage_Abilities.ABILITIES.Auto_Navigate)

func _on_instance_end_turn() -> void:
	if not is_doing():
		return
	print("AutoNavigate complete!")
	change_state(false)

func _on_instance_battle_ended() -> void:
	pass

func _update_instance_limit(_any_left:bool) -> void:
	pass
