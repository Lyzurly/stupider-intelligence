class_name Manage_Ability_FightBug extends Node
static var ref: Manage_Ability_FightBug
func _init() -> void:
	ref = self
	
var _hovered_bug: Bug
var _is_fighting: bool = false

func _ready() -> void:
	_ready_connections()

func _ready_connections() -> void:
	Manage_Abilities.ref.ability_chosen.connect(_on_ability_chosen)

func _physics_process(_delta: float) -> void:
	if is_fighting():
		Manage_Maze_Interactables.ref.update_interactable_hover_state(
			Manage_Maze_Interactables.LOGS.BUGS)
	
func fight_bug() -> void:
	print("FIGHTING A BUG (",_hovered_bug,")")
	var hovered_bug: Bug = _hovered_bug
	Manage_Maze_Interactables.ref.set_hovered_interactable(false,hovered_bug)
	Manage_Maze_Interactables.ref.log_bug(false,hovered_bug)
	hovered_bug.queue_free()
	Manage_Abilities.ref.set_current_limit(
		Manage_Abilities.ref.get_current_limit() - 1)
	
	if Manage_Abilities.ref.get_current_limit() \
	<= 0:
		print("Fighting complete!")
		change_state(false)
		Manage_Abilities.ref.ability_ended.emit(
			Manage_Abilities.ABILITIES.Fight_Bug)
	else:
		pass
			
func change_state(indeed_fighting:bool) -> void:
	_is_fighting = indeed_fighting
	if _is_fighting:
		_on_is_fighting()
	else:
		_on_is_not_fighting()

func is_fighting() -> bool:
	return _is_fighting	
func _on_ability_chosen(ability:Manage_Abilities.ABILITIES) -> void:
	if ability == Manage_Abilities.ABILITIES.Fight_Bug:
		change_state(true)

func _on_is_fighting() -> void:
	pass
	
func _on_is_not_fighting() -> void:
	pass

func _on_battle_ended() -> void:
	Manage_Maze_Interactables.ref.reset_log(
		Manage_Maze_Interactables.LOGS.BUGS)
