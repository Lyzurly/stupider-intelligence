class_name Manage_Ability_Navigate extends Node
static var ref: Manage_Ability_Navigate
func _init() -> void:
	ref = self

const _DELTA_DESCALAR: float = .0035
	
var _is_navigating: bool = false

var _navigation_time: float = 0.

func _ready() -> void:
	_ready_connections()

func _ready_connections() -> void:
	Manage_Abilities.ref.ability_chosen.connect(_on_ability_chosen)
	
func change_state(indeed_navigating:bool) -> void:
	_is_navigating = indeed_navigating
	if _is_navigating:
		_on_is_navigating()
	else:
		_on_is_not_navigating()

func is_navigating() -> bool:
	return _is_navigating
	
func _physics_process(delta: float) -> void:
	if is_navigating():
		_check_velocity(delta)
	
func _on_ability_chosen(ability:Manage_Abilities.ABILITIES) -> void:
	if ability == Manage_Abilities.ABILITIES.Navigate:
		change_state(true)

func _check_velocity(delta:float) -> void:
	var pawn: ActionPawn = Manage_Abilities.ref.get_current_action_pawn()
	var pawn_velocity: Vector2 = pawn.get_current_velocity()
	if not pawn_velocity.is_equal_approx(Vector2.ZERO):
		print("Navigating... ")
		_navigation_time += delta * _DELTA_DESCALAR
		var limit: float = Manage_Abilities.ref.get_current_limit()
		Manage_Abilities.ref.set_current_limit(
			limit - _navigation_time
			)
		
		if limit <= 0.:
			change_state(false)
			print("Navigating complete!")

func _on_is_navigating() -> void:
	pass
	
func _on_is_not_navigating() -> void:
	_navigation_time = 0.
	Manage_Abilities.ref.ability_ended.emit(
		Manage_Abilities.ABILITIES.Navigate)
