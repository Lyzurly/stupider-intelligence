class_name Manage_Ability_FightBug extends Manage_Ability
static var ref: Manage_Ability_FightBug
func _init() -> void:
	ref = self
	
func _my_ability() -> Manage_Abilities.ABILITIES:
	return Manage_Abilities.ABILITIES.Fight_Bug

func _ready_instance() -> void:
	pass

func _physics_process_instance(_delta: float) -> void:
	Manage_Maze_Interactables.ref.update_interactable_hover_state(
		Manage_Maze_Interactables.LOGS.BUGS)

func is_hovering_a_bug() -> bool:
	var hovered_interactable: Maze_Interactable = \
		Manage_Maze_Interactables.ref.get_hovered_interactable()
		
	return true if hovered_interactable is Bug else false
	
func fight_bug() -> void:
	var hovered_bug: Bug = \
		Manage_Maze_Interactables.ref.get_hovered_interactable()
	print("FIGHTING A BUG (",hovered_bug,")")
	Manage_Maze_Interactables.ref.set_hovered_interactable(false,hovered_bug)
	Manage_Maze_Interactables.ref.log_interactable(
		false,hovered_bug,Manage_Maze_Interactables.LOGS.BUGS)
	
	var action_area_replacement: Action_Area = \
		Manage_Action_Areas.ref.create_new_action_area()
	var bug_parent: Node2D = hovered_bug.get_parent()
	bug_parent.add_child(action_area_replacement)
	action_area_replacement.position = hovered_bug.position
	hovered_bug.queue_free()
	update_limit(-1)
	
func create_new_bug() -> Bug:
	var bug: Bug = \
		load("uid://cevx82gkebuhn").instantiate() as Bug
	return bug
	
func _update_instance_limit(_any_left:bool) -> void:
	pass
			
func _on_instance_ability_chosen(
ability:Manage_Abilities.ABILITIES,
_of_class:Manage_Party.CLASSES
) -> void:
	if ability == Manage_Abilities.ABILITIES.Fight_Bug:
		change_state(true)

func _on_instance_is_doing() -> void:
	pass
	
func _on_instance_is_not_doing() -> void:
	pass

func _on_instance_battle_ended() -> void:
	Manage_Maze_Interactables.ref.reset_log(
		Manage_Maze_Interactables.LOGS.BUGS)
	

func _on_instance_end_turn() -> void:
	if not is_doing():
		return
	print("Fighting complete!")
	change_state(false)
	Manage_Abilities.ref.ability_ended.emit(
		Manage_Abilities.ABILITIES.Fight_Bug)
