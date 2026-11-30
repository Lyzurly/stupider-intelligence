class_name Manage_Ability_AutoNavigate extends Node
static var ref: Manage_Ability_AutoNavigate
func _init() -> void:
	ref = self
	
var _is_navigating: bool = false
var _current_action_pawn: ActionPawn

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
	
func set_current_action_pawn(pawn:ActionPawn) -> void:
	_current_action_pawn = pawn
	
func _physics_process(_delta: float) -> void:
	if is_navigating():
		_check_velocity()
	
func _on_ability_chosen(ability:Manage_Abilities.ABILITIES) -> void:
	if ability == Manage_Abilities.ABILITIES.Auto_Navigate:
		change_state(true)

func _check_velocity() -> void:
	print("Checking velocity...")
	var pawn_velocity: Vector2 = _current_action_pawn.get_current_velocity()
	if pawn_velocity.is_equal_approx(Vector2.ZERO):
		print("AutoNavigate complete!")
		change_state(false)
	else:
		print("AutoNavigating with velocity of ",pawn_velocity,"...")

func _on_is_navigating() -> void:
	pass
	
func _on_is_not_navigating() -> void:
	Manage_Abilities.ref.on_ability_ended(
		Manage_Abilities.ABILITIES.Auto_Navigate)
