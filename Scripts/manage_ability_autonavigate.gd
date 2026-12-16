class_name Manage_Ability_AutoNavigate extends Manage_Ability
static var ref: Manage_Ability_AutoNavigate
func _init() -> void:
	ref = self
	
func _my_ability() -> Manage_Abilities.ABILITIES:
	return Manage_Abilities.ABILITIES.Auto_Navigate

func _ready_instance() -> void:
	pass

func _physics_process_instance(_delta: float) -> void:
	pass
	
func _on_instance_ability_chosen(
ability:Manage_Abilities.ABILITIES,
_of_class:Manage_Party.CLASSES
) -> void:
	if ability == Manage_Abilities.ABILITIES.Auto_Navigate:
		change_state(true)
		
func _on_instance_is_doing() -> void:
	pass
	
func _on_instance_is_not_doing() -> void:
	Manage_Abilities.ref.ability_ended.emit(
		Manage_Abilities.ABILITIES.Auto_Navigate)

func _on_instance_end_turn() -> void:
	if not is_doing():
		return
	Log.pr("AutoNavigate complete!")
	print_stack()
	change_state(false)

func _on_instance_battle_ended() -> void:
	pass

func on_wall_hit(hit_wall:bool) -> void:
	if hit_wall:
		#print("AUTONAVIGATE WALL HIT")
		_on_end_turn()

func _update_instance_limit(_any_left:bool) -> void:
	pass
