class_name Manage_Ability_Navigate extends Manage_Ability
static var ref: Manage_Ability_Navigate
func _init() -> void:
	ref = self

func _my_ability() -> Manage_Abilities.ABILITIES:
	return Manage_Abilities.ABILITIES.Navigate

func _ready_instance() -> void:
	pass
	
func _physics_process_instance(_delta: float) -> void:
	pass

func _on_instance_ability_chosen(
ability:Manage_Abilities.ABILITIES,
_of_class:Manage_Party.CLASSES
) -> void:
	if ability == Manage_Abilities.ABILITIES.Navigate:
		change_state(true)
	
func on_meter_walked() -> void:
	update_limit(-1)

func _update_instance_limit(_any_left:bool) -> void:
	pass

func _on_instance_is_doing() -> void:
	pass
	
func _on_instance_is_not_doing() -> void:
	Manage_Abilities.ref.ability_ended.emit(
		Manage_Abilities.ABILITIES.Navigate)

func _on_instance_end_turn() -> void:
	if not is_doing():
		return
	print("Navigating complete!")
	change_state(false)

func _on_instance_battle_ended() -> void:
	pass
